# SPDX-License-Identifier: Apache-2.0
"""Tests of the retraction of chance passes (ADR-0056 (b); tools/comparator/retract.py and
`tools/conform --retract-chance-passes`): a listed probe leaves its list only when all four
conditions hold, each condition that fails refuses with nothing written, the holdout is named on
standard output by area and count only, and the runs of the mode pin the hash seed or not as asked.
The runs are stand-ins that write result documents as a script says. Run by
`tools/conform --selftest`, and so by `make check`."""
import importlib.machinery
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402
import retract  # noqa: E402
from test_conform import CONFORM, HOLDOUT, PUBLIC, SECRET, Tree  # noqa: E402

PASS_VALUE, FAIL_VALUE = 1, 2
HELD = "M/A/" + SECRET


def git_env(root):
    env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_")}
    env.update(HOME=root, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_CEILING_DIRECTORIES=os.path.dirname(root),
               GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
    return env


class Session:
    def __init__(self, results):
        self.results = results
        self.closed = False

    def close(self):
        self.closed = True


class Retraction(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = os.path.realpath(directory.name)
        self.tree = Tree(self.root)
        self.env = git_env(self.root)
        self.patcher = unittest.mock.patch.dict(os.environ, self.env, clear=True)
        self.patcher.start()
        self.addCleanup(self.patcher.stop)
        self.tree.write(self.tree.path("DECISIONS.md"), "# Decisions\n\n## ADR-0056 — chance passes\n\n- text\n")
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "# SPDX-License-Identifier: Apache-2.0\n# areas\nT/B\n")
        self.ids = [(PUBLIC, "M/A/chance"), (PUBLIC, "M/A/steady"), (HOLDOUT, HELD), (PUBLIC, "N/C/fine"), (PUBLIC, "T/B/target")]
        for kind, probe_id in self.ids:
            self.tree.probe(probe_id, kind, golden=PASS_VALUE, actual=None)
        self.tree.listing(PUBLIC, ["M/A/chance", "M/A/steady", "N/C/fine", "T/B/target"])
        self.tree.listing(HOLDOUT, [HELD])
        self.git("init", "-q", "-b", "main")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "main")
        self.git("checkout", "-q", "-b", "unit")
        # What each probe records: by default every probe passes in every run.
        self.script = {}
        self.calls = []
        self.lines = []
        self.sealed = self.tree.path(".build", "conform", "conformance", "holdout")

    def git(self, *args):
        done = subprocess.run(["git", "-C", self.root] + list(args), env=self.env, capture_output=True, text=True)
        self.assertEqual(done.returncode, 0, done.stderr)
        return done.stdout

    def run_stand_in(self, prefix, pinned):
        """Writes a result of every probe under the filter, as the script says for this run."""
        self.calls.append((prefix, pinned))
        results = os.path.join(self.root, "results-%d" % len(self.calls))
        for kind, probe_id in self.ids:
            if not os.path.exists(self.tree.source(probe_id, kind)) or not judge.matches(probe_id, prefix):
                continue
            behave = self.script.get(probe_id, lambda pinned, number: PASS_VALUE)
            value = behave(pinned, sum(1 for _, one in self.calls if one == pinned))
            fields = {"status": "trap", "trap": "X.y()", "records": []} if value == "trap" else {"status": "ok", "records": [{"key": "v", "kind": "value", "value": value}]}
            self.tree.document(os.path.join(results, *judge.RESULT_DIRS[kind], probe_id + ".json"), probe_id, kind, **fields)
        os.makedirs(results, exist_ok=True)
        return Session(results)

    def retract(self, **options):
        before = self.tree.files()
        status = retract.retract(self.root, 56, self.run_stand_in, self.sealed, say=self.lines.append, **options)
        return status, before

    def account(self):
        with open(os.path.join(self.sealed, retract.ACCOUNT)) as f:
            return f.read()

    def chance(self, probe_id):
        """Fails under the pin in every run; passes in every other run of a random seed."""
        self.script[probe_id] = lambda pinned, number: FAIL_VALUE if pinned or number % 2 else PASS_VALUE

    def assertNothingWritten(self, status, before):
        self.assertEqual(status, retract.REFUSED, self.lines)
        after = self.tree.files()
        for path in set(before) | set(after):
            if path.startswith(("conformance/", "DECISIONS.md")):
                self.assertEqual(after.get(path), before.get(path), path)
        self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))
        self.assertNotIn(SECRET, "\n".join(self.lines))

    def test_chance_passes_of_both_sets_are_retracted_and_the_holdout_is_shown_by_area_and_count(self):
        self.chance("M/A/chance")
        self.chance(HELD)
        status, _ = self.retract()
        self.assertEqual(status, retract.DONE, self.lines)
        self.assertEqual(self.tree.listed(PUBLIC), ["M/A/steady", "N/C/fine", "T/B/target"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])
        self.assertIn("RETRACTED M/A/chance", self.lines)
        self.assertIn("RETRACTED 1 holdout probe of M/A", self.lines)
        self.assertNotIn(SECRET, "\n".join(self.lines))
        self.assertIn(SECRET, self.account())
        # STATUS.json holds the counts of the area's last pinned run, and of no other area.
        areas = self.tree.status()["modules"]
        self.assertEqual(list(areas), ["M"])
        counts = areas["M"]["areas"]["A"]
        self.assertEqual((counts[PUBLIC]["pass"], counts[PUBLIC]["fail"], counts[HOLDOUT]["pass"], counts[HOLDOUT]["fail"]), (1, 1, 0, 1))
        # One pinned run of everything, two more of the area, then runs of a random seed until both outcomes were seen.
        self.assertEqual(self.calls, [(None, True), ("M/A", True), ("M/A", True), ("M/A", False), ("M/A", False)])

    def test_nothing_is_retracted_when_every_listed_probe_passes_under_the_pin(self):
        status, before = self.retract()
        self.assertEqual(status, retract.DONE)
        conformance = lambda files: {k: v for k, v in files.items() if k.startswith("conformance/")}
        self.assertEqual(conformance(self.tree.files()), conformance(before))
        self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))
        self.assertEqual(self.calls, [(None, True)])

    def test_condition_1_a_probe_of_an_area_built_for_the_target_is_never_retracted(self):
        self.chance("T/B/target")
        status, before = self.retract()
        self.assertNothingWritten(status, before)
        self.assertIn("T/B/target is of an area that conformance/TARGET_AREAS.txt lists", "\n".join(self.lines))
        # The line of main counts too, even when the tree has dropped it.
        self.lines.clear()
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "# SPDX-License-Identifier: Apache-2.0\n")
        status, before = self.retract()
        self.assertNothingWritten(status, before)
        self.assertIn("(condition 1)", "\n".join(self.lines))

    def test_condition_2_a_unit_that_changes_what_the_probes_see_or_the_record_retracts_nothing(self):
        closed = (("Sources/Foundation/X.swift", "Sources/"), ("conformance/probes/M/A/added.swift", "conformance/probes/"),
                  ("conformance/holdout/M/A/added.swift", "conformance/holdout/"), ("conformance/goldens/M/A/chance.json", "conformance/goldens/"),
                  ("conformance/quarantine.txt", "conformance/quarantine.txt"), ("toolchain/PINS.json", "toolchain/"))
        for committed in (False, True):
            for path, place in closed:
                with self.subTest(path=path, committed=committed):
                    self.calls.clear()
                    self.lines.clear()
                    full = self.tree.path(*path.split("/"))
                    existed = os.path.exists(full)
                    old = open(full).read() if existed else None
                    # A change that keeps the file readable, so that the runs judge the tree as before.
                    change = "# changed\n" if path.endswith(".txt") else "\n" if path.endswith(".json") else "// changed\n"
                    self.tree.write(full, (old or "") + change)
                    if committed:
                        self.git("add", "--", path)
                        self.git("commit", "-q", "-m", "unit")
                    # With every listed probe passing under the pin there is nothing to refuse.
                    self.script.clear()
                    status, before = self.retract()
                    self.assertEqual(status, retract.DONE, self.lines)
                    self.assertEqual(self.calls, [(None, True)])
                    self.assertNotIn("condition 2", "\n".join(self.lines))
                    self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))
                    # A listed probe that does not pass is refused by name, after the one pinned run.
                    self.calls.clear()
                    self.lines.clear()
                    self.chance("M/A/chance")
                    self.chance(HELD)
                    status, before = self.retract()
                    self.assertNothingWritten(status, before)
                    self.assertEqual(self.calls, [(None, True)])
                    said = "\n".join(self.lines)
                    self.assertIn("M/A/chance does not pass under the pinned hash seed, and the unit changes %s" % place, said)
                    self.assertIn("a holdout probe of M/A does not pass under the pinned hash seed", said)
                    self.assertIn("(condition 2)", self.account())
                    self.assertIn(SECRET, self.account())
                    self.assertEqual(self.tree.listed(PUBLIC), ["M/A/chance", "M/A/steady", "N/C/fine", "T/B/target"])
                    self.assertEqual(self.tree.listed(HOLDOUT), [HELD])
                    if committed:
                        self.git("revert", "--no-edit", "HEAD")
                    elif existed:
                        self.tree.write(full, old)
                    else:
                        os.unlink(full)
        # Any other path of the unit is no reason to refuse.
        self.tree.write(self.tree.path("tools", "x"), "x\n")
        self.calls.clear()
        self.assertEqual(self.retract()[0], retract.DONE)

    def test_condition_3_a_probe_whose_pinned_runs_differ_is_refused(self):
        for name, behave in (("PASS in a later pinned run", lambda pinned, number: FAIL_VALUE if not pinned or number == 1 else PASS_VALUE),
                             ("FAIL then TRAP", lambda pinned, number: "trap" if pinned and number == 3 else FAIL_VALUE if pinned or number % 2 else PASS_VALUE)):
            with self.subTest(name=name):
                self.calls.clear()
                self.lines.clear()
                self.script["M/A/chance"] = behave
                status, before = self.retract()
                self.assertNothingWritten(status, before)
                self.assertIn("M/A/chance differs between the pinned runs", "\n".join(self.lines))
                self.assertNotIn(("M/A", False), self.calls)

    def test_condition_4_a_probe_that_never_passes_under_a_random_seed_is_refused_after_the_runs_allowed(self):
        self.script["M/A/chance"] = lambda pinned, number: FAIL_VALUE
        status, before = self.retract()
        self.assertNothingWritten(status, before)
        self.assertIn("M/A/chance was never PASS in 30 runs of its area under a random seed", "\n".join(self.lines))
        self.assertEqual(self.calls.count(("M/A", False)), retract.MAX_UNPINNED)

    def test_condition_4_a_probe_that_always_passes_under_a_random_seed_is_refused(self):
        self.script["M/A/chance"] = lambda pinned, number: FAIL_VALUE if pinned else PASS_VALUE
        status, before = self.retract(unpinned_runs=4)
        self.assertNothingWritten(status, before)
        self.assertIn("M/A/chance was always PASS in 4 runs", "\n".join(self.lines))

    def test_one_probe_that_is_refused_keeps_every_other_on_its_list(self):
        self.chance(HELD)
        self.script["N/C/fine"] = lambda pinned, number: FAIL_VALUE
        status, before = self.retract(unpinned_runs=3)
        self.assertNothingWritten(status, before)
        self.assertIn("N/C/fine was never PASS", "\n".join(self.lines))
        self.assertEqual(self.tree.listed(HOLDOUT), [HELD])

    def test_a_refused_holdout_probe_is_named_only_by_its_area_and_in_full_in_the_sealed_account(self):
        self.script[HELD] = lambda pinned, number: FAIL_VALUE
        status, before = self.retract(unpinned_runs=2)
        self.assertNothingWritten(status, before)
        self.assertIn("conform: nothing is retracted: a holdout probe of M/A was never PASS in 2 runs", "\n".join(self.lines))
        self.assertIn(SECRET, self.account())
        self.assertIn("conformance/holdout/" + retract.ACCOUNT, "\n".join(self.lines))

    def test_a_failed_public_comparison_of_a_pending_move_is_sealed(self):
        os.remove(self.tree.source(HELD, HOLDOUT))
        self.tree.probe(HELD, PUBLIC, golden=PASS_VALUE, actual=None)
        self.ids = [(PUBLIC if probe_id == HELD else kind, probe_id) for kind, probe_id in self.ids]
        self.tree.listing(PUBLIC, self.tree.listed() + [HELD])
        self.script[HELD] = lambda pinned, number: FAIL_VALUE
        status, before = self.retract()
        self.assertNothingWritten(status, before)
        self.assertIn("a holdout probe of M/A", "\n".join(self.lines))
        self.assertIn(SECRET, self.account())

    def test_a_listed_probe_whose_source_is_gone_is_no_chance_pass(self):
        # Gone on main, so that the unit itself changes no probe (condition 2 is not what refuses).
        self.git("checkout", "-q", "main")
        os.unlink(self.tree.source("N/C/fine"))
        os.unlink(self.tree.golden_path("N/C/fine"))
        self.git("commit", "-q", "-a", "-m", "gone")
        self.git("checkout", "-q", "unit")
        self.git("merge", "-q", "--ff-only", "main")
        status, before = self.retract()
        self.assertNothingWritten(status, before)
        self.assertIn("N/C/fine is listed and its source is gone", "\n".join(self.lines))

    def test_a_holdout_probe_that_left_its_list_during_the_runs_keeps_the_public_list_unwritten(self):
        self.chance("M/A/chance")
        self.chance(HELD)
        behave = self.script[HELD]

        def leaves_its_list(pinned, number):
            if not pinned:
                self.tree.listing(HOLDOUT, [])
            return behave(pinned, number)
        self.script[HELD] = leaves_its_list
        with self.assertRaises(judge.ConformError):
            self.retract()
        self.assertEqual(self.tree.listed(PUBLIC), ["M/A/chance", "M/A/steady", "N/C/fine", "T/B/target"])
        self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))

    def test_a_decision_that_is_not_recorded_is_refused(self):
        for number in (55, 0, 10000, "56", True):
            with self.subTest(number=number), self.assertRaises(judge.ConformError):
                retract.retract(self.root, number, self.run_stand_in, self.sealed, say=self.lines.append)
        self.assertEqual(self.calls, [])

    def test_a_tree_without_main_cannot_tell_what_the_unit_changes(self):
        with self.assertRaises(judge.ConformError):
            retract.retract(self.root, 56, self.run_stand_in, self.sealed, say=self.lines.append, base="nothing")
        self.assertEqual(self.calls, [])


def load_conform():
    loader = importlib.machinery.SourceFileLoader("conform_for_retract", CONFORM)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class Command(unittest.TestCase):
    def test_the_mode_takes_holdout_adr_and_timeout_only(self):
        for args in (("--retract-chance-passes", "--adr", "56"), ("--retract-chance-passes", "--holdout"), ("--holdout", "--adr", "56"),
                     ("--retract-chance-passes", "--holdout", "--adr", "56", "--filter", "M/A"),
                     ("--retract-chance-passes", "--holdout", "--adr", "56", "--root", "/"),
                     ("--retract-chance-passes", "--holdout", "--adr", "56", "--record"),
                     ("--retract-chance-passes", "--holdout", "--adr", "x")):
            with self.subTest(args=args):
                done = subprocess.run([sys.executable, "-B", CONFORM] + list(args), capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(done.returncode, 2, done.stderr)
                self.assertNotIn("Traceback", done.stderr)

    def test_only_chance_runs_runs_the_host_under_a_random_seed_and_this_mode_in_no_session(self):
        command = load_conform()
        made = []

        class Stand:
            def __init__(self, root, *rest, pinned_hashing=True, **options):
                made.append((type(self).__name__, rest, pinned_hashing))

            def run(self, prefix=None, **options):
                return Session(prefix)

        class Areas(Stand):
            pass

        with tempfile.TemporaryDirectory() as root, unittest.mock.patch.object(command.runner, "Runner", Stand), unittest.mock.patch.object(command, "AreaRunner", Areas), \
                unittest.mock.patch.object(command, "run_areas", lambda runners, listed, prefix, options: Session(prefix)):
            os.mkdir(os.path.join(root, "conformance"))
            for pinned in (True, False):
                command.chance_runs(root, frozenset(), 5.0)("M/A", pinned)
                command.chance_runs(root, frozenset(["T/B"]), 5.0)("M/A", pinned)
        self.assertEqual(made, [("Stand", (), True), ("Areas", (frozenset(["T/B"]), False), True), ("Areas", (frozenset(["T/B"]), True), True),
                                ("Stand", (), False), ("Areas", (frozenset(["T/B"]), False), False), ("Areas", (frozenset(["T/B"]), True), False)])
        # The mode leaves the caller's session before anything runs.
        seen = []
        with unittest.mock.patch.dict(os.environ, {command.runner.SESSION: "0" * 32}), \
                unittest.mock.patch.object(command.retract, "retract", lambda *a, **k: seen.append(os.environ.get(command.runner.SESSION)) or 0), \
                unittest.mock.patch.object(command, "read_target_areas", lambda root: frozenset()), \
                unittest.mock.patch.object(command, "check_listed", lambda root, listed: None):
            self.assertEqual(command.main(["--retract-chance-passes", "--holdout", "--adr", "56"]), 0)
        self.assertEqual(seen, [None])
        # The other modes make their runners with the pin: nothing passes the switch but chance_runs.
        with open(CONFORM) as f:
            text = f.read()
        self.assertEqual(text.count("pinned_hashing="), 3)
        self.assertEqual(text.count("pinned_hashing=pinned"), 3)


if __name__ == "__main__":
    unittest.main()
