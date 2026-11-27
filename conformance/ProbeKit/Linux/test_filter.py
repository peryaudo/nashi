# SPDX-License-Identifier: Apache-2.0
"""Tests of a run under a filter (README.md, "Filters"): `Runner.run(prefix=)` and
`tools/conform --filter`, against the stand-ins of test_runner.py and the real judge.

What must hold: the build of a run under a filter is of the probes under it and of no other, so
the run waits for no other area; a probe outside the filter that does not compile neither fails
the run nor is taken for one that compiles by the run that builds it next, and the ratchet, which
builds every probe, still reports it; a probe under the filter that stops compiling is reported
by the first run after; what one build found is kept for the builds it holds for and never
decides for a wider one, nor, once other probes have changed, for the run that builds the probe
next; and a run without a filter, the ratchet, the verification of the judges, and the gate,
whoever asks for it, take every probe as before.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import io
import json
import os
import sys
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
from test_modules import BOTH, CommandCase, ran  # noqa: E402
from test_runner import HELD, SECRET, RunnerCase  # noqa: E402

PUBLIC_ONLY = (runner.PUBLIC,)
SEALED = "conformance/%s/" % HELD


def built(call):
    """What one build was asked for: the ids of the public probes staged, and how many holdout
    probes, whose staged names say nothing."""
    public = sorted(path.split("/")[1][len("probe_"):-len(".swift")].replace("_", "/", 2) for path in call
                    if path.startswith(("probes/probe_", "again/probe_")) and "SelfTest" not in path)
    held = len([path for path in call if path.startswith((SEALED + "held_", SEALED + "again_"))])
    return public, held


def no_session():
    """The environment of a run that belongs to no session of the merge queue."""
    return unittest.mock.patch.dict(os.environ, {name: value for name, value in os.environ.items() if name != runner.SESSION}, clear=True)


class Built(RunnerCase):
    def setUp(self):
        super().setUp()
        for identifier in ("Mod/Area/one", "Mod/Area/two", "Mod/Other/three", "Mod/AreaLonger/four", "Else/Area/five"):
            self.tree.probe(identifier)
        self.tree.probe("Mod/Area/" + SECRET, held=True)
        self.tree.probe("Else/Area/" + SECRET, held=True)
        context = no_session()
        context.start()
        self.addCleanup(context.stop)

    def builds(self):
        return len(self.tree.gateway_calls()) if os.path.exists(self.tree.path("gateway.calls")) else 0

    def run_counted(self, **options):
        """(the session, the builds the run asked for, standard error)."""
        before, errors = self.builds(), io.StringIO()
        with contextlib.redirect_stderr(errors):
            session = self.tree.run(**options)
        return session, self.tree.gateway_calls()[before:], errors.getvalue()

    def forget_launches(self):
        if os.path.exists(self.tree.path("host.launches")):
            os.unlink(self.tree.path("host.launches"))

    def status(self, identifier, held=False):
        return self.tree.document(identifier, held).get("status", "ok")

    def test_the_build_of_a_run_under_a_filter_is_of_the_probes_under_it(self):
        everything = ["Else/Area/five", "Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"]
        for prefix, kinds, public, held in (
                ("Mod/Area", PUBLIC_ONLY, ["Mod/Area/one", "Mod/Area/two"], 0),
                ("Mod/Area", BOTH, ["Mod/Area/one", "Mod/Area/two"], 1),
                ("Mod/Area/one", BOTH, ["Mod/Area/one"], 0),
                ("Mod/Area/" + SECRET, BOTH, [], 1),
                ("Mod/Area/" + SECRET, PUBLIC_ONLY, [], 0),
                ("Mod", PUBLIC_ONLY, ["Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"], 0),
                ("Else", BOTH, ["Else/Area/five"], 1),
                ("Mo", BOTH, [], 0),
                ("Nothing/Area", BOTH, [], 0),
                (None, PUBLIC_ONLY, everything, 0),
                (None, BOTH, everything, 2)):
            with self.subTest(prefix=prefix, kinds=kinds):
                self.forget_launches()
                session, calls, _ = self.run_counted(prefix=prefix, kinds=kinds)
                self.assertEqual([built(call) for call in calls], [(public, held)])
                # What was built is what was run.
                self.assertEqual(len(ran(self.tree)), len(public) + held)
                self.assertEqual([identifier for identifier in ran(self.tree) if SECRET not in identifier], public)
                self.assertEqual(session.left_out, frozenset())
                # The runner's own probes are in every build.
                self.assertEqual(len([path for path in calls[0] if "ProbeKitSelfTest" in path]), len(runner.SELF_PROBES))

    def test_with_modules_every_probe_is_built_whatever_the_filter(self):
        _, calls, _ = self.run_counted(prefix="Mod/Area", kinds=BOTH, modules=["Mod"])
        self.assertEqual([built(call) for call in calls],
                         [(["Else/Area/five", "Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"], 2)])
        self.assertEqual(ran(self.tree), sorted(["Mod/Area/" + SECRET, "Mod/Area/one", "Mod/Area/two"]))

    def test_a_probe_outside_the_filter_that_does_not_compile_fails_no_build_of_the_filter_and_is_found_by_the_full_run(self):
        self.tree.probe("Else/Area/five", extra="// DOES_NOT_COMPILE")
        session, calls, errors = self.run_counted(prefix="Mod/Area", kinds=BOTH)
        self.assertEqual([built(call) for call in calls], [(["Mod/Area/one", "Mod/Area/two"], 1)])
        self.assertEqual((session.left_out, errors), (frozenset(), ""))
        self.assertEqual([self.status("Mod/Area/one"), self.status("Mod/Area/two"), self.status("Mod/Area/" + SECRET, held=True)], ["ok"] * 3)
        # The run said nothing of the probe, neither that it compiles nor that it does not.
        with self.assertRaises(FileNotFoundError):
            self.tree.result("Else/Area/five")
        # The run of every probe, on the very tree the filtered run left its list for, finds it.
        session, calls, _ = self.run_counted(kinds=BOTH)
        self.assertEqual(len(calls), 2)
        self.assertIn("Else/Area/five", built(calls[0])[0])
        self.assertEqual(session.left_out, frozenset(["Else/Area/five"]))
        self.assertEqual(self.status("Else/Area/five"), "build_error")
        self.assertEqual(self.status("Mod/Area/one"), "ok")

    def test_what_the_full_run_found_outside_the_filter_survives_a_run_under_it(self):
        self.tree.probe("Else/Area/five", extra="// DOES_NOT_COMPILE")
        self.tree.probe("Else/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        session, calls, _ = self.run_counted(kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Else/Area/five", "Else/Area/" + SECRET]))
        failed = len(calls) - 1
        self.assertGreaterEqual(failed, 1)
        os.unlink(self.tree.path(".build", "conform", "conformance", HELD, "results", "Else", "Area", "five.json"))
        for kinds in (BOTH, PUBLIC_ONLY):
            session, calls, errors = self.run_counted(prefix="Mod/Area", kinds=kinds)
            self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))
        # Nothing has changed, so the full run goes by the list and has no failed build; the
        # probes are still reported as not compiling, each with what the compiler said.
        session, calls, errors = self.run_counted(kinds=BOTH)
        self.assertEqual((len(calls), errors), (1, ""))
        self.assertEqual(built(calls[0]), (["Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"], 1))
        self.assertEqual(session.left_out, frozenset(["Else/Area/five", "Else/Area/" + SECRET]))
        self.assertEqual(self.status("Else/Area/five"), "build_error")
        self.assertIn("cannot find 'missingAPI' in scope", self.tree.document("Else/Area/five")["detail"])
        self.assertEqual(self.status("Else/Area/" + SECRET, held=True), "build_error")

    def test_a_probe_under_the_filter_that_stops_compiling_is_reported_by_the_next_run(self):
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, self.status("Mod/Area/two")), (1, frozenset(), "ok"))
        self.tree.probe("Mod/Area/two", extra="// DOES_NOT_COMPILE")
        self.forget_launches()
        session, calls, errors = self.run_counted(prefix="Mod/Area")
        self.assertEqual([built(call) for call in calls], [(["Mod/Area/one", "Mod/Area/two"], 0), (["Mod/Area/one"], 0)])
        self.assertEqual(session.left_out, frozenset(["Mod/Area/two"]))
        self.assertIn("conform: build 1 failed; 1 of 2 probes are left out so far because they do not compile\n", errors)
        document = self.tree.document("Mod/Area/two")
        self.assertEqual((document["status"], document["probe"]), ("build_error", "Mod/Area/two"))
        self.assertEqual(document["detail"], "conformance/probes/Mod/Area/two.swift:2:5: error: cannot find 'missingAPI' in scope")
        self.assertEqual(self.tree.result("Mod/Area/two"), self.tree.result("Mod/Area/two", public=True))
        with open(self.tree.path("conformance", "probes", "Mod", "Area", "two.swift"), "rb") as f:
            self.assertEqual(document["source_sha256"], runner.sha256(f.read()))
        self.assertEqual(ran(self.tree), ["Mod/Area/one"])
        self.assertEqual(self.status("Mod/Area/one"), "ok")
        self.assertEqual(self.tree.judged()["Mod/Area/two"][0], "NO_GOLDEN")
        self.tree.golden("Mod/Area/two")
        self.assertNotEqual(self.tree.judged()["Mod/Area/two"][0], "PASS")

    def test_a_holdout_probe_under_the_filter_that_stops_compiling_is_reported_where_it_is_sealed(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        session, calls, errors = self.run_counted(prefix="Mod/Area", kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Mod/Area/" + SECRET]))
        self.assertEqual(self.status("Mod/Area/" + SECRET, held=True), "build_error")
        self.assertNotIn(SECRET, errors)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "results", "Mod", "Area", SECRET + ".json")))
        # A run that builds no holdout probe says nothing of it and has no failed build for it.
        session, calls, errors = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))

    def test_a_probe_known_not_to_compile_costs_a_run_under_the_filter_no_failed_build(self):
        self.tree.probe("Mod/Area/two", extra="// DOES_NOT_COMPILE")
        self.tree.probe("Mod/Other/three", extra="// DOES_NOT_COMPILE")
        # Found by the run of every probe: the runs under a filter go by it.
        session, calls, _ = self.run_counted()
        self.assertEqual(session.left_out, frozenset(["Mod/Area/two", "Mod/Other/three"]))
        for prefix, left in (("Mod/Area", ["Mod/Area/two"]), ("Mod", ["Mod/Area/two", "Mod/Other/three"]), ("Mod/Area/two", ["Mod/Area/two"]),
                             ("Mod/Area", ["Mod/Area/two"])):
            with self.subTest(prefix=prefix):
                session, calls, errors = self.run_counted(prefix=prefix)
                self.assertEqual((len(calls), errors), (1, ""))
                self.assertNotIn("Mod/Area/two", built(calls[0])[0])
                self.assertEqual(session.left_out, frozenset(left))
                self.assertEqual(self.status("Mod/Area/two"), "build_error")
                self.assertIn("cannot find 'missingAPI' in scope", self.tree.document("Mod/Area/two")["detail"])

    def test_what_a_run_under_a_filter_found_is_kept_for_the_next_run_under_it(self):
        self.tree.probe("Mod/Area/two", extra="// DOES_NOT_COMPILE")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out), (2, frozenset(["Mod/Area/two"])))
        # The same filter, and a narrower one: no failed build.
        for prefix in ("Mod/Area", "Mod/Area/two"):
            session, calls, errors = self.run_counted(prefix=prefix)
            self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(["Mod/Area/two"]), ""))
        # A run under another filter in between changes nothing of that.
        self.run_counted(prefix="Else")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out), (1, frozenset(["Mod/Area/two"])))
        # Another probe was edited: the first build stages it again, and one failed build settles it.
        self.tree.probe("Else/Area/five", extra="// edited")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out), (2, frozenset(["Mod/Area/two"])))
        self.assertIn("Mod/Area/two", built(calls[0])[0])
        # The package changed, which may let it compile: it is tried again, and here it does not.
        self.tree.write("Sources/Foundation/Thing.swift", "// a source\n")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out), (2, frozenset(["Mod/Area/two"])))
        self.assertIn("Mod/Area/two", built(calls[0])[0])
        # Its own source changed, and now it compiles.
        self.tree.probe("Mod/Area/two")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, self.status("Mod/Area/two")), (1, frozenset(), "ok"))

    def test_a_change_of_the_package_that_lets_a_probe_compile_is_seen_under_the_filter(self):
        self.tree.probe("Mod/Area/two", extra="// NEEDS_API")
        session, _, _ = self.run_counted()
        self.assertEqual(session.left_out, frozenset(["Mod/Area/two"]))
        self.tree.write("Sources/Api.swift", "// the API\n")
        session, calls, errors = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))
        self.assertEqual(self.status("Mod/Area/two"), "ok")

    def test_what_a_narrower_build_found_never_decides_for_a_wider_one(self):
        # The probes are one Swift module. A probe that compiles only with a declaration of a
        # probe outside the filter does not compile under the filter, and does in every build
        # that holds both.
        self.tree.probe("Else/Area/five", extra="// PROVIDES_IT")
        self.tree.probe("Mod/Area/two", extra="// NEEDS_DECLARATION")
        session, calls, _ = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, self.status("Mod/Area/two")), (2, frozenset(["Mod/Area/two"]), "build_error"))
        # Nothing has changed since, and still the wider builds stage it and find that it compiles.
        for options in (dict(prefix="Mod"), dict(), dict(kinds=BOTH), dict(kinds=BOTH, modules=["Mod"])):
            with self.subTest(options=options):
                session, calls, errors = self.run_counted(**options)
                self.assertIn("Mod/Area/two", built(calls[0])[0])
                if options.get("prefix") is None:
                    self.assertEqual((len(calls), session.left_out, errors, self.status("Mod/Area/two")), (1, frozenset(), "", "ok"))
                else:
                    # Under Mod the declaration is still outside.
                    self.assertEqual((session.left_out, self.status("Mod/Area/two")), (frozenset(["Mod/Area/two"]), "build_error"))
        # The narrower run is told again what it found, without a failed build.
        session, calls, errors = self.run_counted(prefix="Mod/Area")
        self.assertEqual((len(calls), session.left_out, errors, self.status("Mod/Area/two")), (1, frozenset(["Mod/Area/two"]), "", "build_error"))
        self.assertEqual(self.run_counted()[0].left_out, frozenset())

    def test_what_a_wider_build_found_by_search_is_kept_through_a_run_under_a_filter(self):
        # An error the compiler places in no probe is found by halving, which costs builds; a
        # run under a filter that does not build the probe must not make the full run search again.
        self.tree.probe("Else/Area/five", extra="// UNPLACED thing")
        session, calls, _ = self.run_counted()
        self.assertEqual(session.left_out, frozenset(["Else/Area/five"]))
        self.assertGreater(len(calls), 2)
        for prefix in ("Mod/Area", "Else"):
            self.run_counted(prefix=prefix)
        self.assertEqual(self.run_counted(prefix="Else")[0].left_out, frozenset(["Else/Area/five"]))
        session, calls, errors = self.run_counted()
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(["Else/Area/five"]), ""))
        self.assertNotIn("Else/Area/five", built(calls[0])[0])

    def test_the_list_of_a_run_under_a_filter_says_where_each_probe_was_found(self):
        self.tree.probe("Mod/Area/two", extra="// DOES_NOT_COMPILE")
        self.tree.probe("Else/Area/five", extra="// DOES_NOT_COMPILE")
        self.run_counted()
        self.tree.probe("Mod/Area/one", extra="// DOES_NOT_COMPILE")
        self.run_counted(prefix="Mod/Area")
        with open(self.tree.path(".build", "conform", "conformance", HELD, "excluded.json")) as f:
            kept = json.load(f)
        self.assertEqual(sorted(kept["probes"]), ["Else/Area/five", "Mod/Area/one", "Mod/Area/two"])
        self.assertEqual(kept["earlier"], [])
        self.assertTrue(kept["found"]["Mod/Area/one"].endswith(" under Mod/Area"))
        # What the full run found is kept as it found it, whether the filter built the probe or not.
        self.assertRegex(kept["found"]["Mod/Area/two"], r"\A[0-9a-f]{64}\Z")
        self.assertRegex(kept["found"]["Else/Area/five"], r"\A[0-9a-f]{64}\Z")
        # The run under the filter settled its own, and marked the one it kept through the change.
        self.assertEqual(kept["carried"], ["Else/Area/five"])
        # The full run tries the one found under the filter, and finds it too; the one kept
        # through the change it stages once, and the one the filtered build settled not at all.
        session, calls, _ = self.run_counted()
        self.assertEqual((len(calls), session.left_out), (2, frozenset(["Else/Area/five", "Mod/Area/one", "Mod/Area/two"])))
        self.assertEqual(built(calls[0])[0], ["Else/Area/five", "Mod/Area/one", "Mod/AreaLonger/four", "Mod/Other/three"])
        self.assertEqual(built(calls[1])[0], ["Mod/AreaLonger/four", "Mod/Other/three"])
        with open(self.tree.path(".build", "conform", "conformance", HELD, "excluded.json")) as f:
            self.assertEqual(json.load(f)["carried"], [])
        session, calls, errors = self.run_counted()
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(["Else/Area/five", "Mod/Area/one", "Mod/Area/two"]), ""))

    def test_a_probe_that_a_change_of_another_lets_compile_is_built_by_the_full_run_after_a_run_under_a_filter(self):
        # The probes are one Swift module: a change of one probe can let another compile. A run
        # under a filter that builds neither writes the list for the tree as it is now, and the
        # run that builds the probe next must still stage it.
        self.tree.probe("Mod/Other/three", extra="// NEEDS_DECLARATION")
        session, _, _ = self.run_counted()
        self.assertEqual((session.left_out, self.status("Mod/Other/three")), (frozenset(["Mod/Other/three"]), "build_error"))
        self.tree.probe("Else/Area/five", extra="// PROVIDES_IT")
        for prefix in ("Mod/Area", "Mod/AreaLonger", "Mod/Area"):
            session, calls, errors = self.run_counted(prefix=prefix)
            self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))
        session, calls, errors = self.run_counted()
        self.assertEqual(built(calls[0])[0], ["Else/Area/five", "Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"])
        self.assertEqual((len(calls), session.left_out, errors, self.status("Mod/Other/three")), (1, frozenset(), "", "ok"))
        with open(self.tree.path(".build", "conform", "conformance", HELD, "excluded.json")) as f:
            kept = json.load(f)
        self.assertEqual((kept["probes"], kept["carried"]), ({}, []))

    def test_a_probe_kept_through_a_change_that_still_does_not_compile_costs_the_full_run_one_failed_build(self):
        self.tree.probe("Mod/Other/three", extra="// DOES_NOT_COMPILE")
        self.tree.probe("Else/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        session, _, _ = self.run_counted(kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Mod/Other/three", "Else/Area/" + SECRET]))
        self.tree.probe("Mod/Area/one", extra="// edited")
        session, calls, errors = self.run_counted(prefix="Mod/Area", kinds=BOTH)
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))
        # Another run under a filter, on the tree as the first left it, keeps the marks.
        self.run_counted(prefix="Else/Area")
        with open(self.tree.path(".build", "conform", "conformance", HELD, "excluded.json")) as f:
            self.assertEqual(json.load(f)["carried"], sorted(["Mod/Other/three", "Else/Area/" + SECRET]))
        session, calls, errors = self.run_counted(kinds=BOTH)
        self.assertEqual(len(calls), 2)
        self.assertEqual(built(calls[0]), (["Else/Area/five", "Mod/Area/one", "Mod/Area/two", "Mod/AreaLonger/four", "Mod/Other/three"], 2))
        self.assertEqual(session.left_out, frozenset(["Mod/Other/three", "Else/Area/" + SECRET]))
        self.assertEqual(self.status("Mod/Other/three"), "build_error")
        self.assertIn("cannot find 'missingAPI' in scope", self.tree.document("Mod/Other/three")["detail"])
        self.assertNotIn(SECRET, errors)
        # Settled: the next run of every probe goes by the list.
        session, calls, errors = self.run_counted(kinds=BOTH)
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(["Mod/Other/three", "Else/Area/" + SECRET]), ""))

    def test_a_run_without_the_holdout_marks_what_it_keeps_of_a_holdout_probe_through_a_change(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// NEEDS_DECLARATION")
        session, _, _ = self.run_counted(kinds=BOTH)
        self.assertEqual(session.left_out, frozenset(["Mod/Area/" + SECRET]))
        self.tree.probe("Else/Area/five", extra="// PROVIDES_IT")
        session, calls, errors = self.run_counted()
        self.assertEqual((len(calls), session.left_out, errors), (1, frozenset(), ""))
        session, calls, errors = self.run_counted(kinds=BOTH)
        self.assertEqual((len(calls), session.left_out, errors, self.status("Mod/Area/" + SECRET, held=True)), (1, frozenset(), "", "ok"))

    def test_a_filter_that_matches_no_probe_builds_and_runs_none_of_the_tree(self):
        session, calls, errors = self.run_counted(prefix="Mod/Area/missing", kinds=BOTH)
        self.assertEqual(([built(call) for call in calls], session.left_out, errors), ([([], 0)], frozenset(), ""))
        self.assertEqual(ran(self.tree), [])


class Filtered(CommandCase):
    """tools/conform under a filter, with the lists of passing probes of a tree in which every
    probe passed."""

    GATE = ("--gate", "--" + HELD, "--filter", "Mod/Area")

    def setUp(self):
        super().setUp()
        context = no_session()
        context.start()
        self.addCleanup(context.stop)
        self.record()

    def last_build(self):
        return built(self.tree.gateway_calls()[-1])

    def in_session(self, *arguments):
        with unittest.mock.patch.dict(os.environ, {runner.SESSION: "0123456789abcdef"}):
            return self.conform(*arguments)

    def test_a_plain_run_under_a_filter_builds_and_runs_the_probes_under_it(self):
        for arguments, kinds, expected in (
                (("--filter", "Mod/Area"), PUBLIC_ONLY, (["Mod/Area/one", "Mod/Area/two"], 0)),
                (("--filter", "Mod/Area/", "--no-write"), PUBLIC_ONLY, (["Mod/Area/one", "Mod/Area/two"], 0)),
                (("--filter", "Mod/Area", "--" + HELD), BOTH, (["Mod/Area/one", "Mod/Area/two"], 1)),
                (("--filter", "Else", "--" + HELD, "--json"), BOTH, (["Else/Area/three"], 1)),
                (("--filter", "Mod/Area/two"), PUBLIC_ONLY, (["Mod/Area/two"], 0))):
            with self.subTest(arguments=arguments):
                del self.calls[:]
                status, out, errors = self.conform(*arguments)
                self.assertEqual(status, 0, out + errors)
                self.assertEqual(self.runs(), [{"prefix": arguments[1].rstrip("/"), "kinds": kinds, "timeout": 10.0}])
                self.assertEqual(self.last_build(), expected)

    def test_the_runs_of_every_probe_still_build_every_probe(self):
        everything = (["Else/Area/three", "Mod/Area/one", "Mod/Area/two"], 2)
        for arguments, kinds, expected in (
                ((), PUBLIC_ONLY, (everything[0], 0)),
                (("--" + HELD,), BOTH, everything),
                (("--ratchet",), BOTH, everything),
                (("--verify-judges",), BOTH, everything),
                (("--ratchet", "--modules", "Mod"), BOTH, everything),
                (("--record", "--" + HELD, "--modules", "Mod"), BOTH, everything),
                (self.GATE + ("--modules", "Mod"), BOTH, everything)):
            with self.subTest(arguments=arguments):
                del self.calls[:]
                status, out, errors = self.conform(*arguments)
                self.assertEqual(status, 0, out + errors)
                (options,) = self.runs()
                self.assertEqual((options["prefix"], options["kinds"]), (None, kinds))
                self.assertEqual(self.last_build(), expected)

    def test_a_probe_outside_the_filter_that_no_longer_compiles_is_not_the_filter_s_and_violates_the_ratchet(self):
        self.tree.probe("Else/Area/three", extra="// DOES_NOT_COMPILE")
        self.tree.golden("Else/Area/three")
        self.tree.probe("Else/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        self.tree.golden("Else/Area/" + SECRET, held=True)
        for arguments in (("--filter", "Mod/Area"), ("--filter", "Mod/Area", "--" + HELD), ("--filter", "Mod", "--" + HELD, "--no-write")):
            with self.subTest(arguments=arguments):
                before = len(self.tree.gateway_calls())
                status, out, errors = self.conform(*arguments)
                self.assertEqual(status, 0, out + errors)
                self.assertEqual(len(self.tree.gateway_calls()), before + 1)
                self.assertNotIn("Else", out + errors)
        # The gate is no run under a filter: outside every session too it holds every listed
        # probe to passing (PROMPT_AMENDMENTS item 14), after those runs and what they kept.
        del self.calls[:]
        status, out, errors = self.conform(*self.GATE)
        self.assertEqual(status, 1, out + errors)
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0}])
        self.assertIn("GATE the ratchet is violated in: Else/Area", out)
        self.assertIn("conform: gate closed", out)
        self.assertNotIn("conform: gate open", out)
        # So is the ratchet of `make check`.
        del self.calls[:]
        status, out, errors = self.conform("--ratchet")
        self.assertEqual(status, 1, out + errors)
        self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0}])
        self.assertIn("RATCHET Else/Area/three is listed in PASSING.txt and is now FAIL", out)
        self.assertIn("RATCHET a holdout probe of Else/Area that passed no longer passes", out)
        self.assertIn("conform: ratchet violated (5 probes listed)", out)
        self.assertNotIn(SECRET, out + errors)
        # So is it with the modules of a change, and so says the gate of the merge queue, in
        # its session and with its modules, and a plain run of every probe.
        for arguments, said in ((("--ratchet", "--modules", "Mod"), "RATCHET Else/Area/three is listed in PASSING.txt and is now FAIL"),
                                (self.GATE + ("--modules", "Mod"), "GATE the ratchet is violated in: Else/Area"),
                                (("--no-write",), "FAIL Else/Area/three")):
            with self.subTest(arguments=arguments):
                status, out, errors = self.conform(*arguments)
                self.assertEqual(status, 1, out + errors)
                self.assertIn(said, out)
        status, out, errors = self.in_session(*self.GATE)
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE the ratchet is violated in: Else/Area", out)
        self.assertIn("conform: gate closed", out)

    def test_a_probe_under_the_filter_that_newly_fails_to_compile_is_reported(self):
        self.tree.probe("Mod/Area/two", extra="// DOES_NOT_COMPILE")
        self.tree.golden("Mod/Area/two")
        status, out, errors = self.conform("--filter", "Mod/Area", "--no-write")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("FAIL Mod/Area/two\n", out)
        self.assertIn("cannot find 'missingAPI' in scope", out)
        self.assertIn("RATCHET Mod/Area/two is listed in PASSING.txt and is now FAIL", out)
        self.assertIn("Mod/Area: public 1/2 PASS (1 FAIL)", out)
        self.assertIn("conform: build 1 failed; 1 of 2 probes are left out so far because they do not compile", errors)
        # Told again by the next run, which has no failed build, and by the gate.
        before = len(self.tree.gateway_calls())
        status, out, errors = self.conform("--filter", "Mod/Area", "--no-write", "--json")
        self.assertEqual(status, 1, out + errors)
        self.assertEqual(len(self.tree.gateway_calls()), before + 1)
        document = json.loads(out)
        self.assertEqual([(probe["id"], probe["result"]) for probe in document["probes"]], [("Mod/Area/one", "PASS"), ("Mod/Area/two", "FAIL")])
        self.assertEqual([probe["id"] for probe in document["ratchet"]["probes"]], ["Mod/Area/two"])
        status, out, errors = self.conform(*self.GATE)
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE Mod/Area: 1 public and 0 holdout probes do not pass", out)
        self.assertIn("GATE the ratchet is violated in: Mod/Area", out)
        self.assertIn("conform: gate closed", out)

    def test_a_holdout_probe_under_the_filter_that_newly_fails_to_compile_closes_the_gate_by_its_area(self):
        self.tree.probe("Mod/Area/" + SECRET, held=True, extra="// DOES_NOT_COMPILE")
        self.tree.golden("Mod/Area/" + SECRET, held=True)
        status, out, errors = self.conform(*self.GATE)
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE Mod/Area: 0 public and 1 holdout probes do not pass", out)
        self.assertIn("RATCHET a holdout probe of Mod/Area that passed no longer passes", out)
        self.assertNotIn(SECRET, out + errors)
        # A run without the holdout neither builds it nor reports it.
        status, out, errors = self.conform("--filter", "Mod/Area", "--no-write")
        self.assertEqual(status, 0, out + errors)

    def test_the_gate_takes_every_probe_and_every_listed_probe_whoever_asks_for_it(self):
        # The gate exits 0 only if the ratchet holds (PROMPT_AMENDMENTS item 14), and the
        # ratchet is over every listed probe: its filter names the area it judges and narrows
        # neither the build nor the lists, in the session of the merge queue and outside it.
        for conform in (self.conform, self.in_session):
            with self.subTest(conform=conform.__name__):
                del self.calls[:]
                status, out, errors = conform(*self.GATE)
                self.assertEqual(status, 0, out + errors)
                self.assertEqual(self.runs(), [{"prefix": None, "kinds": BOTH, "timeout": 10.0}])
                self.assertEqual(self.last_build(), (["Else/Area/three", "Mod/Area/one", "Mod/Area/two"], 2))
                self.assertIn("conform: gate open\n", out)
                document = json.loads(conform("--gate", "--" + HELD, "--filter", "Mod/Area/", "--json")[1])
                self.assertEqual((document["ok"], document["ratchet"]["listed"]), (True, 5))
                self.assertNotIn("built", document)
        self.tree.probe("Else/Area/three", "crash")
        self.tree.golden("Else/Area/three")
        for conform in (self.conform, self.in_session):
            with self.subTest(conform=conform.__name__, tree="a listed probe of another area crashes"):
                status, out, errors = conform(*self.GATE)
                self.assertEqual(status, 1, out + errors)
                self.assertIn("GATE the ratchet is violated in: Else/Area", out)
                self.assertIn("conform: gate closed", out)
                self.assertNotIn("conform: gate open", out)
        status, out, errors = self.conform("--ratchet")
        self.assertEqual(status, 1, out + errors)
        self.assertIn("RATCHET Else/Area/three is listed in PASSING.txt and is now FAIL", out)

    def test_a_listed_probe_of_the_area_that_fails_closes_the_gate(self):
        self.tree.probe("Mod/Area/two", "trap")
        self.tree.golden("Mod/Area/two")
        status, out, errors = self.conform(*self.GATE)
        self.assertEqual(status, 1, out + errors)
        self.assertIn("GATE the ratchet is violated in: Mod/Area", out)
        self.assertIn("conform: gate closed", out)


if __name__ == "__main__":
    unittest.main()
