#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Landing check admission and its live log records (land-result.md)."""
from datetime import datetime, timezone
import fcntl
import os
from pathlib import Path
import shutil
import signal
import tempfile
import time
import unittest

import test_landing_clashes as fixtures
import dispatch_watch


class CheckLineTests(fixtures.LandingCase):
    def setUp(self):
        super().setUp()
        for name in ("tools/load", "harness/work_cpu.py"):
            shutil.copy(fixtures.ROOT / name, self.root / name)
        self.git("add", "--", "tools/load", "harness/work_cpu.py")
        self.git("commit", "-qm", "install CPU reader")
        self.env["NASHI_FULL_CPU_CHECKS"] = "1"
        self.env["HOME"] = str(self.root / ".git/home")
        self.cpu(100)

    def cpu(self, percent):
        now = time.time()
        self.write(".git/home/.cache/nashi-profiler/utilization.tsv",
                   "".join(f"{now - ago}\t{percent}\t1\n" for ago in range(330, -30, -5)))

    def launch(self, name, **settings):
        self.item(name, f"docs/{name}.md", name + "\n")
        self.pausing_check(name)
        return self.start(name, **settings)

    def waiting_for_place(self, name, process):
        log = self.root / f".git/run-{name}/log"
        self.until(lambda: log.exists() and "waiting for a place to check" in log.read_text(), process)
        self.assertFalse((self.root / f".git/checking-{name}").exists())
        return log

    def test_a_free_machine_admits_checks_past_the_limit(self):
        first = self.launch("First")
        self.checking("First", first)
        second = self.launch("Second")
        log = self.waiting_for_place("Second", second)
        self.cpu(89)
        self.checking("Second", second)
        self.assertIn("wait for a place to check ended", log.read_text())
        self.assertIsNone(first.poll())
        self.go("Second", 2)
        self.assertEqual(self.finish(second)["status"], "check-failed")

    def test_rank_then_ticket_age_and_a_killed_holder(self):
        self.write("BACKLOG.md", fixtures.test_land_builds.RANKED)
        self.git("add", "--", "BACKLOG.md")
        self.git("commit", "-qm", "rank the items")
        first = self.launch("First")
        self.checking("First", first)
        plain = self.launch("Plain")
        self.waiting_for_place("Plain", plain)
        late = self.launch("Late")
        late_log = self.waiting_for_place("Late", late)
        self.assertIn("(1 ahead)", late_log.read_text())
        ranked = self.launch("Ranked")
        self.waiting_for_place("Ranked", ranked)
        os.killpg(first.pid, signal.SIGKILL)
        cases = [("Ranked", ranked), ("Plain", plain), ("Late", late)]
        for index, (name, process) in enumerate(cases):
            self.checking(name, process)
            for later, _ in cases[index + 1:]:
                self.assertFalse((self.root / f".git/checking-{later}").exists())
            self.go(name, 2)
            self.assertGreater(self.finish(process)["check_wait_s"], 0)

    def test_main_that_moves_in_the_line_is_in_the_checked_tip(self):
        first = self.launch("First")
        self.checking("First", first)
        self.item("Second", "docs/second.md", "second\n")
        self.during("check", "Second", "touch .git/checking-Second\n"
                    "git -C .worktrees/Demo_Second merge-base HEAD main > .git/checked-base\n")
        second = self.start("Second")
        self.waiting_for_place("Second", second)
        self.write("docs/new.md", "on main\n")
        self.git("add", "--", "docs/new.md")
        self.git("commit", "-qm", "main moves")
        base = self.git("rev-parse", "main")
        self.go("First", 2)
        self.assertEqual(self.finish(second)["status"], "merged")
        self.assertEqual((self.root / ".git/checked-base").read_text(), base)

    def test_a_conflict_that_arrives_during_the_wait_never_starts_a_check(self):
        first = self.launch("First")
        self.checking("First", first)
        second = self.launch("Second")
        self.waiting_for_place("Second", second)
        self.write("docs/Second.md", "main's change\n")
        self.git("add", "--", "docs/Second.md")
        self.git("commit", "-qm", "main introduces a conflict")
        self.go("First", 2)
        report = self.finish(second)
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(report["paths"], ["docs/Second.md"])
        self.assertFalse((self.root / ".git/checking-Second").exists())

    def test_a_stopped_landing_is_passed_over(self):
        first = self.launch("First")
        self.checking("First", first)
        second = self.launch("Second")
        self.waiting_for_place("Second", second)
        os.killpg(first.pid, signal.SIGSTOP)
        self.checking("Second", second)
        self.go("Second", 2)
        self.assertEqual(self.finish(second)["status"], "check-failed")

    def test_a_landing_in_the_build_line_leaves_room_for_a_check(self):
        self.item("First", "Sources/first.swift", "func first() {}\n")
        self.during("check", "First", self.writes("Sources/onto.swift"))
        with (self.root / ".git/nashi-land.lock").open("w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            first = self.start("First")
            self.until(lambda: any((self.root / ".git/nashi-line").glob("[0-9]*")), first)
            second = self.launch("Second")
            self.checking("Second", second)
            self.assertIsNone(first.poll())
            self.go("Second", 2)
            self.assertEqual(self.finish(second)["status"], "check-failed")
        self.assertEqual(self.finish(first)["status"], "merged")

    during = fixtures.test_land_builds.LandBuilds.during
    writes = fixtures.test_land_builds.LandBuilds.writes

    def test_a_clash_waiter_yields_its_place_and_does_not_block_a_peer(self):
        # Second conflicts with both First and Third. Third and First change independent lines.
        path = "docs/known-gaps/Demo/Area.md"
        self.write(path, "first\nkeep\nkeep\nkeep\nlast\n")
        self.git("add", "--", path)
        self.git("commit", "-qm", "base for replay trials")
        self.item("First", path, "First\nkeep\nkeep\nkeep\nlast\n")
        self.item("Second", path, "Second\nkeep\nkeep\nkeep\nSecond\n")
        self.item("Third", path, "first\nkeep\nkeep\nkeep\nThird\n")
        self.pausing_check("First")
        self.pausing_check("Third")
        first = self.start("First", NASHI_FULL_CPU_CHECKS="2")
        self.checking("First", first)
        second = self.start("Second", NASHI_FULL_CPU_CHECKS="2")
        self.waiting("Second", second)
        third = self.start("Third", NASHI_FULL_CPU_CHECKS="2")
        self.checking("Third", third)
        fourth = self.launch("Fourth", NASHI_FULL_CPU_CHECKS="2")
        self.waiting_for_place("Fourth", fourth)
        self.go("Third", 2)
        self.checking("Fourth", fourth)
        self.assertIsNone(second.poll())
        self.assertIsNone(first.poll())
        self.go("Fourth", 2)
        self.go("First", 2)
        self.assertEqual(self.finish(fourth)["status"], "check-failed")
        self.assertEqual(self.finish(second)["status"], "merged")


class WatchTests(unittest.TestCase):
    def test_live_wait_suppresses_land_alarm_and_ended_wait_is_excluded(self):
        with tempfile.TemporaryDirectory() as where:
            log = Path(where, "log")

            def record(at, message):
                stamp = datetime.fromtimestamp(at, timezone.utc).isoformat()
                with log.open("a") as stream:
                    stream.write(f"{stamp} {message}\n")

            record(10, "phase Land")
            record(15, "waiting for a place to check (2 ahead)")
            self.assertEqual(dispatch_watch.read_timing(log, 1015, True)[2], [])
            record(1015, "wait for a place to check ended after 1000.0s")
            record(1025, 'land {"total_s":10}')
            record(1030, "phase Work")
            spans = dispatch_watch.read_timing(log, 1030, True)[2]
            self.assertEqual(spans, [("Land", 1010, 1030, "check-completed")])


if __name__ == "__main__":
    unittest.main()
