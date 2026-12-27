#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Starting items on full processors (harness/run-priority.md): the room tools/load gives beyond 12
items at work, the landing left that the dispatcher starts first, and what its events record."""
from contextlib import ExitStack, redirect_stderr
import io
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

sys.path.append(str(Path(__file__).resolve().parents[1]))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
import test_dispatch as base
import landing_line
from phase_resume import goal_hash
import work_cpu

ROOT = Path(__file__).resolve().parents[2]


class FullProcessorsTest(unittest.TestCase):
    """tools/load over made-up samples of tools/profiler."""

    def setUp(self):
        self.root = Path(os.path.realpath(self.enterContext(tempfile.TemporaryDirectory())))
        (self.root / "tools").mkdir()
        (self.root / "harness/state").mkdir(parents=True)
        shutil.copy(ROOT / "tools/load", self.root / "tools/load")
        for name in ("work_cpu.py", "landing_line.py", "landing_group.py", "long_run_worker.py"):
            shutil.copy(ROOT / "harness" / name, self.root / "harness" / name)
        base.write(self.root / "harness/oracle-request", "import sys\nprint(1, flush=True)\nsys.stdin.read()\n")
        self.samples = self.root / "home/.cache/nashi-profiler/utilization.tsv"
        self.samples.parent.mkdir(parents=True)
        for command in (["init", "-q", "-b", "main"],
                        ["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "a"]):
            subprocess.run(["git", "-C", self.root, *command], check=True)
        self.count = 0

    def items(self, count):
        for number in range(self.count, count):
            name = "A_%d" % number
            subprocess.run(["git", "-C", self.root, "worktree", "add", "-q", "-b", "item/" + name,
                            self.root / ".worktrees" / name], check=True)
        self.count = max(self.count, count)

    def busy(self, *spans, step=10):
        """Samples of (seconds before now, CPU %) spans, each span lasting until the next begins.
        The last stamp lies ahead, so that a slow test machine leaves no gap before now."""
        now, rows = time.time(), []
        for (ago, cpu), (until, _) in zip(spans, [*spans[1:], (-30, None)]):
            rows += ["%f\t%f\t1\n" % (now - second, cpu) for second in range(ago, until, -step)]
        self.samples.write_text("".join(rows))

    def load(self, *options, script="tools/load", expect_short=False, **settings):
        env = dict(os.environ, HOME=str(self.root / "home"), **settings)
        for name in ("NASHI_MAX_ITEMS", "NASHI_MAX_WORKTREES", "NASHI_FULL_CPU_ITEMS"):
            if name not in settings:
                env.pop(name, None)
        done = subprocess.run([sys.executable, self.root / script, *options], env=env,
                              capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
        found = json.loads(done.stdout)
        if found["memory_short"] and not expect_short:
            self.skipTest("not enough free memory for any item")
        return found

    def room(self, *options, **settings):
        return self.load(*options, **settings)["room"]

    FIRST = ("--first-app", "A_0")  # a run of lower priority is at work

    def test_the_first_rank_passes_busy_processors_up_to_twelve_items(self):
        self.busy((960, 99))
        self.items(11)
        self.assertIs(self.room(*self.FIRST), True)
        self.assertIs(self.room(), False)
        self.items(12)
        self.assertIs(self.room(*self.FIRST), False)

    def test_twelve_items_wait_after_a_short_dip(self):
        self.busy((960, 99), (60, 10))
        self.items(12)
        found = self.load(*self.FIRST)
        self.assertEqual((found["cpu_busy"] < 90, found["cpu_busy_15_min"] > 90, found["room"]), (True, True, False))
        self.assertIs(self.room(), False)

    def test_fifteen_calm_minutes_give_room_beyond_twelve(self):
        self.busy((960, 20))
        self.items(12)
        for options in ((), ("--first-app",), self.FIRST, ("--beside-first-app",)):
            with self.subTest(options=options):
                self.assertIs(self.room(*options), True)
        self.assertEqual(self.load()["cpu_busy_15_min"], 20.0)
        # The first rank's exception for full processors ends at 12.
        self.busy((960, 20), (60, 99))
        found = self.load(*self.FIRST)
        self.assertEqual((found["cpu_busy_15_min"] < 90, found["room"]), (True, False))

    def test_samples_that_do_not_cover_fifteen_minutes_give_no_room_beyond_twelve(self):
        now = time.time()
        calm = lambda seconds: "".join("%f\t20\t1\n" % (now - second) for second in seconds)
        for name, text, said in (
                ("none", "", ""), ("ten minutes", calm(range(600, -40, -10)), ""),
                ("a gap", calm([*range(960, 500, -10), *range(400, -40, -10)]), ""),
                ("stopped", calm(range(960, 70, -10)), ""),
                ("not finite", calm(range(960, -40, -10)) + "%f\tnan\t1\n" % now, "not finite"),
                ("malformed", calm(range(960, -40, -10)) + "x\n", "cannot be read")):
            with self.subTest(name):
                self.samples.write_text(text)
                self.items(12)
                env = dict(os.environ, HOME=str(self.root / "home"), NASHI_MAX_ITEMS="16", NASHI_FULL_CPU_ITEMS="12")
                done = subprocess.run([sys.executable, self.root / "tools/load", "--first-app", "A_0"], env=env,
                                      capture_output=True, text=True, check=True, timeout=HANG_LIMIT)
                found = json.loads(done.stdout)
                self.assertEqual((found["cpu_busy_15_min"], found["room"]), (None, False))
                self.assertIn(said, done.stderr)
        self.samples.unlink()
        self.assertIs(self.room(), False)

    def test_the_setting_changes_the_twelve(self):
        self.busy((960, 99))
        self.items(12)
        self.assertIs(self.room(*self.FIRST, NASHI_FULL_CPU_ITEMS="13"), True)
        self.assertIs(self.room(*self.FIRST, NASHI_FULL_CPU_ITEMS="11"), False)

    def test_an_item_that_waits_for_the_oracle_is_not_one_of_the_twelve(self):
        self.busy((960, 99))
        self.items(12)
        process = subprocess.Popen([sys.executable, self.root / "harness/oracle-request", "--area", "A/a"],
                                   cwd=self.root / ".worktrees/A_1", stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.addCleanup(process.communicate)
        process.stdout.readline()
        self.assertIs(self.room(*self.FIRST), True)

    def test_three_waiters_release_only_full_cpu_places(self):
        self.items(12)
        self.busy((960, 99))
        code = """
import sys
from landing_line import idle_landing
with idle_landing(sys.argv[1], 'A/2'):
    sys.stdin.read()
"""
        child = subprocess.Popen([sys.executable, "-c", code, str(self.root)],
                                 env=dict(os.environ, PYTHONPATH=str(self.root / "harness")),
                                 stdin=subprocess.PIPE, text=True)

        def reap():
            if child.poll() is None:
                child.kill()
            child.communicate(timeout=HANG_LIMIT)
        self.addCleanup(reap)
        with ExitStack() as waits:
            waits.enter_context(landing_line.idle_landing(self.root, "A/0"))
            waits.enter_context(landing_line.idle_landing(self.root, "A/1"))
            # The child leaves its ticket on disk when killed.
            directory = landing_line.idle_directory(self.root)
            deadline = time.monotonic() + HANG_LIMIT
            while "A/2" not in landing_line.idle_landings(self.root):
                self.assertIsNone(child.poll())
                self.assertLess(time.monotonic(), deadline)
                time.sleep(0.02)
            found = self.load(*self.FIRST)
            self.assertEqual((found["items"], found["waiting"], found["landing_waiting"], found["room"]),
                             (12, 0, 3, True))
            self.busy((960, 99), (60, 10))
            beside = self.load("--beside-first-app")
            self.assertEqual((beside["cpu_busy"] < 90, beside["cpu_busy_15_min"] > 90, beside["room"]),
                             (True, True, True))
            self.busy((960, 99))
            self.assertFalse(self.room(*self.FIRST, NASHI_MAX_WORKTREES="12"))
            script = (self.root / "tools/load").read_text()
            base.write(self.root / "tools/load-full", script.replace("ITEM_PEAK_GIB = 8 ", "ITEM_PEAK_GIB = 10 ** 9 "))
            found = self.load(*self.FIRST, script="tools/load-full", expect_short=True)
            self.assertEqual((found["memory_short"], found["landing_waiting"], found["room"]), (True, 3, False))

            ticket = next(path for path in directory.iterdir() if path.name.endswith(f"-{child.pid}"))
            os.kill(child.pid, signal.SIGSTOP)
            deadline = time.monotonic() + HANG_LIMIT
            while not landing_line.stopped(child.pid):
                self.assertLess(time.monotonic(), deadline)
                time.sleep(0.02)
            self.assertEqual(self.load(*self.FIRST)["landing_waiting"], 2)
            os.kill(child.pid, signal.SIGCONT)
            deadline = time.monotonic() + HANG_LIMIT
            while landing_line.stopped(child.pid):
                self.assertLess(time.monotonic(), deadline)
                time.sleep(0.02)
            ticket.write_bytes(b"\xff")
            self.assertEqual(self.load(*self.FIRST)["landing_waiting"], 2)
            child.kill()
            self.assertEqual(child.wait(timeout=HANG_LIMIT), -signal.SIGKILL)
            self.assertTrue(ticket.exists())
            self.assertEqual(self.load(*self.FIRST)["landing_waiting"], 2)
            self.assertFalse(ticket.exists())

        self.busy((960, 99), (60, 10))
        beside = self.load("--beside-first-app")
        self.assertEqual((beside["items"], beside["landing_waiting"], beside["room"]), (12, 0, False))
        self.busy((960, 99))
        with ExitStack() as waits:
            self.items(16)
            for number in range(5):
                waits.enter_context(landing_line.idle_landing(self.root, f"A/{number}"))
            found = self.load(*self.FIRST)
            self.assertEqual((found["landing_waiting"], found["room"]), (5, False))
            self.assertTrue(self.room(*self.FIRST, NASHI_MAX_ITEMS="17"))
        self.assertEqual(self.load(*self.FIRST)["landing_waiting"], 0)
        self.assertFalse(self.room(*self.FIRST, NASHI_MAX_ITEMS="17"))

    def test_bad_ticket_entries_do_not_hide_a_live_wait(self):
        with landing_line.idle_landing(self.root, "A/0"):
            directory = landing_line.idle_directory(self.root)
            ticket, = directory.iterdir()
            names = [directory / f"{index:020d}-{os.getpid()}" for index in range(3)]
            names[0].symlink_to(ticket)
            names[1].mkdir()
            os.mkfifo(names[2])
            invalid = directory / (ticket.name + ".Ticket")
            invalid.touch()
            (directory / ".unpublished").mkdir()
            with redirect_stderr(io.StringIO()) as stderr:
                self.assertEqual(landing_line.idle_landings(self.root), {"A/0"})
            expected = [f"landing wait ticket cannot be read: {path}: not a ticket of the line"
                        for path in (*names, invalid)]
            self.assertCountEqual(stderr.getvalue().splitlines(), expected)

    def test_an_item_outside_the_rank_keeps_its_places_and_the_limit(self):
        self.busy((960, 99))
        self.items(11)
        self.assertIs(self.room("--beside-first-app"), False)
        self.busy((960, 20))
        self.items(13)
        self.assertIs(self.room("--beside-first-app"), True)
        self.items(14)
        self.assertIs(self.room("--beside-first-app"), False)
        self.assertIs(self.room(), True)

    def test_the_fifteen_minutes_do_not_count_the_kept_work_build(self):
        self.busy((960, 99))
        self.items(12)
        self.assertIs(self.room(), False)
        with open("/proc/stat") as f:
            processors = sum(line[:3] == "cpu" and line[3:4].isdigit() for line in f)
        now = time.time()
        seconds = 0.79 * processors * 1100
        base.write(self.root / "harness/state/work-build-cpu.json", json.dumps(
            {"version": 1, "pid": 1, "start": 1, "intervals": [[now - 1000, now + 100, seconds]]}))
        found = self.load()
        self.assertEqual((found["cpu_busy_15_min"], found["room"]), (20.0, True))

    def test_the_work_builds_record_reaches_back_fifteen_minutes(self):
        path = str(self.root / "record.json")
        then = time.time() - 15 * 60
        base.write(Path(path), json.dumps({"version": 1, "pid": 1, "start": 1, "intervals": [[then - 2, then + 5, 7]]}))
        work_cpu.Recorder(path)
        self.assertEqual(work_cpu.read(path)["intervals"], [[then - 2, then + 5, 7]])


class StartOnAFullMachineDispatchTest(base.Scratch):
    """The dispatcher's order with a landing left, and the load its events record."""

    FLOW = """#!/usr/bin/env python3
import json, os, sys, time
item = json.loads(sys.argv[2])["id"]
run = os.environ["NASHI_RUN_DIR"]
with open(os.path.join(run, "log"), "a") as f:
    f.write("2026-01-01T00:00:00.000Z phase Work\\n2026-01-01T00:00:01.000Z phase Land\\n")
end = time.monotonic() + %d
while not (os.path.exists("harness/state/release") or os.path.exists("harness/state/end-" + item.replace("/", "_"))) and time.monotonic() < end:
    time.sleep(0.05)
if not os.path.exists("harness/state/release"):
    with open(os.path.join(run, "result.json"), "w") as f:
        json.dump({"item": item, "status": "landed"}, f)
""" % HANG_LIMIT

    def prepare(self, backlog, load="print(json.dumps({'room': True}))\n"):
        base.write(Path(self.root, "harness/run-flow"), self.FLOW, 0o755)
        base.write(Path(self.root, "tools/load"), "#!/usr/bin/env python3\nimport json, os\n" + load, 0o755)
        base.write(Path(self.root, "BACKLOG.md"), "# Backlog\n\n" + backlog)
        base.git(self.root, "commit", "-qm", "queue", "--", "BACKLOG.md", "harness/run-flow", "tools/load")
        self.addCleanup(self.release)

    def release(self):
        base.write(Path(self.root, "harness/state/release"), "")
        for started in [event for event in self.events() if event["event"] == "item-started"]:
            end = time.monotonic() + HANG_LIMIT
            while Path(f"/proc/{started['pid']}").exists() and time.monotonic() < end:
                time.sleep(0.05)

    def record(self, item, goal="Goal.", end="outside", phase="Review", branch=True):
        base.write(Path(self.root, "harness/state/phases", item.replace("/", "_") + ".json"), json.dumps(
            {"version": 1, "item": item, "flow": "fix", "pid": 1,
             "completed": {"phase": phase, "goal": goal_hash(goal), "patch": "", "commits": "0" * 64,
                           "open": [], "work_result": None},
             "end": {"kind": end, "failure": "a cause"}}))
        if branch:
            base.git(self.root, "branch", "item/" + item.replace("/", "_"))

    def order(self, count):
        self.wait_for(lambda _: len(self.started()) >= count)
        return self.started()

    def started(self):
        return [event["item"] for event in self.events() if event["event"] == "item-started"]

    def test_a_landing_left_starts_first_among_items_of_its_rank(self):
        items = ("A/plain", "A/goal", "A/stuck", "A/gone", "A/early", "A/land", "A/more")
        self.prepare("## M6 Harness\n\n" + "".join("- [ ] fix %s -- Goal.\n" % item for item in items))
        self.record("A/goal", goal="An earlier goal.")
        self.record("A/stuck", end="item")
        self.record("A/gone", branch=False)
        self.record("A/early", phase="Work")
        self.record("A/land")
        self.record("A/more")
        self.start()
        self.assertEqual(self.order(7), ["A/land", "A/more", "A/plain", "A/goal", "A/stuck", "A/gone", "A/early"])

    def test_a_landing_left_moves_no_item_past_the_other_rank(self):
        self.prepare("## M6 Harness\n\n- [ ] fix A/x -- Goal.\n\n## M14 First app first\n\n- [ ] fix A/y -- Goal.\n\n"
                     "## M15 Later\n\n- [ ] fix A/z -- Goal.\n\n## M16 First app first\n\n- [ ] fix A/w -- Goal.\n")
        self.record("A/z")
        self.record("A/w")
        self.start()
        # A/z takes A/x's place among the others and A/w that of A/y; A/x keeps its turn before A/w.
        self.assertEqual(self.order(4), ["A/z", "A/x", "A/w", "A/y"])

    def events_of_two_runs(self, pressure):
        """The start and the end of a second run beside one in its Land phase, with `pressure` as
        the text of the pressure file, or without the file."""
        place = Path(self.root, "harness/state/pressure")
        if pressure is not None:
            base.write(place, pressure)
        dispatch = Path(self.root, "tools/dispatch")
        text = dispatch.read_text()
        self.assertEqual(text.count('CPU_PRESSURE = "/proc/pressure/cpu"'), 1)
        dispatch.write_text(text.replace('"/proc/pressure/cpu"', repr(str(place))))
        base.git(self.root, "commit", "-qm", "pressure", "--", "tools/dispatch")
        self.prepare("## M6 Harness\n\n- [ ] fix A/one -- Goal.\n- [ ] fix A/two -- Goal.\n",
                     "print(json.dumps({'room': not os.path.exists('harness/state/runs/A_one') or os.path.exists('harness/state/go')}))\n")
        self.start()
        log = Path(self.root, "harness/state/runs/A_one/log")
        self.wait_for(lambda _: log.exists() and "phase Land" in log.read_text())
        self.enterContext(landing_line.idle_landing(self.root, "A/one"))
        status = json.loads(self.dispatch("status", "--json").stdout)
        self.assertTrue(next(run for run in status["runs"] if run["item"] == "A/one")["landing_waiting"])
        self.assertIn("landing waiting (no full-CPU place)", self.dispatch("status").stdout)
        Path(self.root, "harness/state/go").touch()
        started = self.wait_for(lambda line: line["event"] == "item-started" and line["item"] == "A/two")
        second = Path(self.root, "harness/state/runs/A_two/log")
        self.wait_for(lambda _: second.exists() and "phase Land" in second.read_text())
        Path(self.root, "harness/state/end-A_two").touch()
        ended = self.wait_for(lambda line: line["event"] == "item-ended" and line["item"] == "A/two")
        return started, ended

    def test_the_events_record_the_load(self):
        for line in self.events_of_two_runs("some avg10=1.00 avg60=2.00 avg300=37.50 total=9\n"
                                            "full avg10=0.00 avg60=0.00 avg300=0.00 total=0\n"):
            with self.subTest(line["event"]):
                self.assertEqual((line["land_items"], line["cpu_pressure_some_avg300"]), (1, 37.5))
                self.assertEqual(line["landing_waiting"], 1)
                self.assertGreaterEqual(line["load_15_min"], 0)

    def test_the_events_record_the_load_without_the_pressure_file(self):
        for line in self.events_of_two_runs(None):
            with self.subTest(line["event"]):
                self.assertEqual(line["land_items"], 1)
                self.assertIn("load_15_min", line)
                self.assertNotIn("cpu_pressure_some_avg300", line)


if __name__ == "__main__":
    unittest.main()
