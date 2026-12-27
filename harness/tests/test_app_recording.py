# SPDX-License-Identifier: Apache-2.0
"""The app-recording step (harness/app-recordings.md): script, flow and hook."""
import hashlib
import json
import os
import re
import runpy
import shutil
import signal
import struct
import subprocess
import sys
import tempfile
import time
import unittest
import zlib
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True

import recording_pixels
from flow_steps import Steps

ROOT = Path(__file__).resolve().parents[2]
ITEM = "UIKit/Demo"
REQUEST = "Tests/app-recordings/UIKit_Demo.json"
BOTH = {"version": 1, "source": "Tests/DemoApp",
        "recordings": [{"kind": "app-scenario", "steps": 1}, {"kind": "app-launch"}]}

# Answers every queued job with the status in $STUB, keeping the job and the printed response.
DAEMON = r'''#!/usr/bin/env python3
import json, os, pathlib
root = pathlib.Path(__file__).resolve().parents[1]
stub = pathlib.Path(os.environ["STUB"])
status = int((stub / "status").read_text())
for path in sorted((root / "oracle/queue").glob("*.json")):
    job = json.loads(path.read_text())
    result = {"result": 1, "id": job["id"], "kind": job["kind"], "ok": status == 0, "exit": status}
    said = stub / "error"
    refusal = said.read_text() if said.exists() else "the app did not build"
    result["lines" if status == 0 else "error"] = ["a \u00e9"] if status == 0 else refusal
    if status == 4 and job["kind"] == "app-scenario" and (stub / "window-failure").exists():
        result["failure"] = "windowDidNotTurn"
    if status == 0 and job.get("screenshots"):
        # As the daemon: the picture goes into the bucket and the step names it.
        frame = [0, 0, 874, 402] if (stub / "sideways").exists() else [0, 0, 402, 874]
        result["steps"] = [{"id": name, "tree": {"rootFrame": frame},
                            "screenshot": "shots/mac/env/Tests/DemoApp/hash/%s.png" % name}
                           for name in ("launch", "open")]
        picture = stub / "picture.png"
        for step in result["steps"]:
            kept = stub / "bucket" / step["screenshot"]
            kept.parent.mkdir(parents=True, exist_ok=True)
            kept.write_bytes(picture.read_bytes())
    with open(stub / "jobs", "a") as log:
        log.write(json.dumps(job) + "\n")
    temporary = root / "oracle/results" / (job["id"] + ".tmp")
    temporary.write_text(json.dumps(result))
    path.unlink()
    temporary.rename(temporary.with_suffix(".json"))
'''


# The bucket is a directory of $STUB.
R2 = r'''#!/usr/bin/env python3
import os, pathlib, sys, time
stub = pathlib.Path(os.environ["STUB"])
command, key = sys.argv[1], sys.argv[2]
kept = stub / "bucket" / key
if command == "exists":
    sys.exit(0 if kept.is_file() else 1)
data = kept.read_bytes()
if (stub / "hang").exists():
    pathlib.Path(sys.argv[3]).write_bytes(data)
    (stub / "reached").write_text(sys.argv[3])
    time.sleep(600)  # limit: stands for a bucket that hangs until the test sends the signal
pathlib.Path(sys.argv[3]).write_bytes(data)
'''


def png(width, height, color_at, depth=8, channels=4, filters=(0,)):
    """A PNG whose pixel (x, y) is color_at(x, y), its rows filtered in turn by `filters`."""
    step = channels * depth // 8
    rows, previous = [], bytes(width * step)
    for y in range(height):
        raw = bytearray()
        for x in range(width):
            for value in (*color_at(x, y), 255)[:channels]:
                raw += (value * 257).to_bytes(2, "big") if depth == 16 else bytes([value])
        kind = filters[y % len(filters)]
        line = bytearray()
        for i, byte in enumerate(raw):
            left = raw[i - step] if i >= step else 0
            up, corner = previous[i], previous[i - step] if i >= step else 0
            estimate = left + up - corner
            distances = (abs(estimate - left), abs(estimate - up), abs(estimate - corner))
            paeth = (left, up, corner)[distances.index(min(distances))]
            line.append((byte - (0, left, up, (left + up) // 2, paeth)[kind]) & 255)
        rows.append(bytes([kind]) + bytes(line))
        previous = bytes(raw)

    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))

    header = struct.pack(">IIBBBBB", width, height, depth, 2 if channels == 3 else 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"sRGB", b"\0")
            + chunk(b"IDAT", zlib.compress(b"".join(rows))) + chunk(b"IEND", b""))


def made_up(x, y):
    """A screen of 30 by 60 pixels, 10 by 20 points: gray, with a black and a white pixel."""
    if (x, y) == (4, 5):
        return 0, 0, 0
    if (x, y) == (5, 4):
        return 255, 255, 255
    return 100 + x, 50 + y, 7


class Script(unittest.TestCase):
    GOAL = "Record the demo."

    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-app-recording-")
        self.addCleanup(scratch.cleanup)
        base = Path(scratch.name).resolve()
        self.root, self.stub = base / "root", base / "stub"
        self.stub.mkdir()
        self.answer(0)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "NASHI_"))}
        self.env.update(STUB=str(self.stub), NASHI_STATE_DIR=str(base / "state"), GIT_CONFIG_GLOBAL=os.devnull,
                        GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
                        GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
        (self.root / "harness").mkdir(parents=True)
        (self.root / "tools").mkdir()
        shutil.copy2(ROOT / "tools/next-work", self.root / "tools/next-work")
        (self.root / "BACKLOG.md").write_text(f"- [ ] app {ITEM} -- {self.GOAL}\n")
        (self.root / "tools/r2").write_text(R2)
        (self.root / "tools/r2").chmod(0o755)
        (self.stub / "picture.png").write_bytes(png(30, 60, made_up, filters=(0, 1, 2, 3, 4)))
        self.temporary = base / "tmp"
        self.temporary.mkdir()
        self.env["TMPDIR"] = str(self.temporary)
        for name in ("app-recording", "flow_common.py", "oracle-request", "recording_pixels.py", "scenario_assets.py"):
            shutil.copy2(ROOT / "harness" / name, self.root / "harness" / name)
        (self.root / "harness/env.sh").write_text("")
        (self.root / "harness/oracle-daemon").write_text(DAEMON)
        (self.root / "harness/oracle-daemon").chmod(0o755)
        (self.root / ".gitignore").write_text(".worktrees/\noracle/\nharness/state/\n__pycache__/\n")
        self.git(self.root, "init", "-q", "-b", "main")
        self.git(self.root, "add", ".")
        self.git(self.root, "commit", "-qm", "base")
        self.wt = self.root / ".worktrees/UIKit_Demo"
        self.git(self.root, "worktree", "add", "-q", "-b", "item/UIKit_Demo", str(self.wt))
        self.write("Tests/DemoApp/src/main.swift", "// app\n")
        self.write("Tests/DemoApp/scenario.json", "{}\n")
        self.write(REQUEST, json.dumps(BOTH))
        self.commit()

    def git(self, where, *args):
        return subprocess.run(["git", "-C", str(where), *args], env=self.env, check=True,
                              capture_output=True, text=True).stdout

    def write(self, name, text):
        (self.wt / name).parent.mkdir(parents=True, exist_ok=True)
        (self.wt / name).write_text(text)

    def commit(self):
        self.git(self.wt, "add", "-A")
        self.git(self.wt, "commit", "-qm", "app")

    def answer(self, status):
        (self.stub / "status").write_text(str(status))

    def jobs(self):
        path = self.stub / "jobs"
        return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []

    def record(self, code=0):
        done = subprocess.run([str(self.root / "harness/app-recording"), "14", ITEM], cwd=self.wt, env=self.env,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, code, done.stdout + done.stderr)
        return json.loads(done.stdout) if done.stdout else done.stderr

    def test_a_recording_is_committed_as_returned_and_asked_again_only_for_a_changed_source(self):
        paths = ["Tests/DemoApp/recorded-trees.json", "Tests/DemoApp/recorded-launch.json"]
        self.assertEqual(self.record(), {"status": "recorded", "paths": paths})
        tree, launch = self.jobs()
        self.assertEqual((tree["kind"], tree["source_directory"], tree["steps"]),
                         ("app-scenario", "Tests/DemoApp", 1))
        self.assertEqual((launch["kind"], launch["source_dir"]), ("app-launch", "Tests/DemoApp/src"))
        for path, job in zip(paths, (tree, launch)):
            expected = {"result": 1, "id": job["id"], "kind": job["kind"], "ok": True, "exit": 0, "lines": ["a é"]}
            self.assertEqual(self.git(self.wt, "show", "HEAD:" + path),
                             json.dumps(expected, indent=1) + "\n")
            self.assertIn("App-Recording-Input: ", self.git(self.wt, "log", "-1", "--format=%B", "--", path))
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")
        self.assertEqual(self.record(), {"status": "current", "paths": paths})
        self.assertEqual(len(self.jobs()), 2)
        self.write("Tests/DemoApp/src/main.swift", "// changed\n")
        self.commit()
        self.assertEqual(self.record()["status"], "recorded")
        self.assertEqual(len(self.jobs()), 4)

    def test_a_branch_that_changes_the_daemon_has_its_scenario_answered_by_it(self):
        daemon = self.wt / "harness/oracle-daemon"
        daemon.write_text("""#!/usr/bin/env python3
import json, sys
job = json.load(sys.stdin)
print(json.dumps({"result": 1, "id": job["id"], "kind": job["kind"], "ok": True, "exit": 0, "by": "checkout"}))
""")
        self.commit()
        self.assertEqual(self.record()["status"], "recorded")
        self.assertIn('"by": "checkout"', self.git(self.wt, "show", "HEAD:Tests/DemoApp/recorded-trees.json"))
        self.assertEqual([job["kind"] for job in self.jobs()], ["app-launch"])

    def test_a_launch_without_src_is_recorded_beside_the_source(self):
        self.write("Tests/LaunchApp/main.swift", "// app\n")
        self.write(REQUEST, json.dumps({"version": 1, "source": "Tests/LaunchApp",
                                        "recordings": [{"kind": "app-launch"}]}))
        self.commit()
        self.assertEqual(self.record()["paths"], ["Tests/LaunchApp.recorded-launch.json"])
        self.assertEqual(self.jobs()[0]["source_dir"], "Tests/LaunchApp")
        self.assertEqual(self.record()["status"], "current")

    def test_a_refusal_carries_the_daemon_error_and_the_third_is_final(self):
        self.answer(4)
        head = self.git(self.wt, "rev-parse", "HEAD")
        for final in (False, False, True):
            report = self.record(1)
            self.assertEqual((report["status"], report["final"]), ("refused", final))
            self.assertIn("the app did not build", report["error"])
        self.assertEqual(len(self.jobs()), 3)
        self.assertEqual(self.git(self.wt, "rev-parse", "HEAD"), head)
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")

    def update_main_backlog(self, text):
        (self.root / "BACKLOG.md").write_text(text, encoding="utf-8")
        self.git(self.root, "commit", "-qm", "change queue", "--", "BACKLOG.md")

    def refusal_count(self):
        return Path(self.env["NASHI_STATE_DIR"]) / "app-recording-refusals/UIKit_Demo"

    def assert_count(self, count, goal=GOAL):
        digest = hashlib.sha256(goal.encode("utf-8")).hexdigest()
        self.assertEqual(self.refusal_count().read_text(), f"{count} {digest}\n")

    def test_a_changed_goal_on_main_starts_at_one(self):
        self.answer(4)
        for final in (False, False, True):
            self.assertEqual(self.record(1)["final"], final)
        self.assert_count(3)

        goal = "Record the revised café demo -- including launch."
        self.update_main_backlog(f"- [ ] app {ITEM} -- {goal}\n")
        for count, final in ((1, False), (2, False), (3, True)):
            self.assertEqual(self.record(1)["final"], final)
            self.assert_count(count, goal)

    def test_an_old_counter_without_a_hash_starts_at_one(self):
        counter = self.refusal_count()
        counter.parent.mkdir(parents=True)
        counter.write_text("3\n")
        self.answer(4)
        self.assertFalse(self.record(1)["final"])
        self.assert_count(1)

    def test_a_missing_main_line_fails_without_spending_an_attempt(self):
        self.answer(4)
        self.assertFalse(self.record(1)["final"])
        self.update_main_backlog("# Backlog\n")
        self.assertEqual(self.record(1), f"app-recording: BACKLOG.md on main has no line for {ITEM}\n")
        self.assert_count(1)

    def test_a_required_window_turn_failure_keeps_the_count(self):
        self.answer(4)
        self.assertFalse(self.record(1)["final"])
        marker = self.stub / "window-failure"
        marker.touch()
        message = ("turn: The simulator's window did not turn to landscape. Window size: 402 by 874 points. "
                   "Tap an app button that sets the supported orientations and calls requestGeometryUpdate "
                   "on its window scene, then wait for a UIWindow of the turned size.")
        (self.stub / "error").write_text(message)
        report = self.record(1)
        self.assertEqual(report, {"status": "refused", "final": False, "error":
                         "the oracle daemon refused the app-scenario request (exit 4): " + message})
        self.assert_count(1)
        marker.unlink()
        self.assertFalse(self.record(1)["final"])
        self.assertTrue(self.record(1)["final"])
        marker.touch()
        self.assertFalse(self.record(1)["final"])
        self.assert_count(3)

    def test_a_batch_records_each_source_in_order_and_reuses_committed_results(self):
        self.answer(0)
        self.write("Tests/OtherApp/src/main.swift", "// other app\n")
        self.write("Tests/OtherApp/scenario.json", "{}\n")
        sources = ["Tests/DemoApp", "Tests/OtherApp"]
        apps = [{"source": source, "recordings": [{"kind": "app-scenario"}]} for source in sources]
        self.write(REQUEST, json.dumps({"version": 2, "apps": apps}))
        self.commit()
        paths = [source + "/recorded-trees.json" for source in sources]
        self.assertEqual(self.record(), {"status": "recorded", "paths": paths})
        self.assertEqual([job["source_directory"] for job in self.jobs()], sources)
        self.assertEqual(self.record(), {"status": "current", "paths": paths})
        self.assertEqual(len(self.jobs()), len(sources))

    def test_a_new_run_can_read_the_last_refusal_until_recording_succeeds(self):
        self.answer(4)
        refused = self.record(1)
        state = Path(self.env["NASHI_STATE_DIR"]) / "app-recording-refusals"
        saved = state / "UIKit_Demo.error.txt"
        self.assertEqual(saved.read_text(encoding="utf-8"), refused["error"])
        self.assert_count(1)

        self.answer(0)
        self.assertEqual(self.record()["status"], "recorded")
        self.assertFalse(saved.exists())

    def test_a_long_error_keeps_its_cause_its_beginning_and_its_end(self):
        self.answer(4)
        filler = "".join(f"  <private> frame=[{number}]\n" for number in range(3000))
        cause = "Tests.swift:139: error: launch: Step wait expired before an accepted snapshot"
        error = f"App state: launch\n{filler}{cause}\n{filler}** TEST FAILED **"
        (self.stub / "error").write_text(error)
        said = self.record(1)["error"]
        self.assertLessEqual(len(said), 24000)
        self.assertIn(cause, said)
        self.assertIn("App state: launch", said)
        self.assertIn("frame=[400]", said)
        self.assertTrue(said.endswith("** TEST FAILED **"))
        short = "App state: launch\n" + "x" * 9000 + "\n** TEST FAILED **"
        (self.stub / "error").write_text(short)
        self.assertTrue(self.record(1)["error"].endswith(short))

    def test_a_report_begins_with_the_failed_step_and_leaves_out_errors_of_null(self):
        self.answer(4)
        head = 'Failed step: allow\nLabels of the last tree the app showed:\n  "Not answered"\n\n'
        noise = "".join(f"2026 app[1] query {number} finished, error: (null)\n" for number in range(600))
        cause = "Tests.swift:251: error: allow: The permission alert is still there"
        both = "note error: (null), then error: a real one"
        for filler in ("", "x" * 90 + "\n"):
            with self.subTest(long=bool(filler)):
                (self.stub / "error").write_text(
                    f"{head}App state: allow\n{noise}{filler * 400}{cause}\n{both}\n{noise}** TEST FAILED **")
                said = self.record(1)["error"]
                self.assertTrue(said.startswith(
                    head + "the oracle daemon refused the app-scenario request (exit 4): App state: allow\n")
                    if not filler else said.startswith(head), said[:400])
                self.assertIn(cause, said)
                self.assertIn(both, said)
                self.assertEqual({line for line in said.splitlines() if "error: (null)" in line}, {both})
                self.assertNotIn("query", said)
                self.assertLessEqual(len(said), 24000)
                self.assertTrue(said.endswith("** TEST FAILED **"))

    def test_an_environment_mismatch_is_a_harness_failure(self):
        self.answer(3)
        self.assertIn("gave no usable answer (exit 3)", self.record(1))

    def test_an_unusable_request_is_refused_without_asking(self):
        for name, request in (("JSON", "{"), ("outside Tests", dict(BOTH, source="apps/demo")),
                              ("unknown field", dict(BOTH, extra=1)),
                              ("steps", dict(BOTH, recordings=[{"kind": "app-scenario", "steps": True}])),
                              ("twice", dict(BOTH, recordings=[{"kind": "app-launch"}] * 2))):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.write(REQUEST, request if isinstance(request, str) else json.dumps(request))
                self.commit()
                self.assertEqual(self.record(1)["status"], "refused")
        for name, spoil in (("uncommitted source", lambda: self.write("Tests/DemoApp/new.swift", "")),
                            ("symlink request", lambda: ((self.wt / REQUEST).unlink(),
                                                         (self.wt / REQUEST).symlink_to("/dev/null")))):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.write(REQUEST, json.dumps(BOTH))
                self.git(self.wt, "add", "-A")
                self.git(self.wt, "commit", "-qm", name, "--allow-empty")
                spoil()
                self.assertEqual(self.record(1)["status"], "refused")
        self.assertEqual(self.jobs(), [])

    RECT = {"step": "open", "rect": [1, 1, 2, 1]}
    ROW = {"step": "open", "line": "horizontal", "at": [1, 2], "pixels": 3}
    COLUMN = {"step": "launch", "line": "vertical", "at": [2, 1], "pixels": 2}
    PIXELS = "Tests/DemoApp/recorded-pixels.json"
    TREES = "Tests/DemoApp/recorded-trees.json"

    def measure_request(self, *measurements, steps=None):
        entry = {"kind": "app-scenario", "measurements": list(measurements)}
        if steps:
            entry["steps"] = steps
        self.write("Tests/DemoApp/scenario.json", json.dumps({"steps": [{"id": "launch"}, {"id": "open"}]}))
        self.write(REQUEST, json.dumps({"version": 1, "source": "Tests/DemoApp", "recordings": [entry]}))
        self.commit()

    def committed(self, name):
        return json.loads(self.git(self.wt, "show", "HEAD:" + name))

    def test_each_measurement_of_a_made_up_picture_is_committed_beside_its_request(self):
        self.measure_request(self.RECT, self.ROW, self.COLUMN)
        self.assertEqual(self.record(), {"status": "recorded", "paths": [self.TREES, self.PIXELS]})
        (job,) = self.jobs()
        self.assertEqual((job["screenshots"], job["source_directory"]), (True, "Tests/DemoApp"))
        trees = self.git(self.wt, "show", "HEAD:" + self.TREES)
        self.assertNotIn("screenshot", trees)
        self.assertNotIn("shots/", trees)
        self.assertEqual(trees, json.dumps(json.loads(trees), indent=1) + "\n")
        said = self.git(self.wt, "show", "HEAD:" + self.PIXELS)
        self.assertNotIn("shots/", said)
        rect, row, column = json.loads(said)["measurements"]
        beside = dict(scale=3, size=[30, 60], profile="sRGB")
        # Pixels 3..8 by 3..5: x averages 5.5, y 4; the black and the white pixel are in it.
        inside = [made_up(x, y) for y in range(3, 6) for x in range(3, 9)]
        self.assertEqual(rect, dict(beside, step="open", request=self.RECT, pixels=18,
                                    mean=[round(sum(c[i] for c in inside) / 18, 2) for i in range(3)],
                                    darkest=[0, 0, 0], lightest=[255, 255, 255]))
        self.assertEqual(row, dict(beside, step="open", request=self.ROW,
                                   values=[[103, 56, 7], [104, 56, 7], [105, 56, 7]]))
        self.assertEqual(column, dict(beside, step="launch", request=self.COLUMN,
                                      values=[[106, 53, 7], [106, 54, 7]]))
        self.assertEqual(list(self.temporary.iterdir()), [])
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")

    def test_new_measurements_are_taken_from_the_kept_pictures_and_old_ones_of_a_dropped_one_are_not(self):
        self.measure_request(self.RECT)
        self.record()
        trees = self.git(self.wt, "show", "HEAD:" + self.TREES)
        self.assertEqual(self.record()["status"], "current")
        self.measure_request(self.ROW)
        self.assertEqual(self.record()["status"], "recorded")
        self.assertEqual(len(self.jobs()), 1)
        self.assertEqual(self.git(self.wt, "show", "HEAD:" + self.TREES), trees)
        self.assertEqual([m["request"] for m in self.committed(self.PIXELS)["measurements"]], [self.ROW])
        shutil.rmtree(self.stub / "bucket")
        self.measure_request(self.COLUMN)
        self.assertEqual(self.record()["status"], "recorded")
        self.assertEqual(len(self.jobs()), 2)
        self.assertEqual([m["request"] for m in self.committed(self.PIXELS)["measurements"]], [self.COLUMN])
        # A changed source is another input, whatever the bucket holds.
        self.write("Tests/DemoApp/src/main.swift", "// changed\n")
        self.commit()
        self.record()
        self.assertEqual(len(self.jobs()), 3)

    def test_a_request_without_measurements_asks_for_no_picture_and_keeps_no_numbers(self):
        plain = json.dumps({"version": 1, "source": "Tests/DemoApp", "recordings": [{"kind": "app-scenario"}]})
        self.write(REQUEST, plain)
        self.commit()
        self.assertEqual(self.record(), {"status": "recorded", "paths": [self.TREES]})
        self.assertNotIn("screenshots", self.jobs()[0])
        self.assertFalse((self.stub / "bucket").exists())
        self.measure_request(self.RECT)
        self.record()
        self.assertTrue(self.git(self.wt, "ls-files", self.PIXELS))
        self.write(REQUEST, plain)
        self.commit()
        asked = len(self.jobs())
        self.assertEqual(self.record()["paths"], [self.TREES])
        self.assertEqual(len(self.jobs()), asked)
        self.assertEqual(self.git(self.wt, "ls-files", self.PIXELS), "")
        self.assertFalse((self.wt / self.PIXELS).exists())
        self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")

    def test_a_request_beyond_the_bounds_is_refused_before_asking(self):
        rect, line = {"step": "launch", "rect": [0, 0, 1, 1]}, dict(self.ROW, pixels=128)
        cases = {"unknown step": [dict(self.RECT, step="absent")], "rectangles": [rect] * 61,
                 "lines": [line] * 41, "length": [dict(line, pixels=129)], "none": [],
                 "negative": [dict(rect, rect=[-1, 0, 1, 1])], "empty": [dict(rect, rect=[0, 0, 0, 1])],
                 "infinite": [dict(rect, rect=[0, 0, 1e999, 1])], "extra": [dict(rect, extra=1)],
                 "boolean": [dict(line, pixels=True)]}
        for name, measurements in cases.items():
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.measure_request(*measurements)
                self.assertEqual(self.record(1)["status"], "refused")
        shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
        # A step beyond the recorded ones is unknown too.
        self.measure_request(self.RECT, steps=1)
        self.assertIn("unknown step", self.record(1)["error"])
        self.assertEqual(self.jobs(), [])
        self.measure_request(*[rect] * 60, *[dict(line, at=[0, 0], pixels=30)] * 40)
        self.assertEqual(self.record()["status"], "recorded")

    def test_apps_of_apps_are_never_measured(self):
        self.write("apps/own/scenario.json", json.dumps({"steps": [{"id": "open"}]}))
        self.write(REQUEST, json.dumps({"version": 1, "source": "apps/own",
                                        "recordings": [{"kind": "app-scenario", "measurements": [self.RECT]}]}))
        self.commit()
        self.assertIn("under Tests/", self.record(1)["error"])
        self.assertEqual(self.jobs(), [])

    def test_a_rectangle_off_the_screen_a_sideways_step_and_an_unreadable_picture_are_refused(self):
        for name, measurement, said in (("right", {"step": "open", "rect": [9, 0, 2, 1]}, "leaves the screen"),
                                        ("below", dict(self.COLUMN, at=[0, 19.5]), "leaves the screen"),
                                        ("no pixel", {"step": "open", "rect": [1, 1, 0.01, 1]}, "holds no pixel")):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                self.measure_request(measurement)
                self.assertIn(said, self.record(1)["error"])
                self.assertEqual(self.git(self.wt, "ls-files", self.PIXELS), "")
        # The recording is committed, and the repaired request is measured from the same pictures.
        asked = len(self.jobs())
        self.measure_request(self.RECT)
        self.assertEqual(self.record()["status"], "recorded")
        self.assertEqual(len(self.jobs()), asked)
        for name, spoil, said in (("damaged", lambda: (self.stub / "picture.png").write_bytes(b"not a picture"),
                                   "not a PNG"),
                                  ("sideways", lambda: ((self.stub / "sideways").touch(), (self.stub / "picture.png")
                                                        .write_bytes(png(30, 60, made_up))), "on its side")):
            with self.subTest(name):
                shutil.rmtree(Path(self.env["NASHI_STATE_DIR"]), ignore_errors=True)
                shutil.rmtree(self.stub / "bucket")
                spoil()
                self.write("Tests/DemoApp/src/main.swift", f"// {name}\n")
                self.commit()
                self.assertIn(said, self.record(1)["error"])
                self.assertFalse((self.wt / self.PIXELS).exists())
                self.assertEqual(list(self.temporary.iterdir()), [])

    def test_a_failed_upload_is_refused_and_names_no_picture(self):
        self.measure_request(self.RECT)
        self.answer(4)
        (self.stub / "error").write_text("tools/r2 put did not store shots/mac/env/Tests/DemoApp/h/open.png (status 1)")
        said = self.record(1)["error"]
        self.assertIn("did not store <a picture>", said)
        self.assertNotIn("shots/", said)
        self.assertEqual(self.git(self.wt, "ls-files", self.TREES, self.PIXELS), "")

    def test_the_copy_of_a_picture_is_removed_when_a_signal_ends_the_step(self):
        self.measure_request(self.RECT)
        (self.stub / "hang").touch()
        for number in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
            with self.subTest(number):
                (self.stub / "reached").unlink(missing_ok=True)
                process = subprocess.Popen([str(self.root / "harness/app-recording"), "14", ITEM], cwd=self.wt,
                                           env=self.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                           start_new_session=True)
                try:
                    deadline = time.monotonic() + HANG_LIMIT
                    while not (self.stub / "reached").exists() or not (self.stub / "reached").read_text():
                        self.assertIsNone(process.poll())
                        self.assertLess(time.monotonic(), deadline)
                        time.sleep(0.01)
                    copy = Path((self.stub / "reached").read_text())
                    self.assertTrue(copy.exists())
                    self.assertFalse(copy.is_relative_to(self.root))
                    process.send_signal(number)
                    self.assertNotEqual(process.wait(HANG_LIMIT), 0)
                    self.assertFalse(copy.parent.exists())
                finally:
                    if process.poll() is None:
                        os.killpg(process.pid, signal.SIGKILL)
                        process.wait()


class Decoder(unittest.TestCase):
    def test_every_filter_depth_and_kind_gives_the_same_pixels(self):
        def color(x, y):
            return (x * 37 + y) % 256, (y * 91 + x * x) % 256, (x + y * 13) % 256
        for depth in (8, 16):
            for channels in (3, 4):
                for kind in range(5):
                    with self.subTest(depth=depth, channels=channels, kind=kind):
                        picture = recording_pixels.Picture(png(7, 5, color, depth, channels, (kind,)))
                        self.assertEqual([picture.pixel(x, y) for y in range(5) for x in range(7)],
                                         [list(color(x, y)) for y in range(5) for x in range(7)])

    def test_a_cut_or_changed_picture_is_refused(self):
        data = png(4, 4, lambda x, y: (1, 2, 3))
        changed = data[:40] + bytes([data[40] ^ 1]) + data[41:]
        for name, spoiled in (("cut", data[:-20]), ("changed", changed), ("empty", b"")):
            with self.subTest(name), self.assertRaises(recording_pixels.Unmeasurable):
                recording_pixels.Picture(spoiled).pixel(3, 3)


class FlowSteps(Steps):
    def __init__(self, reports):
        super().__init__(ROOT / "harness/flows/fix.py")
        self.reports = iter(reports)

    def app_recording_requested(self, directory, slug):
        return True

    def command(self, directory, command):
        if command.startswith("../../harness/app-recording "):
            report = next(self.reports)
            line = json.dumps(report)
            return dict(exit=1 if report["status"] == "refused" else 0, json=line, output=line, tail=line)
        if command == "../../harness/carrier-areas":
            line = json.dumps(dict(sources=False, listed=[]))
            return dict(exit=0, json=line, output=line, tail=line)
        return super().command(directory, command)

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            return {"summary": "s", "probeFindings": []}
        return super().answer(role, prompt)


class Flow(unittest.TestCase):
    def run_flow(self, *reports):
        run = FlowSteps(reports).run(dict(id=ITEM, kind="fix", milestone=14, goal="Demo"))
        tasks = [e["prompt"] for e in run["events"] if e["type"] == "nashi-implementer"]
        return run, tasks

    def test_a_refusal_and_then_the_recorded_paths_reach_the_implementer(self):
        run, tasks = self.run_flow(
            {"status": "refused", "error": "the app did not build", "final": False},
            {"status": "recorded", "paths": ["Tests/DemoApp/recorded-trees.json"]},
            {"status": "current", "paths": ["Tests/DemoApp/recorded-trees.json"]})
        self.assertEqual(run["result"]["status"], "landed")
        self.assertEqual(len(tasks), 3)
        self.assertIn("Tests/app-recordings/UIKit_Demo.json as harness/app-recordings.md", tasks[0])
        self.assertIn("the app did not build", tasks[1])
        self.assertIn("Tests/DemoApp/recorded-trees.json\nRead them", tasks[2])
        kinds = [e["type"] for e in run["events"]]
        self.assertLess(max(i for i, k in enumerate(kinds) if k == "nashi-implementer"),
                        kinds.index("nashi-reviewer"))

    def test_a_third_refusal_and_an_unreachable_oracle_end_the_run(self):
        for report, status, reason in (
                ({"status": "refused", "error": "still broken", "final": True}, "stuck", "still broken"),
                ({"status": "waiting", "paths": []}, "waiting-for-oracle", "waiting for the oracle"),
                ({"status": "nonsense"}, "stuck", "no valid result")):
            with self.subTest(report):
                run, tasks = self.run_flow(report)
                self.assertEqual(run["result"]["status"], status)
                self.assertIn(reason, run["result"]["reason"])
                self.assertEqual(len(tasks), 1)


class Driver(unittest.TestCase):
    def test_the_step_is_wanted_only_with_a_request_file_of_the_item(self):
        flow = runpy.run_path(str(ROOT / "harness/run-flow"))
        with tempfile.TemporaryDirectory() as scratch:
            driver = flow["Driver"]("fix", ITEM)
            flow["Driver"].app_recording_requested.__globals__["ROOT"] = Path(scratch)
            self.assertFalse(driver.app_recording_requested("wt", "UIKit_Demo"))
            (Path(scratch) / "wt/Tests/app-recordings").mkdir(parents=True)
            (Path(scratch) / "wt" / REQUEST).symlink_to("absent")
            self.assertTrue(driver.app_recording_requested("wt", "UIKit_Demo"))
            self.assertFalse(driver.app_recording_requested("wt", "UIKit_Other"))


class Guard(unittest.TestCase):
    def test_the_hook_refuses_a_worker_edit_of_a_recording(self):
        worktree = ROOT / ".worktrees/UIKit_Demo"
        path = "Tests/DemoApp/recorded-trees.json"
        for tool, tool_input in (("Write", {"file_path": path, "content": "{}"}),
                                 ("Bash", {"command": "echo {} > " + path})):
            event = dict(tool_name=tool, tool_input=tool_input, cwd=str(worktree), hook_event_name="PreToolUse",
                         agent_type="nashi-implementer")
            with tempfile.TemporaryDirectory() as state:
                done = subprocess.run([sys.executable, str(ROOT / ".claude/hooks/pretool.py")], input=json.dumps(event),
                                      capture_output=True, text=True, timeout=HANG_LIMIT,
                                      env=dict(os.environ, CLAUDE_PROJECT_DIR=str(ROOT), NASHI_ROLE="implementer",
                                               NASHI_STATE_DIR=state))
            self.assertEqual(done.returncode, 2, done.stderr)
            self.assertIn("only the flow writes", done.stderr)

    def test_the_flow_and_the_hook_guard_the_same_paths(self):
        protected = runpy.run_path(str(ROOT / "harness/run-flow"))["PROTECTED"]
        recording = runpy.run_path(str(ROOT / ".claude/hooks/pretool.py"))["RECORDING_PATH"]
        for path, held in (("Tests/A/recorded-trees.json", True), ("Tests/A/recorded-launch.json", True),
                           ("Tests/A.recorded-launch.json", True), ("Tests/app-recordings/A.json", False),
                           ("Tests/A/recorded-pixels.json", True),
                           ("Tests/A/scenario.json", False), ("apps/a/recorded-trees.json", False)):
            with self.subTest(path):
                self.assertEqual(bool(protected.match(path)), held)
                self.assertEqual(bool(recording.search(path)), held)


if __name__ == "__main__":
    unittest.main()
