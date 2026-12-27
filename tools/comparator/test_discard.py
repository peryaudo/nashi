# SPDX-License-Identifier: Apache-2.0
"""Tests of `tools/conform --discard` and of `harness/oracle-daemon --forget`, which it runs: what
a discard removes, what it leaves, each refusal, and a discard that is run again. Every test
works on a small conformance tree and on a copy of the daemon beside a cache of its own, in
temporary directories; the cache of this repository is never touched."""
import hashlib
import json
import os
import re
import runpy
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import unittest
from types import SimpleNamespace
from unittest.mock import patch

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, "conformance", "verification"))
import judge  # noqa: E402
import test_conform as base  # noqa: E402
import verify  # noqa: E402

PUBLIC, HOLDOUT = judge.PUBLIC, judge.HOLDOUT
SECRET = "holdout_only_name"
NOTE = " oracle: 3 runs did not agree\n"
NOT_QUARANTINED = "the probe is not discarded: conformance/quarantine.txt does not list it"
HAS_GOLDEN = "the probe is not discarded: a golden is there under its id"
LISTED = "the probe is not discarded: it is listed as passing"


def files(root):
    """Every entry below `root`: the bytes of a file, the target of a link, None for a directory."""
    found = {}
    for directory, directories, names in os.walk(root):
        for name in directories + names:
            path = os.path.join(directory, name)
            relative = os.path.relpath(path, root)
            if os.path.islink(path):
                found[relative] = "-> " + os.readlink(path)
            elif os.path.isdir(path):
                found[relative] = None
            elif not os.path.isfile(path):
                found[relative] = "not a regular file"
            else:
                with open(path, "rb") as f:
                    found[relative] = f.read()
    return found


class Case(unittest.TestCase):
    def setUp(self):
        # These fixtures invoke the standalone command unless a test starts a session.
        environment = patch.dict(os.environ)
        environment.start()
        self.addCleanup(environment.stop)
        for variable in ("NASHI_AGENT_SESSION", "NASHI_LONG_RUN_SOCKET"):
            os.environ.pop(variable, None)
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.tree = base.Tree(os.path.join(directory.name, "tree"))
        os.makedirs(self.tree.results)
        # The root worktree as the daemon sees it: itself, the run it takes its readers from, a cache.
        self.main = os.path.join(directory.name, "main")
        for relative in ("harness/oracle-daemon", "oracle/OracleHost/run.py"):
            os.makedirs(os.path.dirname(os.path.join(self.main, relative)), exist_ok=True)
            shutil.copy(os.path.join(REPO, relative), os.path.join(self.main, relative))
        self.daemon = os.path.join(self.main, "harness", "oracle-daemon")
        self.cache = os.path.join(self.main, "oracle", "cache")
        self.entries = 0

    def cached(self, probe_id, holdout=False, status="quarantined", source="// some source\n"):
        """A cache entry as oracle/README.md ("Cache") states it; returns its path below the cache."""
        self.entries += 1
        digest, environment = hashlib.sha256(source.encode()).hexdigest(), "%064x" % self.entries
        key = hashlib.sha256(json.dumps([1, probe_id, digest, environment]).encode()).hexdigest()
        relative = os.path.join(*(("conformance", "goldens", "_holdout") if holdout else ("results",)) + (key + ".json",))
        os.makedirs(os.path.dirname(os.path.join(self.cache, relative)), exist_ok=True)
        with open(os.path.join(self.cache, relative), "w") as f:
            json.dump({"cache": 1, "detail": "", "document": None, "holdout": holdout, "id": probe_id, "oracle_env_sha256": environment,
                       "screenshots": [], "source_sha256": digest, "status": status}, f)
        return relative

    def quarantined(self, probe_id, kind=PUBLIC):
        """A probe as the oracle leaves one whose three runs differed: a source, a line in the
        quarantine list of its set, no golden."""
        self.tree.probe(probe_id, kind, golden=None, actual=1)
        path = self.tree.path(*judge.QUARANTINE_FILES[kind])
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "a") as f:
            f.write(probe_id + NOTE)

    def discard(self, probe_id, *more, named=False):
        """Runs the command. It never names the probe; `named` is for a diagnostic of the public
        quarantine list, which every mode prints with the word of the line."""
        code, out = self.tree.conform("--discard", probe_id, "--oracle-daemon", self.daemon, *more)
        if not named:
            self.assertNotIn(probe_id, out)
        return code, out

    def forget(self, *arguments):
        done = subprocess.run([sys.executable, "-B", self.daemon] + list(arguments), text=True, capture_output=True, timeout=HANG_LIMIT)
        self.assertNotIn("Traceback", done.stderr)
        return done.returncode, done.stdout, done.stderr

    def refused(self, probe_id, expect, code=2, named=False):
        """The discard ends with `code`, says `expect`, and leaves the tree and the cache as they were."""
        before = files(self.tree.root), files(self.main)
        status, out = self.discard(probe_id, named=named)
        self.assertEqual(status, code, out)
        self.assertIn(expect, out)
        self.assertNotIn(SECRET, out)
        self.assertEqual((files(self.tree.root), files(self.main)), before)

    def mac_runs(self):
        return verify.mac_runs(verify.Tree(self.tree.root, self.tree.results))


class SupervisedDiscard(Case):
    # Apply Landlock in the client only. The cache stays writable to agent-run
    # and its daemon, even when the test itself runs as root.
    SESSION = """
import ctypes
import errno
import os
import re
import runpy
import sys

cache, conform = sys.argv[1:3]
libc = ctypes.CDLL(None, use_errno=True)

def checked(result):
    if result < 0:
        code = ctypes.get_errno()
        raise OSError(code, os.strerror(code))
    return result

class Ruleset(ctypes.Structure):
    _fields_ = [("handled_access_fs", ctypes.c_uint64)]

class PathBeneath(ctypes.Structure):
    _pack_ = 1
    _fields_ = [("allowed_access", ctypes.c_uint64), ("parent_fd", ctypes.c_int32)]

# Linux x86_64 and arm64 share the Landlock syscall numbers.
create_ruleset, add_rule, restrict_self = 444, 445, 446
abi = checked(libc.syscall(create_ruleset, 0, 0, 1))
# ABI 1 filesystem rights except execute and reads. ABI 3 adds truncate.
writes = (1 << 1) | sum(1 << bit for bit in range(4, 13))
if abi >= 3:
    writes |= 1 << 14
rules = Ruleset(writes)
ruleset = checked(libc.syscall(create_ruleset, ctypes.byref(rules), ctypes.sizeof(rules), 0))
def allow(path, rights):
    fd = os.open(path, os.O_PATH)
    try:
        beneath = PathBeneath(rights, fd)
        checked(libc.syscall(add_rule, ruleset, 1, ctypes.byref(beneath), 0))
    finally:
        os.close(fd)

try:
    allow(os.path.dirname(os.path.dirname(conform)), writes)
    allow("/dev/null", 1 << 1)
    checked(libc.prctl(38, 1, 0, 0, 0))  # PR_SET_NO_NEW_PRIVS
    checked(libc.syscall(restrict_self, ruleset, 0))
finally:
    os.close(ruleset)

try:
    os.unlink(os.path.join(cache, "read-only-sentinel"))
except PermissionError as error:
    assert error.errno == errno.EACCES
else:
    raise AssertionError("the session can unlink from its oracle cache")

sys.argv = sys.argv[2:]
runpy.run_path(conform, run_name='__main__')
"""

    def setUp(self):
        super().setUp()
        item = os.path.join(self.main, ".worktrees", "harness_discard-test")
        os.makedirs(os.path.dirname(item))
        os.rename(self.tree.root, item)
        self.tree.root = item
        self.tree.results = self.tree.path(*judge.DEFAULT_RESULTS)
        os.makedirs(self.cache)
        self.tree.write(os.path.join(self.cache, "read-only-sentinel"), "")
        subprocess.run(["git", "init", "-q", "-b", "main", "--separate-git-dir",
                        os.path.join(self.main, ".git"), item], check=True, timeout=HANG_LIMIT)
        subprocess.run(["git", "-C", item, "-c", "user.name=test", "-c", "user.email=t@example.invalid",
                        "commit", "-q", "--allow-empty", "-m", "fixture"], check=True, timeout=HANG_LIMIT)
        os.makedirs(self.tree.path("tools"))
        shutil.copy(os.path.join(REPO, "tools", "conform"), self.tree.path("tools", "conform"))
        # The daemon imports judge from tools/comparator under the root checkout.
        os.mkdir(os.path.join(self.main, "tools"))
        os.symlink(os.path.join(REPO, "tools", "comparator"), os.path.join(self.main, "tools", "comparator"))

    def session_command(self):
        return [sys.executable, "-B", "-c", self.SESSION, self.cache,
                self.tree.path("tools", "conform"), "--discard", "M/A/p"]

    def supervised_discard(self, role, *, connected=True, harness_name="claude"):
        harness = os.path.join(REPO, "harness")
        with patch.object(sys, "path", [harness, *sys.path]):
            runner = runpy.run_path(os.path.join(harness, "agent-run"))["run_claude"].__globals__
        paths = ["tools/comparator", "conformance/ProbeKit/Linux", "conformance/verification", "fuzz/minimize", "harness"]
        with patch.dict(runner, ROOT=self.main), patch.dict(
                os.environ, NASHI_ITEM="harness/discard-test",
                PYTHONPATH=os.pathsep.join(os.path.join(REPO, path) for path in paths)):
            command = self.session_command()
            deadline = time.monotonic() + HANG_LIMIT
            def answer(done, *args):
                return (done.returncode, done.stdout, done.stderr), "", {}

            if connected and role == "probe-author":
                if harness_name == "claude":
                    with patch.dict(runner, claude_command=lambda *args: command, claude_answer=answer):
                        result, _, _ = runner["run_claude"](role, {}, None, "discard a probe", {}, deadline, worker=True)
                else:
                    with patch.dict(runner, codex_command=lambda *args, **kwargs: command,
                                    codex_answer=answer, codex_task=lambda *args: "discard a probe"):
                        result, _, _ = runner["run_codex"](role, {}, "", None, "", {}, deadline)
                return result
            with runner["broker_socket"]() as (_, listener):
                done, _, _ = runner["run_session"](command, "", role, {}, deadline, listener if connected else None)
            return done.returncode, done.stdout, done.stderr

    def test_worker_without_broker_cannot_discard_directly(self):
        self.quarantined("M/A/p")
        self.cached("M/A/p")
        before = files(self.tree.root), files(self.cache)
        self.assertEqual(self.supervised_discard("probe-author", connected=False), (
            5, "", "conform: cannot connect to the agent-run broker: NASHI_LONG_RUN_SOCKET is missing; "
            "nothing of the tree was changed\n"))
        self.assertEqual((files(self.tree.root), files(self.cache)), before)

    def test_broker_rejects_an_ineligible_oracle_answer(self):
        probe = "M/A/p"
        self.tree.probe(probe, golden=None, actual=1)
        with open(self.tree.source(probe)) as source:
            self.cached(probe, status="build_error", source=source.read())
        before = files(self.tree.root), files(self.cache)
        self.assertEqual(self.supervised_discard("probe-author"), (
            2, "", "conform: the probe is not discarded: the last oracle answer was a build error\n"))
        self.assertEqual((files(self.tree.root), files(self.cache)), before)

    def test_the_broker_gives_a_discard_two_minutes_and_the_tool_waits_longer(self):
        harness = os.path.join(REPO, "harness")
        with patch.object(sys, "path", [harness, *sys.path]):
            runner = runpy.run_path(os.path.join(harness, "agent-run"))["serve_long_run"].__globals__
        given = []

        def discard(command, role, deadline, scratch):
            given.append(deadline - time.monotonic())
            return 0, "", ""

        for left in (600, 30):
            with runner["broker_socket"]() as (path, listener), patch.dict(runner, discard_cache=discard), \
                    socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as client:
                client.connect(os.path.join(path, "long-run.sock"))
                client.sendall(json.dumps(["discard-cache", "M/A/p"]).encode())
                runner["serve_long_run"](listener, "probe-author", time.monotonic() + left, False)
                self.assertEqual(json.loads(client.recv(4096)), [0, "", ""])
        self.assertAlmostEqual(given[0], 360, delta=5)
        self.assertAlmostEqual(given[1], 30, delta=5)
        with open(os.path.join(REPO, "tools", "conform")) as tool:
            waits = int(re.search(r"^SUPERVISED_FORGET_TIMEOUT = ([0-9]+)", tool.read(), re.M)[1])
        self.assertGreater(waits, runner["DISCARD_SECONDS"])

    def test_probe_author_discards_through_the_daemon(self):
        self.quarantined("M/A/p")
        removed = [self.cached("M/A/p"), self.cached("M/A/p", source="// older source\n")]
        self.cached("M/A/kept")
        expected = files(self.cache)
        for entry in removed:
            del expected[entry]
        self.assertEqual(self.supervised_discard("probe-author"), (
            0, "conform: the quarantined probe is discarded: its source is removed, its line of "
            "conformance/quarantine.txt is removed, and the oracle cache held 2 entries of it; "
            "STATUS.json counts it until the next recorded run\n", ""))
        self.assertEqual(files(self.cache), expected)
        self.assertFalse(os.path.lexists(self.tree.source("M/A/p")))
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "")

    def test_codex_probe_author_discards_a_crashed_probe(self):
        probe = "M/A/p"
        self.tree.probe(probe, golden=None)
        with open(self.tree.source(probe)) as source:
            removed = self.cached(probe, status="crash", source=source.read())
        expected = files(self.cache)
        del expected[removed]
        self.assertEqual(self.supervised_discard("probe-author", harness_name="codex"), (
            0, "conform: the probe is discarded: its source and 1 oracle cache entry are removed; "
            "STATUS.json counts it until the next recorded run\n", ""))
        self.assertEqual(files(self.cache), expected)
        self.assertFalse(os.path.lexists(self.tree.source(probe)))

    def test_implementer_cannot_discard_through_the_daemon(self):
        self.quarantined("M/A/p")
        self.cached("M/A/p")
        before = files(self.tree.root), files(self.cache)
        self.assertEqual(self.supervised_discard("implementer"), (
            2, "", "conform: the probe is not discarded: only a probe-author session can discard oracle cache entries\n"))
        self.assertEqual((files(self.tree.root), files(self.cache)), before)

    def test_daemon_failure_reaches_the_session_without_discarding(self):
        self.quarantined("M/A/p")
        broken = self.cached("M/A/p")
        self.tree.write(os.path.join(self.cache, broken), "broken\n")
        before = files(self.tree.root), files(self.cache)
        self.assertEqual(self.supervised_discard("probe-author"), (
            5, "", "conform: agent-run supervised cache discard ended with status 1 (nothing was forgotten: "
            f"oracle/cache/{broken}: the cache entry is not JSON (Expecting value)), so nothing of the tree was changed\n"))
        self.assertEqual((files(self.tree.root), files(self.cache)), before)

    def test_failed_daemon_unlink_reaches_the_session_without_discarding(self):
        self.quarantined("M/A/p")
        entry = self.cached("M/A/p")
        with open(self.daemon) as f:
            script = f.read()
        with open(self.daemon, "w") as f:
            f.write(script.replace('            os.unlink(path)',
                                   '            raise PermissionError(13, "Permission denied", path)'))
        before = files(self.tree.root), files(self.cache)
        self.assertEqual(self.supervised_discard("probe-author"), (
            5, "", "conform: agent-run supervised cache discard ended with status 1 "
            "(0 of the probe's 1 cache entries were removed and the next could not be unlinked "
            f"(oracle/cache/{entry}: Permission denied); run the command again), so nothing of the tree was changed\n"))
        self.assertEqual((files(self.tree.root), files(self.cache)), before)


class Discard(Case):
    def test_it_removes_the_source_the_line_and_the_cache_entries_and_nothing_else(self):
        self.tree.probe("M/A/passes")
        self.tree.probe("M/B/held", HOLDOUT)
        self.quarantined("M/A/p")
        self.quarantined("M/A/p2")
        self.tree.listing(PUBLIC, ["M/A/passes"])
        self.tree.write(self.tree.path(*judge.STATUS_FILE), "left alone\n")
        mine = [self.cached("M/A/p"), self.cached("M/A/p", source="// an earlier source\n"), self.cached("M/A/p", status="build_error")]
        others = [self.cached("M/A/p2"), self.cached("M/A/passes", status="golden"), self.cached("M/B/held", holdout=True)]
        before = files(self.tree.root), files(self.main)
        code, out = self.discard("M/A/p")
        self.assertEqual((code, out), (0, "conform: the quarantined probe is discarded: its source is removed, its line of conformance/quarantine.txt "
                                          "is removed, and the oracle cache held 3 entries of it; STATUS.json counts it until the next recorded run\n"))
        expected = dict(before[0])
        del expected[os.path.join("conformance", "probes", "M", "A", "p.swift")]
        expected[os.path.join("conformance", "quarantine.txt")] = ("M/A/p2" + NOTE).encode()
        self.assertEqual(files(self.tree.root), expected)
        cache = dict(before[1])
        for relative in mine:
            del cache[os.path.join("oracle", "cache", relative)]
        self.assertEqual(files(self.main), cache)
        self.assertEqual(sorted(os.path.join("oracle", "cache", relative) in cache for relative in others), [True] * 3)

    def test_only_the_line_of_the_probe_leaves_the_list(self):
        for probe_id in ("M/A/p", "M/A/p2", "N/A/p"):
            self.tree.probe(probe_id, golden=None)
        text = "# M/A/p was here\n\nM/A/p2 note M/A/p\n  M/A/p\toracle: 3 runs did not agree # M/A/p\r\nN/A/p\nM/A/P"
        with open(self.tree.path(*judge.QUARANTINE_FILE), "w", newline="") as f:
            f.write(text)
        self.assertEqual(self.discard("M/A/p")[0], 0)
        with open(self.tree.path(*judge.QUARANTINE_FILE), newline="") as f:
            self.assertEqual(f.read(), "# M/A/p was here\n\nM/A/p2 note M/A/p\nN/A/p\nM/A/P")
        self.assertEqual(judge.discover(self.tree.root, PUBLIC), ["M/A/p2", "N/A/p"])

    def test_the_last_line_leaves_an_empty_list_and_the_last_probe_no_directory(self):
        self.quarantined("M/A/p")
        self.quarantined("M/B/q")
        self.tree.probe("N/A/other")
        self.assertEqual(self.discard("M/A/p")[0], 0)
        self.assertFalse(os.path.lexists(self.tree.path("conformance", "probes", "M", "A")))
        self.assertTrue(os.path.isdir(self.tree.path("conformance", "probes", "M", "B")))
        self.assertEqual(self.discard("M/B/q")[0], 0)
        self.assertFalse(os.path.lexists(self.tree.path("conformance", "probes", "M")))
        self.assertTrue(os.path.isdir(self.tree.path("conformance", "probes")))
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "")
        self.assertEqual(self.tree.conform("--no-write"), (0, "N/A: public 1/1 PASS\nconform: 1/1 PASS\n"))

    def test_a_holdout_probe_is_discarded_and_never_named(self):
        self.tree.probe("M/A/p")
        self.tree.probe("M/A/kept", HOLDOUT)
        self.quarantined("M/A/" + SECRET, HOLDOUT)
        held = self.cached("M/A/" + SECRET, holdout=True)
        kept = self.cached("M/A/kept", holdout=True)
        code, out = self.discard("M/A/" + SECRET)
        self.assertEqual(code, 0, out)
        self.assertNotIn(SECRET, out)
        self.assertFalse(os.path.lexists(self.tree.source("M/A/" + SECRET, HOLDOUT)))
        self.assertTrue(os.path.isfile(self.tree.source("M/A/kept", HOLDOUT)))
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILES[HOLDOUT]), "")
        self.assertFalse(os.path.lexists(self.tree.path(*judge.QUARANTINE_FILE)))
        self.assertEqual((os.path.lexists(os.path.join(self.cache, held)), os.path.lexists(os.path.join(self.cache, kept))), (False, True))
        self.assertEqual(out, "conform: the quarantined probe is discarded: its source is removed, its line of "
                              "conformance/goldens/_holdout/quarantine.txt is removed, and the oracle cache held 1 entry of it; "
                              "STATUS.json counts it until the next recorded run\n")

    def test_a_holdout_line_an_earlier_oracle_left_in_the_public_list_is_discarded_from_there(self):
        self.tree.probe("M/A/kept", HOLDOUT)
        self.tree.probe("M/A/" + SECRET, HOLDOUT, golden=None)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILE), "M/A/other" + NOTE + "M/A/" + SECRET + NOTE)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), "M/A/kept" + NOTE)
        code, out = self.discard("M/A/" + SECRET)
        self.assertEqual(code, 0, out)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "M/A/other" + NOTE)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILES[HOLDOUT]), "M/A/kept" + NOTE)
        self.assertFalse(os.path.lexists(self.tree.source("M/A/" + SECRET, HOLDOUT)))

    def test_verification_a_holds_once_the_quarantined_probe_is_discarded(self):
        self.tree.probe("M/A/agrees")
        self.tree.probe("M/A/held", HOLDOUT)
        self.quarantined("M/A/p")
        check = self.mac_runs()
        self.assertFalse(check["holds"])
        self.assertEqual(check["problems"], ["1 public and 0 holdout probes are quarantined, because their three runs did not agree: M/A/p"])
        self.assertEqual(self.discard("M/A/p")[0], 0)
        check = self.mac_runs()
        self.assertEqual((check["holds"], check["problems"]), (True, []))
        self.assertEqual(check["summary"], "1 public and 1 holdout probes have the golden of three agreeing runs, of 1 public and 1 holdout")

    def test_verification_a_counts_only_probes_that_exist(self):
        self.tree.probe("M/A/agrees")
        self.tree.probe("M/A/held", HOLDOUT)
        self.tree.quarantine("M/A/gone", "M/Gone/" + SECRET)
        check = self.mac_runs()
        self.assertEqual((check["holds"], check["problems"]), (True, []))
        self.assertEqual(check["summary"], "1 public and 1 holdout probes have the golden of three agreeing runs, of 1 public and 1 holdout")
        # A line does not hide a probe that is there: that one is still counted, and (a) fails on it.
        self.tree.probe("M/A/gone", golden=None)
        self.assertFalse(self.mac_runs()["holds"])


class Refusals(Case):
    def setUp(self):
        Case.setUp(self)
        self.tree.probe("M/A/passes")
        self.tree.probe("M/A/held", HOLDOUT)
        self.quarantined("M/A/other")
        self.cached("M/A/p")
        self.cached("M/A/" + SECRET, holdout=True)

    def test_a_probe_that_is_not_quarantined(self):
        self.tree.probe("M/A/p", golden=None)
        self.tree.probe("M/A/" + SECRET, HOLDOUT, golden=None)
        self.refused("M/A/p", NOT_QUARANTINED)
        self.refused("M/A/" + SECRET, NOT_QUARANTINED)
        self.refused("M/A/nowhere", NOT_QUARANTINED)
        # Neither a note, a comment, nor an id that only starts like it is a line of the probe.
        with open(self.tree.path(*judge.QUARANTINE_FILE), "a") as f:
            f.write("M/A/p2 M/A/p\n# M/A/p\nM/A/P\n")
        self.refused("M/A/p", NOT_QUARANTINED)

    def test_a_line_in_the_list_of_the_other_set_quarantines_the_probe_too(self):
        # A probe moved from the holdout keeps the line its oracle run wrote to the holdout's list.
        self.tree.probe("M/A/p", golden=None)
        self.tree.write(self.tree.path(*judge.QUARANTINE_FILES[HOLDOUT]), "M/A/p" + NOTE)
        self.assertEqual(self.discard("M/A/p")[0], 0)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILES[HOLDOUT]), "")
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "M/A/other" + NOTE)

    def test_a_tree_without_a_quarantine_list(self):
        self.tree.probe("M/A/p", golden=None)
        os.remove(self.tree.path(*judge.QUARANTINE_FILE))
        self.refused("M/A/p", NOT_QUARANTINED)

    def test_a_probe_that_has_a_golden(self):
        self.quarantined("M/A/p")
        self.tree.document(self.tree.golden_path("M/A/p"), "M/A/p", records=base.records())
        self.refused("M/A/p", HAS_GOLDEN)
        # A golden of an older source is NO_GOLDEN to the judge and still a golden to a discard.
        self.tree.write(self.tree.source("M/A/p"), "// rewritten\n")
        self.assertEqual(judge.examine(self.tree.root, PUBLIC, "M/A/p", set(), self.tree.results)[0], "NO_GOLDEN")
        self.refused("M/A/p", HAS_GOLDEN)

    def test_a_holdout_probe_that_has_a_golden(self):
        self.quarantined("M/A/" + SECRET, HOLDOUT)
        self.tree.document(self.tree.golden_path("M/A/" + SECRET, HOLDOUT), "M/A/" + SECRET, HOLDOUT, records=base.records())
        self.refused("M/A/" + SECRET, HAS_GOLDEN)

    def test_a_golden_under_the_id_in_the_other_set(self):
        self.quarantined("M/A/p")
        self.tree.write(self.tree.golden_path("M/A/p", HOLDOUT), "{}")
        self.refused("M/A/p", HAS_GOLDEN)

    def test_anything_at_the_path_of_the_golden(self):
        self.quarantined("M/A/p")
        golden = self.tree.golden_path("M/A/p")
        for make in (lambda: os.symlink("nowhere", golden), lambda: os.mkdir(golden), lambda: self.tree.write(golden, ""),
                     lambda: self.tree.write(golden[:-len("p.json")] + "P.JSON", "{}")):
            with self.subTest(made=len(os.listdir(os.path.dirname(golden)))):
                before = set(os.listdir(os.path.dirname(golden)))
                make()
                self.refused("M/A/p", HAS_GOLDEN)
                for name in set(os.listdir(os.path.dirname(golden))) - before:
                    path = os.path.join(os.path.dirname(golden), name)
                    os.rmdir(path) if os.path.isdir(path) and not os.path.islink(path) else os.remove(path)
        self.assertEqual(self.discard("M/A/p")[0], 0)

    def test_a_probe_listed_as_passing(self):
        self.quarantined("M/A/p")
        self.quarantined("M/A/" + SECRET, HOLDOUT)
        self.tree.listing(PUBLIC, ["M/A/p", "M/A/passes"])
        self.refused("M/A/p", LISTED)
        self.tree.listing(PUBLIC, ["M/A/passes"])
        self.tree.listing(HOLDOUT, ["M/A/" + SECRET])
        self.refused("M/A/" + SECRET, LISTED)
        # In the list of the other set too: the id passed there once, whatever set holds it now.
        self.tree.listing(HOLDOUT, ["M/A/p"])
        self.refused("M/A/p", LISTED)
        self.tree.listing(HOLDOUT, ["M/A/held"])
        self.assertEqual(self.discard("M/A/p")[0], 0)

    def test_a_tree_that_cannot_be_judged(self):
        self.quarantined("M/A/p")
        self.tree.write(self.tree.source("M/A/p", HOLDOUT), "// twice\n")
        self.refused("M/A/p", "its id exists in both the public set and the holdout")
        os.remove(self.tree.source("M/A/p", HOLDOUT))
        os.symlink("p.swift", self.tree.source("M/A/link"))
        self.refused("M/A/p", "is a symbolic link")
        os.remove(self.tree.source("M/A/link"))
        self.tree.listing(PUBLIC, ["not an id"])
        self.refused("M/A/p", "conformance/PASSING.txt:1:")
        self.tree.listing(PUBLIC, [])
        with open(self.tree.path(*judge.QUARANTINE_FILE), "a") as f:
            f.write("M/A/p again\n")
        self.refused("M/A/p", "conformance/quarantine.txt:3: 'M/A/p' is listed twice", named=True)

    def test_a_request_that_is_not_one_probe_id(self):
        self.quarantined("M/A/p")
        for bad in ("M/A", "M/A/", "M/A/p/q", "M/A/p.swift", "../A/p", "M/A/p\n", "", "M/A/*", "_holdout/A/p"):
            with self.subTest(bad=bad):
                before = files(self.tree.root), files(self.main)
                code, out = self.tree.conform("--discard", bad, "--oracle-daemon", self.daemon)
                self.assertEqual(code, 2, out)
                self.assertIn("--discard takes one probe id <Module>/<Area>/<name>", out)
                self.assertEqual((files(self.tree.root), files(self.main)), before)

    def test_no_other_mode_goes_with_it(self):
        self.quarantined("M/A/p")
        before = files(self.tree.root), files(self.main)
        for more in (("--filter", "M/A"), ("--holdout",), ("--ratchet",), ("--gate",), ("--baseline",), ("--verify-judges",), ("--selftest",),
                     ("--no-write",), ("--record",), ("--json",), ("--verbose",), ("--results", self.tree.results)):
            with self.subTest(more=more):
                code, out = self.discard("M/A/p", *more)
                self.assertEqual(code, 2, out)
                self.assertIn("--discard takes one probe id", out)
        code, out = self.tree.conform("--discard", "M/A/p")
        self.assertEqual(code, 2, out)
        self.assertIn("--discard with --root needs --oracle-daemon", out)
        code, out = self.tree.conform("--discard", "M/A/p", "--oracle-daemon", os.path.join(self.main, "nowhere"))
        self.assertEqual(code, 2, out)
        self.assertIn("there is no oracle daemon at", out)
        code, out = self.tree.conform("--no-write", "--oracle-daemon", self.daemon)
        self.assertEqual(code, 2, out)
        self.assertIn("--oracle-daemon belongs to --discard", out)
        self.assertEqual((files(self.tree.root), files(self.main)), before)

    def test_another_daemon_is_refused_for_the_tree_of_this_repository(self):
        """Without --root the tree is this repository's, whose cache only the root worktree's
        daemon clears: a daemon named for it would leave that cache holding the probe."""
        self.cached("M/A/p")
        before = files(self.main)
        done = subprocess.run([sys.executable, "-B", base.CONFORM, "--discard", "M/A/p", "--oracle-daemon", self.daemon],
                              stdin=subprocess.DEVNULL, text=True, capture_output=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 2, done.stderr)
        self.assertIn("--oracle-daemon belongs to --discard with --root", done.stderr)
        self.assertEqual(done.stdout, "")
        self.assertEqual(files(self.main), before)


class Unquarantined(Case):
    """The exception in ADR-0108. The two branches can have independent histories."""
    probe = "M/A/public_only_name"

    def setUp(self):
        super().setUp()
        self.tree.probe(self.probe, golden=None)
        self.tree.probe("M/A/other")
        self.tree.probe("M/A/" + SECRET, HOLDOUT, golden=None)
        self.tree.probe("M/A/kept", HOLDOUT)
        self.tree.listing(PUBLIC, ["M/A/other note " + self.probe, "# " + self.probe, self.probe + "2"])
        self.git("init", "-b", "main")
        self.commit()
        self.git("branch", "item")

    def git(self, *args):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
        done = subprocess.run(["git", "-C", self.tree.root, "-c", "user.name=test", "-c", "user.email=t@example.invalid",
                               *args], env=env, text=True, capture_output=True)
        self.assertEqual(done.returncode, 0, done.stderr)
        return done.stdout.strip()

    def commit(self):
        self.git("add", "--", "conformance")
        self.git("commit", "-m", "fixture", "--", "conformance")

    def answer(self, status="crash", probe=None, kind=PUBLIC):
        probe = probe or self.probe
        path = self.cached(probe, kind == HOLDOUT, status, self.tree.read(self.tree.source(probe, kind)))
        # Make chronology independent of directory order, clock resolution and execution speed.
        os.utime(os.path.join(self.cache, path), (self.entries, self.entries))
        return path

    def request(self, **fields):
        job = dict(id="job", kind="run", worktree=self.tree.root, probes=["M/A/other"])
        job.update(fields)
        self.tree.write(os.path.join(self.main, "oracle", "queue", "job.json"), json.dumps(job))

    def removed(self, probe, kind, entries):
        before, oracle = files(self.tree.root), files(self.main)
        del before[os.path.relpath(self.tree.source(probe, kind), self.tree.root)]
        for entry in entries:
            del oracle[os.path.join("oracle", "cache", entry)]
        code, out = self.discard(probe)
        self.assertEqual(code, 0, out)
        self.assertNotIn(SECRET, out)
        self.assertNotIn(self.probe.split("/")[-1], out)
        self.assertEqual(files(self.tree.root), before)
        self.assertEqual(files(self.main), oracle)

    def test_last_answer_for_the_public_source_is_a_crash(self):
        self.git("switch", "item")
        self.request()
        self.cached("M/A/other")
        mine = [self.answer("build_error"), self.answer(), self.cached(self.probe, True, "build_error", "// older")]
        self.removed(self.probe, PUBLIC, mine)

    def test_timeout_of_a_holdout_source_is_discarded_without_naming_any_probe(self):
        probe = "M/A/" + SECRET
        self.answer()
        self.removed(probe, HOLDOUT, [self.answer("timeout", probe, HOLDOUT)])

    def test_outstanding_probe_or_area_request(self):
        self.answer()
        for fields in (dict(probes=["M/A/other", self.probe]), dict(area="M/A")):
            with self.subTest(fields=fields):
                self.request(**fields)
                self.refused(self.probe, "an oracle request for the probe or its area is outstanding")

    def test_area_request_keeps_its_area_even_if_the_source_arrives_later(self):
        # Exercise the job writer (oracle/README.md, "Job") without starting a daemon.
        publish = runpy.run_path(os.path.join(REPO, "harness", "oracle-request"))["publish"]
        queue = os.path.join(self.main, "oracle", "queue")
        os.makedirs(queue)
        os.remove(self.tree.source(self.probe))
        publish(queue, "job", self.tree.root, SimpleNamespace(kind="run", area="M/A", probes=[]))
        with open(os.path.join(queue, "job.json")) as f:
            job = json.load(f)
        self.assertEqual(job["area"], "M/A")
        self.assertNotIn(self.probe, job["probes"])
        self.tree.probe(self.probe, golden=None)
        self.answer()
        self.refused(self.probe, "an oracle request for the probe or its area is outstanding")

    def test_invalid_queue_or_cache_entry(self):
        self.answer()
        for directory, reason in (("queue", "the outstanding oracle requests cannot be checked"),
                                  ("cache/results", "the oracle cache cannot be read")):
            home = os.path.join(self.main, "oracle", directory)
            os.makedirs(home, exist_ok=True)
            for name, make in (("invalid.json", os.mkdir), ("invalid.json", os.mkfifo),
                               ("invalid.json", lambda path: os.symlink("missing", path)),
                               ("invalid.json", lambda path: self.tree.write(path, '{"' + SECRET + '":1,"' + SECRET + '":2}')),
                               (".hidden.json", lambda path: self.tree.write(path, "{}")),
                               ("other.JSON", lambda path: self.tree.write(path, "{}"))):
                with self.subTest(directory=directory, name=name, make=make):
                    path = os.path.join(home, name)
                    make(path)
                    self.refused(self.probe, reason)
                    os.rmdir(path) if os.path.isdir(path) else os.unlink(path)

    def test_bad_cache_identity_does_not_authorize_discard(self):
        path = os.path.join(self.cache, self.answer())
        self.tree.edit(path, cache=True)
        self.refused(self.probe, "the oracle cache cannot be read")
        self.tree.edit(path, cache=1, oracle_env_sha256="f" * 64)
        self.refused(self.probe, "the oracle cache cannot be read")

    def test_a_damaged_id_cannot_hide_a_newer_answer(self):
        self.answer()
        path = os.path.join(self.cache, self.answer("build_error"))
        self.tree.edit(path, id="M/A/other")
        self.refused(self.probe, "the oracle cache cannot be read")

    def test_unexpected_daemon_diagnostics_are_private(self):
        probe = "M/A/" + SECRET
        self.answer("timeout", probe, HOLDOUT)
        with open(self.daemon, "w") as f:
            f.write("import sys\nprint('oracle-daemon: ' + sys.argv[2], file=sys.stderr)\nsys.exit(2)\n")
        self.refused(probe, "unrecognized refusal from the oracle daemon")

    def test_forwarded_daemon_diagnostics_redact_the_probe_id(self):
        probe = "M/A/" + SECRET
        self.answer("timeout", probe, HOLDOUT)
        for status, reason, expected in (
                (1, "could not unlink ", "could not unlink <probe>"),
                (2, "the oracle cache cannot be read: ", "the oracle cache cannot be read: <probe>")):
            with self.subTest(status=status):
                with open(self.daemon, "w") as f:
                    f.write(f"import sys\nprint({reason!r} + sys.argv[2], file=sys.stderr)\nsys.exit({status})\n")
                self.refused(probe, expected, code=5 if status == 1 else 2)

    def test_discard_requires_confirmation_of_at_least_one_cache_removal(self):
        self.answer()
        for report in ('{"forgotten": 0}', '{"forgotten": 0, "forgotten": 1}', '{"forgotten": 1, "error": "failed"}'):
            with self.subTest(report=report):
                with open(self.daemon, "w") as f:
                    f.write("print(%r)\n" % report)
                self.refused(self.probe, "did not say how many cache entries it removed", code=5)

    def test_newer_build_error_in_the_other_set_prevents_discard(self):
        self.answer()
        path = self.cached(self.probe, holdout=True, status="build_error", source=self.tree.read(self.tree.source(self.probe)))
        os.utime(os.path.join(self.cache, path), (self.entries, self.entries))
        self.refused(self.probe, "the last oracle answer was a build error")

    def test_bad_status_cannot_quote_a_probe_name(self):
        probe = "M/A/" + SECRET
        self.answer("timeout", probe, HOLDOUT)
        self.tree.write(self.tree.path(*judge.STATUS_FILE), '{"%s":1,"%s":2}' % (probe, probe))
        self.refused(probe, "conformance/STATUS.json cannot be read")

    def test_quarantine_does_not_require_the_exception(self):
        self.tree.listing(HOLDOUT, [self.probe])
        self.commit()
        self.tree.listing(HOLDOUT, [])
        self.commit()
        self.tree.quarantine(self.probe)
        self.request(area="M/A")
        self.answer("build_error")
        code, out = self.discard(self.probe)
        self.assertEqual(code, 0, out)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "")
        self.assertFalse(os.path.exists(self.tree.source(self.probe)))

    def test_no_answer(self):
        self.cached(self.probe + "2", status="crash")
        self.refused(self.probe, "no oracle answer is recorded")

    def test_other_source_only(self):
        self.answer()
        self.tree.write(self.tree.source(self.probe), "// different\n")
        self.refused(self.probe, "all oracle answers are for another source")

    def test_last_answer_was_a_build_error(self):
        self.answer("timeout")
        self.answer("build_error")
        self.refused(self.probe, "the last oracle answer was a build error")

    def test_other_last_status(self):
        self.answer()
        for status in ("quarantined", "golden", "error", SECRET):
            with self.subTest(status=status):
                self.answer(status)
                self.refused(self.probe, "the last oracle answer was neither a crash nor a timeout")

    def test_indeterminate_last_answer(self):
        self.answer()
        path = os.path.join(self.cache, self.answer("build_error"))
        os.utime(path, (1, 1))
        self.refused(self.probe, "cannot tell which oracle answer was last")

    def test_bad_old_public_lines_do_not_name_a_holdout_probe(self):
        probe = "M/A/" + SECRET
        self.answer("timeout", probe, HOLDOUT)
        self.tree.listing(PUBLIC, [probe, probe])
        self.refused(probe, "conformance/PASSING.txt:2: is listed twice")
        self.tree.listing(PUBLIC, [])
        self.tree.quarantine(probe, probe)
        self.refused(probe, "conformance/quarantine.txt:2: is listed twice")

    def test_current_golden_or_passing_line_in_either_set(self):
        self.answer()
        for kind in (PUBLIC, HOLDOUT):
            with self.subTest(kind=kind):
                path = self.tree.golden_path(self.probe, kind)
                self.tree.write(path, "{}")
                self.refused(self.probe, HAS_GOLDEN)
                os.remove(path)
                self.tree.listing(kind, [self.probe])
                self.refused(self.probe, LISTED)
                self.tree.listing(kind, [])

    def past(self, main, golden, kind):
        if not main:
            self.git("switch", "item")
        path = self.tree.golden_path(self.probe, kind) if golden else self.tree.path(*judge.PASSING_FILES[kind])
        self.tree.write(path, "{}" if golden else "  " + self.probe + "\tnote # comment\n")
        self.commit()
        os.remove(path)
        self.commit()
        if main:
            self.git("switch", "item")
        self.answer()
        self.refused(self.probe, "a golden was in the history" if golden else "the history lists it as passing")

    def test_golden_only_in_item_history(self):
        self.past(False, True, PUBLIC)

    def test_golden_only_in_main_history(self):
        self.past(True, True, HOLDOUT)

    def test_passing_line_only_in_item_history(self):
        self.past(False, False, HOLDOUT)

    def test_passing_line_only_in_main_history(self):
        self.past(True, False, PUBLIC)

    def test_a_merge_that_dropped_the_passing_line_does_not_hide_it(self):
        self.git("switch", "-c", "side")
        self.tree.listing(PUBLIC, [self.probe])
        self.commit()
        self.git("switch", "item")
        self.git("merge", "-s", "ours", "side", "-m", "merge")
        self.answer()
        self.refused(self.probe, "the history lists it as passing")

    def test_unreadable_history(self):
        self.answer()
        self.git("branch", "-m", "renamed")
        self.refused(self.probe, "the history of the branch and main cannot be read")

    def test_shallow_history(self):
        self.answer()
        self.tree.write(self.tree.path(".git", "shallow"), self.git("rev-parse", "HEAD") + "\n")
        self.refused(self.probe, "the history of the branch and main cannot be read")

    def test_bad_historical_list(self):
        self.answer()
        self.tree.listing(HOLDOUT, [SECRET])
        self.commit()
        self.tree.listing(HOLDOUT, [])
        self.refused(self.probe, "the history of the branch and main cannot be read")


class Again(Case):
    def test_a_discard_whose_source_is_gone_already_is_carried_on(self):
        self.tree.probe("M/A/passes")
        self.quarantined("M/A/p")
        self.quarantined("M/A/other")
        os.remove(self.tree.source("M/A/p"))
        code, out = self.discard("M/A/p")
        self.assertEqual(code, 0, out)
        self.assertIn("its source was gone already", out)
        self.assertIn("the oracle cache held 0 entries of it", out)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "M/A/other" + NOTE)
        # Carried through, it is no longer a discard of a quarantined probe.
        self.refused("M/A/p", NOT_QUARANTINED)

    def test_a_cache_that_cannot_be_cleared_stops_it_before_the_tree_changes(self):
        self.quarantined("M/A/p")
        self.cached("M/A/p")
        broken = os.path.join(self.cache, "results", "0" * 64 + ".json")
        with open(broken, "w") as f:
            f.write("{")
        self.refused("M/A/p", "ended with status 1 (nothing was forgotten: oracle/cache/results/" + os.path.basename(broken) + ": the cache entry is not JSON", code=5)
        env = dict(os.environ, NASHI_ORACLE_IDLE_SECONDS="0.01")  # limit: the idle daemon runs it out
        done = subprocess.run([sys.executable, "-B", self.daemon], capture_output=True, text=True, timeout=HANG_LIMIT, env=env)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("set aside oracle/cache/results/" + os.path.basename(broken), done.stderr)
        rejected = os.path.join(self.cache, "rejected")
        self.assertEqual(len(os.listdir(rejected)), 1)
        with open(os.path.join(rejected, os.listdir(rejected)[0], "entry")) as f:
            self.assertEqual(f.read(), "{")
        code, out = self.discard("M/A/p")
        self.assertEqual(code, 0, out)
        self.assertIn("the oracle cache held 1 entry of it", out)
        self.assertEqual(os.listdir(os.path.join(self.cache, "results")), [])

    def test_a_failed_cache_unlink_names_the_entry_and_keeps_the_tree(self):
        self.quarantined("M/A/p")
        relative = self.cached("M/A/p")
        with open(self.daemon) as f:
            script = f.read()
        with open(self.daemon, "w") as f:
            f.write(script.replace('            os.unlink(path)',
                                   '            raise PermissionError(13, "Permission denied", path)'))
        self.refused("M/A/p", "0 of the probe's 1 cache entries were removed and the next could not be unlinked "
                     "(oracle/cache/" + relative + ": Permission denied)", code=5)
        status, out, error = self.forget("--forget", "M/A/p")
        self.assertEqual((status, out), (1, ""))
        self.assertIn("(oracle/cache/" + relative + ": Permission denied)", error)

    def test_supervised_daemon_rechecks_eligibility_and_only_writes_cache(self):
        target = os.path.join(self.main, "tools", "comparator")
        os.makedirs(target)
        for name in ("judge.py", "compare.py"):
            shutil.copy(os.path.join(HERE, name), target)
        for name in ("target_modules.py", "optional_libraries.py"):
            shutil.copy(os.path.join(REPO, "harness", name), os.path.join(self.main, "harness"))
        probe = "M/A/p"
        entry = os.path.join(self.cache, self.cached(probe))
        self.quarantined(probe)
        self.tree.listing(PUBLIC, [probe])
        before = files(self.tree.root)
        status, out, error = self.forget("--discard-cache", self.tree.root, probe)
        self.assertEqual((status, out), (2, ""), error)
        self.assertIn("the discard no longer satisfies the conformance checks", error)
        self.assertTrue(os.path.isfile(entry))
        self.assertEqual(files(self.tree.root), before)
        self.tree.listing(PUBLIC, [])
        before = files(self.tree.root)
        self.assertEqual(self.forget("--discard-cache", self.tree.root, probe), (0, '{"forgotten": 1}\n', ""))
        self.assertFalse(os.path.lexists(entry))
        self.assertEqual(files(self.tree.root), before)

    def test_a_daemon_that_does_not_answer_as_agreed_stops_it(self):
        self.quarantined("M/A/p")
        for script, expect in (("print('{}')", "did not say how many cache entries it removed"),
                               ("print('{\"forgotten\": true}')", "did not say how many cache entries it removed"),
                               ("print('{\"forgotten\": -1}')", "did not say how many cache entries it removed"),
                               ("print('[3]')", "did not say how many cache entries it removed"),
                               ("import sys; print('{\"forgotten\": 0}'); sys.exit(3)", "ended with status 3")):
            with self.subTest(script=script):
                with open(self.daemon, "w") as f:
                    f.write(script + "\n")
                self.refused("M/A/p", expect, code=5)

    def test_a_source_that_cannot_be_removed_leaves_the_probe_quarantined(self):
        if os.geteuid() == 0:
            self.skipTest("root removes entries of a directory it may not write")
        self.quarantined("M/A/p")
        self.cached("M/A/p")
        area = os.path.dirname(self.tree.source("M/A/p"))
        os.chmod(area, 0o555)
        self.addCleanup(lambda: os.path.isdir(area) and os.chmod(area, 0o755))
        code, out = self.discard("M/A/p")
        self.assertEqual(code, 5, out)
        self.assertIn("the discard stopped half-way (Permission denied); the probe is still quarantined", out)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "M/A/p" + NOTE)
        self.assertTrue(os.path.isfile(self.tree.source("M/A/p")))
        os.chmod(area, 0o755)
        code, out = self.discard("M/A/p")
        self.assertEqual(code, 0, out)
        self.assertIn("its source is removed", out)
        self.assertIn("the oracle cache held 0 entries of it", out)
        self.assertEqual(self.tree.read(*judge.QUARANTINE_FILE), "")


class Forget(Case):
    def test_it_removes_the_entries_of_the_probe_in_both_sets_and_no_other(self):
        mine = [self.cached("M/A/p"), self.cached("M/A/p", source="// older\n", status="timeout"), self.cached("M/A/p", holdout=True)]
        others = [self.cached("M/A/p2"), self.cached("M/A/P"), self.cached("N/A/p", holdout=True)]
        unfinished = os.path.join(self.cache, "results", "0" * 64 + ".json.123.tmp")
        with open(unfinished, "w") as f:
            f.write('{"id": "M/A/p"')
        self.assertEqual(self.forget("--forget", "M/A/p"), (0, '{"forgotten": 3}\n', ""))
        self.assertEqual([os.path.lexists(os.path.join(self.cache, relative)) for relative in mine + others], [False] * 3 + [True] * 3)
        self.assertTrue(os.path.isfile(unfinished))
        self.assertEqual(self.forget("--forget", "M/A/p"), (0, '{"forgotten": 0}\n', ""))

    def test_no_cache_holds_nothing(self):
        self.assertEqual(self.forget("--forget", "M/A/p"), (0, '{"forgotten": 0}\n', ""))
        self.assertFalse(os.path.lexists(self.cache))

    def test_an_entry_that_cannot_say_whose_it_is_stops_it_and_nothing_is_removed(self):
        results = os.path.join(self.cache, "results")
        name = "f" * 64 + ".json"
        for make, expect in ((lambda path: self.tree.write(path, "{"), "is not JSON"),
                             (lambda path: self.tree.write(path, "[]"), "does not say which probe it is of"),
                             (lambda path: self.tree.write(path, '{"id": 3}'), "does not say which probe it is of"),
                             (lambda path: self.tree.write(path, '{"id": "M/A/p", "id": "M/A/q"}'), "states the key 'id' twice"),
                             (lambda path: os.symlink(os.path.basename(self.entry), path), "is not a regular file"),
                             (lambda path: os.mkdir(path), "is not a regular file"),
                             (lambda path: os.mkfifo(path), "is not a regular file")):
            for holdout in (False, True):
                with self.subTest(expect=expect, holdout=holdout):
                    shutil.rmtree(self.cache, ignore_errors=True)
                    self.entry = os.path.join(self.cache, self.cached("M/A/p"))
                    self.cached("M/A/p", holdout=True)
                    directory = os.path.join(self.cache, "conformance", "goldens", "_holdout") if holdout else results
                    make(os.path.join(directory, name))
                    before = files(self.main)
                    code, out, err = self.forget("--forget", "M/A/p")
                    self.assertEqual((code, out), (1, ""), err)
                    self.assertIn(expect, err)
                    self.assertIn("oracle-daemon: nothing was forgotten: oracle/cache/%s: " % os.path.relpath(os.path.join(directory, name), self.cache), err)
                    self.assertEqual(files(self.main), before)

    def test_a_cache_directory_that_is_not_one(self):
        self.cached("M/A/p", holdout=True)
        self.tree.write(os.path.join(self.cache, "results"), "")
        before = files(self.main)
        code, out, err = self.forget("--forget", "M/A/p")
        self.assertEqual((code, out), (1, ""), err)
        self.assertIn("oracle/cache/results is not a directory", err)
        self.assertEqual(files(self.main), before)

    def test_any_other_command_line_is_refused_and_starts_no_daemon(self):
        self.cached("M/A/p")
        before = files(self.main)
        for arguments in (("--forget",), ("--forget", "M/A/p", "M/A/q"), ("M/A/p",), ("--forget", "M/A"), ("--forget", "M/A/p\n"),
                          ("--forget", "../A/p"), ("--help",), ("--forget=M/A/p",)):
            with self.subTest(arguments=arguments):
                code, out, err = self.forget(*arguments)
                self.assertEqual((code, out), (2, ""), err)
                self.assertIn("oracle-daemon: ", err)
        self.assertEqual(files(self.main), before)


class Contract(unittest.TestCase):
    def test_the_readme_and_the_command_state_the_discard(self):
        with open(os.path.join(HERE, "README.md")) as f:
            readme = " ".join(f.read().split())
        for sentence in ("**`--discard <Module>/<Area>/<name>`**", "It is the only thing that takes a line out of `quarantine.txt`.",
                         "`--discard` exits 0 when the probe is discarded, 2 when it is refused, and 5 when it stopped half-way.",
                         "Always discard a quarantined probe. It is never edited in place.",
                         "Repair an unquarantined probe that did not build in place.",
                         "For one that crashed or timed out, repair it in place or discard it if all these checks pass.",
                         "No outstanding oracle request names the probe or its area.",
                         "The last cached answer for the current source was a crash or timeout",
                         "Neither set holds a golden or a passing line for the id, and neither ever did in the history of the branch and main.",
                         "has `harness/oracle-daemon --forget <id>` of the root worktree remove every entry the oracle cache holds for the id"):
            self.assertIn(sentence, readme)
        with open(base.CONFORM) as f:
            command = f.read()
        self.assertIn("tools/conform --discard <Module>/<Area>/<name>", command)
        self.assertIn("DISCARD_FAILED = 5", command)
        with open(os.path.join(REPO, "harness", "oracle-daemon")) as f:
            self.assertIn("harness/oracle-daemon --forget <probe-id>", f.read())

    def test_the_prompt_limits_deletion_to_quarantine_and_the_adr_0108_exception(self):
        with open(os.path.join(REPO, "PROMPT.md")) as f:
            prompt = f.read()
        self.assertIn("3. Do not rewrite probes or goldens to fit the implementation. Only a re-run of the oracle can update a golden. "
                      "A probe may be deleted or skipped only when the quarantine rules of §7.2 apply, with one exception: "
                      "the probe author may delete, through `tools/conform --discard` alone, a probe for which the oracle's last "
                      "answer is a crash or a timeout of the simulator, which never had a golden and was never in a passing list "
                      "(ADR-0108). How Nashi's own code does on a probe is never a reason to delete it.", prompt.splitlines())
        self.assertIn("5. For probes that crashed or timed out, do not create a golden; return the logs. The author fixes it as "
                      "an error on the probe side, or discards it when §2.3 item 3 allows.", prompt.splitlines())
        self.assertIn("Fix or discard probes that produced build errors, crashes, or quarantine.", prompt)


if __name__ == "__main__":
    unittest.main()
