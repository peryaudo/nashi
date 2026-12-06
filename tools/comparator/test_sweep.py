# SPDX-License-Identifier: Apache-2.0
"""Tests of the seed-sensitivity sweep (ADR-0056 (e); tools/comparator/sweep.py and
tools/seed-sweep): it runs only the areas of conformance/TARGET_AREAS.txt, each run with the hash
seed not pinned, the fixed number of times; it reports each probe whose result changes and no
other, the holdout by area and count only; it writes nothing a judge reads; its account replaces
the one of an earlier sweep; and it is no part of the gate. The runs are stand-ins that write
result documents as a script says. Run by `tools/conform --selftest`, and so by `make check`."""
import importlib.machinery
import importlib.util
import io
import os
import subprocess
import sys
import tempfile
import unittest
import unittest.mock
from contextlib import redirect_stderr, redirect_stdout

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
        self.script = {}
        self.calls = []
        self.made = 0
        self.sessions = []
        self.sealed = self.tree.path(".build", "conform", "conformance", "holdout")

    def run(self, prefix, pinned):
        self.calls.append((prefix, pinned))
        number = sum(1 for one, _ in self.calls if one == prefix)
        self.made += 1
        results = os.path.join(self.root, "results-%d" % self.made)
        os.makedirs(results)
        for kind, probe_id in self.ids:
            if not os.path.exists(self.tree.source(probe_id, kind)) or not judge.matches(probe_id, prefix):
                continue
            value = self.script.get(probe_id, lambda n: PASS_VALUE)(number)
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
        self.assertIn("SEED-SENSITIVE T/B/flips: 4 PASS, 2 FAIL", self.lines)
        seen = [line for line in self.lines if line.startswith("SEED-SENSITIVE")]
        self.assertEqual(seen, ["SEED-SENSITIVE T/B/flips: 4 PASS, 2 FAIL"])
        self.assertIn("1 public and 0 holdout probes changed their result", self.said())
        self.assertIn("public T/B/flips changed its result: PASS, PASS, FAIL, PASS, PASS, FAIL", self.s.account())
        # Each run is of every listed area, one after the other, never pinned, never of another area.
        self.assertEqual(self.s.calls, [("T/B", False), ("T/C", False)] * 6)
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
        self.assertEqual(len(self.s.calls), 6)

    def test_a_probe_that_always_fails_is_steady_and_a_change_between_fail_and_trap_is_reported(self):
        self.s.script["T/B/steady"] = lambda n: FAIL_VALUE
        self.s.script["T/C/fine"] = lambda n: "trap" if n == 2 else FAIL_VALUE
        self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        self.assertNotIn("T/B/steady", self.said())
        self.assertIn("SEED-SENSITIVE T/C/fine: 2 FAIL, 1 TRAP", self.lines)

    def test_a_holdout_probe_that_changes_is_shown_by_area_and_count_and_in_full_only_in_the_sealed_account(self):
        self.s.script[HELD] = lambda n: FAIL_VALUE if n == 1 else PASS_VALUE
        self.assertEqual(self.sweep(runs=2), sweep.CHANGED)
        self.assertIn("SEED-SENSITIVE 1 holdout probe of T/B", self.lines)
        self.assertIn("0 public and 1 holdout probes changed their result", self.said())
        self.assertNotIn(SECRET, self.said())
        self.assertIn("holdout %s changed its result: FAIL, PASS" % HELD, self.s.account())
        self.assertIn(os.path.join("conformance", "holdout", sweep.ACCOUNT), self.said())

    def test_a_probe_missing_from_a_run_is_a_change(self):
        self.s.script["T/C/fine"] = lambda n: None if n == 2 else PASS_VALUE
        self.assertEqual(self.sweep(runs=3), sweep.CHANGED)
        found = [line for line in self.lines if line.startswith("SEED-SENSITIVE T/C/fine")]
        self.assertEqual(len(found), 1)
        # The judge counts a probe without a result as not passing; it is reported either way.
        self.assertIn("2 PASS, 1 ", found[0])

    def test_the_number_of_runs_is_bounded_on_both_sides_and_checked_before_anything_runs(self):
        for runs in (sweep.MIN_RUNS - 1, sweep.MAX_RUNS + 1, 0, -3, True, 2.0, "3", None, float("nan")):
            with self.subTest(runs=runs), self.assertRaises(judge.ConformError):
                self.sweep(runs=runs)
        self.assertEqual(self.s.calls, [])
        self.assertEqual(self.sweep(runs=sweep.MIN_RUNS), sweep.STEADY)
        self.assertEqual(len(self.s.calls), 2 * sweep.MIN_RUNS)
        self.s.calls.clear()
        self.assertEqual(self.sweep(areas=("T/C",), runs=sweep.MAX_RUNS), sweep.STEADY)
        self.assertEqual(self.s.calls, [("T/C", False)] * sweep.MAX_RUNS)

    def test_the_default_is_a_fixed_number_of_runs(self):
        self.assertEqual(self.sweep(areas=("T/C",)), sweep.STEADY)
        self.assertEqual(len(self.s.calls), sweep.RUNS)
        self.assertEqual(sweep.RUNS, 10)

    def test_no_listed_area_runs_nothing(self):
        self.assertEqual(self.sweep(areas=()), sweep.STEADY)
        self.assertEqual(self.s.calls, [])
        self.assertIn("lists no area; nothing was run", self.said())

    def test_areas_that_are_not_areas_are_refused(self):
        for areas in (("T",), ("T/B/flips",), (3,)):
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
            if len(self.s.calls) == 3:
                raise runner.Stop(runner.FAILED, "the build daemon failed")
            return real(prefix, pinned)
        self.s.calls.clear()
        with self.assertRaises(runner.Stop):
            sweep.sweep(self.s.root, frozenset(["T/B", "T/C"]), fails_in_run_2, self.s.sealed, runs=3, say=self.lines.append)
        self.assertIn("the sweep did not finish: 1 of 3 runs of T/B, T/C were judged when it stopped (Stop)", self.s.account())

    def test_a_problem_the_judge_finds_stops_the_sweep_without_naming_a_holdout_probe(self):
        problem = judge.Report()
        problem.problems.append("a result of %s cannot be read" % HELD)
        with unittest.mock.patch.object(judge, "run", lambda *a, **k: problem):
            with self.assertRaises(sweep.SweepError) as raised:
                self.sweep(runs=2)
        self.assertNotIn(SECRET, "\n".join(raised.exception.args[0]) + self.said())
        self.assertIn(SECRET, self.s.account())
        self.assertIn("did not finish: 0 of 2 runs", self.s.account())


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
            status, out, err = self.main("--runs", "3", "--timeout", "7")
        self.assertEqual(status, 1, out + err)
        self.assertIn("SEED-SENSITIVE T/B/flips: 2 PASS, 1 FAIL", out)
        self.assertEqual(self.made, [(self.s.root, frozenset(["T/B", "T/C"]), 7.0)])
        self.assertEqual(self.s.calls, [("T/B", False), ("T/C", False)] * 3)
        self.assertEqual(set(seen), {None})

    def test_the_command_exits_0_when_nothing_changes(self):
        status, out, err = self.main("--runs", "2")
        self.assertEqual(status, 0, out + err)
        self.assertEqual(self.made[0][2], runner.DEFAULT_TIMEOUT)
        self.assertEqual(len(self.s.calls), 4)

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
        for args in (("--runs", "1"), ("--runs", "51"), ("--runs", "x"), ("--timeout", "nan"), ("--timeout", "inf"),
                     ("--timeout", "0"), ("--timeout", "601"), ("--filter", "T/B"), ("--holdout",)):
            with self.subTest(args=args):
                done = subprocess.run([sys.executable, "-B", SEED_SWEEP] + list(args), capture_output=True, text=True, timeout=60)
                self.assertEqual(done.returncode, 2, done.stderr)
                self.assertNotIn("Traceback", done.stderr)


class NotAGate(unittest.TestCase):
    def test_neither_make_check_nor_the_merge_queue_runs_the_sweep(self):
        for parts in (("Makefile",), ("harness", "merge-request")):
            with self.subTest(path="/".join(parts)):
                with open(os.path.join(ROOT, *parts)) as f:
                    self.assertNotIn("seed-sweep", f.read())

if __name__ == "__main__":
    unittest.main()
