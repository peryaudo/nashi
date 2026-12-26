# SPDX-License-Identifier: Apache-2.0
"""Tests of the time the real host counts for a probe (README.md, "The time of a probe"):
Host/main.swift built with the toolchain over ProbeKit and a stage of probes that are busy, sleep
or are blocked, and run on a processor that busy processes of the test keep it off.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT  # noqa: E402

KIT = os.path.join(os.path.dirname(HERE), "Sources")
TOKEN = "0" * 64
BOUND = "static let wallBoundSeconds: UInt64 = %d"
# `short_of_cpu` puts its own thread, and not the watchdog's, in the scheduling class that runs
# only for a moment a second or so beside a busy thread on the same processor (SCHED_IDLE, 5).
PROBES = """
import Foundation
import ProbeKit

private func spin(_ seconds: Double) {
    func used() -> Double {
        var now = timespec()
        precondition(clock_gettime(CLOCK_THREAD_CPUTIME_ID, &now) == 0)
        return Double(now.tv_sec) + Double(now.tv_nsec) / 1e9
    }
    let end = used() + seconds
    while used() < end {}
}

extension ProbeHostStage {
    public static var token: String? { "%s" }
    public static var table: [RegisteredProbe] {
        [
            RegisteredProbe(id: "Watch/Dog/busy", isHoldout: false) { r in
                spin(0.9)
                r.record("spun", true)
            },
            RegisteredProbe(id: "Watch/Dog/short_of_cpu", isHoldout: false) { r in
                var parameters = sched_param()
                precondition(sched_setscheduler(0, 5, &parameters) == 0)
                spin(0.008)
                r.record("spun", true)
            },
            RegisteredProbe(id: "Watch/Dog/forever", isHoldout: false) { _ in while true { spin(1) } },
            RegisteredProbe(id: "Watch/Dog/asleep", isHoldout: false) { _ in while true { usleep(10_000) } },
            RegisteredProbe(id: "Watch/Dog/blocked", isHoldout: false) { _ in DispatchSemaphore(value: 0).wait() },
        ]
    }
}
""" % TOKEN


# Spins while the process that started it is its parent, so it ends when that one is killed,
# whenever that happens.
BUSY = "import os, sys\nwhile os.getppid() == int(sys.argv[1]):\n    for _ in range(100000): pass"


def start_busy(pin=None):
    return subprocess.Popen([sys.executable, "-I", "-c", BUSY, str(os.getpid())], preexec_fn=pin)


class BusyProcesses(unittest.TestCase):
    def ticks(self, pid):
        """The processor ticks of a process that has not ended, None when it has."""
        try:
            with open("/proc/%d/stat" % pid, "rb") as f:
                fields = f.read().rsplit(b")", 1)[1].split()
        except (FileNotFoundError, ProcessLookupError):
            return None
        return None if fields[0] == b"Z" else int(fields[11]) + int(fields[12])

    def test_a_busy_process_ends_when_the_test_that_started_it_is_killed(self):
        script = ("import sys, time\nsys.path.insert(0, sys.argv[1])\nimport test_watchdog\n"
                  "busy = test_watchdog.start_busy()\nprint(busy.pid, flush=True)\ntime.sleep(test_watchdog.HANG_LIMIT)\n")
        for spun in (0, 20):  # killed at once, and once the process spins
            with self.subTest(spun=spun):
                test = subprocess.Popen([sys.executable, "-B", "-c", script, HERE], stdout=subprocess.PIPE)
                pid = None
                try:
                    pid = int(test.stdout.readline())
                    deadline = time.monotonic() + HANG_LIMIT
                    while spun and (self.ticks(pid) or 0) < spun:
                        self.assertLess(time.monotonic(), deadline, "the busy process did not spin")
                        time.sleep(0.01)
                    test.kill()
                    test.wait()
                    deadline = time.monotonic() + HANG_LIMIT
                    while self.ticks(pid) is not None:
                        self.assertLess(time.monotonic(), deadline, "the busy process outlived the test")
                        time.sleep(0.01)
                    pid = None
                finally:
                    test.kill()
                    test.wait()
                    test.stdout.close()
                    if pid is not None and self.ticks(pid) is not None:
                        os.kill(pid, signal.SIGKILL)


class Watchdog(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.home = tempfile.mkdtemp(prefix="nashi-watchdog-")
        cls.addClassCleanup(shutil.rmtree, cls.home, True)
        cls.compiler = shutil.which("swiftc")
        assert cls.compiler, "swiftc is not on PATH"
        with open(os.path.join(cls.home, "Probes.swift"), "w") as f:
            f.write(PROBES)
        cls.module("ProbeKit", [os.path.join(KIT, name) for name in sorted(os.listdir(KIT))])
        cls.module("ProbeStage", [os.path.join(HERE, "Stage", "Stage.swift"), os.path.join(cls.home, "Probes.swift")])
        with open(os.path.join(HERE, "Host", "main.swift")) as f:
            source = f.read()
        assert source.count(BOUND % runner.WALL_BOUND) == 1, "the host states another wall-clock bound than runner.py"
        cls.host = cls.build_host("host", source)
        cls.bounded = cls.build_host("bounded", source.replace(BOUND % runner.WALL_BOUND, BOUND % 3))

    @classmethod
    def compile(cls, arguments):
        done = subprocess.run([cls.compiler, "-swift-version", "6", "-I", cls.home] + arguments, cwd=cls.home,
                              capture_output=True, text=True, timeout=HANG_LIMIT)
        assert done.returncode == 0, done.stderr

    @classmethod
    def module(cls, name, sources):
        cls.compile(["-emit-module", "-emit-library", "-static", "-parse-as-library", "-module-name", name,
                     "-emit-module-path", os.path.join(cls.home, name + ".swiftmodule"),
                     "-o", os.path.join(cls.home, "lib%s.a" % name)] + sources)

    @classmethod
    def build_host(cls, name, source):
        directory = os.path.join(cls.home, name)
        os.mkdir(directory)
        path = os.path.join(directory, "main.swift")
        with open(path, "w") as f:
            f.write(source)
        cls.compile(["-module-name", "ProbeHost", path, "-L", cls.home, "-lProbeStage", "-lProbeKit",
                     "-o", os.path.join(directory, "ProbeHost")])
        return os.path.join(directory, "ProbeHost")

    def run_host(self, probe, milliseconds, rivals=0, host=None):
        """Runs one probe, on one processor with `rivals` busy processes when there are any.
        Returns the host's status, the words of its last journal line, and the seconds it took."""
        status, lines, seconds = self.run_timed(probe, milliseconds, rivals, host)
        return status, lines[-1].split(" "), seconds

    def run_lines(self, probe, milliseconds):
        status, lines, _ = self.run_timed(probe, milliseconds)
        return status, lines

    def run_timed(self, probe, milliseconds, rivals=0, host=None):
        directory = tempfile.mkdtemp(dir=self.home)
        plan = os.path.join(directory, "plan.txt")
        with open(plan, "w") as f:
            f.write("plan %d\nstage %s\ntimeout_ms %d\ntimezone GMT\nprobe Watch/Dog/%s %s\n"
                    % (runner.PLAN_VERSION, TOKEN, milliseconds, probe, TOKEN))
        processor = {max(os.sched_getaffinity(0))}
        pin = (lambda: os.sched_setaffinity(0, processor)) if rivals else None
        busy = []
        try:
            for _ in range(rivals):
                busy.append(start_busy(pin))
            started = time.monotonic()
            done = subprocess.run([host or self.host, plan, directory], capture_output=True, preexec_fn=pin, timeout=HANG_LIMIT,
                                  env=dict(os.environ, TZ="GMT", LANG="C", LC_ALL="C", SWIFT_BACKTRACE="enable=no"))
            seconds = time.monotonic() - started
        finally:
            for process in busy:
                process.kill()
                process.wait()
        with open(os.path.join(directory, "journal.txt")) as f:
            lines = f.read().splitlines()
        if lines[-1] == "end":
            lines.pop()
        return done.returncode, lines, seconds

    def timed_out(self, probe, milliseconds, **options):
        status, words, _ = self.run_host(probe, milliseconds, **options)
        self.assertEqual((status, words[:2]), (runner.HOST_TIMEOUT, ["timeout", "Watch/Dog/" + probe]))
        self.assertEqual(len(words), 4, words)
        return int(words[2]), int(words[3])

    def test_a_busy_probe_kept_off_its_processor_past_the_limit_finishes(self):
        status, words, seconds = self.run_host("busy", 2000, rivals=5)  # limit: the wait it must not count is longer
        self.assertEqual((status, words), (0, ["done", "Watch/Dog/busy"]))
        self.assertGreater(seconds, 3.0, "the probe was not kept off the processor")

    def test_a_probe_that_finishes_states_its_counted_time_before_done(self):
        status, lines = self.run_lines("busy", 60000)  # limit: not reached
        self.assertEqual(status, 0)
        self.assertEqual(lines[-1], "done Watch/Dog/busy")
        words = lines[-2].split(" ")
        self.assertEqual(words[:2], ["time", "Watch/Dog/busy"])
        self.assertGreater(int(words[2]), 0)
        self.assertGreaterEqual(int(words[3]), 0)

    def test_a_wait_the_kernel_has_not_yet_added_to_its_figure_is_not_counted(self):
        status, words, seconds = self.run_host("short_of_cpu", 500, rivals=1)  # limit: the wait it must not count is longer
        self.assertEqual((status, words), (0, ["done", "Watch/Dog/short_of_cpu"]))
        self.assertGreater(seconds, 1.0, "the probe was not kept off the processor")

    def test_a_probe_that_is_busy_past_the_limit_ends(self):
        for rivals in (0, 3):
            with self.subTest(rivals=rivals):
                counted, _ = self.timed_out("forever", 700, rivals=rivals)
                self.assertGreaterEqual(counted, 700)
                self.assertLess(counted, 5000)  # limit: asserts how soon the host ends the probe

    def test_a_probe_that_sleeps_past_the_limit_ends(self):
        counted, _ = self.timed_out("asleep", 700)
        self.assertGreaterEqual(counted, 700)
        self.assertLess(counted, 5000)  # limit: asserts how soon the host ends the probe

    def test_a_probe_that_is_blocked_past_the_limit_ends(self):
        counted, _ = self.timed_out("blocked", 700, rivals=3)
        self.assertGreaterEqual(counted, 700)
        self.assertLess(counted, 5000)  # limit: asserts how soon the host ends the probe

    def test_the_wall_clock_bound_ends_a_probe_that_waits_for_its_processor(self):
        counted, waiting = self.timed_out("busy", 2000, rivals=5, host=self.bounded)
        self.assertLess(counted, 2000)
        self.assertGreaterEqual(counted + waiting, 3000)


if __name__ == "__main__":
    unittest.main()
