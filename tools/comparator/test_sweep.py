# SPDX-License-Identifier: Apache-2.0
"""Tests of the seed-sensitivity sweep (ADR-0056 (e); tools/comparator/sweep.py and
tools/seed-sweep): it runs only the areas of conformance/TARGET_AREAS.txt, once pinned, the
fixed number of times with the hash seed not pinned, then once pinned again; it reports each probe
whose random-seed result differs from its pinned one as seed-sensitive, one whose pinned results
disagree as unsteady, and no other, the holdout by area and count only; it writes nothing a judge
reads; its account replaces the one of an earlier sweep; and it is no part of the gate. The runs are stand-ins that write
result documents as a script says. Run by `tools/conform --selftest`, and so by `make check`."""
import ast
import importlib.machinery
import importlib.util
import io
import os
import re
import subprocess
import sys
import tempfile
import unittest
import unittest.mock
from contextlib import redirect_stderr, redirect_stdout

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(HERE)), "conformance", "ProbeKit", "Linux"))
import judge  # noqa: E402
import runner  # noqa: E402
import sweep  # noqa: E402
from test_conform import HOLDOUT, PUBLIC, SECRET, Tree  # noqa: E402

TOOLS = os.path.dirname(HERE)
ROOT = os.path.dirname(TOOLS)
SEED_SWEEP = os.path.join(TOOLS, "seed-sweep")
PASS_VALUE, FAIL_VALUE = 1, 2
HELD = "T/B/" + SECRET


class Session:
    def __init__(self, results):
        self.results = results
        self.closed = False

    def close(self):
        self.closed = True


class Stands:
    """A tree of probes and a stand-in for the runs, whose results follow `script`."""

    def __init__(self, test):
        directory = tempfile.TemporaryDirectory()
        test.addCleanup(directory.cleanup)
        self.root = os.path.realpath(directory.name)
        self.tree = Tree(self.root)
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "# SPDX-License-Identifier: Apache-2.0\n# areas\nT/B\nT/C\n")
        self.ids = [(PUBLIC, "T/B/flips"), (PUBLIC, "T/B/steady"), (HOLDOUT, HELD), (PUBLIC, "T/C/fine"), (PUBLIC, "M/A/other")]
        for kind, probe_id in self.ids:
            self.tree.probe(probe_id, kind, golden=PASS_VALUE, actual=None)
        self.tree.listing(PUBLIC, ["T/B/steady", "T/C/fine", "M/A/other"])
        self.tree.listing(HOLDOUT, [HELD])
        # Results by probe id: `script` of the n-th random-seed run, `pinned` of the n-th pinned one.
        self.script = {}
        self.pinned = {}
        self.calls = []
        self.made = 0
        self.sessions = []
        self.sealed = self.tree.path(".build", "conform", "conformance", "holdout")

    def run(self, prefix, pinned):
        self.calls.append((prefix, pinned))
        number = sum(1 for one, seed in self.calls if one == prefix and seed == pinned)
        self.made += 1
        results = os.path.join(self.root, "results-%d" % self.made)
        os.makedirs(results)
        for kind, probe_id in self.ids:
            if not os.path.exists(self.tree.source(probe_id, kind)) or not judge.matches(probe_id, prefix):
                continue
            value = (self.pinned if pinned else self.script).get(probe_id, lambda n: PASS_VALUE)(number)
            if value is None:
                continue
            fields = {"status": "trap", "trap": "X.y()", "records": []} if value == "trap" else \
                {"status": "ok", "records": [{"key": "v", "kind": "value", "value": value}]}
            self.tree.document(os.path.join(results, *judge.RESULT_DIRS[kind], probe_id + ".json"), probe_id, kind, **fields)
        session = Session(results)
        self.sessions.append(session)
        return session

    def account(self):
        with open(os.path.join(self.sealed, sweep.ACCOUNT)) as f:
            return f.read()


def calls(areas, runs):
    """The runs a sweep of `areas` asks for: pinned, `runs` with a random seed, pinned."""
    return [(area, True) for area in areas] + [(area, False) for area in areas] * runs + [(area, True) for area in areas]


class Sweep(unittest.TestCase):
    def setUp(self):
        self.s = Stands(self)
        self.lines = []

    def sweep(self, areas=("T/B", "T/C"), **options):
        return sweep.sweep(self.s.root, frozenset(areas), self.s.run, self.s.sealed, say=self.lines.append, **options)

    def said(self):
        return "\n".join(self.lines)

    def test_a_probe_whose_result_changes_is_reported_by_id_with_its_tally_and_no_steady_probe_is(self):
        self.s.script["T/B/flips"] = lambda n: FAIL_VALUE if n % 3 == 0 else PASS_VALUE
        before = self.s.tree.files()
        self.assertEqual(self.sweep(runs=6), sweep.CHANGED)
        seen = [line for line in self.lines if line.startswith(("SEED-SENSITIVE", "UNSTEADY"))]
        self.assertEqual(seen, ["SEED-SENSITIVE T/B/flips: pinned PASS, PASS; random seeds 4 PASS, 2 FAIL"])
        self.assertIn("1 public and 0 holdout probes SEED-SENSITIVE; 0 public and 0 holdout probes UNSTEADY", self.said())
        self.assertIn("public T/B/flips SEED-SENSITIVE: pinned PASS, PASS; random seeds PASS, PASS, FAIL, PASS, PASS, FAIL\n", self.s.account())
        # Each run is of every listed area, one after the other: pinned, six random, pinned; never another area.
        self.assertEqual(self.s.calls, calls(["T/B", "T/C"], 6))
        self.assertTrue(all(session.closed for session in self.s.sessions))
        # Nothing a judge reads is written: no list, no STATUS.json, no golden.
        after = self.s.tree.files()
        for path in set(before) | set(after):
            if path.startswith("conformance/"):
                self.assertEqual(after.get(path), before.get(path), path)

    def test_every_probe_steady_is_no_finding(self):
        self.assertEqual(self.sweep(runs=3), sweep.STEADY)
        self.assertFalse([line for line in self.lines if line.startswith("SEED-SENSITIVE")])
        self.assertIn("no probe changed its result", self.said())
        self.assertIn("4 probes had the same result in every run judged", self.s.account())
        self.assertEqual(self.s.calls, calls(["T/B", "T/C"], 3))
        # The last run is pinned, so the results it leaves behind are never of a random seed.
        self.assertTrue(self.s.calls[-1][1])

    def test_a_probe_that_always_fails_is_steady_and_a_change_between_fail_and_trap_is_reported(self):
        for script in (self.s.script, self.s.pinned):
            script["T/B/steady"] = lambda n: FAIL_VALUE
            script["T/C/fine"] = lambda n: FAIL_VALUE
        self.s.script["T/C/fine"] = lambda n: "trap" if n == 2 else FAIL_VALUE
        self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        self.assertNotIn("T/B/steady", self.said())
        self.assertIn("SEED-SENSITIVE T/C/fine: pinned FAIL, FAIL; random seeds 2 FAIL, 1 TRAP", self.lines)

    def test_a_pass_only_under_the_pinned_seed_is_reported_though_every_random_run_agrees(self):
        self.s.script["T/B/steady"] = lambda n: FAIL_VALUE
        self.assertEqual(self.sweep(runs=4), sweep.CHANGED)
        self.assertEqual([line for line in self.lines if "T/B/steady" in line],
                         ["SEED-SENSITIVE T/B/steady: pinned PASS, PASS; random seeds 4 FAIL"])
        self.assertNotIn("no probe changed its result", self.said())

    def test_a_probe_whose_pinned_runs_disagree_is_unsteady_and_not_put_down_to_the_seed(self):
        self.s.pinned["T/C/fine"] = lambda n: FAIL_VALUE if n == 2 else PASS_VALUE
        self.s.script["T/B/flips"] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.s.pinned["T/B/flips"] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        self.assertIn("UNSTEADY T/C/fine: pinned PASS, FAIL; random seeds 3 PASS", self.lines)
        self.assertIn("UNSTEADY T/B/flips: pinned FAIL, PASS; random seeds 2 PASS, 1 FAIL", self.lines)
        self.assertFalse([line for line in self.lines if line.startswith("SEED-SENSITIVE")])
        self.assertIn("0 public and 0 holdout probes SEED-SENSITIVE; 2 public and 0 holdout probes UNSTEADY", self.said())
        self.assertIn("public T/C/fine UNSTEADY: pinned PASS, FAIL; random seeds PASS, PASS, PASS\n", self.s.account())
        self.assertIn("2 probes had the same result in every run judged", self.s.account())

    def test_a_holdout_probe_that_changes_is_shown_by_area_and_count_and_in_full_only_in_the_sealed_account(self):
        self.s.script[HELD] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("SEED-SENSITIVE 1 holdout probe of T/B", self.lines)
        self.assertIn("0 public and 1 holdout probes SEED-SENSITIVE", self.said())
        self.assertNotIn(SECRET, self.said())
        self.assertIn("holdout %s SEED-SENSITIVE: pinned PASS, PASS; random seeds FAIL, PASS" % HELD, self.s.account())

    def test_a_moved_holdout_probe_that_changes_stays_sealed_until_recorded(self):
        os.remove(self.s.tree.source(HELD, HOLDOUT))
        self.s.tree.probe(HELD, PUBLIC, golden=PASS_VALUE, actual=None)
        self.s.ids = [(PUBLIC if probe_id == HELD else kind, probe_id) for kind, probe_id in self.s.ids]
        self.s.script[HELD] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("SEED-SENSITIVE 1 holdout probe of T/B", self.lines)
        self.assertIn("0 public and 1 holdout probes SEED-SENSITIVE", self.said())
        self.assertNotIn(SECRET, self.said())
        self.assertIn("public %s SEED-SENSITIVE: pinned PASS, PASS; random seeds FAIL, PASS" % HELD, self.s.account())

    def test_an_unsteady_holdout_probe_is_shown_by_area_and_count_only(self):
        self.s.pinned[HELD] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("UNSTEADY 1 holdout probe of T/B", self.lines)
        self.assertNotIn(SECRET, self.said())
        self.assertIn("holdout %s UNSTEADY: pinned FAIL, PASS" % HELD, self.s.account())
        self.assertIn(os.path.join("conformance", "holdout", sweep.ACCOUNT), self.said())

    def test_a_probe_without_a_result_document_in_a_run_is_a_change(self):
        self.s.script["T/C/fine"] = lambda n: None if n == 2 else PASS_VALUE
        self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        found = [line for line in self.lines if line.startswith("SEED-SENSITIVE T/C/fine")]
        # The judge counts a probe without a result document as a failure.
        self.assertEqual(found, ["SEED-SENSITIVE T/C/fine: pinned PASS, PASS; random seeds 2 PASS, 1 FAIL"])

    def test_a_probe_the_judge_does_not_report_in_a_run_is_missing_there(self):
        real = sweep.judge_run
        made = []

        def drops_in_run_3(root, results, area, unavailable):
            made.append(area)
            found = real(root, results, area, unavailable)
            if len(made) == 3 * 2 + 2:  # the T/C run of the third random-seed run
                del found[(PUBLIC, "T/C/fine")]
            return found
        with unittest.mock.patch.object(sweep, "judge_run", drops_in_run_3):
            self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        self.assertIn("SEED-SENSITIVE T/C/fine: pinned PASS, PASS; random seeds 2 PASS, 1 %s" % sweep.MISSING, self.lines)
        self.assertIn("public T/C/fine SEED-SENSITIVE: pinned PASS, PASS; random seeds PASS, PASS, %s\n" % sweep.MISSING, self.s.account())

    def test_a_probe_missing_from_a_pinned_run_is_unsteady(self):
        real = sweep.judge_run
        made = []

        def drops_in_the_last(root, results, area, unavailable):
            made.append(area)
            found = real(root, results, area, unavailable)
            if len(made) == 2 * 2 + 4:  # the T/C run of the second pinned run
                del found[(PUBLIC, "T/C/fine")]
            return found
        with unittest.mock.patch.object(sweep, "judge_run", drops_in_the_last):
            self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("UNSTEADY T/C/fine: pinned PASS, %s; random seeds 2 PASS" % sweep.MISSING, self.lines)

    def test_an_area_without_its_library_is_left_out_using_the_session(self):
        self.s.tree.write(self.s.tree.path(*judge.optional_libraries.AREAS), "T/B libheif\n")
        for kind, probe_id in self.s.ids:
            if judge.area_of(probe_id) == "T/B":
                self.s.pinned[probe_id] = lambda _: None
        self.s.script["T/C/fine"] = lambda _: FAIL_VALUE

        def run(area, pinned):
            session = self.s.run(area, pinned)
            session.unavailable = {"T/B": "libheif"} if area == "T/B" else {}
            return session

        self.assertEqual(sweep.sweep(self.s.root, ["T/B", "T/C"], run, self.s.sealed,
                                     runs=2, say=self.lines.append), sweep.CHANGED)
        self.assertEqual(self.s.calls, [("T/B", True)] + calls(["T/C"], 2))
        left_out = "LEFT OUT T/B: libheif absent from the build"
        self.assertEqual(self.lines.count(left_out), 1)
        self.assertIn(left_out + "\n", self.s.account())
        self.assertIn("SEED-SENSITIVE T/C/fine: pinned PASS, PASS; random seeds 2 FAIL", self.lines)
        self.assertTrue(all(session.closed for session in self.s.sessions))

    def test_the_number_of_runs_is_bounded_on_both_sides_and_checked_before_anything_runs(self):
        for runs in (sweep.MIN_RUNS - 1, sweep.MAX_RUNS + 1, 0, -3, True, 2.0, "3", None, float("nan")):
            with self.subTest(runs=runs), self.assertRaises(judge.ConformError):
                self.sweep(runs=runs)
        self.assertEqual(self.s.calls, [])
        self.assertEqual(self.sweep(runs=sweep.MIN_RUNS), sweep.STEADY)
        self.assertEqual(self.s.calls, calls(["T/B", "T/C"], sweep.MIN_RUNS))
        self.s.calls.clear()
        self.assertEqual(self.sweep(areas=("T/C",), runs=sweep.MAX_RUNS), sweep.STEADY)
        self.assertEqual(self.s.calls, calls(["T/C"], sweep.MAX_RUNS))

    def test_the_default_is_a_fixed_number_of_runs(self):
        self.assertEqual(self.sweep(areas=("T/C",)), sweep.STEADY)
        self.assertEqual(self.s.calls, calls(["T/C"], sweep.RUNS))
        self.assertEqual(sweep.RUNS, 10)

    def test_no_listed_area_runs_nothing(self):
        self.assertEqual(self.sweep(areas=()), sweep.STEADY)
        self.assertEqual(self.s.calls, [])
        self.assertIn("lists no area; nothing was run", self.said())

    def test_areas_that_are_not_areas_are_refused(self):
        for areas in (("T",), ("T/B/flips",), (3,), ("T/B", 3), ("T/C", None)):
            with self.subTest(areas=areas), self.assertRaises(judge.ConformError):
                self.sweep(areas=areas)
        self.assertEqual(self.s.calls, [])

    def test_the_account_of_an_earlier_sweep_is_replaced_and_a_sweep_that_stops_says_so(self):
        self.s.script["T/B/flips"] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("T/B/flips", self.s.account())
        self.s.script.clear()
        self.s.calls.clear()
        self.assertEqual(self.sweep(runs=2), sweep.STEADY)
        self.assertNotIn("T/B/flips", self.s.account())
        # A run that cannot be made stops the sweep; the account says how far it came, not what an earlier sweep found.
        real = self.s.run

        def fails_in_run_2(prefix, pinned):
            if len(self.s.calls) == 5:
                raise runner.Stop(runner.FAILED, "tools/build failed")
            return real(prefix, pinned)
        self.s.calls.clear()
        with self.assertRaises(runner.Stop):
            sweep.sweep(self.s.root, frozenset(["T/B", "T/C"]), fails_in_run_2, self.s.sealed, runs=3, say=self.lines.append)
        self.assertIn("the sweep did not finish: 1 of 2 pinned runs and 1 of 3 random-seed runs of T/B, T/C were judged when it stopped (Stop)",
                      self.s.account())

    def test_a_problem_the_judge_finds_stops_the_sweep_without_naming_a_holdout_probe(self):
        problem = judge.Report()
        problem.problems.append("a result of %s cannot be read" % HELD)
        with unittest.mock.patch.object(judge, "run", lambda *a, **k: problem):
            with self.assertRaises(sweep.SweepError) as raised:
                self.sweep(runs=2)
        self.assertNotIn(SECRET, "\n".join(raised.exception.args[0]) + self.said())
        self.assertIn(SECRET, self.s.account())
        self.assertIn("did not finish: 0 of 2 pinned runs and 0 of 2 random-seed runs", self.s.account())


def load(path, name):
    loader = importlib.machinery.SourceFileLoader(name, path)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class Command(unittest.TestCase):
    def setUp(self):
        self.s = Stands(self)
        self.command = load(SEED_SWEEP, "seed_sweep_under_test")
        self.conform = self.command.load_conform()
        self.made = []

        def chance_runs(root, listed, timeout):
            self.made.append((root, listed, timeout))
            return self.s.run
        patch = unittest.mock.patch.object(self.conform, "chance_runs", chance_runs)
        patch.start()
        self.addCleanup(patch.stop)
        loading = unittest.mock.patch.object(self.command, "load_conform", lambda: self.conform)
        loading.start()
        self.addCleanup(loading.stop)

    def main(self, *args):
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            try:
                status = self.command.main(list(args), root=self.s.root)
            except SystemExit as leaving:
                status = leaving.code
        return status, out.getvalue(), err.getvalue()

    def test_the_command_sweeps_the_listed_areas_unpinned_in_no_session_and_exits_1_on_a_finding(self):
        self.s.script["T/B/flips"] = lambda n: FAIL_VALUE if n == 2 else PASS_VALUE
        seen = []
        real = self.s.run
        self.s.run = lambda prefix, pinned: seen.append(os.environ.get(runner.SESSION)) or real(prefix, pinned)
        with unittest.mock.patch.dict(os.environ, {runner.SESSION: "0" * 32}):
            status, out, err = self.main("--runs", "3", "--timeout", "7")  # limit: input, stated back to the runner
        self.assertEqual(status, 1, out + err)
        self.assertIn("SEED-SENSITIVE T/B/flips: pinned PASS, PASS; random seeds 2 PASS, 1 FAIL", out)
        self.assertEqual(self.made, [(self.s.root, frozenset(["T/B", "T/C"]), 7.0)])
        self.assertEqual(self.s.calls, calls(["T/B", "T/C"], 3))
        self.assertEqual(set(seen), {None})

    def test_the_command_exits_0_when_nothing_changes(self):
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, 0, out + err)
        self.assertEqual(self.made[0][2], runner.DEFAULT_TIMEOUT)
        self.assertEqual(self.s.calls, calls(["T/B", "T/C"], 2))

    def test_a_missing_list_is_unusable_and_runs_nothing(self):
        os.unlink(self.s.tree.path("conformance", "TARGET_AREAS.txt"))
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, 2, out + err)
        self.assertIn("TARGET_AREAS.txt", err)
        self.assertEqual(self.s.calls, [])

    def test_a_list_that_names_an_area_without_probes_is_unusable(self):
        self.s.tree.write(self.s.tree.path("conformance", "TARGET_AREAS.txt"), "# SPDX-License-Identifier: Apache-2.0\nT/Z\n")
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, 2, out + err)
        self.assertEqual(self.s.calls, [])

    def test_a_run_that_cannot_be_made_exits_with_the_runners_status(self):
        def stop(prefix, pinned):
            raise runner.Stop(runner.LIMITED, "the build was ended")
        self.s.run = stop
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, runner.LIMITED, out + err)
        self.assertIn("the build was ended", err)

    def test_a_judging_problem_exits_3_and_an_error_of_the_command_exits_4(self):
        problem = judge.Report()
        problem.problems.append("broken")
        with unittest.mock.patch.object(judge, "run", lambda *a, **k: problem):
            status, out, err = self.main("--runs", "2")
        self.assertEqual(status, 3, out + err)

        def broken(prefix, pinned):
            raise KeyError("x")
        self.s.run = broken
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, self.command.INTERNAL, out + err)
        self.assertIn("Traceback", err)
        self.assertIn("the command itself failed", err)

    def test_bad_arguments_exit_2_without_a_traceback(self):
        for args in (("--runs", "1"), ("--runs", "51"), ("--runs", "x"), ("--timeout", "nan"), ("--timeout", "inf"),  # limit: rejected input, nothing runs
                     ("--timeout", "0"), ("--timeout", "601"), ("--filter", "T/B"), ("--holdout",)):  # limit: rejected input, nothing runs
            with self.subTest(args=args):
                done = subprocess.run([sys.executable, "-B", SEED_SWEEP] + list(args), capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(done.returncode, 2, done.stderr)
                self.assertNotIn("Traceback", done.stderr)


class TargetRuns(unittest.TestCase):
    """The real runs the command asks for, of an area conformance/TARGET_AREAS.txt lists: the
    runners chance_runs makes, the build each one selects, and the environment of the host."""

    def test_a_random_seed_run_of_a_listed_area_runs_the_target_host_without_the_pin_and_a_pinned_one_with_it(self):
        s = Stands(self)
        conform = load(SEED_SWEEP, "seed_sweep_for_target_runs").load_conform()
        listed = frozenset(["T/B", "T/C"])
        made = []
        with unittest.mock.patch.object(conform, "run_areas", lambda runners, listed, prefix, options: made.append((runners, prefix, options)) or Session(None)), \
                unittest.mock.patch.dict(os.environ, {runner.DETERMINISTIC_HASHING: "1"}):
            for pinned in (False, True):
                conform.chance_runs(s.root, listed, 7.0)("T/B", pinned)
            environments = [[one.host_environment("UTC") for one in runners] for runners, _, _ in made]
        for (runners, prefix, options), pinned, environment in zip(made, (False, True), environments):
            with self.subTest(pinned=pinned):
                toolchain, target = runners
                self.assertEqual((toolchain.on_target, target.on_target), (False, True))
                self.assertEqual((toolchain.pinned_hashing, target.pinned_hashing), (pinned, pinned))
                self.assertEqual(target.host, os.path.join(s.root, *conform.TARGET_HOST))
                self.assertEqual(prefix, "T/B")
                self.assertEqual(options["timeout"], 7.0)
                self.assertEqual(set(options["kinds"]), {runner.PUBLIC, runner.HOLDOUT})
                for one in environment:
                    self.assertEqual(one.get(runner.DETERMINISTIC_HASHING), "1" if pinned else None)
        # A listed area is run by the target's build only.
        self.assertEqual(conform.builds_under(listed, "T/B"), (False, True))


class NotAGate(unittest.TestCase):
    """No judge of the gate reaches the sweep: no line of the Makefile or of a harness script
    names the command or its module other than in a comment, and tools/conform, whose usage text
    may name it, neither imports the module nor holds the command's name in its code."""

    REACHES = re.compile(r"seed-sweep|\bsweep\.py\b|\bimport\s+sweep\b|\bfrom\s+sweep\b|\bsweep\.sweep\b")

    def gate_files(self):
        yield os.path.join(ROOT, "Makefile")
        for name in ("check", "nightly", "build"):
            yield os.path.join(ROOT, "tools", name)
        harness = os.path.join(ROOT, "harness")
        for name in sorted(os.listdir(harness)):
            path = os.path.join(harness, name)
            if os.path.isfile(path) and not name.endswith((".jsonl", ".md", ".txt")):
                yield path

    def reaching(self, text):
        return [line for line in text.splitlines() if self.REACHES.search(line) and not line.lstrip().startswith("#")]

    def test_neither_make_check_nor_landing_nor_tools_conform_runs_the_sweep(self):
        files = list(self.gate_files())
        self.assertIn(os.path.join(ROOT, "harness", "land"), files)
        self.assertIn(os.path.join(ROOT, "tools", "check"), files)
        for path in files:
            with self.subTest(path=os.path.relpath(path, ROOT)):
                with open(path, encoding="utf-8", errors="replace") as f:
                    self.assertEqual(self.reaching(f.read()), [])

    def code_reaching(self, source):
        tree = ast.parse(source)
        usage = ast.get_docstring(tree, clean=False)
        found = []
        for node in ast.walk(tree):
            if isinstance(node, ast.Import):
                found += [alias.name for alias in node.names if alias.name.split(".")[0] == "sweep"]
            elif isinstance(node, ast.ImportFrom) and (node.module or "").split(".")[0] == "sweep":
                found.append(node.module)
            elif isinstance(node, ast.Attribute) and isinstance(node.value, ast.Name) and node.value.id == "sweep":
                found.append("sweep." + node.attr)
            elif isinstance(node, ast.Constant) and isinstance(node.value, str) and node.value != usage \
                    and re.search(r"seed-sweep|\bsweep\.py\b", node.value):
                found.append(node.value)
        return found

    def test_tools_conform_neither_imports_the_sweep_nor_runs_the_command(self):
        with open(os.path.join(TOOLS, "conform"), encoding="utf-8") as f:
            self.assertEqual(self.code_reaching(f.read()), [])

    def test_the_check_of_tools_conform_sees_an_import_a_call_and_the_name_in_code_but_not_in_the_usage_text(self):
        self.assertEqual(self.code_reaching('"""Usage: see tools/seed-sweep."""\nx = 1\n'), [])
        self.assertTrue(self.code_reaching('"""Usage."""\nimport sweep\n'))
        self.assertTrue(self.code_reaching('"""Usage."""\nfrom sweep import sweep as s\n'))
        self.assertTrue(self.code_reaching('"""Usage."""\nsweep.sweep(1)\n'))
        self.assertTrue(self.code_reaching('"""Usage."""\nrun(["tools/seed-sweep"])\n'))

    def test_the_check_sees_a_line_that_runs_the_sweep_and_passes_a_comment(self):
        self.assertTrue(self.reaching("check:\n\ttools/seed-sweep --runs 2\n"))
        self.assertTrue(self.reaching("import sweep\n"))
        self.assertTrue(self.reaching("    return sweep.sweep(root, listed, run, sealed)\n"))
        self.assertEqual(self.reaching("# tools/seed-sweep is not part of the gate\n"), [])


if __name__ == "__main__":
    unittest.main()
