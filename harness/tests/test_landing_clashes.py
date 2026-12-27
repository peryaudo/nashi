#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Landings that bring the same public declaration wait for each other (harness/landing-clashes.md).

The declarations are read by the tools/swift-decls that the build of this checkout left. The landings
run the real harness/land in the scratch repository of test_land_builds.
"""
import fcntl
import json
import os
from pathlib import Path
import resource
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
sys.path.append(str(ROOT / "harness/tests"))
import landing_clashes
import landing_line
import land_trial
from hang_limit import HANG_LIMIT
import test_land_builds

TOOL = ROOT / ".build/debug/swift-decls"
API = {"module": "Demo", "symbols": [
    {"name": name, "kind": kind, "area": "Demo/Area"}
    for name, kind in (("shared()", "function"), ("Thing", "struct"), ("Thing.value", "property"),
                       ("Thing:Sendable", "conformance"), ("uses()", "function"), ("other()", "function"))]}
SHARED = "public func shared() {}\n"


def git(where, *args):
    return subprocess.run(["git", *args], cwd=where, check=True, capture_output=True, text=True,
                          timeout=HANG_LIMIT).stdout


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


class ComparisonBudgetTests(unittest.TestCase):
    def test_elapsed_and_processor_limits_have_distinct_diagnostics(self):
        argv = [sys.executable, "-c", f"import time; time.sleep({HANG_LIMIT})"]
        with mock.patch.object(land_trial.time, "monotonic", side_effect=[0, HANG_LIMIT + 1]):
            with self.assertRaisesRegex(landing_clashes.ComparisonTimeout, "git exceeded .* elapsed time"):
                landing_clashes.command(argv, HANG_LIMIT, "git")
        worker = "import time\nwhile time.process_time() < 2: pass"
        argv = ["sh", "-c", '"$@" & wait', "reader", sys.executable, "-c", worker]
        with self.assertRaisesRegex(landing_clashes.ComparisonTimeout,
                                    "tools/swift-decls exceeded .* processor time"):
            landing_clashes.command(argv, 0.25, "tools/swift-decls")


class DeclarationTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        git(self.root, "init", "-qb", "main")
        git(self.root, "config", "user.name", "Test")
        git(self.root, "config", "user.email", "test@example.invalid")
        write(self.root / "api-docs/Demo.json", json.dumps(API))

    def commit(self, files):
        for path, text in files.items():
            if text is None:
                (self.root / path).unlink()
            else:
                write(self.root / path, text)
        git(self.root, "add", "-A")
        git(self.root, "commit", "-qm", "step", "--allow-empty")
        return git(self.root, "rev-parse", "HEAD").strip()

    def brought(self, before, after):
        base = self.commit(before)
        tip = self.commit(after)
        names = landing_clashes.Names(self.root)
        names.add(tip)
        return [(d["name"], d["kind"], d["files"]) for d in
                landing_clashes.brought(self.root, lambda: TOOL, base, tip, names)]

    def test_added_declarations_of_api_docs_are_brought(self):
        self.assertEqual(self.brought({}, {"Sources/Demo/a.swift":
                                           "public struct Thing: Sendable { public var value = 1 }\n"
                                           "public func unlisted() {}\n"}),
                         [("Thing", "type", ["Sources/Demo/a.swift"]),
                          ("Thing.value", "var", ["Sources/Demo/a.swift"]),
                          ("Thing:Sendable", "conformance", ["Sources/Demo/a.swift"])])

    def test_implementing_a_trap_changes_the_status(self):
        trap = 'public func shared() { nashiUnimplemented("shared()") }\n'
        self.assertEqual(self.brought({"Sources/Demo/a.swift": trap}, {"Sources/Demo/a.swift": SHARED}),
                         [("shared()", "func", ["Sources/Demo/a.swift"])])

    def test_a_move_a_use_and_a_changed_body_bring_nothing(self):
        self.assertEqual(self.brought(
            {"Sources/Demo/a.swift": SHARED, "Sources/Demo/b.swift": "func b() {}\n"},
            {"Sources/Demo/a.swift": None, "Sources/Demo/b.swift": "func b() { shared() }\n" + SHARED}), [])

    def test_a_missing_reader_is_an_error_only_when_a_source_changed(self):
        def missing():
            return landing_clashes.reader(self.root)

        base = self.commit({})
        tip = self.commit({"notes.md": "text\n"})
        names = landing_clashes.Names(self.root)
        names.add(tip)
        self.assertEqual(landing_clashes.brought(self.root, missing, base, tip, names), [])
        source = self.commit({"Sources/Demo/a.swift": SHARED})
        with self.assertRaisesRegex(landing_clashes.ClashError, "no built tools/swift-decls"):
            landing_clashes.brought(self.root, missing, base, source, names)

    def test_malformed_api_docs_are_an_error(self):
        tip = self.commit({"api-docs/Demo.json": '{"module": "Demo", "symbols": [{"name": 1}]}'})
        with self.assertRaisesRegex(landing_clashes.ClashError, "not an api-docs document"):
            landing_clashes.Names(self.root).add(tip)

    def test_a_linked_source_file_is_an_error(self):
        base = self.commit({})
        (self.root / "Sources/Demo").mkdir(parents=True)
        os.symlink("../../api-docs/Demo.json", self.root / "Sources/Demo/a.swift")
        tip = self.commit({})
        names = landing_clashes.Names(self.root)
        names.add(tip)
        with self.assertRaisesRegex(landing_clashes.ClashError, "expected a committed regular file"):
            landing_clashes.brought(self.root, lambda: TOOL, base, tip, names)


def processor_seconds():
    """Of this process and the children it has waited for. The comparison runs one step after
    another, so on an idle machine it takes no longer than this."""
    children = resource.getrusage(resource.RUSAGE_CHILDREN)
    return time.process_time() + children.ru_utime + children.ru_stime


class HistoryTests(unittest.TestCase):
    """The four clashes of the goal, each side as the commit of main that declared it.

    A side that is no commit of main is written out here, since its item's landing or abandoning
    leaves its commits to the garbage collector.
    """

    def keys(self, repo, base, tip, *names_of):
        began = processor_seconds()
        names = landing_clashes.Names(repo)
        for revision in names_of:
            names.add(revision)
        found = landing_clashes.brought(repo, lambda: TOOL, base, tip, names)
        self.assertLess(processor_seconds() - began, 10)  # limit: the goal's ten seconds, which load stretches on a wall clock
        return {(d["name"], d["kind"]) for d in found}

    def side(self, commit):
        git(ROOT, "merge-base", "--is-ancestor", commit, "main")
        return self.keys(ROOT, commit + "^", commit, commit)

    def written(self, base, path, text, *names_of):
        """What a commit on `base` with this one new file brings, as a landing reads the names."""
        git(ROOT, "merge-base", "--is-ancestor", base, "main")
        with tempfile.TemporaryDirectory() as temp:
            clone = Path(temp, "clone")
            git(temp, "clone", "-q", "--shared", "--no-checkout", str(ROOT), str(clone))
            git(clone, "config", "user.name", "Test")
            git(clone, "config", "user.email", "test@example.invalid")
            git(clone, "read-tree", base)
            write(clone / "added.swift", text)
            blob = git(clone, "hash-object", "-w", "added.swift").strip()
            git(clone, "update-index", "--add", "--cacheinfo", f"100644,{blob},{path}")
            tree = git(clone, "write-tree").strip()
            tip = git(clone, "commit-tree", tree, "-p", base, "-m", "side").strip()
            return self.keys(clone, base, tip, base, tip, *names_of)

    def view_effects(self):
        """What SwiftUI/ViewEffects declared first, of the names that clashed."""
        return self.written("798a82a320", "Sources/SwiftUI/ViewEffectsSide.swift", """
@frozen public struct UnitPoint: BitwiseCopyable, Hashable, Sendable {}
public extension View {
    nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(_:anchor:)") }
    nonisolated func scaleEffect(x: CGFloat = 1.0, y: CGFloat = 1.0, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(x:y:anchor:)") }
}
""")

    def assert_both(self, first, second, *shared):
        self.assertLessEqual(set(shared), first & second)

    def test_unit_point_of_the_gradients_and_the_view_effects(self):
        self.assert_both(self.side("7b00aacee0"), self.view_effects(), ("UnitPoint", "type"))

    def test_scale_effect_of_the_animations_and_the_view_effects(self):
        self.assert_both(self.side("0a22797fd1"), self.view_effects(), ("View.scaleEffect(_:anchor:)", "func"),
                         ("View.scaleEffect(x:y:anchor:)", "func"))

    def test_fixed_size_of_the_symbols_and_the_shape_kinds(self):
        self.assert_both(self.side("a685f19b46"), self.side("e0d16efefa"), ("View.fixedSize()", "func"),
                         ("View.fixedSize(horizontal:vertical:)", "func"))

    def test_trait_collection_of_the_turning_and_the_environment_actions(self):
        actions = self.written("411dc91557^", "Sources/UIKit/UIKit+EnvironmentActions.swift",
                               "extension UIViewController { open var traitCollection: "
                               "UITraitCollection { viewTraits } }\n", "411dc91557")
        # The turning's commit is the one whose api-docs names the symbol.
        self.assertIn(("UIViewController.traitCollection", "var"), self.side("411dc91557"))
        self.assertEqual(actions, {("UIViewController.traitCollection", "var")})


class LandingCase(unittest.TestCase):
    def setUp(self):
        test_land_builds.LandBuildsTests.setUp(self)
        # The landing that checks this file sets it, which changes what a conflict answers.
        self.env.pop("NASHI_REBASE_OWNERS", None)
        write(self.root / "api-docs/Demo.json", json.dumps(API))
        write(self.root / "Sources/types.swift", "public struct Thing {}\n")
        self.git("add", "--", "api-docs/Demo.json", "Sources/types.swift")
        self.git("commit", "-qm", "name the symbols")
        (self.root / ".build/debug").mkdir(parents=True)
        os.symlink(TOOL, self.root / ".build/debug/swift-decls")
        self.started = []
        self.addCleanup(self.stop)

    git = test_land_builds.LandBuildsTests.git
    write = test_land_builds.LandBuildsTests.write
    item = test_land_builds.LandBuildsTests.item

    def stop(self):
        for landing in self.started:
            if landing.poll() is None:
                os.killpg(landing.pid, signal.SIGKILL)
            landing.communicate(timeout=HANG_LIMIT)

    def pausing_check(self, name):
        """The check of this item waits for .git/go-<name> and exits with the status it holds."""
        self.write(f".git/during-check-Demo_{name}",
                   f"touch .git/checking-{name}\n"
                   f"while [ ! -f .git/go-{name} ]; do sleep 0.05; done\n"
                   f"exit $(cat .git/go-{name})\n")

    def go(self, name, status=0):
        self.write(f".git/go-{name}.new", str(status))
        os.replace(self.root / f".git/go-{name}.new", self.root / f".git/go-{name}")

    def start(self, name, **settings):
        run = self.root / f".git/run-{name}"
        run.mkdir()
        landing = subprocess.Popen(["harness/land", "Demo/" + name], cwd=self.root, start_new_session=True,
                                   env=dict(self.env, NASHI_RUN_DIR=str(run), **settings),
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        self.started.append(landing)
        return landing

    def until(self, what, landing):
        deadline = time.monotonic() + HANG_LIMIT
        while not what():
            self.assertIsNone(landing.poll(), "the landing ended early")
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.02)

    def checking(self, name, landing):
        self.until((self.root / f".git/checking-{name}").exists, landing)

    def waiting(self, name, landing):
        log = self.root / f".git/run-{name}/log"
        self.until(lambda: log.exists() and "waiting for the landing of" in log.read_text(), landing)
        return log

    def finish(self, landing):
        out, err = landing.communicate(timeout=HANG_LIMIT)
        line, = out.splitlines()
        return json.loads(line)

    def two_items(self):
        self.item("First", "Sources/first.swift", SHARED)
        self.item("Second", "Sources/second.swift", SHARED.replace("{}", "{ _ = 0 }"))

    def first_then_second(self, **settings):
        self.two_items()
        self.pausing_check("First")
        first = self.start("First")
        self.checking("First", first)
        self.pausing_check("Second")
        self.go("Second")
        second = self.start("Second", **settings)
        return first, second

    def assert_clash(self, answer, ended):
        self.assertEqual(answer["clashes"], [dict(item="Demo/First", ended=ended, declarations=[dict(
            name="shared()", kind="func", modules=["Demo"], areas=["Demo/Area"], files=["Sources/first.swift"])])])

    def assert_waited(self, second):
        log = self.waiting("Second", second)
        self.assertIn("Demo/First", log.read_text())
        self.assertIn("shared()", log.read_text())
        self.assertIn("Sources/first.swift", log.read_text())
        time.sleep(0.5)
        self.assertIsNone(second.poll())
        self.assertFalse((self.root / ".git/checking-Second").exists())
        self.assertFalse((self.root / ".git/builds").exists())


class LandingTests(LandingCase):
    def test_the_wait_ends_when_the_earlier_landing_succeeds(self):
        first, second = self.first_then_second()
        self.assert_waited(second)
        self.go("First")
        self.assertEqual(self.finish(first)["status"], "merged")
        answer = self.finish(second)
        self.assert_clash(answer, True)
        # It rebased onto the first before its check: the main it merged into holds both files.
        self.assertGreater(answer["clash_wait_s"], 0)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertEqual(self.git("ls-tree", "--name-only", "main", "Sources/").split(),
                         ["Sources/base.swift", "Sources/first.swift", "Sources/second.swift", "Sources/types.swift"])
        self.assertEqual(list((self.root / ".git/nashi-landing").iterdir()), [])

    def test_the_wait_ends_when_the_earlier_landing_fails(self):
        first, second = self.first_then_second()
        self.assert_waited(second)
        self.go("First", 1)
        self.assertEqual(self.finish(first)["status"], "check-failed")
        answer = self.finish(second)
        self.assert_clash(answer, True)
        self.assertEqual(answer["status"], "merged", answer)

    def test_the_wait_ends_when_the_earlier_landing_is_killed(self):
        first, second = self.first_then_second()
        self.assert_waited(second)
        os.killpg(first.pid, signal.SIGKILL)
        answer = self.finish(second)
        self.assert_clash(answer, True)
        self.assertEqual(answer["status"], "merged", answer)

    def test_the_wait_ends_at_its_limit(self):
        first, second = self.first_then_second(NASHI_LANDING_CLASH_WAIT_S="1")
        answer = self.finish(second)
        self.assert_clash(answer, False)
        self.assertGreaterEqual(answer["clash_wait_s"], 1)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertIsNone(first.poll())

    def test_a_limit_past_two_hours_is_refused(self):
        self.two_items()
        answer = self.finish(self.start("First", NASHI_LANDING_CLASH_WAIT_S="7201"))
        self.assertEqual(answer["status"], "error", answer)
        self.assertIn("from 1 to 7200", answer["reason"])

    def test_of_two_at_once_one_lands_and_the_other_waits(self):
        self.two_items()
        self.pausing_check("First")
        self.pausing_check("Second")
        landings = dict(First=self.start("First"), Second=self.start("Second"))
        logs = {name: self.root / f".git/run-{name}/log" for name in landings}
        deadline = time.monotonic() + HANG_LIMIT
        while not (waiting := [n for n, log in logs.items() if log.exists() and "waiting for" in log.read_text()]):
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.02)
        waiter, = waiting
        winner, = set(landings) - {waiter}
        self.checking(winner, landings[winner])
        self.assertFalse((self.root / f".git/checking-{waiter}").exists())
        self.go(winner)
        self.go(waiter)
        answers = {name: self.finish(landing) for name, landing in landings.items()}
        self.assertEqual([answers[winner]["status"], answers[waiter]["status"]], ["merged", "merged"], answers)
        self.assertNotIn("clashes", answers[winner])
        self.assertEqual([c["item"] for c in answers[waiter]["clashes"]], ["Demo/" + winner])

    def test_a_declaration_timeout_is_retried_then_reported_without_ending_landing(self):
        self.item("First", "Sources/first.swift", SHARED)
        source = self.root / "harness/landing_clashes.py"
        original = source.read_text()
        needle = '        done = command([str(tool), *written], DECLARATIONS_CPU_S, "tools/swift-decls",'
        self.assertEqual(original.count(needle), 1)
        source.write_text(original.replace(needle,
            f'        with open({str(self.root / ".git/comparisons")!r}, "a") as log_file:\n'
            '            log_file.write("swift-decls\\n")\n'
            '        raise ComparisonTimeout("tools/swift-decls exceeded its processor time")\n' + needle))
        self.git("add", "--", "harness/landing_clashes.py")
        self.git("commit", "-qm", "comparison stand-in", "--", "harness/landing_clashes.py")
        self.write(".git/during-check-Demo_First", "touch .git/checking-First\n")
        answer = self.finish(self.start("First"))
        self.assertEqual(answer["status"], "merged", answer)
        self.assertTrue((self.root / ".git/checking-First").exists())
        self.assertEqual((self.root / ".git/comparisons").read_text().splitlines(), ["swift-decls"] * 2)
        self.assertEqual(answer["clash_unread"],
                         "the second declaration comparison timed out: tools/swift-decls exceeded its processor time")

    def test_a_declaration_both_only_use_makes_no_wait(self):
        use = "public func %s() { _ = Thing() }\n"
        self.item("First", "Sources/first.swift", use % "uses")
        self.item("Second", "Sources/second.swift", use % "other")
        self.pausing_check("First")
        first = self.start("First")
        self.checking("First", first)
        answer = self.finish(self.start("Second"))
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertIsNone(first.poll())

    def test_a_record_of_a_killed_landing_is_no_peer(self):
        self.two_items()
        record = self.root / ".git/nashi-landing/Demo_First.json"
        write(record, json.dumps(dict(version=1, item="Demo/First", declarations=[])))
        answer = self.finish(self.start("Second"))
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertFalse(record.exists())

    def test_a_malformed_record_of_a_live_landing_is_an_error(self):
        self.two_items()
        record = self.root / ".git/nashi-landing/Demo_First.json"
        write(record, "{}")
        with record.open() as stream:
            fcntl.flock(stream, fcntl.LOCK_EX)
            answer = self.finish(self.start("Second"))
        self.assertEqual(answer["status"], "error", answer)
        self.assertIn("not a landing record", answer["reason"])

    def test_api_docs_that_do_not_parse_are_left_to_the_check(self):
        self.item("First", "Sources/first.swift", SHARED)
        wt = self.root / ".worktrees/Demo_First"
        write(wt / "api-docs/Demo.json", "item\n")
        self.git("add", "--", "api-docs/Demo.json", where=wt)
        self.git("commit", "-qm", "break the document", where=wt)
        self.write(".git/during-check-Demo_First", "touch .git/checking-First\n")
        answer = self.finish(self.start("First"))
        self.assertTrue((self.root / ".git/checking-First").exists(), answer)
        self.assertIn("api-docs/Demo.json: not an api-docs document", answer["clash_unread"])
        self.assertEqual(answer["status"], "merged", answer)

    def test_the_running_items_are_listed_with_their_declarations(self):
        self.two_items()
        said = landing_clashes.describe_running(landing_clashes.running(self.root, "Demo_Second"))
        self.assertIn("- Demo/First: shared() (func; areas Demo/Area) in Sources/first.swift", said.splitlines())
        self.assertIn("source file of its own", said)
        self.assertNotIn("Demo/Second", said)


GAPS = "docs/known-gaps/Demo/Area.md"
APP_FIRST = "## M1 First app first\n\n- [ ] app Demo/%s -- the app\n\n## M1 Other\n\n- [ ] fix Demo/%s -- other\n"


class ConflictTests(LandingCase):
    """Landings whose changes conflict, without a declaration in common."""

    def conflicting(self, path=GAPS):
        self.item("First", path, "first\n")
        self.item("Second", path, "second\n")

    def assert_conflict_clash(self, answer, path=GAPS):
        self.assertEqual(answer["clashes"], [dict(item="Demo/First", ended=True, declarations=[], files=[path])])
        self.assertNotIn("clash_trial_failed", answer)

    def assert_waits_for_first(self, second):
        log = self.waiting("Second", second)
        self.assertIn(f"Demo/First, whose changes conflict in {GAPS}", log.read_text())
        time.sleep(0.5)
        self.assertIsNone(second.poll())
        self.assertFalse((self.root / ".git/checking-Second").exists())
        self.assertFalse((self.root / ".git/builds").exists())
        self.assertEqual(list((self.root / ".git/nashi-line").glob("*")), [])

    def test_a_conflict_with_an_earlier_landing_that_lands_stops_before_the_check(self):
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        self.assert_waits_for_first(second)
        self.go("First")
        self.assertEqual(self.finish(first)["status"], "merged")
        answer = self.finish(second)
        self.assertEqual(answer["status"], "conflict", answer)
        self.assertEqual(answer["paths"], [GAPS])
        self.assert_conflict_clash(answer)
        self.assertFalse((self.root / ".git/checking-Second").exists())
        said = landing_clashes.describe(answer["clashes"]).splitlines()
        self.assertIn(f"- Demo/First: conflicts in {GAPS}", said)

    def test_a_conflict_with_an_earlier_landing_that_fails_lets_the_later_one_land(self):
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        self.assert_waits_for_first(second)
        self.go("First", 1)
        self.assertEqual(self.finish(first)["status"], "check-failed")
        answer = self.finish(second)
        self.assertEqual(answer["status"], "merged", answer)
        self.assert_conflict_clash(answer)
        self.assertGreater(answer["clash_wait_s"], 0)
        self.assertEqual(self.git("show", "main:" + GAPS), "second\n")

    def test_a_conflict_in_record_files_alone_makes_no_wait(self):
        self.conflicting("DECISIONS.md")
        first, second = self.first_then_second_of_the_items()
        answer = self.finish(second)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertNotIn("clash_trial_failed", answer)
        self.assertIsNone(first.poll())

    def test_of_two_conflicting_landings_that_start_together_one_waits(self):
        self.conflicting()
        self.pausing_check("First")
        self.pausing_check("Second")
        landings = dict(First=self.start("First"), Second=self.start("Second"))
        logs = {name: self.root / f".git/run-{name}/log" for name in landings}
        deadline = time.monotonic() + HANG_LIMIT
        while not (waiting := [n for n, log in logs.items() if log.exists() and "waiting for" in log.read_text()]):
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.02)
        waiter, = waiting
        winner, = set(landings) - {waiter}
        self.checking(winner, landings[winner])
        self.assertFalse((self.root / f".git/checking-{waiter}").exists())
        self.go(winner)
        answers = {name: self.finish(landing) for name, landing in landings.items()}
        self.assertEqual([answers[winner]["status"], answers[waiter]["status"]], ["merged", "conflict"], answers)
        self.assertNotIn("clashes", answers[winner])
        self.assertEqual([c["item"] for c in answers[waiter]["clashes"]], ["Demo/" + winner])

    def ranked(self, first_of_app, other):
        self.write("BACKLOG.md", APP_FIRST % (first_of_app, other))
        self.git("add", "--", "BACKLOG.md")
        self.git("commit", "-qm", "ranks")

    def test_the_first_rank_does_not_wait_for_an_item_outside_it(self):
        self.ranked("Second", "First")
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        answer = self.finish(second)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertNotIn("rank_unread", answer)
        self.assertIsNone(first.poll())

    def test_the_first_rank_does_not_wait_for_a_shared_declaration_of_an_item_outside_it(self):
        self.ranked("Second", "First")
        first, second = self.first_then_second()
        answer = self.finish(second)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertIsNone(first.poll())

    def test_an_item_outside_the_first_rank_waits_for_one_in_it(self):
        self.ranked("First", "Second")
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        self.assert_waits_for_first(second)

    def test_a_repeated_precheck_trial_finds_the_conflict(self):
        source = self.root / "harness/land_trial.py"
        original = source.read_text()
        needle = "        stops = trial(wt, tip, onto, earlier)\n"
        self.assertEqual(original.count(needle), 1)
        source.write_text(original.replace(needle,
            f'        marker = Path({str(self.root / ".git/first-attempt")!r})\n'
            '        if earlier is not None:\n'
            '            from landing_line import idle_landings\n'
            f'            assert not idle_landings({str(self.root)!r}), "trial counted as a wait"\n'
            '        if earlier is not None and not marker.exists():\n'
            '            marker.touch()\n'
            '            sys.exit("first attempt could not answer")\n' + needle))
        self.git("add", "--", "harness/land_trial.py")
        self.git("commit", "-qm", "trial stand-in", "--", "harness/land_trial.py")
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        self.assert_waits_for_first(second)
        self.assertEqual(landing_line.idle_landings(self.root), {"Demo/Second"})
        self.go("First")
        self.assertEqual(self.finish(first)["status"], "merged")
        answer = self.finish(second)
        self.assertEqual(answer["status"], "conflict", answer)
        self.assert_conflict_clash(answer)
        self.assertEqual(answer["trials"], dict(made=2, repeated=1, given_up=0))
        self.assertEqual(landing_line.idle_landings(self.root), set())

    def assert_nobody_waits(self, first, second, why):
        answer = self.finish(second)
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertIn("Demo/First: ", answer["clash_trial_failed"])
        self.assertIn(why, answer["clash_trial_failed"])
        self.assertEqual(answer["trials"], dict(made=2, repeated=1, given_up=1))
        self.assertIsNone(first.poll())

    def test_a_trial_past_its_limit_makes_nobody_wait(self):
        source = self.root / "harness/land_trial.py"
        self.assertEqual(source.read_text().count("TRIAL_S = 595\n"), 1)
        source.write_text(source.read_text().replace("TRIAL_S = 595\n", "TRIAL_S = 0\n"))
        self.git("add", "--", "harness/land_trial.py")
        self.git("commit", "-qm", "a trial without time")
        self.conflicting()
        first, second = self.first_then_second_of_the_items()
        self.assert_nobody_waits(first, second, "0 seconds")

    def test_a_trial_that_cannot_be_made_makes_nobody_wait(self):
        self.item("Second", GAPS, "second\n")
        record = self.root / ".git/nashi-landing/Demo_First.json"
        write(record, json.dumps(dict(version=1, item="Demo/First", tip="0" * 40, declarations=[])))
        with record.open() as stream:
            fcntl.flock(stream, fcntl.LOCK_EX)
            answer = self.finish(self.start("Second"))
        self.assertEqual(answer["status"], "merged", answer)
        self.assertNotIn("clashes", answer)
        self.assertIn("Demo/First: the trial exited", answer["clash_trial_failed"])

    def first_then_second_of_the_items(self):
        self.pausing_check("First")
        first = self.start("First")
        self.checking("First", first)
        self.pausing_check("Second")
        self.go("Second")
        return first, self.start("Second")


if __name__ == "__main__":
    if not TOOL.is_file():
        sys.exit(f"{TOOL} is not built: run make build")
    unittest.main()
