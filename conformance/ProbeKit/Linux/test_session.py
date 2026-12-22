# SPDX-License-Identifier: Apache-2.0
"""Tests of a session of runs (README.md, "Sessions"): with NASHI_CONFORM_SESSION set, a run that
finds the results of a run of the same session on the very same tree, which ran every probe it
is to run, judges those results and builds and runs nothing; anything else is run as ever.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import io
import json
import os
import sys
import time
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
from test_runner import HELD, SECRET, RunnerCase  # noqa: E402

ONE, OTHER = "0123456789abcdef0123456789abcdef", "fedcba9876543210fedcba9876543210"
BOTH = (runner.PUBLIC, runner.HOLDOUT)
AGAIN = ("conform: this session has run these probes on this very tree (.build/conform/conformance/%s/session.json); "
         "its results are judged again, and nothing is built or run\n" % HELD)


class Sessions(RunnerCase):
    def setUp(self):
        super().setUp()
        for identifier in ("Mod/Area/one", "Mod/Area/two", "Else/Area/three"):
            self.tree.probe(identifier)
        self.tree.probe("Mod/Area/" + SECRET, held=True)
        self.tree.probe("Else/Area/broken", extra="// DOES_NOT_COMPILE")

    def run_in(self, session, **options):
        """(the session of the run, how many builds it asked for, how many launches, standard error)."""
        builds, launches = self.counts()
        errors = io.StringIO()
        environment = {} if session is None else {runner.SESSION: session}
        with unittest.mock.patch.dict(os.environ, environment), contextlib.redirect_stderr(errors):
            if session is None:
                os.environ.pop(runner.SESSION, None)
            done = self.tree.run(**options)
        after = self.counts()
        return done, after[0] - builds, after[1] - launches, errors.getvalue()

    def counts(self):
        builds = len(self.tree.gateway_calls()) if os.path.exists(self.tree.path("gateway.calls")) else 0
        launches = len(self.tree.launches()) if os.path.exists(self.tree.path("host.launches")) else 0
        return builds, launches

    def first(self, session=ONE, **options):
        done, builds, launches, errors = self.run_in(session, **dict({"kinds": BOTH}, **options))
        self.assertGreater(builds, 0)
        self.assertGreater(launches, 0)
        self.assertNotIn("judged again", errors)
        return done

    def assertRunsAgain(self, session=ONE, **options):
        done, builds, launches, errors = self.run_in(session, **dict({"kinds": BOTH}, **options))
        self.assertGreater(builds, 0, "nothing was built")
        self.assertGreater(launches, 0, "nothing was run")
        self.assertNotIn("judged again", errors)
        return done

    def assertJudgedAgain(self, session=ONE, **options):
        done, builds, launches, errors = self.run_in(session, **dict({"kinds": BOTH}, **options))
        self.assertEqual((builds, launches), (0, 0))
        self.assertTrue(errors.endswith(AGAIN), errors)
        return done

    def test_the_same_run_in_the_same_session_on_the_same_tree_is_not_made_twice(self):
        first = self.first()
        results = {name: self.tree.result(name) for name in ("Mod/Area/one", "Mod/Area/two", "Else/Area/three", "Else/Area/broken")}
        held = self.tree.result("Mod/Area/" + SECRET, held=True)
        again = self.assertJudgedAgain()
        self.assertEqual((again.results, again.left_out), (first.results, first.left_out))
        self.assertEqual(again.left_out, frozenset(["Else/Area/broken"]))
        self.assertEqual({name: self.tree.result(name) for name in results}, results)
        self.assertEqual(self.tree.result("Mod/Area/" + SECRET, held=True), held)
        self.assertJudgedAgain()

    def test_without_a_session_every_run_is_made(self):
        self.run_in(None, kinds=BOTH)
        done, builds, launches, errors = self.run_in(None, kinds=BOTH)
        self.assertGreater(builds, 0)
        self.assertGreater(launches, 0)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "conformance", HELD, "session.json")))
        # A run outside the session ends it: what it left is of no session.
        self.first()
        self.run_in(None, kinds=BOTH)
        self.assertRunsAgain()

    def test_another_session_runs_again(self):
        self.first()
        self.assertRunsAgain(OTHER)
        self.assertJudgedAgain(OTHER)
        self.assertRunsAgain(ONE)

    def test_a_tree_that_has_changed_is_run_again(self):
        changes = (
            ("a probe's source", lambda: self.tree.probe("Mod/Area/one", "trap")),
            ("a probe added", lambda: self.tree.probe("Mod/Area/added")),
            ("a probe removed", lambda: os.unlink(self.tree.path("conformance", "probes", "Mod", "Area", "two.swift"))),
            ("a holdout probe's source", lambda: self.tree.probe("Mod/Area/" + SECRET, "crash", held=True)),
            ("a source of the package", lambda: self.tree.write("Sources/Api.swift", "// SPDX-License-Identifier: Apache-2.0\n")),
            ("the manifest", lambda: self.tree.write("Package.swift", "// swift-tools-version:6.0\n")),
            ("the pinned time zone", lambda: self.tree.write("oracle/ORACLE_ENV.json", json.dumps({"locale": "en_US_POSIX", "timezone": "Asia/Tokyo"}))),
            ("a public class", lambda: self.tree.write("api-docs/Mod.json", json.dumps({"symbols": [{"name": "Thing", "kind": "class"}]}))),
        )
        self.first()
        for name, change in changes:
            with self.subTest(change=name):
                self.assertJudgedAgain()
                change()
                self.assertRunsAgain()
                self.assertJudgedAgain()

    def test_a_source_of_the_package_written_again_with_another_time_is_run_again(self):
        path = self.tree.write("Sources/Api.swift", "// one\n")
        self.first()
        stamp = time.time_ns() + 5 * 10 ** 9  # limit: a file stamp, no wait
        with open(path, "w") as f:
            f.write("// two\n")
        os.utime(path, ns=(stamp, stamp))
        self.assertRunsAgain()

    def test_a_run_of_another_hash_seed_is_made_and_a_record_of_one_is_not_judged_again_by_the_other(self):
        # ADR-0056: results of a host under a random seed are never replayed for a pinned run, nor the other way.
        self.assertEqual(runner.SESSION_FORMAT, 2)
        self.first()
        self.assertRunsAgain(pinned_hashing=False)
        self.assertJudgedAgain(pinned_hashing=False)
        self.assertRunsAgain()
        self.assertJudgedAgain()

    def test_a_run_that_asks_for_other_sets_or_another_time_is_made(self):
        self.first()
        self.assertRunsAgain(kinds=(runner.PUBLIC,))
        self.assertJudgedAgain(kinds=(runner.PUBLIC,))
        self.assertRunsAgain()
        self.assertRunsAgain(timeout=5)  # limit: input the cached run is keyed on
        self.assertJudgedAgain(timeout=5)  # limit: input the cached run is keyed on
        self.assertRunsAgain(timeout=5.5)  # limit: input that differs from the cached one

    def test_a_run_is_judged_again_only_for_probes_it_ran(self):
        # Every probe was run: any choice of them is covered.
        self.first()
        self.assertJudgedAgain(modules=["Mod"])
        self.assertJudgedAgain(modules=["Mod", "Else"])
        self.assertJudgedAgain(prefix="Mod/Area")
        self.assertJudgedAgain(prefix="Mod/Area", modules=["Mod"])
        # The probes of some modules were run: those modules and fewer are covered, nothing wider.
        self.first(OTHER, modules=["Mod", "Else"])
        self.assertJudgedAgain(OTHER, modules=["Mod"])
        self.assertJudgedAgain(OTHER, modules=["Else", "Mod"])
        self.assertJudgedAgain(OTHER, modules=["Mod"], prefix="Mod/Area/one")
        self.assertRunsAgain(OTHER, modules=["Mod", "Else", "Third"])
        self.first(ONE, modules=["Mod"])
        self.assertRunsAgain(ONE)
        self.first(OTHER, modules=["Mod"])
        self.assertRunsAgain(OTHER, prefix="Mod/Area")
        self.first(ONE, modules=["Mod"])
        self.assertRunsAgain(ONE, modules=["Else"])
        # A run under a filter covers nothing but itself being made again.
        self.first(OTHER, prefix="Mod/Area")
        self.assertRunsAgain(OTHER)
        self.first(ONE, prefix="Mod/Area")
        self.assertRunsAgain(ONE, prefix="Mod/Area")

    def test_the_probes_another_module_s_build_left_out_are_told_again(self):
        first = self.first(modules=["Mod"])
        self.assertEqual(first.left_out, frozenset(["Else/Area/broken"]))
        again = self.assertJudgedAgain(modules=["Mod"])
        self.assertEqual(again.left_out, frozenset(["Else/Area/broken"]))
        self.assertEqual(self.tree.document("Else/Area/broken")["status"], "build_error")

    def test_a_result_that_is_gone_is_run_again(self):
        self.first()
        os.unlink(self.tree.path(".build", "conform", "conformance", HELD, "results", "Mod", "Area", "two.json"))
        self.assertRunsAgain()
        self.assertEqual(self.tree.document("Mod/Area/two")["probe"], "Mod/Area/two")
        os.unlink(self.tree.path(".build", "conform", "conformance", HELD, "results", "_holdout", "Mod", "Area", SECRET + ".json"))
        self.assertRunsAgain()
        self.assertJudgedAgain()
        # A result the run is not to judge may be gone.
        os.unlink(self.tree.path(".build", "conform", "conformance", HELD, "results", "Else", "Area", "three.json"))
        self.assertJudgedAgain(modules=["Mod"])
        self.assertRunsAgain()

    def test_a_run_that_stops_leaves_nothing_to_judge_again(self):
        self.first()
        self.tree.mode("gateway", "stray")
        with unittest.mock.patch.dict(os.environ, {runner.SESSION: ONE}), contextlib.redirect_stderr(io.StringIO()):
            self.tree.probe("Mod/Area/added")
            self.tree.stop(self, runner.FAILED, kinds=BOTH)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "conformance", HELD, "session.json")))
        os.unlink(self.tree.path("gateway.mode"))
        os.unlink(self.tree.path("conformance", "probes", "Mod", "Area", "added.swift"))
        # The tree is as the first run saw it, and the stopped run has taken its record away.
        self.assertRunsAgain()

    def test_a_record_that_cannot_be_used_is_ignored_and_said_so(self):
        path = self.tree.path(".build", "conform", "conformance", HELD, "session.json")
        self.first()
        with open(path) as f:
            kept = json.load(f)
        self.assertEqual(sorted(kept), ["format", "key", "left_out", "modules", "prefix", "session"])
        for name, broken in (("no JSON", "{"), ("a list", "[]"), ("another format", json.dumps(dict(kept, format=runner.SESSION_FORMAT + 1))),
                             ("the format of a host whose hash seed nothing pinned", json.dumps(dict(kept, format=1))),
                             ("no key", json.dumps({k: v for k, v in kept.items() if k != "key"})),
                             ("modules that are no list", json.dumps(dict(kept, modules="Mod"))),
                             ("left out that is no list of names", json.dumps(dict(kept, left_out=[1])))):
            with self.subTest(record=name):
                self.assertJudgedAgain()
                with open(path, "w") as f:
                    f.write(broken)
                done, builds, launches, errors = self.run_in(ONE, kinds=BOTH)
                self.assertGreater(builds, 0)
                self.assertIn("conform: the record of the session's run", errors)
                self.assertIn("; it is ignored\n", errors)
                self.assertNotIn("judged again", errors)
        # A record that is not a file is in the way and is named.
        self.assertJudgedAgain()
        os.unlink(path)
        os.mkdir(path)
        with unittest.mock.patch.dict(os.environ, {runner.SESSION: ONE}):
            message = self.tree.stop(self, runner.FAILED, kinds=BOTH)
        self.assertIn("session.json", message)

    def test_a_session_that_is_no_name_is_refused(self):
        for session in ("x", "0123", "0123456789ABCDEF0123", "0123456789abcdef/../x", "0" * 65, " " + ONE):
            with self.subTest(session=session), unittest.mock.patch.dict(os.environ, {runner.SESSION: session}):
                message = self.tree.stop(self, runner.UNUSABLE, kinds=BOTH)
                self.assertEqual(message, "NASHI_CONFORM_SESSION names no session: it is 16 to 64 lowercase hexadecimal digits")
        self.assertFalse(os.path.exists(self.tree.path("gateway.calls")))
        # An empty value is no session at all.
        done, builds, launches, errors = self.run_in("", kinds=BOTH)
        self.assertGreater(builds, 0)
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "conformance", HELD, "session.json")))


class OwnTests(unittest.TestCase):
    def test_the_judges_own_tests_run_in_no_session_of_the_caller_s(self):
        # Under the merge queue `make check` runs in a session; the tests make every run they ask for.
        import importlib.machinery
        import importlib.util
        repo = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
        loader = importlib.machinery.SourceFileLoader("conform_for_session", os.path.join(repo, "tools", "conform"))
        command = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_session", loader))
        loader.exec_module(command)
        seen = []
        with unittest.mock.patch.dict(os.environ, {runner.SESSION: ONE, command.SERIAL: "1"}), \
                unittest.mock.patch.object(command.subprocess, "run", lambda argv, **options: seen.append(options["env"]) or unittest.mock.Mock(returncode=0)):
            self.assertEqual(command.selftest(), 0)
            self.assertEqual(os.environ[runner.SESSION], ONE)
        self.assertEqual(len(seen), 3)
        for env in seen:
            self.assertNotIn(runner.SESSION, env)
            self.assertEqual(env[runner.SELFTEST], "1")


if __name__ == "__main__":
    unittest.main()
