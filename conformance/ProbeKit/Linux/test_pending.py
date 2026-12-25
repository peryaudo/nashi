# SPDX-License-Identifier: Apache-2.0
"""Tests of what a change of the package does to the list of probes that do not compile
(README.md, "What a run does"), against the stand-ins of test_runner.py and manifests that the
real `swift package dump-package` reads, as the runner reads them.

What must hold: a change below one module's sources leaves the entry of a probe that cannot
reach the module as it is, at no build, and has every probe that can reach it tried again; no
probe is `build_error` on what an earlier run found once something it reaches has changed, so
one that compiles now is built, run, and judged; many such probes are staged first in every
build of all, so that a failed build names as many of them as the compiler's batches that ran
hold, and a change that every entry reaches (a file of a part, or of ProbeKit) ends in about
one build for every batch they fill, with the verdicts and the record of a run from nothing;
and the seconds of the budget run from the first build asked
for through every build, those of a search by halving that succeed too, while the build that
ends the run is not stopped for the time its tree takes.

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
from test_runner import RunnerCase, Tree, judge  # noqa: E402

# Alpha is built on Base; Beta and Dash-ed stand alone; Apart is a target the stage does not
# depend on, so no probe is compiled against it as a module.
MANIFEST = """// swift-tools-version:6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "Tree",
    targets: [
        .target(name: "Base"),
        .target(name: "Alpha", dependencies: ["Base"]),
        .target(name: "Beta"),
        .target(name: "Dash-ed"),
        .target(name: "Apart"),
        .target(name: "ProbeKit", path: "conformance/ProbeKit/Sources"),
        .target(name: "ProbeStage", dependencies: [%s], path: "%s"),
    ]
)
"""
STAGE = "conformance/ProbeKit/Linux/Stage"
DEPENDENCIES = '"ProbeKit", "Alpha", "Beta", "Dash-ed"'
ERROR = "conformance/probes/%s.swift:2:5: error: cannot find 'missingAPI' in scope"
UNTOLD = ", so every probe is taken to depend on every source of the package\n"


def staged(call):
    """What one build was asked for: the ids of the tree's public probes staged first or built
    apart, and of those staged where every probe lies."""
    return tuple(sorted(path[len(prefix):-len(".swift")].replace("_", "/", 2) for path in call if path.startswith(prefix) and "SelfTest" not in path)
                 for prefix in ("again/probe_", "probes/probe_"))


class PackageCase(RunnerCase):
    def setUp(self):
        super().setUp()
        self.package()

    def package(self):
        """The manifest and a source of every target, in the tree of the test."""
        self.tree.write("Package.swift", MANIFEST % (DEPENDENCIES, STAGE))
        self.stamp = 0
        for module in ("Base", "Alpha", "Beta", "Dash-ed", "Apart"):
            self.tree.write("Sources/%s/File.swift" % module, "// SPDX-License-Identifier: Apache-2.0\n")
        self.tree.write("conformance/ProbeKit/Sources/Recorder.swift", "// SPDX-License-Identifier: Apache-2.0\n")

    def change(self, relative):
        """Writes a file of the package again, longer than it was."""
        self.stamp += 1
        self.tree.write(relative, "// SPDX-License-Identifier: Apache-2.0\n" + "// changed\n" * self.stamp)

    def run_printing(self, **attributes):
        """One run, with the attributes given set on its runner. Returns the builds it asked
        for and what it printed on standard error."""
        before = len(self.tree.gateway_calls()) if os.path.exists(self.tree.path("gateway.calls")) else 0
        made = self.tree.new_runner()
        for name, value in attributes.items():
            setattr(made, name, value)
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            made.run().close()
        return [staged(call) for call in self.tree.gateway_calls()[before:]], printed.getvalue()

    def statuses(self, identifiers):
        return {identifier: self.tree.document(identifier).get("status", "ok") for identifier in identifiers}

    def list(self):
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            kept = json.load(f)
        return sorted(kept["probes"]), kept["earlier"]


class Reach(PackageCase):
    """Which entries a change of the package leaves as they are."""

    BROKEN = ["Alpha/Area/broken", "Beta/Area/broken", "Other/Area/broken"]
    FINE = ["Alpha/Area/fine", "Other/Area/fine"]

    def setUp(self):
        super().setUp()
        for identifier in self.BROKEN:
            self.tree.probe(identifier, extra="DOES_NOT_COMPILE")
        for identifier in self.FINE:
            self.tree.probe(identifier)
        calls, printed = self.run_printing()
        self.assertEqual((calls, printed.count("\n")), ([([], sorted(self.BROKEN + self.FINE)), ([], self.FINE)], 1))
        self.assertEqual(self.list(), (self.BROKEN, []))

    def assertTried(self, tried):
        """The next run stages exactly `tried` of the three entries in its first build, and
        finds them again; the others are `build_error` as the list has them, at no build."""
        calls, _ = self.run_printing()
        self.assertEqual(calls, [([], sorted(tried + self.FINE)), ([], self.FINE)] if tried else [([], self.FINE)])
        self.assertEqual(self.statuses(self.BROKEN + self.FINE), dict({identifier: "build_error" for identifier in self.BROKEN}, **{identifier: "ok" for identifier in self.FINE}))
        for identifier in self.BROKEN:
            self.assertEqual(self.tree.document(identifier)["detail"], ERROR % identifier)
        self.assertEqual(self.list(), (self.BROKEN, []))

    def test_a_change_under_one_modules_sources_tries_the_probes_that_name_it_and_keeps_the_others(self):
        self.change("Sources/Beta/File.swift")
        self.assertTried(["Beta/Area/broken"])
        self.change("Sources/Alpha/Deeper/New.swift")
        self.assertTried(["Alpha/Area/broken"])
        # Nothing has changed since: none is staged.
        self.assertTried([])

    def test_a_change_of_a_module_that_a_named_module_is_built_on_tries_the_probe(self):
        self.change("Sources/Base/File.swift")
        self.assertTried(["Alpha/Area/broken"])

    def test_a_change_of_what_every_probe_is_compiled_against_tries_every_probe(self):
        for relative in ("conformance/ProbeKit/Sources/Recorder.swift", "Package.swift", "toolchain/SWIFT_VERSION", "ThirdParty/Thing/thing.c",
                         "conformance/ProbeKit/Linux/Host/main.swift", "Sources/Loose.swift"):
            with self.subTest(changed=relative):
                if relative == "Package.swift":
                    # The same targets, read again from a manifest of another size.
                    self.tree.write(relative, MANIFEST % (DEPENDENCIES, STAGE) + "// changed\n")
                else:
                    self.change(relative)
                self.assertTried(self.BROKEN)

    def test_what_the_generated_files_of_the_stage_name_is_of_a_probe_that_does_not_name_it(self):
        """An error may be placed in the probe's row of the table, which is compiled against ProbeKit."""
        self.tree.write("conformance/probes/Other/Area/bare.swift", "// SPDX-License-Identifier: Apache-2.0\n// DOES_NOT_COMPILE\nfunc probe_Other_Area_bare(_ r: Recorder) {}\n")
        self.run_printing()
        self.assertEqual(self.list(), (sorted(self.BROKEN + ["Other/Area/bare"]), []))
        self.change("Sources/Beta/File.swift")
        calls, _ = self.run_printing()
        self.assertEqual(calls[0], ([], sorted(["Beta/Area/broken"] + self.FINE)))
        self.change("conformance/ProbeKit/Sources/Recorder.swift")
        calls, _ = self.run_printing()
        self.assertEqual(calls[0], ([], sorted(self.BROKEN + ["Other/Area/bare"] + self.FINE)))

    def test_a_target_the_stage_does_not_depend_on_is_of_every_probe(self):
        """Its directory lies below Sources/, and nothing says that no probe is compiled with it."""
        self.change("Sources/Apart/File.swift")
        self.assertTried(self.BROKEN)

    def test_a_module_is_named_by_its_bytes_anywhere_in_the_source_and_as_the_compiler_spells_it(self):
        self.tree.probe("Other/Area/comment", extra="DOES_NOT_COMPILE // not an import of Beta at all")
        self.tree.probe("Other/Area/spelled", extra="DOES_NOT_COMPILE\nimport Dash_ed")
        self.tree.probe("Other/Area/named", extra="DOES_NOT_COMPILE // Dash-ed")
        self.run_printing()
        more = ["Other/Area/comment", "Other/Area/named", "Other/Area/spelled"]
        self.assertEqual(self.list(), (sorted(self.BROKEN + more), []))
        self.change("Sources/Beta/File.swift")
        calls, _ = self.run_printing()
        self.assertEqual(calls[0], ([], sorted(["Beta/Area/broken", "Other/Area/comment"] + self.FINE)))
        self.change("Sources/Dash-ed/File.swift")
        calls, _ = self.run_printing()
        self.assertEqual(calls[0], ([], sorted(["Other/Area/named", "Other/Area/spelled"] + self.FINE)))
        self.assertEqual(self.statuses(more), {identifier: "build_error" for identifier in more})

    def test_a_change_of_a_module_and_of_a_probe_tries_what_names_the_module_and_stages_the_rest_once(self):
        """The entries that are kept through a change of other probes are staged once in the
        first build, as after any such change, and stay left out when it fails."""
        self.change("Sources/Beta/File.swift")
        self.tree.probe("Other/Area/fine", extra="// edited")
        self.tree.mode("gateway", "first-error")
        calls, printed = self.run_printing()
        # The first build names the probe of Alpha and no other: the one of Other stays left
        # out as the earlier run found it, and the one of Beta until a build names it.
        self.assertEqual(calls, [([], sorted(self.BROKEN + self.FINE)), (["Beta/Area/broken"], self.FINE), ([], self.FINE)])
        self.assertIn("conform: 1 of them were not named by this build and stay left out as an earlier run found them", printed)
        self.assertIn("conform: 1 probes that an earlier run left out are staged first from here on\n", printed)
        self.assertEqual(self.list(), (self.BROKEN, []))

    def test_a_probe_that_reaches_the_change_and_compiles_now_is_built_run_and_judged(self):
        self.tree.probe("Alpha/Area/waits", extra="NEEDS_FILE Sources/Alpha/Api.swift")
        self.tree.golden("Alpha/Area/waits")
        self.run_printing()
        self.assertEqual(self.list(), (sorted(self.BROKEN + ["Alpha/Area/waits"]), []))
        self.assertEqual(self.tree.judged()["Alpha/Area/waits"][0], "FAIL")
        self.change("Sources/Alpha/Api.swift")
        calls, printed = self.run_printing()
        # It is staged with the other probe of Alpha; the entries of Beta and Other cost no build.
        self.assertEqual(calls, [([], sorted(["Alpha/Area/broken", "Alpha/Area/waits"] + self.FINE)), (["Alpha/Area/waits"], self.FINE)])
        self.assertEqual(self.statuses(["Alpha/Area/waits"] + self.BROKEN), dict({identifier: "build_error" for identifier in self.BROKEN}, **{"Alpha/Area/waits": "ok"}))
        self.assertEqual(self.tree.judged()["Alpha/Area/waits"], ("PASS", []))
        self.assertEqual(self.list(), (self.BROKEN, []))
        # And one that stops compiling again is found again.
        os.unlink(self.tree.path("Sources", "Alpha", "Api.swift"))
        self.run_printing()
        self.assertEqual(self.tree.judged()["Alpha/Area/waits"][0], "FAIL")

    def test_a_run_that_does_not_build_a_probe_keeps_its_entry_through_a_change_it_does_not_reach(self):
        """A run under a filter writes the signatures anew; the entry of a probe outside it is
        still of that probe's source and of what it reaches."""
        self.change("Sources/Beta/File.swift")
        self.tree.new_runner().run(prefix="Other").close()
        self.assertEqual(len(self.tree.gateway_calls()), 3)
        # What the change reaches is no longer known of the probe the run did not build; the
        # entry of the other one it did not build is as it was, and costs the next run no build.
        self.assertEqual(self.list(), (["Alpha/Area/broken", "Other/Area/broken"], ["Beta/Area/broken"]))
        self.assertTried(["Beta/Area/broken"])


class Untold(PackageCase):
    """A manifest that does not give the targets costs builds and decides nothing."""

    def setUp(self):
        super().setUp()
        self.tree.probe("Beta/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")

    def assertEveryProbeReachesEverything(self, said):
        calls, printed = self.run_printing()
        self.assertEqual(printed.count(UNTOLD), 1, printed)
        self.assertIn("conform: " + said, printed)
        self.assertEqual(len(calls), 2)
        self.change("Sources/Alpha/File.swift")
        calls, printed = self.run_printing()
        self.assertEqual(calls, [([], ["Beta/Area/broken", "Other/Area/broken", "Other/Area/fine"]), ([], ["Other/Area/fine"])])
        self.assertEqual(printed.count(UNTOLD), 1, printed)
        self.assertEqual(self.statuses(["Beta/Area/broken", "Other/Area/broken", "Other/Area/fine"]),
                         {"Beta/Area/broken": "build_error", "Other/Area/broken": "build_error", "Other/Area/fine": "ok"})

    def test_a_manifest_swiftpm_refuses(self):
        self.tree.write("Package.swift", "// swift-tools-version:6.0\nthis is not a manifest (\n")
        self.assertEveryProbeReachesEverything("swift package dump-package failed on Package.swift with status 1" + UNTOLD)

    def test_a_manifest_that_is_no_regular_file_is_not_handed_to_swiftpm(self):
        path = self.tree.path("Package.swift")
        real = self.tree.write("Elsewhere.swift", MANIFEST % (DEPENDENCIES, STAGE))
        for make, kind, remove in ((os.mkdir, "a directory", os.rmdir), (os.mkfifo, "a FIFO", os.unlink), (lambda at: os.symlink(real, at), "a symbolic link", None)):
            with self.subTest(kind=kind):
                if os.path.lexists(path):
                    os.unlink(path)
                make(path)
                with unittest.mock.patch.object(runner.subprocess, "run", side_effect=AssertionError("SwiftPM was asked")):
                    here = self.tree.new_runner()
                    printed = io.StringIO()
                    with contextlib.redirect_stderr(printed):
                        self.assertIsNone(here.stage_targets())
                    self.assertEqual(printed.getvalue(), "conform: Package.swift is %s, not a regular file%s" % (kind, UNTOLD))
                if remove is not None:
                    remove(path)
        self.assertEveryProbeReachesEverything("Package.swift is a symbolic link, not a regular file" + UNTOLD)

    def test_a_manifest_without_a_target_at_the_stage(self):
        self.tree.write("Package.swift", MANIFEST % (DEPENDENCIES, "conformance/ProbeKit/Linux/Elsewhere"))
        self.assertEveryProbeReachesEverything("Package.swift has no one target at conformance/ProbeKit/Linux/Stage" + UNTOLD)

    def test_no_swift_to_read_the_manifest_with(self):
        with unittest.mock.patch.object(runner, "swift_command", lambda root: None):
            self.assertEveryProbeReachesEverything("swift is neither on PATH nor at the pinned toolchain to read the targets of Package.swift" + UNTOLD)

    def test_a_tree_without_a_manifest_says_nothing(self):
        os.unlink(self.tree.path("Package.swift"))
        calls, printed = self.run_printing()
        self.assertNotIn("is taken to depend", printed)
        self.change("Sources/Alpha/File.swift")
        calls, printed = self.run_printing()
        self.assertEqual(calls[0], ([], ["Beta/Area/broken", "Other/Area/broken", "Other/Area/fine"]))
        self.assertNotIn("is taken to depend", printed)

    def test_the_pinned_toolchain_is_found_when_swift_is_not_on_the_path(self):
        self.tree.write("toolchain/SWIFT_VERSION", "9.9.9\n")
        home = self.tree.path("toolchains")
        pinned = os.path.join(home, "swift-9.9.9-RELEASE-ubuntu24.04-%s" % os.uname().machine, "usr", "bin", "swift")
        with unittest.mock.patch.dict(os.environ, {"PATH": self.tree.path("empty"), "NASHI_TOOLCHAIN_DIR": home}):
            self.assertIsNone(runner.swift_command(self.tree.root))
            os.makedirs(os.path.dirname(pinned))
            with open(pinned, "w") as f:
                f.write("#!/bin/sh\n")
            os.chmod(pinned, 0o755)
            self.assertEqual(runner.swift_command(self.tree.root), pinned)
            os.unlink(self.tree.path("toolchain", "SWIFT_VERSION"))
            self.assertIsNone(runner.swift_command(self.tree.root))


class First(PackageCase):
    """More probes to try again than one batch of the compiler takes are staged first from the
    first build of all on."""

    FINE = ["Other/Area/fine%02d" % index for index in range(12)]
    KEPT = ["Beta/Area/broken", "Other/Area/broken"]

    def many(self, count, waiting=0, mode="waves 8"):
        """`count` probes of Alpha that do not compile and `waiting` that compile once
        Sources/Alpha/Api.swift is there, found by a first run beside two of other modules that
        do not compile and twelve probes that do. Returns the two lists."""
        broken = ["Alpha/Area/broken%02d" % index for index in range(count)]
        waits = ["Alpha/Area/waits%02d" % index for index in range(waiting)]
        for identifier in broken + self.KEPT:
            self.tree.probe(identifier, extra="DOES_NOT_COMPILE")
        for identifier in waits:
            self.tree.probe(identifier, extra="NEEDS_FILE Sources/Alpha/Api.swift")
        for identifier in self.FINE:
            self.tree.probe(identifier)
        self.tree.mode("gateway", mode)
        self.run_printing()
        self.assertEqual(self.list(), (sorted(broken + waits + self.KEPT), []))
        return broken, waits

    def test_they_are_staged_first_in_every_build_and_each_failed_build_names_what_it_got_to(self):
        for count in (32, 64):
            with self.subTest(count=count):
                self.tree = Tree(self)
                self.package()
                broken, waits = self.many(count, waiting=3)
                self.change("Sources/Alpha/Api.swift")
                calls, printed = self.run_printing()
                # Every build is of all: the probes of Alpha that the list had are staged first,
                # each build without what the ones before named, the others where they lie.
                self.assertEqual(calls, [(sorted(broken[index:] + waits), sorted(self.FINE)) for index in range(0, count, 8)]
                                 + [(waits, sorted(self.FINE))])
                self.assertEqual(printed.splitlines()[0], "conform: %d probes that an earlier run left out are staged first from the first build on" % (count + 3))
                self.assertEqual(printed.splitlines()[-1], "conform: build %d failed; %d of %d probes are left out so far because they do not compile"
                                 % (len(calls) - 1, count + 2, count + 17))
                self.assertNotIn("not named by this build", printed)
                self.assertEqual(self.statuses(broken + waits + self.KEPT + self.FINE),
                                 dict({identifier: "build_error" for identifier in broken + self.KEPT}, **{identifier: "ok" for identifier in waits + self.FINE}))
                for identifier in broken + self.KEPT:
                    self.assertEqual(self.tree.document(identifier)["detail"], ERROR % identifier)
                self.assertEqual(self.list(), (sorted(broken + self.KEPT), []))
                self.assertEqual(os.listdir(self.tree.runner.stage), [])
                # The list is of this tree now: one build, with none of them.
                self.assertEqual(self.run_printing(), ([([], sorted(self.FINE + waits))], ""))

    def test_every_probe_that_compiles_now_runs_after_one_build(self):
        broken, waits = self.many(0, waiting=30, mode="")
        self.change("Sources/Alpha/Api.swift")
        calls, printed = self.run_printing()
        self.assertEqual(calls, [(waits, sorted(self.FINE))])
        self.assertEqual(printed, "conform: 30 probes that an earlier run left out are staged first from the first build on\n")
        self.assertEqual(self.statuses(waits), {identifier: "ok" for identifier in waits})
        self.assertEqual(self.list(), (self.KEPT, []))

    def test_as_many_as_one_batch_takes_are_staged_where_they_lie_in_the_first_build(self):
        self.assertEqual(runner.Runner.first_from, 25)
        broken, waits = self.many(25, mode="")
        self.change("Sources/Alpha/File.swift")
        calls, printed = self.run_printing()
        self.assertEqual(calls, [([], sorted(broken + self.FINE)), ([], self.FINE)])
        self.assertNotIn("first", printed)
        self.tree.probe("Alpha/Area/one_more", extra="DOES_NOT_COMPILE")
        self.run_printing()
        self.change("Sources/Alpha/File.swift")
        calls, printed = self.run_printing()
        self.assertEqual(calls, [(sorted(broken + ["Alpha/Area/one_more"]), self.FINE), ([], self.FINE)])
        self.assertIn("conform: 26 probes that an earlier run left out are staged first from the first build on\n", printed)

    def test_probes_that_are_all_the_build_has_are_not_moved(self):
        self.tree.probe("Alpha/Area/a", extra="NEEDS_FILE Sources/Alpha/Api.swift")
        self.tree.probe("Alpha/Area/b", extra="NEEDS_FILE Sources/Alpha/Api.swift")
        self.run_printing()
        self.change("Sources/Alpha/Api.swift")
        self.assertEqual(self.run_printing(first_from=1), ([([], ["Alpha/Area/a", "Alpha/Area/b"])], ""))

    def test_a_probe_staged_first_that_compiles_beside_another_probe_runs(self):
        """A probe that compiles only with another probe's declaration is staged with it in
        every build, and here it compiles."""
        needy = ["Alpha/Area/needs%d" % index for index in range(4)]
        for identifier in needy:
            self.tree.probe(identifier, extra="NEEDS_DECLARATION")
        self.tree.probe("Beta/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")
        self.tree.mode("gateway", "first-error")
        self.run_printing()
        self.assertEqual(self.list(), (sorted(needy + ["Beta/Area/broken"]), []))
        # Their module changes, and another probe now declares what they lacked.
        self.change("Sources/Alpha/File.swift")
        self.tree.probe("Other/Area/fine", extra="// PROVIDES_IT")
        calls, printed = self.run_printing(first_from=3)
        # The first build fails on the entry that was kept and names none of them; the next succeeds.
        self.assertEqual(calls, [(needy, ["Beta/Area/broken", "Other/Area/fine"]), (needy, ["Other/Area/fine"])])
        self.assertEqual(self.statuses(needy + ["Beta/Area/broken"]), dict({identifier: "ok" for identifier in needy}, **{"Beta/Area/broken": "build_error"}))
        self.assertEqual(self.list(), (["Beta/Area/broken"], []))

    def test_a_probe_that_compiles_only_beside_another_gets_the_verdict_of_a_run_from_nothing(self):
        """Tried in the same run as probes that still do not compile, it is left out only when a
        build names it, as in a run that finds every probe again."""
        for identifier, extra in (("Alpha/Area/a_broken", "DOES_NOT_COMPILE"), ("Alpha/Area/b_needs", "NEEDS_DECLARATION"), ("Alpha/Area/c_broken", "DOES_NOT_COMPILE")):
            self.tree.probe(identifier, extra=extra)
        self.tree.probe("Other/Area/fine", extra="// PROVIDES_IT")
        self.tree.mode("gateway", "first-error")
        self.run_printing()
        self.assertEqual(self.list(), (["Alpha/Area/a_broken", "Alpha/Area/c_broken"], []))
        # Without the declaration it joins the list; with it again, only the builds of all can tell.
        self.tree.probe("Other/Area/fine")
        self.run_printing()
        self.tree.probe("Other/Area/fine", extra="// PROVIDES_IT")
        self.run_printing()
        three = ["Alpha/Area/a_broken", "Alpha/Area/b_needs", "Alpha/Area/c_broken"]
        self.assertEqual(self.list(), (three, []))
        self.change("Sources/Alpha/File.swift")
        calls, printed = self.run_printing(first_from=2)
        self.assertEqual(calls, [(three, ["Other/Area/fine"]), (three[1:], ["Other/Area/fine"]), (["Alpha/Area/b_needs"], ["Other/Area/fine"])])
        self.assertNotIn("not named by this build", printed)
        verdicts = {identifier: self.tree.result(identifier) for identifier in three + ["Other/Area/fine"]}
        self.assertEqual(self.statuses(three), {"Alpha/Area/a_broken": "build_error", "Alpha/Area/b_needs": "ok", "Alpha/Area/c_broken": "build_error"})
        self.assertEqual(self.list(), (["Alpha/Area/a_broken", "Alpha/Area/c_broken"], []))
        os.unlink(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json"))
        self.run_printing()
        self.assertEqual({identifier: self.tree.result(identifier) for identifier in verdicts}, verdicts)
        self.assertEqual(self.list(), (["Alpha/Area/a_broken", "Alpha/Area/c_broken"], []))

    def test_a_run_stopped_while_they_are_staged_first_keeps_what_it_found_and_the_rest_as_still_to_try(self):
        broken, waits = self.many(4, waiting=1, mode="first-error")
        self.change("Sources/Alpha/Api.swift")
        self.tree.mode("gateway", "first-error until %d" % (len(self.tree.gateway_calls()) + 2))
        with self.assertRaises(runner.Stop) as caught:
            self.run_printing(first_from=3)
        self.assertEqual(caught.exception.message, "tools/build did not answer")
        # What the two failed builds of all named is found; the rest is still to try.
        self.assertEqual(self.list(), (sorted(broken[:2] + self.KEPT), sorted(broken[2:] + waits)))
        self.assertEqual(os.listdir(self.tree.runner.stage), [])
        self.tree.mode("gateway", "first-error")
        calls, _ = self.run_printing(first_from=1)
        self.assertEqual(calls[0], (sorted(broken[2:] + waits), sorted(self.FINE)))
        self.assertEqual(self.statuses(broken + waits), dict({identifier: "build_error" for identifier in broken}, **{identifier: "ok" for identifier in waits}))
        self.assertEqual(self.list(), (sorted(broken + self.KEPT), []))

    def test_a_run_stopped_at_its_first_build_leaves_the_list_as_it_was(self):
        """After a change of another probe the entries that are kept are staged once in the
        first build of all. A run that is stopped before that build has answered writes no
        signature of the tree as it is, so the next run stages them once too."""
        broken, waits = self.many(4, mode="first-error")
        cache = self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")
        with open(cache, "rb") as f:
            before = f.read()
        self.change("Sources/Alpha/File.swift")
        self.tree.probe("Other/Area/fine00", extra="// PROVIDES_IT")
        self.tree.mode("gateway", "first-error until %d" % len(self.tree.gateway_calls()))
        with self.assertRaises(runner.Stop):
            self.run_printing(first_from=3)
        with open(cache, "rb") as f:
            self.assertEqual(f.read(), before)
        self.tree.mode("gateway", "first-error")
        calls, printed = self.run_printing(first_from=3)
        self.assertEqual(calls[0], (broken, sorted(self.FINE + self.KEPT)))
        self.assertIn("conform: 2 of them were not named by this build and stay left out as an earlier run found them", printed)
        self.assertEqual(self.list(), (sorted(broken + self.KEPT), []))

    def test_a_run_stopped_in_the_builds_of_all_keeps_as_still_to_try_what_no_build_named(self):
        needy = ["Alpha/Area/needs%d" % index for index in range(4)]
        for identifier in needy:
            self.tree.probe(identifier, extra="NEEDS_DECLARATION")
        self.tree.probe("Alpha/Area/waits", extra="NEEDS_FILE Sources/Alpha/Api.swift")
        self.tree.probe("Beta/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")
        self.tree.mode("gateway", "first-error")
        self.run_printing()
        self.change("Sources/Alpha/Api.swift")
        self.tree.probe("Other/Area/fine", extra="// PROVIDES_IT")
        # A build of all that fails on the entry that was kept, and no answer to the next.
        before = len(self.tree.gateway_calls())
        self.tree.mode("gateway", "first-error until %d" % (before + 1))
        with self.assertRaises(runner.Stop):
            self.run_printing(first_from=3)
        calls = [staged(call) for call in self.tree.gateway_calls()[before:]]
        tried = sorted(needy + ["Alpha/Area/waits"])
        self.assertEqual(calls, [(tried, ["Beta/Area/broken", "Other/Area/fine"]), (tried, ["Other/Area/fine"])])
        self.assertEqual(self.list(), (["Beta/Area/broken"], tried))

    def test_a_probe_that_breaks_the_build_outside_its_source_is_found_and_left_out(self):
        for index in range(4):
            self.tree.probe("Alpha/Area/p%d" % index, extra="NEEDS_FILE Sources/Alpha/Api.swift" + ("\n// NEEDS_FILE Sources/Alpha/More.swift" if index == 2 else ""))
        self.tree.probe("Other/Area/fine")
        self.run_printing()
        # p2 compiles now and collides with a declaration of the host.
        self.change("Sources/Alpha/Api.swift")
        self.change("Sources/Alpha/More.swift")
        self.tree.probe("Alpha/Area/p2", extra="// UNPLACED HostError")
        calls, _ = self.run_printing(first_from=3)
        everyone = ["Alpha/Area/p%d" % index for index in range(4)]
        self.assertEqual(calls[0], (everyone, ["Other/Area/fine"]))
        # The search finds it, and the build of all that succeeds is without it.
        self.assertEqual(calls[-1], (["Alpha/Area/p0", "Alpha/Area/p1", "Alpha/Area/p3"], ["Other/Area/fine"]))
        self.assertIn("the compiler places the error in no probe", self.tree.document("Alpha/Area/p2")["detail"])
        self.assertEqual(self.statuses(everyone), {"Alpha/Area/p0": "ok", "Alpha/Area/p1": "ok", "Alpha/Area/p2": "build_error", "Alpha/Area/p3": "ok"})

    def test_the_builds_with_them_first_count_toward_the_builds_of_the_budget(self):
        broken, waits = self.many(6, mode="first-error")
        self.change("Sources/Alpha/File.swift")
        with self.assertRaises(runner.Stop) as caught:
            self.run_printing(first_from=3, max_builds=3)
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("the build still fails after 1 builds of parts and 3 of the search in ", caught.exception.message)
        self.assertEqual(self.list(), (sorted(broken[:4] + self.KEPT), broken[4:]))


class Rediscovery(PackageCase):
    """A change of a part of the package, or of ProbeKit, that every probe the list holds
    reaches: the run finds them again in about as many builds as the compiler's batches they
    fill, under the stand-in that batches as the Swift driver does, and ends with what a run
    from nothing ends with."""

    MODE = "batches 8 2"
    BROKEN = ["Alpha/Area/broken%02d" % index for index in range(40)]
    WAITS = ["Alpha/Area/waits%d" % index for index in range(3)]
    OTHER = ["Other/Area/broken%d" % index for index in range(10)]
    FINE = ["Other/Area/fine%03d" % index for index in range(150)]
    PASSING = FINE[:5]

    def setUp(self):
        super().setUp()
        for identifier in self.BROKEN + self.OTHER:
            self.tree.probe(identifier, extra="DOES_NOT_COMPILE")
        for identifier in self.WAITS:
            self.tree.probe(identifier, extra="NEEDS_FILE Sources/Alpha/Api.swift")
            self.tree.golden(identifier)
        for identifier in self.FINE:
            self.tree.probe(identifier)
        for identifier in self.PASSING + self.BROKEN[:2]:
            self.tree.golden(identifier)
        self.tree.mode("gateway", self.MODE)
        self.run_printing()
        self.assertEqual(self.list(), (sorted(self.BROKEN + self.OTHER + self.WAITS), []))

    def record(self):
        """Every result document, the list of probes that do not compile, and STATUS.json and
        the list of passing probes the comparator writes of them."""
        report = judge.run(self.tree.root, results_dir=self.tree.path(".build", "conform", "conformance", "holdout", "results"), write=True)
        written = {}
        for parts in (judge.STATUS_FILE, judge.PASSING_FILES[judge.PUBLIC]):
            with open(self.tree.path(*parts)) as f:
                written["/".join(parts)] = f.read()
        everyone = self.BROKEN + self.WAITS + self.OTHER + self.FINE
        return {identifier: self.tree.result(identifier) for identifier in everyone}, self.list(), written, len(report.entries)

    def assertAsFromNothing(self, changed, calls, tried, ahead):
        """The run after `changed` asked for `calls` builds and stages the `tried` probes first
        until all `ahead` of them are named, and its record is that of a run from nothing."""
        self.assertEqual(calls[0], (sorted(tried), self.FINE))
        self.assertEqual(len(calls), ahead)
        found = self.record()
        self.assertEqual(found[1], (sorted(set(self.BROKEN + self.OTHER + self.WAITS) - (set(self.WAITS) if changed == "Sources/Alpha/Api.swift" else set())), []))
        os.unlink(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json"))
        self.run_printing()
        self.assertEqual(self.record(), found)

    def test_a_change_of_one_file_of_a_part_ends_in_two_builds(self):
        self.change("Sources/Alpha/Api.swift")
        calls, printed = self.run_printing(max_builds=1)
        # The 43 probes of Alpha fill the first two batches of 23 of the build of all: one
        # failed build names the 40 that do not compile, and the next succeeds.
        self.assertIn("conform: 43 probes that an earlier run left out are staged first from the first build on\n", printed)
        self.assertEqual(calls[1], (self.WAITS, self.FINE))
        self.assertAsFromNothing("Sources/Alpha/Api.swift", calls, self.BROKEN + self.WAITS, 2)
        self.assertEqual(self.statuses(self.WAITS + self.BROKEN[:1]), dict({identifier: "ok" for identifier in self.WAITS}, **{self.BROKEN[0]: "build_error"}))

    def test_a_change_of_probekit_ends_in_three_builds(self):
        self.change("conformance/ProbeKit/Sources/Recorder.swift")
        calls, printed = self.run_printing(max_builds=2)
        self.assertIn("conform: 53 probes that an earlier run left out are staged first from the first build on\n", printed)
        self.assertAsFromNothing("conformance/ProbeKit/Sources/Recorder.swift", calls, self.BROKEN + self.WAITS + self.OTHER, 3)


class Seconds(PackageCase):
    """The seconds of the budget run from the first build asked for, through every build."""

    def stopped(self, **attributes):
        with self.assertRaises(runner.Stop) as caught:
            self.run_printing(**attributes)
        return caught.exception

    def test_the_build_that_succeeds_is_not_stopped_for_the_time_it_takes(self):
        """The build that ends the run is the last one asked for: however long it takes on a
        large tree, nothing is asked for after it and the seconds stop nothing."""
        for index in range(2):
            self.tree.probe("Other/Area/broken%d" % index, extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")
        self.tree.mode("gateway", "first-error")
        # The clock is read as each build is asked for; the third build then takes any time.
        times = iter((0.0, 100.0, 200.0))
        calls, printed = self.run_printing(max_build_seconds=250, clock=lambda: next(times))
        self.assertEqual((len(calls), printed.count("\n")), (3, 2))
        self.assertEqual(self.statuses(["Other/Area/fine"]), {"Other/Area/fine": "ok"})
        self.assertEqual(list(times), [])

    def test_builds_that_fail_past_the_seconds_stop_the_run(self):
        for index in range(4):
            self.tree.probe("Other/Area/broken%d" % index, extra="DOES_NOT_COMPILE")
        self.tree.mode("gateway", "first-error")
        times = iter((0.0, 100.0, 251.0))
        stop = self.stopped(max_build_seconds=250, clock=lambda: next(times))
        self.assertIn("the build still fails after 1 builds of parts and 1 of the search in 251 seconds, with 2 of the 4 probes", stop.message)
        self.assertIn("for none after 250 seconds", stop.message)
        self.assertEqual(len(self.tree.gateway_calls()), 2)

    def test_a_search_by_halving_whose_builds_succeed_slowly_is_stopped(self):
        """Three probes break the build outside their source. A build of the search that
        succeeds takes 100000 seconds and one that fails 10: no build of all has succeeded, so
        the run has not got on, and it is stopped at the first build asked for after its seconds."""
        for index in range(3):
            self.tree.probe("Other/Area/breaks%d" % index, extra="// UNPLACED Host%d" % index)
        for index in range(4):
            self.tree.probe("Other/Area/fine%d" % index)
        # Without a limit of seconds the run needs these builds, some of which succeed.
        needed, _ = self.run_printing()
        self.assertGreater(len(needed), 6)
        os.unlink(self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json"))
        before = len(self.tree.gateway_calls())
        # The first build of all fails (10 seconds), the build of the runner's own probes
        # succeeds (100000): the next build asked for is past the 250 seconds.
        times = iter((0.0, 10.0, 100010.0))
        stop = self.stopped(max_build_seconds=250, clock=lambda: next(times))
        self.assertEqual(len(self.tree.gateway_calls()) - before, 2)
        self.assertEqual([staged(call) for call in self.tree.gateway_calls()[before:]], needed[:2])
        self.assertEqual(needed[1], ([], []))
        self.assertIn("the build still fails after 1 builds of parts and 1 of the search in 100010 seconds, with 0 of the 7 probes", stop.message)
        self.assertEqual(list(times), [])
        # The failed builds alone (10 seconds each) come to less than the 250 seconds.
        self.assertLess(10 * len(needed), 250)


class Kinds(PackageCase):
    """What a run of one kind of build left is read by no run of the other (harness/build-kinds.md)."""

    PROBES = ["Other/Area/broken", "Other/Area/fine"]

    def setUp(self):
        super().setUp()
        self.tree.probe("Other/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")

    def run_as(self, kind):
        with unittest.mock.patch.dict(os.environ, NASHI_BUILD_KIND=kind):
            return self.run_printing()[0]

    def kind_of_the_results(self):
        with open(self.tree.path(".build", "conform", "conformance", "holdout", "results-kind")) as f:
            return f.read()

    def assertBuiltAgain(self, first, second):
        from_nothing = [([], self.PROBES), ([], ["Other/Area/fine"])]
        self.assertEqual(self.run_as(first), from_nothing)
        # Its own kind leaves it out at no build.
        self.assertEqual(self.run_as(first), [([], ["Other/Area/fine"])])
        self.assertEqual(self.run_as(second), from_nothing)
        self.assertEqual(self.kind_of_the_results(), second)

    def test_what_a_work_run_found_not_to_compile_the_full_run_builds(self):
        self.assertBuiltAgain("work", "full")

    def test_what_a_full_run_found_not_to_compile_the_work_run_builds(self):
        self.assertBuiltAgain("full", "work")

    def test_a_run_of_the_other_kind_begins_with_no_result_of_this_one(self):
        self.run_as("work")
        stale = self.tree.path(".build", "conform", "results", "Other", "Area", "stale.json")
        with open(stale, "w") as f:
            f.write("{}")
        self.run_as("work")
        self.assertTrue(os.path.exists(stale))
        self.run_as("full")
        self.assertFalse(os.path.exists(stale))


class Format(PackageCase):
    def cache(self):
        return self.tree.path(".build", "conform", "conformance", "holdout", "excluded.json")

    def test_a_list_of_the_format_before_is_read_as_one_whose_probes_have_changed(self):
        self.tree.probe("Other/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/waits", extra="NEEDS_FILE Sources/Alpha/Api.swift")
        self.tree.probe("Other/Area/fine")
        self.run_printing()
        with open(self.cache()) as f:
            kept = json.load(f)
        self.assertEqual(kept["cache"], 3)
        self.assertRegex(kept["sources"], r"\A[0-9a-f]{64}\Z")
        former = {name: value for name, value in kept.items() if name != "sources"}
        former["cache"] = 2
        with open(self.cache(), "w") as f:
            json.dump(former, f)
        # Nothing says that the probes are as they were, so the entries are staged once.
        self.tree.write("Sources/Alpha/Api.swift", "// SPDX-License-Identifier: Apache-2.0\n")
        calls, printed = self.run_printing()
        self.assertNotIn("ignored", printed)
        # The one that names what has changed is tried until a build names it, and none does.
        self.assertEqual(calls, [([], ["Other/Area/broken", "Other/Area/fine", "Other/Area/waits"]), (["Other/Area/waits"], ["Other/Area/fine"])])
        self.assertEqual(self.statuses(["Other/Area/waits"]), {"Other/Area/waits": "ok"})
        with open(self.cache()) as f:
            self.assertEqual(json.load(f)["cache"], 3)

    def test_a_list_that_states_a_format_and_has_the_members_of_another_is_ignored(self):
        self.tree.probe("Other/Area/broken", extra="DOES_NOT_COMPILE")
        self.tree.probe("Other/Area/fine")
        self.run_printing()
        with open(self.cache()) as f:
            kept = json.load(f)
        for other in (dict(kept, cache=2), {name: value for name, value in kept.items() if name != "sources"}, dict(kept, sources=3), dict(kept, sources=None)):
            with open(self.cache(), "w") as f:
                json.dump(other, f)
            calls, printed = self.run_printing()
            self.assertIn("conform: the list of probes that do not build is not in the runner's format; it is ignored and written again\n", printed)
            self.assertEqual(len(calls), 2)


class Repository(unittest.TestCase):
    """The repository's own manifest gives the runner the targets it goes by."""

    def test_the_stage_of_the_repository_depends_on_the_framework_modules_and_probekit(self):
        here = runner.Runner(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            targets = here.stage_targets()
        self.assertEqual(printed.getvalue(), "")
        self.assertLessEqual({"ProbeKit"} | set(runner.SELF_MODULES), set(targets))
        self.assertNotIn("ProbeStage", targets)
        self.assertEqual(targets["ProbeKit"][0], os.path.join(here.root, "conformance", "ProbeKit", "Sources"))
        for module in runner.SELF_MODULES:
            self.assertEqual(targets[module][0], os.path.join(here.root, "Sources", module))
        # ProbeKit is named by the generated files of the stage, and so is of every probe.
        self.assertIn(b"ProbeKit", runner.STAGED.encode())


if __name__ == "__main__":
    unittest.main()
