# SPDX-License-Identifier: Apache-2.0
"""Tests of the type-check before the first build of a part and of the parts whose probes several
hosts run (README.md, "At once"), against the stand-ins of test_at_once.py and the frontend of
test_settles.py.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import io
import json
import os
import shutil
import sys
import tempfile
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
import test_at_once as at_once  # noqa: E402
import test_runner as stand  # noqa: E402
import test_settles as settles  # noqa: E402

# Answers --typecheck-job as tools/build does: a frontend job of the stage's sources.
# `job.mode` `none` gives no job, `garbage` no answer.
JOB = r'''
if "--typecheck-job" in sys.argv:
    slot = int(sys.argv[sys.argv.index("--slot") + 1]) if "--slot" in sys.argv else None
    kind = sys.argv[sys.argv.index("--stage") + 1]
    mode = open(os.path.join(root, "job.mode")).read().strip() if os.path.exists(os.path.join(root, "job.mode")) else ""
    package_stage = ("conformance", "ProbeKit", "Linux", "Stage")
    if slot is None:
        parts = package_stage if kind == "toolchain" else (".build", "nashi-target", "stage")
    else:
        home = (".build", "stages", str(slot))
        parts = home + (("package",) + package_stage if kind == "toolchain" else ("target", "stage"))
    base = os.path.join(root, *parts)
    swift = sorted(os.path.join(at, name) for at, _, names in os.walk(base) for name in names if name.endswith(".swift"))
    with open(os.path.join(root, "job.calls"), "a") as f:
        f.write(json.dumps([kind, slot]) + "\n")
    if mode == "garbage":
        print("not json")
        sys.exit(0)
    job = None if mode == "none" else [os.path.join(root, "frontend"), "-frontend", "-c", "-primary-file", swift[0]] + swift[1:]
    print(json.dumps({"slot": slot, "build": kind, "job": job}))
    sys.exit(0)
'''


class Case(unittest.TestCase):
    def setUp(self):
        ample = unittest.mock.patch.object(runner, "available_memory", return_value=2 ** 50)
        ample.start()
        self.addCleanup(ample.stop)
        self.made = at_once.tree(self, part_probes=100)
        self.made.write("gateway", at_once.swapped(at_once.GATEWAY, ("root = os.getcwd()\n", "root = os.getcwd()\n" + JOB)))
        self.made.write("target-host.py", at_once.swapped(stand.HOST, ('"host.launches"', '"target.launches"')))
        self.made.write("frontend", settles.FRONTEND)
        os.chmod(self.made.path("frontend"), 0o755)

    def run_target(self, run_options=None, **options):
        one = at_once.new_runner(self.made, True, checks_first=True, **options)
        one.kind = "target"
        errors = io.StringIO()
        with unittest.mock.patch("sys.stderr", errors):
            one.run(**(run_options or {})).close()
        return errors.getvalue()

    def builds(self):
        """The builds of stages so far."""
        return sum(line[0] == "begin" for line in at_once.lines(self.made, "slots.log"))

    def checked(self):
        """The names of the probes each type-check was of, by frontend."""
        if not os.path.exists(self.made.path("frontend.calls")):
            return []
        primaries = []
        for argv in at_once.lines(self.made, "frontend.calls"):
            with open(argv[argv.index("-primary-filelist") + 1]) as f:
                primaries += [os.path.basename(path) for path in f.read().split()]
        os.unlink(self.made.path("frontend.calls"))
        return sorted(primaries)

    def statuses(self, *identifiers):
        return [self.made.document(identifier).get("status", "ok") for identifier in identifiers]


class ChecksFirst(Case):
    def probes(self):
        self.made.probe("Alpha/One/fine")
        self.made.probe("Alpha/One/broken", extra="DOES_NOT_COMPILE")
        self.made.probe("Alpha/One/later", extra="")

    def test_after_a_change_of_another_probe_a_type_check_of_the_recorded_one_leaves_one_build(self):
        self.probes()
        self.run_target()
        self.assertEqual(self.builds(), 2)
        self.assertEqual(self.checked(), [])
        self.made.probe("Alpha/One/later", extra="// changed")
        printed = self.run_target()
        self.assertEqual(self.builds(), 3)
        self.assertEqual(self.checked(), ["probe_Alpha_One_broken.swift"])
        self.assertEqual(self.statuses("Alpha/One/fine", "Alpha/One/broken", "Alpha/One/later"), ["ok", "build_error", "ok"])
        self.assertIn("names 1", printed)
        self.assertIn("conform: part-build: target part 1 (all): build 1, the part's first build, without 1 probes, built", printed)

    def test_preflight_in_toolchain_slots_and_runs_without_a_slot(self):
        self.probes()
        for kind, at_once_mode, pooled, slot in (
            ("toolchain", True, True, 1),
            ("toolchain", False, False, None),
            ("target", False, False, None),
            ("target", True, False, None),
        ):
            with self.subTest(kind=kind, at_once=at_once_mode, pooled=pooled):
                def run():
                    one = at_once.command().AreaRunner(
                        self.made.root, {"Alpha/One"} if kind == "target" else set(), kind == "target",
                        gateway=[self.made.path("gateway")], registry=self.made.runner.registry,
                        limiter=[], at_once=at_once_mode,
                        pool=runner.Pool(self.made.root, 3) if pooled else None,
                    )
                    one.checks_first = True
                    with unittest.mock.patch("sys.stderr", io.StringIO()):
                        one.run(prefix="Alpha/One").close()
                    return one

                self.made.probe("Alpha/One/broken", extra="DOES_NOT_COMPILE // " + str((kind, at_once_mode, pooled)))
                run()
                self.assertEqual(self.statuses("Alpha/One/broken"), ["build_error"])
                self.checked()
                jobs = len(at_once.lines(self.made, "job.calls"))
                bases = len(at_once.lines(self.made, "base.calls"))
                self.made.probe("Alpha/One/later", extra="// changed " + str((kind, at_once_mode, pooled)))
                repaired = run()
                self.assertEqual(repaired.builds, 1)
                self.assertEqual(self.checked(), ["probe_Alpha_One_broken.swift"])
                self.assertEqual(at_once.lines(self.made, "job.calls")[jobs:], [[kind, slot]])
                self.assertEqual(len(at_once.lines(self.made, "base.calls")), bases + 1)
                self.assertEqual(self.statuses("Alpha/One/fine", "Alpha/One/broken", "Alpha/One/later"),
                                 ["ok", "build_error", "ok"])

    def test_nothing_changed_costs_no_type_check_and_one_build(self):
        self.probes()
        self.run_target()
        self.run_target()
        self.assertEqual((self.builds(), self.checked()), (3, []))

    def test_a_recorded_probe_that_compiles_now_is_built_and_run(self):
        self.made.probe("Alpha/One/fine")
        self.made.probe("Alpha/One/needs", extra="NEEDS_API")
        self.run_target()
        self.assertEqual(self.statuses("Alpha/One/needs"), ["build_error"])
        before = self.builds()
        self.made.write("Sources/Api.swift", "// the API\n")
        self.run_target()
        self.assertEqual(self.builds(), before + 1)
        self.assertEqual(self.checked(), ["probe_Alpha_One_needs.swift"])
        self.assertEqual(self.statuses("Alpha/One/needs"), ["ok"])

    def test_an_error_only_a_build_finds_is_found_by_the_build(self):
        self.probes()
        self.run_target()
        before = self.builds()
        self.made.probe("Alpha/One/broken", extra="DOES_NOT_COMPILE AFTER_TYPE_CHECK")
        self.run_target()
        self.assertEqual(self.builds(), before + 2)
        self.assertEqual(self.statuses("Alpha/One/broken"), ["build_error"])

    def test_a_whole_build_finding_survives_a_change_in_another_part(self):
        self.made.part_probes = 4
        for module in ("Alpha", "Beta"):
            self.made.probe(module + "/One/fine")
            self.made.probe(module + "/One/broken", extra="// UNPLACED Stage")
            self.made.probe(module + "/One/other")
        self.run_target()
        before = self.builds()
        self.made.probe("Alpha/One/other", extra="// changed")
        printed = self.run_target()
        beta_builds = [line for line in printed.splitlines()
                       if line.startswith("conform: part-build: target part 2 (Beta):")]
        self.assertEqual(len(beta_builds), 1)
        self.assertIn("without 1 probes, built", beta_builds[0])
        self.assertGreater(self.builds(), before)
        self.assertEqual(self.statuses("Beta/One/broken", "Beta/One/other"), ["build_error", "ok"])
        self.assertNotIn("probe_Beta_One_broken.swift", self.checked())

    def test_without_a_job_the_builds_find_it_as_before(self):
        self.probes()
        self.run_target()
        before = self.builds()
        self.made.write("job.mode", "none")
        self.made.probe("Alpha/One/later", extra="// changed")
        self.run_target()
        self.assertEqual((self.builds(), self.checked()), (before + 2, []))
        self.assertEqual(self.statuses("Alpha/One/broken"), ["build_error"])

    def test_an_answer_that_is_no_job_stops_the_run(self):
        self.probes()
        self.run_target()
        self.made.write("job.mode", "garbage")
        self.made.probe("Alpha/One/later", extra="// changed")
        with self.assertRaisesRegex(runner.Stop, "is not JSON"):
            self.run_target()


class Divided(Case):
    NAMES = ["Alpha/One/p%02d" % index for index in range(12)]

    def shared(self, seconds, phase):
        directory = tempfile.mkdtemp(prefix="nashi-times-")
        self.addCleanup(shutil.rmtree, directory, True)
        made = runner.Shared(directory, "target")
        made.keep_times(seconds, phase)
        return made

    def launched(self):
        """The probes of each launch of the run's host that runs probes of the tree."""
        launches = []
        for line in at_once.lines(self.made, "target.launches"):
            names = [word.split(" ")[1] for word in line["plan"] if word.startswith("probe Alpha/")]
            if names:
                launches.append(names)
        os.unlink(self.made.path("target.launches"))
        return launches

    def probes(self):
        for name in self.NAMES:
            self.made.probe(name)
        self.made.probe("Beta/One/fine")
        self.made.part_probes = 12

    def test_a_part_that_took_more_than_a_third_of_the_phase_runs_in_several_hosts_each_probe_once(self):
        self.probes()
        printed = self.run_target(shared=self.shared({"Alpha": 80.0, "Beta": 10.0}, 100.0))
        launches = self.launched()
        self.assertGreater(len(launches), 2)
        self.assertEqual(sorted(name for names in launches for name in names), self.NAMES)
        for names in launches:
            self.assertEqual(names, sorted(names))
        self.assertIn("Alpha in 3", printed)
        self.assertNotIn("Beta in", printed)
        self.assertEqual(self.statuses(*self.NAMES), ["ok"] * 12)

    def test_divided_hosts_write_the_serial_results(self):
        self.probes()
        names = self.NAMES + ["Beta/One/fine"]
        serial = at_once.command().AreaRunner(
            self.made.root, {"Alpha/One", "Beta/One"}, True,
            gateway=[self.made.path("gateway")], registry=self.made.runner.registry,
            limiter=[], at_once=False,
        )
        serial.part_probes = self.made.part_probes
        with unittest.mock.patch("sys.stderr", io.StringIO()):
            serial.run().close()
        self.assertEqual(self.launched(), [self.NAMES])
        expected = [self.made.document(name) for name in names]
        printed = self.run_target(shared=self.shared({"Alpha": 80.0}, 100.0))
        self.assertIn("Alpha in 3", printed)
        self.assertGreater(len(self.launched()), 1)
        self.assertEqual([self.made.document(name) for name in names], expected)

    def test_a_part_of_no_more_than_a_third_runs_in_one_launch(self):
        self.probes()
        printed = self.run_target(shared=self.shared({"Alpha": 33.0}, 100.0))
        self.assertEqual(self.launched(), [self.NAMES])
        self.assertNotIn("several hosts", printed)

    def test_a_probe_that_ends_the_host_takes_no_other_with_it(self):
        self.probes()
        self.made.probe(self.NAMES[4], behave="crash")
        self.run_target(shared=self.shared({"Alpha": 80.0}, 100.0))
        self.assertEqual(self.statuses(*self.NAMES), ["ok"] * 4 + ["crash"] + ["ok"] * 7)

    def test_the_times_of_a_whole_run_are_kept_with_its_length(self):
        self.probes()
        shared = self.shared({}, None)
        self.run_target(shared=shared, run_options={"kinds": (runner.PUBLIC, runner.HOLDOUT)})
        self.assertEqual(sorted(shared.times()), ["Alpha", "Beta"])
        self.assertGreater(shared.phase(), 0)

    def test_a_filtered_run_leaves_the_phase_for_the_next_full_run(self):
        self.probes()
        shared = self.shared({"Alpha": 33.0}, 100.0)
        both = (runner.PUBLIC, runner.HOLDOUT)
        self.run_target(shared=shared, run_options={"prefix": "Alpha", "kinds": both})
        self.launched()
        self.assertEqual(shared.phase(), 100.0)
        self.assertEqual(shared.times(), {"Alpha": 33.0})
        self.run_target(shared=shared, run_options={"kinds": both})
        self.assertEqual(self.launched(), [self.NAMES])
        self.assertNotEqual(shared.phase(), 100.0)


if __name__ == "__main__":
    unittest.main()
