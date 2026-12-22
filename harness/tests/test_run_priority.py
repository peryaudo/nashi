#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the CPU priority of item runs (harness/run-priority.md), run by `make check` (tools/check).

The runs are started by the dispatcher's own `start`, and the oracle daemon is the real one in a
scratch tree. What needs a systemd user manager is skipped, and counted so, where there is none.
"""
import importlib.machinery
import importlib.util
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch
import warnings

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]
SPIN_S = 4.0
# What each run competes with: a busy loop on one processor, from the moment `go` appears.
SPIN = f"""
import os, sys, time
directory, name, processor = sys.argv[1], sys.argv[2], int(sys.argv[3])
os.sched_setaffinity(0, {{processor}})
with open("/proc/self/cgroup") as f:
    group = f.read()
open(os.path.join(directory, name + ".ready"), "w").close()
end = time.monotonic() + {HANG_LIMIT}
while not os.path.exists(os.path.join(directory, "go")):
    if time.monotonic() > end:
        sys.exit("no go")
    time.sleep(0.01)
began, used = time.monotonic(), time.process_time()
while time.monotonic() - began < {SPIN_S}:
    pass
with open(os.path.join(directory, name + ".tmp"), "w") as f:
    f.write("%f %d %d %s" % (time.process_time() - used, os.nice(0), os.getsid(0), group))
os.replace(os.path.join(directory, name + ".tmp"), os.path.join(directory, name))
"""


def has_scopes():
    try:
        return subprocess.run(["systemd-run", "--user", "--scope", "-q", "true"], stdin=subprocess.DEVNULL,
                              capture_output=True, timeout=HANG_LIMIT).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def load(name, path):
    loader = importlib.machinery.SourceFileLoader(name, str(path))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(name, loader))
    loader.exec_module(module)
    return module


def wait_for(path, seconds=HANG_LIMIT):
    end = time.monotonic() + seconds
    while not path.exists():
        if time.monotonic() > end:
            raise AssertionError("%s did not appear" % path.name)
        time.sleep(0.05)


@unittest.skipUnless(has_scopes(), "no systemd user manager makes scopes here")
class RunPriorityTest(unittest.TestCase):
    def setUp(self):
        # The dispatcher leaves its Popen objects to the loop's waitpid.
        warnings.simplefilter("ignore", ResourceWarning)
        self.root = Path(os.path.realpath(self.enterContext(tempfile.TemporaryDirectory())))
        subprocess.run(["git", "init", "-q", self.root], check=True)
        (self.root / "spin.py").write_text(SPIN)
        with patch.dict(os.environ, NASHI_STATE_DIR=str(self.root / "state")):
            self.dispatch = load("priority_dispatch", ROOT / "tools/dispatch")

    def run_item(self, name, processor, lower):
        """A run as the dispatcher starts it, whose work is in a session and a scope of its own:
        harness/long-run, then harness/limited."""
        long_run, limited = ROOT / "harness/long-run", ROOT / "harness/limited"
        script = (f'cd "{self.root}" && "{long_run}" start {name} "{limited}" "{sys.executable}" spin.py . {name} {processor}'
                  f' && while "{long_run}" wait {name} | grep -q state=running; do :; done')
        self.dispatch.start(name, {"flow": "fix", "id": name, "lower_priority": lower}, ["bash", "-c", script])

    def test_the_first_apps_run_gets_at_least_twice_the_time_and_the_other_gets_some(self):
        processor = min(os.sched_getaffinity(0))
        self.run_item("first", processor, False)
        self.run_item("other", processor, True)
        self.addCleanup(self.drain)
        for name in ("first", "other"):
            wait_for(self.root / (name + ".ready"))
        (self.root / "go").touch()
        found = {}
        for name in ("first", "other"):
            wait_for(self.root / name)
            used, nice, session, group = (self.root / name).read_text().split(" ", 3)
            found[name] = float(used), int(nice), int(session), group.strip()
        (first, first_nice, _, first_group), (other, other_nice, other_session, other_group) = found["first"], found["other"]
        self.assertEqual((first_nice, other_nice), (os.nice(0), min(19, os.nice(0) + self.dispatch.LOWER_PRIORITY)))
        # A scope and a session of its own, and still the lower priority.
        self.assertIn(".scope", other_group)
        self.assertNotEqual(first_group, other_group)
        self.assertNotEqual(other_session, os.getsid(0))
        self.assertGreater(other, 0.05 * SPIN_S / os.cpu_count())
        self.assertGreaterEqual(first, 2 * other, found)

    def drain(self):
        (self.root / "go").touch()
        for name in ("first", "other"):
            run = Path(self.dispatch.RUNS, name, "meta.json")
            pid = self.dispatch.read_json(str(run), {}).get("reaper")
            end = time.monotonic() + HANG_LIMIT
            while pid and self.dispatch.alive(pid) and time.monotonic() < end:
                try:
                    os.waitpid(pid, os.WNOHANG)
                except ChildProcessError:
                    break
                time.sleep(0.05)

    def test_an_oracle_daemon_started_by_a_lower_run_has_normal_priority_and_outlives_it(self):
        for name in ("harness/oracle-daemon", "oracle/OracleHost/run.py"):
            (self.root / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / name, self.root / name)
        owner = self.root / "harness/state/oracle.lock"
        env = {key: value for key, value in os.environ.items() if key != "NASHI_ORACLE_NORMAL_PRIORITY"}
        env["NASHI_ORACLE_IDLE_SECONDS"] = str(HANG_LIMIT)
        with (self.root / "daemon.log").open("w") as log:
            client = subprocess.Popen(["nice", "-n", "5", sys.executable, str(self.root / "harness/oracle-daemon")],
                                      cwd=self.root, env=env, stdin=subprocess.DEVNULL, stdout=log, stderr=log,
                                      start_new_session=True)
        daemon = None
        try:
            end = time.monotonic() + HANG_LIMIT
            while not (owner.exists() and owner.read_text().strip()):
                self.assertIsNone(client.poll(), (self.root / "daemon.log").read_text())
                self.assertLess(time.monotonic(), end, "no daemon took the lock")
                time.sleep(0.05)
            daemon = int(owner.read_text())
            normal = subprocess.run(["systemd-run", "--user", "--quiet", "--collect", "--wait", "--pipe", "nice"],
                                    capture_output=True, text=True, check=True, timeout=HANG_LIMIT).stdout
            self.assertNotEqual(daemon, client.pid)
            self.assertEqual(os.getpriority(os.PRIO_PROCESS, daemon), int(normal))
            # The end of the run kills the client; the service goes on.
            client.kill()
            client.wait(timeout=HANG_LIMIT)
            time.sleep(1)
            self.assertTrue(Path(f"/proc/{daemon}").exists())
        finally:
            if client.poll() is None:
                client.kill()
                client.wait(timeout=HANG_LIMIT)
            if daemon is not None:
                try:
                    os.kill(daemon, signal.SIGTERM)
                except ProcessLookupError:
                    pass


if __name__ == "__main__":
    unittest.main()
