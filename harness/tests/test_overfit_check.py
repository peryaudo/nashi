#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the overfit check before each Review (PROMPT.md §7.4, ADR-0355), run by `make check`.

fix.py and area.py run in Python with the stand-ins of test_role_handoffs.py, the answers of
harness/overfit-check among them. harness/overfit-check itself runs on a scratch repository whose
tools/conform is the real judge on recorded results: nothing is built."""
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path
from unittest.mock import patch

sys.dont_write_bytecode = True
HARNESS = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(HARNESS), str(HARNESS / "tests"), str(HARNESS.parent / "tools" / "comparator")]
import flow_common
from checkout_env import checkout_env
from hang_limit import HANG_LIMIT
from test_conform import CONFORM, HOLDOUT, Tree
from test_role_handoffs import HandoffSteps, work

SCRIPT = HARNESS / "overfit-check"
AREA = "Foundation/Demo"
OTHER = "Foundation/Other"
NOT_JUDGED = dict(judged=False)
PASSES = dict(judged=True, overfit=False)
FAILS = dict(judged=True, overfit=True)


def added(count, first=0):
    return [f"{AREA}/added_{first + i}" for i in range(count)]


class CheckSteps(HandoffSteps):
    """`checks` are the verdicts of the check before each Review in turn and `additions` what each call of the probe author for them committed."""

    def __init__(self, checks, additions=(), *, flow="fix", authors=None):
        authors = authors if authors is not None else [
            work(f"SECRET-{i}", areas=[AREA], open=[f"SECRET-open-{i}"], probeFindings=[f"SECRET-finding-{i}"])
            for i in range(len(additions))]
        super().__init__([work()] * (len(additions) + 1), authors, [{"findings": []}] * 4, [])
        self.checks = list(checks)
        self.additions = list(additions)
        if flow == "area":
            self.path = self.path.with_name("area.py")
            self.answers["nashi-spec-author"] = iter(["done"])
            self.answers["nashi-probe-author"] = iter([work(areas=[AREA]), *authors])

    def overfit_repair(self, directory, before, areas):
        assert areas == [AREA], areas
        return self.additions.pop(0)

    def patch_id(self, directory):
        return str(len(self.events))

    def overfit_check(self, directory, item):
        assert item == AREA, item
        self.events.append(dict(type="check"))
        return self.checks.pop(0).get("overfit", False)


class Flow(unittest.TestCase):
    def run_flow(self, checks, additions=(), *, kind="fix", **options):
        self.steps = CheckSteps(checks, additions, flow=kind, **options)
        run = self.steps.run(dict(id=AREA, kind=kind, milestone=4, goal="Demo"))
        self.events = run["events"]
        self.assertEqual(run["result"]["status"], "landed", run["result"])
        self.assertEqual(self.steps.checks, [], "every expected check ran")
        self.assertEqual(self.steps.additions, [], "every expected probe author call ran")

    def tasks(self, role):
        return [e["prompt"] for e in self.events if e["type"] == "nashi-" + role]

    def order(self):
        names = []
        for event in self.events:
            command = event.get("command", "")
            if event["type"] in ("check", "nashi-probe-author", "nashi-implementer", "nashi-reviewer"):
                names.append(event["type"].removeprefix("nashi-"))
            elif command.startswith("harness/oracle-request"):
                names.append("oracle")
        return names

    def assert_owners_told_nothing(self):
        for task in self.tasks("implementer") + self.tasks("reviewer"):
            for word in ("SECRET", "overfit", "OVERFIT"):
                self.assertNotIn(word, task)

    def test_an_area_that_passes_goes_on_to_review(self):
        self.run_flow([PASSES])
        self.assertEqual(self.order(), ["implementer", "check", "reviewer"])

    def test_an_area_that_fails_goes_to_the_probe_author_the_oracle_and_work_and_is_checked_again(self):
        for kind in ("fix", "area"):
            with self.subTest(kind=kind):
                self.run_flow([FAILS, PASSES], [added(2)], kind=kind)
                order = self.order()
                start = order.index("implementer")
                self.assertEqual(order[start:], ["implementer", "check", "probe-author", "oracle",
                                                 "implementer", "check", "reviewer"])
                author = self.tasks("probe-author")[-1]
                self.assertIn(f"The check before the review failed the overfit rule of PROMPT.md §7.4 for {AREA}. "
                              "Compare", author)
                self.assertIn("at most 15,", author)
                self.assertIn(f"New public probes of {AREA} are on the branch", self.tasks("implementer")[-1])
                self.assert_owners_told_nothing()

    def test_an_author_with_nothing_to_add_leaves_the_area_to_the_landing(self):
        for name, answer in (("nothing", work("SECRET-none")), ("unmet", work("SECRET-none", unmet="SECRET-unmet"))):
            with self.subTest(name):
                self.run_flow([FAILS], [[]], authors=[answer])
                self.assertEqual(self.order(), ["implementer", "check", "probe-author", "reviewer"])
                self.assert_owners_told_nothing()

    def test_an_area_that_stays_failing_is_reviewed_when_the_bound_is_used_up(self):
        self.run_flow([FAILS, FAILS, FAILS], [added(9), added(6, 9)])
        self.assertEqual(self.order(), ["implementer", "check", "probe-author", "oracle", "implementer",
                                        "check", "probe-author", "oracle", "implementer", "check", "reviewer"])
        self.assertIn("at most 6,", self.tasks("probe-author")[-1])
        self.assert_owners_told_nothing()


class Driver(unittest.TestCase):
    """What run-flow makes of the script's answer."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        loader = SourceFileLoader("run_flow_overfit_check", str(HARNESS / "run-flow"))
        module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        with patch.object(sys, "dont_write_bytecode", True):
            loader.exec_module(module)
        module.ROOT = self.root
        self.driver = module.Driver("fix", AREA)
        self.driver.run_dir = self.root / "run"
        self.driver.run_dir.mkdir()
        self.driver.common = flow_common
        self.driver.checkout_env = checkout_env
        self.logged = []
        self.driver.log = self.logged.append
        # The command runs in the item worktree and reaches the script of the root checkout.
        self.worktree = self.root / ".worktrees/Foundation_Demo"
        self.worktree.mkdir(parents=True)
        (self.root / "harness").mkdir()

    def check(self, reply, status=0):
        script = self.root / "harness/overfit-check"
        script.write_text(f"#!/bin/sh\n[ \"$*\" = {AREA} ] || exit 9\ncat <<'EOF'\n{reply}\nEOF\nexit {status}\n")
        script.chmod(0o755)
        self.logged.clear()
        return self.driver.overfit_check(".worktrees/Foundation_Demo", AREA)

    def test_a_verdict_is_taken_and_only_a_failing_one_is_true(self):
        for reply, failing in ((FAILS, True), (PASSES, False), (NOT_JUDGED, False)):
            with self.subTest(reply=reply):
                self.assertIs(self.check(json.dumps(reply)), failing)
                self.assertFalse([line for line in self.logged if "could not judge" in line])

    def test_a_check_that_cannot_judge_says_so_with_the_area_alone_and_goes_on(self):
        for reply, status in (("sealed_case 3/5", 2), (json.dumps(FAILS), 1), ("{\"judged\": true}", 0),
                              ("{\"judged\": 1}", 0), ("", 0)):
            with self.subTest(reply=reply, status=status):
                self.assertIs(self.check(reply, status), False)
                said = [line for line in self.logged if "overfit check of" in line]
                self.assertEqual(said, [f"the overfit check of {AREA} before Review could not judge "
                                        f"(exit {status}); the run goes on"])
                self.assertNotIn("sealed_case", "\n".join(self.logged))


class Script(unittest.TestCase):
    """harness/overfit-check against the real judge."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.tree = Tree(tmp.name)
        self.write("conformance/TARGET_AREAS.txt", AREA + "\n")
        self.write("harness/env.sh", "")
        self.write("harness/limited", '#!/bin/sh\nexec "$@"\n', 0o755)
        # The arguments go through; the tree and its recorded results stand in for the build.
        self.write("tools/conform", "#!/bin/sh\n"
                   '[ "$1" = --optional-libraries ] && exit 0\n'
                   f'[ "$1" = --target-areas ] && exec "{sys.executable}" -B "{CONFORM}" "$@" --root "$PWD"\n'
                   'echo "$NASHI_BUILD_KIND ${NASHI_LANDING_HOLDOUT_REPORT-unset} $*" >> "$PWD/.build/asked"\n'
                   f'exec "{sys.executable}" -B "{CONFORM}" "$@" --root "$PWD" --results "$PWD/.build/conform/results"\n', 0o755)
        os.makedirs(self.root / ".build")
        self.git("init", "-q", "-b", "main")
        self.git("commit", "-q", "--allow-empty", "-m", "main has no such area")
        self.git("checkout", "-q", "-b", "item/Foundation_Demo")

    def write(self, path, text, mode=None):
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
        (self.root / path).write_text(text)
        if mode:
            (self.root / path).chmod(mode)

    def git(self, *args):
        subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", *args], cwd=self.root,
                       check=True, capture_output=True, timeout=HANG_LIMIT)

    def probes(self, holdout_failing, public_failing=0, area=AREA):
        for index in range(5):
            self.tree.probe(f"{area}/public_{index}", actual=2 if index < public_failing else 1)
            self.tree.probe(f"{area}/sealed_case_{index}", HOLDOUT, actual=2 if index < holdout_failing else 1)

    def check(self, area=AREA, *, landing=False):
        env = dict(os.environ, NASHI_LANDING_HOLDOUT_REPORT="1")
        env.pop("NASHI_BUILD_KIND", None)
        flags = ["--landing"] if landing else []
        ran = subprocess.run([sys.executable, "-B", str(SCRIPT), *flags, area], cwd=self.root, env=env,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        for said in (ran.stdout, ran.stderr):
            self.assertNotIn("sealed_case", said)
        return ran

    def answer(self, area=AREA):
        ran = self.check(area)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""), ran.stdout)
        return json.loads(ran.stdout)

    def asked(self):
        path = self.root / ".build/asked"
        return path.read_text().splitlines() if path.exists() else []

    def test_an_area_new_to_main_is_judged_alone_with_both_sets_and_nothing_recorded(self):
        self.probes(holdout_failing=2)
        self.probes(holdout_failing=5, area=OTHER)
        before = self.tree.files()
        self.assertEqual(self.answer(), FAILS)
        self.assertEqual(self.asked(), [f"full unset --filter {AREA} --holdout --no-write --json"])
        after = self.tree.files()
        del after[".build/asked"]
        self.assertEqual({k: v for k, v in after.items() if not k.startswith(".git/")},
                         {k: v for k, v in before.items() if not k.startswith(".git/")})

    def test_an_area_whose_rates_agree_passes(self):
        self.probes(holdout_failing=0)
        self.assertEqual(self.answer(), PASSES)

    def test_the_second_difference_without_the_named_gaps_decides_too(self):
        self.probes(holdout_failing=0, public_failing=2)
        self.assertEqual(self.answer(), FAILS)
        self.write(f"docs/known-gaps/{AREA}.md", "- `public_0` waits.\n- `public_1` waits.\n")
        self.assertEqual(self.answer(), PASSES)

    def test_the_build_that_is_there_is_used(self):
        self.probes(holdout_failing=0)
        self.write(".build/nashi-target/kind", "work")
        self.answer()
        self.assertEqual(self.asked()[0].split()[0], "work")

    def test_landing_uses_the_resolved_full_tree_even_with_a_work_tree_beside(self):
        self.probes(holdout_failing=0, public_failing=2)
        self.write(".build/nashi-target/kind", "full")
        self.write(".build/nashi-target-work/kind", "work")
        self.write(f"docs/known-gaps/{AREA}.md", "- `public_0` waits.\n- `public_1` waits.\n")
        ran = self.check(landing=True)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""), ran.stdout)
        self.assertEqual(json.loads(ran.stdout), PASSES)
        self.assertEqual(self.asked(), [f"full unset --filter {AREA} --holdout --no-write --json"])

    def test_a_work_tree_beside_is_taken_before_an_unfinished_full_one_in_use(self):
        self.probes(holdout_failing=0)
        for marker in ("full", None):
            with self.subTest(marker=marker):
                shutil.rmtree(self.root / ".build/nashi-target", ignore_errors=True)
                os.makedirs(self.root / ".build/nashi-target")
                if marker:
                    self.write(".build/nashi-target/kind", marker)
                self.write(".build/nashi-target-work/kind", "work")
                (self.root / ".build/asked").unlink(missing_ok=True)
                self.assertEqual(self.answer(), PASSES)
                self.assertEqual([line.split()[0] for line in self.asked()], ["work"])

    def test_a_full_tree_alone_is_used(self):
        self.probes(holdout_failing=0)
        self.write(".build/nashi-target/kind", "full")
        self.answer()
        self.assertEqual([line.split()[0] for line in self.asked()], ["full"])

    def test_a_tree_beside_that_cannot_be_read_gives_no_verdict(self):
        self.probes(holdout_failing=0)
        self.write(".build/nashi-target/kind", "full")
        beside = self.root / ".build/nashi-target-work"

        def marked(text):
            return lambda: self.write(".build/nashi-target-work/kind", text)

        def fifo():
            beside.mkdir()
            os.mkfifo(beside / "kind")

        def link():
            self.write(".build/elsewhere/kind", "work")
            beside.symlink_to("elsewhere")

        def unreadable():
            marked("work")()
            (beside / "kind").chmod(0)

        def closed():
            marked("work")()
            beside.chmod(0)

        cases = dict(no_kind=marked("neither"), other_kind=marked("full"), no_marker=beside.mkdir, fifo=fifo,
                     link=link, file=lambda: self.write(".build/nashi-target-work", "work"))
        if os.geteuid():  # the superuser reads what has no permission
            cases.update(unreadable=unreadable, closed=closed)
        for name, make in cases.items():
            with self.subTest(name):
                make()
                try:
                    ran = self.check()
                    self.assertEqual((ran.returncode, ran.stdout), (2, ""), ran.stderr)
                    self.assertEqual(self.asked(), [])
                finally:
                    if beside.is_symlink() or beside.is_file():
                        beside.unlink()
                    else:
                        beside.chmod(0o755)
                        shutil.rmtree(beside)

    def test_an_area_with_an_absent_optional_library_is_not_judged(self):
        self.probes(holdout_failing=0, public_failing=5)
        self.write("conformance/OPTIONAL_LIBRARIES.txt", AREA + " libheif\n")
        path = ".build/conform/results/optional-libraries.json"
        self.write(path, json.dumps({"version": 1, "libraries": {"libheif": False}}))
        self.assertEqual(self.answer(), NOT_JUDGED)
        self.write(path, json.dumps({"version": 1, "libraries": {"libheif": True}}))
        self.assertEqual(self.answer(), FAILS)

    def test_an_area_the_rule_does_not_reach_is_not_run(self):
        self.probes(holdout_failing=0)
        self.probes(holdout_failing=5, area=OTHER)
        self.assertEqual(self.answer(OTHER), NOT_JUDGED, "not listed for the target")
        self.assertEqual(self.answer("harness/overfit-check"), NOT_JUDGED, "no area")
        for kind, name in ((HOLDOUT, "without holdout probes"), ("public", "without public probes")):
            with self.subTest(name):
                self.probes(holdout_failing=0)
                shutil.rmtree(Path(self.tree.source(AREA + "/x", kind)).parent)
                self.assertEqual(self.answer(), NOT_JUDGED)
        self.assertEqual(self.asked(), [])

    def test_a_judge_that_fails_gives_no_verdict_and_nothing_of_what_it_printed(self):
        self.probes(holdout_failing=5)
        for status in (0, 1, 3):
            with self.subTest(status=status):
                self.write("tools/conform", '#!/bin/sh\n[ "$1" = --target-areas ] && echo ' + AREA + ' && exit 0\n'
                           '[ "$1" = --optional-libraries ] && exit 0\n'
                           f"echo sealed_case_1 3/5\necho sealed_case_1 >&2\nexit {status}\n", 0o755)
                ran = self.check()
                self.assertEqual((ran.returncode, ran.stdout), (2, ""))
                self.assertNotIn("3/5", ran.stderr)
                self.assertIn(f"status {status}", ran.stderr)

    def test_a_list_or_a_marker_that_cannot_be_read_is_not_taken_as_empty(self):
        self.probes(holdout_failing=0)
        self.write(".build/nashi-target/kind", "neither")
        self.assertEqual(self.check().returncode, 2)
        os.remove(self.root / "conformance/TARGET_AREAS.txt")
        os.mkfifo(self.root / "conformance/TARGET_AREAS.txt")
        ran = self.check()
        self.assertEqual((ran.returncode, ran.stdout), (2, ""))
        self.assertEqual(self.asked(), [])


if __name__ == "__main__":
    unittest.main()
