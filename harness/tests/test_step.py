#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/step (PROMPT_AMENDMENTS item 37 (b)), run by `make check` through
test_merge_request.py.

Every step runs for real in a repository of its own with the real harness/item and commit-msg hook;
the commands a step runs that would need the Mac, the comparator, or the build daemon
(harness/oracle-request, tools/conform, harness/build-request, the fuzzer, the minimizer) are
stand-ins that print what their documents say they print. Each test reads the one JSON line the step
printed, which a helper returns unchanged and a workflow branches on.
"""
import json
import os
import shutil
import subprocess
import tempfile
import textwrap
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GIT_ENV = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
GIT_ENV.update(GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
AREA = "Foundation/IndexSet"
UNIT = "M4/unit"


def git(repo, *args, check=True):
    proc = subprocess.run(["git", "-C", repo] + list(args), capture_output=True, text=True, env=GIT_ENV)
    if check and proc.returncode != 0:
        raise AssertionError("git %s: %s" % (" ".join(args), proc.stderr))
    return proc.stdout


def write(repo, path, text, mode=None):
    full = os.path.join(repo, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w") as f:
        f.write(text)
    if mode:
        os.chmod(full, mode)


MESSAGE = "[M4][harness] %s\n\nA change made by the test, to give the unit a commit.\n\nItem: %s\n"


class StepCase(unittest.TestCase):
    """A repository whose main holds harness/step, harness/item, and the commit-msg hook, and a shard
    branch checked out in it, as in a shard worktree."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = os.path.join(self.tmp.name, "repo")
        os.makedirs(os.path.join(self.repo, "harness"))
        git(self.repo, "init", "-q", "-b", "main")
        git(self.repo, "config", "commit.gpgsign", "false")
        for name in ("step", "item", "commit-template.txt"):
            shutil.copy2(os.path.join(ROOT, "harness", name), os.path.join(self.repo, "harness", name))
        shutil.copytree(os.path.join(ROOT, "harness", "git-hooks"), os.path.join(self.repo, "harness", "git-hooks"))
        os.makedirs(os.path.join(self.repo, "tools"))
        shutil.copy2(os.path.join(ROOT, "tools", "api-docs-merge"), os.path.join(self.repo, "tools", "api-docs-merge"))
        write(self.repo, ".gitignore", ".harness/\n")
        write(self.repo, "conformance/probes/%s/a.swift" % AREA, "// a\n")
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "[M4][harness] Start\n\nThe tree the test starts from.")
        git(self.repo, "config", "core.hooksPath", "harness/git-hooks")
        git(self.repo, "checkout", "-q", "-b", "shard-0")

    def tearDown(self):
        subprocess.run(["pkill", "-f", self.tmp.name], capture_output=True)
        self.tmp.cleanup()

    def step(self, *args, status=0):
        proc = subprocess.run([os.path.join(self.repo, "harness", "step")] + list(args), cwd=self.repo, capture_output=True,
                              text=True, env=GIT_ENV, timeout=120)
        lines = proc.stdout.splitlines()
        self.assertEqual(len(lines), 1, "harness/step prints one line: %r %r" % (proc.stdout, proc.stderr))
        self.assertEqual(proc.returncode, status, proc.stdout + proc.stderr)
        answer = json.loads(lines[0])
        self.assertEqual(lines[0], json.dumps(answer, separators=(",", ":"), sort_keys=True), "one line of compact JSON")
        return answer

    def commit(self, path, text, unit=UNIT, subject="Change a file"):
        write(self.repo, path, text)
        git(self.repo, "add", "--", path)
        proc = subprocess.run(["git", "-C", self.repo, "commit", "-q", "-F", "-", "--", path], input=MESSAGE % (subject, unit),
                              capture_output=True, text=True, env=GIT_ENV)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return git(self.repo, "rev-parse", "HEAD").strip()

    def last_message(self):
        return git(self.repo, "log", "-1", "--format=%B")

    def trailer(self):
        return git(self.repo, "log", "-1", "--format=%(trailers:key=Item,valueonly)").strip()

    def stub(self, path, script):
        write(self.repo, path, "#!/usr/bin/env bash\n" + textwrap.dedent(script), 0o755)


class CommitsStepTest(StepCase):
    def test_a_unit_without_commits_lists_none_with_status_0(self):
        self.assertEqual(self.step("commits", UNIT), {"exitStatus": 0, "commits": []})

    def test_the_commits_of_the_unit_and_no_other(self):
        first = self.commit("a.txt", "1\n")
        self.commit("b.txt", "2\n", unit="M4/other")
        second = self.commit("c.txt", "3\n")
        self.assertEqual(self.step("commits", UNIT), {"exitStatus": 0, "commits": [first, second]})

    def test_a_failure_of_harness_item_is_its_status_and_never_no_commits(self):
        self.commit("a.txt", "1\n")
        self.stub("harness/item", 'echo "item: broken" >&2; exit 3\n')
        self.assertEqual(self.step("commits", UNIT), {"exitStatus": 3, "commits": [], "detail": "item: broken"})

    def test_lines_that_are_not_commit_names_are_no_list(self):
        self.stub("harness/item", 'echo "not a commit"\n')
        answer = self.step("commits", UNIT)
        self.assertEqual((answer["exitStatus"], answer["commits"]), (-1, []))

    def test_authored_commits_leave_out_a_commit_of_the_quarantine_list_alone(self):
        listed = self.commit("conformance/quarantine.txt", AREA + "/a\n")
        memo = self.commit("docs/spec/memo.md", "memo\n")
        self.assertEqual(self.step("commits", UNIT)["commits"], [listed, memo])
        self.assertEqual(self.step("authored-commits", UNIT), {"exitStatus": 0, "commits": [memo]})

    def test_revert_undoes_the_unit_and_says_so(self):
        self.commit("a.txt", "1\n")
        answer = self.step("revert", UNIT)
        self.assertEqual(answer["exitStatus"], 0, answer)
        self.assertFalse(os.path.exists(os.path.join(self.repo, "a.txt")))
        self.stub("harness/item", 'echo "could not revert abc"; exit 1\n')
        self.assertEqual(self.step("revert", UNIT), {"exitStatus": 1, "detail": "could not revert abc"})

    def test_a_command_line_that_cannot_be_used_is_status_2(self):
        self.assertIn("error", self.step("no-such-step", status=2))
        for args in (("commits",), ("commits", "bad id!")):
            with self.subTest(args=args):
                answer = self.step(*args, status=2)
                self.assertEqual(sorted(answer), ["commits", "detail", "exitStatus"])
                self.assertEqual((answer["exitStatus"], answer["commits"]), (-1, []))
                self.assertIn("harness/step commits: ", answer["detail"])


class FailureFieldsTest(StepCase):
    """A step that cannot be carried out prints the fields of its own schema, with the values that say
    so and the reason in the schema's text field, so that a helper returns a line the workflow can
    read and never invents the fields (PROMPT_AMENDMENTS item 37 (b), RULEBOOK R54)."""

    def test_each_step_given_a_bad_command_line_prints_its_own_fields(self):
        cases = {
            ("authored-commits",): ({"exitStatus": -1, "commits": []}, "detail"),
            ("revert",): ({"exitStatus": -1}, "detail"),
            ("goldens", "Bad"): ({"exitStatus": -1, "uncommitted": -1}, "detail"),
            ("quarantine", "Bad"): ({"exitStatus": -1, "own": -1, "other": -1, "missing": -1}, "detail"),
            ("commit-goldens", AREA): ({"committed": False}, "summary"),
            ("commit-quarantine", AREA, "--item", UNIT): ({"committed": False}, "summary"),
            ("queue-merge", "--item", UNIT): ({"queued": False, "requestId": ""}, "reason"),
            ("app-build",): ({"built": False, "launched": False, "unresolved": [], "traps": [], "otherErrors": []}, "problem"),
            ("state", "Bad"): ({"exitStatus": -1, "printedJson": False, "publicProbes": 0, "holdoutProbes": 0, "publicWithoutGolden": 0,
                                "holdoutWithoutGolden": 0}, "detail"),
            ("regressions",): ({"exitStatus": -1, "failing": [], "printedCount": False, "passed": 0, "total": 0}, "detail"),
            ("rebuild", "x"): ({"exitStatus": -1, "errorCount": 0, "files": []}, "detail"),
            ("fuzz", "--module", "Combine"): ({"exitStatus": -1, "printedSummary": False, "cases": 0, "diffs": 0, "diffFiles": [],
                                               "simulatorCrashes": [], "unstable": [], "output": ""}, "detail"),
            ("oracle", AREA, "--wait", "x"): ({"exitStatus": -1, "goldens": 0, "quarantined": [], "rejected": [], "oracleReachable": True}, "detail"),
            ("wait", "failing-" + AREA.replace("/", "_")): ({"exitStatus": -1, "failing": []}, "detail"),
        }
        for args, (fields, text) in cases.items():
            with self.subTest(args=args):
                answer = self.step(*args, status=2)
                self.assertEqual(sorted(answer), sorted(list(fields) + [text]))
                self.assertEqual({k: answer[k] for k in fields}, fields)
                self.assertTrue(answer[text].startswith("harness/step %s" % args[0]), answer[text])

    def test_a_failure_of_the_step_itself_is_status_1_in_the_fields_of_the_step_that_named_the_run(self):
        run = os.path.join(self.repo, ".harness", "step", "gap-" + AREA.replace("/", "_"))
        os.makedirs(os.path.join(run, "result.json"))
        with open(os.path.join(run, "spec.json"), "w") as f:
            json.dump({"name": "gap", "key": os.path.basename(run), "args": {"area": AREA}, "command": ["true"]}, f)
        answer = self.step("wait", os.path.basename(run), status=1)
        self.assertEqual((answer["exitStatus"], answer["printedJson"], answer["overLimit"]), (-1, False, False))
        self.assertIn("harness/step wait failed: IsADirectoryError", answer["detail"])


class GoldenStepTest(StepCase):
    def golden(self, path, text="{}\n"):
        write(self.repo, path, text)

    def test_the_count_of_uncommitted_goldens_of_both_sets(self):
        self.assertEqual(self.step("goldens", AREA), {"exitStatus": 0, "uncommitted": 0})
        self.golden("conformance/goldens/%s/a.json" % AREA)
        self.golden("conformance/goldens/_holdout/%s/h.json" % AREA)
        self.golden("conformance/goldens/Foundation/Other/x.json")
        answer = self.step("goldens", AREA)
        self.assertEqual(answer, {"exitStatus": 0, "uncommitted": 2})
        self.assertNotIn("h.json", json.dumps(answer))

    def test_commit_goldens_commits_them_in_the_form_of_the_template(self):
        self.golden("conformance/goldens/%s/a.json" % AREA)
        self.golden("conformance/goldens/_holdout/%s/h.json" % AREA)
        answer = self.step("commit-goldens", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual(answer["committed"], True, answer)
        self.assertNotIn("h.json", answer["summary"])
        self.assertEqual(self.step("goldens", AREA)["uncommitted"], 0)
        self.assertEqual(self.trailer(), AREA)
        subject = self.last_message().splitlines()[0]
        self.assertTrue(subject.startswith("[M4][Foundation] "), subject)
        self.assertLessEqual(len(subject), 72)
        self.assertEqual(sorted(git(self.repo, "show", "--name-only", "--format=", "HEAD").split()),
                         sorted(["conformance/goldens/%s/a.json" % AREA, "conformance/goldens/_holdout/%s/h.json" % AREA]))
        self.assertEqual(self.step("commit-goldens", AREA, "--item", AREA, "--milestone", "M4")["committed"], False)

    def test_a_holdout_golden_the_daemon_moved_is_committed_and_any_other_deletion_is_kept(self):
        held = "conformance/goldens/_holdout/%s/moved.json" % AREA
        public = "conformance/goldens/%s/moved.json" % AREA
        gone = "conformance/goldens/%s/gone.json" % AREA
        for path in (held, gone):
            self.golden(path)
        git(self.repo, "add", "--", held, gone)
        git(self.repo, "commit", "-q", "--no-verify", "-m", "goldens")
        os.remove(os.path.join(self.repo, held))
        os.remove(os.path.join(self.repo, gone))
        self.golden(public, '{"moved": 1}\n')
        answer = self.step("commit-goldens", AREA, "--item", AREA, "--milestone", "M4")
        self.assertTrue(answer["committed"], answer)
        self.assertIn("1 deleted goldens", answer["summary"])
        self.assertEqual(sorted(git(self.repo, "show", "--name-only", "--format=", "HEAD").split()), sorted([held, public]))
        self.assertEqual(git(self.repo, "status", "--porcelain", "--", gone), " D %s\n" % gone, "a deletion that is not the daemon's stays")
        self.assertEqual(self.step("goldens", AREA)["uncommitted"], 1)

    def test_quarantine_counts_and_the_commit_of_the_list(self):
        write(self.repo, "conformance/quarantine.txt", "Foundation/Other/x\n")
        git(self.repo, "add", "--", "conformance/quarantine.txt")
        git(self.repo, "commit", "-q", "--no-verify", "-m", "list")
        self.assertEqual(self.step("quarantine", AREA), {"exitStatus": 0, "own": 0, "other": 0, "missing": 0})
        write(self.repo, "conformance/quarantine.txt", "Foundation/Other/x\n%s/a\n%s/b\n" % (AREA, AREA))
        self.assertEqual(self.step("quarantine", AREA), {"exitStatus": 0, "own": 2, "other": 0, "missing": 0})
        answer = self.step("commit-quarantine", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual(answer["committed"], True, answer)
        self.assertIn("own=0 other=0 missing=0", answer["summary"])
        self.assertEqual(self.trailer(), AREA)

    def test_a_list_with_lines_of_another_area_or_gone_is_not_committed(self):
        write(self.repo, "conformance/quarantine.txt", "%s/a\nFoundation/Other/x\n" % AREA)
        self.assertEqual(self.step("quarantine", AREA), {"exitStatus": 0, "own": 1, "other": 1, "missing": 0})
        head = git(self.repo, "rev-parse", "HEAD")
        self.assertFalse(self.step("commit-quarantine", AREA, "--item", AREA, "--milestone", "M4")["committed"])
        self.assertEqual(git(self.repo, "rev-parse", "HEAD"), head)
        git(self.repo, "add", "--", "conformance/quarantine.txt")
        git(self.repo, "commit", "-q", "--no-verify", "-m", "list")
        os.remove(os.path.join(self.repo, "conformance/quarantine.txt"))
        self.assertEqual(self.step("quarantine", AREA), {"exitStatus": 0, "own": 0, "other": 0, "missing": 1})
        self.assertFalse(self.step("commit-quarantine", AREA, "--item", AREA, "--milestone", "M4")["committed"])


class LongStepTest(StepCase):
    def test_a_long_command_is_pending_then_waited_for_and_never_started_twice(self):
        flag = os.path.join(self.tmp.name, "go")
        count = os.path.join(self.tmp.name, "count")
        self.stub("tools/conform", """\
            echo started >> %s
            while [ ! -e %s ]; do sleep 0.1; done
            echo "FAIL %s/a"
            echo "conform: 1/2 PASS"
            exit 1
            """ % (count, flag, AREA))
        first = self.step("failing", AREA, "--wait", "1")
        self.assertEqual(first, {"exitStatus": -1, "failing": [], "pending": True, "run": "failing-Foundation_IndexSet"})
        again = self.step("failing", AREA, "--wait", "1")
        self.assertEqual(again["pending"], True)
        self.assertEqual(self.step("wait", first["run"], "--wait", "1")["pending"], True)
        open(flag, "w").close()
        done = self.step("wait", first["run"], "--wait", "60")
        self.assertEqual(done, {"exitStatus": 1, "failing": [AREA + "/a"], "detail": "conform: 1/2 PASS"})
        self.assertEqual(self.step("wait", first["run"]), done, "a helper lost after the result reads it again")
        with open(count) as f:
            self.assertEqual(f.read().split(), ["started"])
        self.assertEqual(self.step("failing", AREA)["failing"], [AREA + "/a"])
        with open(count) as f:
            self.assertEqual(f.read().split(), ["started", "started"], "a run that ended is started again")

    def test_a_killed_run_is_exit_status_minus_1(self):
        self.stub("tools/conform", "kill -9 $PPID\n")  # the run itself is killed, not only the command
        self.assertEqual(self.step("failing", AREA)["exitStatus"], -1)

    def test_state_and_gap_read_the_counts_of_the_area(self):
        result = {"areas": {AREA: {"public": {"total": 10, "no_golden": 1, "quarantined": 2, "pass": 5},
                                   "holdout": {"total": 3, "no_golden": 0, "quarantined": 0, "pass": 1}}}, "overfit": [AREA]}
        self.stub("tools/conform", "cat <<'EOF'\n%s\nEOF\nexit 1\n" % json.dumps(result, indent=1))
        self.assertEqual(self.step("state", AREA), {"exitStatus": 1, "printedJson": True, "publicProbes": 10, "publicWithoutGolden": 1,
                                                    "holdoutProbes": 3, "holdoutWithoutGolden": 0})
        self.assertEqual(self.step("gap", AREA), {"exitStatus": 1, "printedJson": True, "publicProbes": 10, "publicQuarantined": 2,
                                                  "publicPassing": 5, "holdoutProbes": 3, "holdoutQuarantined": 0, "holdoutPassing": 1,
                                                  "overLimit": True})
        self.stub("tools/conform", "echo 'conform: cannot read the tree' >&2; exit 2\n")
        state = self.step("state", AREA)
        self.assertEqual((state["exitStatus"], state["printedJson"], state["detail"]), (2, False, "conform: cannot read the tree"))

    def test_regressions_read_the_failing_cases_and_the_count(self):
        self.stub("tools/conform", """\
            echo "FAIL regression Combine/s4"
            echo "FAIL Foundation/IndexSet/a"
            echo "conform: regression cases: 2/3 PASS"
            exit 1
            """)
        self.assertEqual(self.step("regressions", AREA), {"exitStatus": 1, "failing": ["Combine/s4"], "printedCount": True, "passed": 2,
                                                          "total": 3, "detail": "conform: regression cases: 2/3 PASS"})

    def test_rebuild_groups_the_errors_by_file(self):
        result = {"ok": False, "build_ok": False, "diagnostics": [
            {"file": "Sources/A.swift", "line": 3, "column": 1, "severity": "error", "message": "x"},
            {"file": "Sources/A.swift", "line": 9, "column": 2, "severity": "warning", "message": "w"},
            {"file": "Sources/B.swift", "line": 1, "column": 5, "severity": "error", "message": "y"}]}
        self.stub("harness/build-request", "echo '%s'\nexit 3\n" % json.dumps(result))
        self.assertEqual(self.step("rebuild"), {"exitStatus": 3, "errorCount": 2, "files": [
            {"file": "Sources/A.swift", "errors": ["3:1: x"]}, {"file": "Sources/B.swift", "errors": ["1:5: y"]}]})
        self.stub("harness/build-request", "echo 'build-request: no answer' >&2\nexit 4\n")
        answer = self.step("rebuild")
        self.assertEqual((answer["exitStatus"], answer["errorCount"]), (4, 0))

    def oracle_stub(self, status, probes, write_files=True, holdout=False):
        result = {"ok": status == 0, "exit": status, "id": "j1", "kind": "run", "probes": probes}
        printed = result
        lines = []
        if holdout:
            write(self.repo, "oracle/results/conformance/hold" + "out/j1.json", json.dumps(result))
            printed = dict(result, probes=[], holdout_result="oracle/results/conformance/hold" + "out/j1.json")
        if write_files:
            lines.append("mkdir -p conformance/goldens/%s && echo '{}' > conformance/goldens/%s/a.json" % (AREA, AREA))
            lines.append("echo '%s/q' >> conformance/quarantine.txt" % AREA)
        lines.append("cat <<'EOF'\n%s\nEOF" % json.dumps(printed, indent=1))
        lines.append("exit %d" % status)
        self.stub("harness/oracle-request", "\n".join(lines) + "\n")

    def test_oracle_reads_the_result_and_commits_what_the_daemon_wrote(self):
        self.oracle_stub(1, [{"id": AREA + "/a", "status": "golden", "detail": ""},
                             {"id": AREA + "/q", "status": "quarantined", "detail": "differs"},
                             {"id": AREA + "/b", "status": "build_error", "detail": "no member x"}])
        answer = self.step("oracle", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual(answer, {"exitStatus": 1, "goldens": 1, "quarantined": [AREA + "/q"],
                                  "rejected": [{"probe": AREA + "/b", "reason": "build_error: no member x"}], "oracleReachable": True})
        self.assertEqual(self.step("goldens", AREA)["uncommitted"], 0)
        self.assertEqual(self.step("quarantine", AREA), {"exitStatus": 0, "own": 0, "other": 0, "missing": 0})
        self.assertEqual(self.trailer(), AREA)

    def test_oracle_reads_the_full_result_of_a_job_with_holdout_probes(self):
        self.oracle_stub(0, [{"id": AREA + "/a", "status": "golden", "detail": ""}], write_files=False, holdout=True)
        answer = self.step("oracle", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual((answer["exitStatus"], answer["goldens"]), (0, 1))

    def test_oracle_status_6_alone_is_an_unreachable_mac(self):
        self.stub("harness/oracle-request", "echo '{\"ok\": false, \"queued\": true, \"error\": \"away\"}'\nexit 6\n")
        answer = self.step("oracle", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual((answer["exitStatus"], answer["oracleReachable"], answer["goldens"]), (6, False, 0))
        self.stub("harness/oracle-request", "echo 'oracle-request: broken' >&2\nexit 5\n")
        answer = self.step("oracle", AREA, "--item", AREA, "--milestone", "M4")
        self.assertEqual((answer["exitStatus"], answer["oracleReachable"]), (5, True))
        self.assertIn("broken", answer["detail"])

    def test_oracle_status_0_with_a_probe_without_golden_contradicts_itself(self):
        self.oracle_stub(0, [{"id": AREA + "/q", "status": "quarantined", "detail": ""}], write_files=False)
        self.assertEqual(self.step("oracle", AREA, "--item", AREA, "--milestone", "M4")["exitStatus"], -1)

    def test_fuzz_and_minimize(self):
        summary = {"module": "Combine", "cases": 10, "diffs": 1, "diff_files": [".build/fuzz/d/s1.json"],
                   "simulator_crashes": [{"id": "s4"}], "unstable": []}
        self.stub("fuzz/Combine/run", "echo batch 1\ncat <<'EOF'\n%s\nEOF\nexit 1\n" % json.dumps(summary, indent=1))
        answer = self.step("fuzz", "--module", "Combine", "--item", "M4/fz", "--seeds", "0", "9")
        self.assertEqual(answer, {"exitStatus": 1, "printedSummary": True, "cases": 10, "diffs": 1, "diffFiles": [".build/fuzz/d/s1.json"],
                                  "simulatorCrashes": ["s4"], "unstable": [],
                                  "output": os.path.join(self.repo, ".harness", "step", "fuzz-M4_fz", "out")})
        self.stub("fuzz/minimize/minimize", """\
            mkdir -p conformance/regressions/Combine && echo '{}' > conformance/regressions/Combine/s1.json
            echo '{"regressions": ["conformance/regressions/Combine/s1.json"], "not_differing": []}'
            """)
        answer = self.step("minimize", "--module", "Combine", "--work", ".build/fuzz/d", "--item", "M4/fz", "--milestone", "M4",
                           ".build/fuzz/d/s1.json")
        self.assertEqual(answer, {"exitStatus": 0, "printedResult": True, "regressionCases": ["conformance/regressions/Combine/s1.json"],
                                  "notDiffering": [], "committed": True, "uncommitted": 0})
        self.assertEqual(self.trailer(), "M4/fz")

    def nashi(self, script):
        bin_dir = os.path.join(self.tmp.name, "bin")
        os.makedirs(bin_dir, exist_ok=True)
        write(bin_dir, "nashi", "#!/usr/bin/env bash\n" + textwrap.dedent(script), 0o755)
        proc = subprocess.run([os.path.join(self.repo, "harness", "step"), "app-build", "App"], cwd=self.repo, capture_output=True,
                              text=True, env=dict(GIT_ENV, PATH=bin_dir + ":/usr/bin:/bin"), timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return json.loads(proc.stdout)

    def test_app_build_tallies_the_unresolved_symbols_of_a_failed_build(self):
        answer = self.nashi("""\
            echo '{"diagnostics": [{"message": "undefined reference to `UIViewThing`"}, {"message": "undefined reference to `UIViewThing`"}, {"message": "other"}]}'
            exit 3
            """)
        self.assertEqual(answer, {"built": False, "launched": False, "unresolved": [{"symbol": "UIViewThing", "count": 2}], "traps": [],
                                  "otherErrors": ["other"]})

    def test_app_build_never_gives_a_tally_without_the_traps_of_an_app_that_built(self):
        # The step does not launch the app, so an empty list of traps would be made up (PROMPT.md §2.3 item 2).
        answer = self.nashi("echo '{\"diagnostics\": []}'\n")
        self.assertEqual((answer["built"], answer["launched"], answer["traps"]), (True, False, []))
        self.assertIn("not collected", answer["problem"])

    def test_app_build_without_a_list_of_diagnostics_says_so(self):
        answer = self.nashi("echo '{}'\nexit 3\n")
        self.assertEqual((answer["built"], answer["unresolved"]), (False, []))
        self.assertIn("diagnostics", answer["problem"])

    def test_app_build_without_the_nashi_command_says_why_there_is_no_tally(self):
        env = dict(GIT_ENV, PATH="/usr/bin:/bin")
        proc = subprocess.run([os.path.join(self.repo, "harness", "step"), "app-build", "App"], cwd=self.repo, capture_output=True,
                              text=True, env=env)
        answer = json.loads(proc.stdout)
        self.assertIn("nashi", answer["problem"])
        self.assertEqual((answer["built"], answer["unresolved"]), (False, []))


if __name__ == "__main__":
    unittest.main()
