# SPDX-License-Identifier: Apache-2.0
"""Tests of a run for the modules a change reaches (README.md, "Modules"): `Runner.run(modules=)`
and `tools/conform --modules`, against the stand-ins of test_runner.py and the real judge.

What must hold: the ratchet with --modules runs every probe of every module, holds every listed
probe to passing, and makes the verification of the judges, which decides it: only the judges'
own tests are left out, and never without --modules. For the gate the probes of the modules
named are run and judged as in a full run, and a listed probe of another module is left alone
unless the build left it out, and then it closes the gate. A recording run keeps the other
modules' lines of the lists of passing probes.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import sys
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, "tools", "comparator"))
import judge  # noqa: E402
import runner  # noqa: E402
from test_runner import HELD, SECRET, RunnerCase  # noqa: E402

PUBLIC_LIST = "conformance/PASSING.txt"
HELD_LIST = "conformance/goldens/_%s/PASSING.txt" % HELD
BOTH = (runner.PUBLIC, runner.HOLDOUT)


def ran(tree):
    """The probes of the tree that the host was launched for since the launches were last cleared."""
    return sorted(line.split(" ")[1] for launch in tree.launches() for line in launch["plan"]
                  if line.startswith("probe ") and "SelfTest" not in line)


def staged(tree):
    """The probe sources the last build was asked for, by their staged paths."""
    return sorted(path for path in tree.gateway_calls()[-1]
                  if path.startswith(("probes/probe_", "conformance/%s/held_" % HELD)) and "SelfTest" not in path)


class Modules(RunnerCase):
    def setUp(self):
        super().setUp()
        for identifier in ("Mod/Area/one", "Mod/Other/two", "Else/Area/three", "Modular/Area/four"):
            self.tree.probe(identifier)
        self.tree.probe("Else/Area/" + SECRET, held=True)
        self.tree.probe("Mod/Area/" + SECRET, held=True)

    def forget_launches(self):
        if os.path.exists(self.tree.path("host.launches")):
            os.unlink(self.tree.path("host.launches"))

    def test_only_the_probes_of_the_modules_named_are_run(self):
        for modules, kinds, expected in (
                (["Mod"], (runner.PUBLIC,), ["Mod/Area/one", "Mod/Other/two"]),
                (["Mod"], BOTH, sorted(["Mod/Area/" + SECRET, "Mod/Area/one", "Mod/Other/two"])),
                (("Else", "Mod"), (runner.PUBLIC,), ["Else/Area/three", "Mod/Area/one", "Mod/Other/two"]),
                ({"Modular"}, BOTH, ["Modular/Area/four"]),
                (["Nothing"], BOTH, []),
                ([], BOTH, [])):
            with self.subTest(modules=modules, kinds=kinds):
                self.forget_launches()
                session = self.tree.run(modules=modules, kinds=kinds)
                self.assertEqual(ran(self.tree), expected)
                self.assertEqual(session.left_out, frozenset())
        # Without modules every probe of the kinds is run, as before.
        self.forget_launches()
        self.tree.run(kinds=BOTH)
        self.assertEqual(len(ran(self.tree)), 6)

    def test_every_probe_is_built_whichever_modules_are_named(self):
        self.tree.run(kinds=BOTH)
        everything = staged(self.tree)
        self.assertEqual(len(everything), 6)
        self.tree.run(modules=["Mod"], kinds=BOTH)
        self.assertEqual(staged(self.tree), everything)
        self.tree.run(modules=["Nothing"], kinds=BOTH)
        self.assertEqual(staged(self.tree), everything)

    def test_the_results_of_the_other_modules_stay_as_they_were(self):
        self.tree.run(kinds=BOTH)
        marked = self.tree.path(".build", "conform", "conformance", HELD, "results", "Else", "Area", "three.json")
        with open(marked, "w") as f:
            f.write("earlier")
        os.unlink(self.tree.path(".build", "conform", "conformance", HELD, "results", "Mod", "Area", "one.json"))
        self.tree.run(modules=["Mod"], kinds=BOTH)
        with open(marked) as f:
            self.assertEqual(f.read(), "earlier")
        self.assertEqual(self.tree.document("Mod/Area/one")["probe"], "Mod/Area/one")

    def test_a_probe_of_another_module_that_the_build_leaves_out_gets_its_document(self):
        # The probes are one Swift module: what Else's probe needs is declared in Mod's.
        self.tree.probe("Mod/Area/one", extra="// PROVIDES_IT")
        self.tree.probe("Else/Area/three", extra="// NEEDS_DECLARATION")
        session = self.tree.run(kinds=BOTH)
        self.assertEqual(session.left_out, frozenset())
        self.assertNotIn("status", self.tree.document("Else/Area/three"))
        self.tree.probe("Mod/Area/one")
        self.forget_launches()
        session = self.tree.run(modules=["Mod"], kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Else/Area/three"]))
        document = self.tree.document("Else/Area/three")
        self.assertEqual((document["status"], document["probe"]), ("build_error", "Else/Area/three"))
        self.assertIn("cannot find 'missingAPI' in scope", document["detail"])
        self.assertEqual(self.tree.result("Else/Area/three"), self.tree.result("Else/Area/three", public=True))
        # It was not run, and the probes of Mod were.
        self.assertEqual(ran(self.tree), sorted(["Mod/Area/" + SECRET, "Mod/Area/one", "Mod/Other/two"]))
        # A full run says the same of it.
        self.tree.run(kinds=BOTH)
        self.assertEqual(self.tree.document("Else/Area/three")["status"], "build_error")

    def test_a_holdout_probe_of_another_module_that_is_left_out_is_written_only_where_it_is_sealed(self):
        self.tree.probe("Else/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        errors = io.StringIO()
        with contextlib.redirect_stderr(errors):
            session = self.tree.run(modules=["Mod"], kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Else/Area/" + SECRET]))
        self.assertEqual(self.tree.document("Else/Area/" + SECRET, held=True)["status"], "build_error")
        self.assertNotIn(SECRET, errors.getvalue())
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Else", "Area", SECRET + ".json")))
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "_holdout")))
        # A run that builds no holdout probe says nothing of one.
        session = self.tree.run(modules=["Mod"])
        self.assertEqual(session.left_out, frozenset())

    def test_a_probe_of_a_module_named_that_does_not_compile_is_left_out_as_in_a_full_run(self):
        self.tree.probe("Mod/Area/one", extra="// DOES_NOT_COMPILE")
        session = self.tree.run(modules=["Mod"])
        self.assertEqual(session.left_out, frozenset(["Mod/Area/one"]))
        self.assertEqual(self.tree.document("Mod/Area/one")["status"], "build_error")
        self.assertNotIn("status", self.tree.document("Mod/Other/two"))

    def test_modules_that_are_no_names_are_refused_before_anything_is_touched(self):
        for modules in ("Mod", b"Mod", ["Mod/Area"], ["Mod", ""], ["mod ule"], [3], ["Mod\n"], ["_Mod"], ["Mod,Else"]):
            with self.subTest(modules=modules):
                message = self.tree.stop(self, runner.UNUSABLE, modules=modules)
                self.assertEqual(message, "the modules to run are named by the first component of a probe's id")
        self.assertFalse(os.path.exists(self.tree.path(".build")))
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))


class Proxy:
    """The module `runner` with a Runner that builds through the tree's stand-ins."""

    def __init__(self, tree, calls):
        self._tree, self._calls = tree, calls

    def __getattr__(self, name):
        return getattr(runner, name)

    def Runner(self, root):
        tree, calls = self._tree, self._calls
        made = tree.new_runner()
        real = made.run

        def run(**options):
            calls.append(("run", options))
            return real(**options)

        made.run = run
        return made


class CommandCase(RunnerCase):
    """The real tools/conform and the real judge on a tree whose probes the stand-ins build and run."""

    def setUp(self):
        super().setUp()
        self.calls = []
        self.verification_holds = True
        for identifier in ("Mod/Area/one", "Mod/Area/two", "Else/Area/three"):
            self.tree.probe(identifier)
            self.tree.golden(identifier)
        for identifier in ("Mod/Area/" + SECRET, "Else/Area/" + SECRET):
            self.tree.probe(identifier, held=True)
            self.tree.golden(identifier, held=True)

    def conform(self, *arguments):
        """(exit status, standard output, standard error) of tools/conform on the tree."""
        loader = importlib.machinery.SourceFileLoader("conform_for_modules", os.path.join(REPO, "tools", "conform"))
        command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_modules", loader))
        loader.exec_module(command)
        command.HERE = self.tree.path("tools")
        command.runner = Proxy(self.tree, self.calls)
        command.selftest = lambda: self.calls.append(("selftest",)) or 0

        def verifying(*positional, **options):
            # The verification itself is tested where it lives; here only whether it is asked
            # for, on which results, and whether what it finds decides.
            self.calls.append(("verify", positional, options))
            holds = self.verification_holds
            return unittest.mock.Mock(ok=lambda: holds, lines=lambda: ["VERIFY stand-in"], as_json=lambda: {"ok": holds})

        env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_")}
        env.update(HOME=self.tree.root, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_CEILING_DIRECTORIES=os.path.dirname(self.tree.root))
        out, errors, old = io.StringIO(), io.StringIO(), sys.argv
        sys.argv = ["conform"] + list(arguments)
        try:
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(errors), unittest.mock.patch.dict(os.environ, env, clear=True), \
                    unittest.mock.patch.object(command.verify, "run", verifying):
                try:
                    status = command.main()
                except SystemExit as exit:
                    status = exit.code
        finally:
            sys.argv = old
        return status, out.getvalue(), errors.getvalue()

    def record(self):
        """The lists of passing probes as a recording run over everything writes them."""
        status, out, errors = self.conform("--record", "--" + HELD)
        self.assertEqual(status, 0, out + errors)
        self.assertEqual(self.listed(), ["Else/Area/three", "Mod/Area/one", "Mod/Area/two"])
        self.assertEqual(self.listed(HELD_LIST), ["Else/Area/" + SECRET, "Mod/Area/" + SECRET])
        del self.calls[:]

    def listed(self, name=PUBLIC_LIST):
        with open(self.tree.path(*name.split("/"))) as f:
            return f.read().split()

    def runs(self):
        return [options for call, *rest in self.calls if call == "run" for options in rest]

    def break_result(self, identifier, held=False):
        """Makes what an earlier run left for the probe a result that does not pass."""
        base = self.tree.path(".build", "conform", "conformance", HELD, "results")
        path = os.path.join(base, *((("_holdout",) if held else ()) + tuple((identifier + ".json").split("/"))))
        with open(path) as f:
            document = json.load(f)
        document["records"][0]["value"] = 2
        with open(path, "w") as f:
            f.write(json.dumps(document, indent=2, sort_keys=True) + "\n")


class Ratchet(CommandCase):
    def test_the_full_ratchet_runs_the_judges_own_tests_and_their_verification(self):
        self.record()
        status, out, errors = self.conform("--ratchet")
        self.assertEqual(status, 0, out + errors)
        self.assertEqual([call[0] for call in self.calls], ["selftest", "run", "verify"])
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0}])
        self.assertIn("conform: ratchet ok (5 probes listed)", out)

    def test_with_modules_every_probe_is_run_and_the_judges_are_verified_and_only_their_own_tests_left_out(self):
        self.record()
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        self.assertEqual([call[0] for call in self.calls], ["run", "verify"])
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0}])
        self.assertIn("conform: ratchet ok (5 probes listed)", out)
        self.assertIn("VERIFY stand-in\n", out)
        self.assertIn("conform: judged: the probes of every module and the verification of the judges; "
                      "the judges' own tests stand as the full run on main judged them\n", out)
        # The verification is made on the results of this very run, and (a) does not decide.
        (_, positional, options), = [call for call in self.calls if call[0] == "verify"]
        self.assertEqual(positional, (self.tree.root, self.tree.path(".build", "conform", "conformance", HELD, "results")))
        self.assertEqual(options, {"strict": False})

    def test_with_modules_a_verification_that_does_not_hold_fails_the_ratchet(self):
        self.record()
        self.verification_holds = False
        for arguments in (("--ratchet", "--modules", "Mod"), ("--ratchet",)):
            with self.subTest(arguments=arguments):
                status, out, errors = self.conform(*arguments)
                self.assertEqual(status, 1, out + errors)
                self.assertIn("conform: ratchet ok (5 probes listed)", out)
                status, out, errors = self.conform(*arguments, "--json")
                self.assertEqual(status, 1, out + errors)
                self.assertEqual((json.loads(out)["ok"], json.loads(out)["verification"]), (False, {"ok": False}))

    def test_a_listed_probe_of_a_module_not_named_that_still_compiles_and_fails_violates_the_ratchet(self):
        # A probe of Else may import what a change under Mod's name reaches: it is run all the same.
        self.record()
        self.tree.probe("Else/Area/three", "crash")
        self.tree.golden("Else/Area/three")
        self.tree.probe("Else/Area/" + SECRET, "trap", held=True)
        self.tree.golden("Else/Area/" + SECRET, held=True)
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Else/Area/three is listed in PASSING.txt and is now FAIL", out)
        self.assertIn("RATCHET a holdout probe of Else/Area that passed no longer passes", out)
        self.assertIn("conform: ratchet violated (5 probes listed)", out)
        self.assertNotIn(SECRET, out + errors)

    def test_a_listed_probe_of_a_module_named_that_fails_violates_the_ratchet(self):
        self.record()
        self.tree.probe("Mod/Area/two", "crash")
        with open(self.tree.path("conformance", "probes", "Mod", "Area", "two.swift")) as f:
            self.assertIn("behave: crash", f.read())
        self.tree.golden("Mod/Area/two")
        status, out, errors = self.conform("--ratchet", "--modules", "Mod,Else")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Mod/Area/two is listed in PASSING.txt and is now FAIL", out)
        self.assertIn("conform: ratchet violated (5 probes listed)", out)
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Mod/Area/two is listed in PASSING.txt and is now FAIL", out)
        # Whichever module is named, the probe is run and held to passing.
        status, out, errors = self.conform("--ratchet", "--modules", "Else")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Mod/Area/two is listed in PASSING.txt and is now FAIL", out)

    def test_a_listed_holdout_probe_of_a_module_named_that_fails_violates_it_by_its_area(self):
        self.record()
        self.tree.probe("Mod/Area/" + SECRET, "trap", held=True)
        self.tree.golden("Mod/Area/" + SECRET, held=True)
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET a holdout probe of Mod/Area that passed no longer passes", out)
        self.assertNotIn(SECRET, out + errors)

    def test_what_an_earlier_run_left_for_another_module_decides_nothing(self):
        self.record()
        self.break_result("Else/Area/three")
        self.break_result("Else/Area/" + SECRET, held=True)
        # Those results under the judge: the assertion below can fail.
        report = judge.run(self.tree.root, mode="ratchet", results_dir=self.tree.path(".build", "conform", "conformance", HELD, "results"), write=False)
        self.assertEqual(sorted(violation["id"] for violation in report.ratchet), sorted(["Else/Area/" + SECRET, "Else/Area/three"]))
        # The ratchet runs the probes of Else again, so what was left for them is replaced.
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        self.assertNotIn("RATCHET", out)
        self.assertIn("conform: ratchet ok (5 probes listed)", out)

    def test_a_listed_probe_of_another_module_that_no_longer_compiles_violates_the_ratchet(self):
        # Mod's probe declares what Else's probe uses: one Swift module holds them both.
        self.tree.probe("Mod/Area/one", extra="// PROVIDES_IT")
        self.tree.golden("Mod/Area/one")
        self.tree.probe("Else/Area/three", extra="// NEEDS_DECLARATION")
        self.tree.golden("Else/Area/three")
        self.record()
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        # The change: Mod's probe no longer declares it. Only Mod is reached by the paths.
        self.tree.probe("Mod/Area/one")
        self.tree.golden("Mod/Area/one")
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Else/Area/three is listed in PASSING.txt and is now FAIL", out)
        self.assertIn('status "build_error"', out)
        self.assertNotIn("RATCHET Mod/", out)
        self.assertIn("conform: ratchet violated (5 probes listed)", out)

    def test_a_listed_holdout_probe_of_another_module_that_no_longer_compiles_violates_it_by_its_area(self):
        self.record()
        self.tree.probe("Else/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET a holdout probe of Else/Area that passed no longer passes", out)
        self.assertNotIn(SECRET, out + errors)

    def test_a_probe_of_another_module_that_never_compiled_and_is_not_listed_violates_nothing(self):
        self.tree.probe("Else/Area/never", extra="// DOES_NOT_COMPILE")
        self.tree.golden("Else/Area/never")
        status, out, errors = self.conform("--record", "--" + HELD)
        self.assertEqual(status, 1, out + errors)
        self.assertNotIn("Else/Area/never", self.listed())
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)

    def test_a_quarantined_probe_that_is_left_out_is_excused_as_in_a_full_run(self):
        self.record()
        self.tree.probe("Else/Area/three", extra="// DOES_NOT_COMPILE")
        self.tree.write("conformance/quarantine.txt", "Else/Area/three\n")
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)

    def test_the_report_names_the_modules(self):
        self.record()
        status, out, errors = self.conform("--ratchet", "--modules", "Mod,Else", "--json")
        self.assertEqual(status, 0, out + errors)
        document = json.loads(out)
        self.assertEqual((document["modules"], document["mode"], document["ok"]), (["Else", "Mod"], "ratchet", True))
        self.assertEqual(document["verification"], {"ok": True})
        status, out, errors = self.conform("--ratchet", "--json")
        self.assertNotIn("modules", json.loads(out))
        self.assertIn("verification", json.loads(out))


    def test_the_judge_reads_whole_lists_again_once_the_run_is_judged(self):
        self.record()
        whole = judge.read_id_list
        for arguments, status in ((("--ratchet", "--modules", "Mod"), 0), (Gate.GATE + ("--modules", "Mod"), 0)):
            self.assertEqual(self.conform(*arguments)[0], status)
            self.assertIs(judge.read_id_list, whole)
        # Also when the judge stops: a list it cannot use.
        self.tree.write(PUBLIC_LIST, "Mod/Area/one\nMod/Area/one\n")
        status, out, errors = self.conform("--ratchet", "--modules", "Mod")
        self.assertEqual(status, 2, out + errors)
        self.assertIs(judge.read_id_list, whole)
        self.assertEqual(sorted(judge.read_id_list(self.tree.root, judge.PASSING_FILES[judge.HOLDOUT], secret=True)),
                         sorted(["Else/Area/" + SECRET, "Mod/Area/" + SECRET]))


class Gate(CommandCase):
    GATE = ("--gate", "--" + HELD, "--filter", "Mod/Area")

    def test_the_gate_of_an_area_of_a_module_named_opens_and_closes_as_the_full_gate_does(self):
        self.record()
        status, out, errors = self.conform(*self.GATE)
        self.assertEqual(status, 0, out + errors)
        del self.calls[:]
        status, out, errors = self.conform(*self.GATE, "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        self.assertIn("conform: gate open", out)
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0, "modules": frozenset(["Mod"])}])
        self.tree.probe("Mod/Area/two", "trap")
        self.tree.golden("Mod/Area/two")
        status, out, errors = self.conform(*self.GATE, "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE Mod/Area: 1 public and 0 holdout probes do not pass", out)
        self.assertIn("GATE the ratchet is violated in: Mod/Area", out)
        self.assertIn("conform: gate closed", out)

    def test_what_an_earlier_run_left_for_another_module_does_not_close_the_gate(self):
        self.record()
        self.break_result("Else/Area/three")
        status, out, errors = self.conform(*self.GATE, "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        self.assertIn("conform: gate open", out)

    def test_a_listed_probe_of_another_module_that_no_longer_compiles_closes_the_gate(self):
        self.record()
        self.tree.probe("Else/Area/three", extra="// DOES_NOT_COMPILE")
        status, out, errors = self.conform(*self.GATE, "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE the ratchet is violated in: Else/Area", out)
        self.assertIn("conform: gate closed", out)

    def test_the_gate_of_an_area_of_a_module_that_is_not_named_is_refused_and_nothing_is_run(self):
        self.record()
        for modules in ("Else", "Modu", "Mod2,Else"):
            with self.subTest(modules=modules):
                status, out, errors = self.conform(*self.GATE, "--modules", modules)
                self.assertEqual(status, 2, out + errors)
                self.assertIn("the gate judges an area of a module that --modules names", errors)
                self.assertNotIn("gate open", out)
        self.assertEqual(self.calls, [])


class Record(CommandCase):
    def test_a_recording_run_for_some_modules_keeps_the_lines_of_the_others(self):
        self.record()
        before = (self.listed(), self.listed(HELD_LIST))
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            status_before = json.load(f)
        self.tree.probe("Mod/Area/new")
        self.tree.golden("Mod/Area/new")
        self.tree.probe("Mod/Area/" + SECRET + "2", held=True)
        self.tree.golden("Mod/Area/" + SECRET + "2", held=True)
        # What an earlier run left for the other module is neither read nor recorded.
        self.break_result("Else/Area/three")
        status, out, errors = self.conform("--record", "--" + HELD, "--modules", "Mod")
        self.assertEqual(status, 0, out + errors)
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0, "modules": frozenset(["Mod"])}])
        self.assertEqual(self.listed(), sorted(before[0] + ["Mod/Area/new"]))
        self.assertEqual(self.listed(HELD_LIST), sorted(before[1] + ["Mod/Area/" + SECRET + "2"]))
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            status_after = json.load(f)
        self.assertEqual(status_after["modules"]["Else"], status_before["modules"]["Else"])
        self.assertEqual(status_after["modules"]["Mod"]["areas"]["Area"]["public"]["pass"], 3)
        self.assertEqual(status_after["modules"]["Mod"]["areas"]["Area"][HELD]["pass"], 2)
        self.assertIn("conform: judged: the probes of Mod; the rest stands as the full run on main judged it\n", out)

    def test_a_recording_run_for_several_modules_records_each(self):
        status, out, errors = self.conform("--record", "--" + HELD, "--modules", "Else,Mod,Absent")
        self.assertEqual(status, 0, out + errors)
        self.assertEqual(self.listed(), ["Else/Area/three", "Mod/Area/one", "Mod/Area/two"])
        self.assertEqual(self.listed(HELD_LIST), ["Else/Area/" + SECRET, "Mod/Area/" + SECRET])
        self.assertIn("conform: the module Absent has no probe; nothing of it was judged\n", errors)
        self.assertIn("conform: 5/5 PASS", out)

    def test_a_probe_of_a_module_named_that_fails_is_reported_and_not_listed(self):
        self.tree.probe("Mod/Area/two", "crash")
        self.tree.golden("Mod/Area/two")
        status, out, errors = self.conform("--record", "--" + HELD, "--modules", "Mod")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("FAIL Mod/Area/two", out)
        self.assertEqual(self.listed(), ["Mod/Area/one"])

    def test_modules_without_any_probe_judge_nothing_and_write_nothing(self):
        status, out, errors = self.conform("--record", "--" + HELD, "--modules", "Absent")
        self.assertEqual(status, 0, out + errors)
        self.assertFalse(os.path.exists(self.tree.path(*PUBLIC_LIST.split("/"))))


class Usage(CommandCase):
    def test_modules_that_are_no_names_are_refused_before_anything_is_run(self):
        for modules in ("", "Mod,", "Mod/Area", "mod ule", "*", "Mod,,Else"):
            for mode in (["--ratchet"], ["--record", "--" + HELD], list(Gate.GATE)):
                with self.subTest(modules=modules, mode=mode):
                    status, out, errors = self.conform(*mode, "--modules", modules)
                    self.assertEqual(status, 2, out + errors)
                    self.assertIn("--modules takes module names separated by commas", errors)
        self.assertEqual(self.calls, [])

    def test_a_plain_run_with_modules_takes_no_filter(self):
        status, out, errors = self.conform("--filter", "Mod/Area", "--modules", "Mod")
        self.assertEqual(status, 2, out + errors)
        self.assertIn("it takes no --filter of its own", errors)
        self.assertEqual(self.calls, [])

    def test_modules_belong_to_no_other_mode(self):
        for arguments in (["--selftest"], ["--verify-judges"], ["--discard", "Mod/Area/one"]):
            with self.subTest(arguments=arguments):
                status, out, errors = self.conform(*arguments, "--modules", "Mod")
                self.assertEqual(status, 2, out + errors)
                self.assertIn("--modules belongs to --ratchet, --gate, and a plain run", errors)
        self.assertEqual(self.calls, [])


if __name__ == "__main__":
    unittest.main()
