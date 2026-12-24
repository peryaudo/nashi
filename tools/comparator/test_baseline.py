# SPDX-License-Identifier: Apache-2.0
"""Tests of the gate of a baseline area (PROMPT.md §7.6, tools/comparator/README.md
"Modes"): what opens and closes it, when the request is refused, that the gate without --baseline
is what it was, and that a plain run records FAIL and TRAP as such and never as passing.

Every tree has a real Package.swift, and the targets are read from it by the real
`swift package dump-package`, as the gate reads them."""
import json
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge  # noqa: E402
from test_conform import CONFORM, GATE, HOLDOUT, PUBLIC, SECRET, ZERO, Case, Tree  # noqa: E402

BASELINE = ("--gate", "--holdout", "--baseline", "--filter", "M/A")
OPEN, CLOSED = "conform: baseline gate open", "conform: baseline gate closed"
REFUSED = "--baseline is refused: Package.swift has a target named M"
# Ways a Linux run can end without passing while its result document is there and well-formed.
OBSERVED = (dict(actual=2), dict(status="trap"), dict(status="build_error", detail="error: no member"),
            dict(status="crash"), dict(status="timeout"))


def manifest(*targets):
    """A Package.swift declaring these targets; a target is its declaration in Swift."""
    return ("// swift-tools-version:6.0\nimport PackageDescription\n\nlet package = Package(\n    name: \"Fixture\",\n    targets: [\n%s    ]\n)\n"
            % "".join("        %s,\n" % target for target in targets))


OTHER = '.target(name: "NashiRuntime")'


class Baseline(Case):
    def setUp(self):
        super().setUp()
        self.package(OTHER)
        for index in range(10):
            self.tree.probe("M/A/p%d" % index)
            self.tree.probe("M/A/h%d" % index, HOLDOUT)

    def package(self, *targets):
        self.tree.write(self.tree.path("Package.swift"), manifest(*targets))

    def gate(self, *args):
        return self.tree.conform(*(args or BASELINE))

    def opened(self):
        code, out = self.gate()
        self.assertEqual(code, 0, out)
        self.assertIn(OPEN, out)
        self.assertNotIn("GATE ", out)
        return out

    def closed(self, expect):
        code, out = self.gate()
        self.assertEqual(code, 1, out)
        self.assertIn("GATE " + expect, out)
        self.assertIn(CLOSED, out)
        self.assertNotIn(OPEN, out)
        return out

    def refused(self, expect, *args):
        code, out = self.gate(*args)
        self.assertEqual(code, 2, out)
        self.assertIn(expect, out)
        self.assertNotIn("gate open", out)
        self.assertNotIn("gate closed", out)
        return out


class NamedGaps(Baseline):
    def test_named_gaps_open_a_gate_the_first_difference_alone_closes(self):
        for index in range(3):
            self.tree.probe("M/A/p%d" % index, actual=2)
        self.closed("M/A: the public and holdout pass rates differ by more than 10 points")
        self.tree.write(self.tree.path("docs", "known-gaps", "M", "A.md"), "- `p0` `p1` `p2` wait.\n")
        self.opened()


class Opens(Baseline):
    def test_open_when_everything_passes(self):
        self.opened()

    def test_fail_and_trap_do_not_close_it_and_are_reported_as_what_they_are(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/p2", status="trap", trap="IndexSet.shift(startingAt:by:)")
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        self.tree.probe("M/A/h2", HOLDOUT, status="trap")
        out = self.opened()
        self.assertIn("FAIL M/A/p1\n", out)
        self.assertIn("TRAP M/A/p2\n", out)
        self.assertIn("unimplemented: \"IndexSet.shift(startingAt:by:)\"", out)
        self.assertIn("M/A: public 8/10 PASS (1 FAIL, 1 TRAP); holdout 8/10 PASS (1 FAIL, 1 TRAP)", out)
        self.assertNotIn("M/A/h", out)
        # The same tree does not pass the gate without --baseline (PROMPT.md §4.2, §7.4).
        code, out = self.tree.conform(*GATE)
        self.assertEqual(code, 1, out)
        self.assertIn("GATE M/A: 2 public and 2 holdout probes do not pass", out)
        self.assertIn("conform: gate closed", out)

    def test_every_way_a_run_that_was_seen_can_end_leaves_it_open(self):
        for change in OBSERVED:
            with self.subTest(change=change):
                self.tree.probe("M/A/p1", **change)
                self.tree.probe("M/A/h1", HOLDOUT, **change)
                self.opened()

    def test_json_says_that_the_gate_was_the_baseline_one(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        code, document = self.tree.json(*BASELINE)
        self.assertEqual((code, document["ok"], document["baseline"], document["gate"], document["mode"]), (0, True, True, [], "gate"))
        self.assertEqual([(p["id"], p["result"]) for p in document["probes"] if p["result"] != judge.PASS], [("M/A/p1", judge.FAIL)])
        code, document = self.tree.json(*GATE)
        self.assertEqual((code, document["ok"], document["baseline"]), (1, False, False))

    def test_quarantined_probes_need_neither_a_golden_nor_a_result(self):
        self.tree.probe("M/A/p1", golden=None, actual=None)
        self.tree.probe("M/A/h1", HOLDOUT, golden=None, actual=None)
        self.tree.quarantine("M/A/p1", "M/A/h1")
        self.opened()

    def test_what_other_areas_lack_does_not_close_it(self):
        self.tree.probe("M/B/p", golden=None)
        self.tree.probe("M/B/h", HOLDOUT, actual=None)
        self.tree.probe("M/AB/p", golden=None)
        self.opened()

    def test_it_writes_nothing(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        before = self.tree.files()
        self.opened()
        self.assertEqual(self.tree.files(), before)
        self.tree.probe("M/A/p2", golden=None)
        before = self.tree.files()
        self.closed("M/A: 1 public and 0 holdout probes have no golden")
        self.assertEqual(self.tree.files(), before)
        self.package('.target(name: "M")')
        before = self.tree.files()
        self.refused(REFUSED)
        self.assertEqual(self.tree.files(), before)
        self.assertEqual(sorted(os.listdir(self.tree.root)), [".build", "Package.swift", "conformance"])
        self.assertEqual(os.listdir(self.tree.path(".build")), ["conform"])


class Closes(Baseline):
    def test_a_probe_without_a_golden_closes_it(self):
        for kind, name, counts in ((PUBLIC, "M/A/p1", "1 public and 0 holdout"), (HOLDOUT, "M/A/" + SECRET, "0 public and 1 holdout")):
            with self.subTest(kind=kind):
                self.tree.probe(name, kind, golden=None)
                out = self.closed("M/A: %s probes have no golden (NO_GOLDEN); they need an oracle run" % counts)
                self.assertNotIn(SECRET, out)
                self.tree.probe(name, kind)
                self.opened()

    def test_a_golden_of_another_version_of_the_source_closes_it(self):
        self.tree.write(self.tree.source("M/A/p1"), "// changed after the oracle ran\n")
        self.tree.document(self.tree.result_path("M/A/p1"), "M/A/p1", records=[{"key": "v", "kind": "value", "value": 1}])
        out = self.closed("M/A: 1 public and 0 holdout probes have no golden (NO_GOLDEN)")
        self.assertIn("NO_GOLDEN M/A/p1", out)

    def test_a_probe_without_a_linux_result_closes_it(self):
        for kind, name, counts in ((PUBLIC, "M/A/p1", "1 public and 0 holdout"), (HOLDOUT, "M/A/" + SECRET, "0 public and 1 holdout")):
            with self.subTest(kind=kind):
                self.tree.probe(name, kind, actual=None)
                out = self.closed("M/A: %s probes have a golden or a Linux result that is missing or unusable" % counts)
                self.assertNotIn(SECRET, out)
                self.tree.probe(name, kind)
                self.opened()

    def test_a_result_or_a_golden_that_is_unusable_closes_it(self):
        expect = "M/A: 1 public and 0 holdout probes have a golden or a Linux result that is missing or unusable"
        breakages = {
            "a result that is not JSON": lambda: self.tree.write(self.tree.result_path("M/A/p1"), "{"),
            "a result of another version of the source": lambda: self.tree.edit(self.tree.result_path("M/A/p1"), source_sha256="0" * 64),
            "a result that names another probe": lambda: self.tree.edit(self.tree.result_path("M/A/p1"), probe="M/A/p2"),
            "a trap without the API": lambda: self.tree.edit(self.tree.result_path("M/A/p1"), remove=("trap",), status="trap"),
            "a result that is a directory": lambda: (os.remove(self.tree.result_path("M/A/p1")), os.mkdir(self.tree.result_path("M/A/p1"))),
            "a golden that is not JSON": lambda: self.tree.write(self.tree.golden_path("M/A/p1"), "{"),
            "a golden without records": lambda: self.tree.edit(self.tree.golden_path("M/A/p1"), records=[]),
            "a golden of a run that trapped": lambda: self.tree.edit(self.tree.golden_path("M/A/p1"), status="trap", trap="x"),
            "a golden that is a symbolic link": lambda: (os.rename(self.tree.golden_path("M/A/p1"), self.tree.path("kept.json")),
                                                         os.symlink(self.tree.path("kept.json"), self.tree.golden_path("M/A/p1"))),
        }
        for what, damage in breakages.items():
            with tempfile.TemporaryDirectory() as directory, self.subTest(what=what):
                self.tree = Tree(directory)
                self.package(OTHER)
                for index in range(10):
                    self.tree.probe("M/A/p%d" % index)
                    self.tree.probe("M/A/h%d" % index, HOLDOUT)
                self.opened()
                damage()
                out = self.closed(expect)
                self.assertIn("FAIL M/A/p1", out)

    def test_a_set_without_probes_closes_it(self):
        code, out = self.gate("--gate", "--holdout", "--baseline", "--filter", "M/Z")
        self.assertEqual(code, 1, out)
        self.assertIn("GATE M/Z: there is no public probe", out)
        self.assertIn("GATE M/Z: there is no holdout probe", out)
        self.assertIn(CLOSED, out)
        for index in range(10):
            os.remove(self.tree.source("M/A/h%d" % index, HOLDOUT))
        self.closed("M/A: there is no holdout probe")

    def test_a_set_that_is_all_quarantined_closes_it(self):
        self.tree.quarantine(*("M/A/h%d" % index for index in range(10)))
        self.closed("M/A: no holdout probe was judged; all of them are quarantined")

    def test_pass_rates_more_than_ten_points_apart_close_it(self):
        for index in (1, 2):
            self.tree.probe("M/A/p%d" % index, actual=2)
        for index in (1, 2, 3):
            self.tree.probe("M/A/h%d" % index, HOLDOUT, actual=2)
        self.opened()                                                   # 80% and 70%
        self.tree.probe("M/A/h4", HOLDOUT, status="trap")
        self.closed("M/A: the public and holdout pass rates differ by more than 10 points")   # 80% and 60%
        self.tree.probe("M/A/p3", status="trap")
        self.opened()                                                   # 70% and 60%
        for index in range(10):
            self.tree.probe("M/A/p%d" % index)
        for index in range(2):
            self.tree.probe("M/A/h%d" % index, HOLDOUT)
        self.closed("M/A: the public and holdout pass rates differ by more than 10 points")   # 100% and 80%

    def test_the_ratchet_closes_it_in_the_area_and_anywhere_else(self):
        self.tree.listing(PUBLIC, ["M/A/p1"])
        self.opened()
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        out = self.closed("the ratchet is violated in: M/A")
        self.assertIn("RATCHET M/A/p1 is listed in PASSING.txt and is now FAIL", out)
        self.tree.listing(PUBLIC, [])
        self.opened()
        self.tree.probe("N/Z/p", status="trap")
        self.tree.listing(PUBLIC, ["N/Z/p"])
        self.closed("the ratchet is violated in: N/Z")
        self.tree.listing(PUBLIC, [])
        self.tree.listing(HOLDOUT, ["M/A/h1"])
        self.closed("the ratchet is violated in: M/A")


class Refuses(Baseline):
    def test_a_module_with_a_target_of_any_kind_is_refused(self):
        for target in ('.target(name: "M")', '.testTarget(name: "M")', '.executableTarget(name: "M")',
                       '.target(name: "M", path: "Sources/Elsewhere")', '.target(name: ["M"].joined())'):
            with self.subTest(target=target):
                self.package(OTHER, target)
                out = self.refused(REFUSED)
                self.assertIn("M/A is judged by the gate without --baseline (--baseline is refused for a module that has a target there)", out)

    def test_it_is_refused_whatever_the_probes_would_say(self):
        self.package('.target(name: "M")')
        self.tree.probe("M/A/p1", golden=None)
        self.refused(REFUSED)
        with self.assertRaises(judge.ConformError) as raised:
            judge.run(self.tree.root, prefix="M/A", holdout=True, mode="gate", baseline=True, write=False)
        self.assertIn(REFUSED, str(raised.exception))

    def test_nashi_target_frameworks_refuse_baseline(self):
        for module in ("CoreGraphics", "ImageIO", "CoreFoundation", "QuartzCore", "UIKit", "CoreText", "SwiftUI", "SwiftData", "UserNotifications", "AVFAudio",
                       "AVFoundation", "Network", "Security", "CryptoKit", "DeviceCheck", "CoreImage", "Symbols", "NashiHost", "nashi"):
            with self.subTest(module=module):
                with self.assertRaisesRegex(judge.ConformError, f"{module} is built for the Nashi target"):
                    judge.check_baseline(self.tree.root, f"{module}/A")

    def test_a_target_of_another_name_refuses_nothing(self):
        # Neither a name in another letter case, nor a longer one, nor one that only a comment
        # or a product spells: the module of the area is M.
        self.tree.write(self.tree.path("Package.swift"),
                        manifest('.target(name: "m")', '.target(name: "MA")', '.target(name: "A")').replace(
                            "    targets: [", '    products: [.library(name: "M", targets: ["m"])],\n    // .target(name: "M"),\n    targets: ['))
        self.opened()

    def test_the_gate_without_baseline_does_not_look_at_the_manifest(self):
        for write in (lambda: self.package('.target(name: "M")'), lambda: os.remove(self.tree.path("Package.swift")),
                      lambda: self.tree.write(self.tree.path("Package.swift"), "this is not a manifest\n")):
            write()
            code, out = self.tree.conform(*GATE)
            self.assertEqual(code, 0, out)
            self.assertIn("conform: gate open", out)
            self.assertNotIn("baseline", out)

    def test_a_manifest_that_is_missing_is_refused(self):
        os.remove(self.tree.path("Package.swift"))
        self.refused("there is no Package.swift")

    def test_a_manifest_above_the_tree_is_not_taken_for_its_own(self):
        with tempfile.TemporaryDirectory() as outer:
            with open(os.path.join(outer, "Package.swift"), "w") as f:
                f.write(manifest(OTHER))
            inner = Tree(os.path.join(outer, "inner"))
            inner.probe("M/A/p")
            inner.probe("M/A/h", HOLDOUT)
            code, out = inner.conform(*BASELINE)
            self.assertEqual(code, 2, out)
            self.assertIn("there is no Package.swift", out)

    def test_a_manifest_that_is_not_a_regular_file_is_refused_unopened(self):
        path = self.tree.path("Package.swift")
        real = self.tree.path("Real.swift")
        os.rename(path, real)
        os.symlink(real, path)
        self.refused("Package.swift cannot be read: it is a symbolic link, not a regular file")
        os.remove(path)
        os.symlink(self.tree.path("gone"), path)
        self.refused("Package.swift cannot be read: it is a symbolic link, not a regular file")
        os.remove(path)
        os.mkdir(path)
        self.refused("Package.swift cannot be read: it is a directory, not a regular file")
        os.rmdir(path)
        os.mkfifo(path)
        self.refused("Package.swift cannot be read: it is a FIFO, not a regular file")

    def test_a_manifest_swiftpm_does_not_take_is_refused(self):
        self.tree.write(self.tree.path("Package.swift"), manifest(OTHER) + "this is not Swift (\n")
        self.refused("swift package dump-package failed on Package.swift with status 1")
        self.tree.write(self.tree.path("Package.swift"), "")
        self.refused("swift package dump-package failed on Package.swift")

    def test_without_swift_the_request_is_refused_and_not_let_through(self):
        with tempfile.TemporaryDirectory() as empty:
            env = dict(os.environ, PATH=empty, NASHI_TOOLCHAIN_DIR=empty)
            proc = subprocess.run([sys.executable, "-B", CONFORM, "--root", self.tree.root] + list(BASELINE), text=True, capture_output=True, env=env)
        self.assertEqual(proc.returncode, 2, proc.stdout + proc.stderr)
        self.assertIn("swift is neither on PATH nor at the pinned toolchain", proc.stderr)
        self.assertNotIn("gate", proc.stdout)

    def test_baseline_belongs_to_the_gate_of_one_area_with_its_holdout(self):
        for args in (("--baseline",), ("--baseline", "--filter", "M/A"), ("--baseline", "--holdout", "--filter", "M/A"),
                     ("--baseline", "--ratchet"), ("--baseline", "--gate", "--filter", "M/A")):
            with self.subTest(args=args):
                self.refused("--baseline belongs to the gate only", *args)
        for args in (("--gate", "--holdout", "--baseline"), ("--gate", "--holdout", "--baseline", "--filter", "M"),
                     ("--gate", "--holdout", "--baseline", "--filter", "M/A/p1"), ("--gate", "--holdout", "--baseline", "--filter", "M/A/p1/x")):
            with self.subTest(args=args):
                self.refused("the baseline gate judges one area including its holdout", *args)
        for options in (dict(mode="plain"), dict(mode="ratchet", prefix=None), dict(mode="gate", baseline="yes"), dict(mode="gate", baseline=1)):
            with self.subTest(options=options), self.assertRaises(judge.ConformError):
                judge.run(self.tree.root, **dict(dict(prefix="M/A", holdout=True, write=False, baseline=True), **options))
        self.assertEqual(self.tree.listed(), None, "no refused request wrote a list")


class Records(Baseline):
    """FAIL and TRAP behind an open baseline gate are recorded as such by the run that records."""

    def setUp(self):
        super().setUp()
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/p2", status="trap")
        self.tree.probe("M/A/p3", status="build_error", detail="error: value of type 'IndexSet' has no member")
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        self.tree.probe("M/A/h2", HOLDOUT, status="trap")
        self.tree.probe("M/A/h3", HOLDOUT, status="crash")

    def test_status_json_counts_them_as_fail_and_trap_and_the_lists_leave_them_out(self):
        self.opened()
        code, out = self.tree.conform("--holdout", "--filter", "M/A")
        self.assertEqual(code, 1, out)
        counts = dict(ZERO, total=10, fail=2, trap=1, **{"pass": 7})
        status = self.tree.status()
        self.assertEqual(status["modules"]["M"]["areas"]["A"], {"public": counts, "holdout": counts})
        self.assertEqual(status["total"], counts)
        self.assertEqual(status["holdout_total"], counts)
        failing = {1, 2, 3}
        self.assertEqual(self.tree.listed(PUBLIC), sorted("M/A/p%d" % index for index in range(10) if index not in failing))
        self.assertEqual(self.tree.listed(HOLDOUT), sorted("M/A/h%d" % index for index in range(10) if index not in failing))
        self.opened()

    def test_what_was_recorded_as_passing_is_held_by_the_ratchet_afterwards(self):
        self.tree.conform("--holdout", "--filter", "M/A")
        self.opened()
        self.tree.probe("M/A/p4", actual=2)
        self.tree.probe("M/A/h4", HOLDOUT, actual=2)
        self.closed("the ratchet is violated in: M/A")
        code, out = self.tree.conform("--ratchet")
        self.assertEqual(code, 1, out)

    def test_a_failing_probe_enters_the_list_only_by_passing(self):
        self.tree.conform("--holdout", "--filter", "M/A")
        self.assertNotIn("M/A/p1", self.tree.listed(PUBLIC))
        self.tree.probe("M/A/p1")
        self.tree.conform("--holdout", "--filter", "M/A")
        self.assertIn("M/A/p1", self.tree.listed(PUBLIC))
        self.assertNotIn("M/A/p2", self.tree.listed(PUBLIC))
        self.assertEqual(self.tree.status()["modules"]["M"]["areas"]["A"]["public"], dict(ZERO, total=10, fail=1, trap=1, **{"pass": 8}))


class ReadByAreaLoop(Baseline):
    """What harness/flows/area.py has its helpers take from a plain run over a baseline
    area (harness/tests/test_workflow_merge.py holds the workflow to the same two commands)."""

    def test_the_counts_of_an_earlier_run_are_in_the_json_of_a_plain_run(self):
        self.tree.probe("M/A/p1", golden=None)
        self.tree.probe("M/A/p2", actual=2)
        self.tree.probe("M/A/h1", HOLDOUT, golden=None)
        self.tree.probe("M/A/h2", HOLDOUT, golden=None)
        before = self.tree.files()
        code, document = self.tree.json("--holdout", "--no-write", "--filter", "M/A")
        self.assertEqual(code, 1)
        area = document["areas"]["M/A"]
        self.assertEqual((area["public"]["total"], area["public"]["no_golden"], area["holdout"]["total"], area["holdout"]["no_golden"]), (10, 1, 10, 2))
        self.assertEqual(self.tree.files(), before)
        code, document = self.tree.json("--holdout", "--no-write", "--filter", "M/Z")
        self.assertEqual((code, document["areas"]), (1, {}))

    def test_the_failing_public_probes_are_the_lines_that_start_with_fail_or_trap(self):
        self.tree.probe("M/A/p1", actual=2)
        self.tree.probe("M/A/p2", status="trap")
        self.tree.probe("M/A/p3", status="build_error", detail="FAIL M/A/not_a_probe\nTRAP M/A/neither")
        self.tree.probe("M/A/h1", HOLDOUT, actual=2)
        before = self.tree.files()
        code, out = self.tree.conform("--no-write", "--filter", "M/A")
        self.assertEqual(code, 1, out)
        named = [line.split(" ", 1)[1] for line in out.split("\n") if line.startswith(("FAIL ", "TRAP "))]
        self.assertEqual(named, ["M/A/p1", "M/A/p2", "M/A/p3"])
        self.assertEqual(self.tree.files(), before)
        for index in (1, 2, 3):
            self.tree.probe("M/A/p%d" % index)
        code, out = self.tree.conform("--no-write", "--filter", "M/A")
        self.assertEqual(code, 0, out)
        self.assertEqual([line for line in out.split("\n") if line.startswith(("FAIL ", "TRAP "))], [])


class Manifest(unittest.TestCase):
    def test_the_targets_are_those_swiftpm_reads(self):
        with tempfile.TemporaryDirectory() as directory:
            with open(os.path.join(directory, "Package.swift"), "w") as f:
                f.write(manifest('.target(name: "One")', '.testTarget(name: "OneTests", dependencies: ["One"])',
                                 '.executableTarget(name: ["T", "wo"].joined())'))
            self.assertEqual(judge.package_targets(directory), {"One", "OneTests", "Two"})
            self.assertEqual(os.listdir(directory), ["Package.swift"], "the manifest is read without leaving a build directory beside it")

    def test_the_manifest_of_the_repository_is_read(self):
        root = os.path.dirname(os.path.dirname(HERE))
        before = set(os.listdir(root))
        self.assertIn("NashiRuntime", judge.package_targets(root))
        self.assertEqual(set(os.listdir(root)), before)


if __name__ == "__main__":
    unittest.main()
