# SPDX-License-Identifier: Apache-2.0
"""Tests of the type-check that follows a failed build which names probes (README.md, "What a
run does", step 5): a run in parts with 1,000 probes that do not compile, whose stand-in build
names about five of them to a failed build, as the builds of the kept branch of
`Foundation/ValueClasses` did, settles in two builds a part from nothing, after a change of the
package, and from the shared record, with the verdicts of a build that names every error at
once; probes with an error only a later stage of the compiler finds, which the builds find
after one type-check a part; a failed job of few primary sources, with no file list or file
map; and what a frontend that fails, is ended, or is of no source of the stage does.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import io
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
import test_at_once as twins  # noqa: E402
import test_runner as stand  # noqa: E402

# Stands in for swift-frontend in a type-check: every primary source that holds DOES_NOT_COMPILE
# (or NEEDS_API without Sources/Api.swift) gets the error the stand-in build gives it, but for one
# that also holds AFTER_TYPE_CHECK, whose error is one only a later stage of the compiler finds, on
# standard error, as `-diagnostic-style llvm` writes it; the status is 1 when it gave an error.
# It refuses (status 9) a command line that still holds what is the build's job's own, and, as
# swift-frontend refuses outputs whose number is not that of the primary sources, one that holds an
# option naming an output with an error in no file (status 1). In `frontend.mode`: `status 2` ends
# with that status and no diagnostic, `signal` kills itself, `elsewhere` gives an error in a file
# outside the stage and none of the primaries', `no file` an error in no file and status 1 whatever
# the primary sources are, `share` the same only when UNPLACED is in one of them, and `share, then
# signal` as `share` but that it kills itself when the runner's own `ok` is its only primary source.
FRONTEND = r'''#!/usr/bin/env python3
import json, os, signal, sys
root = os.getcwd()
mode = open(os.path.join(root, "frontend.mode")).read().strip() if os.path.exists(os.path.join(root, "frontend.mode")) else ""
argv = sys.argv[1:]
with open(os.path.join(root, "frontend.calls"), "a") as f:
    f.write(json.dumps(argv) + "\n")
if argv[:2] != ["-frontend", "-typecheck"] or any(word in argv for word in ("-c", "-o", "-primary-file", "-index-store-path", "-color-diagnostics")) \
        or argv.count("-filelist") != 1 or argv.count("-primary-filelist") != 1 or argv[-6:-4] != ["-diagnostic-style", "llvm"]:
    sys.exit(9)
every = open(argv[argv.index("-filelist") + 1]).read().split()
primaries = open(argv[argv.index("-primary-filelist") + 1]).read().split()
if not set(primaries) <= set(every):
    sys.exit(9)
if any(word.startswith(("-emit-", "-serialize-", "-save-")) and word.endswith("-path") for word in argv):
    sys.stderr.write("<unknown>:0: error: the number of outputs does not match the number of primary sources\n")
    sys.exit(1)
if mode == "no file":
    sys.stderr.write("error: no input files\n")
    sys.exit(1)
if mode.startswith("share"):
    if any("UNPLACED" in open(path).read() for path in primaries):
        sys.stderr.write("<unknown>:0: error: an error without a place\n")
        sys.exit(1)
    if mode == "share, then signal" and len(primaries) == 1 and primaries[0].endswith("_ok.swift"):
        os.kill(os.getpid(), signal.SIGKILL)
if mode == "status 2":
    sys.exit(2)
if mode == "signal":
    os.kill(os.getpid(), signal.SIGKILL)
if mode == "elsewhere":
    sys.stderr.write("%s:1:1: error: broken elsewhere\n" % os.path.join(root, "Sources", "Thing.swift"))
    sys.exit(1)
failed = False
for path in primaries:
    text = open(path).read()
    if "AFTER_TYPE_CHECK" in text:
        continue
    if "DOES_NOT_COMPILE" in text or ("NEEDS_API" in text and not os.path.exists(os.path.join(root, "Sources", "Api.swift"))):
        sys.stderr.write("%s:2:5: error: cannot find 'missingAPI' in scope\n" % path)
        failed = True
sys.exit(1 if failed else 0)
'''

AREAS = ["Area%02d" % index for index in range(12)]
PER_AREA = 150
# 1,000 of the 1,800 probes do not compile: five of every nine, in every area.
NAMES = ["Mod/%s/p%03d" % (area, index) for area in AREAS for index in range(PER_AREA)]
BROKEN = [name for position, name in enumerate(NAMES) if position % 9 < 5][:1000]
# About what a failed build of the kept branch named: 930 probes in 200 builds.
NAMED_PER_BUILD = 5


def words(path):
    with open(path) as f:
        return f.read().split()


class Settles(unittest.TestCase):
    def setUp(self):
        self.home = os.path.realpath(tempfile.mkdtemp(prefix="nashi-settles-"))
        self.addCleanup(shutil.rmtree, self.home, True)
        # The counts below are those of a machine with memory to spare, whatever this one has free.
        ample = unittest.mock.patch.object(runner, "available_memory", return_value=2 ** 50)
        ample.start()
        self.addCleanup(ample.stop)

    def tree(self, mode, names=NAMES, broken=BROKEN, later=()):
        tree = stand.Tree(self)
        for name in names:
            tree.probe(name, extra="DOES_NOT_COMPILE AFTER_TYPE_CHECK" if name in later else "DOES_NOT_COMPILE" if name in broken else "")
        tree.write("frontend", FRONTEND)
        os.chmod(tree.path("frontend"), 0o755)
        tree.mode("gateway", mode)
        return tree

    def run_tree(self, tree, builds=None, record=None):
        """Runs the tree in parts of one area each. Returns the runner, the stop (None for a
        run that finished) and what it printed on standard error."""
        made = tree.new_runner()
        made.part_probes = PER_AREA
        made.shared = None if record is None else runner.Shared(record, "toolchain")
        if builds is not None:
            made.max_builds = builds
        printed, stop = io.StringIO(), None
        with contextlib.redirect_stderr(printed):
            try:
                made.run().close()
            except runner.Stop as caught:
                stop = caught
        return made, stop, printed.getvalue()

    def documents(self, tree, names=NAMES):
        return {name: tree.document(name) for name in names}

    def frontend_calls(self, tree):
        if not os.path.exists(tree.path("frontend.calls")):
            return []
        with open(tree.path("frontend.calls")) as f:
            return [json.loads(line) for line in f]

    def test_a_run_in_parts_with_a_thousand_probes_that_do_not_compile_settles_in_two_builds_a_part(self):
        # What a build that names every error at once leaves out, and the verdicts it gives.
        whole = self.tree("")
        _, stop, _ = self.run_tree(whole)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(len(whole.gateway_calls()), len(AREAS) * 2)
        expected = self.documents(whole)
        self.assertEqual(sorted(name for name, document in expected.items() if document.get("status") == "build_error"), sorted(BROKEN))

        # The stand-in names five a failed build at most: without the type-check a budget of 40
        # builds finds at most 200 of the 1,000.
        alone = self.tree("waves %d" % NAMED_PER_BUILD)
        _, stop, _ = self.run_tree(alone, builds=39)
        self.assertIsNotNone(stop)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertIn("after 1 builds of parts and 39 of the search", stop.message)
        found = re.search(r"with (\d+) of the (\d+) probes left out so far", stop.message)
        self.assertIsNotNone(found, stop.message)
        self.assertLessEqual(int(found.group(1)), NAMED_PER_BUILD * 40)

        # The same stand-in with the command line of its failed job in the log: from nothing,
        # one failed build and one that succeeds for every part.
        fresh = self.tree("waves %d frontend" % NAMED_PER_BUILD)
        made, stop, printed = self.run_tree(fresh)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(len(fresh.gateway_calls()), len(AREAS) * 2)
        self.assertEqual(made.builds, len(AREAS) * 2)
        self.assertEqual(printed.count("conform: the type-check of the stage of build "), len(AREAS))
        self.assertEqual(self.documents(fresh), expected)
        calls = self.frontend_calls(fresh)
        # As many frontends at once as the build had CPUs for each part, and every source of the
        # stage a primary source of one of them, once (the lists are those of the last part).
        every = words(calls[0][calls[0].index("-filelist") + 1])
        count = min(len(os.sched_getaffinity(0)), len(every))
        self.assertEqual(len(calls), len(AREAS) * count)
        primaries = [path for call in calls[:count] for path in words(call[call.index("-primary-filelist") + 1])]
        self.assertEqual(sorted(primaries), sorted(every))

        # After a change of the package every entry is tried again: two builds a part.
        fresh.write("Sources/Api.swift", "// a change of the package\n")
        made, stop, printed = self.run_tree(fresh)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(made.builds, len(AREAS) * 2)
        self.assertEqual(self.documents(fresh), expected)

        # A fresh worktree with the record of a run of another: two builds a part.
        record = os.path.join(self.home, "record")
        main = self.tree("waves %d frontend" % NAMED_PER_BUILD)
        _, stop, _ = self.run_tree(main, record=record)
        self.assertIsNone(stop, stop and stop.message)
        other = self.tree("waves %d frontend" % NAMED_PER_BUILD)
        made, stop, printed = self.run_tree(other, record=record)
        self.assertIsNone(stop, stop and stop.message)
        hinted = re.findall(r"^conform: (\d+) probes that a run of this or another worktree found not to compile", printed, re.M)
        self.assertEqual((len(hinted), sum(int(count) for count in hinted)), (len(AREAS), len(BROKEN)))
        self.assertEqual(made.builds, len(AREAS) * 2)
        self.assertEqual(self.documents(other), expected)

    def replaced(self, text, old, new):
        self.assertEqual(text.count(old), 1)
        return text.replace(old, new)

    def small(self, frontend_mode, gateway_mode="waves 2 frontend"):
        names = ["Mod/Area/p%02d" % index for index in range(60)]
        broken = names[::3]
        tree = self.tree(gateway_mode, names=names, broken=broken)
        if frontend_mode:
            tree.mode("frontend", frontend_mode)
        return tree, names, broken

    def test_probes_only_the_build_names_are_found_by_the_builds_after_one_type_check_a_part(self):
        # Two parts of 60 probes; in each, 20 do not compile, 8 of them with an error that only a
        # later stage of the compiler finds. The stand-in build names 2 a failed build.
        names = ["Mod/%s/p%02d" % (area, index) for area in AREAS[:2] for index in range(60)]
        broken = [name for position, name in enumerate(names) if position % 3 == 0]
        later = broken[1::5] + broken[2::5]
        tree = self.tree("waves 2 frontend", names=names, broken=broken, later=later)
        made = tree.new_runner()
        made.part_probes = 60
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            made.run().close()
        printed = printed.getvalue()
        self.assertEqual(len(later), 16)
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), sorted(broken))
        # One type-check a part, after its first failed build; its count of CPUs of frontends each.
        checks = re.findall(r"^conform: the type-check of the stage of build (\d+) named (\d+) more probes that do not compile$", printed, re.M)
        self.assertEqual(len(checks), 2)
        calls = self.frontend_calls(tree)
        first = words(calls[0][calls[0].index("-filelist") + 1])
        last = words(calls[-1][calls[-1].index("-filelist") + 1])
        count = min(len(os.sched_getaffinity(0)), len(first))
        self.assertEqual(len(calls), count + min(len(os.sched_getaffinity(0)), len(last)))
        # Two good probes lie between any two that do not compile, so a failed build names one.
        # Of a part, the first build names one that a type-check finds, the type-check the other
        # 11 of those, and one failed build each the 8 with a later error; then one build succeeds.
        self.assertEqual([int(more) for _, more in checks], [11, 11])
        self.assertEqual(made.builds, 2 * (1 + 8 + 1))
        self.assertEqual([int(build) for build, _ in checks], [1, 11])

    def test_merging_real_frontend_shares_can_change_probe_verdicts(self):
        # A declaration collision is diagnosed in each primary separately, but only
        # once when both declarations are primary in the same frontend.
        made = runner.Runner(self.home, limiter=[])
        compiler = shutil.which("swiftc")
        self.assertIsNotNone(compiler)
        bodies = ["func a() { missingA() }", "func b() { missingB() }\nfunc duplicated() {}",
                  "func c() {}\nfunc duplicated() {}"]
        probes = [runner.Probe("Mod/Area" + name + "/" + name, False, name,
                               ("// SPDX-License-Identifier: Apache-2.0\n" + body + "\n").encode())
                  for name, body in zip("abc", bodies)]
        files = []
        for probe in probes:
            path = os.path.join(made.stage, *probe.staged_parts())
            os.makedirs(os.path.dirname(path), exist_ok=True)
            made.replace(path, probe.source)
            files.append(path)
        table = os.path.join(os.path.dirname(files[0]), "zz.swift")
        made.replace(table, b"// SPDX-License-Identifier: Apache-2.0\n")
        command = [compiler, "-frontend", "-c", "-diagnostic-style", "llvm", "-primary-file",
                   *files, table, "-o", os.path.join(self.home, "a.o")]
        build = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(build.returncode, 1, build.stderr)
        blamed, stray = made.blame({"diagnostics": made.log_diagnostics(build.stderr)}, probes, table, [])
        self.assertEqual(stray, [])
        self.assertEqual(blamed, {"Mod/Areaa/a": "conformance/probes/Mod/Areaa/a.swift:2:12: error: cannot find 'missingA' in scope"})
        log = os.path.join(self.home, "build.log")
        made.replace(log, (runner.FAILED_FRONTEND + "\n" + shlex.join(command) + "\n" + build.stderr).encode())
        results = []
        for count in (3, 1):
            with unittest.mock.patch.object(runner, "frontends", return_value=count):
                checked = made.type_check({"log": log}, probes, table, [])
            self.assertIsNotNone(checked)
            results.append({**checked, **blamed})
        duplicate = "conformance/probes/Mod/Area{0}/{0}.swift:3:6: error: invalid redeclaration of 'duplicated()'"
        b_error = "conformance/probes/Mod/Areab/b.swift:2:12: error: cannot find 'missingB' in scope"
        self.assertEqual(results[0], {**blamed, "Mod/Areab/b": duplicate.format("b") + "\n" + b_error,
                                      "Mod/Areac/c": duplicate.format("c")})
        self.assertEqual(results[1], {**blamed, "Mod/Areab/b": duplicate.format("b") + "\n" + b_error})
        # The subsequent build of the merged share's remaining probe succeeds.
        survivor = subprocess.run([compiler, "-frontend", "-c", "-primary-file", files[2], table,
                                   "-o", os.path.join(self.home, "c.o")],
                                  capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(survivor.returncode, 0, survivor.stderr)

    def test_import_resolution_preserves_real_frontend_verdicts_and_diagnostics(self):
        made = runner.Runner(self.home, limiter=[])
        compiler = shutil.which("swiftc")
        self.assertIsNotNone(compiler)
        bodies = ["import NashiFixtureMissing\nfunc a() { missingA() }",
                  "import NashiFixtureMissing\nfunc b() { missingB() }",
                  "func c() { missingC() }", "func d() {}"]
        probes = [runner.Probe("Mod/Area/" + name, False, name,
                               ("// SPDX-License-Identifier: Apache-2.0\n" + body + "\n").encode())
                  for name, body in zip("abcd", bodies)]
        files = []
        for probe in probes:
            path = os.path.join(made.stage, *probe.staged_parts())
            os.makedirs(os.path.dirname(path), exist_ok=True)
            made.replace(path, probe.source)
            files.append(path)
        table = os.path.join(os.path.dirname(files[0]), "zz.swift")
        made.replace(table, b"// SPDX-License-Identifier: Apache-2.0\n")
        command = [compiler, "-frontend", "-c", "-diagnostic-style", "llvm", "-primary-file",
                   *files, table, "-o", os.path.join(self.home, "a.o")]
        build = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(build.returncode, 1, build.stderr)
        diagnostics = made.log_diagnostics(build.stderr)
        log = os.path.join(self.home, "build.log")
        made.replace(log, (runner.FAILED_FRONTEND + "\n" + shlex.join(command) + "\n" + build.stderr).encode())
        answer = {"log": log, "diagnostics": diagnostics}
        import_error = "conformance/probes/Mod/Area/%s.swift:2:8: error: no such module 'NashiFixtureMissing'"
        expected = {"Mod/Area/a": import_error % "a", "Mod/Area/b": import_error % "b"}
        results, invocations = [], []
        for build_answer, action in (({"log": log}, "-typecheck"), (answer, "-resolve-imports")):
            with unittest.mock.patch.object(runner, "frontends", return_value=3), \
                    unittest.mock.patch.object(made, "tools_at_once", wraps=made.tools_at_once) as calls:
                checked = made.type_check(build_answer, probes, table, [])
            self.assertEqual(calls.call_count, 1)
            self.assertEqual([argv[2] for argv in calls.call_args.args[0]], [action] * 3)
            invocations.append(calls.call_args.args[0])
            self.assertEqual(checked, {"Mod/Area/a": "\n".join([import_error % "a"] * 3)})
            blamed, stray = made.blame(answer, probes, table, [])
            self.assertEqual(stray, [])
            made.blame_importers(probes, blamed)
            blamed.update({key: value for key, value in checked.items() if key not in blamed})
            made.blame_importers(probes, blamed)
            self.assertEqual(blamed, expected)
            # Once the missing imports are removed, the other failing probe is found by the build.
            remaining = subprocess.run([compiler, "-frontend", "-c", "-diagnostic-style", "llvm",
                                        "-primary-file", *files[2:], table, "-o", os.path.join(self.home, "c.o")],
                                       capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(remaining.returncode, 1, remaining.stderr)
            more, stray = made.blame({"diagnostics": made.log_diagnostics(remaining.stderr)}, probes, table, [])
            self.assertEqual(stray, [])
            blamed.update(more)
            survivor = subprocess.run([compiler, "-frontend", "-c", "-primary-file", files[3], table,
                                       "-o", os.path.join(self.home, "d.o")], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(survivor.returncode, 0, survivor.stderr)
            results.append(blamed)
        expected["Mod/Area/c"] = "conformance/probes/Mod/Area/c.swift:2:12: error: cannot find 'missingC' in scope"
        self.assertEqual(results, [expected, expected])
        self.assertEqual(invocations[1], [argv[:2] + ["-resolve-imports"] + argv[3:] for argv in invocations[0]])

        # If diagnostics after a fatal error are requested, body errors are visible and must be checked.
        command.insert(3, "-show-diagnostics-after-fatal")
        made.replace(log, (runner.FAILED_FRONTEND + "\n" + shlex.join(command) + "\n").encode())
        with unittest.mock.patch.object(runner, "frontends", return_value=3), \
                unittest.mock.patch.object(made, "tools_at_once", wraps=made.tools_at_once) as calls:
            checked = made.type_check(answer, probes, table, [])
        self.assertEqual(calls.call_count, 1)
        self.assertEqual([argv[2] for argv in calls.call_args.args[0]], ["-typecheck"] * 3)
        self.assertEqual(checked["Mod/Area/c"], expected["Mod/Area/c"])

        # A preflight whose answer is neither just a fatal import nor a successful full type-check
        # cannot decide any verdict. The original shares run in that case.
        command.remove("-show-diagnostics-after-fatal")
        made.replace(log, (runner.FAILED_FRONTEND + "\n" + shlex.join(command) + "\n").encode())
        real = made.tools_at_once
        another_error = "a.swift:2:8: error: no such module 'NashiFixtureMissing'\nb.swift:2:8: error: expected expression"
        for status, message in ((0, ""), (1, "error: unknown option"), (1, another_error), (2, ""), (-9, "")):
            with self.subTest(status=status, message=message):
                def preflight(commands, timeout, cwd=None):
                    if commands[0][2] == "-resolve-imports":
                        return [(status, message)] * len(commands)
                    return real(commands, timeout, cwd=cwd)

                with unittest.mock.patch.object(runner, "frontends", return_value=3), \
                        unittest.mock.patch.object(made, "tools_at_once", side_effect=preflight) as other:
                    checked = made.type_check(answer, probes, table, [])
                self.assertEqual(other.call_count, 2)
                self.assertEqual([argv[2] for argv in other.call_args_list[1].args[0]], ["-typecheck"] * 3)
                self.assertEqual(checked, {"Mod/Area/a": "\n".join([import_error % "a"] * 3)})

        # A syntax diagnostic before the fatal import is a different preflight answer. The
        # real compiler must take the full path and preserve that diagnostic as well.
        probes[0] = runner.Probe(probes[0].id, False, "a", b"// SPDX-License-Identifier: Apache-2.0\nfunc a() { let x = }\n")
        made.replace(files[0], probes[0].source)
        build = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(build.returncode, 1, build.stderr)
        made.replace(log, (runner.FAILED_FRONTEND + "\n" + shlex.join(command) + "\n" + build.stderr).encode())
        answer = {"log": log, "diagnostics": made.log_diagnostics(build.stderr)}
        with unittest.mock.patch.object(runner, "frontends", return_value=3):
            previous = made.type_check({"log": log}, probes, table, [])
            with unittest.mock.patch.object(made, "tools_at_once", wraps=made.tools_at_once) as calls:
                optimized = made.type_check(answer, probes, table, [])
        self.assertEqual([call.args[0][0][2] for call in calls.call_args_list], ["-resolve-imports", "-typecheck"])
        self.assertEqual(optimized, previous)
        self.assertEqual(optimized["Mod/Area/a"], "conformance/probes/Mod/Area/a.swift:2:20: error: expected initial value after '='")
        self.assertEqual(optimized["Mod/Area/b"], "\n".join([import_error % "b"] * 3))

    def test_a_frontend_that_ends_with_another_status_ends_the_run_and_its_output_is_kept(self):
        tree, _, _ = self.small("status 2")
        _, stop, _ = self.run_tree(tree)
        self.assertIsNotNone(stop)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertRegex(stop.message, r"\Athe type-check of the stage after build 1 ended with status 2; what it said is in "
                                       r"\.build/conform/conformance/holdout/type-check/said-\d+\.txt\Z")

    def test_a_failed_job_of_few_primaries_without_file_list_or_map_gives_a_type_check_of_no_output(self):
        tree, names, broken = self.small("", "waves 2 frontend bare")
        made, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(made.builds, 2)
        # The build names the one broken probe of its first wave (p00, p01); the type-check the rest.
        self.assertEqual(printed.count("conform: the type-check of the stage of build 1 named %d more probes that do not compile\n"
                                       % (len(broken) - 1)), 1)
        calls = self.frontend_calls(tree)
        self.assertGreater(len(calls), 0)
        for call in calls:
            self.assertEqual([word for word in call if word.startswith("/out/") or word.endswith("-path")], [])
        # Every source of the stage, from the job's arguments, a primary source of one frontend, once.
        every = words(calls[0][calls[0].index("-filelist") + 1])
        self.assertEqual(len(every), len(set(every)))
        primaries = [path for call in calls for path in words(call[call.index("-primary-filelist") + 1])]
        self.assertEqual(sorted(primaries), sorted(every))
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)

    def test_a_frontend_that_ends_with_status_1_and_no_error_in_a_file_ends_the_run(self):
        tree, _, _ = self.small("no file")
        _, stop, _ = self.run_tree(tree)
        self.assertIsNotNone(stop)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertRegex(stop.message, r"\Athe type-check of the stage after build 1 ended with status 1 and named no error in a file; "
                                       r"what it said is in \.build/conform/conformance/holdout/type-check/said-\d+\.txt\Z")

    def test_an_error_in_no_file_of_one_share_leaves_that_share_to_the_builds(self):
        for mode in ("share", "share, then signal"):
            with self.subTest(mode=mode):
                tree, names, broken = self.small(mode)
                tree.probe(broken[-1], extra="DOES_NOT_COMPILE UNPLACED thing")
                made, stop, printed = self.run_tree(tree)
                self.assertIsNone(stop, stop and stop.message)
                shares = [words(call[call.index("-primary-filelist") + 1]) for call in self.frontend_calls(tree)]
                self.assertEqual(printed.count("conform: 1 of the %d frontends of the type-check of the stage of build 1 gave an error in no file; "
                                               "the builds find its source\n" % (len(shares) - 1)), 1)
                self.assertEqual(len(shares[-1]), 1)
                self.assertTrue(shares[-1][0].endswith("_ok.swift"), shares[-1])
                self.assertIn("more probes that do not compile", printed)
                self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)

    def test_a_frontend_that_is_ended_names_nothing_and_the_builds_go_on_with_the_same_verdicts(self):
        tree, names, broken = self.small("signal")
        made, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertIn("conform: a frontend of the type-check of the stage of build 1 was ended; the build names what it named\n", printed)
        self.assertNotIn("more probes that do not compile", printed)
        self.assertGreater(made.builds, 3)
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)

    def test_an_error_outside_the_stage_names_no_probe(self):
        tree, names, broken = self.small("elsewhere")
        made, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertNotIn("more probes that do not compile", printed)
        self.assertGreater(made.builds, 3)
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)

    def test_a_job_that_does_not_compile_the_stage_is_not_type_checked(self):
        tree, names, broken = self.small("")
        # The gateway's file list then lacks the stage's table.
        gateway = tree.path("gateway")
        with open(gateway) as f:
            text = f.read()
        with open(gateway, "w") as f:
            f.write(self.replaced(text, 'sorted(path for path in files if path.endswith(".swift"))',
                                 'sorted(path for path in files if path.endswith(".swift") and not path.endswith("RegisteredProbes.swift"))'))
        made, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertIn("conform: the failed job of build 1 does not compile the sources of this stage; no type-check follows it\n", printed)
        self.assertEqual(self.frontend_calls(tree), [])
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)

    def test_the_frontends_of_a_type_check_fit_in_half_of_the_free_memory(self):
        each = runner.FRONTEND_MEMORY
        for sources, cpus, free, parts, expected in (
                (400, 32, 64 * each, 1, 32), (400, 32, 24 * each, 1, 12), (400, 32, 24 * each, 2, 6), (400, 32, 2 * each, 1, 1),
                (400, 32, 24 * each, 8, 1), (400, 32, 0, 1, 1), (3, 32, 64 * each, 1, 3), (400, 32, None, 8, 32), (400, 4, 64 * each, 0, 4)):
            with self.subTest(sources=sources, cpus=cpus, free=free, parts=parts), \
                    unittest.mock.patch.object(runner, "available_memory", return_value=free):
                self.assertEqual(runner.frontends(sources, cpus, parts), expected)
        pool = runner.Pool(self.home, 3)
        first, second = pool.take(), pool.take()
        self.assertEqual(pool.held(), 2)
        pool.give(*first)
        pool.give(*second)
        self.assertEqual(pool.held(), 0)
        unittest.mock.patch.stopall()
        self.assertTrue(0 < runner.available_memory() < 2 ** 50)

    def test_a_log_that_is_no_regular_file_gives_no_type_check(self):
        tree, names, broken = self.small("")
        gateway = tree.path("gateway")
        with open(gateway) as f:
            text = f.read()
        with open(gateway, "w") as f:
            f.write(self.replaced(text, 'if frontend_log:\n    answer["log"] = frontend_log\n', 'if frontend_log:\n    answer["log"] = os.devnull\n'))
        made, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(self.frontend_calls(tree), [])
        self.assertEqual(sorted(name for name in names if tree.document(name).get("status") == "build_error"), broken)


class SameAsSerial(twins.Twins):
    """A run at once with the type-check settles what the serial run of the same tree settles."""

    def test_the_type_check_settles_at_once_as_serially(self):
        def made_with_frontend(made):
            self.probes(made, rows=False)
            made.write("frontend", FRONTEND)
            os.chmod(made.path("frontend"), 0o755)
            made.mode("gateway", "waves 1 frontend")
        self.both(made_with_frontend)
        said = self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.assertIn("conform: the type-check of the stage of build ", said)
        self.assertIn("conform: the type-check of the stage of build ", self.serial.errors)
        self.both(lambda made: made.write("Sources/Api.swift", "// the API\n"))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))
        self.both(lambda made: os.unlink(made.path("Sources", "Api.swift")))
        self.run_both(kinds=(runner.PUBLIC, runner.HOLDOUT))


if __name__ == "__main__":
    unittest.main()
