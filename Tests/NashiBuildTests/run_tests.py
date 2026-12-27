#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Run the Python tests of this directory, several processes at once, and name the ones that failed.

    run_tests.py                     every test
    run_tests.py --module <name>     every test in the named Python test file
    run_tests.py --only <id>...      these tests (module.Class.method); one that does not exist is not run
    run_tests.py --missing <id>...   runs nothing; prints each id that no test has. An id of a module
                                     that does not load is not printed: --only runs it and fails.

Each test runs in a process of its own; the tests of a class with a setUpClass or tearDownClass, and
of a module with a setUpModule or tearDownModule, share one. The processes are as many as the
compilers may use (Sources/ObjCRuntime/build-frameworks --threads). The tests of APART then run one
process at a time. What a process printed is written whole when it ends. A process that ends
without its results, or reports nothing for HANG_LIMIT seconds, fails the tests it had not
finished, or all of its tests if it had finished them.

Exit status 0: every test that ran passed. 1: each failure is a test, named on the lines that
harness/check-signature.md, "Python tests of testSwiftPMBuildCommand", describes. 2: any other
failure, such as a module that cannot be imported or a full run of no test.
"""
import concurrent.futures
import json
import os
from pathlib import Path
import select
import signal
import subprocess
import sys
import tempfile
import threading
import time
import unittest
import uuid
import warnings

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.append(str(HERE.parents[1] / "harness"))
from check_details import PYTHON_FAILED, PYTHON_ID
from checkout_env import tests_env
from hang_limit import HANG_LIMIT

# The tests that run after the others, one process at a time: a method, or a class as a whole.
APART = {
    "test_unscaled_image_draw.UnscaledImageDrawTests.test_full_screen_draw_processor_cost":
        "measures the processor time of unscaled bitmap draws",
    "test_cost_by_parts.CostByPartsTests":
        "compares the app's CPU report with its process accounting",
    "test_audio.AudioDeviceTests":
        "reads a sound device at the pace it plays and measures how long each sound lasts",
    "test_network_live.NetworkLiveTests":
        "sets request timeouts of a second and less against servers that answer in real time",
    "test_virtual_clock.VirtualClockTests.test_a_settled_session_is_fast_and_the_same_twice":
        "measures how long a tap takes",
    "test_live_session.LiveSessionTests.test_a_slow_client_does_not_hold_the_app":
        "measures the processor time the app uses over four seconds",
    "test_live_session.LiveSessionTests.test_the_clock_runs_under_a_finger_and_stands_under_it_in_manual_mode":
        "measures the app's clock against the machine's",
    "test_build.BuildTests.test_standalone_launch_logs_match_oracle":
        "builds in the repository's own Tests/<app> directories",
    "test_build.BuildTests.test_scene_phase_log_matches_oracle":
        "builds in the repository's own Tests/ScenePhaseApp",
}
# In the environment of a test process and of what it starts: which process of this run it is.
UNIT_MARK = "NASHI_PYTHON_TEST_UNIT"
printing = threading.Lock()


def cases(suite):
    for item in suite:
        if isinstance(item, unittest.TestSuite):
            yield from cases(item)
        else:
            yield item


def name_of(test):
    """The id of a test method, or None for what stands in for a module or a class."""
    test = getattr(test, "test_case", test)  # a subtest counts as its method
    if not isinstance(test, unittest.TestCase) or type(test).__module__ == "unittest.loader":
        return None
    name = f"{test.id().rsplit('.', 1)[-1]} ({test.id()})"
    return name if PYTHON_ID.fullmatch(name) else None


def missing(wanted, found):
    ids = {test.id() for test in found}
    unloaded = {test.id().rsplit(".", 1)[-1] for test in found if name_of(test) is None}
    return [test_id for test_id in wanted if test_id not in ids and test_id.split(".")[0] not in unloaded]


def unit_of(test):
    """The id of what has to stay in one process with `test`."""
    kind = type(test)
    module = sys.modules[kind.__module__]
    if hasattr(module, "setUpModule") or hasattr(module, "tearDownModule"):
        return kind.__module__
    if any(getattr(kind, name).__func__ is not getattr(unittest.TestCase, name).__func__
           for name in ("setUpClass", "tearDownClass")):
        return f"{kind.__module__}.{kind.__qualname__}"
    return test.id()


def stale(found):
    """The entries of APART that name no test of a module that is here."""
    ids = [test.id() for test in found]
    modules = {test_id.split(".")[0] for test_id in ids}
    return [key for key in APART if key.split(".")[0] in modules
            and not any(test_id == key or test_id.startswith(key + ".") for test_id in ids)]


def is_apart(ids):
    return any(test_id == key or test_id.startswith(key + ".") for test_id in ids for key in APART)


class Result(unittest.TextTestResult):
    """unittest's verbose report with each test's time, and every outcome handed to `tell`."""

    def __init__(self, stream, tell):
        super().__init__(stream, True, 2)
        self.tell, self.told, self.since = tell, {}, time.monotonic()

    def drain(self):
        for kind, entries in (("ERROR", self.errors), ("FAIL", self.failures),
                              ("UNEXPECTED SUCCESS", self.unexpectedSuccesses)):
            for entry in entries[self.told.get(kind, 0):]:
                test, trace = entry if isinstance(entry, tuple) else (entry, "")
                name = name_of(test)
                self.tell(failed=[kind, name, self.getDescription(test), trace])
                if name and os.environ.get("NASHI_CHECK_CASE_EVENTS"):
                    from case_said import python_case_said
                    from check_events import send
                    header = f"{kind}: {self.getDescription(test)}"
                    send("build-python", name, "\n".join(python_case_said(header, trace)), tree=HERE.parents[1])
            self.told[kind] = len(entries)

    def stopTest(self, test):
        super().stopTest(test)
        now = time.monotonic()
        self.stream.writeln(f"took {now - self.since:.1f} s: {test}")
        self.stream.flush()
        self.since = now
        self.drain()
        self.tell(done=test.id())


def run_suite(suite, tell):
    stream = unittest.runner._WritelnDecorator(sys.stderr)
    result = Result(stream, tell)
    with warnings.catch_warnings():
        if not sys.warnoptions:
            warnings.simplefilter("default")
        suite.run(result)
    result.drain()
    tell(end={"run": result.testsRun, "skipped": len(result.skipped), "expected": len(result.expectedFailures)})


def run_unit_here(report, ids):
    """--unit, a test process: runs the tests and writes what becomes of each to `report`."""
    sys.path.insert(0, str(HERE))  # as discovery has it
    suite = unittest.defaultTestLoader.loadTestsFromNames(ids)
    if sorted(test.id() for test in cases(suite)) != sorted(ids):
        sys.stderr.write("run_tests: the tests of this process did not load as they were found\n")
        return 2
    with open(report, "a", encoding="utf-8") as out:
        def tell(**entry):
            out.write(json.dumps(entry) + "\n")
            out.flush()

        run_suite(suite, tell)
    return 0


def processes():
    """How many test processes run at once: the number the compilers may use."""
    command = [sys.executable, "-B", str(HERE.parents[1] / "Sources/ObjCRuntime/build-frameworks"), "--threads"]
    done = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
    if done.returncode != 0 or not done.stdout.strip().isdigit() or int(done.stdout) < 1:
        raise RuntimeError(f"{' '.join(command)} ended with status {done.returncode} and said "
                           f"{(done.stdout + done.stderr).strip()[-400:]!r}, not a number of processes")
    return int(done.stdout)


def started_by(pid, token):
    """The processes a test process started: its descendants, and those that carry its mark."""
    parents, marked = {}, set()
    mark = f"{UNIT_MARK}={token}".encode()
    for entry in os.listdir("/proc"):
        if not entry.isdigit():
            continue
        try:
            with open(f"/proc/{entry}/stat", "rb") as f:
                parents[int(entry)] = int(f.read().rsplit(b")", 1)[1].split()[1])
            with open(f"/proc/{entry}/environ", "rb") as f:
                if mark in f.read().split(b"\0"):
                    marked.add(int(entry))
        except OSError:
            continue  # it ended, or it is another user's
    below = {pid}
    while more := {child for child, parent in parents.items() if parent in below and child not in below}:
        below |= more
    return (below - {pid}) | (marked - {pid})


def kill_all(pids):
    """SIGKILL, and returns once each has ended: a killed process may go on exiting for a while."""
    ends = []
    try:
        for pid in pids:
            try:
                ends.append(os.pidfd_open(pid))
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        deadline = time.monotonic() + HANG_LIMIT
        for end in ends:
            poller = select.poll()
            poller.register(end, select.POLLIN)
            if not poller.poll(max(0, deadline - time.monotonic()) * 1000):
                raise RuntimeError(f"a killed process did not end in {HANG_LIMIT} seconds")
    finally:
        for end in ends:
            os.close(end)


def run_unit(ids):
    """Runs the tests in a process of their own, prints what it printed, and returns its entries."""
    token = uuid.uuid4().hex
    with tempfile.TemporaryDirectory(prefix="nashi-python-tests-") as scratch:
        report, output = Path(scratch, "report"), Path(scratch, "output")
        report.touch()
        with output.open("wb") as out:
            child = subprocess.Popen([sys.executable, "-B", "-u", str(Path(__file__).resolve()), "--unit", str(report), *ids],
                                     stdin=subprocess.DEVNULL, stdout=out, stderr=out,
                                     env=dict(os.environ, **{UNIT_MARK: token}))
        size, since, hung = 0, time.monotonic(), False
        while child.returncode is None:
            try:
                child.wait(0.2)
            except subprocess.TimeoutExpired:
                if report.stat().st_size != size:
                    size, since = report.stat().st_size, time.monotonic()
                elif time.monotonic() - since > HANG_LIMIT:
                    hung = True
                    others = started_by(child.pid, token)  # before the parent links are gone
                    child.kill()
                    child.wait()
                    kill_all(others)
        said = output.read_bytes()
        entries = [json.loads(line) for line in report.read_text(encoding="utf-8").split("\n")[:-1]]
    ended = [entry["end"] for entry in entries if "end" in entry]
    if hung or child.returncode != 0 or not ended:
        kill_all(started_by(child.pid, token))
        how = (f"reported nothing for {HANG_LIMIT} s and was killed" if hung
               else f"ended with status {child.returncode}" + ("" if ended else " without its results"))
        done = {entry["done"] for entry in entries if "done" in entry}
        held = [test_id for test_id in ids if test_id not in done] or ids
        for test_id in held:
            name = f"{test_id.rsplit('.', 1)[-1]} ({test_id})"
            entries.append({"failed": ["ERROR", name, name, f"The test process that held it {how}.\n"]})
        said += b"" if not said or said.endswith(b"\n") else b"\n"
        said += f"run_tests: the process of {', '.join(held)} {how}\n".encode()
        entries = [entry for entry in entries if "end" not in entry]
        entries.append({"end": {"run": len(ids), "skipped": 0, "expected": 0}})
    with printing:
        sys.stderr.flush()
        sys.stderr.buffer.write(said)
        sys.stderr.buffer.flush()
    return entries


def run_all(tests):
    """Every entry of the run of `tests`."""
    entries, units = [], {}
    stand_ins = [test for test in tests if name_of(test) is None]
    if stand_ins:  # a module that did not load: it has no id to run it by elsewhere
        run_suite(unittest.TestSuite(stand_ins), lambda **entry: entries.append(entry))
    for test in tests:
        if name_of(test) is not None:
            units.setdefault(unit_of(test), []).append(test.id())
    at_once = [ids for ids in units.values() if not is_apart(ids)]
    apart = [ids for ids in units.values() if is_apart(ids)]
    if units:
        count = processes()
        sys.stderr.write(f"run_tests: {len(at_once)} processes, {count} at a time, then "
                         f"{len(apart)} one by one\n")
        sys.stderr.flush()
        with concurrent.futures.ThreadPoolExecutor(max_workers=count) as pool:
            for some in concurrent.futures.as_completed([pool.submit(run_unit, ids) for ids in at_once]):
                entries += some.result()
        for ids in apart:
            entries += run_unit(ids)
    return entries


def main(argv):
    if argv[:1] == ["--unit"] and len(argv) > 2:
        return run_unit_here(argv[1], argv[2:])
    module = argv[1] if len(argv) == 2 and argv[0] == "--module" else None
    if module is not None and not module.isidentifier():
        sys.stderr.write("run_tests: invalid module name\n")
        return 2
    if module is None and (argv[:1] not in ([], ["--only"], ["--missing"]) or argv in (["--only"], ["--missing"])):
        sys.stderr.write("run_tests: usage: run_tests.py [--module <name> | --only|--missing <module.Class.method>...]\n")
        return 2
    wanted = set(argv[1:]) if module is None else set()
    os.environ.update(tests_env(HERE.parents[1]))
    began = time.monotonic()
    pattern = f"{module}.py" if module is not None else "test*.py"
    found = list(cases(unittest.defaultTestLoader.discover(str(HERE), pattern=pattern)))
    if argv[:1] == ["--missing"]:
        sys.stdout.write("".join(test_id + "\n" for test_id in missing(argv[1:], found)))
        return 0
    if unnamed := stale(found):
        sys.stderr.write(f"run_tests: APART names no test as {', '.join(unnamed)}\n")
        return 2
    if wanted:
        modules = {test_id.split(".")[0] for test_id in wanted}
        # A requested module that did not load stays in the run, to fail it.
        found = [test for test in found if test.id() in wanted
                 or name_of(test) is None and test.id().rsplit(".", 1)[-1] in modules]
    try:
        entries = run_all(found)
    except (OSError, RuntimeError, ValueError, subprocess.TimeoutExpired) as error:
        sys.stderr.write(f"run_tests: {error}\n")
        return 2
    failed = [entry["failed"] for entry in entries if "failed" in entry]
    totals = {key: sum(entry["end"][key] for entry in entries if "end" in entry)
              for key in ("run", "skipped", "expected")}
    report(failed, totals, time.monotonic() - began)
    if not failed:
        # Only a replay may find that none of its tests exists.
        return 0 if totals["run"] or wanted else 2
    names = [name for _, name, _, _ in failed]
    if None in names:
        return 2
    names = sorted(set(names))
    sys.stderr.write("".join(f"{PYTHON_FAILED}{name}\n" for name in names)
                     + f"nashi-python-tests: complete: {len(names)} failed, each named\n")
    sys.stderr.flush()
    return 1


def report(failed, totals, seconds):
    """The end of unittest's report, for the whole run."""
    said = ["\n"]
    for kind, _, description, trace in failed:
        if kind != "UNEXPECTED SUCCESS":
            said.append(f"{'=' * 70}\n{kind}: {description}\n{'-' * 70}\n{trace}\n")
    said.append(f"{'-' * 70}\nRan {totals['run']} test{'' if totals['run'] == 1 else 's'} in {seconds:.3f}s\n\n")
    kinds = [kind for kind, _, _, _ in failed]
    counts = [f"{what}={number}" for what, number in (
        ("failures", kinds.count("FAIL")), ("errors", kinds.count("ERROR")), ("skipped", totals["skipped"]),
        ("expected failures", totals["expected"]), ("unexpected successes", kinds.count("UNEXPECTED SUCCESS"))) if number]
    said.append(("FAILED" if failed else "OK") + (f" ({', '.join(counts)})" if counts else "") + "\n")
    sys.stderr.write("".join(said))
    sys.stderr.flush()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
