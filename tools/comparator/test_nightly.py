# SPDX-License-Identifier: Apache-2.0
"""tools/comparator/README.md, "Nightly record", version 1.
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

    def test_nightly_transfers_only_an_unchanged_move_with_all_observations_passing(self):
        stable = "M/A/" + SECRET + "stable"
        mixed = "M/A/" + SECRET + "mixed"
        for name, pattern in ((stable, "PPP"), (mixed, "PFP")):
            self.tree.probe(name, HOLDOUT)
            os.remove(self.tree.source(name, HOLDOUT))
            self.probe(name, pattern)
        self.tree.listing(HOLDOUT, [stable, mixed])
        self.assertEqual(self.decision(0), {"version": 1, "regressed": ["M/A"], "varying": []})
        self.assertEqual(self.tree.listed(), sorted([stable, "T/B/fine"]))
        self.assertEqual(self.tree.listed(HOLDOUT), [mixed])

    def test_nightly_excuses_a_quarantined_moved_probe(self):
        probe = "M/A/" + SECRET
        self.tree.probe(probe, HOLDOUT)
        os.remove(self.tree.source(probe, HOLDOUT))
        self.probe(probe, "PPP")
        self.tree.listing(HOLDOUT, [probe])
        self.tree.write(self.tree.path(*self.command.judge.QUARANTINE_FILES[HOLDOUT]), probe + "\n")
        self.assertEqual(self.decision(0), {"version": 1, "regressed": [], "varying": []})
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])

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

    def start_git_nightly_fixture(self):
        self.tree.write(self.tree.path("harness", ".keep"), "")
        self.tree.write(self.tree.path(".gitignore"), "/harness/state/\n")
        root = self.tree.root

        def git(*args):
            subprocess.run(["git", *args], cwd=root, env=git_env(root), check=True, capture_output=True)

        git("init", "-q", "-b", "main")
        git("add", "--", "conformance", "harness", ".gitignore")
        git("commit", "-qm", "record fixture")
        git("checkout", "-qb", "item/nightly-test")
        return self.tree.path("harness", "state", "flaky", "observations.jsonl")

    def test_conform_records_a_varying_area_in_the_root_checkout_ledger(self):
        self.probe("M/A/mixed", "PPF", True)
        ledger = self.start_git_nightly_fixture()
        self.assertEqual(self.decision(0)["varying"], ["M/A"])
        with open(ledger) as stream:
            observed, = [json.loads(line) for line in stream]
        self.assertEqual(observed, dict(time_ns=observed["time_ns"], area="M/A", source="conform"))
        self.assertGreater(observed["time_ns"], 0)

    def test_repairing_a_malformed_observation_ledger_preserves_the_nightly_record(self):
        self.probe("M/A/mixed", "PPF", True)
        ledger = self.start_git_nightly_fixture()
        self.tree.write(ledger, "{}\n")
        done = self.conform()
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("conform: cannot record varying areas:", done.stderr)
        self.assertIn("repaired ledger", done.stderr)
        self.assertEqual(json.loads(done.stdout)["nightly"]["varying"], ["M/A"])
        self.assertEqual(self.tree.listed(), ["T/B/fine"])
        self.assertEqual(self.varying(PUBLIC), {"M/A/mixed": (2, 1)})
        with open(ledger) as stream:
            row, = map(json.loads, stream)
        self.assertEqual((row["area"], row["source"]), ("M/A", "conform"))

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
        self.assertEqual(decision, {"version": 1, "regressed": ["T/B"], "varying": ["M/A", "T/B"],
                                    "taken_off": ["M/A", "M/A/visible", "T/B/mixed"]})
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

    def run_nightly(self, completed=None, selected=None, advance="", report_failure="", judge_stderr=None,
                    license_status=0, integrity_status=0, registry_status=0, real_varying_check=False):
        done = self.conform(*(["--confirm", selected] if selected else []))
        args = ["--confirm", selected] if selected else ["2026-12-12"]
        command = nightly()
        header = "" if completed is None else f"## Completed milestones: M{completed}\n"
        initial_backlog = header + "- [ ] existing\n"
        with tempfile.TemporaryDirectory() as root:
            env = dict(git_env(root), MEASURED_FIXTURE=self.tree.root, ADVANCE=advance,
                       CONFORM_REPORT=done.stdout, CONFORM_STATUS=str(done.returncode),
                       CONFORM_ARGS=json.dumps(done.args[1:]), REPORT_FAILURE=report_failure,
                       LICENSE_STATUS=str(license_status), LICENSE_RAN=os.path.join(root, ".git", "license-ran"),
                       INTEGRITY_STATUS=str(integrity_status), REGISTRY_STATUS=str(registry_status))
            if judge_stderr is not None:
                env.update(CONFORM_REPORT="", CONFORM_STATUS="3", CONFORM_STDERR=judge_stderr)
            # The fixture's commits are the nightly's own, in its own repository, whoever runs the test.
            env.pop("NASHI_AGENT_SESSION", None)

            def run(*args, check=True):
                result = subprocess.run(args, cwd=root, env=env, capture_output=True, text=True)
                if check:
                    self.assertEqual(result.returncode, 0, result.stderr)
                return result

            def git(*args):
                return run("git", *args).stdout.strip()

            def write(path, body, executable=False):
                target = os.path.join(root, path)
                self.tree.write(target, body)
                if executable:
                    os.chmod(target, 0o755)

            for script in ("tools/nightly", "tools/readme-status", "harness/commit-main", "harness/root_index.py",
                           "harness/dispatch_watch.py"):
                source = os.path.join(os.path.dirname(NIGHTLY), "..", script)
                os.makedirs(os.path.join(root, os.path.dirname(script)), exist_ok=True)
                shutil.copy2(source, os.path.join(root, script))
            write(".gitignore", "/.worktrees/\n")
            write("BACKLOG.md", initial_backlog)
            write("docs/fixture.md", "# Docs\n")
            if report_failure:
                write("docs/api-coverage.md", "previous report\n")
            write("README.md", "# Readme\n<!-- status:begin (generated by tools/readme-status) -->\n<!-- status:end -->\n")
            for path in command.RECORD:
                write(path, '{"modules":{}}\n' if path.endswith(".json") else "")
            write("harness/item", '''#!/usr/bin/env bash
set -eu
mkdir -p .worktrees
case "$1" in
    start) git worktree add -q --detach ".worktrees/$2" main; realpath ".worktrees/$2" ;;
    abandon) git worktree remove --force ".worktrees/$2" ;;
    *) exit 2 ;;
esac
''', executable=True)
            write("tools/license-check", '''#!/usr/bin/env bash
[ "$*" = --no-store ] || exit 9
: > "$LICENSE_RAN"
echo "license-check: $LICENSE_STATUS $(pwd)"
exit "$LICENSE_STATUS"
''', executable=True)
            for tool, arguments, variable in (("lint-integrity", "--no-store", "INTEGRITY_STATUS"),
                                               ("gen-registry", "--check --no-store", "REGISTRY_STATUS")):
                write("tools/" + tool, f'''#!/usr/bin/env bash
[ "$*" = "{arguments}" ] || exit 9
: > "$(git rev-parse --git-common-dir)/{tool}-ran"
echo "{tool}: discarded diagnostic"
exit "${variable}"
''', executable=True)
            if real_varying_check:
                shutil.copy2(os.path.join(os.path.dirname(NIGHTLY), "lint-integrity"),
                             os.path.join(root, "tools", "integrity-rules"))
                write("tools/lint-integrity", '''#!/usr/bin/env python3
import os
import pathlib
import runpy
import subprocess
import sys

assert sys.argv[1:] == ["--no-store"]
common = subprocess.check_output(["git", "rev-parse", "--git-common-dir"], text=True).strip()
pathlib.Path(common, "lint-integrity-ran").touch()
rules = runpy.run_path("tools/integrity-rules")
sys.exit(rules["verdict"](lambda errors: rules["check_varying_lists"](errors, os.getcwd())))
''', executable=True)
            write("tools/clone-apps", '''#!/usr/bin/env bash
if [ "$REPORT_FAILURE" = clone ]; then exit 1; fi
exit 0
''', executable=True)
            write("tools/api-usage/run", '''#!/usr/bin/env bash
set -eu
cmp conformance/PASSING.txt "$MEASURED_FIXTURE/conformance/PASSING.txt"
[ "$1" = --json ] && [ "$3" = --out ]
printf 'tally\\n' > "$2"
printf 'usage\\n' > "$4"
''', executable=True)
            write("tools/api-usage/report", '''#!/usr/bin/env bash
set -eu
[ "$(cat "$1")" = tally ]
mkdir -p docs
printf 'generated report\\n' > docs/api-coverage.md
if [ \"$REPORT_FAILURE\" = report ]; then exit 3; fi
exit 0
''', executable=True)
            write("harness/push-main", "#!/usr/bin/env bash\nexit 0\n", executable=True)
            write("tools/conform", '''#!/usr/bin/env python3
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

root = Path.cwd().parents[1]
def git(*args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

def commit(path):
    git("add", "--", path)
    git("commit", "-qm", "[M4][test] Advance main\\n\\nExercise installation onto a newer tip", "--", path)

assert sys.argv[1:] == json.loads(os.environ["CONFORM_ARGS"])
advance = os.environ["ADVANCE"]
if advance == "unrelated":
    tree = git("rev-parse", "HEAD^{tree}")
    unrelated = git("commit-tree", tree, "-m", "Independent history")
    git("update-ref", "refs/heads/main", unrelated)
elif advance == "record":
    path = "conformance/VARYING.txt"
    (root / path).write_text("M/A/other 2 1\\n")
    commit(path)
elif advance == "broken-readme":
    (root / "README.md").write_text("# Readme without status markers\\n")
    commit("README.md")
elif advance == "ordinary":
    path = root / "BACKLOG.md"
    path.write_text("## Completed milestones: M3\\n- [ ] planner item\\n"
                    "- [ ] fix nightly/regression-2026-12-12 -- earlier entry\\n" + path.read_text())
    commit("BACKLOG.md")
    (root / "Sources").mkdir()
    (root / "Sources/new.swift").write_text("// SPDX-License-Identifier: Apache-2.0\\nlet newSource = 1\\n")
    with (root / "README.md").open("a") as readme:
        readme.write("Main's new README text\\n")
    git("add", "--", "README.md")
    git("commit", "-qm", "[M4][test] Update readme\\n\\nKeep the prose in the nightly install", "--", "README.md")
    commit("Sources/new.swift")
(root / ".git" / "during-nightly").write_text(git("rev-parse", "HEAD"))
for path in ''' + repr(command.RECORD) + ''':
    shutil.copyfile(Path(os.environ["MEASURED_FIXTURE"]) / path, path)
print(os.environ["CONFORM_REPORT"], end="")
sys.stderr.write(os.environ.get("CONFORM_STDERR", ""))
sys.exit(int(os.environ["CONFORM_STATUS"]))
''', executable=True)
            git("init", "-q", "-b", "main")
            git("config", "core.hooksPath", ".git/hooks")
            hook = os.path.join(os.path.dirname(NIGHTLY), "..", "harness", "git-hooks", "commit-msg")
            shutil.copy2(hook, os.path.join(root, ".git", "hooks", "commit-msg"))
            run("tools/readme-status")
            git("add", "--", ".gitignore", "tools", "harness", "BACKLOG.md", "README.md", "conformance", "docs")
            git("commit", "-qm", "[M4][test] Initialize nightly fixture\n\nInstall the nightly and its test inputs")
            measured = git("rev-parse", "HEAD")
            result = run("tools/nightly", *args, check=False)
            with open(os.path.join(root, ".git", "during-nightly")) as f:
                during = f.read()
            self.assertEqual(git("status", "--porcelain"), "")
            self.assertNotIn(SECRET, result.stdout + result.stderr)
            self.assertNotIn("license-check: ", result.stdout + result.stderr)
            if judge_stderr is None:
                for marker in ("license-ran", "lint-integrity-ran", "gen-registry-ran"):
                    self.assertEqual(os.path.exists(os.path.join(root, ".git", marker)), selected is None)
            if judge_stderr is not None:
                self.assertEqual(git("rev-parse", "HEAD"), measured)
                self.assertEqual(git("tag", "--list", "nightly-good"), "")
                self.assertEqual(os.listdir(os.path.join(root, ".worktrees")), [])
                return result
            refusal = {"unrelated": "commit-main: the measured commit is not an ancestor of main",
                       "record": "commit-main: conformance/VARYING.txt changed on main after the measured commit",
                       "broken-readme": "readme-status: README.md has no status block markers"}
            if advance in refusal:
                self.assertEqual(result.returncode, 1)
                self.assertEqual(result.stdout, "")
                self.assertIn(refusal[advance], result.stderr.splitlines())
                self.assertNotEqual(during, measured)
                self.assertEqual(git("rev-parse", "HEAD"), during)
                self.assertEqual(git("tag", "--list", "nightly-good"), "")
                return
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(git("rev-parse", "HEAD^"), during)
            body = git("log", "-1", "--format=%b").splitlines()
            self.assertTrue(any(f" ran on {measured[:8]}." in line for line in body))
            for path in command.RECORD:
                with open(os.path.join(root, path), "rb") as installed, open(self.tree.path(path), "rb") as expected:
                    self.assertTrue(installed.read() == expected.read(), f"incorrect installed record at {path}")
            self.assertEqual(git("show", "HEAD:docs/api-coverage.md"),
                             "previous report" if report_failure else "generated report")
            if report_failure:
                self.assertIn("nightly: API coverage report failed:", result.stderr)
            run("tools/readme-status", "--check")
            report = json.loads(result.stdout)
            self.assertEqual(report["commit"], measured[:8])
            self.assertEqual(report["api_coverage"], "failed" if report_failure else "written")
            self.assertEqual(report.get("license_check", 0), 0 if selected else license_status)
            other_lints = {"tools/lint-integrity --no-store": integrity_status,
                           "tools/gen-registry --check --no-store": registry_status}
            self.assertEqual(report.get("lint_checks", {}), {} if selected else {
                lint: status for lint, status in other_lints.items() if status})
            self.assertNotIn("discarded diagnostic", result.stdout + result.stderr)
            if selected or report["areas"] or license_status or integrity_status or registry_status:
                self.assertEqual(git("tag", "--list", "nightly-good"), "")
            else:
                self.assertEqual(git("rev-parse", "nightly-good^{commit}"), measured)
            if completed is not None:
                subject = git("log", "-1", "--format=%s")
                self.assertEqual(subject, "[M0][nightly] Record the full run of 2026-12-12")
                self.assertLessEqual(len(subject), 72)
                self.assertIn("Nightly date: 2026-12-12", body)
                self.assertIn(f"Milestone: M{int(completed) + 1}", body)
            with open(os.path.join(root, "BACKLOG.md")) as f:
                lines = f.read().splitlines()
            self.assertNotIn(SECRET, str(lines))
            if advance == "ordinary":
                self.assertNotEqual(measured, during)
                self.assertEqual(lines[0], "## Completed milestones: M3")
                self.assertEqual(git("diff", "--name-only", during, "HEAD", "--", "Sources"), "")
                self.assertEqual(git("show", "HEAD:Sources/new.swift"),
                                 "// SPDX-License-Identifier: Apache-2.0\nlet newSource = 1")
                self.assertTrue(git("show", "HEAD:README.md").endswith("Main's new README text"))
            return report, lines

    def test_a_failed_judge_reaches_the_flow_with_its_cause_however_long_its_output_is(self):
        sentence = "conform: the build still fails after 3 builds of parts and 400 of the search; " + "look for a cause " * 30
        build = "First failing build:\nconformance/probes/M/A/first.swift:2:5: error: cannot find 'missingAPI'"
        noise = "conform: build 2 failed; 1 of 2 probes are left out so far because they do not compile\n" * 300
        done = self.run_nightly(judge_stderr=noise + sentence + "\n" + build + "\n" + "a long diagnostic line\n" * 1000)
        lines = (done.stdout + done.stderr).rstrip().split("\n")
        # What harness/run-flow hands a flow: the status, the last JSON line and the last 20 lines.
        ran = dict(exit=done.returncode, json=[line for line in lines if line.startswith("{")][-1], tail="\n".join(lines[-20:]))
        sys.path.insert(0, os.path.join(os.path.dirname(NIGHTLY), "..", "harness"))
        self.addCleanup(sys.path.pop, 0)
        sys.path.insert(1, os.path.join(sys.path[0], "flows"))
        self.addCleanup(sys.path.pop, 1)
        import nightly as flows_nightly
        steps = mock.Mock()
        steps.shell.return_value = ran
        said = flows_nightly.flow({"date": "2026-12-12"}, steps)
        self.assertEqual((done.returncode, said["status"], said["item"]), (1, "failed", "nightly-2026-12-12"))
        self.assertTrue(said["reason"].startswith("nightly: tools/conform ended with status 3: " + sentence + "\n" + build + "\n"),
                        said["reason"][:1000])
        self.assertTrue(said["reason"].endswith(" [...]"))
        self.assertLess(len(said["reason"]), 2 * 4096 + 100)

    def test_installs_on_advanced_main_and_preserves_concurrent_commits(self):
        self.probe("N/C/broken", "FFF", True)
        report, lines = self.run_nightly(advance="ordinary")
        self.assertEqual(report["areas"], ["N/C"])
        self.assertTrue(lines[1].startswith("- [ ] fix nightly/regression-2026-12-12 -- "))
        self.assertIn(" in `N/C` (", lines[1])
        self.assertEqual(lines[2:], ["- [ ] planner item", "- [ ] existing"])

    def test_clean_run_on_advanced_main_tags_the_measured_commit(self):
        report, lines = self.run_nightly(advance="ordinary")
        self.assertEqual(report["status"], "clean")
        self.assertEqual(lines[1:], ["- [ ] planner item",
                                     "- [ ] fix nightly/regression-2026-12-12 -- earlier entry",
                                     "- [ ] existing"])

    def license_check_fails(self, status):
        report, lines = self.run_nightly(license_status=status)
        self.assertEqual((report["status"], report["areas"]), ("regressed", []))
        self.assertEqual(len(lines), 2)
        self.assertTrue(lines[0].startswith(
            "- [ ] fix nightly/regression-2026-12-12 -- `tools/license-check --no-store` ends with status %d at `" % status), lines[0])

    def test_a_failed_license_check_heads_the_backlog_and_keeps_the_record(self):
        self.license_check_fails(1)

    def test_a_license_check_that_cannot_run_heads_the_backlog_too(self):
        self.license_check_fails(2)

    def test_failed_uncached_lints_head_the_backlog_and_keep_the_record(self):
        report, lines = self.run_nightly(integrity_status=1, registry_status=3)
        self.assertEqual((report["status"], report["areas"]), ("regressed", []))
        self.assertEqual(len(lines), 2)
        self.assertTrue(lines[0].startswith(
            "- [ ] fix nightly/regression-2026-12-12 -- `tools/lint-integrity --no-store` ends with status 1 at `"
        ), lines)
        self.assertIn("`tools/gen-registry --check --no-store` ends with status 3 at `", lines[0])

    def test_a_failed_license_check_joins_the_line_of_a_regression(self):
        self.probe("N/C/broken", "FFF", True)
        report, lines = self.run_nightly(license_status=1)
        self.assertEqual((report["status"], report["areas"]), ("regressed", ["N/C"]))
        self.assertEqual(len(lines), 2)
        self.assertIn(" in `N/C` (", lines[0])
        self.assertIn("; `tools/license-check --no-store` ends with status 1 at `", lines[0])

    def test_clone_failure_preserves_clean_record_and_tag(self):
        report, lines = self.run_nightly(report_failure="clone")
        self.assertEqual(report["status"], "clean")
        self.assertEqual(lines, ["- [ ] existing"])

    def test_report_failure_preserves_regression_record_and_backlog(self):
        self.probe("N/C/broken", "FFF", True)
        report, lines = self.run_nightly(report_failure="report")
        self.assertEqual(report["status"], "regressed")
        self.assertEqual(report["areas"], ["N/C"])
        self.assertEqual(len(lines), 2)
        self.assertTrue(lines[0].startswith("- [ ] fix nightly/regression-2026-12-12 -- "))
        self.assertIn(" in `N/C` (", lines[0])

    def test_refuses_if_main_changed_a_record_file(self):
        self.run_nightly(advance="record")

    def test_refuses_if_the_measured_commit_is_not_an_ancestor(self):
        self.run_nightly(advance="unrelated")

    def test_readme_status_failure_leaves_main_clean(self):
        self.probe("N/C/broken", "FFF", True)
        self.run_nightly(advance="broken-readme")

    def test_nightly_commit_subject_fits_with_an_oversized_milestone(self):
        self.run_nightly(completed="9" * 80)

    def test_nightly_reports_varying_areas_without_a_regression_item_even_if_the_full_run_passed(self):
        self.probe("M/A/" + SECRET, "PPF", True, HOLDOUT)
        result, lines = self.run_nightly()
        self.assertEqual({key: value for key, value in result.items() if key != "commit"},
                         {"status": "clean", "item": "nightly-2026-12-12", "areas": [], "varying": ["M/A"],
                          "api_coverage": "written"})
        self.assertEqual(lines, ["- [ ] existing"])
        self.assertEqual(self.tree.listed(HOLDOUT), [])

    def test_integrity_checks_the_clean_checkout_before_varying_is_recorded(self):
        self.probe("M/A/varying", "PPF", True)
        result, lines = self.run_nightly(real_varying_check=True)
        self.assertEqual((result["status"], result["areas"], result["varying"]), ("clean", [], ["M/A"]))
        self.assertEqual(lines, ["- [ ] existing"])

    def test_nightly_confirm_commits_a_holdout_variation_without_naming_it(self):
        self.probe("M/A/" + SECRET, "PPPFF", True, HOLDOUT)
        result, lines = self.run_nightly(selected="M/A")
        self.assertEqual((result["status"], result["areas"], result["varying"]), ("clean", [], ["M/A"]))
        self.assertEqual(lines, ["- [ ] existing"])
        self.assertEqual(self.tree.listed(), [])
        self.assertEqual(self.varying(PUBLIC), {})
        self.assertEqual(self.tree.listed(HOLDOUT), [])
        self.assertEqual(self.varying(HOLDOUT), {"M/A/" + SECRET: (3, 2)})
        self.assertEqual(result["taken_off"], ["M/A"])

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
    def test_the_exception_of_a_long_traceback_after_a_progress_line_is_kept(self):
        command = nightly()
        progress = "conform: 3000 probes are more than one build holds (2048); they are built in 2 parts"
        build = "First failing build:\nconformance/probes/M/A/first.swift:2:5: error: cannot find 'missingAPI'"
        frames = "".join('  File "/tree/tools/conform", line %d, in step\n    step()\n' % number for number in range(400))
        stderr = "%s\n%s\nTraceback (most recent call last):\n%sKeyError: 'the actual cause'\n" % (progress, build, frames)
        said = command.cause(stderr)
        self.assertTrue(said.startswith(progress + "\n" + build + "\nTraceback (most recent call last):\n"), said[:500])
        self.assertTrue(said.endswith("\n    step()\nKeyError: 'the actual cause'"), said[-500:])
        self.assertIn("\n[...]\n", said)
        self.assertLess(len(said), len(progress) + 2 * command.CAUSE + 10)
        for status, body in ((1, ""), (-9, "")):
            with self.subTest(status=status), mock.patch.object(command.subprocess, "run",
                    return_value=subprocess.CompletedProcess([], status, body, stderr)), \
                    self.assertRaisesRegex(command.JudgeFailed, "KeyError: 'the actual cause'"):
                command.conform("/tree")

    def test_the_cause_of_a_failed_judge_is_cut_only_at_the_end_of_a_part_and_without_a_message_is_the_end(self):
        command = nightly()
        long = "conform: " + "x" * command.CAUSE
        self.assertEqual(command.cause(long + "\nnext\n"), long[:command.CAUSE] + " [...]\nnext")
        self.assertEqual(command.cause("conform: earlier\nconform: cause\n"), "conform: cause")
        self.assertEqual(command.cause("a" * command.CAUSE + "Traceback's last line"), "a" * (command.CAUSE - 21) + "Traceback's last line")
        for status, body in ((3, ""), (1, "{}")):
            stderr = "conform: the sentence\n" + "diagnostic\n" * 1000
            with self.subTest(status=status), mock.patch.object(command.subprocess, "run",
                    return_value=subprocess.CompletedProcess([], status, body, stderr)), \
                    self.assertRaisesRegex(command.JudgeFailed, "conform: the sentence\ndiagnostic"):
                command.conform("/tree")

    def test_api_report_command_failures_return_false(self):
        command = nightly()
        commands = ["tools/clone-apps", "tools/clone-apps", "git", "tools/api-usage/run", "tools/api-usage/report"]
        with tempfile.TemporaryDirectory() as root:
            for index, name in enumerate(commands):
                with self.subTest(index=index), contextlib.redirect_stderr(io.StringIO()) as stderr:
                    succeeded = [subprocess.CompletedProcess([], 0)] * index
                    failed = subprocess.CompletedProcess([], 3)
                    with mock.patch.object(command.subprocess, "run", side_effect=succeeded + [failed]) as run:
                        self.assertFalse(command.api_report(root))
                    self.assertEqual([call.args[0][0] for call in run.call_args_list], commands[:index + 1])
                    self.assertIn(f"nightly: API coverage report failed: {name} exited with status 3", stderr.getvalue())
            with contextlib.redirect_stderr(io.StringIO()) as stderr, mock.patch.object(
                    command.subprocess, "run", side_effect=FileNotFoundError("tool missing")):
                self.assertFalse(command.api_report(root))
                self.assertIn("nightly: API coverage report failed: tool missing", stderr.getvalue())

    def test_api_report_rejects_changed_pins_or_missing_output(self):
        command = nightly()
        with tempfile.TemporaryDirectory() as root, contextlib.redirect_stderr(io.StringIO()) as stderr:
            statuses = [subprocess.CompletedProcess([], status) for status in (0, 0, 1)]
            with mock.patch.object(command.subprocess, "run", side_effect=statuses):
                self.assertFalse(command.api_report(root))
            self.assertIn("app cloning changed the measured pins", stderr.getvalue())
            with mock.patch.object(command.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)):
                self.assertFalse(command.api_report(root))
            self.assertIn("api-coverage.md", stderr.getvalue())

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
            os.mkdir(os.path.join(root, "harness"))
            shutil.copy2(os.path.join(os.path.dirname(NIGHTLY), "..", "harness", "dispatch_watch.py"),
                         os.path.join(root, "harness", "dispatch_watch.py"))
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
