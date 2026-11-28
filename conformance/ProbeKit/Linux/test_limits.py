# SPDX-License-Identifier: Apache-2.0
"""Tests of what the Linux probe runner (runner.py) does about the memory a build takes
(README.md, "Builds that are ended" and "Parts"), against the stand-ins of test_runner.py, and of
the real harness/limited against what those sections say of it.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import signal
import subprocess
import sys
import tempfile
import time
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, HERE)
import runner  # noqa: E402
from test_runner import Tree  # noqa: E402

LIMITED = os.path.join(REPO, "harness", "limited")
MIB = 1024 * 1024


def limited_module():
    loader = importlib.machinery.SourceFileLoader("limited_for_runner", LIMITED)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("limited_for_runner", loader))
    loader.exec_module(module)
    return module


limited = limited_module()


def daemon_module():
    """harness/build-daemon, for the line it writes of a build whose second step failed."""
    path = os.path.join(REPO, "harness", "build-daemon")
    loader = importlib.machinery.SourceFileLoader("build_daemon_for_runner", path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("build_daemon_for_runner", loader))
    here = os.getcwd()
    os.chdir(REPO)  # the daemon asks git for the worktree it is started in
    try:
        loader.exec_module(module)
    finally:
        os.chdir(here)
    return module


TARGET_LINE = daemon_module().TARGET_LINE % "Sources/ObjCRuntime/build-frameworks ended with status 3"
MEMORY_LINE = limited.MEMORY_LINE % (8366456832, 1, "8366456832 bytes")
REACHED = ("the kernel killed 1 of its processes at the memory limit of its scope, 8366456832 bytes "
           "(harness/limited; the scope's memory.peak was 8366456832 bytes)")
SILENT = "it failed and its log names no error, as that of a build does which a signal or the memory limit of its scope ended"
SIGNAL_LINE = "error: compile command failed due to signal 9 (use -v to see invocation)"
SIGNALLED = "signal 9 ended the compile command of it, and no line of harness/limited says that the memory limit of its scope was reached"
ENDED = "the build was ended, not failed by the compiler: %s. It was asked for %s, and each one ended that way; the last had %s for its compile jobs, and its log is %s. This is a verdict on no probe: %s"
PROGRESS = "$ swift build\nBuilding for debugging...\n[109 / 495] ProbeStage\n[110 / 495] ProbeStage\n"

# Stands before the stand-in for harness/build-request. It notes the CPUs the runner has asked
# of harness/limited for this build, and, as `ended.mode` says, answers as the build daemon does
# for a build that was ended: `kind` is what the log shows of it, `above` the CPUs asked for with
# which the build is no longer ended (a build with every CPU always is), `when` a word in the name
# of a staged file without which the build is not ended. With `quote` it leaves the build to the
# stand-in and gives its failed answer a log in which the compiler quotes a source that holds the
# lines of harness/limited and of a compiler whose command was killed. The kinds: `memory` the
# line of harness/limited, `signal` the compiler's line of a command that was killed, each also
# `-with-errors` that are of no source; `silent` nothing; `fallback` nothing but the line with
# which harness/limited still runs the command; `refused` a line with which it does not;
# `crash` the compiler's line of a command that ended itself, which is no ended build;
# `target` the line of the build daemon for modules that were not built for the Nashi target,
# with nothing of a compiler: no ended build either, and a failure with whatever is staged.
BEFORE = r'''#!/usr/bin/env python3
import json, os, subprocess, sys
root = os.getcwd()
stage = os.path.join(root, "conformance", "ProbeKit", "Linux", "Stage")
request = os.path.join(root, ".harness", "limited", "cpus")
cpus = open(request).read() if os.path.exists(request) else None
with open(os.path.join(root, "ended.calls"), "a") as f:
    f.write(json.dumps(cpus) + "\n")
mode = json.load(open(os.path.join(root, "ended.mode"))) if os.path.exists(os.path.join(root, "ended.mode")) else {}
files = sorted(os.path.relpath(os.path.join(base, name), stage) for base, _, names in os.walk(stage) for name in names)
log = os.path.join(root, "ended.log")
if mode.get("quote"):
    done = subprocess.run([os.path.join(root, "gateway")] + sys.argv[1:], stdout=subprocess.PIPE)
    answer = json.loads(done.stdout)
    if not answer["build_ok"]:
        with open(log, "w") as f:
            f.write("$ swift build\n 3 | @MEMORY@\n 4 | @SIGNAL@\nerror: fatalError\n")
        answer["log"] = log
    print(json.dumps(answer))
    sys.exit(done.returncode)
if mode.get("kind") == "target":
    with open(os.path.join(root, "gateway.calls"), "a") as f:
        f.write(json.dumps(files) + "\n")
    with open(log, "w") as f:
        f.write(@PROGRESS@ + "@TARGET@\n")
    print(json.dumps({"id": "x", "build_ok": False, "tests_ok": None, "target_ok": False, "ok": False, "diagnostics": [], "log": log, "tail": ""}))
    sys.exit(3)
ended = "kind" in mode and (cpus is None or int(cpus) > mode.get("above", 0)) and any(mode.get("when", "") in name for name in files)
if not ended:
    os.execv(os.path.join(root, "gateway"), [os.path.join(root, "gateway")] + sys.argv[1:])
with open(os.path.join(root, "gateway.calls"), "a") as f:
    f.write(json.dumps(files) + "\n")
diagnostics = []
with open(log, "w") as f:
    f.write(@PROGRESS@)
    if mode["kind"] in ("memory", "memory-with-errors"):
        f.write("@MEMORY@\n")
    if mode["kind"] in ("signal", "signal-with-errors"):
        f.write("@SIGNAL@\n")
    if mode["kind"] == "crash":
        f.write("error: compile command failed due to signal 11 (use -v to see invocation)\n")
    if mode["kind"] == "fallback":
        f.write("harness/limited: cgroup scope unavailable; falling back to ulimit\n")
    if mode["kind"] == "refused":
        f.write("harness/limited: cgroup scope unavailable; falling back to ulimit\nharness/limited: swift: command not found\n")
    if mode["kind"] in ("memory-with-errors", "signal-with-errors"):
        # What a build that lost a compiler may go on to print: errors that are of no source.
        named = [name for name in files if "Mod_" in name][0]
        diagnostics = [{"file": os.path.relpath(os.path.join(stage, named), root), "line": 3, "column": 8, "severity": "error", "message": "no such module 'Combine'"},
                       {"file": "conformance/ProbeKit/Linux/Host/main.swift", "line": 4, "column": 8, "severity": "error", "message": "no such module 'ProbeStage'"}]
        f.write("error: Build failed\n")
print(json.dumps({"id": "x", "build_ok": False, "tests_ok": None, "ok": False, "diagnostics": diagnostics, "log": log, "tail": ""}))
sys.exit(3)
'''.replace("@MEMORY@", MEMORY_LINE).replace("@SIGNAL@", SIGNAL_LINE).replace("@TARGET@", TARGET_LINE).replace("@PROGRESS@", repr(PROGRESS))

# Stands in for harness/limited: it says the limits `limits.json` holds and runs a command as it
# is, noting whether a request for CPUs lay in the tree as it did.
LIMITER = r'''#!/usr/bin/env python3
import json, os, sys
if sys.argv[1:] == ["--limits"]:
    with open(os.path.join(os.getcwd(), "limiter.asked"), "a") as f:
        f.write("asked\n")
    path = os.path.join(os.getcwd(), "limits.json")
    sys.stdout.write(open(path).read() if os.path.exists(path) else "")
    sys.exit(0 if os.path.exists(path) else 2)
root = os.path.dirname(os.path.abspath(sys.argv[0]))
with open(os.path.join(root, "limiter.ran"), "a") as f:
    f.write(json.dumps(os.path.lexists(os.path.join(root, ".harness", "limited", "cpus"))) + "\n")
os.execvp(sys.argv[1], sys.argv[1:])
'''


class LimitsCase(unittest.TestCase):
    def setUp(self):
        self.tree = Tree(self)
        for name, text in (("before", BEFORE), ("limiter", LIMITER)):
            self.tree.write(name, text)
            os.chmod(self.tree.path(name), 0o755)
        self.limits(cpus=6, memory=8366456832)

    def limits(self, cpus, memory):
        self.tree.write("limits.json", json.dumps({"cpus": cpus, "memory_max": memory}))

    def ended(self, **mode):
        self.tree.write("ended.mode", json.dumps(mode))

    def run_once(self, attributes=(), **options):
        """One run of a runner that builds through `before` and under the stand-in limiter.
        Returns the stop that ended it (None: it ran to its end), what it printed on standard
        error, the staged files of each build it asked for, and the CPUs asked for with each."""
        built = len(self.tree.gateway_calls()) if os.path.exists(self.tree.path("gateway.calls")) else 0
        asked = len(self.cpus())
        made = runner.Runner(self.tree.root, gateway=[self.tree.path("before")], registry=self.tree.runner.registry, limiter=[self.tree.path("limiter")])
        made.launch_allowance = 2.0
        for name, value in dict(attributes).items():
            setattr(made, name, value)
        printed, stop = io.StringIO(), None
        with contextlib.redirect_stderr(printed):
            try:
                made.run(**options).close()
            except runner.Stop as caught:
                stop = caught
        later = self.tree.gateway_calls()[built:] if os.path.exists(self.tree.path("gateway.calls")) else []
        calls = [sorted(name for name in call if "Mod_" in name or "held_" in name or "again" in name) for call in later]
        return stop, printed.getvalue(), calls, self.cpus()[asked:]

    def cpus(self):
        if not os.path.exists(self.tree.path("ended.calls")):
            return []
        with open(self.tree.path("ended.calls")) as f:
            return [json.loads(line) for line in f]

    def excluded(self):
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            return json.load(f)

    def statuses(self, identifiers, held=False):
        return {identifier: self.tree.document(identifier, held).get("status", "ok") for identifier in identifiers}

    def assertNothingLeft(self, identifiers):
        """A run that stopped left no result, no stage, and no request to harness/limited."""
        for identifier in identifiers:
            for public in (False, True):
                with self.assertRaises(FileNotFoundError):
                    self.tree.result(identifier, public=public)
        self.assertEqual(os.listdir(self.tree.runner.stage), [])
        self.assertFalse(os.path.lexists(self.tree.path(*runner.CPUS_REQUEST)))


def staged(*names):
    return sorted("probes/probe_Mod_Area_%s.swift" % name for name in names)


class Ended(LimitsCase):
    """A build that a signal or the memory limit ended is asked for again with fewer CPUs, and
    is never taken for a build that failed on a probe."""

    NAMES = ["p%d" % index for index in range(7)]

    def setUp(self):
        LimitsCase.setUp(self)
        self.ids = ["Mod/Area/" + name for name in self.NAMES]
        for identifier in self.ids:
            self.tree.probe(identifier)

    def test_each_kind_of_ended_build_is_asked_for_again_with_half_the_cpus_and_starts_no_search(self):
        for kind, shown in (("memory", REACHED), ("signal", SIGNALLED), ("silent", SILENT), ("fallback", SILENT)):
            self.ended(kind=kind, above=3)
            stop, printed, calls, cpus = self.run_once()
            self.assertIsNone(stop, kind)
            # The same build twice, of every probe: a search by halving would have built the
            # runner's own probes alone and then some of the probes.
            self.assertEqual(calls, [staged(*self.NAMES)] * 2, kind)
            self.assertEqual(cpus, [None, "3\n"], kind)
            self.assertEqual(printed, "conform: build 1 was ended, not failed by the compiler (%s); it is asked for again with 3 CPUs for its compile jobs\n" % shown, kind)
            self.assertEqual(self.statuses(self.ids), {identifier: "ok" for identifier in self.ids}, kind)
            self.assertEqual(self.excluded()["probes"], {}, kind)
            self.assertFalse(os.path.lexists(self.tree.path(*runner.CPUS_REQUEST)), kind)

    def test_the_request_for_fewer_cpus_is_there_for_the_builds_and_not_for_the_host(self):
        self.ended(kind="memory", above=3)
        stop, _, calls, cpus = self.run_once()
        self.assertEqual((stop, cpus), (None, [None, "3\n"]))
        with open(self.tree.path("limiter.ran")) as f:
            ran = [json.loads(line) for line in f]
        # Every launch of the host, of the self-check and of the probes, after the build that had the request.
        self.assertGreater(len(ran), 4)
        self.assertEqual(set(ran), {False})

    def test_a_build_that_is_ended_again_is_asked_for_a_second_time_with_one_cpu(self):
        self.ended(kind="memory", above=1)
        stop, printed, calls, cpus = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "3\n", "1\n"]))
        self.assertEqual(printed, "".join("conform: build %d was ended, not failed by the compiler (%s); it is asked for again with %s for its compile jobs\n"
                                          % (build, REACHED, count) for build, count in ((1, "3 CPUs"), (2, "1 CPU"))))
        self.assertEqual(self.statuses(self.ids), {identifier: "ok" for identifier in self.ids})

    def test_a_build_that_is_ended_every_time_ends_the_run_with_its_own_status_and_names_the_memory_limit(self):
        self.ended(kind="memory")
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual((stop.status, runner.LIMITED), (6, 6))
        self.assertEqual(stop.message, ENDED % (REACHED, "3 times", "1 CPU", self.tree.path("ended.log"), (
            "the build needs more memory than the memory limit harness/limited gives it (NASHI_MEM_MAX), or fewer sources in one build")))
        # Asked for at most twice more, the same build each time: no build of the runner's own
        # probes alone and none of a part of the probes, which are those of the search.
        self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "3\n", "1\n"]))
        self.assertEqual(printed.count("\n"), 2)
        self.assertNothingLeft(self.ids)
        # No probe is said not to compile on account of it.
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")))
        # The next run starts with every CPU again.
        self.ended()
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual((stop, printed, calls, cpus), (None, "", [staged(*self.NAMES)], [None]))

    def test_a_build_is_asked_for_again_twice_at_most_however_many_cpus_are_left(self):
        self.limits(cpus=16, memory=8366456832)
        self.ended(kind="memory")
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertIn("It was asked for 3 times, and each one ended that way; the last had 4 CPUs for its compile jobs", stop.message)
        self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "8\n", "4\n"]))
        # An odd number is halved downward, and never to none.
        self.limits(cpus=5, memory=8366456832)
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual(cpus, [None, "2\n", "1\n"])

    def test_a_build_whose_log_names_no_error_ends_the_run_the_same_way_and_no_cause_is_made_up(self):
        for kind in ("silent", "fallback"):
            self.ended(kind=kind)
            stop, _, calls, cpus = self.run_once()
            self.assertEqual(stop.status, runner.LIMITED, kind)
            self.assertEqual(stop.message, ENDED % (SILENT, "3 times", "1 CPU", self.tree.path("ended.log"), (
                "nothing in the log says what ended it; the memory limit harness/limited gives the build (NASHI_MEM_MAX) ends one this way "
                "when harness/limited cannot watch its scope, and so does a signal")), kind)
            self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "3\n", "1\n"]), kind)
            self.assertNothingLeft(self.ids)

    def test_a_build_in_which_a_command_was_killed_is_ended_whatever_errors_it_names(self):
        """The compiler's line of a command that signal 9 ended, where harness/limited wrote
        no line: with `error:` in the log, and with errors in a probe and in the host. No
        search by halving starts, and the cause is given as what the log shows of it."""
        for kind in ("signal", "signal-with-errors"):
            self.ended(kind=kind, above=1)
            stop, printed, calls, cpus = self.run_once()
            self.assertIsNone(stop, kind)
            self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "3\n", "1\n"]), kind)
            self.assertEqual(self.statuses(self.ids), {identifier: "ok" for identifier in self.ids}, kind)
            self.assertEqual(self.excluded()["probes"], {}, kind)
            self.ended(kind=kind)
            stop, printed, calls, cpus = self.run_once()
            self.assertEqual(stop.status, runner.LIMITED, kind)
            self.assertEqual(stop.message, ENDED % (SIGNALLED, "3 times", "1 CPU", self.tree.path("ended.log"), (
                "nothing in the log says who sent the signal; the kernel sends it at the memory limit harness/limited gives the build "
                "(NASHI_MEM_MAX) when harness/limited cannot watch its scope, and when the machine itself is out of memory")), kind)
            # The same build each time: none of the runner's own probes alone, none of some of the probes.
            self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 3, [None, "3\n", "1\n"]), kind)
            self.assertNotIn("no such module", stop.message)
            self.assertNothingLeft(self.ids)
            # No probe is said not to compile on account of it.
            self.assertEqual(self.excluded()["probes"], {}, kind)
            self.ended()
            self.run_once()

    def test_the_lines_of_a_killed_command_are_read_and_those_of_a_crashed_compiler_are_not(self):
        made = self.tree.runner
        path = self.tree.path("some.log")
        shown = "signal %d ended %s of it, and no line of harness/limited says that the memory limit of its scope was reached"
        for line, expected in ((SIGNAL_LINE, shown % (9, "the compile command")),
                               ("error: emit-module command failed due to signal 15 (use -v to see invocation)", shown % (15, "the emit-module command")),
                               ("error: link command failed due to signal 9", shown % (9, "the link command")),
                               ("clang: error: unable to execute command: Killed", shown % (9, "a command")),
                               ("swift-driver: error: unable to execute command: Terminated", shown % (15, "a command")),
                               ("\x1b[1;31merror: \x1b[0mcompile command failed due to signal 9 (use -v to see invocation)", shown % (9, "the compile command")),
                               # A compiler that ended itself crashed on what it was given.
                               ("error: compile command failed due to signal 11 (use -v to see invocation)", None),
                               ("error: compile command failed due to signal 6 (use -v to see invocation)", None),
                               ("error: compile command failed due to signal 90 (use -v to see invocation)", None),
                               ("error: compile command failed with exit code 1 (use -v to see invocation)", None),
                               ("error: link command failed with exit code 1", None),
                               ("clang: error: linker command failed due to signal (use -v to see invocation)", None),
                               ("error: unable to execute command: Segmentation fault", None),
                               # Only a line of the compiler's own, never one it quotes or one that goes on from another.
                               (" 3 | " + SIGNAL_LINE, None), ("/x/a.swift:3:1: " + SIGNAL_LINE, None), ("Killed", None), ("", None)):
            self.tree.write("some.log", PROGRESS + line + "\nerror: fatalError\n")
            self.assertEqual(made.signal_ended(path), expected, line)
        for log in (None, 3, "relative.log", self.tree.path("missing.log"), self.tree.root):
            self.assertIsNone(made.signal_ended(log), log)
        self.tree.write("some.log", SIGNAL_LINE + "\n" + "x" * runner.LOG_END + "\n")
        self.assertIsNone(made.signal_ended(path))

    def test_a_compiler_that_crashed_on_a_probe_is_searched_for_as_an_error_placed_in_no_probe(self):
        self.ended(kind="crash", when="_p3")
        stop, printed, calls, cpus = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(self.statuses(self.ids), dict({identifier: "ok" for identifier in self.ids}, **{"Mod/Area/p3": "build_error"}))
        self.assertEqual(calls.count([]), 1)
        self.assertEqual(calls[-1], staged("p0", "p1", "p2", "p4", "p5", "p6"))
        self.assertEqual(set(cpus), {None})
        self.assertNotIn("was ended", printed)

    def test_a_build_that_harness_limited_did_not_run_is_no_ended_build_and_stops_the_run_with_what_it_said(self):
        self.ended(kind="refused")
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual((stop.status, stop.message), (runner.FAILED, "harness/limited did not run the build: harness/limited: swift: command not found; the log is %s"
                                                       % self.tree.path("ended.log")))
        self.assertEqual((calls, cpus, printed), ([staged(*self.NAMES)], [None], ""))
        self.assertNothingLeft(self.ids)
        # Each line with which the real one refuses or cannot run a command is such a line.
        for arguments, environment in ((["nashi-no-such-command"], {}), (["true"], {"NASHI_MEM_MAX": "lots"}), (["true"], {"NASHI_TASKS_MAX": "0"}), ([], {})):
            env = {name: value for name, value in os.environ.items() if not name.startswith("NASHI_")}
            done = subprocess.run([LIMITED] + arguments, cwd=self.tree.root, env=dict(env, **environment), stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=120)
            self.assertNotEqual(done.returncode, 0)
            lines = [line for line in done.stderr.splitlines() if line != runner.LIMITER_FALLBACK]
            self.assertEqual(len(lines), 1, done.stderr)
            self.assertTrue(lines[0].startswith(runner.LIMITER_SAYS), done.stderr)
            self.assertIsNone(runner.LIMIT_REACHED.match(lines[0]))
            self.assertIsNone(runner.SAYS_ERROR.search(done.stderr))

    def test_modules_that_were_not_built_for_the_target_are_no_ended_build_and_stop_the_run_as_a_failure_outside_the_probes(self):
        self.ended(kind="target")
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual((stop.status, stop.message), (runner.FAILED, "the build failed without an error the build daemon could place; its log is %s"
                                                       % self.tree.path("ended.log")))
        # The build of every probe, then the one without a probe of the tree, which fails as well: no search, and no fewer CPUs.
        self.assertEqual((calls, cpus), ([staged(*self.NAMES), []], [None, None]))
        self.assertNotIn("was ended", printed)
        self.assertNothingLeft(self.ids)

    def test_a_build_with_one_cpu_cannot_be_asked_for_with_fewer(self):
        self.limits(cpus=1, memory=8366456832)
        self.ended(kind="memory")
        stop, printed, calls, cpus = self.run_once()
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertIn("It was asked for once, and each one ended that way; the last had every CPU harness/limited gives for its compile jobs", stop.message)
        self.assertEqual((calls, cpus, printed), ([staged(*self.NAMES)], [None], ""))
        self.limits(cpus=2, memory=8366456832)
        stop, printed, calls, cpus = self.run_once()
        self.assertIn("It was asked for 2 times, and each one ended that way; the last had 1 CPU for its compile jobs", stop.message)
        self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 2, [None, "1\n"]))

    def test_what_harness_limited_says_decides_whatever_the_build_printed_of_a_probe(self):
        """A build that lost a compiler names errors in a probe and in the host. Neither is
        taken: the probe is not left out, and the error outside the probes ends no run."""
        self.ended(kind="memory-with-errors", above=3)
        stop, printed, calls, cpus = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual((calls, cpus), ([staged(*self.NAMES)] * 2, [None, "3\n"]))
        self.assertEqual(self.statuses(self.ids), {identifier: "ok" for identifier in self.ids})
        self.assertEqual(self.excluded()["probes"], {})
        self.ended(kind="memory-with-errors")
        stop, _, _, _ = self.run_once()
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertNotIn("no such module", stop.message)

    def test_a_compiler_error_placed_in_no_probe_still_starts_the_search(self):
        """The stand-in's failed build with `error:` in its log and no diagnostic, and one
        with an error in the host: neither is an ended build, and the probe is found."""
        self.tree.probe("Mod/Area/p2", extra="// UNPLACED HostError")
        self.tree.probe("Mod/Area/p5", extra="// LINKS_BADLY")
        stop, printed, calls, cpus = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(self.statuses(self.ids), dict({identifier: "ok" for identifier in self.ids}, **{"Mod/Area/p2": "build_error", "Mod/Area/p5": "build_error"}))
        self.assertEqual(self.tree.document("Mod/Area/p5")["detail"], "the build fails with this probe and builds without it, and the compiler places the error in no probe")
        # The search: the build without any probe of the tree, once for each, and builds of some of the probes.
        self.assertEqual(calls.count([]), 2)
        self.assertGreater(len(calls), 7)
        self.assertEqual(calls[-1], staged("p0", "p1", "p3", "p4", "p6"))
        # No build was taken for an ended one: none was asked for with fewer CPUs.
        self.assertEqual(set(cpus), {None})
        self.assertNotIn("was ended", printed)

    def test_the_lines_of_harness_limited_quoted_from_a_source_show_nothing(self):
        self.tree.probe("Mod/Area/p3", extra="DOES_NOT_COMPILE")
        self.ended(quote=True)
        stop, printed, calls, cpus = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(self.tree.document("Mod/Area/p3")["status"], "build_error")
        self.assertEqual((len(calls), set(cpus)), (2, {None}))
        self.assertNotIn("was ended", printed)

    def test_a_build_that_was_ended_counts_toward_the_budget_and_a_budget_used_up_ends_the_run_as_limited(self):
        self.ended(kind="memory")
        stop, _, calls, cpus = self.run_once({"max_builds": 2})
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertIn("It was asked for 2 times", stop.message)
        self.assertEqual(cpus, [None, "3\n"])
        times = iter((0.0, 300.0, 600.0))
        stop, _, calls, cpus = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertIn("It was asked for once", stop.message)
        self.assertEqual(cpus, [None])

    def test_the_request_an_earlier_run_left_is_taken_away_before_the_first_build(self):
        os.makedirs(self.tree.path(*runner.CPUS_REQUEST[:-1]))
        with open(self.tree.path(*runner.CPUS_REQUEST), "w") as f:
            f.write("1\n")
        stop, _, calls, cpus = self.run_once()
        self.assertEqual((stop, cpus), (None, [None]))
        self.assertFalse(os.path.lexists(self.tree.path(*runner.CPUS_REQUEST)))
        # A link there is removed and not written through.
        target = self.tree.write("elsewhere", "kept\n")
        os.symlink(target, self.tree.path(*runner.CPUS_REQUEST))
        self.ended(kind="memory", above=3)
        stop, _, calls, cpus = self.run_once()
        self.assertEqual((stop, cpus), (None, [None, "3\n"]))
        with open(target) as f:
            self.assertEqual(f.read(), "kept\n")

    def test_something_in_the_way_of_the_request_stops_the_run_and_names_it(self):
        os.makedirs(self.tree.path(*runner.CPUS_REQUEST))
        self.ended(kind="memory", above=3)
        stop, _, calls, cpus = self.run_once()
        # Before any build: harness/limited starts none beside it.
        self.assertEqual((stop.status, stop.message), (runner.FAILED, ".harness/limited/cpus is a directory, where the runner keeps a file; remove it"))
        self.assertEqual(cpus, [])
        os.rmdir(self.tree.path(*runner.CPUS_REQUEST))
        os.rmdir(self.tree.path(*runner.CPUS_REQUEST[:-1]))
        self.tree.write("/".join(runner.CPUS_REQUEST[:-1]), "a file\n")
        stop, _, calls, cpus = self.run_once()
        self.assertEqual((stop.status, stop.message), (runner.FAILED, ".harness/limited is a regular file, where the runner keeps a directory"))

    def test_a_limiter_that_does_not_say_what_it_gives_stops_the_run(self):
        self.ended(kind="memory", above=3)
        for text in ("", "not json", "[]", json.dumps({"cpus": 0, "memory_max": 1}), json.dumps({"cpus": True, "memory_max": 1}), json.dumps({"cpus": 2})):
            self.tree.write("limits.json", text)
            stop, _, calls, cpus = self.run_once()
            self.assertEqual((stop.status, stop.message), (
                runner.FAILED, "the limiter (harness/limited --limits) did not say how many CPUs and how much memory a build gets (status 0)"), text)
        os.unlink(self.tree.path("limits.json"))
        stop, _, calls, cpus = self.run_once()
        self.assertIn("(status 2)", stop.message)

    def test_a_log_that_cannot_be_read_shows_no_end_and_is_the_failure_it_was(self):
        made = self.tree.runner
        for log in (None, 3, "relative.log", self.tree.path("missing.log"), self.tree.root):
            self.assertIsNone(made.limit_ended(log), log)
        path = self.tree.write("some.log", PROGRESS + MEMORY_LINE + "\n")
        self.assertEqual(made.limit_ended(path), REACHED)
        os.symlink(path, self.tree.path("linked.log"))
        self.assertIsNone(made.limit_ended(self.tree.path("linked.log")))
        os.mkfifo(self.tree.path("fifo.log"))
        self.assertIsNone(made.limit_ended(self.tree.path("fifo.log")))
        # Only the end of a log is read, and only whole lines of harness/limited count.
        self.tree.write("some.log", MEMORY_LINE + "\n" + "x" * runner.LOG_END + "\n")
        self.assertIsNone(made.limit_ended(path))
        for text in (" " + MEMORY_LINE, MEMORY_LINE + " and more", MEMORY_LINE.replace("killed 1 of", "killed 0 of"), MEMORY_LINE.replace("8366456832 bytes)", "lots)"),
                     "harness/limited: the memory limit"):
            self.tree.write("some.log", PROGRESS + text + "\n")
            self.assertIsNone(made.limit_ended(path), text)
        self.tree.write("some.log", PROGRESS + limited.MEMORY_LINE % (1024, 12, "cannot be read") + "\n")
        self.assertEqual(made.limit_ended(path), "the kernel killed 12 of its processes at the memory limit of its scope, 1024 bytes "
                                                 "(harness/limited; the scope's memory.peak cannot be read)")


class Parts(LimitsCase):
    """A run of more probes than one build may hold builds them in parts, and settles every
    probe as the run of one build does."""

    IDS = ["Alpha/One/a", "Alpha/One/b", "Alpha/Two/c", "Alpha/Two/d", "Beta/One/e", "Beta/One/f", "Beta/One/g"]

    def setUp(self):
        LimitsCase.setUp(self)
        for identifier in self.IDS:
            self.tree.probe(identifier)
        self.tree.probe("Alpha/Two/h", held=True)

    most = runner.PART_PROBES

    def may_hold(self, probes):
        self.most = probes

    def run_once(self, attributes=(), **options):
        stop, printed, _, cpus = LimitsCase.run_once(self, dict({"part_probes": self.most}, **dict(attributes)), **options)
        calls = [sorted(name[len("probes/probe_"):-len(".swift")] if name.startswith("probes/") else "held" for name in call
                        if "Alpha_" in name or "Beta_" in name or "held_" in name or "again" in name) for call in self.tree.gateway_calls()[-len(cpus):]] if cpus else []
        return stop, printed, calls

    def ran(self):
        """The probes of the tree each launch of the host was given, in order."""
        return [line.split(" ")[1] for launch in self.tree.launches() for line in launch["plan"]
                if line.startswith("probe ") and not line.startswith("probe ProbeKitSelfTest/")]

    def said(self, probes, most, parts):
        return "conform: %d probes are more than one build holds (%d); they are built in %d parts\n" % (probes, most, parts)

    def test_a_run_of_no_more_probes_than_one_build_may_hold_is_one_build(self):
        self.may_hold(7)
        stop, printed, calls = self.run_once()
        self.assertEqual((stop, printed), (None, ""))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b", "Alpha_Two_c", "Alpha_Two_d", "Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.ran(), self.IDS)

    def test_more_probes_are_built_module_by_module_and_every_probe_runs_once(self):
        self.may_hold(4)
        stop, printed, calls = self.run_once()
        self.assertEqual((stop, printed), (None, self.said(7, 4, 2)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b", "Alpha_Two_c", "Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.ran(), self.IDS)
        self.assertEqual(self.statuses(self.IDS), {identifier: "ok" for identifier in self.IDS})
        # The holdout probe counts and is built with its module when the run is to run it.
        stop, printed, calls = self.run_once(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertEqual((stop, printed), (None, self.said(8, 4, 3)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d", "held"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.statuses(["Alpha/Two/h"], held=True), {"Alpha/Two/h": "ok"})

    def test_a_module_of_more_probes_is_built_area_by_area_and_an_area_is_never_divided(self):
        self.may_hold(2)
        stop, printed, calls = self.run_once()
        self.assertEqual((stop, printed), (None, self.said(7, 2, 3)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.ran(), self.IDS)
        self.may_hold(1)
        stop, printed, calls = self.run_once()
        self.assertEqual((stop, printed), (None, self.said(7, 1, 3)))
        self.assertEqual(len(calls), 3)

    def test_a_run_under_a_filter_is_divided_as_far_as_its_filter_allows(self):
        self.may_hold(2)
        stop, printed, calls = self.run_once(prefix="Alpha")
        self.assertEqual((stop, printed), (None, self.said(4, 2, 2)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"]])
        self.assertEqual(self.ran(), self.IDS[:4])
        stop, printed, calls = self.run_once(prefix="Beta/One")
        self.assertEqual((stop, printed, calls), (None, "", [["Beta_One_e", "Beta_One_f", "Beta_One_g"]]))
        stop, printed, calls = self.run_once(prefix="Beta/One/f")
        self.assertEqual((stop, printed, calls), (None, "", [["Beta_One_f"]]))

    def test_a_probe_that_does_not_compile_is_left_out_of_its_part_and_known_to_the_next_run(self):
        self.tree.probe("Alpha/Two/c", extra="DOES_NOT_COMPILE")
        self.tree.probe("Beta/One/f", extra="DOES_NOT_COMPILE")
        self.may_hold(2)
        stop, printed, calls = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"], ["Alpha_Two_d"],
                                 ["Beta_One_e", "Beta_One_f", "Beta_One_g"], ["Beta_One_e", "Beta_One_g"]])
        # The counts are of the run, not of the part.
        self.assertEqual(printed, self.said(7, 2, 3) + "conform: build 2 failed; 1 of 7 probes are left out so far because they do not compile\n"
                         "conform: build 4 failed; 2 of 7 probes are left out so far because they do not compile\n")
        self.assertEqual(self.statuses(self.IDS), dict({identifier: "ok" for identifier in self.IDS}, **{"Alpha/Two/c": "build_error", "Beta/One/f": "build_error"}))
        self.assertEqual(self.tree.document("Alpha/Two/c")["detail"], "conformance/probes/Alpha/Two/c.swift:2:5: error: cannot find 'missingAPI' in scope")
        self.assertEqual(self.ran(), [identifier for identifier in self.IDS if identifier not in ("Alpha/Two/c", "Beta/One/f")])
        kept = self.excluded()
        self.assertEqual(sorted(kept["probes"]), ["Alpha/Two/c", "Beta/One/f"])
        self.assertTrue(kept["found"]["Alpha/Two/c"].endswith(" under Alpha/Two"))
        self.assertTrue(kept["found"]["Beta/One/f"].endswith(" under Beta/One"))
        self.assertEqual((kept["earlier"], kept["carried"]), ([], []))
        # Known not to compile, neither is staged again: one build for each part.
        stop, printed, calls = self.run_once()
        self.assertEqual((stop, printed), (None, self.said(7, 2, 3)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_d"], ["Beta_One_e", "Beta_One_g"]])
        self.assertEqual(self.statuses(["Alpha/Two/c", "Beta/One/f"]), {"Alpha/Two/c": "build_error", "Beta/One/f": "build_error"})
        # What the parts found holds for the run of one build as for a run under a wider
        # filter: it stages them, and finds them itself.
        self.may_hold(100)
        stop, printed, calls = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual([len(call) for call in calls], [7, 5])
        self.assertEqual(self.statuses(["Alpha/Two/c", "Beta/One/f"]), {"Alpha/Two/c": "build_error", "Beta/One/f": "build_error"})
        # And what the run of one build found holds for every part.
        self.may_hold(2)
        stop, printed, calls = self.run_once()
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_d"], ["Beta_One_e", "Beta_One_g"]])
        self.assertEqual(self.statuses(["Alpha/Two/c", "Beta/One/f"]), {"Alpha/Two/c": "build_error", "Beta/One/f": "build_error"})

    def test_a_probe_that_compiles_again_runs_again(self):
        self.tree.probe("Alpha/Two/c", extra="DOES_NOT_COMPILE")
        self.may_hold(2)
        self.run_once()
        self.assertEqual(self.tree.document("Alpha/Two/c")["status"], "build_error")
        self.tree.probe("Alpha/Two/c")
        stop, printed, calls = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(self.statuses(self.IDS), {identifier: "ok" for identifier in self.IDS})
        self.assertEqual(self.excluded()["probes"], {})

    def test_after_a_change_in_another_part_a_known_probe_is_staged_once_and_then_no_more(self):
        """The first part's build writes the list anew for the tree as it is. The part that
        holds the probe still stages it once, as the run of one build does after any change
        of another probe ("What a run does")."""
        self.tree.probe("Alpha/Two/c", extra="DOES_NOT_COMPILE")
        self.may_hold(2)
        self.run_once()
        self.tree.probe("Alpha/One/a", extra="// edited")
        stop, printed, calls = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"], ["Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.tree.document("Alpha/Two/c")["status"], "build_error")
        stop, printed, calls = self.run_once()
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        # A probe of a later part whose own source changed is tried by its part, whatever the
        # parts before it wrote into the list.
        self.tree.probe("Alpha/Two/c", extra="// compiles now")
        stop, printed, calls = self.run_once()
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]])
        self.assertEqual(self.statuses(self.IDS), {identifier: "ok" for identifier in self.IDS})
        self.assertEqual(self.excluded()["probes"], {})

    def test_a_run_that_stops_in_a_later_part_writes_no_result_of_an_earlier_one(self):
        self.may_hold(4)
        self.ended(kind="memory", when="Beta_")
        stop, printed, calls = self.run_once()
        self.assertEqual(stop.status, runner.LIMITED)
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b", "Alpha_Two_c", "Alpha_Two_d"]] + [["Beta_One_e", "Beta_One_f", "Beta_One_g"]] * 3)
        # The probes of the first part ran, and nothing of them is kept.
        self.assertEqual(self.ran(), self.IDS[:4])
        self.assertNothingLeft(self.IDS)
        # The CPUs asked for after an ended build hold for the parts after it.
        self.ended(kind="memory", when="Alpha_", above=3)
        stop, printed, calls = self.run_once()
        self.assertIsNone(stop)
        self.assertEqual(self.cpus()[-3:], [None, "3\n", "3\n"])
        self.assertEqual(self.statuses(self.IDS), {identifier: "ok" for identifier in self.IDS})

    STILL = ("%s after %d builds in %d seconds, with %d of the 7 probes left out so far because they do not "
             "compile; one run asks for at most %d builds and for none after %d seconds. The probes found are kept, so the "
             "next run goes on from them; when that many probes do not compile, look for a cause they share")

    def test_the_builds_of_every_part_count_toward_the_one_budget_of_the_run(self):
        """The bound is the one of a run of one build: no part adds a build to it."""
        self.may_hold(2)
        stop, printed, calls = self.run_once({"max_builds": 3})
        self.assertEqual((stop, len(calls)), (None, 3))
        self.tree.probe("Beta/One/e", extra="DOES_NOT_COMPILE")
        self.tree.probe("Beta/One/f", extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "first-error")
        stop, printed, calls = self.run_once({"max_builds": 3, "clock": lambda: 7.0})
        self.assertEqual((stop.status, stop.message), (runner.FAILED, self.STILL % ("the build still fails", 3, 0, 1, 3, 3600)))
        self.assertEqual(len(calls), 3)
        self.assertNothingLeft(self.IDS)
        # The next run goes on from the probe found, and one build more is one probe more.
        stop, printed, calls = self.run_once({"max_builds": 4})
        self.assertEqual((stop, len(calls)), (None, 4))

    def test_builds_used_up_before_a_part_is_built_stop_the_run_and_say_so(self):
        self.may_hold(2)
        self.tree.probe("Alpha/Two/c", extra="DOES_NOT_COMPILE")
        stop, printed, calls = self.run_once({"max_builds": 3, "clock": lambda: 7.0})
        # The two builds of the second part succeed in the end: no build "still fails".
        self.assertEqual((stop.status, stop.message), (runner.FAILED, self.STILL % ("a part of the run is yet to be built", 3, 0, 1, 3, 3600)))
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b"], ["Alpha_Two_c", "Alpha_Two_d"], ["Alpha_Two_d"]])
        self.assertNothingLeft(self.IDS)

    def test_a_run_of_more_parts_than_builds_is_refused_before_it_builds(self):
        self.may_hold(2)
        stop, printed, calls = self.run_once({"max_builds": 2})
        self.assertEqual((stop.status, stop.message, calls, printed), (
            runner.FAILED, "the 7 probes to build are 3 parts, each a build, and one run asks for at most 2 builds", [], ""))

    def test_a_run_whose_builds_all_succeed_is_not_stopped_however_long_its_parts_take(self):
        """Three parts, each built at the first asking, 5000 seconds apart: no build failed,
        so there is nothing the seconds bound."""
        self.may_hold(2)
        times = iter((0.0, 5000.0, 10000.0))
        stop, printed, calls = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual((stop, len(calls), list(times)), (None, 3, []))
        self.assertEqual(self.statuses(self.IDS), {identifier: "ok" for identifier in self.IDS})

    def test_the_seconds_run_from_the_first_build_of_the_part_whose_build_first_failed(self):
        self.may_hold(4)
        self.tree.probe("Beta/One/e", extra="DOES_NOT_COMPILE")
        self.tree.probe("Beta/One/f", extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "first-error")
        # The clock is read as each build is asked for. The first part is built at the first
        # asking; the builds of the second are asked for 100000 seconds later and 100 and 200
        # after that, and the second part has its 250 seconds whole.
        times = iter((0.0, 100000.0, 100100.0, 100200.0))
        stop, printed, calls = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual((stop, len(calls), list(times)), (None, 4, []))
        # The same builds, the last one asked for past the seconds.
        os.unlink(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json"))
        times = iter((0.0, 100000.0, 100100.0, 100251.0))
        stop, printed, calls = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual((stop.status, stop.message, len(calls)), (runner.FAILED, self.STILL % ("the build still fails", 3, 251, 2, 200, 250), 3))

    def test_once_a_build_has_failed_the_seconds_run_on_through_the_parts_after_it(self):
        """They do not stand still while probes run or start again with a part: a probe of
        the first part does not compile, and what the last part may spend on finding its own
        is what is left of the same seconds, which is nothing."""
        self.may_hold(2)
        self.tree.probe("Alpha/One/a", extra="DOES_NOT_COMPILE")
        self.tree.probe("Beta/One/e", extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "first-error")
        times = iter((0.0, 10.0, 20.0, 100000.0, 100010.0))
        stop, printed, calls = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual((stop.status, stop.message), (runner.FAILED, self.STILL % ("the build still fails", 4, 100010, 2, 200, 250)))
        self.assertEqual((len(calls), list(times)), (4, []))
        # The first build of a part is asked for whatever the seconds, and when it succeeds the run goes on.
        os.unlink(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json"))
        self.tree.probe("Beta/One/e")
        times = iter((0.0, 10.0, 20.0, 100000.0))
        stop, printed, calls = self.run_once({"max_build_seconds": 250, "clock": lambda: next(times)})
        self.assertEqual((stop, len(calls), list(times)), (None, 4, []))

    def test_a_run_of_some_modules_builds_every_part_and_runs_the_probes_of_those_modules(self):
        self.tree.probe("Beta/One/f", extra="DOES_NOT_COMPILE")
        self.may_hold(4)
        stop, printed, calls = self.run_once(modules={"Alpha"})
        self.assertIsNone(stop)
        self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b", "Alpha_Two_c", "Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"], ["Beta_One_e", "Beta_One_g"]])
        self.assertEqual(self.ran(), self.IDS[:4])
        self.assertEqual(self.statuses(self.IDS[:4] + ["Beta/One/f"]), dict({identifier: "ok" for identifier in self.IDS[:4]}, **{"Beta/One/f": "build_error"}))
        for identifier in ("Beta/One/e", "Beta/One/g"):
            with self.assertRaises(FileNotFoundError):
                self.tree.result(identifier)

    def test_the_host_of_every_part_is_checked(self):
        self.may_hold(4)
        self.run_once()
        own = [[line.split(" ")[1].split("/")[2] for line in launch["plan"] if line.startswith("probe ProbeKitSelfTest/")] for launch in self.tree.launches()]
        self.assertEqual([names for names in own if names], [["ok"], ["crash", "environment", "modules", "ok", "run_loop"], ["environment", "modules", "ok", "run_loop"],
                                                              ["trap"], ["timeout"]] * 2)

    def test_the_parts_are_a_matter_of_the_tree_and_not_of_the_machine(self):
        """What harness/limited gives enters into no division: the same tree is built in
        the same parts with little memory and with much, and the limiter is not asked."""
        self.may_hold(4)
        for memory in (1, 64 * MIB, 8366456832, 1024 ** 4):
            self.limits(cpus=6, memory=memory)
            stop, printed, calls = self.run_once()
            self.assertEqual((stop, printed), (None, self.said(7, 4, 2)), memory)
            self.assertEqual(calls, [["Alpha_One_a", "Alpha_One_b", "Alpha_Two_c", "Alpha_Two_d"], ["Beta_One_e", "Beta_One_f", "Beta_One_g"]], memory)
        self.assertFalse(os.path.exists(self.tree.path("limiter.asked")))
        # Nor does the lack of a limiter: the runner of the other tests has none.
        made = self.tree.runner
        made.part_probes = 4
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            made.run().close()
        self.assertEqual(printed.getvalue(), self.said(7, 4, 2))
        self.assertEqual((runner.PART_PROBES, runner.Runner.part_probes), (2048, 2048))
        with open(os.path.join(HERE, "README.md")) as f:
            readme = f.read()
        self.assertIn("build holds at most 2048 probes of the tree (the runner's own probes are beside the count)", readme)
        self.assertIn("Nothing of the machine, of its memory, or of the\nlimits of `harness/limited` enters into them", readme)


class Text(unittest.TestCase):
    """README.md states what the runner and harness/limited share; both are held to its text."""

    def setUp(self):
        with open(os.path.join(HERE, "README.md")) as f:
            self.readme = f.read()

    def test_the_lines_of_harness_limited_are_those_of_the_readme_and_the_runner_reads_them(self):
        self.assertIn("`%s`" % (limited.MEMORY_LINE % (0, 0, "<bytes> bytes")).replace(" 0 bytes", " <bytes> bytes").replace("killed 0 of", "killed <n> of"), self.readme)
        self.assertIn("(`memory.peak cannot be read` in place of the peak when that file cannot be read)", self.readme)
        for peak in ("8366456832 bytes", "cannot be read"):
            match = runner.LIMIT_REACHED.match(limited.MEMORY_LINE % (8366456832, 2, peak))
            self.assertEqual((match.group("limit"), match.group("killed"), match.group("peak")), ("8366456832", "2", peak))
        self.assertEqual(runner.LOG_END, 65536)
        self.assertIn("(its last 65536 bytes are read;", self.readme)

    def test_the_lines_of_a_killed_command_and_of_a_command_not_run_are_those_of_the_readme(self):
        self.assertIn("`error: <name> command failed due to signal 9` or `signal 15` with whatever follows, or\n"
                      "  `error: unable to execute command: Killed` or `Terminated`, either with or without the name of\n  a program and `: ` before it.", self.readme)
        self.assertEqual((runner.LIMITER_FALLBACK, runner.LIMITER_SAYS), (limited.FALLBACK_LINE, "harness/limited: "))
        self.assertTrue(limited.MEMORY_LINE.startswith(runner.LIMITER_SAYS))
        self.assertIn("Every line `harness/limited` writes of its own starts with `harness/limited: `.", self.readme)
        self.assertIn("`%s`; every other says why the\ncommand was not run" % limited.FALLBACK_LINE, self.readme)

    def test_the_line_of_the_build_daemon_for_the_target_is_that_of_the_readme_and_says_error(self):
        self.assertIn("`%s`" % TARGET_LINE.replace("Sources/ObjCRuntime/build-frameworks ended with status 3", "<what failed>"), self.readme)
        self.assertIsNotNone(runner.SAYS_ERROR.search(TARGET_LINE))
        self.assertFalse(TARGET_LINE.startswith(runner.LIMITER_SAYS))
        self.assertIsNone(runner.KILLED.match(TARGET_LINE))
        self.assertIsNone(runner.DIAGNOSTIC.match(TARGET_LINE))

    def test_the_request_and_the_status_are_those_of_the_readme(self):
        self.assertEqual("/".join(runner.CPUS_REQUEST), "/".join(limited.REQUEST))
        self.assertIn("into `%s` of the worktree,\none positive integer and a newline" % "/".join(runner.CPUS_REQUEST), self.readme)
        self.assertEqual((runner.LIMITED, runner.ENDED_RETRIES), (6, 2))
        self.assertIn("\n| 6 | a build was ended by a signal or by the memory limit of its scope", self.readme)
        self.assertIn("A build that was ended is asked for again, at most twice, each time with half the CPUs of the build before", self.readme)
        with open(os.path.join(REPO, "tools", "conform")) as f:
            self.assertIn("6 a build of the probes was ended\nby a signal or by the memory limit of its scope (harness/limited)", f.read())


def scope_available():
    return limited.scope_available()


class Limited(unittest.TestCase):
    """The real harness/limited: what it gives, what it is asked, and what it says of a command
    the memory limit ended."""

    def setUp(self):
        self.directory = os.path.realpath(tempfile.mkdtemp(prefix="nashi-limited-"))
        self.addCleanup(__import__("shutil").rmtree, self.directory, True)
        self.cores = len(os.sched_getaffinity(0))

    def call(self, arguments, **environment):
        env = {name: value for name, value in os.environ.items() if not name.startswith("NASHI_")}
        env.update(environment)
        done = subprocess.run([LIMITED] + arguments, cwd=self.directory, env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=120)
        return done.returncode, done.stdout, done.stderr

    def ask(self, text):
        os.makedirs(os.path.join(self.directory, *limited.REQUEST[:-1]), exist_ok=True)
        with open(os.path.join(self.directory, *limited.REQUEST), "w") as f:
            f.write(text)

    def test_it_says_what_it_gives(self):
        with open("/proc/meminfo") as f:
            total = [int(line.split()[1]) for line in f if line.startswith("MemTotal:")][0]
        self.assertEqual(self.call(["--limits"]), (0, json.dumps({"cpus": self.cores, "memory_max": total * 1024 // 2}, sort_keys=True) + "\n", ""))
        for given, memory in (("3G", 3 * 1024 ** 3), ("7K", 7168), ("5M", 5 * MIB), ("1T", 1024 ** 4), ("123456", 123456)):
            self.assertEqual(json.loads(self.call(["--limits"], NASHI_MEM_MAX=given)[1])["memory_max"], memory, given)
        self.assertEqual(json.loads(self.call(["--limits"], NASHI_CPUS="1")[1])["cpus"], 1)
        # More than there are is all there are.
        self.assertEqual(json.loads(self.call(["--limits"], NASHI_CPUS="4096")[1])["cpus"], self.cores)

    def test_a_limit_that_cannot_be_used_is_refused_and_nothing_runs(self):
        ran = os.path.join(self.directory, "ran")
        for environment, text in (({"NASHI_MEM_MAX": "lots"}, "NASHI_MEM_MAX is 'lots', not a number of bytes or one with K, M, G, or T"),
                                  ({"NASHI_MEM_MAX": "0"}, "NASHI_MEM_MAX is '0', not a number of bytes"),
                                  ({"NASHI_MEM_MAX": "nan"}, "NASHI_MEM_MAX is 'nan', not a number of bytes"),
                                  ({"NASHI_MEM_MAX": "1e9"}, "NASHI_MEM_MAX is '1e9', not a number of bytes"),
                                  ({"NASHI_CPUS": "0"}, "NASHI_CPUS is '0', not a positive integer"),
                                  ({"NASHI_CPUS": "-2"}, "NASHI_CPUS is '-2', not a positive integer"),
                                  ({"NASHI_CPUS": "2.5"}, "NASHI_CPUS is '2.5', not a positive integer"),
                                  ({"NASHI_TASKS_MAX": "many"}, "NASHI_TASKS_MAX is 'many', not a positive integer")):
            for arguments in (["touch", ran], ["--limits"]):
                status, out, err = self.call(arguments, **environment)
                self.assertEqual((status, out), (2, ""), environment)
                self.assertIn("harness/limited: " + text, err)
        self.assertEqual(self.call([]), (2, "", "harness/limited: usage: harness/limited <command> [args...]\n"))
        self.assertFalse(os.path.exists(ran))

    def test_the_request_of_the_working_directory_holds_and_one_that_is_none_is_refused(self):
        self.ask("1\n")
        self.assertEqual(json.loads(self.call(["--limits"])[1])["cpus"], 1)
        status, out, err = self.call([sys.executable, "-c", "import os; print(len(os.sched_getaffinity(0)))"])
        self.assertEqual((status, out), (0, "1\n"), err)
        # The smaller of the request and the variable holds, and never more than there are.
        self.ask("3\n")
        self.assertEqual(json.loads(self.call(["--limits"], NASHI_CPUS="2")[1])["cpus"], min(2, self.cores))
        self.ask("4096\n")
        self.assertEqual(json.loads(self.call(["--limits"])[1])["cpus"], self.cores)
        ran = os.path.join(self.directory, "ran")
        for text in ("", "1", "0\n", "-1\n", "two\n", "1.5\n", "1\n\n", " 1\n", "1" * 40 + "\n", "nan\n"):
            self.ask(text)
            for arguments in (["touch", ran], ["--limits"]):
                status, out, err = self.call(arguments)
                self.assertEqual((status, out), (2, ""), repr(text))
                self.assertRegex(err, r"\Aharness/limited: \.harness/limited/cpus is .*; remove it\n\Z|\Aharness/limited: \.harness/limited/cpus is .*not a positive integer\n\Z")
        path = os.path.join(self.directory, *limited.REQUEST)
        for make in (lambda: os.mkdir(path), lambda: os.symlink(os.path.join(self.directory, "elsewhere"), path), lambda: os.mkfifo(path)):
            os.unlink(path) if os.path.islink(path) or not os.path.isdir(path) else os.rmdir(path)
            with open(os.path.join(self.directory, "elsewhere"), "w") as f:
                f.write("1\n")
            make()
            status, out, err = self.call(["touch", ran])
            self.assertEqual((status, out, err), (2, "", "harness/limited: .harness/limited/cpus is not a regular file; remove it\n"))
        self.assertFalse(os.path.exists(ran))

    def test_swift_build_is_told_the_jobs_when_fewer_cpus_are_given_than_there_are(self):
        """SwiftPM's build system does not count the CPUs it may run on, so the bound reaches
        it as `--jobs`: for `swift build` and `swift test`, and for nothing else."""
        if self.cores < 2:
            self.skipTest("with one CPU there is no fewer to give")
        tools = os.path.join(self.directory, "bin")
        os.mkdir(tools)
        for name in ("swift", "other"):
            with open(os.path.join(tools, name), "w") as f:
                f.write("#!/bin/sh\necho \"$@\"\n")
            os.chmod(os.path.join(tools, name), 0o755)
        path = tools + os.pathsep + os.environ["PATH"]
        cases = ((["swift", "build"], "build --jobs 1"), (["swift", "test", "--skip-build", "--filter", "x"], "test --jobs 1 --skip-build --filter x"),
                 ([os.path.join(tools, "swift"), "build", "--build-tests"], "build --jobs 1 --build-tests"),
                 (["swift", "build", "-j", "3"], "build -j 3"), (["swift", "build", "-j3"], "build -j3"), (["swift", "build", "--jobs", "3"], "build --jobs 3"),
                 (["swift", "build", "--jobs=3"], "build --jobs=3"), (["swift", "package", "dump-package"], "package dump-package"), (["swift"], ""),
                 (["other", "build"], "build"))
        for command, printed in cases:
            status, out, err = self.call(command, PATH=path, NASHI_CPUS="1")
            self.assertEqual((status, out), (0, printed + "\n"), command)
            status, out, err = self.call(command, PATH=path)
            self.assertEqual((status, out), (0, " ".join(command[1:]) + "\n"), command)
        self.ask("1\n")
        self.assertEqual(self.call(["swift", "build"], PATH=path)[:2], (0, "build --jobs 1\n"))
        self.assertEqual(limited.with_jobs(["swift", "build"], 2, 6), ["swift", "build", "--jobs", "2"])
        self.assertEqual(limited.with_jobs(["swift", "build"], 6, 6), ["swift", "build"])

    def test_the_command_is_run_as_it_is_and_nothing_is_added_to_what_it_prints(self):
        status, out, err = self.call(["sh", "-c", "echo out; echo err >&2; exit 7"])
        self.assertEqual((status, out, [line for line in err.splitlines() if "falling back to ulimit" not in line]), (7, "out\n", ["err"]))
        status, out, err = self.call(["sh", "-c", "kill -SEGV $$"])
        self.assertEqual((status, [line for line in err.splitlines() if "falling back to ulimit" not in line]), (-signal.SIGSEGV, []))
        status, out, err = self.call(["nashi-no-such-command"])
        self.assertEqual(status, 127)
        self.assertIn("harness/limited: nashi-no-such-command: command not found\n", err)
        done = subprocess.run([LIMITED, "cat"], cwd=self.directory, input="passed on\n", capture_output=True, text=True, timeout=120)
        self.assertEqual((done.returncode, done.stdout), (0, "passed on\n"))

    def scoped(self):
        if not scope_available():
            self.skipTest("no systemd scope can be made here, so harness/limited limits by ulimit and reads no memory.events")

    def test_a_command_the_memory_limit_ended_gets_the_line_the_runner_reads(self):
        self.scoped()
        # A child that takes 300 MiB in a scope of 64 MiB is killed by the kernel. The command
        # goes on to fail with a status of its own, unless systemd, which ends such a scope
        # by SIGTERM, gets to it first.
        script = ("import subprocess, sys\n"
                  "done = subprocess.run([sys.executable, '-c', 'x = bytearray(300 * 1024 * 1024)\\nfor i in range(0, len(x), 4096): x[i] = 1'])\n"
                  "print('the child ended with', done.returncode, flush=True)\nsys.exit(3)\n")
        status, out, err = self.call([sys.executable, "-c", script], NASHI_MEM_MAX="64M")
        self.assertIn((status, out), ((3, "the child ended with -9\n"), (-signal.SIGTERM, "the child ended with -9\n"), (-signal.SIGTERM, "")), err)
        lines = err.splitlines()
        self.assertEqual(len(lines), 1, err)
        match = runner.LIMIT_REACHED.match(lines[-1])
        self.assertIsNotNone(match, err)
        self.assertEqual((match.group("limit"), match.group("killed")), (str(64 * MIB), "1"))
        self.assertRegex(match.group("peak"), r"\A\d+ bytes\Z")
        self.assertLessEqual(int(match.group("peak").split()[0]), 64 * MIB)
        # The runner reads that line at the end of a build log as the end of the build.
        log = os.path.join(self.directory, "build.log")
        with open(log, "w") as f:
            f.write(PROGRESS + err)
        shown = runner.Runner(self.directory, gateway=["none"], limiter=[]).limit_ended(log)
        self.assertEqual(shown, "the kernel killed 1 of its processes at the memory limit of its scope, %d bytes (harness/limited; the scope's memory.peak was %s)"
                         % (64 * MIB, match.group("peak")))
        # A command that stays within the limit gets no line.
        status, out, err = self.call([sys.executable, "-c", "x = bytearray(8 * 1024 * 1024); print('fits')"], NASHI_MEM_MAX="64M")
        self.assertEqual((status, out, err), (0, "fits\n", ""))

    def test_a_command_that_a_signal_ended_ends_that_way_and_gets_no_line(self):
        self.scoped()
        for number in (signal.SIGKILL, signal.SIGTERM, signal.SIGSEGV):
            status, out, err = self.call(["sh", "-c", "kill -%d $$" % number])
            self.assertEqual((status, out, err), (-number, "", ""))

    def test_the_command_is_the_process_harness_limited_was_started_as(self):
        """Its process, its session, and the files it was handed are the command's, as they
        were before anything watched the scope: toolchain/build ends a build by its session
        and hands it a lock."""
        self.scoped()
        held, passed = os.pipe()
        self.addCleanup(os.close, held)
        script = ("import os, sys, time\n"
                  "os.fstat(int(sys.argv[1]))\n"
                  "print(os.getpid(), os.getsid(0), os.getpgrp(), flush=True)\n"
                  "os.close(int(sys.argv[1]))\n"
                  "time.sleep(3)\n")
        process = subprocess.Popen([LIMITED, sys.executable, "-c", script, str(passed)], cwd=self.directory, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE, text=True, start_new_session=True, pass_fds=(passed,))
        self.addCleanup(process.kill)
        os.close(passed)
        # The command alone holds the file: when it closes it, nothing of harness/limited keeps it open.
        self.assertEqual(self.read_within(held, 30), b"")
        self.assertIsNone(process.poll(), "the file was closed only when the command had ended")
        out, err = process.communicate(timeout=60)
        self.assertEqual((process.returncode, out, err), (0, "%d %d %d\n" % (process.pid, process.pid, process.pid), ""))

    def test_a_command_that_waits_for_its_children_is_not_kept_waiting(self):
        self.scoped()
        started = time.monotonic()
        status, out, err = self.call(["sh", "-c", "sleep 0.1 & wait; echo waited"])
        self.assertEqual((status, out, err), (0, "waited\n", ""))
        self.assertLess(time.monotonic() - started, 30)

    def test_a_signal_sent_to_harness_limited_reaches_the_command(self):
        self.scoped()
        ready = os.path.join(self.directory, "ready")
        process = subprocess.Popen([LIMITED, "sh", "-c", "trap 'exit 5' TERM; echo ready > %s; while :; do sleep 0.05; done" % ready], cwd=self.directory,
                                   stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.addCleanup(process.kill)
        self.assertTrue(self.wait_for(lambda: os.path.exists(ready)))
        process.send_signal(signal.SIGTERM)
        self.assertEqual(process.wait(30), 5)

    @staticmethod
    def read_within(descriptor, seconds):
        """What can be read from `descriptor` until its other end is closed, or None when it
        is still open after `seconds`."""
        import select
        data = b""
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline:
            if select.select([descriptor], [], [], 0.1)[0]:
                piece = os.read(descriptor, 4096)
                if not piece:
                    return data
                data += piece
        return None

    @staticmethod
    def wait_for(condition, seconds=30.0):
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline:
            value = condition()
            if value:
                return value
            time.sleep(0.05)
        return None


if __name__ == "__main__":
    unittest.main()
