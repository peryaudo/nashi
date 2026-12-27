# SPDX-License-Identifier: Apache-2.0
"""Tests of the parts of a run built and run at once (README.md, "At once"), against the stand-ins
of test_runner.py made to build the stages of slots as tools/build does. Every run at once
is held to the serial run of the same tree: the same result document of every probe, the same
excluded.json, the same probes left out and the same number of builds.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import fcntl
import importlib.machinery
import importlib.util
import io
import json
import os
import shutil
import sys
import time
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
import test_runner as stand  # noqa: E402

REPO = stand.REPO
CONFORM = os.path.join(REPO, "tools", "conform")


def swapped(text, *pairs):
    """`text` with each old string, which must be there, replaced by its new one."""
    for old, new in pairs:
        if old not in text:
            raise AssertionError("the stand-in of test_runner.py no longer holds %r" % old)
        text = text.replace(old, new)
    return text


# How the stand-in reads its request: `--json`, and for the build of a stage `--slot <n> --stage
# <kind>` and perhaps `--cpus <n>`, as tools/build takes them. A build of the worktree (no
# slot) with a table in a stage of the worktree is the serial run's, of the package's stage or of the
# target's; one without (the build of the worktree of a run at once) compiles nothing, notes itself in
# base.calls and fails as base.mode says. A build of a stage notes in slots.log when it begins and ends,
# fails with a note in slots.violations when its slot is building already, sleeps as gateway.sleep
# says, and in the mode `ended <slot>` is ended by a signal on the first call for that slot; in the
# mode `garbage <slot>` it answers what is no answer for that slot. With gateway.meet the first build
# of a stage waits (at most 30 s) until what it names has been seen when a build began: `held <n>`,
# n builds at once, or `kinds`, a build of each kind at once; so that whether builds overlap does not
# rest on how soon a thread or a process of the runner is scheduled. A wait that ends without the
# meeting is noted in meet.missed, which the tests that meet assert empty.
PREAMBLE = r'''
import fcntl, time
argv, slot, kind, cpus = sys.argv[1:], None, None, None
if argv[:1] == ["--json"] and len(argv) > 1:
    words = dict(zip(argv[1::2], argv[2::2]))
    slot, kind, cpus = int(words["--slot"]), words["--stage"], int(words["--cpus"]) if "--cpus" in words else None
    argv = ["--json"]
TABLE = ("conformance", "holdout", "RegisteredProbes.swift")
WORKTREE = {"toolchain": ("conformance", "ProbeKit", "Linux", "Stage"), "target": (".build", "nashi-target", "stage")}
serial = [name for name in ("toolchain", "target") if os.path.lexists(os.path.join(root, *(WORKTREE[name] + TABLE)))]
STAGE_PARTS = {None: WORKTREE[serial[0]] if serial else None, "toolchain": (".build", "stages", str(slot), "package", "conformance", "ProbeKit", "Linux", "Stage"),
               "target": (".build", "stages", str(slot), "target", "stage")}[kind]
HOST_PARTS = {None: (".build", "nashi-target", "probes", "bin", "ProbeHost") if serial == ["target"] else (".build", "debug", "ProbeHost"), "toolchain": (".build", "stages", str(slot), "package", ".build", "debug", "ProbeHost"),
              "target": (".build", "stages", str(slot), "target", "probes", "bin", "ProbeHost")}[kind]
HOST_SOURCE = "target-host.py" if kind == "target" or (kind is None and serial == ["target"]) else "host.py"
def note(name, line):
    with open(os.path.join(root, name), "a") as f:
        f.write(line + "\n")
if slot is None and not serial:
    note("base.calls", json.dumps(serial))
    base = open(os.path.join(root, "base.mode")).read().strip() if os.path.exists(os.path.join(root, "base.mode")) else ""
    failed = base == "fails"
    diagnostics = [{"file": "Sources/Foundation/Thing.swift", "line": 7, "column": 3, "severity": "error", "message": "broken elsewhere"}] if failed else []
    print(json.dumps({"id": "x", "build_ok": not failed, "tests_ok": None, "ok": not failed, "diagnostics": diagnostics, "log": "/the/base.log", "tail": ""}))
    sys.exit(3 if failed else 0)
if slot is None:
    slot = 0
lock = os.open(os.path.join(root, "slots.lock"), os.O_RDWR | os.O_CREAT)
fcntl.flock(lock, fcntl.LOCK_EX)
running = os.path.join(root, "running")
os.makedirs(running, exist_ok=True)
# A build holds the lock of its slot while it runs, and a build that was killed holds none.
mine = os.open(os.path.join(running, "%d" % slot), os.O_RDWR | os.O_CREAT)
try:
    fcntl.flock(mine, fcntl.LOCK_EX | fcntl.LOCK_NB)
    owned = True
except BlockingIOError:
    note("slots.violations", json.dumps("slot %d built twice at once" % slot))
    owned = False
def held(name):
    if name == "%d" % slot:
        return True
    other = os.open(os.path.join(running, name), os.O_RDWR)
    try:
        fcntl.flock(other, fcntl.LOCK_EX | fcntl.LOCK_NB)
        return False
    except BlockingIOError:
        return True
    finally:
        os.close(other)
if owned:
    os.ftruncate(mine, 0)
    os.pwrite(mine, (kind or "").encode(), 0)
waits = False
if kind is not None:
    now = sorted(name for name in os.listdir(running) if held(name))
    note("slots.log", json.dumps(["begin", slot, kind, now, cpus]))
    meet = open(os.path.join(root, "gateway.meet")).read().split() if os.path.exists(os.path.join(root, "gateway.meet")) else []
    if meet:
        kinds = {open(os.path.join(running, name)).read() for name in now}
        if (meet[0] == "held" and len(now) >= int(meet[1])) or (meet[0] == "kinds" and kinds >= {"toolchain", "target"}):
            open(os.path.join(root, "meet.met"), "w").close()
        if not os.path.exists(os.path.join(root, "meet.first")):
            open(os.path.join(root, "meet.first"), "w").close()
            waits = True
first = not os.path.exists(os.path.join(root, "slot-%s-%d.seen" % (kind, slot)))
open(os.path.join(root, "slot-%s-%d.seen" % (kind, slot)), "w").close()
fcntl.flock(lock, fcntl.LOCK_UN)
meeting = time.monotonic() + HANG_LIMIT
while waits and not os.path.exists(os.path.join(root, "meet.met")) and time.monotonic() < meeting:
    time.sleep(0.05)
if waits and not os.path.exists(os.path.join(root, "meet.met")):
    note("meet.missed", json.dumps([slot, kind]))
time.sleep(float(open(os.path.join(root, "gateway.sleep")).read()) if os.path.exists(os.path.join(root, "gateway.sleep")) else 0.05)
def finish():
    fcntl.flock(lock, fcntl.LOCK_EX)
    os.close(mine)
    if kind is not None:
        note("slots.log", json.dumps(["end", slot, kind]))
    fcntl.flock(lock, fcntl.LOCK_UN)
slot_mode = open(os.path.join(root, "slot.mode")).read().strip() if os.path.exists(os.path.join(root, "slot.mode")) else ""
if slot_mode == "garbage %d" % slot:
    finish()
    print("not json")
    sys.exit(0)
if slot_mode == "ended %d" % slot and first:
    log = os.path.join(root, "ended-%d.log" % slot)
    with open(log, "w") as f:
        f.write("error: compile command failed due to signal 9 (use -v to see invocation)\n")
    finish()
    print(json.dumps({"id": "x", "slot": slot, "build": kind, "cpus": 4, "build_ok": False, "tests_ok": None, "ok": False, "diagnostics": [], "log": log, "tail": ""}))
    sys.exit(3)
'''.replace("HANG_LIMIT", str(HANG_LIMIT))

GATEWAY = swapped(stand.GATEWAY, ("root = os.getcwd()\n", "root = os.getcwd()\n" + PREAMBLE),
                  ('stage = os.path.join(root, "conformance", "ProbeKit", "Linux", "Stage")', "stage = os.path.join(root, *STAGE_PARTS)"),
                  ('host = os.path.join(root, ".build", "debug", "ProbeHost")', "host = os.path.join(root, *HOST_PARTS)"),
                  ('open(os.path.join(root, "host.py"))', "open(os.path.join(root, HOST_SOURCE))"),
                  ("if sys.argv[1:] != [\"--json\"]:", "if argv != [\"--json\"]:"),
                  ("print(json.dumps(answer))\n", "answer.update(slot=slot, build=kind, cpus=cpus or 8)\nfinish()\nprint(json.dumps(answer))\n"))
STAGE_SWIFT = "// SPDX-License-Identifier: Apache-2.0\n// the stage\n"


def tree(case, part_probes=2):
    """A tree of test_runner.py with this gateway, and its stage's Stage.swift."""
    made = stand.Tree(case)
    made.write("gateway", GATEWAY)
    made.write("conformance/ProbeKit/Linux/Stage/Stage.swift", STAGE_SWIFT)
    made.part_probes = part_probes
    return made


def new_runner(made, at_once, pool_size=3, **options):
    one = runner.Runner(made.root, gateway=[made.path("gateway")], registry=[sys.executable, "-B", os.path.join(REPO, "tools", "gen-registry")],
                        limiter=[], at_once=at_once, pool=runner.Pool(made.root, pool_size) if at_once else None)
    one.launch_allowance = HANG_LIMIT
    one.part_probes = made.part_probes
    for name, value in options.items():
        setattr(one, name, value)
    return one


def files_below(base):
    found = {}
    for directory, _, names in os.walk(base):
        for name in names:
            path = os.path.join(directory, name)
            with open(path, "rb") as f:
                found[os.path.relpath(path, base)] = f.read()
    return found


def lines(made, name):
    if not os.path.exists(made.path(name)):
        return []
    with open(made.path(name)) as f:
        return [json.loads(line) for line in f]


class Twins(unittest.TestCase):
    """Two trees made alike, one run serially and one at once, step by step."""

    def probes(self, made, rows=True):
        for module in ("Alpha", "Beta", "Gamma", "Delta"):
            made.probe("%s/One/fine" % module)
            made.probe("%s/One/traps" % module, behave="trap")
            made.probe("%s/Two/broken" % module, extra="// DOES_NOT_COMPILE")
            if rows:
                made.probe("%s/Two/row" % module, extra="// ROW_ERROR")
            made.probe("%s/Two/needs" % module, extra="// NEEDS_API")
            made.probe("%s/Three/%s" % (module, stand.SECRET), held=True, behave="crash")
            made.probe("%s/Three/held_broken" % module, held=True, extra="// DOES_NOT_COMPILE")
        made.probe("Beta/One/unplaced", extra="// UNPLACED clash")
        made.probe("Gamma/Two/links", extra="// LINKS_BADLY")

    def setUp(self):
        self.serial, self.at_once = tree(self), tree(self)
        self.step = 0

    def both(self, action):
        for made in (self.serial, self.at_once):
            action(made)

    def sync(self):
        """Gives every file outside .build the same modification time in both trees, which the
        signatures of excluded.json go by; a step later than the one before."""
        self.step += 1
        for made in (self.serial, self.at_once):
            for directory, names, files in os.walk(made.root):
                names[:] = [name for name in names if name != ".build"]
                for name in files:
                    os.utime(os.path.join(directory, name), ns=(10 ** 18 + self.step * 10 ** 9,) * 2)

    def run_both(self, expect_stop=None, **options):
        """Runs the serial tree and then the tree at once on the same inputs and holds them to
        each other. Returns what the run at once wrote on standard error."""
        self.sync()
        outcomes = []
        for made, at_once in ((self.serial, False), (self.at_once, True)):
            errors = io.StringIO()
            one = new_runner(made, at_once, **getattr(self, "options", {}))
            with unittest.mock.patch("sys.stderr", errors):
                try:
                    session = one.run(**options)
                    session.close()
                    outcomes.append(("ok", sorted(session.left_out), one.builds))
                except runner.Stop as stop:
                    # Parts at once that another part's stop ended had asked for builds of their own meanwhile.
                    outcomes.append(("stop", stop.status))
                    made.builds, made.first_builds = one.builds, one.budget.first_builds
            made.errors = errors.getvalue()
        self.assertEqual(outcomes[0], outcomes[1], self.at_once.errors)
        self.assertEqual(outcomes[1][0], "ok" if expect_stop is None else "stop", self.at_once.errors)
        if expect_stop is not None:
            self.assertEqual(outcomes[1][1], expect_stop)
        for parts in ((".build", "conform", "conformance", "holdout", "results"), (".build", "conform", "results")):
            self.assertEqual(files_below(self.serial.path(*parts)), files_below(self.at_once.path(*parts)))
        listed = [made.runner.list_path() for made in (self.serial, self.at_once)]
        if expect_stop is not None:
            # The parts at once that another part's stop ended kept what they had found; nothing else differs.
            return self.at_once.errors
        self.assertEqual([os.path.exists(path) for path in listed][0], os.path.exists(listed[1]))
        if os.path.exists(listed[0]):
            with open(listed[0], "rb") as one, open(listed[1], "rb") as other:
                self.assertEqual(one.read(), other.read())
        self.assertNotIn(stand.SECRET, self.at_once.errors)
        self.assertEqual(lines(self.at_once, "slots.violations"), [])
        return self.at_once.errors


class SameAsSerialStops(Twins):
    """A run at once of a list that cannot be read, of a budget used up, and of a build that fails
    outside the probes, as the serial run of the same tree; test_same_as_serial.py and
    test_same_as_serial_filters.py hold the others, apart so that the self-test runs them at once."""

    def test_a_list_that_cannot_be_read_or_is_of_an_earlier_format_is_settled_as_serially(self):
        self.both(self.probes)
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        listed = (*self.at_once.runner.sealed_parts, self.at_once.runner.list_name)
        self.both(lambda made: made.write("/".join(listed), "{not json"))
        said = self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertEqual(said.count("it is ignored and written again"), 1, said)
        self.assertEqual(self.serial.errors.count("it is ignored and written again"), 1)

        def former(made):
            with open(made.path(*listed)) as f:
                kept = json.load(f)
            made.write("/".join(listed), json.dumps({"cache": 1, "signature": kept["signature"], "probes": kept["probes"]}))
        self.both(former)
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))

    def test_a_budget_used_up_stops_both_alike_and_the_run_at_once_asks_for_no_more_builds(self):
        # Twelve parts, which need 26 builds.
        self.options = {"max_builds": 3}
        self.both(self.probes)
        self.run_both(expect_stop=runner.FAILED, kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertEqual(self.serial.builds - self.serial.first_builds, 3)
        begun = sum(1 for line in lines(self.at_once, "slots.log") if line[0] == "begin")
        self.assertLessEqual(begun, self.at_once.builds)
        self.assertLessEqual(self.at_once.builds - self.at_once.first_builds, 3)

    def test_a_build_that_fails_outside_the_probes_stops_both_alike(self):
        self.both(self.probes)
        self.both(lambda made: made.mode("gateway", "stray"))
        self.run_both(expect_stop=runner.FAILED, kinds=(runner.PUBLIC, runner.HOLDOUT))


class AtOnce(unittest.TestCase):
    """How the parts share the slots, the build of the worktree, and a stop."""

    def setUp(self):
        self.tree = tree(self, part_probes=1)
        for module in ("A", "B", "C", "D", "E", "F"):
            self.tree.probe("%s/Area/one" % module)
        self.tree.write("gateway.sleep", "0.4")

    def run_at_once(self, pool_size=2, **options):
        one = new_runner(self.tree, True, pool_size=pool_size)
        errors = io.StringIO()
        with unittest.mock.patch("sys.stderr", errors):
            session = one.run(**options)
        session.close()
        return one, errors.getvalue()

    def stop_at_once(self, status, pool_size=2):
        one = new_runner(self.tree, True, pool_size=pool_size)
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            with self.assertRaises(runner.Stop) as caught:
                one.run()
        self.assertEqual(caught.exception.status, status, caught.exception.message)
        return caught.exception.message

    def stages(self):
        """What lies in the stage of each slot, without the file git keeps there."""
        found = {}
        home = self.tree.path(".build", "stages")
        for slot in sorted(os.listdir(home)) if os.path.isdir(home) else []:
            stage = os.path.join(home, slot, *runner.SLOT_STAGE["toolchain"])
            if os.path.isdir(stage):
                found[slot] = sorted(set(os.listdir(stage)) - {"Stage.swift"})
        return found

    def test_parts_are_built_at_once_never_more_than_the_pool_and_never_two_in_one_slot(self):
        self.tree.write("gateway.meet", "held 2")
        self.run_at_once(pool_size=2)
        self.assertEqual(lines(self.tree, "meet.missed"), [])
        log = lines(self.tree, "slots.log")
        begun = [line for line in log if line[0] == "begin"]
        self.assertEqual(len(begun), 6)
        self.assertEqual(max(len(line[3]) for line in begun), 2)
        self.assertEqual({line[1] for line in begun}, {1, 2})
        self.assertEqual(lines(self.tree, "slots.violations"), [])
        # The build of the worktree came first, with its stages empty, and once.
        self.assertEqual(lines(self.tree, "base.calls"), [[]])
        for module in ("A", "B", "C", "D", "E", "F"):
            self.assertEqual(json.loads(self.tree.result("%s/Area/one" % module))["records"][0]["value"], 1)

    def test_the_stages_of_the_slots_and_of_the_worktree_hold_no_probe_after_a_run_and_after_a_stop(self):
        self.tree.write("conformance/ProbeKit/Linux/Stage/probes/left_over.swift", "// a run that was killed left this\n")
        self.run_at_once()
        self.assertEqual(self.stages(), {"1": [], "2": []})
        self.assertEqual(sorted(os.listdir(self.tree.path(*runner.SLOT_STAGE["toolchain"][1:]))), ["Stage.swift"])
        self.tree.write("slot.mode", "garbage 2")
        self.stop_at_once(runner.FAILED)
        self.assertEqual(self.stages(), {"1": [], "2": []})

    def test_a_part_that_stops_stops_the_others_and_no_result_is_written(self):
        self.tree.write("slot.mode", "garbage 2")
        self.tree.write("gateway.meet", "held 2")
        message = self.stop_at_once(runner.FAILED)
        self.assertEqual(lines(self.tree, "meet.missed"), [])
        self.assertTrue(os.path.exists(self.tree.path("meet.met")))
        self.assertIn("the answer of tools/build is not", message)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "A")))
        begun = [line for line in lines(self.tree, "slots.log") if line[0] == "begin"]
        self.assertLess(len(begun), 6)

    def test_a_failure_of_the_runner_in_a_part_is_named_and_its_traceback_kept_in_the_sealed_directory(self):
        def slip(*arguments, **options):
            raise RuntimeError("conformance/holdout/A/Area/%s.swift" % stand.SECRET)
        with unittest.mock.patch.object(runner.Runner, "self_check", slip):
            message = self.stop_at_once(runner.FAILED)
        self.assertRegex(message, r"^a part of the run failed in the runner itself \(RuntimeError\); the traceback is in "
                                  r"\.build/conform/conformance/holdout/parts/\d/failure\.txt$")
        self.assertNotIn(stand.SECRET, message)
        with open(self.tree.path(*message.rsplit(" ", 1)[1].split("/"))) as f:
            self.assertIn(stand.SECRET, f.read())

    def test_a_slot_another_run_holds_stops_the_run_before_it_stages_there(self):
        home = self.tree.path(".build", "stages", "2")
        os.makedirs(home)
        held = os.open(os.path.join(home, "lock"), os.O_RDWR | os.O_CREAT)
        self.addCleanup(os.close, held)
        fcntl.flock(held, fcntl.LOCK_EX)
        message = self.stop_at_once(runner.FAILED)
        self.assertIn(".build/stages/2 is held by another run of this worktree", message)
        self.assertNotIn(2, {line[1] for line in lines(self.tree, "slots.log")})

    def test_a_cancel_from_the_other_build_before_any_part_is_taken_stops_the_run_as_cancelled(self):
        one = new_runner(self.tree, True)
        normalized = runner.Runner.normalized

        def cancelled_meanwhile(this, *arguments):
            kept = normalized(this, *arguments)
            this.pool.cancel()
            return kept
        with unittest.mock.patch.object(runner.Runner, "normalized", cancelled_meanwhile), unittest.mock.patch("sys.stderr", io.StringIO()):
            with self.assertRaises(runner.Cancelled):
                one.run()
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "A")))

    def test_a_build_of_the_worktree_that_fails_ends_the_run_before_any_stage_is_built(self):
        self.tree.write("base.mode", "fails")
        message = self.stop_at_once(runner.FAILED)
        self.assertIn("the build fails outside the probes", message)
        self.assertIn("Sources/Foundation/Thing.swift:7:3: error: broken elsewhere", message)
        self.assertEqual(lines(self.tree, "slots.log"), [])

    def test_the_build_of_the_worktree_counts_toward_no_budget(self):
        one = new_runner(self.tree, True, pool_size=2, max_builds=6)
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            one.run().close()
        self.assertEqual((one.builds, len(lines(self.tree, "base.calls"))), (6, 1))

    def test_an_ended_build_of_a_stage_is_asked_for_again_on_half_the_cpus_it_had(self):
        self.tree.write("slot.mode", "ended 1")
        _, said = self.run_at_once()
        calls = [line for line in lines(self.tree, "slots.log") if line[0] == "begin" and line[1] == 1]
        self.assertEqual([line[4] for line in calls[:2]], [None, 2])
        self.assertIn("is asked for again with 2 CPUs for its compile jobs", said)

    def test_the_serial_run_is_kept_by_the_switch_and_is_the_run_of_a_stand_in(self):
        with unittest.mock.patch.dict(os.environ, {runner.SERIAL: "1"}):
            self.assertFalse(runner.Runner(self.tree.root).at_once)
        with unittest.mock.patch.dict(os.environ, {runner.SERIAL: ""}):
            self.assertTrue(runner.Runner(self.tree.root).at_once)
            self.assertFalse(runner.Runner(self.tree.root, gateway=[self.tree.path("gateway")]).at_once)
            self.assertTrue(runner.Runner(self.tree.root, gateway=[self.tree.path("gateway")], at_once=True).at_once)
        with self.assertRaises(runner.Stop):
            runner.Runner(self.tree.root, at_once=1)

    def test_a_run_of_one_part_without_a_pool_of_the_other_build_is_made_in_the_worktree(self):
        one = runner.Runner(self.tree.root, gateway=[self.tree.path("gateway")], registry=[sys.executable, "-B", os.path.join(REPO, "tools", "gen-registry")],
                            limiter=[], at_once=True)
        one.launch_allowance, one.part_probes = HANG_LIMIT, 1
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            one.run(prefix="A/Area").close()
        self.assertEqual((lines(self.tree, "slots.log"), lines(self.tree, "base.calls"), len(lines(self.tree, "gateway.calls"))), ([], [], 1))
        self.assertIsNone(one.pool)

    def test_the_serial_run_asks_for_no_build_of_a_stage(self):
        one = new_runner(self.tree, False)
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            one.run().close()
        self.assertEqual((lines(self.tree, "slots.log"), lines(self.tree, "base.calls"), len(lines(self.tree, "gateway.calls"))), ([], [], 6))


def command():
    """tools/conform as a module of its own for one test."""
    loader = importlib.machinery.SourceFileLoader("conform_for_at_once", CONFORM)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_at_once", loader))
    loader.exec_module(module)
    return module


class BothBuildsAtOnce(unittest.TestCase):
    """The runs of the toolchain's build and of the target's in one pool (tools/conform)."""

    LISTED = frozenset({"Tgt/Area"})

    def make(self):
        made = tree(self, part_probes=1)
        made.write("target-host.py", swapped(stand.HOST, ('"host.launches"', '"target.launches"'),
                                             ('"ok": [{"key": "k", "kind": "value", "value": 1}]', '"ok": [{"key": "k", "kind": "value", "value": 7}]')))
        made.write("conformance/TARGET_AREAS.txt", "# the areas\nTgt/Area\n")
        for area in ("Mod/Area", "Tgt/Other", "Tgt/Area", "Tgt/More"):
            made.probe(area + "/one")
            made.probe(area + "/two", extra="// DOES_NOT_COMPILE")
            made.probe(area + "/kept", held=True)
        made.write("gateway.sleep", "0.6")
        return made

    def run_areas(self, made, at_once, prefix=None, conform=None, timing=None):
        conform = conform or command()
        listed = frozenset({"Tgt/Area", "Tgt/More"})
        pair = []
        for on_target in (False, True):
            one = conform.AreaRunner(made.root, listed, on_target, gateway=[made.path("gateway")], registry=made.runner.registry, limiter=[], at_once=at_once)
            one.launch_allowance, one.part_probes = HANG_LIMIT, 1
            if timing is not None:
                one.shared = timing[one.kind]
            pair.append(one)
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            session = conform.run_areas(tuple(pair), listed, prefix, dict(kinds=(runner.PUBLIC, runner.HOLDOUT), timeout=runner.DEFAULT_TIMEOUT))
        session.close()
        return session

    def test_both_builds_run_at_once_in_one_pool_and_write_what_they_write_one_after_the_other(self):
        serial, at_once = self.make(), self.make()
        at_once.write("gateway.meet", "kinds")
        timing = {kind: runner.Shared(at_once.path("timing"), kind) for kind in ("toolchain", "target")}
        timing["toolchain"].keep_times({}, 6000.0)
        timing["target"].keep_times({}, 8000.0)
        one = self.run_areas(serial, False)
        other = self.run_areas(at_once, True, timing=timing)
        phase = timing["target"].phase()
        self.assertGreater(phase, 0)
        self.assertNotEqual(phase, 8000.0)
        self.assertEqual(timing["toolchain"].phase(), phase)
        self.assertEqual((sorted(one.left_out), sorted(one.target_areas)), (sorted(other.left_out), sorted(other.target_areas)))
        for parts in ((".build", "conform", "conformance", "holdout", "results"), (".build", "conform", "results")):
            self.assertEqual(files_below(serial.path(*parts)), files_below(at_once.path(*parts)))
        self.assertEqual(json.loads(at_once.result("Tgt/Area/one"))["records"][0]["value"], 7)
        begun = [line for line in lines(at_once, "slots.log") if line[0] == "begin"]
        self.assertLessEqual(max(len(line[3]) for line in begun), runner.AT_ONCE)
        # A build of a stage for the target ran beside one of the toolchain's.
        mixed = False
        kinds = {}
        for line in lines(at_once, "slots.log"):
            if line[0] == "begin":
                kinds[line[1]] = line[2]
                mixed = mixed or len(set(kinds.values())) == 2
            else:
                kinds.pop(line[1], None)
        self.assertTrue(mixed)
        self.assertEqual(lines(at_once, "meet.missed"), [])
        self.assertEqual(len(lines(at_once, "base.calls")), 1)
        self.assertEqual(lines(at_once, "slots.violations"), [])

    def test_after_a_run_of_the_other_kind_the_two_runners_empty_the_shared_results_once(self):
        made = self.make()
        sealed = (".build", "conform", "conformance", "holdout")
        with unittest.mock.patch.dict(os.environ, NASHI_BUILD_KIND="work"):
            self.run_areas(made, True)
        stale = made.path(".build", "conform", "results", "stale.json")
        with open(stale, "w") as f:
            f.write("{}")
        conform = command()
        emptied, empty = [], conform.runner.Runner.empty

        def slow(one, parts):
            if parts[-1] != "results":
                return empty(one, parts)
            emptied.append(parts)
            path = one.own(parts)
            shutil.rmtree(path)
            time.sleep(1)  # a second emptying at the same time would fail here
            os.mkdir(path)
            return path

        with unittest.mock.patch.dict(os.environ, NASHI_BUILD_KIND="full"), unittest.mock.patch.object(conform.runner.Runner, "empty", slow):
            self.run_areas(made, True, conform=conform)
        self.assertEqual(sorted(emptied), [(".build", "conform", "conformance", "holdout", "results"), (".build", "conform", "results")])
        self.assertFalse(os.path.exists(stale))
        self.assertEqual(json.loads(made.result("Tgt/Area/one"))["records"][0]["value"], 7)
        with open(made.path(*sealed, "results-kind")) as f:
            self.assertEqual(f.read(), "full")

    def test_the_runner_that_empties_the_results_forgets_the_other_builds_session_too(self):
        for prefix, other in (("Mod/Area", (".build", "conform", "target")), ("Tgt/Area", (".build", "conform"))):
            with self.subTest(prefix=prefix):
                made = self.make()
                with unittest.mock.patch.dict(os.environ, NASHI_BUILD_KIND="work"):
                    self.run_areas(made, True)
                record = made.path(*other, "conformance", "holdout", "session.json")
                with open(record, "w") as f:
                    f.write("{}")
                with unittest.mock.patch.dict(os.environ, NASHI_BUILD_KIND="full"):
                    self.run_areas(made, True, prefix=prefix)
                self.assertFalse(os.path.exists(record))

    def test_a_run_of_the_target_alone_empties_what_an_ended_run_left_in_the_toolchains_stage(self):
        made = self.make()
        made.write("conformance/ProbeKit/Linux/Stage/probes/left_over.swift", "// a run that was killed left this\n")
        self.run_areas(made, True, prefix="Tgt/Area")
        self.assertFalse(os.path.lexists(made.path("conformance", "ProbeKit", "Linux", "Stage", "probes", "left_over.swift")))
        self.assertEqual(sorted(os.listdir(made.path("conformance", "ProbeKit", "Linux", "Stage"))), ["Stage.swift"])


if __name__ == "__main__":
    unittest.main()
