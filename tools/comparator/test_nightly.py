# SPDX-License-Identifier: Apache-2.0
"""ADR-0104 and tools/comparator/README.md, "Nightly record", version 1.
Real comparator and nightly commands on temporary trees, with scripted probe runs."""
import contextlib
from datetime import datetime, timezone
import importlib.machinery
import importlib.util
import io
import itertools
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from test_conform import CONFORM, HOLDOUT, PUBLIC, SECRET, Case, records  # noqa: E402
from test_retract import git_env, load_conform  # noqa: E402

NIGHTLY = os.path.join(os.path.dirname(CONFORM), "nightly")
ARGS = ["--holdout", "--record", "--rebaseline", "--json"]


def nightly():
    loader = importlib.machinery.SourceFileLoader("nightly_for_tests", NIGHTLY)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


class Record(Case):
    def setUp(self):
        super().setUp()
        self.command = load_conform()
        self.runner = self.command.runner
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "T/B\n")
        self.script = {}
        self.calls = []
        self.probe("T/B/fine", "P")
        for kind in (PUBLIC, HOLDOUT):
            self.tree.listing(kind, [])

    def probe(self, name, outcomes, listed=False, kind=PUBLIC, *, golden=1):
        self.tree.probe(name, kind, golden=golden, actual=None)
        self.script[kind, name] = iter(outcomes)
        if listed:
            self.tree.listing(kind, self.tree.listed(kind) + [name])

    def launch(self, host, prefix, kinds, timeout):
        self.assertEqual(host.root, self.tree.root)
        self.assertTrue(host.pinned_hashing)
        self.assertNotIn(self.runner.SESSION, os.environ)
        self.assertEqual(kinds, (PUBLIC, HOLDOUT))
        self.calls.append((host.kind, prefix))
        areas = set()
        result_dirs = [self.tree.results] + [self.tree.path("observations", str(i)) for i in range(1, host.repetitions)]
        for results in result_dirs:
            for (kind, name), outcomes in self.script.items():
                area = name.rsplit("/", 1)[0]
                if ((host.kind == "target") != (area in getattr(host, "listed", ()))
                        or prefix not in (None, area) or (host.requested_areas and area not in host.requested_areas)):
                    continue
                areas.add(area)
                value = next(outcomes)
                path = os.path.join(results, os.path.relpath(self.tree.result_path(name, kind), self.tree.results))
                if value == "-":
                    if os.path.exists(path):
                        os.unlink(path)
                else:
                    self.tree.document(path, name, kind, status="ok", records=records(1 if value == "P" else 2))
        host.wrote = frozenset(areas)
        return self.runner.Session(self.tree.results, None, repetitions=tuple(result_dirs[1:]))

    def conform(self, *extra):
        args = ARGS + list(extra)
        out, err = io.StringIO(), io.StringIO()
        with mock.patch.object(self.command, "HERE", self.tree.path("tools")), \
                mock.patch.dict(os.environ, {self.runner.SESSION: "1" * 32, self.runner.SERIAL: "1"}), \
                mock.patch.object(self.runner.Runner, "run", autospec=True, side_effect=self.launch), \
                contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            status = self.command.main(args)
        self.assertNotIn(SECRET, out.getvalue() + err.getvalue())
        return subprocess.CompletedProcess(["tools/conform", *args], status, out.getvalue(), err.getvalue())

    def decision(self, status=1, *extra):
        done = self.conform(*extra)
        self.assertEqual(done.returncode, status, done.stderr)
        report = json.loads(done.stdout)
        self.assertEqual(report["nightly"]["version"], 1)
        self.assertEqual(report["ok"], status == 0)
        return report["nightly"]

    def test_only_three_passes_add_a_new_probe_in_either_set(self):
        for pattern in map("".join, itertools.product("PF", repeat=3)):
            self.probe("M/A/" + pattern, pattern)
            self.probe("M/A/" + SECRET + pattern, pattern, kind=HOLDOUT)
        self.assertEqual(self.decision(), {"version": 1, "regressed": [], "varying": []})
        self.assertEqual(self.calls, [("toolchain", None), ("target", None), ("toolchain", None), ("toolchain", None)])
        self.assertEqual(self.tree.listed(), ["M/A/PPP", "T/B/fine"])
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/" + SECRET + "PPP"])
        self.assertEqual(self.tree.status()["modules"]["T"]["areas"]["B"]["build"], "target")

    def test_listed_mixed_results_in_either_order_vary_and_a_steady_failure_still_regresses(self):
        self.probe("M/A/early", "PFF", True)
        self.probe("M/A/late", "FFP", True)
        self.probe("M/A/steady", "PPP", True)
        self.probe("M/A/broken", "FFF", True)
        self.probe("M/C/" + SECRET, "PFP", True, HOLDOUT)
        self.probe("M/D/recovered", "FPP", True)
        self.assertEqual(self.decision(), {"version": 1, "regressed": ["M/A"], "varying": ["M/A", "M/C", "M/D"]})
        self.assertEqual(self.tree.listed(), ["M/A/broken", "M/A/steady", "T/B/fine"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])
        self.assertEqual(self.varying(PUBLIC), {"M/A/early": (1, 2), "M/A/late": (1, 2), "M/D/recovered": (2, 1)})
        self.assertEqual(self.varying(HOLDOUT), {"M/C/" + SECRET: (2, 1)})
        self.assertEqual(self.tree.status()["modules"]["M"]["areas"]["D"]["public"]["fail"], 1)

    def test_missing_and_stale_goldens_do_not_block_recording_a_varying_probe(self):
        self.probe("M/A/mixed", "PFP", listed=True)
        self.probe("M/C/pending", "PPP", golden=None)
        self.probe("M/C/changed", "PPP")
        self.tree.write(self.tree.source("M/C/changed"), "// revised probe\n")
        self.assertEqual(self.decision(), {"version": 1, "regressed": [], "varying": ["M/A"]})
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        counts = self.tree.status()["modules"]["M"]["areas"]["C"]["public"]
        self.assertEqual((counts["total"], counts["no_golden"]), (2, 2))

    def test_target_retry_moves_mixed_probe_and_keeps_the_confirmed_regression(self):
        self.probe("T/B/fine", "PP")
        self.probe("T/B/recovers", "FP", True)
        self.probe("T/B/" + SECRET, "FF", True, HOLDOUT)
        self.assertEqual(self.decision(), {"version": 1, "regressed": ["T/B"], "varying": ["T/B"]})
        self.assertEqual(self.calls, [("toolchain", None), ("target", None), ("target", "T/B")])
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.tree.listed(HOLDOUT), ["T/B/" + SECRET])
        self.assertEqual(self.varying(PUBLIC), {"T/B/recovers": (1, 1)})

    def test_a_target_failure_that_recovers_varies_without_a_regression(self):
        self.probe("T/B/fine", "FP", True)
        self.assertEqual(self.decision(), {"version": 1, "regressed": [], "varying": ["T/B"]})
        self.assertEqual(self.calls, [("toolchain", None), ("target", None), ("target", "T/B")])
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.varying(PUBLIC), {"T/B/fine": (1, 1)})

    def varying(self, kind):
        lines = self.command.judge.varying_lists(self.tree.root)[kind]
        return {name: tuple(map(int, line.split()[2:])) for name, line in lines.items()}

    def test_confirm_moves_mixed_probes_and_keeps_a_steady_regression(self):
        self.probe("T/B/fine", "PPPPP")
        self.probe("T/B/mixed", "FPPFP", True)
        self.probe("T/B/broken", "FFFFF", True)
        self.probe("M/A/visible", "PPPFF", True)
        self.probe("M/A/" + SECRET, "PPFFP", True, HOLDOUT)
        self.probe("N/C/untouched", "", True)
        with mock.patch.object(self.command.judge, "datetime", wraps=datetime) as clock:
            clock.now.return_value = datetime(2026, 12, 13, 0, 1, tzinfo=timezone.utc)
            decision = self.decision(1, "--confirm", "M/A,T/B")
            clock.now.assert_called_once_with(timezone.utc)
        self.assertEqual(decision, {"version": 1, "regressed": ["T/B"], "varying": ["M/A", "T/B"]})
        self.assertEqual(self.calls, [("toolchain", None), ("target", None)])
        self.assertEqual(self.tree.listed(), ["N/C/untouched", "T/B/broken", "T/B/fine"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])
        self.assertEqual(self.varying(PUBLIC), {"M/A/visible": (3, 2), "T/B/mixed": (3, 2)})
        self.assertEqual(self.varying(HOLDOUT), {"M/A/" + SECRET: (3, 2)})
        self.assertEqual(self.command.judge.varying_lists(self.tree.root)[PUBLIC]["T/B/mixed"],
                         "T/B/mixed 2026-12-13 3 2")
        self.assertEqual(self.tree.status()["modules"]["T"]["areas"]["B"]["public"]["total"], 3)
        self.tree.document(self.tree.result_path("N/C/untouched", PUBLIC), "N/C/untouched", PUBLIC, status="ok", records=records(1))
        ratchet = self.command.judge.run(self.tree.root, mode="ratchet", results_dir=self.tree.results)
        self.assertEqual([entry["id"] for entry in ratchet.ratchet], ["T/B/broken"])

    def test_only_an_entire_later_confirmation_restores_the_line(self):
        self.probe("T/B/fine", "PPFPP", True)
        self.decision(0, "--confirm", "T/B")
        self.assertEqual(self.tree.listed(), [])
        self.command.judge.run(self.tree.root, prefix="T/B", results_dir=self.tree.results)
        self.assertEqual(self.tree.listed(), [])
        self.script[PUBLIC, "T/B/fine"] = iter("PPFPP")
        self.decision(0, "--confirm", "T/B")
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.varying(PUBLIC), {"T/B/fine": (4, 1)})
        self.script[PUBLIC, "T/B/fine"] = iter("PPPPP")
        self.decision(0, "--confirm", "T/B")
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.varying(PUBLIC), {})
        self.script[PUBLIC, "T/B/fine"] = iter("PPPPF")
        self.decision(0, "--confirm", "T/B")
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.varying(PUBLIC), {"T/B/fine": (4, 1)})

    def test_full_nightly_rechecks_a_varying_target_probe_even_if_it_passed_at_first(self):
        self.probe("T/B/fine", "FPPP", True)
        self.decision()
        self.assertEqual(self.tree.listed(), [])
        self.decision(0)
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.varying(PUBLIC), {})
        self.assertEqual(self.calls.count(("target", "T/B")), 2)

    def test_empty_target_list_and_a_second_nightly_use_three_fresh_runs_each_time(self):
        self.tree.write(self.tree.path("conformance", "TARGET_AREAS.txt"), "# no areas\n")
        self.probe("T/B/fine", "PPPPFP")
        self.assertEqual(self.decision(0), {"version": 1, "regressed": [], "varying": []})
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.decision(0), {"version": 1, "regressed": [], "varying": ["T/B"]})
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.calls, [("toolchain", None)] * 6)

    def test_a_missing_target_list_does_not_make_every_area_unlisted(self):
        os.unlink(self.tree.path("conformance", "TARGET_AREAS.txt"))
        done = self.conform()
        self.assertEqual((done.returncode, done.stdout), (2, ""))
        self.assertIn("conformance/TARGET_AREAS.txt is missing", done.stderr)
        self.assertEqual(self.calls, [])

    def test_missing_result_in_a_confirmation_aborts_before_writing(self):
        self.probe("M/A/" + SECRET, "PP-", True, HOLDOUT)
        done = self.conform()
        self.assertEqual((done.returncode, done.stdout), (2, ""))
        self.assertIn("no usable observation for a holdout probe of M/A", done.stderr)
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/" + SECRET])
        self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))

    def test_a_change_to_the_second_list_during_confirmation_keeps_both_lists_unwritten(self):
        self.probe("M/A/new", "PPP")
        self.probe("M/A/" + SECRET, "FFF", kind=HOLDOUT)
        launch = self.launch

        def concurrent(*args, **kwargs):
            session = launch(*args, **kwargs)
            if len(self.calls) == 3:
                self.tree.listing(HOLDOUT, ["M/A/" + SECRET])
            return session

        self.launch = concurrent
        done = self.conform()
        self.assertEqual((done.returncode, done.stdout), (2, ""))
        self.assertIn("the lists of passing probes changed during the nightly run", done.stderr)
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.tree.listed(HOLDOUT), ["M/A/" + SECRET])

    def run_nightly(self, completed=None, selected=None):
        done = self.conform(*(["--confirm", selected] if selected else []))
        argv = ["nightly", "--confirm", selected] if selected else ["nightly", "2026-12-12"]
        command = nightly()
        out = io.StringIO()
        run = subprocess.run
        with tempfile.TemporaryDirectory() as root, mock.patch.object(command, "ROOT", root), \
                mock.patch.object(command, "subprocess") as process, mock.patch.object(command, "git", side_effect=lambda action, *a, **kw: "" if action == "status" else "123456789"), \
                mock.patch.object(sys, "argv", argv), contextlib.redirect_stdout(out):
            for path in command.RECORD:
                os.makedirs(os.path.dirname(os.path.join(root, path)), exist_ok=True)
            backlog = os.path.join(root, "BACKLOG.md")
            header = "" if completed is None else f"## Completed milestones: M{completed}\n"
            self.tree.write(self.tree.path("BACKLOG.md"), header + "- [ ] existing\n")

            def git(*args):
                return run(["git", *args], cwd=root, env=git_env(root), check=True,
                           capture_output=True, text=True).stdout

            if completed is not None:
                git("init", "-q", "-b", "main")
                git("config", "core.hooksPath", ".git/hooks")
                hook = os.path.join(os.path.dirname(NIGHTLY), "..", "harness", "git-hooks", "commit-msg")
                shutil.copy2(hook, os.path.join(root, ".git", "hooks", "commit-msg"))

            def run_step(args, **kwargs):
                if args == done.args:
                    return done
                if args[0] == os.path.join(root, "harness", "commit-main"):
                    self.assertEqual(args[1:3], ["--from-nightly", self.tree.root])
                    for path in command.RECORD:
                        shutil.copyfile(self.tree.path(path), os.path.join(root, path))
                    shutil.copyfile(self.tree.path("BACKLOG.md"), backlog)
                    if completed is not None:
                        git("add", "--", "BACKLOG.md")
                        git("commit", "-qm", args[-1], "--", "BACKLOG.md")
                return subprocess.CompletedProcess(args, 0)

            process.check_output.return_value = self.tree.root
            process.run.side_effect = run_step
            self.assertEqual(command.main(), 0)
            process.run.assert_any_call(done.args, cwd=self.tree.root, capture_output=True, text=True)
            commits = [call.args[0] for call in process.run.call_args_list if call.args[0][0] == os.path.join(root, "harness", "commit-main")]
            self.assertEqual(len(commits), 1)
            self.assertEqual(commits[0][3:3 + len(command.RECORD)], command.RECORD)
            if selected:
                self.assertFalse(any("tag" in call.args[0] for call in process.run.call_args_list))
            if completed is not None:
                subject = git("log", "-1", "--format=%s").rstrip("\n")
                self.assertEqual(subject, "[M0][nightly] Record the full run of 2026-12-12")
                self.assertLessEqual(len(subject), 72)
                body = git("log", "-1", "--format=%b").splitlines()
                self.assertIn("Nightly date: 2026-12-12", body)
                self.assertIn(f"Milestone: M{int(completed) + 1}", body)
            with open(backlog) as f:
                lines = f.read().splitlines()
            self.assertNotIn(SECRET, out.getvalue() + str(lines))
            return json.loads(out.getvalue()), lines

    def test_nightly_commit_subject_fits_with_an_oversized_milestone(self):
        self.run_nightly(completed="9" * 80)

    def test_nightly_reports_varying_areas_without_a_regression_item_even_if_the_full_run_passed(self):
        self.probe("M/A/" + SECRET, "PPF", True, HOLDOUT)
        result, lines = self.run_nightly()
        self.assertEqual(result, {"status": "clean", "item": "nightly-2026-12-12", "commit": "12345678", "areas": [], "varying": ["M/A"]})
        self.assertEqual(lines, ["- [ ] existing"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])

    def test_nightly_confirm_commits_a_holdout_variation_without_naming_it(self):
        self.probe("M/A/" + SECRET, "PPPFF", True, HOLDOUT)
        result, lines = self.run_nightly(selected="M/A")
        self.assertEqual((result["status"], result["areas"], result["varying"]), ("clean", [], ["M/A"]))
        self.assertEqual(lines, ["- [ ] existing"])
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.varying(PUBLIC), {})
        self.assertEqual(self.tree.listed(HOLDOUT), [])
        self.assertEqual(self.varying(HOLDOUT), {"M/A/" + SECRET: (3, 2)})

    def test_nightly_queues_only_the_regression(self):
        self.probe("M/A/mixed", "FPF", True)
        self.probe("N/C/broken", "FFF", True)
        result, lines = self.run_nightly()
        self.assertEqual((result["status"], result["areas"], result["varying"]), ("regressed", ["N/C"], ["M/A"]))
        self.assertEqual(len(lines), 2)
        self.assertTrue(lines[0].startswith("- [ ] fix nightly/regression-2026-12-12 -- "))
        self.assertIn(" in `N/C` (", lines[0])
        self.assertNotIn("M/A", lines[0])


class Nightly(unittest.TestCase):
    def test_worktree_status_failure_does_not_expose_its_input_path(self):
        command = nightly()
        with mock.patch.object(command.subprocess, "run", return_value=subprocess.CompletedProcess([], 128, "", SECRET)):
            with self.assertRaisesRegex(SystemExit, r"^nightly: git status failed \(status 128\)$"):
                command.git("status", "--porcelain")

    def test_bad_reports_and_runner_errors_are_not_clean_runs(self):
        command = nightly()
        valid = '{"ok":true,"nightly":{"version":1,"regressed":[],"varying":[]}}'
        for status, body in [(3, valid), (1, valid), (0, "{}"), (0, valid.replace('"varying":[]', '"varying":["A/B","A/B"]')),
                             (0, valid.replace('"version":1', '"version":true')), (0, valid.replace('"version":1', '"version":1,"version":1'))]:
            with self.subTest(status=status, body=body), mock.patch.object(command.subprocess, "run",
                    return_value=subprocess.CompletedProcess([], status, body, "")), self.assertRaisesRegex(SystemExit, "tools/conform"):
                command.conform("/tree")

    def test_due_immediately_after_the_nightly_changes_and_only_until_it_runs(self):
        with tempfile.TemporaryDirectory() as root:
            def run(*args):
                return subprocess.run(args, cwd=root, env=git_env(root), text=True, capture_output=True, check=True).stdout

            run("git", "init", "-q", "-b", "main")
            os.mkdir(os.path.join(root, "tools"))
            script = os.path.join(root, "tools", "nightly")
            with open(NIGHTLY) as f:
                source = f.read()
            with open(script, "w") as f:
                f.write(source + "\n# earlier version\n")
            run("git", "add", "--", "tools/nightly")
            run("git", "commit", "-qm", "[M4][nightly] Recent record", "--", "tools/nightly")
            self.assertEqual(run(sys.executable, script, "--due"), "not due\n")
            with open(script, "w") as f:
                f.write(source)
            run("git", "commit", "-qm", "[M4][harness] Change nightly", "--", "tools/nightly")
            self.assertEqual(run(sys.executable, script, "--due"), "due\n")
            run("git", "tag", "-a", "-m", "nightly", "nightly-good")
            self.assertEqual(run(sys.executable, script, "--due"), "not due\n")


if __name__ == "__main__":
    unittest.main()
