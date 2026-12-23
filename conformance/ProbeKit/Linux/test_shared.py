# SPDX-License-Identifier: Apache-2.0
"""Tests of the record of probes that do not compile that the worktrees of one repository share
(README.md, "Shared with other worktrees"), against the stand-ins of test_runner.py: a fresh
worktree with several hundred probes that do not compile, a probe whose source changed since the
record, a probe the record holds that compiles in this tree, the record's marks, the record and
its directory as entries that cannot be used, and where git puts the record.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import contextlib
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
import test_runner as stand  # noqa: E402

NAMES = ["p%03d" % index for index in range(1000)]
# 300 probes that do not compile in the tree of main: three of every ten, of which those of
# every hundredth index lack an API that the fresh worktree's tree has.
BROKEN = [name for index, name in enumerate(NAMES) if index % 10 in (1, 4, 7)]
NEEDS_API = [name for index, name in enumerate(NAMES) if index % 100 == 1]
# Edited in the fresh worktree: the first now compiles, the second still does not.
FIXED, STILL = "p004", "p007"
# Does not compile in either tree, with one source.
STEADY = "p014"


class SharedCase(unittest.TestCase):
    def setUp(self):
        self.home = os.path.realpath(tempfile.mkdtemp(prefix="nashi-shared-"))
        self.addCleanup(shutil.rmtree, self.home, True)
        self.record_dir = os.path.join(self.home, "record")

    def tree(self, gateway_mode, fixed=False, api=False):
        """A tree of the 1000 probes. `fixed`: the two edits of the fresh worktree are made;
        `api`: the API that NEEDS_API probes lack is there."""
        tree = stand.Tree(self)
        for name in NAMES:
            extra = ""
            if name in BROKEN:
                extra = "NEEDS_API" if name in NEEDS_API else "DOES_NOT_COMPILE"
            if fixed and name == FIXED:
                extra = "// edited"
            if fixed and name == STILL:
                extra = "DOES_NOT_COMPILE // edited"
            tree.probe("Mod/Area/" + name, extra=extra)
        if api:
            tree.write("Sources/Api.swift", "// the API\n")
        if gateway_mode:
            tree.mode("gateway", gateway_mode)
        return tree

    def run_tree(self, tree, shared=True, builds=None):
        """Runs the tree's runner, with the record when `shared`. Returns the runner, the stop
        (None for a run that finished) and what it printed on standard error."""
        made = tree.new_runner()
        made.shared = runner.Shared(self.record_dir, "toolchain") if shared else None
        if builds is not None:
            made.max_builds = builds
        printed, stop = io.StringIO(), None
        with contextlib.redirect_stderr(printed):
            try:
                made.run().close()
            except runner.Stop as caught:
                stop = caught
        return made, stop, printed.getvalue()

    def record(self, kind="toolchain"):
        with open(os.path.join(self.record_dir, "not-compiled-%s.json" % kind)) as f:
            return json.load(f)

    def digest(self, tree, name):
        with open(tree.path("conformance", "probes", "Mod", "Area", name + ".swift"), "rb") as f:
            return runner.sha256(f.read())

    def statuses(self, tree, names):
        return {name: tree.document("Mod/Area/" + name).get("status", "ok") for name in names}


class FreshWorktree(SharedCase):
    def test_a_fresh_worktree_settles_within_its_budget_from_what_main_found_and_judges_as_from_nothing(self):
        main = self.tree("")
        _, stop, _ = self.run_tree(main)
        self.assertIsNone(stop)
        self.assertEqual(len(main.gateway_calls()), 2)
        held = self.record()["probes"]
        self.assertEqual(sorted(held), ["Mod/Area/" + name for name in BROKEN])
        self.assertEqual(held["Mod/Area/" + BROKEN[0]], {self.digest(main, BROKEN[0]): [main.root]})

        # A worktree freshly cut, whose build names 25 sources at a time as the compiler does,
        # and whose tree has the API and the two edits. Without the record it finds about five of
        # the probes to a failed build and uses up a budget of 40 builds.
        alone = self.tree("waves 25", fixed=True, api=True)
        _, stop, printed = self.run_tree(alone, shared=False, builds=39)
        self.assertIsNotNone(stop)
        self.assertEqual(stop.status, runner.FAILED)
        self.assertIn("after 1 builds of parts and 39 of the search", stop.message)
        self.assertEqual(len(alone.gateway_calls()), 40)

        fresh = self.tree("waves 25", fixed=True, api=True)
        made, stop, printed = self.run_tree(fresh, builds=39)
        self.assertIsNone(stop, stop and stop.message)
        hinted = [name for name in BROKEN if name not in (FIXED, STILL)]
        self.assertIn("conform: %d probes that a run of this or another worktree found not to compile with the source they have now "
                      "are tried as the probes an earlier run left out are\n" % len(hinted), printed)
        calls = fresh.gateway_calls()
        # 16 failed builds of about 18 probes each, and the build that succeeds.
        self.assertEqual(len(calls), 17)
        # The first build stages the probes the record holds with the source they have here first.
        staged_first = sorted(path[len("again/probe_Mod_Area_"):-len(".swift")] for path in calls[0] if path.startswith("again/"))
        self.assertEqual(staged_first, hinted)
        broken_here = [name for name in BROKEN if name not in NEEDS_API and name != FIXED]
        fine_here = [name for name in NAMES if name not in broken_here]
        self.assertEqual(self.statuses(fresh, NAMES), dict({name: "ok" for name in fine_here}, **{name: "build_error" for name in broken_here}))
        for name in broken_here:
            self.assertEqual(fresh.document("Mod/Area/" + name)["detail"], "conformance/probes/Mod/Area/%s.swift:2:5: error: cannot find 'missingAPI' in scope" % name)
        # What the worktree's own list keeps is what a run of it from nothing keeps: the record adds no `earlier`.
        with open(fresh.path(".build", "conform", "conformance", "holdout", "excluded.json")) as f:
            kept = json.load(f)
        self.assertEqual(sorted(kept["probes"]), ["Mod/Area/" + name for name in broken_here])
        self.assertEqual(kept["earlier"], [])

        # The record holds both worktrees' marks. A probe that compiled here keeps the mark of
        # main, whose tree differs, and the changed probe is held with its new source.
        held = self.record()["probes"]
        self.assertEqual(held["Mod/Area/" + NEEDS_API[0]], {self.digest(main, NEEDS_API[0]): [main.root]})
        self.assertEqual(held["Mod/Area/" + STILL], {self.digest(main, STILL): [main.root], self.digest(fresh, STILL): [fresh.root]})
        self.assertEqual(held["Mod/Area/" + STEADY], {self.digest(main, STEADY): sorted([main.root, fresh.root])})
        self.assertEqual(held["Mod/Area/" + FIXED], {self.digest(main, FIXED): [main.root]})

        # Once main's worktree is gone, a source that compiles loses its mark.
        shutil.rmtree(main.root)
        _, stop, _ = self.run_tree(fresh)
        self.assertIsNone(stop)
        held = self.record()["probes"]
        for name in NEEDS_API:
            self.assertNotIn("Mod/Area/" + name, held)
        self.assertEqual(held["Mod/Area/" + STEADY], {self.digest(fresh, STEADY): sorted([main.root, fresh.root])})
        # The edited probe that compiles here loses the mark main's worktree left on its former source.
        self.assertNotIn("Mod/Area/" + FIXED, held)


class Entries(SharedCase):
    """The record and its directory as what cannot be used: said on standard error, and the run
    goes on as one without a record, with the same verdicts."""

    def small(self):
        tree = stand.Tree(self)
        for name, extra in (("b0", "DOES_NOT_COMPILE"), ("b1", "DOES_NOT_COMPILE"), ("fine", "")):
            tree.probe("Mod/Area/" + name, extra=extra)
        return tree

    def settled(self, tree):
        self.assertEqual(self.statuses(tree, ("b0", "b1", "fine")), {"b0": "build_error", "b1": "build_error", "fine": "ok"})

    def test_a_record_not_in_the_format_is_said_ignored_and_written_again(self):
        for text in ("not json", '{"format": 2, "probes": {}}', '{"format": 1, "probes": {"Mod/Area/b0": {"%s": []}}}' % ("0" * 64),
                     '{"format": 1, "probes": {"Mod/Area/b0": {"short": ["/a"]}}}', '{"format": 1, "probes": {}, "probes": {}}',
                     '{"format": 1.0, "probes": {}}', '{"format": 1, "probes": {"Mod/Area/b0": {"%s": ["relative"]}}}' % ("0" * 64)):
            tree = self.small()
            os.makedirs(self.record_dir, exist_ok=True)
            with open(os.path.join(self.record_dir, "not-compiled-toolchain.json"), "w") as f:
                f.write(text)
            _, stop, printed = self.run_tree(tree)
            self.assertIsNone(stop)
            self.assertIn("conform: the shared record of probes that do not compile ", printed, text)
            self.assertIn("; it is ignored and written again\n", printed, text)
            self.settled(tree)
            self.assertEqual(sorted(self.record()["probes"]), ["Mod/Area/b0", "Mod/Area/b1"], text)

    def test_a_record_that_is_no_regular_file_is_ignored_and_a_directory_in_its_place_ends_the_sharing(self):
        path = os.path.join(self.record_dir, "not-compiled-toolchain.json")
        os.makedirs(self.record_dir)
        target = os.path.join(self.home, "elsewhere.json")
        with open(target, "w") as f:
            f.write('{"format": 1, "probes": {}}')
        for make, kind in ((lambda: os.symlink(target, path), "a symbolic link"), (lambda: os.mkfifo(path), "a FIFO")):
            make()
            tree = self.small()
            _, stop, printed = self.run_tree(tree)
            self.assertIsNone(stop)
            self.assertIn("conform: the shared record of probes that do not compile is %s, not a regular file; it is ignored and written again\n" % kind, printed)
            self.settled(tree)
            # Written again in place of the entry; what the link named is as it was.
            self.assertEqual(sorted(self.record()["probes"]), ["Mod/Area/b0", "Mod/Area/b1"])
            with open(target) as f:
                self.assertEqual(f.read(), '{"format": 1, "probes": {}}')
            os.unlink(path)
        os.mkdir(path)
        tree = self.small()
        _, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop)
        self.assertIn("conform: the shared record of probes that do not compile is a directory, not a regular file; it is ignored and written again\n", printed)
        self.assertIn("conform: the shared record cannot be written (IsADirectoryError); this run shares no record of probes that do not compile "
                      "with other worktrees\n", printed)
        self.settled(tree)
        self.assertEqual([name for name in os.listdir(self.record_dir) if name.startswith(".tmp-")], [])

    def test_a_directory_of_the_record_that_is_no_directory_ends_the_sharing(self):
        os.mkdir(os.path.join(self.home, "real"))
        for make, why in ((lambda: os.symlink(os.path.join(self.home, "real"), self.record_dir), "the directory of the shared record is a symbolic link"),
                          (lambda: open(self.record_dir, "w").close(), "the directory of the shared record cannot be made (FileExistsError)")):
            make()
            tree = self.small()
            _, stop, printed = self.run_tree(tree)
            self.assertIsNone(stop)
            self.assertIn("conform: %s; this run shares no record of probes that do not compile with other worktrees\n" % why, printed)
            self.settled(tree)
            self.assertEqual(os.listdir(os.path.join(self.home, "real")), [])
            os.unlink(self.record_dir)

    def test_a_lock_that_is_no_regular_file_ends_the_sharing(self):
        os.makedirs(self.record_dir)
        os.mkfifo(os.path.join(self.record_dir, "lock"))
        tree = self.small()
        _, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop)
        self.assertIn("conform: the lock of the shared record is not a regular file; this run shares no record", printed)
        self.settled(tree)
        self.assertEqual(sorted(os.listdir(self.record_dir)), ["lock"])

    def test_what_the_list_of_a_worktree_kept_from_before_the_record_enters_it_with_the_next_run(self):
        tree = self.small()
        _, stop, _ = self.run_tree(tree, shared=False)
        self.assertIsNone(stop)
        self.assertFalse(os.path.exists(self.record_dir))
        _, stop, printed = self.run_tree(tree)
        self.assertIsNone(stop)
        self.assertEqual(printed, "")
        # Nothing has changed: one build, which succeeds, and the two probes it leaves out are recorded.
        self.assertEqual(len(tree.gateway_calls()), 3)
        self.settled(tree)
        self.assertEqual(self.record(), {"format": 1, "probes": {"Mod/Area/" + name: {self.digest(tree, name): [tree.root]} for name in ("b0", "b1")}})

    def test_a_probe_found_by_halving_is_not_recorded(self):
        tree = stand.Tree(self)
        tree.probe("Mod/Area/a", extra="UNPLACED thing")
        tree.probe("Mod/Area/b")
        _, stop, _ = self.run_tree(tree)
        self.assertIsNone(stop, stop and stop.message)
        self.assertEqual(tree.document("Mod/Area/a")["status"], "build_error")
        self.assertEqual(self.record(), {"format": 1, "probes": {}})

    def test_each_kind_of_build_has_a_record_of_its_own(self):
        shared = runner.Shared(self.record_dir, "target")
        shared.note("/w", {"Mod/Area/b0": "1" * 64}, {})
        self.assertEqual(self.record("target"), {"format": 1, "probes": {"Mod/Area/b0": {"1" * 64: ["/w"]}}})
        self.assertFalse(os.path.exists(os.path.join(self.record_dir, "not-compiled-toolchain.json")))
        self.assertEqual(runner.Shared(self.record_dir, "toolchain").known(), {})
        self.assertEqual(shared.known(), {"Mod/Area/b0": {"1" * 64}})


class Where(SharedCase):
    """Where a runner of a real build keeps the record: below the main checkout, which git names."""

    def git(self, *argv, cwd):
        done = subprocess.run(["git"] + list(argv), cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.assertEqual(done.returncode, 0, done.stderr)

    def test_every_worktree_of_a_repository_shares_the_record_of_its_main_checkout(self):
        main = os.path.join(self.home, "repo")
        os.mkdir(main)
        self.git("init", "-q", cwd=main)
        self.git("-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "start", cwd=main)
        self.git("worktree", "add", "-q", os.path.join(main, ".worktrees", "one"), "-b", "one", cwd=main)
        expected = os.path.join(main, *runner.SHARED_PARTS)
        for root in (main, os.path.join(main, ".worktrees", "one")):
            made = runner.Runner(root)
            self.assertIs(made.shared, runner.ASK_GIT)
            shared = made.shared_record()
            self.assertEqual((shared.directory, os.path.basename(shared.path)), (expected, "not-compiled-toolchain.json"))
            self.assertIs(made.shared_record(), shared)

    def test_a_tree_git_does_not_place_shares_nothing_and_says_so(self):
        made = runner.Runner(self.home)
        printed = io.StringIO()
        with contextlib.redirect_stderr(printed):
            self.assertIsNone(made.shared_record())
            self.assertIsNone(made.shared_record())
        self.assertEqual(printed.getvalue().count("\n"), 1)
        self.assertTrue(printed.getvalue().startswith("conform: git does not say where the repository of this tree is ("), printed.getvalue())
        self.assertTrue(printed.getvalue().endswith("); this run shares no record of probes that do not compile with other worktrees\n"))

    def test_a_runner_with_stand_ins_shares_nothing_unless_given_a_record(self):
        self.assertIsNone(stand.Tree(self).new_runner().shared_record())


if __name__ == "__main__":
    unittest.main()
