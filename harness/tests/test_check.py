# SPDX-License-Identifier: Apache-2.0
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
CHECK = runpy.run_path(str(ROOT / "tools/check"))
from check_worker import UnknownCommand, preland, validate
from flow_common import check_owner
from hang_limit import HANG_LIMIT

TESTS = "python3 -B -m unittest discover -s fuzz/minimize/tests"
COMBINE = "tools/conform --fuzz Combine --check"
FOUNDATION = "tools/conform --fuzz Foundation --check"


class CheckOwners(unittest.TestCase):
    def test_api_docs_check_attributes_only_item_findings_to_a_failure(self):
        from check_details import details

        inherited = "api-docs-check: main: Foundation/Demo: Widget type entry has membersTranscribed false"
        failure = "api-docs-check: Foundation/Demo: Demo.init() has no compile probe"
        later = "api-docs-check: later than oracle: Foundation/Demo: Later [struct]: iOS 27.0 > 26.2"
        self.assertEqual(details("tools/api-docs-check --check", [inherited, later, failure], False), {failure})

    def test_every_command_run_by_full_check_has_an_owner(self):
        main = CHECK["main"]

        executed = []

        def step(command):
            executed.append(command)
            self.assertIsNotNone(check_owner(command), f"No landing owner for {command}")
            return command, 0, ""

        def git(*args, **options):
            return {"merge-base": "base\n", "diff": "Sources/Foundation/demo.swift\0",
                    "ls-files": "", "symbolic-ref": "item/Foundation_NSArray"}[args[0]]

        def check_open(path, mode="r"):
            if str(path).endswith("/.build/check-phases.json"):
                return io.StringIO()
            return open(path, mode)

        with patch.dict(main.__globals__, step=step, git=git, flaky_entries=lambda: {}, open=check_open), \
                patch.dict(os.environ, FULL="1"), redirect_stdout(io.StringIO()), patch("os.makedirs"):
            self.assertEqual(main(), 0)
        self.assertEqual(executed.count("tools/lint-integrity"), 1)

    def test_unit_tests_run_for_a_change_of_a_test_or_of_the_command_nashi(self):
        selected = CHECK["UNIT_PATHS"].match
        for path in ("Tests/NashiBuildTests/test_build.py", "Tests/NashiRuntimeTests/NashiBuildTests.swift", "nashi",
                     "Sources/nashi/main.swift", "tools/app-scenario"):
            self.assertTrue(selected(path), path)
        for path in ("docs/nashi", "nashi.md", "BACKLOG.md"):
            self.assertFalse(selected(path), path)

    def test_similarity_work_budget_runs_for_changes_to_either_tree_or_tools(self):
        command = "python3 harness/tests/test_thirdparty_similarity.py"
        select = CHECK["tool_tests"]
        for paths in (["Sources/Foundation/demo.swift"], ["ThirdParty/vendor/data.txt"],
                      ["tools/thirdparty-similarity"], ["Sources/demo.swift", "tools/check"]):
            with self.subTest(paths=paths):
                self.assertEqual(select(paths, False).count(command), 1)
        self.assertEqual(select(["docs/README.md"], False).count(command), 0)
        self.assertEqual(select([], True).count(command), 1)

    def test_a_tool_test_runs_for_a_change_of_its_input_alone(self):
        select = CHECK["tool_tests"]
        merge = "python3 harness/tests/test_api_docs_merge.py"
        silent = "python3 harness/tests/test_build_tools_silent.py"
        similarity = "python3 harness/tests/test_thirdparty_similarity.py"
        frameworks = "Sources/ObjCRuntime/build-frameworks"
        first = "python3 -B harness/tests/test_first_build.py"
        records = "python3 harness/tests/test_record_files.py"
        self.assertEqual(select(["api-docs/Foundation.json"], False), [merge])
        self.assertEqual(select([frameworks], False), [similarity, silent, first, records])
        self.assertEqual(select(["api-docs/UIKit.json", frameworks], False),
                         [similarity, merge, silent, first, records])
        self.assertEqual(select(["Sources/UIKit/build-module"], False), [similarity, first, records])
        self.assertEqual(select(["Sources/ImageIO/Codecs/heif.h"], False), [similarity, silent])
        for path in ("ThirdParty/objc4/elf/build", "Sources/ObjCRuntime/HostPlugins/Macro.swift"):
            with self.subTest(path=path):
                self.assertEqual(select([path], False), [similarity, first])
        for path in ("docs/api-docs/Foundation.json", "api-docs-notes.md"):
            with self.subTest(path=path):
                self.assertEqual(select([path], False), [])
        for path in ("Sources/ObjCRuntime/build-frameworks-notes", "Sources/ObjCRuntime/Runtime.swift"):
            with self.subTest(path=path):
                self.assertEqual(select([path], False), [similarity])
        for paths, full in ((["api-docs/Foundation.json", frameworks, "tools/check"], False), ([], True)):
            with self.subTest(paths=paths, full=full):
                selected = select(paths, full)
                self.assertEqual((selected.count(merge), selected.count(silent)), (1, 1))

    def test_preland_self_tests_are_selected_by_what_changed(self):
        select, tests, records = CHECK["preland_tests"], list(CHECK["PRELAND_TESTS"]), CHECK["RECORD_FILES_TEST"]
        self.assertIn(records, tests)
        self.assertIn("python3 -B harness/tests/test_hang_limits.py", select(["harness/tests/test_dispatch.py"]))
        for path in ("tools/check", "harness/land", ".claude/hooks/pretool.py", "Makefile"):
            with self.subTest(path=path):
                self.assertEqual(select([path]), tests)
        for path in ("Sources/Foundation/demo.swift", "api-docs/UIKit.json", "docs/spec/M/A.md", "BACKLOG.md"):
            with self.subTest(path=path):
                self.assertEqual(select([path]), [])
        listed = subprocess.run(["git", "-C", ROOT, "ls-files", "-z", "--stage", "--", "Sources"], check=True,
                                capture_output=True, text=True, timeout=HANG_LIMIT).stdout.split("\0")[:-1]
        scripts = [entry.split("\t", 1)[1] for entry in listed if entry.startswith("100755 ")]
        self.assertIn("Sources/UIKit/build-module", scripts)
        for path in scripts:
            with self.subTest(path=path):
                self.assertEqual(select([path]), [records])

    def test_every_preland_self_test_is_run_by_the_full_check(self):
        main = CHECK["main"]
        for path in ("tools/check", "Sources/UIKit/build-module"):
            executed = []

            def step(command):
                executed.append(command)
                return command, 0, ""

            def git(*args, **options):
                return {"merge-base": "base\n", "diff": path + "\0", "ls-files": "", "symbolic-ref": "item/a_b"}[args[0]]

            def check_open(name, mode="r"):
                if str(name).endswith("/.build/check-phases.json"):
                    return io.StringIO()
                return open(name, mode)

            with self.subTest(path=path), patch.dict(main.__globals__, step=step, git=git, flaky_entries=lambda: {},
                                                     open=check_open), \
                    patch.dict(os.environ, FULL=""), redirect_stdout(io.StringIO()), patch("os.makedirs"):
                self.assertEqual(main(), 0)
                expected = CHECK["preland_tests"]([path])
                self.assertTrue(expected)
                # A record test may name one class of a file that the full check runs whole.
                self.assertEqual([command for command in expected if command not in executed
                                  and not (command in CHECK["RECORD_TESTS"] and command.rsplit(" ", 1)[0] in executed)], [])
                for command in expected:
                    validate({command: []}, CHECK)
                    self.assertIsNotNone(check_owner(command), command)

    def test_preland_hang_limit_scan_receives_only_the_item_paths(self):
        command = "python3 -B harness/tests/test_hang_limits.py"
        changed = ["harness/tests/test_dispatch.py", "harness/preland-lints.md"]
        paths = []

        def phase(name, commands, phases, environments):
            self.assertEqual(name, "lint")
            self.assertEqual(commands, [command])
            self.assertEqual(set(environments), {command})
            source = Path(environments[command]["NASHI_HANG_LIMIT_TEST_PATHS"])
            paths.append(source)
            self.assertEqual(json.loads(source.read_text(encoding="utf-8")), changed)
            return [(command, 0, "")]

        check = dict(CHECK, LINT=[], LAND_ONLY_LINTS=[], changed_paths=lambda: changed,
                     TOOL_TESTS=[command], RECORD_TESTS=[], TOOLCHAIN_TESTS=[],
                     preland_tests=lambda _: [command], phase=phase)
        self.assertEqual(preland(check, quick=True), [(command, 0, "")])
        source, = paths
        self.assertFalse(source.exists())

    def test_app_tree_changes_run_the_live_oracle_judge(self):
        app_tree_judge = CHECK["APP_TREE_LIVE"]
        plan_checks = CHECK["tool_tests"]
        for changed_path in ("harness/oracle-daemon", "harness/oracle-request", "oracle/OracleHost/app_tree.py",
                             "oracle/OracleHost/Sources/AppTree/Capture.swift", "conformance/ProbeKit/Sources/UIKitSnapshot.swift",
                             "Tests/NashiBuildTests/MinimalApp/Sources/MinimalApp/main.swift"):
            with self.subTest(changed_path=changed_path):
                self.assertEqual(plan_checks([changed_path], False).count(app_tree_judge), 1)
        self.assertNotIn(app_tree_judge, plan_checks(["Sources/Foundation/CheckPlannerUnrelatedFixture.swift"], False))
        self.assertEqual(check_owner(app_tree_judge), "implementer")
        validate({app_tree_judge: []}, CHECK)

    def test_scenario_changes_run_the_live_oracle_judge(self):
        judge = CHECK["APP_SCENARIO_LIVE"]
        for path in ("oracle/OracleHost/app_scenario.py", "oracle/OracleHost/Sources/AppScenario/Capture.swift",
                     "apps/clean-architecture-swiftui/scenario.json", "harness/tests/minimal_scenario.py", "tools/app-scenario"):
            self.assertEqual(CHECK["tool_tests"]([path], False).count(judge), 1)
        self.assertEqual(check_owner(judge), "implementer")
        validate({judge: []}, CHECK)

    def test_a_failure_after_a_build_counts_only_by_what_the_command_reported(self):
        api_usage = CHECK["API_USAGE"]
        report = "demo: 1 count differs from docs/demo.md"
        usage = "api-usage: /tmp/bou-rec/api-usage.md does not list the apps and commits that apps/PINS.json pins"
        for recording, command, expected in (
                ("built-then-failed", api_usage, [report]),
                ("built-then-failed", CHECK["BUILD"], [report]),
                ("api-usage-built-then-failed", api_usage, [usage]),
                ("built-after-waiting", api_usage, []),
                ("built-after-waiting", CHECK["BUILD"], [])):
            with self.subTest(recording=recording, command=command):
                for units in self.units(command, recording):
                    self.assertEqual(units, [[command, line] for line in expected] or [[command]])

    def test_a_failed_build_keeps_its_errors_as_units(self):
        error = "main.swift:1:14: error: cannot convert value of type 'String' to specified type 'Int'"
        command = CHECK["API_USAGE"]
        for units in self.units(command, "build-failed"):
            lines = [unit[1] for unit in units]
            self.assertEqual(lines.count("/tmp/bou-rec/pkg/Sources/demo/" + error), 1)
            self.assertIn("error: Build failed", lines)
            self.assertEqual([line for line in lines if "unhandled" in line or "notes.py" in line.split()[-1]
                              or line.startswith(("[", "Building for"))], [])
        command = CHECK["BUILD"]
        for units in self.units(command, "build-failed"):
            self.assertEqual(units, [[command, "<path>/" + error]])

    def test_a_long_failure_does_not_leave_the_paths_of_a_package_warning_behind_the_cut(self):
        warning = self.recorded("api-usage-built-then-failed").split("\n")[:2]
        paths = [f"{warning[1]}.{number}" for number in range(400)]
        command = CHECK["API_USAGE"]
        for units in self.units_of(command, "\n".join([warning[0], *paths, "api-usage: stale"])):
            self.assertEqual(units, [[command, "api-usage: stale"]])

    def recorded(self, name):
        return (ROOT / "harness/tests/build-output" / (name + ".txt")).read_text(encoding="utf-8")

    def units(self, command, recording):
        return self.units_of(command, self.recorded(recording))

    def units_of(self, command, output):
        """The units check-signature reads from tools/check's report and from a replay's whole output."""
        from check_details import failed_output
        held = CHECK["HoldoutNames"](str(ROOT))
        for body in (failed_output(command, output, held), output.rstrip("\n")):
            with tempfile.TemporaryDirectory() as root:
                report = Path(root) / "report"
                report.write_text(f"$ {command}\n{body}\nmake check: FAILED (status 1): {command}\n"
                                  f"make check: FAILED: {command}\n", encoding="utf-8")
                done = subprocess.run([str(ROOT / "harness/check-signature"), str(report)], cwd=ROOT,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            self.assertEqual(done.returncode, 0, done.stderr)
            yield json.loads(done.stdout)["units"]

    def test_what_failed_cases_said_is_kept_whole_after_their_names_and_changes_no_unit(self):
        from check_details import failed_output
        command = CHECK["SUITES"]
        names = ["check-suites: failed test case A.testOne",
                 "check-suites: failed test case test_x (test_build.BuildTests.test_x)"]
        said = ["case said: /w/T.swift:4: error: A.testOne : no",
                "case said: /w/T.swift:9: error: Other.testQuoted : quoted by a message",
                "case said: FAIL: test_quoted (test_build.BuildTests.test_quoted)",
                "case said: check-suites: failed test case Quoted.testLine", "case said: FAIL Foundation/Demo/quoted",
                *("case said: " + "m" * 300 for _ in range(100))]
        tail = ["x" * 500] * 60
        output = "\n".join([*names, *said, *tail])
        shown = failed_output(command, output, CHECK["HoldoutNames"](str(ROOT))).split("\n")
        start = shown.index(said[0])
        self.assertEqual(shown[start - 2:start], names)
        self.assertEqual(shown[start:start + len(said)], said)
        # The tail keeps its own limit: the messages take nothing from it.
        without = failed_output(command, "\n".join([*names, *tail]), CHECK["HoldoutNames"](str(ROOT)))
        self.assertEqual(shown[:start] + shown[start + len(said):], without.split("\n"))
        expected = [[command, "A.testOne"], [command, "test_x (test_build.BuildTests.test_x)"]]
        for units in self.units_of(command, output):
            self.assertEqual(units, expected)
        for units in self.units_of(command, "\n".join([*names, *tail])):
            self.assertEqual(units, expected)
        # Nor do the messages of a suite that names no case become its error line.
        silent = "check-suites: cannot check: the log is gone"
        for units in self.units_of(command, silent + "\ncase said: stray"):
            self.assertEqual(units, [[command, silent]])

    def test_a_line_of_a_message_that_names_a_holdout_probe_is_withheld(self):
        from check_details import failed_output
        from holdout_names import HoldoutNames
        with tempfile.TemporaryDirectory() as root:
            for kind, name in (("holdout", "zz_withheld_name"), ("probes", "shown_name")):
                probe = Path(root, "conformance", kind, "Demo", "Zed", name + ".swift")
                probe.parent.mkdir(parents=True)
                probe.write_text("")
            output = "\n".join(["check-suites: failed test case A.testOne", "case said: first",
                                "case said: probe zz_withheld_name gave 3", "case said: shown_name gave 4",
                                "case said: last"])
            shown = failed_output(CHECK["SUITES"], output, HoldoutNames(root))
        self.assertNotIn("zz_withheld_name", shown)
        self.assertEqual(shown.split("\n"), ["check-suites: failed test case A.testOne", "case said: first",
                                             "case said: shown_name gave 4", "case said: last"])

    def test_the_live_scenario_judge_names_what_it_failed_on(self):
        from check_details import details
        judge = CHECK["APP_SCENARIO_LIVE"]
        tap = ["clone-apps: present clean-architecture-swiftui 9eca97b8", "Step search: tap at screen point (117.0, 822.0)",
               "Application frame: (0.0, 0.0, 402.0, 874.0)", "  <private> rootFrame=[0.0, 0.0, 402.0, 874.0] hidden=false alpha=1.0"]
        moved = [line.replace("117.0, 822.0", "120.0, 820.0") for line in tap]
        recording = ["Live oracle result retained at /w/.build/oracle-app-scenario-recorded-trees.json.",
                     "first-app-trees: the committed recording must include every scenario step", "# First app trees", "## launch"]
        self.assertEqual(details(judge, tap, False), {"Step search: tap"})
        self.assertEqual(details(judge, moved, False), details(judge, tap, False))
        self.assertEqual(details(judge, recording, False), {"first-app-trees: the committed recording must include every scenario step"})
        self.assertEqual(details(judge, ["Invalid live first-app trees at /w/.build/x.json: missing step country"], False),
                         {"Invalid live first-app trees: missing step country"})
        self.assertEqual(details(judge, ["oracle-request: the daemon did not answer"], False), set())

    def test_the_other_live_oracle_judges_name_what_they_failed_on(self):
        from check_details import details
        judge = "python3 harness/tests/test_oracle_app_launch.py --live"
        build = ["app-launch-log: Command '['/w/nashi', 'build', '/w/.build/app-launch/tmp124ogxw0/src']' returned non-zero exit status 3.",
                 "{", ' "ok": true,', ' "source_sha256": "a8eae35e25eb13700e283319766ad1f7aee181f0e2dd9d337d1aedf84ca5a0e0",',
                 ' "id": "001797831554192-2946e367",', "}", "make check: FAILED (status 1): " + judge]
        launch = ["{", ' "ok": false,', ' "error": "ValueError: launch console failed (status 17)",', ' "id": "001797832660669-5026276f",', "}"]
        again = [line.replace("001797832660669-5026276f", "001797833000000-0a0b0c0d") for line in launch]
        self.assertEqual(details(judge, build, False),
                         {"app-launch-log: Command '['<path> 'build', '<path> returned non-zero exit status 3."})
        self.assertEqual(details(judge, launch, False), {"error: ValueError: launch console failed (status 17)"})
        self.assertEqual(details(judge, again, False), details(judge, launch, False))
        tree = "python3 harness/tests/test_oracle_app_tree.py --live"
        self.assertEqual(details(tree, ["oracle app-tree: PASS (source ab, environment cd)"], False), set())
        self.assertEqual(details(tree, ["AssertionError: 2 != 1"], False), {"AssertionError: 2 != 1"})
        self.assertEqual(details(tree, ["oracle-request: the daemon did not answer"], False), set())

    def test_a_passing_check_prints_the_units_whose_interface_differed(self):
        main = CHECK["main"]
        line = "tools/build: interface differs: UIKit was made again from the same inputs with another interface"

        def git(*args, **options):
            return {"merge-base": "base\n", "diff": "docs/README.md\0", "ls-files": "",
                    "symbolic-ref": "item/harness_target"}[args[0]]

        def phase(name, checks, timings):
            return [(check, 0, "a line of the build\n" + line + "\n" if check == CHECK["BUILD"] else "") for check in checks]

        output = io.StringIO()
        with tempfile.TemporaryDirectory() as root, \
                patch.dict(main.__globals__, WT=root, git=git, phase=phase, flaky_entries=lambda: {},
                           fuzz_checks=lambda *args: []), \
                patch("os.listdir", return_value=[]), patch.dict(os.environ, FULL=""), redirect_stdout(output):
            self.assertEqual(main(), 0)
        self.assertIn(line + "\n", output.getvalue())
        self.assertNotIn("a line of the build", output.getvalue())

    def test_scenario_and_api_usage_run_in_separate_phases_after_cloning(self):
        main = CHECK["main"]
        clone = CHECK["CLONE_APPS"]
        usage = CHECK["API_USAGE"]
        scenario = CHECK["APP_SCENARIO_LIVE"]
        for full in ("", "1"):
            with self.subTest(full=full), tempfile.TemporaryDirectory() as root:
                phases = []
                finished = []

                def git(*args, **options):
                    changed = "docs/README.md" if full else "apps/clean-architecture-swiftui/scenario.json"
                    return {"merge-base": "base\n", "diff": changed + "\0", "ls-files": "",
                            "symbolic-ref": "item/harness_app-scenario-run"}[args[0]]

                def phase(name, checks, timings):
                    phases.append((name, list(checks)))
                    if scenario in checks:
                        self.assertIn(usage, finished)
                        self.assertIn(CHECK["BUILD"], finished)
                        self.assertIn(clone, finished)
                    finished.extend(checks)
                    return [(check, 0, "") for check in checks]

                with patch.dict(main.__globals__, WT=root, git=git, phase=phase, flaky_entries=lambda: {},
                                fuzz_checks=lambda *args: []), \
                        patch("os.listdir", return_value=[]), patch.dict(os.environ, FULL=full), redirect_stdout(io.StringIO()):
                    self.assertEqual(main(), 0)
                self.assertEqual(finished.count(clone), 1)
                self.assertEqual(finished.count(usage), 1)
                self.assertEqual(finished.count(scenario), 1)
                self.assertLess(finished.index(clone), finished.index(usage))
                self.assertEqual([checks for _, checks in phases if scenario in checks], [[scenario]])
                self.assertTrue(all(not ({usage, scenario} <= set(checks)) for _, checks in phases))
        self.assertEqual(check_owner(clone), "implementer")
        validate({clone: []}, CHECK)

    def test_oracle_unavailable_has_a_separate_landing_result(self):
        app_tree_judge = CHECK["APP_TREE_LIVE"]
        run_landing_checks = CHECK["main"]
        for app_tree_exit, integrity_exit, expected_exit in ((6, 0, 6), (1, 0, 1), (6, 1, 1), (0, 0, 0)):
            with self.subTest(app_tree_exit=app_tree_exit, integrity_exit=integrity_exit), tempfile.TemporaryDirectory() as fixture_root:
                def fixture_git(*git_arguments, **git_options):
                    return {"merge-base": "appTreeFixtureBase\n", "diff": "oracle/OracleHost/app_tree.py\0", "ls-files": ""}[git_arguments[0]]

                def fixture_phase(phase_name, selected_checks, phase_timings):
                    return [(selected_check, app_tree_exit if selected_check == app_tree_judge else
                             integrity_exit if selected_check == "tools/lint-integrity" else 0, "appTreeCheckFixtureDiagnostic")
                            for selected_check in selected_checks]

                check_stdout = io.StringIO()
                with patch.dict(run_landing_checks.__globals__, WT=fixture_root, git=fixture_git, phase=fixture_phase, flaky_entries=lambda: {},
                                HoldoutNames=lambda fixture_root: None, failed_output=lambda check_name, check_text, catalog: check_text), \
                        patch("os.listdir", return_value=[]), patch.dict(os.environ, {"FULL": ""}), redirect_stdout(check_stdout):
                    self.assertEqual(run_landing_checks(), expected_exit)
                phase_timings = json.loads((Path(fixture_root) / ".build/check-phases.json").read_text())
                self.assertEqual(phase_timings.get("oracle_waiting"), True if expected_exit == 6 else None)
                self.assertEqual("make check: FAILED (status 1): " + app_tree_judge in check_stdout.getvalue(), app_tree_exit == 1)
                self.assertNotIn("make check: FAILED (status 6)", check_stdout.getvalue())

    def test_conform_unable_records_the_judge_and_diagnostic(self):
        main = CHECK["main"]
        command = "tools/conform --changed Foundation"
        diagnostic = "conform: the regression cases could not be run: the host cannot be launched (OSError: Cannot allocate memory)"
        table = []
        for part in range(1, 34):
            label = f"target part {part} (Foundation/Area{part})"
            table.extend([
                f"conform: time: {label} from 0 to 8 s: 1 build",
                f"conform: part-build: {label}: build 1, the part's first build, without {part} probes, built after 7 s",
            ])
        summary = "conform: Foundation: 10 public and 10 holdout probes run; no listed probe regressed"
        transcript = "\n".join([diagnostic, *table[:-1], "padding\n" * 3000, table[-1], summary])
        for conform_exit, lint_exit in ((3, 0), (3, 1), (1, 0), (0, 3)):
            with self.subTest(conform_exit=conform_exit, lint_exit=lint_exit), tempfile.TemporaryDirectory() as root:
                def git(*args, **options):
                    return {"merge-base": "base", "diff": "Sources/Foundation/demo.swift\0",
                            "ls-files": "", "symbolic-ref": "main"}[args[0]]

                def phase(name, commands, phases):
                    return [(check, conform_exit if check == command else lint_exit if check == "tools/lint-integrity" else 0,
                             transcript
                             if check == command else "lint diagnostic") for check in commands]

                output = io.StringIO()
                with patch.dict(main.__globals__, WT=root, git=git, phase=phase, flaky_entries=lambda: {},
                                HoldoutNames=lambda root: None), \
                        patch("os.listdir", side_effect=lambda path: ["Foundation"] if path.endswith("/probes") else []), \
                        patch.dict(os.environ, FULL=""), redirect_stdout(output):
                    self.assertEqual(main(), 1)
                phases = json.loads((Path(root) / ".build/check-phases.json").read_text())
                self.assertEqual(phases.get("judge_unable"), f"{command} (status 3):\n{diagnostic}" if conform_exit == 3 else None)
                lines = output.getvalue().splitlines()
                self.assertEqual([line for line in lines if line.startswith(("conform: time:", "conform: part-build:"))], table)
                self.assertIn(summary, lines)
                if conform_exit == 3:
                    self.assertIn(diagnostic, phases["judge_unable"].splitlines())

    def test_coregraphics_change_checks_foundation_clients(self):
        modules = CHECK["affected_modules"]
        available = {"Combine", "CoreFoundation", "CoreGraphics", "Foundation", "ImageIO", "QuartzCore", "UIKit"}
        for path in ("Sources/CoreGraphics/Geometry.swift",
                     "ThirdParty/swift-corelibs-foundation/Sources/CoreGraphics/CGFloat.swift"):
            self.assertEqual(modules([path], available), ["CoreFoundation", "CoreGraphics", "Foundation", "ImageIO", "QuartzCore", "UIKit"])
            self.assertEqual(modules([path], {"Foundation"}), ["Foundation"])
        self.assertEqual(modules(["Sources/QuartzCore/Transform.swift"], available), ["QuartzCore", "UIKit"])
        self.assertEqual(modules(["Sources/Foundation/Date.swift"], available), ["Foundation", "ImageIO", "UIKit"])
        self.assertEqual(modules(["Sources/ImageIO/ImageIO.swift"], available), ["ImageIO", "UIKit"])
        self.assertEqual(modules(["Sources/CoreFoundation/CoreFoundation.swift"], available), ["CoreFoundation"])
        self.assertEqual(modules(["Sources/Combine/Publisher.swift"], available), ["Combine"])

    def test_system_module_dependencies_select_clients(self):
        modules = CHECK["affected_modules"]
        system = {"AVFAudio", "AVFoundation", "Network", "Security", "CryptoKit", "DeviceCheck", "CoreImage", "Symbols"}
        available = system | {"SwiftUI", "UIKit"}
        for module, clients in (
            ("Foundation", sorted(available - {"Symbols"})),
            ("AVFAudio", ["AVFAudio", "AVFoundation"]),
            ("AVFoundation", ["AVFoundation"]),
            ("CoreImage", ["CoreImage", "SwiftUI", "UIKit"]),
            ("Symbols", ["SwiftUI", "Symbols", "UIKit"]),
            ("Network", ["Network"]),
        ):
            with self.subTest(module=module):
                self.assertEqual(modules([f"Sources/{module}/{module}.swift"], available), clients)

    def test_first_app_module_dependencies_select_clients(self):
        modules = CHECK["affected_modules"]
        available = {"CoreText", "SwiftUI", "SwiftData", "UserNotifications"}
        for module, clients in (
            ("Foundation", sorted(available)),
            ("CoreGraphics", sorted(available)),
            ("UIKit", ["SwiftUI"]),
            ("Combine", ["SwiftUI"]),
            ("QuartzCore", ["SwiftUI"]),
            ("ImageIO", ["SwiftUI"]),
        ):
            with self.subTest(module=module):
                self.assertEqual(modules([f"Sources/{module}/A.swift"], available), clients)
        for module in available:
            self.assertEqual(modules([f"Sources/{module}/A.swift"], available), [module])

    def test_cross_area_promotion_selects_the_other_module_for_check(self):
        modules = CHECK["affected_modules"]
        paths = ["Sources/UIKit/UIView.swift", "conformance/probes/Combine/Operators/public.swift"]
        self.assertEqual(modules(paths, {"UIKit", "Combine"}), ["Combine", "UIKit"])

    def test_a_probe_or_golden_selects_its_own_module_alone(self):
        modules = CHECK["affected_modules"]
        available = {"Combine", "CoreGraphics", "Foundation", "ImageIO", "QuartzCore", "UIKit"}
        for module in sorted(available):
            for path in (f"conformance/probes/{module}/Demo/a.swift", f"conformance/goldens/{module}/Demo/a.json",
                         f"conformance/goldens/_holdout/{module}/Demo/a.json", f"conformance/regressions/{module}/a.json",
                         "/".join(["conformance", "holdout", module, "Demo", "a.swift"])):
                with self.subTest(path=path):
                    self.assertEqual(modules([path], available), [module])
        # The code of a module still selects its clients, whatever is recorded beside it.
        self.assertEqual(modules(["conformance/probes/CoreGraphics/Demo/a.swift", "Sources/CoreGraphics/Geometry.swift"], available),
                         ["CoreGraphics", "Foundation", "ImageIO", "QuartzCore", "UIKit"])
        self.assertEqual(modules(["conformance/probes/Combine/Demo/a.swift", "Sources/Foundation/Date.swift"], available),
                         ["Combine", "Foundation", "ImageIO", "UIKit"])

    def test_mode_check_requires_its_diagnostic(self):
        command = "tools/some-new-check"
        self.assertIsNone(check_owner(command))
        self.assertEqual(check_owner(command, f"lint: {command} has a shebang but is not executable"), "implementer")


class FuzzChecks(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.fuzz = self.root / "fuzz"
        (self.fuzz / "minimize" / "tests").mkdir(parents=True)
        (self.fuzz / "Combine").mkdir()

    def plan(self, *paths, full=False):
        return CHECK["fuzz_checks"](self.root, paths, full)

    def test_combine_change(self):
        self.assertEqual(self.plan("fuzz/Combine/Generator.swift"), [TESTS, COMBINE])

    def test_new_module_is_planned_even_without_check_script(self):
        (self.fuzz / "Foundation").mkdir()
        self.assertEqual(self.plan("fuzz/Foundation/Interpreter.swift"), [TESTS, COMBINE, FOUNDATION])

    def test_conform_change(self):
        self.assertEqual(self.plan("tools/conform"), [TESTS, COMBINE])

    def test_comparator_change(self):
        # The fuzzers judge their cases by its functions.
        self.assertEqual(self.plan("tools/comparator/compare.py"), [TESTS, COMBINE])

    def test_unrelated_change(self):
        self.assertEqual(self.plan("Sources/Combine/Publisher.swift", "tools/conform-notes"), [])

    def test_full_check(self):
        self.assertEqual(self.plan(full=True), [TESTS, COMBINE])

    def test_listing_distinguishes_directories_from_files_and_preserves_case(self):
        (self.fuzz / "combine").mkdir()
        (self.fuzz / ".cache").mkdir()
        (self.fuzz / "README.md").touch()
        self.assertEqual(self.plan("tools/conform"), [TESTS, COMBINE, "tools/conform --fuzz combine --check"])

    def test_invalid_entries_fail_planning(self):
        for name, create in (
            ("Alias", lambda path: path.symlink_to(self.fuzz / "Combine")),
            ("Pipe", os.mkfifo),
            ("README.md", Path.mkdir),
        ):
            with self.subTest(name=name), tempfile.TemporaryDirectory() as root:
                directory = Path(root) / "fuzz"
                directory.mkdir()
                create(directory / name)
                with self.assertRaisesRegex(ValueError, f"invalid fuzzer directory {name!r}"):
                    CHECK["fuzz_checks"](root, ["tools/conform"], False)

    def test_failure_replay_accepts_only_command_shape(self):
        validate({TESTS: [], COMBINE: [], CHECK["flaky_tests"].VALIDATE: []}, CHECK)
        with self.assertRaises(UnknownCommand):
            validate({COMBINE + " && false": []}, CHECK)

    def test_failed_fuzzer_fails_check_and_names_module(self):
        def git(*args, **options):
            return {"merge-base": "base\n", "diff": "fuzz/Combine/Generator.swift\0", "ls-files": ""}[args[0]]

        def phase(name, commands, phases):
            return [(command, int(command == COMBINE), "") for command in commands]

        main = CHECK["main"]
        output = io.StringIO()
        with patch.dict(main.__globals__, WT=self.root, git=git, phase=phase, flaky_entries=lambda: {},
                        HoldoutNames=lambda root: None, failed_output=lambda command, body, held: body), \
             patch("os.listdir", return_value=[]), patch.dict("os.environ", {"FULL": ""}), redirect_stdout(output):
            self.assertEqual(main(), 1)
        self.assertIn("make check: FAILED (status 1): tools/conform --fuzz Combine --check", output.getvalue().splitlines())


if __name__ == "__main__":
    unittest.main()
