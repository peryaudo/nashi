#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/land keeps a passed `make check` through a conflict in record files alone, and through no
other (land-result.md, "A passed check kept through a conflict in record files"; ADR-0340).

The scratch repository of test_land_builds. `make check` and `make check-records` are stand-ins that
log their runs. Another writer commits on main during the first check, the landing stops, and the
stop is resolved as the flow resolves it, through harness/preland-lints --continue-rebase.
"""
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.append(str(Path(__file__).resolve().parent))
import test_land_builds as scratch
from test_land_builds import HANG_LIMIT, HOOK, ROOT

RECORDS = ("DECISIONS.md", "THIRD_PARTY_NOTICES.md", "NOTICE", "docs/note.md")
MAKEFILE = "check:\n\t@sh check.sh\ncheck-records:\n\t@sh records.sh\ncheck-resolved:\n\t@sh resolved.sh\n"
LOG = 'echo "$slug" >> "$root/.git/%s"\n'
# The lints that `make check-records` runs, and what it adds for a change of the harness or of the
# API usage tally (land-result.md).
# harness/land with its clock replaced: each sleep moves it on, and argv[1] removes the root's
# uncommitted file once that many seconds have passed.
REPLACED_CLOCK = """import importlib.util, os, sys, types
from importlib.machinery import SourceFileLoader
sys.dont_write_bytecode = True
sys.path.insert(0, "harness")
clean_after = float(sys.argv.pop(1))
loader = SourceFileLoader("land", "harness/land")
land = importlib.util.module_from_spec(importlib.util.spec_from_loader("land", loader))
loader.exec_module(land)
passed = [0]
def sleep(seconds):
    assert 0 < seconds <= 1 and passed[0] < 301, (seconds, passed[0])
    passed[0] += seconds
    if passed[0] >= clean_after and os.path.exists("dirt"):
        os.unlink("dirt")
land.time = types.SimpleNamespace(monotonic=lambda: passed[0], sleep=sleep, time=lambda: 1000 + passed[0])
sys.argv[0] = "harness/land"
sys.exit(land.main())
"""
LINTS = ("harness/adr-purpose", "tools/claudemd-check", "tools/lint-integrity", "tools/license-check",
         "tools/hook-test", "tools/gen-registry --check", "tools/conform --target-areas", "tools/conform --optional-libraries",
         "tools/api-docs-check --check", "tools/conform --goldens", "tools/clone-apps --check", "tools/readme-check",
         "harness/holdout-names-check", "harness/record_files.py --check", "tools/thirdparty-similarity")
RECORD_TESTS = ("harness/tests/test_appends_merge.py", "harness/tests/test_quarantined_probe_repair.py",
                "harness/tests/test_dispatch.py ConsoleNameTests")
API_USAGE = ("tools/clone-apps", "tools/api-usage/run --check docs/api-usage.md")
# Each command notes how it was run and fails when .build/fail names it.
STAND_IN = """import os, sys
said = " ".join([os.path.relpath(os.path.abspath(sys.argv[0])), *sys.argv[1:]])
open(".build/ran", "a").write(said + "\\n")
if os.path.exists(".build/fail") and open(".build/fail").read() == said:
    print("stand-in failure")
    sys.exit(1)
"""


class LandRecordsTests(unittest.TestCase):
    git = scratch.LandBuildsTests.git
    write = scratch.LandBuildsTests.write
    during = scratch.LandBuildsTests.during
    writes = scratch.LandBuildsTests.writes
    builds = scratch.LandBuildsTests.builds
    on_main = scratch.LandBuildsTests.on_main
    occupy_check_place = scratch.LandBuilds.occupy_check_place

    def setUp(self):
        scratch.LandBuildsTests.setUp(self)
        # rebase_forms is what the hook reads where the landing redacts paths.
        for path in ("harness/preland-lints", "harness/rebase_forms.py"):
            shutil.copy2(ROOT / path, self.root / path)
        self.write("Makefile", MAKEFILE)
        # commit-main asks it about DECISIONS.md, whose text here is no ADR.
        self.write("harness/adr-purpose", "#!/bin/sh\nexit 0\n")
        (self.root / "harness/adr-purpose").chmod(0o755)
        self.write("check.sh", HOOK % "check" + LOG % "checks")
        self.write("records.sh", HOOK % "records" + LOG % "records"
                   + '[ ! -f "$root/.git/records-fail" ] || exit 1\n')
        self.write("resolved.sh", HOOK % "resolved" + LOG % "resolved" + '[ ! -f "$root/.git/resolved-fail" ] || exit 1\n')
        for path in RECORDS:
            self.write(path, "base\n")
        self.git("add", ".")
        self.git("commit", "-qm", "record files")
        self.env["NASHI_REBASE_OWNERS"] = "1"
        # The record of a wait for the root belongs to the scratch repository.
        self.env["NASHI_STATE_DIR"] = str(self.root / "harness/state")
        # The record of a wait for the root belongs to the scratch repository.
        self.env["NASHI_STATE_DIR"] = str(self.root / "harness/state")
        self.wt = self.root / ".worktrees/Demo_First"

    def start_item(self, changes):
        subprocess.run(["harness/item", "start", "Demo/First"], cwd=self.root, env=self.env, check=True,
                       capture_output=True, timeout=HANG_LIMIT)
        for path, text in changes.items():
            self.write(f".worktrees/Demo_First/{path}", text)
        self.git("add", "--", *changes, where=self.wt)
        self.git("commit", "-qm", "the item", where=self.wt)

    def land(self, clean_after="inf"):
        done = subprocess.run([sys.executable, "-c", REPLACED_CLOCK, str(clean_after), "Demo/First"], cwd=self.root,
                              env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertTrue(done.stdout, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(done.returncode, 0 if report["status"] == "merged" else 1, report)
        return report

    def resolve(self, texts, also=None):
        """Resolves the paused rebase; `also` changes the worktree further before it goes on."""
        for path, text in texts.items():
            self.write(f".worktrees/Demo_First/{path}", text)
        self.git("add", "--", *texts, where=self.wt)
        if also:
            also()
        done = subprocess.run(["harness/preland-lints", "--continue-rebase", "Demo/First"], cwd=self.root,
                              env=self.env, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(json.loads(done.stdout), {"status": "clean"}, done.stderr)

    def stopped_after_a_passed_check(self, paths=("DECISIONS.md",), item=None, main_also=""):
        """An item whose check passed while main took other lines into the same files."""
        self.start_item({**{path: "item\n" for path in paths}, "Sources/first.swift": "func first() {}\n", **(item or {})})
        self.during("check", "First", "".join(self.writes(path, "main\n") for path in paths) + main_also)
        report = self.land()
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(report["judged"]["way"], "checked")
        self.assertEqual(self.runs("checks"), 1)

    def runs(self, log):
        path = self.root / ".git" / log
        return len(path.read_text().split()) if path.exists() else 0

    def both(self, paths):
        return {path: "main\nitem\n" for path in paths}

    def assert_checked_again(self, why):
        report = self.land()
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "checked", report)
        self.assertIn(why, report["judged"]["why"])
        self.assertEqual(self.runs("checks"), 2)
        return report

    def assert_kept(self):
        report = self.land()
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "kept", report)
        self.assertIn("in record files", report["judged"]["why"])
        self.assertEqual((self.runs("checks"), self.runs("records")), (1, 1))
        self.assertIn("Sources/first.swift", self.on_main())

    def test_a_conflict_in_each_record_file_keeps_the_check(self):
        for number, path in enumerate(RECORDS):
            with self.subTest(path=path):
                if number:
                    self.setUp()
                self.stopped_after_a_passed_check([path])
                self.resolve(self.both([path]))
                self.assert_kept()
                self.assertEqual(self.git("show", "main:" + path), "main\nitem\n")

    def test_a_landing_that_keeps_its_check_does_not_queue_on_a_full_machine(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        self.occupy_check_place()
        report = self.land()
        self.assertEqual(report["status"], "merged", report)
        self.assertEqual(report["judged"]["way"], "kept", report)
        self.assertNotIn("check_wait_s", report)
        self.assertEqual((self.runs("checks"), self.runs("records")), (1, 1))

    def test_conflicts_in_all_record_files_keep_the_check_and_the_build_of_new_code_still_runs(self):
        self.stopped_after_a_passed_check(RECORDS, main_also=self.writes("Sources/other.swift"))
        self.resolve(self.both(RECORDS))
        self.assert_kept()
        self.assertEqual(self.builds(), ["Demo_First"])
        self.assertEqual(self.recorded(), [self.head()])

    def recorded(self):
        path = self.root / "harness/state/built-main.json"
        return json.loads(path.read_text())["commits"] if path.exists() else []

    def head(self):
        return self.git("rev-parse", "main").strip()

    def test_a_kept_landing_records_a_main_as_built_only_with_the_build_inputs_it_built(self):
        for number, brought in enumerate((False, True)):
            with self.subTest(new_code_on_main=brought):
                if number:
                    self.setUp()
                # The item changes nothing the build reads, so this landing builds nothing.
                self.start_item({"DECISIONS.md": "item\n"})
                self.during("check", "First", self.writes("DECISIONS.md", "main\n")
                            + (self.writes("Sources/other.swift") if brought else ""))
                self.assertEqual(self.land()["status"], "conflict")
                self.resolve(self.both(["DECISIONS.md"]))
                report = self.land()
                self.assertEqual((report["status"], report["judged"]["way"]), ("merged", "kept"), report)
                self.assertEqual(self.builds(), [])
                self.assertEqual(self.recorded(), [] if brought else [self.head()])

    def test_a_conflict_in_api_docs_runs_the_whole_check(self):
        path = "api-docs/Demo.json"
        self.stopped_after_a_passed_check(["DECISIONS.md", path])
        self.resolve(self.both(["DECISIONS.md", path]))
        self.assert_checked_again("stopped outside the record files")
        self.assertEqual(self.runs("records"), 0)

    def test_a_source_conflict_beside_a_record_file_runs_the_whole_check(self):
        paths = ["DECISIONS.md", "Sources/base.swift"]
        self.start_item({path: "// item\n" for path in paths})
        self.during("check", "First", "".join(self.writes(path, "// main\n") for path in paths))
        self.assertEqual(self.land()["status"], "conflict")
        self.resolve({path: "// main\n// item\n" for path in paths})
        self.assert_checked_again("stopped outside the record files")

    def test_a_change_beside_the_resolution_runs_the_whole_check(self):
        base = "conformance/goldens/Demo/First/a.json"

        def changing(path, text):
            def change():
                self.write(f".worktrees/Demo_First/{path}", text)
                self.git("add", "--", path, where=self.wt)
            return change

        def mode():
            os.chmod(self.wt / "Sources/first.swift", 0o755)
            self.git("add", "--", "Sources/first.swift", where=self.wt)

        def delete():
            self.git("rm", "-q", "--", "Sources/base.swift", where=self.wt)

        cases = {
            "source": changing("Sources/first.swift", "func first() {}\n// more\n"),
            "test": changing("Tests/DemoTests/a.swift", "// test\n"),
            "probe": changing("conformance/probes/Demo/First/a.swift", "// probe\n"),
            "golden": changing(base, "{}\n"),
            "known gap": changing("docs/known-gaps/Demo/First.md", "gap\n"),
            "all gaps": changing("docs/known-gaps.md", "gap\n"),
            "build file": changing("Package.swift", "// package\n"),
            "new path": changing("unlisted.txt", "new\n"),
            "mode": mode,
            "deleted path": delete,
        }
        for number, (name, change) in enumerate(cases.items()):
            with self.subTest(name):
                if number:
                    self.setUp()
                self.stopped_after_a_passed_check()
                self.resolve(self.both(["DECISIONS.md"]), also=change)
                report = self.assert_checked_again("differs outside the record files")
                self.assertEqual(self.runs("records"), 0, report)

    def test_conflicts_in_test_and_gap_files_keep_the_full_pass(self):
        cases = [
            ["Tests/NashiBuildTests/test_demo.py"],
            ["Sources/Demo/Tests/DemoTests.swift"],
            ["Sources/Foundation/Bridge/Tests/BridgeTests.swift",
             "Sources/Foundation/Array/Tests/Programs/Arrays/main.swift"],
            ["harness/tests/test_demo.py"],
            ["Sources/Demo/Tests/Programs/main.swift", "Tests/Fixtures/sample.json"],
            ["docs/known-gaps/Demo/First.md"],
            ["docs/known-gaps.md", "Tests/NashiBuildTests/test_demo.py", "DECISIONS.md"],
        ]
        for index, paths in enumerate(cases):
            with self.subTest(paths=paths):
                if index:
                    self.setUp()
                self.stopped_after_a_passed_check(paths)
                self.resolve(self.both(paths))
                report = self.land()
                self.assertEqual((report["status"], report["judged"]["way"]), ("merged", "kept"), report)
                self.assertEqual(report["conflict_check"], dict(target="check-resolved", paths=sorted(paths)))
                self.assertEqual((self.runs("checks"), self.runs("resolved")), (1, 1))

    def test_a_conflict_in_a_live_judge_helper_runs_the_whole_check(self):
        path = "harness/tests/minimal_scenario.py"
        self.stopped_after_a_passed_check([path])
        self.resolve(self.both([path]))
        report = self.assert_checked_again("stopped outside the record files")
        self.assertEqual(report["conflict_check"], dict(target="check", paths=[path]))
        self.assertEqual(self.runs("resolved"), 0)

    def test_a_resolution_that_changes_another_test_runs_the_whole_check(self):
        path = "Tests/NashiBuildTests/test_demo.py"
        second = "Tests/NashiBuildTests/test_second.py"
        self.stopped_after_a_passed_check([path])

        def also():
            self.write(f".worktrees/Demo_First/{second}", "# other\n")
            self.git("add", "--", second, where=self.wt)

        self.resolve(self.both([path]), also=also)
        self.assert_checked_again("differs outside")
        self.assertEqual(self.runs("resolved"), 0)

    def test_a_conflict_before_any_pass_runs_the_whole_check(self):
        path = "Tests/NashiBuildTests/test_demo.py"
        self.start_item({path: "item\n"})
        subprocess.run(["sh", "-c", "set -e\n" + self.writes(path, "main\n")],
                       cwd=self.root, env=self.env, check=True, timeout=HANG_LIMIT)
        self.assertEqual(self.land()["status"], "conflict")
        self.assertEqual(self.runs("checks"), 0)
        self.resolve(self.both([path]))
        report = self.land()
        self.assertEqual((report["status"], report["judged"]["way"]), ("merged", "checked"), report)
        self.assertEqual((self.runs("checks"), self.runs("resolved")), (1, 0))

    def test_a_failed_check_of_the_resolved_files_runs_the_whole_check(self):
        path = "docs/known-gaps/Demo/First.md"
        self.stopped_after_a_passed_check([path])
        self.resolve(self.both([path]))
        self.write(".git/resolved-fail", "")
        self.assert_checked_again("checks of the resolved files failed")
        self.assertEqual(self.runs("resolved"), 1)

    def test_a_commit_after_the_passed_check_is_another_tip(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        self.write(".worktrees/Demo_First/docs/later.md", "later\n")
        self.git("add", "--", "docs/later.md", where=self.wt)
        self.git("commit", "-qm", "later", where=self.wt)
        self.assert_checked_again("another tip")

    def test_a_failing_check_of_the_record_files_runs_the_whole_check(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        self.write(".git/records-fail", "")
        self.assert_checked_again("a check of the record files failed")
        self.assertEqual(self.runs("records"), 1)

    def test_an_unreadable_record_of_the_passed_check_is_said_and_not_trusted(self):
        self.stopped_after_a_passed_check()
        self.resolve(self.both(["DECISIONS.md"]))
        path = Path(self.git("rev-parse", "--git-path", "nashi-passed.json", where=self.wt).strip())
        path.write_text("{")
        self.assert_checked_again("cannot be read")

    def test_a_landing_again_without_a_stop_runs_the_whole_check(self):
        self.start_item({"Sources/first.swift": "func first() {}\n"})
        self.during("check", "First", self.writes("Sources/other.swift"))
        self.write(".git/status-Demo_First", "3")
        # The landing did not end waiting for the root: the build of the new tip failed.
        self.assertEqual(self.land()["status"], "check-failed")
        os.unlink(self.root / ".git/status-Demo_First")
        self.assert_checked_again("no rebase has stopped")

    def waited_for_the_root(self, main_also=""):
        """An item whose check passed and whose landing found an uncommitted file in the root for too long."""
        self.start_item({"Sources/first.swift": "func first() {}\n"})
        self.during("check", "First", "touch dirt\n" + main_also)
        report = self.land()
        self.assertEqual((report["status"], report["paths"], report["root_wait_s"]), ("root-dirty", ["dirt"], 300.0))
        self.assertEqual(self.runs("checks"), 1)
        return report

    def wait_record(self):
        return self.root / "harness/state/root-wait/Demo_First.json"

    def landed_without_another_check(self):
        report = self.land()
        self.assertEqual((report["status"], report["judged"]["way"]), ("merged", "kept"), report)
        self.assertIn("waited for a clean root", report["judged"]["why"])
        self.assertEqual((self.runs("checks"), self.runs("records")), (1, 0))
        self.assertIn("Sources/first.swift", self.on_main())
        self.assertFalse(self.wait_record().exists())
        return report

    def main_moves_after_the_wait(self, *written):
        # harness/commit-main wants a root that is clean but for what it commits.
        os.unlink(self.root / "dirt")
        subprocess.run(["sh", "-c", "set -e\n" + self.writes(*written)], cwd=self.root, env=self.env,
                       check=True, timeout=HANG_LIMIT)

    def test_a_root_clean_after_two_minutes_lands_in_the_same_landing(self):
        self.start_item({"Sources/first.swift": "func first() {}\n"})
        self.during("check", "First", "touch dirt\n")
        report = self.land(clean_after=120)
        self.assertEqual((report["status"], report["root_wait_s"]), ("merged", 120.0), report)
        self.assertEqual(self.runs("checks"), 1)
        self.assertFalse(self.wait_record().exists())

    def test_the_next_landing_after_a_wait_runs_no_check(self):
        self.waited_for_the_root()
        self.assertEqual(json.loads(self.wait_record().read_text()),
                         dict(version=1, item="Demo/First", since=1000, paths=["dirt"]))
        os.unlink(self.root / "dirt")
        self.landed_without_another_check()
        self.assertEqual(self.builds(), [])

    def test_a_third_landing_after_two_waits_runs_no_check(self):
        self.waited_for_the_root()
        self.assertEqual(self.land()["status"], "root-dirty")
        self.assertEqual(json.loads(self.wait_record().read_text())["since"], 1000)
        os.unlink(self.root / "dirt")
        self.landed_without_another_check()

    def test_a_main_that_moved_meanwhile_without_build_inputs_needs_no_build(self):
        self.waited_for_the_root()
        self.main_moves_after_the_wait("docs/later.md")
        self.landed_without_another_check()
        self.assertEqual(self.builds(), [])
        self.assertIn("docs/later.md", self.on_main())

    def test_a_main_that_moved_meanwhile_with_build_inputs_builds_the_new_tip(self):
        self.waited_for_the_root()
        self.main_moves_after_the_wait("Sources/other.swift")
        self.landed_without_another_check()
        self.assertEqual(self.builds(), ["Demo_First"])
        self.assertIn("Sources/other.swift", self.on_main())
        self.assertEqual(self.recorded(), [self.head()])

    def test_a_conflict_with_the_main_that_moved_meanwhile_stops_and_the_resolution_is_checked_whole(self):
        self.waited_for_the_root()
        self.main_moves_after_the_wait("Sources/first.swift", "// main\n")
        report = self.land()
        self.assertEqual(report["status"], "conflict", report)
        self.assertEqual(self.runs("checks"), 1)
        self.resolve({"Sources/first.swift": "// main\nfunc first() {}\n"})
        self.assert_checked_again("stopped outside the record files")

    def test_a_changed_tip_after_a_wait_is_checked_whole(self):
        self.waited_for_the_root()
        os.unlink(self.root / "dirt")
        self.write(".worktrees/Demo_First/Sources/first.swift", "func first() {}\n// more\n")
        self.git("commit", "-qm", "more", "--", "Sources/first.swift", where=self.wt)
        self.assert_checked_again("another tip")

    def test_a_missing_or_malformed_record_after_a_wait_is_checked_whole(self):
        for number, (text, why) in enumerate(((None, "no passed check"), ("{", "cannot be read"),
                                              ('{"waiting": true}', "cannot be read"))):
            with self.subTest(text=text):
                if number:
                    self.setUp()
                self.waited_for_the_root()
                os.unlink(self.root / "dirt")
                path = Path(self.git("rev-parse", "--path-format=absolute", "--git-path", "nashi-passed.json",
                                     where=self.wt).strip())
                if text is None:
                    path.unlink()
                else:
                    path.write_text(text)
                self.assert_checked_again(why)

    def test_an_unreadable_wait_record_is_said_and_replaced(self):
        self.write("harness/state/root-wait/Demo_First.json", "{")
        report = self.waited_for_the_root()
        self.assertIn("unreadable", report["root_wait_record"])
        self.assertEqual(json.loads(self.wait_record().read_text())["paths"], ["dirt"])


class RecordsCheckTests(unittest.TestCase):
    """The real `make check-records`: the Makefile and tools/check, with stand-ins for what they run."""
    git = scratch.LandBuildsTests.git
    write = scratch.LandBuildsTests.write

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        for path in ("Makefile", "tools/check", "harness/env.sh", "harness/check_details.py",
                     "harness/holdout_names.py", "harness/flaky_tests.py", "harness/checkout_env.py", "toolchain/SWIFT_VERSION",
                     "harness/build_kind.py", "harness/work_differences.py", "harness/listed_check.py"):
            (self.root / path).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / path, self.root / path)
        for command in (*LINTS, *API_USAGE):
            self.write(command.split()[0], "#!/usr/bin/env python3\n" + STAND_IN)
            (self.root / command.split()[0]).chmod(0o755)
        for command in RECORD_TESTS:
            self.write(command.split()[0], STAND_IN)
        self.write("harness/limited", '#!/bin/sh\nexec "$@"\n')
        (self.root / "harness/limited").chmod(0o755)
        self.write("harness/flaky-tests.txt", "")
        # The redaction of a failure reads both trees of probes; the names are put together so that this file
        # names none.
        for tree in ("holdout", "probes"):
            self.write("/".join(["conformance", tree, ".keep"]), "")
        self.write(".gitignore", ".build/\nharness/state/\n__pycache__/\n")
        self.git("init", "-qb", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        self.git("add", ".")
        self.git("commit", "-qm", "fixture")
        self.git("checkout", "-qb", "item/Demo_First")

    def check(self, fail=None):
        shutil.rmtree(self.root / ".build", ignore_errors=True)
        (self.root / ".build").mkdir()
        if fail:
            (self.root / ".build/fail").write_text(fail)
        env = {key: value for key, value in os.environ.items()
               if key != "FULL" and not key.startswith(("MAKE", "MFLAGS"))}
        done = subprocess.run(["make", "check-records"], cwd=self.root, env=env, capture_output=True, text=True,
                              timeout=HANG_LIMIT)
        ran = self.root / ".build/ran"
        return done, sorted(ran.read_text().splitlines()) if ran.exists() else []

    def test_it_runs_the_lints_and_licenses_and_nothing_else(self):
        done, ran = self.check()
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        self.assertEqual(ran, sorted(LINTS))
        self.assertEqual(sorted(runpy.run_path(str(ROOT / "tools/check"))["LINT"]), sorted(LINTS))
        self.assertIn("records_s", json.loads((self.root / ".build/check-phases.json").read_text()))

    def test_a_change_of_the_harness_adds_the_self_tests_that_read_record_files(self):
        self.write("harness/new", "new\n")
        done, ran = self.check()
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        self.assertEqual(ran, sorted((*LINTS, *RECORD_TESTS)))

    def test_a_change_of_the_api_usage_tally_or_of_what_it_counts_adds_its_check(self):
        # A conflict in the tally settled by main's side leaves it unchanged; the change of what it counts remains.
        for path, tests in (("docs/api-usage.md", ()), ("apps/demo/a.swift", ()),
                            ("tools/api-usage/Sources/a.swift", RECORD_TESTS)):
            with self.subTest(path=path):
                self.write(path, "changed\n")
                done, ran = self.check()
                self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
                self.assertEqual(ran, sorted((*LINTS, *tests, *API_USAGE)))
                os.unlink(self.root / path)

    def test_each_failing_command_fails_it(self):
        self.write("harness/new", "new\n")
        self.write("docs/api-usage.md", "tally\n")
        for command in (*LINTS, *RECORD_TESTS, *API_USAGE):
            with self.subTest(command=command):
                done, ran = self.check(fail=command)
                self.assertNotEqual(done.returncode, 0, done.stdout)
                self.assertIn(command, ran)
                self.assertIn("make check-records: FAILED (status 1): ", done.stdout)
                self.assertIn("stand-in failure", done.stdout)


if __name__ == "__main__":
    unittest.main()
