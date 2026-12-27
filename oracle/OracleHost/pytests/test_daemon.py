#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the oracle daemon's run job (PROMPT.md §4.5, §7.2, §7.8), run by test_run.py.

Every test asks through the real harness/oracle-request of a worktree of a repository of its
own, which starts the real harness/oracle-daemon of that repository's root worktree. The Mac is
a directory: a stand-in `ssh` runs the daemon's commands with bash on this machine, where
fake_tools.py stands in for Xcode's tools, and a stand-in tools/r2 keeps the bucket in a
directory. What is expected is what oracle/README.md says, not what the daemon does.
"""
import base64
import hashlib
import importlib.machinery
import importlib.util
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest
import unittest.mock

import test_run
from test_run import HELD, REPO, document

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT


def load_tests(loader, tests, pattern):
    """test_run.py, which `make lint` names, runs the tests of this module by its name; the
    tests of the fuzzers' part in the run and in the daemon (test_fuzz.py) are run with them."""
    import test_fuzz
    tests.addTests(loader.loadTestsFromModule(test_fuzz))
    return tests

FAKE_SSH = r"""#!/usr/bin/env python3
import json, os, sys
state = os.environ["FAKE_ORACLE"]
args = sys.argv[1:]
while args and args[0] == "-o":
    args = args[2:]
host, command = args[0], args[1]
with open(os.path.join(state, "ssh.jsonl"), "a") as f:
    f.write(json.dumps({"host": host, "command": command}) + "\n")
try:
    with open(os.path.join(state, "ssh.json")) as f:
        mode = json.load(f)
except FileNotFoundError:
    mode = {}
if mode.get("unreachable"):
    sys.stderr.write("ssh: connect to host %s port 22: Connection refused\n" % host)
    sys.exit(255)
os.execvp("bash", ["bash", "-c", command])
"""

FAKE_R2 = r"""#!/usr/bin/env python3
import json, os, shutil, sys
state = os.environ["FAKE_ORACLE"]
args = sys.argv[1:]
with open(os.path.join(state, "r2.jsonl"), "a") as f:
    f.write(json.dumps(args) + "\n")
try:
    with open(os.path.join(state, "r2.json")) as f:
        mode = json.load(f)
except FileNotFoundError:
    mode = {}
def stored(key):
    return os.path.join(state, "bucket", key)
if len(args) == 2 and args[0] == "exists":
    if "exists_status" in mode:
        print("r2: the bucket did not answer")
        sys.exit(mode["exists_status"])
    sys.exit(0 if os.path.isfile(stored(args[1])) else 1)
if len(args) == 3 and args[0] == "put":
    if mode.get("put_fails"):
        print("r2: refusing to upload: the 30-day lifecycle rule could not be confirmed (HTTP 500)")
        sys.exit(1)
    os.makedirs(os.path.dirname(stored(args[2])), exist_ok=True)
    shutil.copyfile(args[1], stored(args[2]))
    sys.exit(0)
sys.exit(2)
"""

PNG = b"\x89PNG\r\n\x1a\n"


def digest(data):
    return hashlib.sha256(data).hexdigest()


class DaemonCase(test_run.OracleRunCase):
    def setUp(self):
        super().setUp()
        self.main = self.root
        for relative in ("harness/oracle-daemon", "harness/oracle-request", "harness/env.sh", "harness/target_modules.py",
                         "harness/optional_libraries.py", "oracle/run.sh", "oracle/OracleHost/run.py"):
            os.makedirs(os.path.dirname(os.path.join(self.main, relative)), exist_ok=True)
            shutil.copy(os.path.join(REPO, relative), os.path.join(self.main, relative))
        shutil.copytree(os.path.join(REPO, "oracle", "OracleHost", "Sources"), os.path.join(self.main, "oracle", "OracleHost", "Sources"))
        for name in ("judge.py", "compare.py"):  # the reader of the lists of passing probes (ADR-0059)
            self.write("tools/comparator/" + name, self.read(os.path.join(REPO, "tools", "comparator", name)))
        self.write("toolchain/SWIFT_VERSION", self.read(os.path.join(REPO, "toolchain", "SWIFT_VERSION")))
        self.write(".gitignore", b".worktrees/\noracle/results/\noracle/cache/\noracle/queue/\nharness/state/\n")
        self.write("tools/r2", FAKE_R2.encode())
        os.chmod(os.path.join(self.main, "tools", "r2"), 0o755)
        self.write_pin()
        for tree in ("probes", HELD):  # git keeps no empty directory, and a set without probes is one
            self.write("conformance/%s/.gitkeep" % tree, b"")
        with open(os.path.join(self.bin, "ssh"), "w") as f:
            f.write(FAKE_SSH)
        os.chmod(os.path.join(self.bin, "ssh"), 0o755)
        self.mac = os.path.join(self.tmp, "mac")
        self.environment = dict(os.environ)
        for name in list(self.environment):
            if name.startswith("GIT_") or name.startswith("R2_") or name == "SIMCTL_CHILD_TZ":
                del self.environment[name]
        # Keep the pinned compiler available to gen-registry when HOME moves into the fixture.
        toolchains = os.environ.get("NASHI_TOOLCHAIN_DIR") or os.path.expanduser("~/.local/toolchains")
        self.environment["NASHI_TOOLCHAIN_DIR"] = os.path.abspath(toolchains)
        os.makedirs(os.path.join(self.tmp, "home"))
        self.environment.update({"PATH": self.bin + os.pathsep + self.environment["PATH"], "FAKE_ORACLE": self.state,
                                 "HOME": os.path.join(self.tmp, "home"), "ORACLE_HOST": "fake-mac", "ORACLE_REPO_DIR": self.mac,
                                 "NASHI_ORACLE_RETRY_SECONDS": "0.3"})
        self.git(self.main, "init", "-q", "-b", "main")
        self.git(self.main, "add", "-A")
        self.git(self.main, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "core.hooksPath=/dev/null", "commit", "-q", "-m", "base")
        self.addCleanup(self.stop_daemon)
        self.root = self.worktree("shard-0")

    def git(self, cwd, *arguments):
        done = subprocess.run(["git", "-C", cwd] + list(arguments), env=self.environment, capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, "git %s: %s%s" % (" ".join(arguments), done.stdout, done.stderr))

    def worktree(self, name):
        path = os.path.join(self.main, ".worktrees", name)
        self.git(self.main, "worktree", "add", "-q", "-b", name, path, "main")
        return path

    def write_pin(self):
        self.write("oracle/ORACLE_ENV.json", json.dumps(self.pin, indent=2).encode())
        with open(os.path.join(self.root, "oracle", "ORACLE_ENV.json"), "rb") as f:
            return digest(f.read())

    def stop_daemon(self):
        try:
            with open(os.path.join(self.main, "harness", "state", "oracle.lock")) as f:
                pid = int(f.read())
        except (OSError, ValueError):
            return
        try:
            os.killpg(pid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass

    def end(self, process):
        process.kill()
        process.wait()

    def ask(self, *arguments, worktree=None, timeout=HANG_LIMIT):
        with open(os.path.join(self.state, "machine.json"), "w") as f:
            json.dump(self.machine, f)
        worktree = worktree or self.root
        done = subprocess.run([os.path.join(worktree, "harness", "oracle-request"), "--timeout", str(timeout)] + list(arguments),
                              cwd=worktree, stdin=subprocess.DEVNULL, capture_output=True, env=self.environment, timeout=timeout + HANG_LIMIT)
        self.stderr = done.stderr.decode()
        self.stdout = done.stdout.decode()
        try:
            self.result = self.public = json.loads(self.stdout)
        except ValueError:
            self.fail("no result on standard output (status %d): %r\n%s%s" % (done.returncode, done.stdout[:500], self.stderr, self.daemon_log()))
        if "holdout_result" in self.public:
            # oracle/README.md, "Result": the result of a job that names a holdout probe is there.
            with open(os.path.join(self.main, self.public["holdout_result"])) as f:
                self.result = json.load(f)
        return done.returncode

    def request(self, *arguments, **changed):
        """harness/oracle-request with these variables changed; for requests that print no result."""
        started = time.monotonic()
        done = subprocess.run([os.path.join(self.root, "harness", "oracle-request"), "--timeout", str(HANG_LIMIT)] + list(arguments), cwd=self.root,
                              stdin=subprocess.DEVNULL, capture_output=True, env=dict(self.environment, **changed), timeout=2 * HANG_LIMIT)
        self.elapsed = time.monotonic() - started
        return done

    def daemon_log(self):
        try:
            with open(os.path.join(self.main, "harness", "state", "oracle-daemon.log")) as f:
                return f.read()
        except OSError:
            return ""

    def probe_entry(self, identifier):
        found = [p for p in self.result["probes"] if p["id"] == identifier]
        self.assertEqual(len(found), 1, self.result)
        return found[0]

    def golden_file(self, identifier, held=False, worktree=None):
        return os.path.join(worktree or self.root, self.golden(identifier, held))

    def read(self, path):
        with open(path, "rb") as f:
            return f.read()

    def lines(self, name):
        try:
            with open(os.path.join(self.state, name)) as f:
                return [json.loads(line) for line in f]
        except FileNotFoundError:
            return []

    def sent(self):
        """How many times a tree was put on the Mac."""
        return len([c for c in self.lines("ssh.jsonl") if "tar -xf - -C tree" in c["command"]])

    def wait_for(self, condition, what, seconds=HANG_LIMIT):
        deadline = time.monotonic() + seconds
        while not condition():
            if time.monotonic() > deadline:
                self.fail("%s did not happen within %ds\n%s" % (what, seconds, self.daemon_log()))
            time.sleep(0.1)

    def queued(self):
        return sorted(name for name in os.listdir(os.path.join(self.main, "oracle", "queue")) if name.endswith(".json"))

    def files(self, top, suffix):
        found = []
        for base, _, names in os.walk(top):
            found.extend(os.path.join(base, name) for name in names if name.lower().endswith(suffix))
        return sorted(found)

    def cache_entry(self, identifier, source, environment, held=False):
        """The entry's path, by the formula of oracle/README.md ("Cache")."""
        key = digest(json.dumps([1, identifier, source, environment]).encode())
        directory = os.path.join("conformance", "goldens", "_" + HELD) if held else "results"
        return os.path.join(self.main, "oracle", "cache", directory, key + ".json")

    def manual_job(self, job):
        """Queues a job as written and has the daemon started by a ping; returns the job's result."""
        queue = os.path.join(self.main, "oracle", "queue")
        os.makedirs(queue, exist_ok=True)
        with open(os.path.join(queue, job["id"] + ".json"), "w") as f:
            json.dump(job, f)
        self.assertEqual(self.ask("--kind", "ping"), 0, self.stderr)
        with open(os.path.join(self.main, "oracle", "results", job["id"] + ".json")) as f:
            return json.load(f)

    def fake_run(self, report, status, script=""):
        """Replaces the worktree's oracle/run.sh by one that prints this report."""
        report = dict({"report": 1, "error": None, "exit": status, "oracle_env_sha256": None, "probes": []}, **report)
        path = os.path.join(self.root, "oracle", "run.sh")
        with open(path, "w") as f:
            f.write("#!/bin/bash\n%s\ncat <<'NASHI_EOF'\n%s\nNASHI_EOF\nexit %d\n" % (script, json.dumps(report), status))
        os.chmod(path, 0o755)


class Goldens(DaemonCase):
    def test_goldens_of_both_sets_are_written_into_the_worktree_that_asked(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/kept", held=True)
        self.probe("Foundation/Data/not_asked")
        self.assertEqual(self.ask(b, a), 0, self.stderr + self.daemon_log())
        environment = digest(self.read(os.path.join(self.root, "oracle", "ORACLE_ENV.json")))
        self.assertEqual(self.result["ok"], True)
        self.assertEqual(self.result["exit"], 0)
        self.assertIsNone(self.result["error"])
        self.assertEqual(self.result["result"], 1)
        self.assertEqual(self.result["kind"], "run")
        self.assertEqual(self.result["oracle_env_sha256"], environment)
        self.assertEqual([p["id"] for p in self.result["probes"]], [a, b])
        for identifier, held in ((a, False), (b, True)):
            self.assertEqual(self.read(self.golden_file(identifier, held)), document(identifier, self.sources[identifier], 1))
            self.assertEqual(self.probe_entry(identifier), {
                "id": identifier, "holdout": held, "source_sha256": self.sources[identifier], "status": "golden", "detail": "",
                "cached": False, "screenshots": [], "golden": self.golden(identifier, held)})
        self.assertEqual(self.files(os.path.join(self.root, "conformance", "goldens"), ".json"),
                         sorted([self.golden_file(a), self.golden_file(b, True)]))
        self.assertFalse(os.path.exists(os.path.join(self.main, "conformance", "goldens")))
        self.assertFalse(os.path.exists(os.path.join(self.root, "conformance", "quarantine.txt")))

    def test_the_mac_gets_the_sources_of_the_worktree_and_keeps_no_golden(self):
        a = self.probe("Foundation/Data/count")
        self.assertFalse(os.path.exists(os.path.join(self.main, "conformance", "probes", a + ".swift")))
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(digest(self.read(os.path.join(self.mac, "tree", "conformance", "probes", a + ".swift"))), self.sources[a])
        self.assertEqual({c["host"] for c in self.lines("ssh.jsonl")}, {"fake-mac"})
        self.assertFalse(os.path.exists(os.path.join(self.mac, "out")))
        self.assertFalse(os.path.exists(os.path.join(self.mac, "work", "shots")))

    def test_there_is_one_queue_and_one_daemon_for_all_worktrees(self):
        a = self.probe("Foundation/Data/count")
        other = self.worktree("shard-1")
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        with open(os.path.join(self.main, "harness", "state", "oracle.lock")) as f:
            first = int(f.read())
        self.assertEqual(self.ask("--kind", "ping", worktree=other), 0, self.stderr)
        with open(os.path.join(self.main, "harness", "state", "oracle.lock")) as f:
            self.assertEqual(int(f.read()), first)
        os.kill(first, 0)
        self.assertEqual(len(os.listdir(os.path.join(self.main, "oracle", "results"))), 2)
        for worktree in (self.root, other):
            self.assertFalse(os.path.exists(os.path.join(worktree, "oracle", "results")))
            self.assertFalse(os.path.exists(os.path.join(worktree, "harness", "state")))
            self.assertEqual(os.listdir(os.path.join(worktree, "oracle")).count("queue"), 0)

    def test_a_quarantined_probe_gets_a_line_and_no_golden(self):
        a = self.probe("Foundation/Data/count")
        q = self.probe("Foundation/Data/unstable")
        self.machine["probes"] = {q: {"values": [1, 2, 1]}}
        self.assertEqual(self.ask(a, q), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.result["ok"], False)
        self.assertEqual(self.probe_entry(q)["status"], "quarantined")
        self.assertNotIn("golden", self.probe_entry(q))
        self.assertEqual(self.read(os.path.join(self.root, "conformance", "quarantine.txt")).decode(), "%s oracle: 3 runs did not agree\n" % q)
        self.assertFalse(os.path.lexists(self.golden_file(q)))
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))

    def test_a_build_error_a_crash_and_a_timeout_come_back_with_their_logs(self):
        b = self.probe("Foundation/Data/wrong_name")
        c = self.probe("Foundation/Data/crashes")
        t = self.probe("Foundation/Data/hangs")
        self.machine["build_errors"] = {b: "cannot find 'y' in scope"}
        self.machine["probes"] = {c: {"crash_on": [1]}, t: {"timeout_on": [1]}}
        self.assertEqual(self.ask(b, c, t), 1, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]}, {b: "build_error", c: "crash", t: "timeout"})
        self.assertIn("cannot find 'y' in scope", self.probe_entry(b)["detail"])
        self.assertIn("boom in %s" % c, self.probe_entry(c)["detail"])
        self.assertEqual(self.files(os.path.join(self.root, "conformance"), ".json"), [])

    def test_a_disagreeing_environment_stops_the_job_with_status_3(self):
        a = self.probe("Foundation/Data/count")
        self.machine["xcodebuild"] = "Xcode 26.4\nBuild version 17E100"
        self.assertEqual(self.ask(a), 3, self.stderr + self.daemon_log())
        self.assertEqual(self.result["exit"], 3)
        self.assertIn("26.4", self.result["error"])
        self.assertEqual(self.probe_entry(a)["status"], "error")
        self.assertFalse(os.path.lexists(self.golden_file(a)))
        self.assertEqual(self.launches(), [])
        self.machine = json.loads(json.dumps(test_run.MACHINE))
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["cached"], False)
        self.assertEqual(len(self.launches()), 3)

    def test_repeated_build_failure_stop_is_returned_to_the_requester(self):
        for held in (False, True):
            with self.subTest(held=held):
                ids = [self.probe("Foundation/Data/%s%02d" % ("second" if held else "first", n),
                                  held=held) for n in range(21)]
                self.machine["build_errors"] = {i: "same compiler failure" for i in ids}
                self.assertEqual(self.ask(*ids), 4, self.stderr + self.daemon_log())
                message = "20 consecutive probes failed to build with the same message:\nerror: same compiler failure\nnote: declared here"
                self.assertIs(self.result["repeated_failure"], True)
                self.assertIs(self.public["repeated_failure"], True)
                self.assertEqual(self.result["error"], message)
                self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]},
                                 {i: "build_error" if n < 20 else "error" for n, i in enumerate(ids)})
                if held:
                    self.assertEqual(self.public["error"], "the job stopped; why is in the result " + self.public["holdout_result"])
                    self.assertEqual(self.public["probes"], [])
                else:
                    self.assertEqual(self.public["error"], message)


class Cache(DaemonCase):
    def test_the_same_source_in_the_same_environment_is_not_run_twice(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/kept", held=True)
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.sent(), len(self.launches())), (1, 3))
        os.remove(self.golden_file(a))
        c = self.probe("Foundation/Data/later")
        self.assertEqual(self.ask(a, b, c), 0, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["cached"] for p in self.result["probes"]}, {a: True, b: True, c: False})
        self.assertEqual(self.probe_entry(a)["golden"], self.golden(a))
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        with open(os.path.join(self.state, "counts.json")) as f:
            self.assertEqual(json.load(f), {a: 3, b: 3, c: 3})
        self.assertEqual(self.read(os.path.join(self.mac, "tree", "oracle", "job-ids.txt")).decode(), c + "\n")
        self.assertEqual(self.ask(a, b, c), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.sent(), len(self.launches())), (2, 6))

    def test_the_keychain_variant_is_in_the_key_of_a_listed_area_and_no_other(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Security/GenericPasswords/add")
        environment = self.write_pin()
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        ordinary = self.cache_entry(a, self.sources[a], environment)
        self.assertTrue(os.path.isfile(ordinary))
        old = self.cache_entry(b, self.sources[b], environment)
        variant = os.path.join(os.path.dirname(old), digest(json.dumps([1, b, self.sources[b], environment, "keychain"]).encode()) + ".json")
        self.assertTrue(os.path.isfile(variant))
        self.assertFalse(os.path.lexists(old))
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["cached"] for p in self.result["probes"]}, {a: True, b: True})
        # The same answer under the key of the ordinary host is one of the old host: asked again.
        os.rename(variant, old)
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["cached"] for p in self.result["probes"]}, {a: True, b: False})
        self.assertTrue(os.path.isfile(variant))
        self.assertTrue(os.path.isfile(old))

    def test_an_answer_of_the_other_host_than_the_daemon_asked_for_is_refused(self):
        b = self.probe("Security/GenericPasswords/add")
        path = os.path.join(self.root, "oracle", "OracleHost", "run.py")
        with open(path) as f:
            source = f.read()
        self.assertIn('KEYCHAIN_AREAS = ("Security/GenericPasswords",)', source)
        with open(path, "w") as f:  # a worktree whose run has another list than the daemon's
            f.write(source.replace('KEYCHAIN_AREAS = ("Security/GenericPasswords",)', "KEYCHAIN_AREAS = ()"))
        self.assertNotEqual(self.ask(b), 0)
        self.assertIn("the keychain host was asked for", json.dumps(self.result))
        self.assertFalse(os.path.lexists(self.golden_file(b)))

    def test_a_cached_result_is_written_into_another_worktree_that_asks(self):
        a = self.probe("Foundation/Data/count")
        q = self.probe("Foundation/Data/unstable")
        self.machine["probes"] = {q: {"values": [1, 2, 1]}}
        self.assertEqual(self.ask(a, q), 1, self.stderr + self.daemon_log())
        other = self.worktree("shard-1")
        for identifier in (a, q):
            path = os.path.join(other, "conformance", "probes", identifier + ".swift")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            shutil.copy(os.path.join(self.root, "conformance", "probes", identifier + ".swift"), path)
        with open(os.path.join(other, "conformance", "quarantine.txt"), "w") as f:
            f.write("# kept\n")
        self.assertEqual(self.ask(q, a, worktree=other), 1, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: (p["status"], p["cached"]) for p in self.result["probes"]}, {a: ("golden", True), q: ("quarantined", True)})
        self.assertEqual(self.read(self.golden_file(a, worktree=other)), document(a, self.sources[a], 1))
        self.assertEqual(self.read(os.path.join(other, "conformance", "quarantine.txt")).decode(), "# kept\n%s oracle: 3 runs did not agree\n" % q)
        self.assertEqual((self.sent(), len(self.launches())), (1, 3))

    def test_a_build_error_is_cached_too(self):
        b = self.probe("Foundation/Data/wrong_name")
        self.machine["build_errors"] = {b: "cannot find 'y' in scope"}
        self.assertEqual(self.ask(b), 1, self.stderr + self.daemon_log())
        builds = len(self.builds())
        self.assertEqual(self.ask(b), 1, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(b)["status"], self.probe_entry(b)["cached"]), ("build_error", True))
        self.assertIn("cannot find 'y' in scope", self.probe_entry(b)["detail"])
        self.assertEqual((self.sent(), len(self.builds())), (1, builds))

    def test_a_build_error_without_an_area_digest_is_rebuilt_and_replaced(self):
        a = self.probe("Foundation/Data/broken")
        self.machine["build_errors"] = {a: "cannot find 'y' in scope"}
        self.assertEqual(self.ask(a), 1, self.stderr)
        path = self.cache_entry(a, self.sources[a], self.result["oracle_env_sha256"])
        entry = json.loads(self.read(path))
        self.assertEqual(entry["status"], "build_error")
        sources = [["conformance/probes/%s.swift" % a, self.sources[a]]]
        self.assertEqual(entry.pop("area_sha256", None), digest(json.dumps(sources).encode()))
        with open(path, "w") as f:
            json.dump(entry, f)

        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual((self.probe_entry(a)["status"], self.probe_entry(a)["cached"], self.sent()), ("build_error", False, 2))
        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual((self.probe_entry(a)["status"], self.probe_entry(a)["cached"], self.sent()), ("build_error", True, 2))

    def test_a_build_error_tracks_public_probes_even_outside_the_request(self):
        a = self.probe("Foundation/Data/broken")
        self.machine["build_errors"] = {a: "cannot find 'y' in scope"}
        self.assertEqual(self.ask(a), 1, self.stderr)
        self.probe("Foundation/DataOther/other")
        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual((self.probe_entry(a)["cached"], self.sent()), (True, 1))

        other = self.probe("Foundation/Data/other")
        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual((self.probe_entry(a)["cached"], self.sent()), (False, 2))
        os.remove(os.path.join(self.root, "conformance", "probes", other + ".swift"))
        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual((self.probe_entry(a)["cached"], self.sent()), (False, 3))

    def test_area_changes_preserve_all_other_cached_outcomes(self):
        good = self.probe("Foundation/Data/count")
        unstable = self.probe("Foundation/Data/unstable")
        crash = self.probe("Foundation/Data/crashes")
        timeout = self.probe("Foundation/Data/hangs")
        self.machine["probes"] = {unstable: {"values": [1, 2, 1]}, crash: {"crash_on": [1]}, timeout: {"timeout_on": [1]}}
        statuses = {good: "golden", unstable: "quarantined", crash: "crash", timeout: "timeout"}
        self.assertEqual(self.ask(*statuses), 1, self.stderr)
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]}, statuses)
        self.probe("Foundation/Data/later", held=True)
        self.assertEqual(self.ask(*statuses), 1, self.stderr)
        self.assertEqual({p["id"]: (p["status"], p["cached"]) for p in self.result["probes"]},
                         {identifier: (status, True) for identifier, status in statuses.items()})
        self.assertEqual(self.sent(), 1)

    def test_another_source_or_another_environment_is_run_again(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        first = self.sources[a]
        source = self.read(os.path.join(self.root, "conformance", "probes", a + ".swift")) + b"// changed\n"
        self.write("conformance/probes/%s.swift" % a, source)
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertNotEqual(digest(source), first)
        self.assertEqual((self.probe_entry(a)["cached"], self.probe_entry(a)["source_sha256"]), (False, digest(source)))
        self.assertEqual(self.read(self.golden_file(a)), document(a, digest(source), 1))
        self.assertEqual(len(self.launches()), 6)
        before = self.result["oracle_env_sha256"]
        self.pin["pinned_on"] = "2026-12-01"
        environment = self.write_pin()
        self.assertNotEqual(environment, before)
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(a)["cached"], self.result["oracle_env_sha256"]), (False, environment))
        self.assertEqual(len(self.launches()), 9)

    def test_an_entry_is_where_and_what_the_readme_says(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/kept", held=True)
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        environment = self.result["oracle_env_sha256"]
        paths = [self.cache_entry(a, self.sources[a], environment), self.cache_entry(b, self.sources[b], environment, held=True)]
        self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ""), sorted(paths))
        for path, identifier, held in ((paths[0], a, False), (paths[1], b, True)):
            self.assertEqual(json.loads(self.read(path)), {
                "cache": 1, "detail": "", "document": document(identifier, self.sources[identifier], 1).decode(), "holdout": held,
                "id": identifier, "oracle_env_sha256": environment, "screenshots": [], "source_sha256": self.sources[identifier], "status": "golden"})

    def test_an_entry_that_cannot_be_used_fails_its_probe_and_is_not_run_over(self):
        a = self.probe("Foundation/Data/count")
        b = self.probe("Foundation/Data/other")
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        environment = self.result["oracle_env_sha256"]
        path = self.cache_entry(a, self.sources[a], environment)
        good = self.read(path)
        entry = json.loads(good)

        def garbage():
            with open(path, "w") as f:
                f.write("{")

        def link():
            os.symlink(self.cache_entry(b, self.sources[b], environment), path)

        def directory():
            os.mkdir(path)

        def of_another_probe():
            shutil.copy(self.cache_entry(b, self.sources[b], environment), path)

        def of_another_document():
            with open(path, "w") as f:
                json.dump(dict(entry, document=document(a, "0" * 64, 1).decode()), f)

        def of_a_status_the_cache_does_not_hold():
            with open(path, "w") as f:
                json.dump(dict(entry, status="error"), f)

        for spoil in (garbage, link, directory, of_another_probe, of_another_document, of_a_status_the_cache_does_not_hold):
            with self.subTest(spoil.__name__):
                os.remove(path)
                os.remove(self.golden_file(a))
                spoil()
                self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
                self.assertEqual(self.probe_entry(a)["status"], "error")
                self.assertRegex(self.probe_entry(a)["detail"], r"remove oracle/cache/results/[0-9a-f]{64}\.json to run the probe again")
                self.assertFalse(os.path.lexists(self.golden_file(a)))
                self.assertEqual(self.sent(), 1)
                if os.path.isdir(path) and not os.path.islink(path):
                    os.rmdir(path)
                    with open(path, "wb") as f:
                        f.write(good)
                with open(self.golden_file(a), "wb") as f:
                    f.write(b"placeholder for the next round\n")
        os.remove(path)
        with open(path, "wb") as f:
            f.write(good)
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))

    def test_a_golden_that_cannot_be_written_is_an_error_and_is_written_when_asked_again(self):
        a = self.probe("Foundation/Data/count")
        with open(os.path.join(self.root, "conformance", "goldens"), "w") as f:
            f.write("in the way\n")
        self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["status"], "error")
        self.assertIn("the golden cannot be written", self.probe_entry(a)["detail"])
        self.assertNotIn("golden", self.probe_entry(a))
        self.assertEqual(self.read(os.path.join(self.root, "conformance", "goldens")), b"in the way\n")
        os.remove(os.path.join(self.root, "conformance", "goldens"))
        # What the Mac observed is kept; only the write into the worktree is done again.
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["cached"], True)
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        self.assertEqual(len(self.launches()), 3)

    def test_no_golden_is_written_when_the_quarantine_list_cannot_be(self):
        a = self.probe("Foundation/Data/count")
        q = self.probe("Foundation/Data/unstable")
        self.machine["probes"] = {q: {"values": [1, 2, 1]}}
        elsewhere = os.path.join(self.tmp, "elsewhere.txt")
        with open(elsewhere, "w") as f:
            f.write("")
        os.symlink(elsewhere, os.path.join(self.root, "conformance", "quarantine.txt"))
        self.assertEqual(self.ask(a, q), 4, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]}, {a: "error", q: "error"})
        self.assertIn("quarantine list cannot be appended to", self.probe_entry(a)["detail"])
        self.assertFalse(os.path.lexists(self.golden_file(a)))
        self.assertEqual(self.read(elsewhere), b"")


class HostProbe(DaemonCase):
    """oracle/README.md, "The keychain": one probe of the request, run by the keychain host."""
    IDENTIFIER = "Security/GenericPasswords/hostRecording"

    def source(self):
        path = os.path.join(self.tmp, "recording.swift")
        with open(path, "w") as f:
            f.write("import ProbeKit\nfunc probe_Security_GenericPasswords_hostRecording(_ r: Recorder) {}\n")
        return path

    def test_the_probe_is_run_by_the_keychain_host_and_nothing_is_written(self):
        other = self.probe("Security/GenericPasswords/add")  # a probe of the worktree is not sent
        path = self.source()
        self.assertEqual(self.ask("--kind", "host-probe", "--app-source", path), 0, self.stderr + self.daemon_log())
        digest_of_source = digest(self.read(path))
        self.assertEqual(self.result["source_sha256"], digest_of_source)
        self.assertEqual(self.result["document"], json.loads(document(self.IDENTIFIER, digest_of_source, 1)))
        links = [c["args"] for c in self.calls("xcrun", "--sdk", "iphonesimulator", "swiftc") if "__entitlements" in c["args"]]
        self.assertEqual(len(links), 1)
        self.assertEqual([os.path.basename(s) for s in links[0] if "/conformance/" in s], ["hostRecording.swift"])
        self.assertEqual(len(self.launches()), 3)
        self.assertEqual(len(self.calls("xcrun", "simctl", "keychain")), 3)
        for identifier in (self.IDENTIFIER, other):
            self.assertFalse(os.path.lexists(self.golden_file(identifier)))
        self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ".json"), [])

    def test_a_probe_without_a_golden_fails_the_job(self):
        self.machine["probes"] = {self.IDENTIFIER: {"crash_on": [1, 2, 3]}}
        self.assertEqual(self.ask("--kind", "host-probe", "--app-source", self.source()), 4, self.stderr + self.daemon_log())
        self.assertIn("no golden (crash)", self.result["error"])

    def test_an_answer_of_the_ordinary_host_fails_the_job(self):
        path = os.path.join(self.root, "oracle", "OracleHost", "run.py")
        with open(path) as f:
            source = f.read()
        self.assertIn("self.keychain = area_of(identifier) in KEYCHAIN_AREAS", source)
        with open(path, "w") as f:
            f.write(source.replace("self.keychain = area_of(identifier) in KEYCHAIN_AREAS", "self.keychain = False"))
        self.assertEqual(self.ask("--kind", "host-probe", "--app-source", self.source()), 4, self.stderr + self.daemon_log())
        self.assertIn("not in the keychain host", self.result["error"])


class OtherSet(DaemonCase):
    """oracle/OracleHost/README.md, "What is written": the daemon writes through run.write_golden, so
    a public probe moved out of the holdout gets its golden in place of the holdout golden of its id,
    and a holdout probe still gets none beside a public golden."""

    REPLACED = "the golden of an earlier run for the same id in the other set of probes was replaced by this run's golden"

    def leave(self, path, body=b"of an earlier run\n"):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(body)

    def test_a_moved_public_probe_replaces_the_holdout_golden_of_its_id_also_from_the_cache(self):
        a = self.probe("Foundation/Data/moved")
        b = self.probe("Foundation/Data/steady")
        stale = self.golden_file(a, True)
        self.leave(stale)
        self.assertEqual(self.ask(a, b), 0, self.stderr + self.daemon_log())
        self.assertNotIn("holdout_result", self.public)
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]}, {a: "golden", b: "golden"})
        self.assertEqual(self.probe_entry(a)["detail"], self.REPLACED)
        self.assertEqual(self.probe_entry(b)["detail"], "")
        self.assertEqual(self.probe_entry(a)["golden"], self.golden(a))
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        self.assertFalse(os.path.lexists(stale))
        self.assertNotIn("_" + HELD, self.stdout)
        # Replayed from the cache, the outcome of three runs that agreed for this source, it does the same.
        os.remove(self.golden_file(a))
        self.leave(stale)
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(a)["cached"], self.probe_entry(a)["detail"]), (True, self.REPLACED))
        self.assertFalse(os.path.lexists(stale))
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        self.assertEqual(len(self.launches()), 3)

    def test_what_stays_as_it_was(self):
        with self.subTest("a holdout probe beside a public golden of its id"):
            h = self.probe("Foundation/Data/held_now", held=True)
            public = self.golden_file(h)
            self.leave(public)
            self.assertEqual(self.ask(h), 4, self.stderr + self.daemon_log())
            self.assertEqual(self.probe_entry(h)["status"], "error")
            self.assertIn("%s: a golden of an earlier run is there for the same id in the other set" % public, self.probe_entry(h)["detail"])
            self.assertEqual(self.read(public), b"of an earlier run\n")
            self.assertFalse(os.path.lexists(self.golden_file(h, True)))
        with self.subTest("a moved probe the oracle quarantines"):
            q = self.probe("Foundation/Data/moved_unstable")
            stale = self.golden_file(q, True)
            self.leave(stale)
            self.machine["probes"] = {q: {"values": [1, 2, 1]}}
            self.assertEqual(self.ask(q), 4, self.stderr + self.daemon_log())
            self.assertEqual(self.probe_entry(q)["status"], "error")
            self.assertEqual(self.read(stale), b"of an earlier run\n")
            self.assertFalse(os.path.lexists(self.golden_file(q)))
        with self.subTest("a moved probe that crashes"):
            c = self.probe("Foundation/Data/moved_crash")
            stale = self.golden_file(c, True)
            self.leave(stale)
            self.machine["probes"] = {c: {"crash_on": [1]}}
            self.assertEqual(self.ask(c), 1, self.stderr + self.daemon_log())
            self.assertEqual(self.probe_entry(c)["status"], "crash")
            self.assertEqual(self.read(stale), b"of an earlier run\n")
        with self.subTest("a probe not asked for"):
            n = self.probe("Foundation/Data/moved_not_asked")
            stale = self.golden_file(n, True)
            self.leave(stale)
            s = self.probe("Foundation/Data/asked")
            self.assertEqual(self.ask(s), 0, self.stderr + self.daemon_log())
            self.assertEqual(self.read(stale), b"of an earlier run\n")

    def test_a_holdout_golden_behind_a_link_is_not_removed_and_the_result_is_held_back(self):
        a = self.probe("Foundation/Data/moved")
        elsewhere = os.path.join(self.tmp, "elsewhere.json")
        self.leave(elsewhere)
        stale = self.golden_file(a, True)
        os.makedirs(os.path.dirname(stale))
        os.symlink(elsewhere, stale)
        self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
        self.assertIn("holdout_result", self.public)
        self.assertNotIn("_" + HELD, self.stdout)
        self.assertEqual(self.probe_entry(a)["status"], "error")
        self.assertIn("%s: in the place of the golden of the same id in the other set of probes and not a regular file" % stale,
                      self.probe_entry(a)["detail"])
        self.assertTrue(os.path.islink(stale))
        self.assertEqual(self.read(elsewhere), b"of an earlier run\n")
        self.assertFalse(os.path.lexists(self.golden_file(a)))


class ChangedProbe(DaemonCase):
    """ADR-0059, oracle/OracleHost/README.md "What is written": a probe edited after its golden whose
    three runs now disagree is quarantined, and the golden of the earlier source goes, unless a list
    of passing probes names it, the golden is of this same source or says of none, or the golden
    is in the other set. Each refusal fails its own probe only."""

    CHANGED = "the golden of an earlier oracle run, made from another source of this probe, was removed; this source has no golden (ADR-0059)"
    LINE = "%s oracle: 3 runs did not agree"

    def goldened_then_edited(self, identifier, held=False):
        """A probe with the golden of its first source, edited since, whose runs now disagree."""
        self.probe(identifier, held)
        self.assertEqual(self.ask(identifier), 0, self.stderr + self.daemon_log())
        first = self.read(self.golden_file(identifier, held))
        path = os.path.join(self.root, "conformance", HELD if held else "probes", identifier + ".swift")
        source = self.read(path) + b"// the record changed\n"
        self.write(os.path.relpath(path, self.root), source)
        self.sources[identifier] = digest(source)
        # The stand-in host counts a probe's launches across jobs: the first job's three agreed.
        self.machine.setdefault("probes", {})[identifier] = {"values": [1, 1, 1, 1, 2, 1]}
        return first

    def quarantine_text(self, worktree=None, held=False):
        path = os.path.join(worktree or self.root, "conformance", *((["goldens", "_" + HELD] if held else []) + ["quarantine.txt"]))
        return self.read(path).decode() if os.path.lexists(path) else None

    def test_the_golden_of_the_earlier_source_goes_and_the_line_is_appended_in_both_sets(self):
        for held, identifier in ((False, "Foundation/Data/edited"), (True, "Foundation/Data/edited_held")):
            with self.subTest(held=held):
                self.goldened_then_edited(identifier, held)
                self.assertEqual(self.ask(identifier), 1, self.stderr + self.daemon_log())
                self.assertEqual(self.probe_entry(identifier)["status"], "quarantined")
                self.assertEqual(self.probe_entry(identifier)["detail"], self.CHANGED + "\nthe 3 runs did not record the same")
                self.assertNotIn("golden", self.probe_entry(identifier))
                self.assertFalse(os.path.lexists(self.golden_file(identifier, held)))
                self.assertFalse(os.path.lexists(self.golden_file(identifier, not held)))
                self.assertEqual(self.quarantine_text(held=held), self.LINE % identifier + "\n")
                self.assertNotIn(identifier + " ", self.quarantine_text(held=not held) or "")
                self.assertEqual("holdout_result" in self.public, held)

    def test_the_replay_from_the_cache_does_the_same_in_another_worktree(self):
        a = "Foundation/Data/edited"
        first = self.goldened_then_edited(a)
        self.assertEqual(self.ask(a), 1, self.stderr + self.daemon_log())
        launches = len(self.launches())
        other = self.worktree("shard-1")
        for relative, data in (("conformance/probes/%s.swift" % a, self.read(os.path.join(self.root, "conformance", "probes", a + ".swift"))),
                               (self.golden(a), first)):
            os.makedirs(os.path.dirname(os.path.join(other, relative)), exist_ok=True)
            with open(os.path.join(other, relative), "wb") as f:
                f.write(data)
        self.assertEqual(self.ask(a, worktree=other), 1, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(a)["status"], self.probe_entry(a)["cached"]), ("quarantined", True))
        self.assertEqual(self.probe_entry(a)["detail"].split("\n")[0], self.CHANGED)
        self.assertFalse(os.path.lexists(self.golden_file(a, worktree=other)))
        self.assertEqual(self.quarantine_text(other), self.LINE % a + "\n")
        self.assertEqual(len(self.launches()), launches)
        # Asked again where the line stands and the golden is gone, the replay changes nothing.
        self.assertEqual(self.ask(a, worktree=other), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["detail"], "the 3 runs did not record the same")
        self.assertEqual(self.quarantine_text(other), self.LINE % a + "\n")

    def test_each_refusal_holds_for_its_own_probe_and_names_it(self):
        listed = "Foundation/Data/listed"
        same = "Foundation/Data/same_source"
        unreadable = "Foundation/Data/no_digest"
        moved = "Foundation/Data/moved_back"
        for identifier in (listed, same, unreadable):
            self.goldened_then_edited(identifier)
        golden = {identifier: self.read(self.golden_file(identifier)) for identifier in (listed, same)}
        with open(os.path.join(self.root, "conformance", "PASSING.txt"), "w") as f:
            f.write(listed + "\n")
        with open(self.golden_file(same), "wb") as f:  # as if an earlier run had agreed for this source
            golden[same] = document(same, self.sources[same], 1)
            f.write(golden[same])
        with open(self.golden_file(unreadable), "wb") as f:
            golden[unreadable] = b'{"probe": "%s", "records": []}\n' % unreadable.encode()
            f.write(golden[unreadable])
        self.probe(moved, held=True)
        public = self.golden_file(moved)
        with open(public, "wb") as f:
            golden[moved] = document(moved, "0" * 64, 1)
            f.write(golden[moved])
        self.machine["probes"][moved] = {"values": [1, 2, 1]}
        edited = "Foundation/Data/edited"
        self.goldened_then_edited(edited)
        plain = self.probe("Foundation/Data/unstable")
        self.machine["probes"][plain] = {"values": [1, 2, 2]}
        steady = self.probe("Foundation/Data/steady")
        self.assertEqual(self.ask(listed, same, unreadable, moved, edited, plain, steady), 4, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]},
                         {listed: "error", same: "error", unreadable: "error", moved: "error", edited: "quarantined", plain: "quarantined",
                          steady: "golden"})
        reasons = {listed: "a list of passing probes names", same: "for this same source", unreadable: "does not name this probe and a source_sha256",
                   moved: "a golden of an earlier run is there for the same id in the other set"}
        for identifier, reason in reasons.items():
            detail = self.probe_entry(identifier)["detail"]
            self.assertTrue(detail.startswith("no quarantine line was appended: "), detail)
            self.assertIn(reason, detail)
            path = public if identifier == moved else self.golden_file(identifier)
            self.assertIn(path, detail)
            self.assertEqual(self.read(path), golden[identifier])
            for other in reasons:
                if other != identifier:
                    self.assertNotIn(other, detail)
        self.assertFalse(os.path.lexists(self.golden_file(moved, True)))
        self.assertFalse(os.path.lexists(self.golden_file(edited)))
        self.assertEqual(self.read(self.golden_file(steady)), document(steady, self.sources[steady], 1))
        self.assertEqual(sorted(self.quarantine_text().splitlines()), sorted([self.LINE % edited, self.LINE % plain]))

    def test_a_public_probe_refused_for_a_holdout_golden_is_named_only_in_the_protected_result(self):
        q = "Foundation/Data/moved_out"
        self.probe(q)
        stale = self.golden_file(q, True)
        os.makedirs(os.path.dirname(stale))
        with open(stale, "wb") as f:
            f.write(document(q, "0" * 64, 1))
        a = self.probe("Foundation/Data/count")
        self.machine["probes"] = {q: {"values": [1, 2, 1]}}
        self.assertEqual(self.ask(q, a), 4, self.stderr + self.daemon_log())
        self.assertIn("holdout_result", self.public)
        self.assertNotIn("_" + HELD, self.stdout)
        self.assertIn(stale, self.probe_entry(q)["detail"])
        self.assertEqual(self.probe_entry(a)["status"], "golden")
        self.assertIsNone(self.quarantine_text())

    def test_unreadable_lists_of_passing_probes_refuse_and_remove_nothing(self):
        a = "Foundation/Data/edited"
        first = self.goldened_then_edited(a)
        with open(os.path.join(self.root, "conformance", "PASSING.txt"), "w") as f:
            f.write("not an id\n")
        self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
        self.assertIn("PASSING.txt:1: 'not' is not a probe id", self.probe_entry(a)["detail"])
        self.assertEqual(self.read(self.golden_file(a)), first)
        self.assertIsNone(self.quarantine_text())


class Screenshots(DaemonCase):
    def setUp(self):
        super().setUp()
        self.a = self.probe("UIKit/UIView/shot")
        self.machine["probes"] = {self.a: {"screenshots": ["main", "detail.v2"]}}

    def keys(self, environment):
        return ["shots/mac/%s/%s/%s/%s.png" % (environment, self.a, self.sources[self.a], key) for key in ("main", "detail.v2")]

    def bucket(self, key):
        return os.path.join(self.state, "bucket", key)

    def images_outside_the_bucket(self):
        return self.files(self.main, ".png") + self.files(self.mac, ".png") + self.files(os.path.join(self.tmp, "home"), ".png")

    def test_screenshots_go_to_the_bucket_under_the_key_of_the_prompt_and_nowhere_else(self):
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        keys = self.keys(self.result["oracle_env_sha256"])
        self.assertEqual(self.probe_entry(self.a)["screenshots"], keys)
        self.assertEqual(self.read(self.bucket(keys[0])), PNG + b"main run 1")
        self.assertEqual(self.read(self.bucket(keys[1])), PNG + b"detail.v2 run 1")
        self.assertEqual(self.files(os.path.join(self.state, "bucket"), ""), sorted(self.bucket(key) for key in keys))
        self.assertEqual(self.images_outside_the_bucket(), [])
        self.assertEqual(os.listdir(os.path.join(self.main, "oracle", "cache", "conformance", HELD, "scratch")), [])
        self.assertEqual(self.read(self.golden_file(self.a)), document(self.a, self.sources[self.a], 1, ["main", "detail.v2"]))
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(self.a)["cached"], self.probe_entry(self.a)["screenshots"]), (True, keys))
        self.assertEqual(len([c for c in self.lines("r2.jsonl") if c[0] == "put"]), 2)

    def test_a_key_that_is_in_the_bucket_is_not_uploaded_again(self):
        environment = digest(self.read(os.path.join(self.root, "oracle", "ORACLE_ENV.json")))
        keys = self.keys(environment)
        os.makedirs(os.path.dirname(self.bucket(keys[0])))
        with open(self.bucket(keys[0]), "wb") as f:
            f.write(b"there already")
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.read(self.bucket(keys[0])), b"there already")
        self.assertEqual([c[2] for c in self.lines("r2.jsonl") if c[0] == "put"], [keys[1]])
        self.assertEqual(self.probe_entry(self.a)["screenshots"], keys)

    def test_a_failed_upload_fails_the_job_keeps_no_image_and_is_captured_again(self):
        with open(os.path.join(self.state, "r2.json"), "w") as f:
            json.dump({"put_fails": True}, f)
        self.assertEqual(self.ask(self.a), 4, self.stderr + self.daemon_log())
        entry = self.probe_entry(self.a)
        self.assertEqual((entry["status"], entry["screenshots"]), ("golden", []))
        self.assertIn("lifecycle rule could not be confirmed", entry["screenshot_error"])
        self.assertEqual(self.read(self.golden_file(self.a)), document(self.a, self.sources[self.a], 1, ["main", "detail.v2"]))
        self.assertEqual(self.images_outside_the_bucket(), [])
        self.assertFalse(os.path.exists(os.path.join(self.state, "bucket")))
        os.remove(os.path.join(self.state, "r2.json"))
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(self.a)["cached"], len(self.launches())), (False, 6))
        self.assertEqual(self.probe_entry(self.a)["screenshots"], self.keys(self.result["oracle_env_sha256"]))
        self.assertNotIn("screenshot_error", self.probe_entry(self.a))
        self.assertEqual(self.images_outside_the_bucket(), [])

    def puts(self):
        return [c[2] for c in self.lines("r2.jsonl") if c[0] == "put"]

    def test_a_cached_screenshot_that_left_the_bucket_is_captured_again(self):
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        keys = self.keys(self.result["oracle_env_sha256"])
        os.remove(self.bucket(keys[1]))  # what the 30-day rule does (PROMPT.md §7.8)
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        entry = self.probe_entry(self.a)
        self.assertEqual((entry["cached"], entry["screenshots"], len(self.launches()), self.sent()), (False, keys, 6, 2))
        self.assertNotIn("screenshot_error", entry)
        self.assertEqual(self.read(self.bucket(keys[1])), PNG + b"detail.v2 run 4")  # of the second three runs
        self.assertEqual(self.puts(), keys + [keys[1]])
        self.assertEqual(self.images_outside_the_bucket(), [])
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.probe_entry(self.a)["cached"], len(self.launches()), self.puts()), (True, 6, keys + [keys[1]]))

    def test_a_bucket_that_cannot_be_asked_is_an_error_and_not_an_absent_key(self):
        self.assertEqual(self.ask(self.a), 0, self.stderr + self.daemon_log())
        keys = self.keys(self.result["oracle_env_sha256"])
        b = self.probe("UIKit/UIView/other_shot")
        self.machine["probes"][b] = {"screenshots": ["main"]}
        for status in (2, 7):
            with self.subTest(status=status):
                with open(os.path.join(self.state, "r2.json"), "w") as f:
                    json.dump({"exists_status": status}, f)
                said = r"^tools/r2 exists could not say whether %s is in the bucket \(status %d\): r2: the bucket did not answer$"
                # Cached: the outcome is kept, nothing runs, and the job fails.
                self.assertEqual(self.ask(self.a), 4, self.stderr + self.daemon_log())
                entry = self.probe_entry(self.a)
                self.assertEqual((entry["status"], entry["cached"], entry["screenshots"]), ("golden", True, []))
                self.assertRegex(entry["screenshot_error"], said % (re.escape(keys[0]), status))
                # New: nothing is uploaded over a key that may be there, and the probe is not cached.
                self.assertEqual(self.ask(b), 4, self.stderr + self.daemon_log())
                entry = self.probe_entry(b)
                self.assertEqual((entry["status"], entry["cached"], entry["screenshots"]), ("golden", False, []))
                self.assertRegex(entry["screenshot_error"], said % (r"shots/mac/[0-9a-f]{64}/%s/%s/main\.png" % (re.escape(b), self.sources[b]), status))
                self.assertEqual(self.puts(), keys)
        os.remove(os.path.join(self.state, "r2.json"))
        launched = len(self.launches())
        self.assertEqual(self.ask(self.a, b), 0, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: p["cached"] for p in self.result["probes"]}, {self.a: True, b: False})
        self.assertEqual((len(self.launches()), len(self.puts())), (launched + 3, 3))


class HeldBack(DaemonCase):
    """PROMPT.md §7.4: what a job says of a holdout probe is only where the hook keeps implementers from reading."""

    MARKER = "zebra_marker_of_the_source"

    def setUp(self):
        super().setUp()
        loader = importlib.machinery.SourceFileLoader("nashi_pretool_hook", os.path.join(REPO, ".claude", "hooks", "pretool.py"))
        spec = importlib.util.spec_from_loader(loader.name, loader)
        hook = importlib.util.module_from_spec(spec)
        loader.exec_module(hook)
        self.kept_from_implementers = hook.HOLDOUT_PATH
        self.k = self.probe("Foundation/Data/kept_apart", held=True)

    def exposed(self, text):
        """The files of the repository and its worktrees that hold the text under a name the hook does not keep from implementers."""
        found = []
        for base, directories, names in os.walk(self.main):
            directories[:] = [name for name in directories if name != ".git"]
            for name in names:
                path = os.path.join(base, name)
                relative = os.path.relpath(path, self.main)
                if os.path.isfile(path) and text.encode() in self.read(path) and not self.kept_from_implementers.search(relative):
                    found.append(relative)
        return found

    def assert_held_back(self, status):
        place = "oracle/results/conformance/%s/%s.json" % (HELD, self.public["id"])
        self.assertEqual(self.public, {
            "ok": False, "exit": status, "probes": [], "result": 1, "id": self.public["id"], "kind": "run", "holdout_result": place,
            "oracle_env_sha256": self.public["oracle_env_sha256"],
            "error": None if self.result["error"] is None else "the job stopped; why is in the result %s" % place})
        self.assertRegex(place, self.kept_from_implementers)
        self.assertEqual(json.loads(self.read(os.path.join(self.main, "oracle", "results", self.public["id"] + ".json"))), self.public)
        self.assertEqual((self.result["id"], self.result["kind"], self.result["exit"], self.result["ok"]), (self.public["id"], "run", status, False))
        for text in (self.MARKER, "kept_apart"):
            self.assertNotIn(text, self.stdout + self.stderr)
            self.assertEqual(self.exposed(text), [])
        self.assertIn(self.MARKER.encode(), self.read(os.path.join(self.main, place)))

    def test_the_diagnostics_of_a_holdout_probe_are_only_where_implementers_do_not_read(self):
        a = self.probe("Foundation/Data/count")
        self.machine["build_errors"] = {self.k: "cannot find '%s' in scope" % self.MARKER}
        self.assertEqual(self.ask(a, self.k), 1, self.stderr + self.daemon_log())
        self.assert_held_back(1)
        self.assertIsNone(self.result["error"])
        self.assertEqual({p["id"]: p["status"] for p in self.result["probes"]}, {a: "golden", self.k: "build_error"})
        self.assertIn("cannot find '%s' in scope" % self.MARKER, self.probe_entry(self.k)["detail"])
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        # From the cache it is the same.
        self.assertEqual(self.ask(self.k), 1, self.stderr + self.daemon_log())
        self.assert_held_back(1)
        self.assertEqual((self.probe_entry(self.k)["cached"], self.sent()), (True, 1))

    def test_redeclaration_is_cached_until_the_other_probe_changes(self):
        a = self.probe("Foundation/Data/count")
        public = "conformance/probes/%s.swift" % a
        base = self.read(os.path.join(self.root, public))
        self.write(public, base + b"func helper() {}\n")
        other = "conformance/%s/%s.swift" % (HELD, self.k)
        original = self.read(os.path.join(self.root, other))
        quoted = "func helper() { let %s = 1 }" % self.MARKER
        self.write(other, original + quoted.encode() + b"\n")
        self.assertEqual(self.ask(a, self.k), 2, self.stderr)
        self.assertRegex(self.result["error"], r"^gen-registry: Foundation/Data: see conformance/holdout/\.[\w-]+\.txt\Z")
        self.assertEqual((self.queued(), self.sent()), ([], 0))

        # An iOS-only clash reaches the daemon and exercises its build-error cache.
        source = base + b"#if os(iOS)\nfunc helper() {}\n#endif\n"
        self.write(public, source)
        self.machine["notes_into"] = {a: [self.k, quoted]}
        self.assertEqual(self.ask(a, self.k), 1, self.stderr)
        failed = self.probe_entry(a)
        self.assertEqual((failed["status"], failed["cached"], failed["source_sha256"]), ("build_error", False, digest(source)))
        self.assertIn("error: invalid redeclaration of 'helper()'", failed["detail"])
        self.assertEqual(failed["detail"].splitlines()[-1], "note: in a %s probe of Foundation/Data (withheld)" % HELD)
        builds = len(self.builds())

        self.assertEqual(self.ask(a), 1, self.stderr)
        self.assertEqual(self.probe_entry(a), dict(failed, cached=True))
        self.assertEqual((self.sent(), len(self.builds())), (1, builds))
        for text in (self.MARKER, self.k.split("/")[-1]):
            self.assertNotIn(text, self.stdout + self.stderr)
            self.assertEqual(self.exposed(text), [])

        self.write(other, original + b"func renamedHelper() {}\n")
        self.assertEqual(self.ask(a), 0, self.stderr)
        self.assertEqual((self.probe_entry(a)["status"], self.probe_entry(a)["cached"], self.sent()), ("golden", False, 2))
        self.assertEqual(self.read(self.golden_file(a)), document(a, digest(source), 1))
        self.assertEqual(self.ask(a), 0, self.stderr)
        self.assertEqual((self.probe_entry(a)["status"], self.probe_entry(a)["cached"], self.sent()), ("golden", True, 2))

    def test_the_quarantine_line_of_a_holdout_probe_is_only_where_implementers_do_not_read(self):
        a = self.probe("Foundation/Data/count")
        q = self.probe("Foundation/Data/unstable")
        self.machine["probes"] = {self.k: {"values": [1, 2, 1]}, q: {"values": [1, 2, 1]}}
        held_list = os.path.join(self.root, "conformance", "goldens", "_" + HELD, "quarantine.txt")
        public_list = os.path.join(self.root, "conformance", "quarantine.txt")
        for cached in (False, True):
            with self.subTest(cached=cached):
                if cached:
                    os.remove(held_list)
                    os.remove(public_list)
                self.assertEqual(self.ask(a, q, self.k), 1, self.stderr + self.daemon_log())
                self.assertIn("holdout_result", self.public)
                self.assertNotIn("kept_apart", self.stdout + self.stderr)
                self.assertEqual(self.exposed("kept_apart"), [])
                self.assertEqual({p["id"]: (p["status"], p["cached"]) for p in self.result["probes"]},
                                 {a: ("golden", cached), q: ("quarantined", cached), self.k: ("quarantined", cached)})
                self.assertRegex(os.path.relpath(held_list, self.root), self.kept_from_implementers)
                self.assertEqual(self.read(held_list).decode(), "%s oracle: 3 runs did not agree\n" % self.k)
                self.assertEqual(self.read(public_list).decode(), "%s oracle: 3 runs did not agree\n" % q)
                self.assertFalse(os.path.lexists(self.golden_file(self.k, True)))

    def test_a_public_probe_the_holdouts_quarantine_list_names_is_refused_only_there(self):
        a = self.probe("Foundation/Data/count")
        listing = os.path.join(self.root, "conformance", "goldens", "_" + HELD, "quarantine.txt")
        os.makedirs(os.path.dirname(listing), exist_ok=True)
        with open(listing, "w") as f:
            f.write(a + " an earlier note\n")
        self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
        self.assertIn("holdout_result", self.public)
        self.assertNotIn("_" + HELD, self.stdout)
        self.assertIn("the golden cannot be written: %s lists %s as quarantined" % (listing, a), self.probe_entry(a)["detail"])
        self.assertFalse(os.path.lexists(self.golden_file(a)))
        self.assertEqual(self.read(listing).decode(), a + " an earlier note\n")

    def test_what_stops_a_job_with_a_holdout_probe_is_only_there_too(self):
        said = "OracleHost does not build: let %s = 1" % self.MARKER
        path = os.path.join(self.root, "oracle", "run.sh")
        coded = base64.b64encode(said.encode()).decode()  # so that the stand-in script does not hold the text itself
        with self.subTest("the run stops with a message"):
            self.fake_run({"error": "@"}, 4)
            with open(path) as f:
                script = f.read()
            self.assertEqual(script.count('"@"'), 1)
            with open(path, "w") as f:
                f.write(script.replace("<<'NASHI_EOF'", "<<NASHI_EOF").replace('"@"', '"$(echo %s | base64 -d)"' % coded))
            self.assertEqual(self.ask(self.k), 4, self.stderr + self.daemon_log())
            self.assert_held_back(4)
            self.assertEqual(self.result["error"], said)
            self.assertEqual(self.probe_entry(self.k)["status"], "error")
        with self.subTest("the run ends without a report"):
            with open(path, "w") as f:
                f.write("#!/bin/bash\necho %s | base64 -d >&2\nexit 9\n" % coded)
            self.assertEqual(self.ask(self.k), 4, self.stderr + self.daemon_log())
            self.assert_held_back(4)
            self.assertRegex(self.result["error"], r"ended with status 9[^\n]*:\n%s$" % re.escape(said))
            self.assertEqual(self.result["probes"], [])

    def test_a_job_without_a_holdout_probe_has_its_result_in_one_place(self):
        a = self.probe("Foundation/Data/count")
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertNotIn("holdout_result", self.public)
        self.assertEqual([p["id"] for p in self.public["probes"]], [a])
        self.assertEqual(os.listdir(os.path.join(self.main, "oracle", "results")), [self.public["id"] + ".json"])
        # A job that stops before its probes are looked up names none.
        self.assertEqual(self.ask("Foundation/Data/absent"), 2, self.stderr + self.daemon_log())
        self.assertNotIn("holdout_result", self.public)
        self.assertRegex(self.public["error"], r"no probe of the worktree has the id Foundation/Data/absent")


class QuotedRoot(DaemonCase):
    def setUp(self):
        real = tempfile.mkdtemp
        with unittest.mock.patch.object(test_run.tempfile, "mkdtemp", lambda prefix: real(prefix="nashi-oracle'test-")):
            super().setUp()
        self.environment["ORACLE_REPO_DIR"] = real(prefix="nashi-oracle-mac-")  # the daemon's commands do not quote it
        self.addCleanup(shutil.rmtree, self.environment["ORACLE_REPO_DIR"], True)

    def test_the_daemon_starts_in_a_repository_whose_path_has_a_quote(self):
        self.assertIn("'", self.main)
        self.assertEqual(self.ask("--kind", "ping"), 0, self.stderr + self.daemon_log())
        self.assertEqual((self.result["ok"], self.result["kind"]), (True, "ping"))


class Starting(DaemonCase):
    """A daemon that cannot start is a failure of the machinery
    (.claude/agents/nashi-implementer.md R54), not a Mac that is away."""

    def results(self):
        directory = os.path.join(self.main, "oracle", "results")
        return sorted(os.listdir(directory)) if os.path.isdir(directory) else []

    def test_a_daemon_that_cannot_start_fails_the_request_and_leaves_no_job(self):
        a = self.probe("Foundation/Data/count")
        script = os.path.join(self.main, "harness", "env.sh")
        good = self.read(script)

        def write(data):
            with open(script, "wb") as f:
                f.write(data)

        for name, make, changed, said in (
                ("a retry interval that is no time", lambda: None, {"NASHI_ORACLE_RETRY_SECONDS": "soon"}, "NASHI_ORACLE_RETRY_SECONDS must be"),
                ("an env.sh that fails", lambda: write(b"echo 'env.sh says no' >&2\nfalse\n"), {}, "env.sh says no"),
                ("no env.sh", lambda: os.remove(script), {}, "harness/env.sh: No such file or directory")):
            with self.subTest(name):
                make()
                done = self.request(a, **changed)
                write(good)
                self.assertEqual(done.returncode, 5, done.stderr.decode())
                self.assertEqual(done.stdout, b"")
                self.assertIn("oracle-request: RuntimeError: the oracle daemon ended with status 1 and none is running; the job was taken off the queue",
                              done.stderr.decode())
                self.assertIn(said, done.stderr.decode())
                self.assertLess(self.elapsed, 30)  # limit: asserts how soon the request answers
                self.assertEqual((self.queued(), self.results(), self.sent()), ([], [], 0))
                self.assertFalse(os.path.exists(os.path.join(self.main, "harness", "state", "oracle-unreachable-since")))
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))

    def test_a_daemon_that_cannot_start_does_not_fail_a_request_that_a_running_daemon_answers(self):
        self.assertEqual(self.ask("--kind", "ping"), 0, self.stderr + self.daemon_log())
        done = self.request("--kind", "ping", NASHI_ORACLE_RETRY_SECONDS="soon")
        self.assertEqual(done.returncode, 0, done.stderr.decode() + self.daemon_log())
        self.assertEqual(json.loads(done.stdout.decode())["ok"], True)
        # The running daemon can answer before the other one has ended.
        self.wait_for(lambda: "NASHI_ORACLE_RETRY_SECONDS must be" in self.daemon_log(), "the end of the daemon that cannot start")

    def test_an_ssh_that_cannot_be_started_fails_the_job_and_is_no_outage(self):
        a = self.probe("Foundation/Data/count")
        # A PATH with everything but ssh: one that fails to start in one directory is looked for in the next.
        os.remove(os.path.join(self.bin, "ssh"))
        rest = os.path.join(self.tmp, "path-without-ssh")
        os.mkdir(rest)
        for directory in self.environment["PATH"].split(os.pathsep)[1:]:
            for name in os.listdir(directory) if os.path.isdir(directory) else []:
                if name != "ssh" and not os.path.lexists(os.path.join(rest, name)):
                    os.symlink(os.path.join(directory, name), os.path.join(rest, name))
        found = self.environment["PATH"]
        self.environment["PATH"] = self.bin + os.pathsep + rest
        marker = os.path.join(self.main, "harness", "state", "oracle-unreachable-since")
        self.assertEqual(self.ask("--kind", "ping", timeout=HANG_LIMIT), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.result["ok"], False)
        self.assertRegex(self.result["error"], r"^FileNotFoundError: .*ssh")
        self.assertEqual((self.queued(), os.path.exists(marker)), ([], False))
        self.assertEqual(self.ask(a, timeout=HANG_LIMIT), 4, self.stderr + self.daemon_log())
        self.assertRegex(self.result["error"], r"^the run job failed: FileNotFoundError: .*ssh")
        self.assertEqual((self.queued(), os.path.exists(marker)), ([], False))
        with open(os.path.join(self.bin, "ssh"), "w") as f:
            f.write(FAKE_SSH)
        os.chmod(os.path.join(self.bin, "ssh"), 0o755)
        self.environment["PATH"] = found
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())


class Requests(DaemonCase):
    def assert_refused(self, status, pattern):
        self.assertEqual(self.result["exit"], status, self.result)
        self.assertEqual(self.result["ok"], False)
        self.assertRegex(self.result["error"], pattern)
        self.assertEqual(self.result["probes"], [])
        self.assertEqual(self.sent(), 0)
        self.assertEqual(self.files(os.path.join(self.root, "conformance"), ".json"), [])

    def test_ids_that_cannot_be_used_are_refused_with_status_2(self):
        a = self.probe("Foundation/Data/count")
        both = self.probe("Foundation/Data/both")
        cases = (((a, "Foundation/Data/absent"), r"no probe of the worktree has the id Foundation/Data/absent"),
                 ((a, "Foundation/count"), r"'Foundation/count' is not a probe id"),
                 ((a, "Foundation/Data/../count"), r"is not a probe id"),
                 ((a, a), r"the probe Foundation/Data/count was asked for twice"),
                 ((both,), r"both sets have a probe with the id Foundation/Data/both"))
        for ids, pattern in cases[:-1]:
            with self.subTest(ids=ids):
                self.assertEqual(self.ask(*ids), 2, self.stderr + self.daemon_log())
                self.assert_refused(2, pattern)

        # A duplicate anywhere now stops publication. Also drive the daemon with each
        # original job, as when the duplicate appeared after the job was published.
        self.probe(both, held=True)
        for number, (ids, pattern) in enumerate(cases):
            with self.subTest(ids=ids, duplicate=True):
                self.assertEqual(self.ask(*ids), 2, self.stderr + self.daemon_log())
                self.assert_refused(2, r"Foundation/Data: conflicting probe names involving conformance/holdout")
                self.assertNotIn("both", self.stdout + self.stderr)
                self.result = self.manual_job(dict(id="000-ids-%d" % number, kind="run", probes=ids, worktree=self.root))
                self.assert_refused(2, pattern)

    def test_a_job_of_no_worktree_of_this_repository_is_refused(self):
        a = self.probe("Foundation/Data/count")
        elsewhere = os.path.join(self.tmp, "elsewhere")
        shutil.copytree(self.root, elsewhere, symlinks=True)
        for number, (job, pattern) in enumerate((
                ({"probes": [a], "worktree": elsewhere}, r"is not a worktree of this repository"),
                ({"probes": [a]}, r"does not name the worktree"),
                ({"probes": [a], "worktree": ".worktrees/shard-0"}, r"does not name the worktree"),
                ({"probes": [], "worktree": self.root}, r"names no probe"),
                ({"probes": a, "worktree": self.root}, r"names no probe"),
                ({"probes": [7], "worktree": self.root}, r"is not a probe id"))):
            with self.subTest(job=job):
                self.result = self.manual_job(dict(job, id="000-manual-%d" % number, kind="run"))
                self.assert_refused(2, pattern)
                self.assertEqual(self.files(os.path.join(elsewhere, "conformance"), ".json"), [])

    def test_an_entry_that_is_not_a_file_refuses_the_job_before_anything_is_sent(self):
        a = self.probe("Foundation/Data/count")
        secret = os.path.join(self.tmp, "secret.swift")
        with open(secret, "w") as f:
            f.write("// not of the worktree\n")
        link = os.path.join(self.root, "conformance", "probes", "Foundation", "Data", "linked.swift")
        held = os.path.join(self.root, "conformance", HELD, "Foundation", "Data", "hidden_name.swift")
        fifo = os.path.join(self.root, "api-docs", "Pipe.json")
        tree = os.path.join(self.root, "conformance", "fonts")

        def font_tree_is_a_link():
            os.rename(tree, tree + ".real")
            os.symlink(tree + ".real", tree)

        def undo_font_tree():
            os.remove(tree)
            os.rename(tree + ".real", tree)

        os.makedirs(os.path.dirname(held))
        for number, (make, undo, pattern, absent) in enumerate((
                (lambda: os.symlink(secret, link), lambda: os.remove(link), r"conformance/probes/Foundation/Data/linked\.swift is neither a regular file nor a directory", "secret"),
                (lambda: os.symlink(secret, held), lambda: os.remove(held), r"conformance/%s/Foundation/Data/\.\.\. is neither" % HELD, "hidden_name"),
                (lambda: os.mkfifo(fifo), lambda: os.remove(fifo), r"api-docs/Pipe\.json is neither", "secret"),
                (font_tree_is_a_link, undo_font_tree, r"conformance/fonts cannot be read|conformance/fonts is n", "secret"),
                (lambda: os.remove(os.path.join(self.root, "tools", "gen-registry")), lambda: None, r"tools/gen-registry cannot be read in the worktree", "secret"))):
            with self.subTest(pattern=pattern):
                make()
                self.assertEqual(self.ask(a), 2, self.stderr + self.daemon_log())
                local = (r"conformance/probes/Foundation/Data/linked\.swift: a symbolic link",
                         r"conformance/holdout: invalid entry under the holdout tree")
                self.assert_refused(2, local[number] if number < len(local) else pattern)
                self.assertNotIn(absent, self.result["error"])
                self.result = self.manual_job(dict(id="000-entry-%d" % number, kind="run", probes=[a], worktree=self.root))
                self.assert_refused(2, pattern)
                self.assertNotIn(absent, self.result["error"])
                undo()

    def test_a_name_that_starts_with_a_dot_is_not_sent(self):
        a = self.probe("Foundation/Data/count")
        self.write("conformance/probes/Foundation/Data/.draft.swift", b"// not a probe\n")
        os.symlink("/dev/null", os.path.join(self.root, "api-docs", ".link"))
        self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
        self.assertEqual(sorted(os.listdir(os.path.join(self.mac, "tree", "conformance", "probes", "Foundation", "Data"))), ["count.swift"])
        self.assertEqual(sorted(os.listdir(os.path.join(self.mac, "tree", "api-docs"))), ["UIKit.json"])

    def test_a_timeout_that_is_not_a_time_is_a_usage_error(self):
        a = self.probe("Foundation/Data/count")
        for value in ("nan", "inf", "0", "-1", "soon"):
            with self.subTest(value=value):
                done = subprocess.run([os.path.join(self.root, "harness", "oracle-request"), "--timeout", value, a], cwd=self.root,
                                      stdin=subprocess.DEVNULL, capture_output=True, env=self.environment, timeout=HANG_LIMIT)
                self.assertEqual(done.returncode, 2)
                self.assertIn(b"not a number of seconds above 0", done.stderr)
        self.assertFalse(os.path.exists(os.path.join(self.main, "oracle", "queue")))

    def test_a_request_outside_a_repository_fails_with_its_own_status(self):
        outside = os.path.join(self.tmp, "outside", "harness")
        os.makedirs(outside)
        shutil.copy(os.path.join(REPO, "harness", "oracle-request"), outside)
        done = subprocess.run([os.path.join(outside, "oracle-request"), "--kind", "ping"], cwd=outside, stdin=subprocess.DEVNULL,
                              capture_output=True, env=self.environment, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 5)
        self.assertIn(b"oracle-request: RuntimeError: git rev-parse", done.stderr)
        self.assertEqual(done.stdout, b"")


class TheMac(DaemonCase):
    def test_while_the_mac_is_unreachable_the_job_stays_queued_and_runs_when_it_returns(self):
        a = self.probe("Foundation/Data/count")
        with open(os.path.join(self.state, "ssh.json"), "w") as f:
            json.dump({"unreachable": True}, f)
        self.assertEqual(self.ask(a, timeout=3), 6, self.stderr + self.daemon_log())  # limit: the waiting job runs it out
        self.assertEqual((self.result["ok"], self.result["queued"]), (False, True))
        self.assertEqual(self.queued(), [self.result["id"] + ".json"])
        marker = os.path.join(self.main, "harness", "state", "oracle-unreachable-since")
        self.assertIn("Connection refused", self.read(marker).decode())
        self.assertFalse(os.path.lexists(self.golden_file(a)))
        os.remove(os.path.join(self.state, "ssh.json"))
        self.wait_for(lambda: not self.queued(), "the queued job")
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        self.assertFalse(os.path.exists(marker))
        with open(os.path.join(self.main, "oracle", "results", self.result["id"] + ".json")) as f:
            self.assertEqual(json.load(f)["exit"], 0)

    def test_a_run_that_is_still_going_on_the_mac_makes_the_job_wait(self):
        a = self.probe("Foundation/Data/count")
        os.makedirs(self.mac)
        earlier = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(%d)" % HANG_LIMIT, "tree/oracle/OracleHost/run.py"])
        self.addCleanup(self.end, earlier)
        with open(os.path.join(self.mac, "run.pid"), "w") as f:
            f.write("%d\n" % earlier.pid)
        self.assertEqual(self.ask(a, timeout=3), 6, self.stderr + self.daemon_log())  # limit: the waiting job runs it out
        self.assertEqual(self.sent(), 0)
        self.assertFalse(os.path.exists(os.path.join(self.main, "harness", "state", "oracle-unreachable-since")))
        earlier.kill()
        earlier.wait()
        self.wait_for(lambda: not self.queued(), "the queued job")
        self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))

    def test_a_process_id_left_behind_that_is_no_run_does_not_hold_the_job(self):
        a = self.probe("Foundation/Data/count")
        os.makedirs(self.mac)
        other = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(%d)" % HANG_LIMIT])
        self.addCleanup(self.end, other)
        for content in ("%d\n" % other.pid, "not a number\n", "1; touch %s\n" % os.path.join(self.tmp, "injected")):
            with self.subTest(content=content):
                with open(os.path.join(self.mac, "run.pid"), "w") as f:
                    f.write(content)
                os.path.lexists(self.golden_file(a)) and os.remove(self.golden_file(a))
                self.assertEqual(self.ask(a), 0, self.stderr + self.daemon_log())
                self.assertEqual(self.read(self.golden_file(a)), document(a, self.sources[a], 1))
        self.assertFalse(os.path.exists(os.path.join(self.tmp, "injected")))

    def test_a_report_of_another_source_makes_no_golden(self):
        a = self.probe("Foundation/Data/count")
        other = "0" * 64
        place = "out/" + self.golden(a)
        self.fake_run({"probes": [{"id": a, "holdout": False, "source_sha256": other, "status": "golden", "detail": "", "screenshots": [], "golden": self.golden(a)}]},
                      0, "mkdir -p %s && echo %s | base64 -d > %s" % (os.path.dirname(place), base64.b64encode(document(a, other, 1)).decode(), place))
        self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["status"], "error")
        self.assertIn("another source", self.probe_entry(a)["detail"])
        self.assertFalse(os.path.lexists(self.golden_file(a)))
        self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ""), [])

    def test_a_golden_that_did_not_come_back_or_is_not_the_probes_document_makes_no_golden(self):
        a = self.probe("Foundation/Data/count")
        place = "out/" + self.golden(a)
        entry = {"id": a, "holdout": False, "source_sha256": self.sources[a], "status": "golden", "detail": "", "screenshots": [], "golden": self.golden(a)}
        for script, report, pattern in (
                ("", entry, r"the golden did not come back from the Mac"),
                ("mkdir -p %s && echo '{}' > %s" % (os.path.dirname(place), place), entry, r"the result document is of the probe None"),
                ("mkdir -p %s && ln -s /etc/hostname %s" % (os.path.dirname(place), place), entry, r"came back as something other than a file"),
                ("", dict(entry, golden="conformance/goldens/Foundation/Data/other.json"), r"names another place for the golden"),
                ("", dict(entry, holdout=True), r"another source or another set"),
                ("", dict(entry, status="build_error", detail="of another source", source_sha256="0" * 64), r"another source or another set"),
                ("", dict(entry, status="fine"), r"not one the run documents"),
                ("", dict(entry, status="crash", screenshots=["shots/%s/../../x.png" % a]), r"not shots/<id>/<key>\.png"),
                ("", dict(entry, id="Foundation/Data/other"), r"does not have the probe")):
            with self.subTest(pattern=pattern):
                self.fake_run({"probes": [report]}, 0, script)
                self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
                detail = self.probe_entry(a).get("screenshot_error") or self.probe_entry(a)["detail"]
                self.assertRegex(detail, pattern)
                self.assertNotIn("golden", self.probe_entry(a))
                self.assertFalse(os.path.lexists(self.golden_file(a)))
                self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ""), [])

    def test_a_run_without_a_report_of_its_status_is_a_failed_run(self):
        a = self.probe("Foundation/Data/count")
        path = os.path.join(self.root, "oracle", "run.sh")
        for body, pattern in (("echo 'not a report'; echo 'the reason' >&2; exit 0", r"ended with status 0 and the report of the run is not JSON[^\n]*:\nthe reason"),
                              ("exit 9", r"ended with status 9"),
                              ("echo '{\"report\": 1, \"exit\": 0, \"error\": null, \"probes\": []}'; exit 1", r"ended with status 1 and the report of the run is not a report of version 1 with the status of the run"),
                              ("echo '{\"report\": 2, \"exit\": 0, \"error\": null, \"probes\": []}'; exit 0", r"not a report of version 1")):
            with self.subTest(body=body):
                with open(path, "w") as f:
                    f.write("#!/bin/bash\n%s\n" % body)
                self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
                self.assertEqual(self.result["exit"], 4)
                self.assertRegex(self.result["error"], pattern)
                self.assertFalse(os.path.lexists(self.golden_file(a)))

    def test_a_report_of_another_environment_or_with_a_probe_twice_is_a_failed_run(self):
        a = self.probe("Foundation/Data/count")
        entry = {"id": a, "holdout": False, "source_sha256": self.sources[a], "status": "crash", "detail": "", "screenshots": []}
        for report, pattern in (({"oracle_env_sha256": "0" * 64, "probes": [entry]}, r"another ORACLE_ENV\.json than the one sent"),
                                ({"probes": [entry, entry]}, r"a probe twice"),
                                ({"probes": ["text"]}, r"an entry that is not a probe")):
            with self.subTest(pattern=pattern):
                self.fake_run(report, 1)
                self.assertEqual(self.ask(a), 4, self.stderr + self.daemon_log())
                self.assertRegex(self.result["error"], pattern)
                self.assertEqual(self.result["probes"], [])
                self.assertEqual(self.files(os.path.join(self.main, "oracle", "cache"), ""), [])
        self.fake_run({"probes": [entry]}, 1)
        self.assertEqual(self.ask(a), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(a)["status"], "crash")

    def test_the_ping_still_goes_through_the_one_gateway(self):
        self.assertEqual(self.ask("--kind", "ping"), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.result["kind"], "ping")
        with open(os.path.join(self.state, "ssh.json"), "w") as f:
            json.dump({"unreachable": True}, f)
        self.assertEqual(self.ask("--kind", "ping", timeout=2), 6, self.stderr)  # limit: the request runs it out
        self.assertEqual((self.result["queued"], self.queued()), (False, []))


class Units(unittest.TestCase):
    """The parts of the daemon that no stand-in Mac can be made to show in a short test."""

    def setUp(self):
        loader = importlib.machinery.SourceFileLoader("nashi_oracle_daemon", os.path.join(REPO, "harness", "oracle-daemon"))
        spec = importlib.util.spec_from_loader(loader.name, loader)
        self.daemon = importlib.util.module_from_spec(spec)
        loader.exec_module(self.daemon)

    def test_a_run_that_does_not_finish_fails_and_a_silent_mac_is_unreachable(self):
        expired = subprocess.TimeoutExpired(["ssh"], 5)
        with unittest.mock.patch.dict(os.environ, {"ORACLE_HOST": "fake-mac", "ORACLE_REPO_DIR": "/nowhere"}), \
                unittest.mock.patch.object(self.daemon.subprocess, "run", side_effect=expired):
            with self.assertRaises(self.daemon.Refused) as raised:
                self.daemon.remote_raw("true", timeout=5, timeout_fails=True)  # limit: the stand-in ssh is patched to expire
            self.assertEqual(raised.exception.status, 4)
            self.assertIn("did not finish within 5s", str(raised.exception))
            with self.assertRaises(self.daemon.Unreachable):
                self.daemon.remote_raw("true", timeout=5)  # limit: the stand-in ssh is patched to expire
        # An ssh that cannot be started is a fault of this machine, which waiting does not clear.
        with unittest.mock.patch.dict(os.environ, {"ORACLE_HOST": "fake-mac", "ORACLE_REPO_DIR": "/nowhere"}), \
                unittest.mock.patch.object(self.daemon.subprocess, "run", side_effect=PermissionError(13, "Permission denied", "ssh")):
            with self.assertRaises(PermissionError):
                self.daemon.remote_raw("true", timeout=5)  # limit: the stand-in ssh never starts
        self.assertFalse(issubclass(PermissionError, self.daemon.Unreachable))
        self.assertFalse(issubclass(self.daemon.Refused, self.daemon.Unreachable))
        self.assertIn("timeout_fails=True", self.source().split("def on_mac")[1].split("REMOTE_RUN")[1].split("\n")[0])

    def source(self):
        with open(os.path.join(REPO, "harness", "oracle-daemon")) as f:
            return f.read()

    def test_a_script_cannot_run_outside_the_directory_of_the_mac(self):
        seen = []

        def run(argv, **keywords):
            seen.append(argv)
            return subprocess.CompletedProcess(argv, 0, b"", b"")

        with unittest.mock.patch.dict(os.environ, {"ORACLE_HOST": "fake-mac", "ORACLE_REPO_DIR": "/Users/x/nashi-oracle"}), \
                unittest.mock.patch.object(self.daemon.subprocess, "run", side_effect=run):
            self.daemon.remote_raw("a; b")
        self.assertEqual(seen[0][-2:], ["fake-mac", "mkdir -p /Users/x/nashi-oracle && cd /Users/x/nashi-oracle && { a; b ; }"])
        for script in (self.daemon.REMOTE_SEND, self.daemon.REMOTE_FETCH):
            self.assertEqual([found.strip() for found in re.findall(r"rm -rf ([^&]*)", script)], [" ".join(re.findall(r"\./[a-z./]+", script))])
            self.assertNotIn("$", script)

    def test_the_retry_interval_must_be_a_time(self):
        for value in ("nan", "inf", "0", "-3", "1e9", "soon"):
            with self.subTest(value=value), unittest.mock.patch.dict(os.environ, {"NASHI_ORACLE_RETRY_SECONDS": value}):
                with self.assertRaises(SystemExit) as raised:
                    self.daemon.retry_seconds()
                self.assertIn("NASHI_ORACLE_RETRY_SECONDS must be", str(raised.exception.code))
        with unittest.mock.patch.dict(os.environ, {"NASHI_ORACLE_RETRY_SECONDS": "2.5"}):
            self.assertEqual(self.daemon.retry_seconds(), 2.5)
        environment = {k: v for k, v in os.environ.items() if k != "NASHI_ORACLE_RETRY_SECONDS"}
        with unittest.mock.patch.dict(os.environ, environment, clear=True):
            self.assertEqual(self.daemon.retry_seconds(), 60)


class Contract(unittest.TestCase):
    def setUp(self):
        with open(os.path.join(REPO, "oracle", "README.md")) as f:
            self.readme = f.read()
        with open(os.path.join(REPO, "harness", "oracle-daemon")) as f:
            self.daemon = f.read()
        with open(os.path.join(REPO, "harness", "oracle-request")) as f:
            self.request = f.read()

    def test_make_check_runs_these_tests(self):
        with open(os.path.join(REPO, "tools", "check")) as f:
            self.assertEqual(f.read().count('"python3 oracle/OracleHost/pytests/test_run.py"'), 1)
        # test_in_parts.py: every test of each module named here runs.
        with open(os.path.join(REPO, "oracle", "OracleHost", "pytests", "test_run.py")) as f:
            self.assertTrue(f.read().endswith('\n    in_parts.main(("__main__", "test_daemon"))\n'))
        with open(os.path.join(REPO, "tools", "check")) as f:
            self.assertEqual(f.read().count('"python3 -B harness/tests/test_in_parts.py"'), 1)

    def test_the_versions_are_those_of_the_readme(self):
        self.assertIn("| Job and result | \"Job\", \"Result\", \"Exit statuses\" | `result` 1 |", self.readme)
        self.assertIn("| Cache | \"Cache\" | `cache` 1 |", self.readme)
        self.assertRegex(self.daemon, r"(?m)^RESULT_VERSION = 1$")
        self.assertRegex(self.daemon, r"(?m)^CACHE_VERSION = 1$")

    def test_the_exit_statuses_are_documented_and_those_of_the_run(self):
        table = self.readme.split("## Exit statuses")[1].split("\n## ")[0]
        self.assertEqual(re.findall(r"(?m)^\| (\d) \|", table), ["0", "1", "2", "3", "4", "5", "6"])
        self.assertRegex(self.daemon, r"(?m)^EXIT_GOLDENS, EXIT_NO_GOLDEN, EXIT_UNUSABLE, EXIT_ENVIRONMENT, EXIT_FAILED = 0, 1, 2, 3, 4$")
        self.assertRegex(self.request, r"(?m)^EXIT_REQUEST_FAILED = 5$")
        self.assertRegex(self.request, r"(?m)^EXIT_QUEUED = 6$")
        with open(os.path.join(REPO, "oracle", "OracleHost", "README.md")) as f:
            run = f.read().split("## Exit statuses")[1].split("\n## ")[0]
        self.assertEqual(re.findall(r"(?m)^\| (\d) \|", run), ["0", "1", "2", "3", "4"])

    def test_the_cached_statuses_are_those_the_readme_names(self):
        sentence = self.readme.split("## Cache")[1].split("are cached;")[0]
        found = re.search(r"(?m)^CACHED_STATUSES = \((.*)\)$", self.daemon)
        self.assertEqual(set(re.findall(r'"([a-z_]+)"', found.group(1))), set(re.findall(r"`([a-z_]+)`", sentence.split("The statuses")[1])))

    def test_what_is_read_from_the_worktree_is_what_the_readme_lists(self):
        found = re.search(r"(?s)^SYNCED = \((.*?)\)$", self.daemon, re.M)
        synced = set(re.findall(r'"([^"]+)"', found.group(1)))
        self.assertEqual(synced, {"oracle/ORACLE_ENV.json", "oracle/run.sh", "oracle/OracleHost/run.py", "oracle/OracleHost/Sources",
                                  "tools/gen-registry", "api-docs", "conformance/ProbeKit/Sources", "conformance/probes",
                                  "conformance/" + HELD, "conformance/fonts"})
        step = self.readme.split("## What the daemon does")[1].split("\n2. ")[0]
        for name in ("`oracle/ORACLE_ENV.json`", "`oracle/run.sh`", "`oracle/OracleHost/run.py` and `Sources/`", "`tools/gen-registry`",
                     "`api-docs/`", "`conformance/ProbeKit/Sources/`", "both probe trees", "`conformance/fonts/`"):
            self.assertIn(name, step)


if __name__ == "__main__":
    unittest.main()
