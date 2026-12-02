# SPDX-License-Identifier: Apache-2.0
"""Tests of the probe stage on the Nashi target area by area (PROMPT_AMENDMENTS item 31, ADR-0042;
the docstring of tools/conform, "Target areas"; the head of conformance/TARGET_AREAS.txt, which
states the format of the list; the docstring of harness/merge-request):

- the list: what it may hold, every kind of entry in its place, an area without a probe, that a
  line of the history the tree is based on is never removed (`--target-areas`, the ratchet, the
  gate) and neither is the file, that git failing on a work tree is no list that passed, that
  `make check` runs the check of the list, and that the list of the repository itself passes it;
- `--baseline` is refused for a listed area, before anything is built;
- a run of a tree that lists an area: the probes of each area are staged for, built by, and run in
  the build of that area alone, with stand-ins for the build daemon's gateway and the two hosts;
  a listed probe that does not compile is FAIL and none is skipped; with no area listed the run
  is the one runner's, as before; a run names as judged on the target, and a run that writes
  marks in STATUS.json, the areas whose results the runner of the target wrote in that run, and
  no run of results from elsewhere (--root, --results) names or marks any;
- harness/merge-request: a unit that adds an area's line is judged by the ordinary gate of that
  area, and a unit that removes a line is sent back.

The fourth step of the build daemon, which compiles the stage for the target, has its tests in
harness/build-daemon itself. Run by `tools/conform --selftest`, and so by `make check`."""
import contextlib
import fcntl
import importlib.machinery
import importlib.util
import io
import json
import os
import shutil
import subprocess
import sys
import unittest
import unittest.mock

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, "conformance", "ProbeKit", "Linux"))
sys.path.insert(0, os.path.join(REPO, "harness", "tests"))
import judge  # noqa: E402
import runner  # noqa: E402
import test_merge_request as queue  # noqa: E402
import test_runner as stand  # noqa: E402
from test_conform import CONFORM, GATE, HOLDOUT, Case  # noqa: E402

LIST = "conformance/TARGET_AREAS.txt"
HEAD = "# SPDX-License-Identifier: Apache-2.0\n# a comment\n\n"
JUDGED = "conform: judged against the build for the Nashi target: "
NEVER = "a line is never removed (PROMPT_AMENDMENTS item 31)"
MISSING = "conform: %s is missing; a list of no area is the file with its comments alone\n" % LIST
UNREADABLE = "so the history of %s cannot be read and nothing says that no line of it was removed" % LIST
JUDGING = ((), ("--no-write", "--holdout"), ("--filter", "M/A"), ("--ratchet",), GATE)


def apart(root):
    """The environment in which git answers for the tree alone (test_runner.Command.apart)."""
    env = {name: value for name, value in os.environ.items() if not name.startswith("GIT_") and name != runner.SESSION}
    env.update(HOME=root, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_CEILING_DIRECTORIES=os.path.dirname(os.path.realpath(root)),
               GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
    return env


class Listed(Case):
    """A tree of results that came from elsewhere (--root): the list is read, nothing is built."""

    def setUp(self):
        super().setUp()
        for area in ("M/A", "M/B"):
            for index in range(2):
                self.tree.probe("%s/p%d" % (area, index))
                self.tree.probe("%s/h%d" % (area, index), HOLDOUT)

    def list(self, text):
        path = self.tree.path(*LIST.split("/"))
        if os.path.lexists(path):
            os.remove(path)
        if text is not None:
            with open(path, "wb") as f:
                f.write(text if isinstance(text, bytes) else text.encode())

    def conform(self, *args, **environment):
        done = subprocess.run([sys.executable, "-B", CONFORM, "--root", self.tree.root] + list(args), env=dict(apart(self.tree.root), **environment),
                              stdin=subprocess.DEVNULL, text=True, capture_output=True, timeout=120)
        self.assertNotIn("Traceback", done.stderr)
        return done.returncode, done.stdout + done.stderr

    def assertMissing(self, holder):
        """The file is gone from a tree whose history holds it, in the commit `holder`: no mode takes that for a list of no area."""
        self.assertEqual(self.conform("--target-areas"), (2, MISSING))
        for mode in JUDGING:
            with self.subTest(mode=mode):
                before = self.tree.files()
                self.assertEqual(self.conform(*mode), (2, "conform: %s is missing, and commit %s of the history the tree is based on holds it; the file is "
                                                          "never removed, and a list of no area is the file with its comments alone\n" % (LIST, holder)))
                self.assertEqual(self.tree.files(), before)

    def git(self, *args):
        done = subprocess.run(["git", "-C", self.tree.root] + list(args), env=apart(self.tree.root), text=True, capture_output=True)
        self.assertEqual(done.returncode, 0, done.stderr)
        return done.stdout

    def commit(self, text, message="list"):
        self.list(text)
        if text is None:
            self.git("rm", "-q", "--cached", "--", LIST)
        else:
            self.git("add", "--", LIST)
        self.git("commit", "-q", "--allow-empty", "-m", message)


class TheList(Listed):
    MODES = (("--target-areas",), (), ("--no-write", "--holdout"), ("--ratchet",), GATE)

    def test_a_list_of_comments_alone_lists_no_area_and_every_run_is_what_it_was(self):
        before = [self.conform(*mode) for mode in self.MODES[1:]]
        self.list(HEAD)
        code, out = self.conform("--target-areas")
        self.assertEqual((code, out), (0, "conform: %s lists 0 areas whose probes are built and judged on the Nashi target; the tree is not the top "
                                          "of a git work tree with a commit, so no history holds the list to its lines\n" % LIST))
        self.assertEqual([self.conform(*mode) for mode in self.MODES[1:]], before)
        self.assertEqual([code for code, _ in before], [0, 0, 0, 0])
        self.assertNotIn(JUDGED, "".join(out for _, out in before))

    def test_the_areas_listed_are_printed_and_no_run_of_results_from_elsewhere_names_one_as_judged_on_the_target(self):
        self.list(HEAD + "M/B\n# M/A is not listed\n")
        self.assertEqual(self.conform("--target-areas")[1].splitlines()[:2], ["M/B", "conform: %s lists 1 area whose probes are built and judged on the Nashi "
                                                                                    "target; the tree is not the top of a git work tree with a commit, so no "
                                                                                    "history holds the list to its lines" % LIST])
        # Nothing was built for --root, and nothing says which build wrote the results that are read.
        for mode in ((), ("--filter", "M/B"), ("--filter", "M/A"), ("--ratchet",), ("--gate", "--holdout", "--filter", "M/B"), GATE,
                     ("--results", self.tree.results), ("--results", self.tree.results, "--filter", "M/B")):
            with self.subTest(mode=mode):
                code, out = self.conform("--no-write", *mode) if not mode or mode[0] in ("--filter", "--results") else self.conform(*mode)
                self.assertEqual(code, 0, out)
                self.assertNotIn("Nashi target", out)
                code, out = self.conform("--json", *(("--no-write",) if not mode or mode[0] in ("--filter", "--results") else ()), *mode)
                self.assertEqual((code, json.loads(out)["target_areas"]), (0, []))

    def test_a_run_of_results_from_elsewhere_that_writes_marks_no_area_as_judged_on_the_target(self):
        self.list(HEAD + "M/B\n")
        self.assertEqual(self.conform("--holdout")[0], 0)
        areas = self.tree.status()["modules"]["M"]["areas"]
        self.assertEqual((sorted(areas["A"]), sorted(areas["B"])), (["holdout", "public"], ["holdout", "public"]))
        self.assertNotIn("build", self.tree.read(*judge.STATUS_FILE))

    def test_a_tree_without_the_file_lists_no_area_and_the_check_of_the_list_requires_it(self):
        code, out = self.conform("--target-areas")
        self.assertEqual((code, out), (2, "conform: %s is missing; a list of no area is the file with its comments alone\n" % LIST))
        for mode in self.MODES[1:]:
            code, out = self.conform(*mode)
            self.assertEqual(code, 0, out)
            self.assertNotIn(JUDGED, out)

    def test_a_line_that_is_not_an_area_and_nothing_else_is_refused_by_every_mode(self):
        wrong = {"M/B \n": "is not <Module>/<Area>", " M/B\n": "is not <Module>/<Area>", "M/B # note\n": "is not <Module>/<Area>",
                 "M/B/p0\n": "is not <Module>/<Area>", "M\n": "is not <Module>/<Area>", "M/B\r\n": "is not <Module>/<Area>",
                 "M/B\tM/A\n": "is not <Module>/<Area>", "M/B": "the last line does not end with a newline",
                 "M/A\n# c\nM/B\nM/A\n": "%s:4: M/A is listed twice" % LIST, "M/B\nm/b\n": "%s:2: m/b differs only in case from M/B" % LIST,
                 b"M/B\n\xff\n": "it is not UTF-8 text", "M/B\n\x00\n": "is not <Module>/<Area>"}
        for text, said in wrong.items():
            for mode in self.MODES:
                with self.subTest(text=text, mode=mode):
                    self.list(text)
                    code, out = self.conform(*mode)
                    self.assertEqual(code, 2, out)
                    self.assertIn(said, out)
                    self.assertTrue(out.startswith("conform: " + LIST), out)
                    self.assertEqual(out.count("\n"), 1, out)

    def test_an_entry_that_is_no_regular_file_is_refused_and_never_opened(self):
        path = self.tree.path(*LIST.split("/"))
        good = self.tree.path("good.txt")
        self.tree.write(good, "M/B\n")
        for make, kind in ((lambda: os.symlink(good, path), "a symbolic link"), (lambda: os.symlink("nowhere", path), "a symbolic link"),
                           (lambda: os.mkdir(path), "a directory"), (lambda: os.mkfifo(path), "a FIFO")):
            for mode in self.MODES:
                with self.subTest(kind=kind, mode=mode):
                    make()
                    try:
                        code, out = self.conform(*mode)
                    finally:
                        os.rmdir(path) if os.path.isdir(path) and not os.path.islink(path) else os.remove(path)
                    self.assertEqual((code, out), (2, "conform: %s cannot be read: it is %s, not a regular file\n" % (LIST, kind)))

    def test_another_spelling_of_the_name_beside_it_is_refused(self):
        for present in (True, False):
            for mode in self.MODES:
                with self.subTest(present=present, mode=mode):
                    self.list("M/B\n" if present else None)
                    self.tree.write(self.tree.path("conformance", "Target_Areas.txt"), "M/A\n")
                    code, out = self.conform(*mode)
                    self.assertEqual(code, 2, out)
                    self.assertIn("%s cannot be told from Target_Areas.txt" % LIST, out)

    def test_a_conformance_directory_that_is_no_directory_is_the_judges_to_refuse_and_is_never_opened(self):
        path, kept = self.tree.path("conformance"), self.tree.path("kept")
        os.rename(path, kept)
        with open(os.path.join(kept, "TARGET_AREAS.txt"), "w") as f:
            f.write("M/B\n")
        for make, said in ((lambda: os.mkfifo(path), "has no conformance directory"), (lambda: os.symlink(kept, path), "conformance is a symbolic link"),
                           (lambda: open(path, "w").close(), "has no conformance directory"), (lambda: None, "has no conformance directory")):
            make()
            try:
                for mode in self.MODES[1:]:
                    with self.subTest(said=said, mode=mode):
                        code, out = self.conform(*mode)
                        self.assertEqual(code, 2, out)
                        self.assertIn(said, out)
                        self.assertNotIn("TARGET_AREAS", out)
                code, out = self.conform("--target-areas")
                self.assertEqual((code, out), (2, "conform: %s is missing; a list of no area is the file with its comments alone\n" % LIST))
            finally:
                if os.path.lexists(path):
                    os.remove(path)

    def test_an_area_without_a_public_probe_is_refused_by_every_mode(self):
        self.tree.probe("H/Only/h0", HOLDOUT)
        for area in ("M/C", "N/A", "m/a", "H/Only"):
            for mode in self.MODES:
                with self.subTest(area=area, mode=mode):
                    self.list("M/B\n%s\n" % area)
                    code, out = self.conform(*mode)
                    self.assertEqual((code, out), (2, "conform: %s lists %s, which has no public probe; a line names an area of conformance/probes "
                                                      "as it is spelled there\n" % (LIST, area)))

    def test_the_file_too_large_to_be_a_list_is_refused(self):
        with open(self.tree.path(*LIST.split("/")), "wb") as f:
            f.write(b"M/B\n")
            f.truncate(judge.MAX_FILE_BYTES + 1)
        code, out = self.conform("--target-areas")
        self.assertEqual(code, 2, out)
        self.assertIn("%s cannot be read: it is larger than" % LIST, out)

    def test_the_check_of_the_list_takes_no_other_mode(self):
        for others in (("--ratchet",), ("--gate",), ("--holdout",), ("--filter", "M/A"), ("--json",), ("--baseline",), ("--modules", "M"), ("--regressions",)):
            with self.subTest(others=others):
                done = subprocess.run([sys.executable, "-B", CONFORM, "--target-areas"] + list(others), text=True, capture_output=True)
                self.assertEqual(done.returncode, 2, done.stderr)
                self.assertIn("--target-areas checks the list of the tree and nothing else", done.stderr)


class NeverRemoved(Listed):
    """The list against the history the tree is based on, in a repository of the test's own."""

    def setUp(self):
        super().setUp()
        self.git("init", "-q", "-b", "main")
        self.commit(HEAD + "M/A\n", "list M/A")

    def held(self, area="M/A"):
        return self.git("log", "--all", "--format=%H", "-1", "--grep=list " + area).strip()[:12]

    def removed(self, area="M/A"):
        return "%s no longer lists %s, which it held in commit %s; %s" % (LIST, area, self.held(area), NEVER)

    def assertRemoved(self, area="M/A"):
        code, out = self.conform("--target-areas")
        self.assertEqual(code, 1, out)
        self.assertIn("conform: " + self.removed(area), out.splitlines())
        code, out = self.conform("--ratchet")
        self.assertEqual(code, 1, out)
        self.assertIn("conform: %s\n" % self.removed(area), out)
        self.assertIn("conform: ratchet violated", out)
        code, out = self.conform(*GATE)
        self.assertEqual(code, 1, out)
        self.assertIn("GATE %s\n" % self.removed(area), out)
        self.assertIn("conform: gate closed", out)
        code, document = self.conform("--json", *GATE)
        self.assertEqual((code, json.loads(document)["gate"]), (1, [self.removed(area)]))

    def assertHeld(self):
        code, out = self.conform("--target-areas")
        self.assertEqual(code, 0, out)
        self.assertNotIn("no history", out)
        for mode in (("--ratchet",), GATE):
            code, out = self.conform(*mode)
            self.assertEqual(code, 0, out)
            self.assertNotIn("no longer lists", out)

    def test_a_list_that_holds_every_line_of_its_history_passes_and_may_grow(self):
        self.assertHeld()
        self.commit(HEAD + "M/A\nM/B\n")
        self.assertHeld()
        self.list("# reordered\nM/B\n\nM/A\n")
        self.assertHeld()

    def test_a_line_taken_out_of_the_working_tree_is_a_problem_of_the_ratchet_and_closes_the_gate(self):
        self.list(HEAD)
        self.assertRemoved()

    def test_a_line_taken_out_by_a_commit_stays_missing_whatever_follows(self):
        self.commit(HEAD + "M/B\n", "replace")
        self.assertRemoved()
        self.commit(HEAD + "M/B\n# M/A\n", "comment it out")
        self.assertRemoved()
        self.commit(HEAD + "M/B\nM/A\n", "put it back")
        self.assertHeld()

    def test_the_file_taken_away_is_missing_and_is_no_list_of_no_area(self):
        holder = self.held()
        self.list(None)
        self.assertMissing(holder)
        self.commit(None, "remove the file")
        self.assertMissing(holder)
        # Put back without its line, it is a list again, which lacks the line.
        self.list(HEAD)
        self.assertRemoved()

    def test_a_line_that_only_a_branch_beside_main_held_is_no_line_of_the_list(self):
        # A shard holds the commits of a unit that listed its area, was sent back, and was reverted there.
        self.git("checkout", "-q", "-b", "shard-0")
        self.commit(HEAD + "M/A\nM/B\n", "list M/B in the shard")
        self.commit(HEAD + "M/A\n", "revert it")
        self.assertHeld()
        self.list(HEAD)
        self.assertRemoved()

    def test_a_line_that_main_gained_after_the_tree_was_based_on_it_is_not_missing_from_the_tree(self):
        self.git("checkout", "-q", "-b", "shard-0")
        self.git("checkout", "-q", "main")
        self.commit(HEAD + "M/A\nM/B\n", "list M/B on main")
        self.git("checkout", "-q", "shard-0")
        self.assertEqual(self.tree.read(*LIST.split("/")), HEAD + "M/A\n")
        # Behind main, and then beside it with a commit of its own: nothing was removed.
        self.assertHeld()
        self.tree.write(self.tree.path("other.txt"), "work of the shard\n")
        self.git("add", "--", "other.txt")
        self.git("commit", "-q", "-m", "work")
        self.assertHeld()
        # What main held when the tree was based on it is still held to.
        self.list(HEAD)
        self.assertRemoved()
        self.list(HEAD + "M/A\n")
        # Once main is merged in, its line is one of the tree's.
        self.git("merge", "-q", "--no-edit", "main")
        self.assertEqual(self.tree.read(*LIST.split("/")), HEAD + "M/A\nM/B\n")
        self.assertHeld()
        self.list(HEAD + "M/A\n")
        self.assertRemoved("M/B")

    def test_a_main_that_shares_no_commit_with_the_tree_leaves_the_history_of_head(self):
        self.git("checkout", "-q", "--orphan", "apart")
        self.commit(HEAD + "M/B\n", "list M/B apart")
        self.assertEqual(subprocess.run(["git", "-C", self.tree.root, "merge-base", "HEAD", "main"], env=apart(self.tree.root), capture_output=True).returncode, 1)
        self.assertHeld()
        self.list(HEAD + "M/A\n")
        self.assertRemoved("M/B")

    def test_without_a_branch_main_the_history_is_that_of_head(self):
        self.git("branch", "-m", "main", "trunk")
        self.assertHeld()
        self.commit(HEAD, "remove")
        self.assertRemoved()

    def test_a_tree_inside_a_work_tree_of_something_else_has_no_history(self):
        inner = self.tree.path("inner")
        os.makedirs(os.path.join(inner, "conformance", "probes"))
        os.makedirs(os.path.join(inner, "conformance", HOLDOUT))
        with open(os.path.join(inner, *LIST.split("/")), "w") as f:
            f.write(HEAD)
        done = subprocess.run([sys.executable, "-B", CONFORM, "--root", inner, "--target-areas"], env=apart(self.tree.root), text=True, capture_output=True)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("the tree is not the top of a git work tree with a commit", done.stdout)


class TheFileIsNeverRemoved(Listed):
    """A list that never held a line, in a repository of the test's own."""

    def setUp(self):
        super().setUp()
        self.git("init", "-q", "-b", "main")
        self.commit(HEAD, "the list of no area")
        self.holder = self.git("rev-parse", "HEAD").strip()[:12]

    def test_the_list_of_no_area_taken_away_is_missing_in_every_mode(self):
        for mode in (("--target-areas",),) + JUDGING:
            self.assertEqual(self.conform(*mode)[0], 0, mode)
        self.list(None)
        self.assertMissing(self.holder)
        self.commit(None, "remove the file")
        self.assertMissing(self.holder)
        self.git("checkout", "-q", "-b", "shard-0")
        self.assertMissing(self.holder)

    def test_a_tree_based_on_a_main_that_had_no_list_yet_is_without_one(self):
        self.git("checkout", "-q", "--orphan", "apart")
        self.git("rm", "-q", "--cached", "--", LIST)
        self.list(None)
        self.git("commit", "-q", "--allow-empty", "-m", "a tree of its own")
        self.assertEqual(self.conform("--target-areas"), (2, MISSING))
        for mode in JUDGING:
            code, out = self.conform(*mode)
            self.assertEqual(code, 0, out)


class GitFails(Listed):
    """A tree that is the top of a work tree (it holds an entry .git) and whose history git does
    not give: never a list that passed (RULEBOOK R54)."""

    HELD_TO = (("--target-areas",), ("--ratchet",), GATE)

    def setUp(self):
        super().setUp()
        self.list(HEAD + "M/A\n")
        self.empty = self.tree.path("no-commands")
        os.mkdir(self.empty)

    def assertUnreadable(self, said, modes=None, **environment):
        for mode in modes or self.HELD_TO:
            with self.subTest(mode=mode):
                code, out = self.conform(*mode, **environment)
                self.assertEqual(code, 2, out)
                self.assertTrue(out.startswith("conform: " + said), out)
                self.assertIn(UNREADABLE, out)
                self.assertEqual(out.count("\n"), 1, out)
                self.assertNotIn("ratchet ok", out)
                self.assertNotIn("gate open", out)

    def test_a_work_tree_that_git_fails_on_is_no_list_that_passed(self):
        self.tree.write(self.tree.path(".git"), "gitdir: %s\n" % self.tree.path("nowhere"))
        self.assertUnreadable("git rev-parse exited with status 128 (")
        # A run that holds the list to no history asks git nothing about it.
        self.assertEqual(self.conform("--no-write")[0], 0)
        # Without the file, every run asks whether the history holds it.
        self.list(None)
        self.assertEqual(self.conform("--target-areas"), (2, MISSING))
        self.assertUnreadable("git rev-parse exited with status 128 (", JUDGING)

    def test_a_repository_git_can_no_longer_read_is_no_list_that_passed(self):
        self.git("init", "-q", "-b", "main")
        self.commit(HEAD + "M/A\n", "list M/A")
        self.assertEqual(self.conform("--ratchet")[0], 0)
        shutil.rmtree(self.tree.path(".git", "objects"))
        os.mkdir(self.tree.path(".git", "objects"))
        for mode in self.HELD_TO:
            with self.subTest(mode=mode):
                code, out = self.conform(*mode)
                self.assertEqual(code, 2, out)
                self.assertIn(UNREADABLE, out)

    def test_a_work_tree_without_git_to_read_it_is_no_list_that_passed(self):
        os.mkdir(self.tree.path(".git"))
        self.assertUnreadable("the tree holds an entry .git and there is no git to read it", PATH=self.empty)

    def test_a_tree_that_is_no_work_tree_needs_no_git(self):
        code, out = self.conform("--target-areas", PATH=self.empty)
        self.assertEqual(code, 0, out)
        self.assertIn("the tree is not the top of a git work tree with a commit", out)
        for mode in (("--ratchet",), GATE):
            self.assertEqual(self.conform(*mode, PATH=self.empty)[0], 0, mode)

    def test_an_entry_git_that_git_does_not_take_for_a_work_tree_is_no_list_that_passed(self):
        # The tree lies in a work tree of something else and holds an entry .git of its own.
        outer = self.tree.path("outer")
        inner = os.path.join(outer, "inner")
        os.makedirs(os.path.join(inner, "conformance", "probes"))
        os.makedirs(os.path.join(inner, "conformance", HOLDOUT))
        os.mkdir(os.path.join(inner, ".git"))
        with open(os.path.join(inner, *LIST.split("/")), "w") as f:
            f.write(HEAD)
        subprocess.run(["git", "-C", outer, "init", "-q", "-b", "main"], env=apart(self.tree.root), check=True)
        subprocess.run(["git", "-C", outer, "commit", "-q", "--allow-empty", "-m", "outer"], env=apart(self.tree.root), check=True)
        for mode in (("--target-areas",), ("--ratchet",)):
            done = subprocess.run([sys.executable, "-B", CONFORM, "--root", inner] + list(mode), env=apart(self.tree.root), text=True, capture_output=True)
            self.assertEqual((done.returncode, done.stdout), (2, ""), done.stderr)
            self.assertEqual(done.stderr, "conform: the tree holds an entry .git and git takes it for a part of the work tree above it, %s\n" % UNREADABLE)

    def test_a_work_tree_without_a_commit_has_no_history(self):
        self.git("init", "-q", "-b", "main")
        code, out = self.conform("--target-areas")
        self.assertEqual(code, 0, out)
        self.assertIn("the tree is not the top of a git work tree with a commit", out)


class MakeCheck(unittest.TestCase):
    """`make check` runs the check of the list, whatever the change reaches (the head of conformance/TARGET_AREAS.txt)."""

    COMMAND = "tools/conform --target-areas"

    def make(self, *arguments):
        environment = {name: value for name, value in os.environ.items() if name not in ("MAKEFLAGS", "MFLAGS", "MAKELEVEL", "NASHI_CHECK_FULL", "FULL")}
        done = subprocess.run(["make", "-n", "--no-print-directory", "-C", REPO] + list(arguments), env=environment, stdin=subprocess.DEVNULL,
                              text=True, capture_output=True, timeout=120)
        self.assertEqual(done.returncode, 0, done.stderr)
        return done.stdout.splitlines()

    def test_the_recipe_of_the_lint_runs_it_and_no_scope_leaves_it_out(self):
        with open(os.path.join(REPO, "Makefile"), encoding="utf-8") as f:
            text = f.read()
        recipe = text[text.index("\nlint:\n"):text.index("\n\n", text.index("\nlint:\n"))].split("\n")
        # The command alone: no `reached` or `apart` before it turns it into a line that only names it.
        self.assertEqual([line for line in recipe if "--target-areas" in line], ["\t" + self.COMMAND])
        self.assertIn("check: scope lint test", text.split("\n"))
        for arguments in (("lint",), ("check", "FULL=1"), ("check",)):
            with self.subTest(arguments=arguments):
                self.assertEqual(self.make(*arguments).count(self.COMMAND), 1)

    def test_the_head_of_the_list_says_so(self):
        with open(os.path.join(REPO, *LIST.split("/")), encoding="utf-8") as f:
            head = " ".join(line.lstrip("# ") for line in f.read().split("\n"))
        self.assertIn("(`tools/conform --target-areas`, run by `make check`)", head)


class TheListOfTheRepository(unittest.TestCase):
    """The check of `--target-areas` on the list of the repository itself, which the tests of the comparator make too."""

    def test_it_is_there_in_its_format_names_areas_that_have_probes_and_holds_every_line_of_its_history(self):
        made = command()
        listed = made.read_target_areas(REPO, required=True)
        made.check_listed(REPO, listed)
        self.assertEqual(made.removed_lines(made.lines_of_history(REPO), listed), [])

    def test_a_tree_without_the_file_fails_the_call_and_the_command_alike(self):
        made = command()
        tree = stand.Tree(self)
        with self.assertRaises(judge.ConformError) as caught:
            made.read_target_areas(tree.root, required=True)
        self.assertEqual("conform: %s\n" % caught.exception, MISSING)
        done = subprocess.run([sys.executable, "-B", CONFORM, "--root", tree.root, "--target-areas"], env=apart(tree.root), text=True, capture_output=True)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (2, "", MISSING))


class Baseline(Listed):
    """--baseline (PROMPT_AMENDMENTS item 24) is refused for a listed area (item 31 (b))."""

    BASELINE = ("--gate", "--holdout", "--baseline", "--filter")

    def setUp(self):
        super().setUp()
        self.tree.write(self.tree.path("Package.swift"), "// swift-tools-version:6.0\nimport PackageDescription\n\nlet package = Package(\n"
                                                         "    name: \"Fixture\",\n    targets: [\n        .target(name: \"NashiRuntime\"),\n    ]\n)\n")

    def test_the_baseline_gate_of_an_area_closes_to_it_once_it_is_listed_and_the_ordinary_gate_judges_it(self):
        self.tree.probe("M/B/p1", actual=2)
        self.tree.probe("M/B/h1", HOLDOUT, actual=2)
        code, out = self.conform(*self.BASELINE, "M/B")
        self.assertEqual(code, 0, out)
        self.assertIn("conform: baseline gate open", out)
        self.list(HEAD + "M/B\n")
        for area in ("M/B", "M/B/"):
            with self.subTest(area=area):
                code, out = self.conform(*self.BASELINE, area)
                self.assertEqual((code, out), (2, "conform: --baseline is refused: %s lists M/B, whose probes are built for the Nashi target, so it is "
                                                  "judged by the gate without --baseline (PROMPT_AMENDMENTS item 31)\n" % LIST))
        # FAIL is FAIL for a listed area: the ordinary gate does not let it through.
        code, out = self.conform("--gate", "--holdout", "--filter", "M/B")
        self.assertEqual(code, 1, out)
        self.assertIn("GATE M/B: 1 public and 1 holdout probes do not pass", out)
        self.assertNotIn("Nashi target", out)
        # An area that is not listed is a baseline area as before.
        code, out = self.conform(*self.BASELINE, "M/A")
        self.assertEqual(code, 0, out)
        self.assertIn("conform: baseline gate open", out)

    def test_a_listed_area_is_refused_before_the_package_is_read(self):
        os.remove(self.tree.path("Package.swift"))
        self.list("M/B\n")
        code, out = self.conform(*self.BASELINE, "M/B")
        self.assertEqual(code, 2, out)
        self.assertIn("--baseline is refused: %s lists M/B" % LIST, out)
        code, out = self.conform(*self.BASELINE, "M/A")
        self.assertEqual(code, 2, out)
        self.assertIn("there is no Package.swift", out)


STAGE = ("conformance", "ProbeKit", "Linux", "Stage")
TARGET_STAGE = (".build", "nashi-target", "stage")
TARGET_HOST = (".build", "nashi-target", "probes", "bin", "ProbeHost")
TABLE = ("conformance", stand.HELD, "RegisteredProbes.swift")


def swapped(text, *pairs):
    """`text` with each old string, which must be there, replaced by its new one."""
    for old, new in pairs:
        if old not in text:
            raise AssertionError("the stand-in of test_runner.py no longer holds %r" % old)
        text = text.replace(old, new)
    return text


# The gateway as the toolchain's runner calls it: it also notes whether a stage for the target is there while it builds.
TOOLCHAIN_GATEWAY = swapped(stand.GATEWAY, ("root = os.getcwd()\n", "root = os.getcwd()\nwith open(os.path.join(root, 'gateway.other'), 'a') as f:\n"
                                            "    f.write('%s\\n' % json.dumps(os.path.lexists(os.path.join(root, " + ", ".join(repr(part) for part in TARGET_STAGE + TABLE) + "))))\n"))
# The gateway as the target's runner calls it: the fourth step of a build, which compiles the stage for the target into its own host.
TARGET_GATEWAY = swapped(stand.GATEWAY, ('stage = os.path.join(root, "conformance", "ProbeKit", "Linux", "Stage")', "stage = os.path.join(root, %s)" % ", ".join(repr(part) for part in TARGET_STAGE)),
                         ('host = os.path.join(root, ".build", "debug", "ProbeHost")', "host = os.path.join(root, %s)" % ", ".join(repr(part) for part in TARGET_HOST)),
                         ('"gateway.calls"', '"target.calls"'), ('"gateway.mode"', '"target.mode"'), ('"host.py"', '"target-host.py"'),
                         ("root = os.getcwd()\n", "root = os.getcwd()\nwith open(os.path.join(root, 'target.other'), 'a') as f:\n"
                                                  "    f.write('%s\\n' % json.dumps(os.path.lexists(os.path.join(root, " + ", ".join(repr(part) for part in STAGE + TABLE) + "))))\n"))
# The host built for the target: its launches are its own, and what an `ok` probe records there tells it from the other host.
TARGET_VALUE = 7
TARGET_HOST_SOURCE = swapped(stand.HOST, ('"host.launches"', '"target.launches"'), ('"host.mode"', '"target.mode-of-host"'),
                             ('"ok": [{"key": "k", "kind": "value", "value": 1}]', '"ok": [{"key": "k", "kind": "value", "value": %d}]' % TARGET_VALUE))
SELF = sorted("probe_ProbeKitSelfTest_Host_%s.swift" % name for name in runner.SELF_PROBES)


def command():
    """tools/conform as a module of its own for one test."""
    loader = importlib.machinery.SourceFileLoader("conform_for_target_areas", CONFORM)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("conform_for_target_areas", loader))
    loader.exec_module(module)
    return module


class Runs(unittest.TestCase):
    """A tree with two areas of the toolchain's build (Mod/Area, Tgt/Other) and one listed area
    (Tgt/Area), each with public and holdout probes."""

    LISTED = frozenset({"Tgt/Area"})

    def setUp(self):
        self.tree = stand.Tree(self)
        self.tree.write("gateway", TOOLCHAIN_GATEWAY)
        self.tree.write("target-gateway", TARGET_GATEWAY)
        os.chmod(self.tree.path("target-gateway"), 0o755)
        self.tree.write("target-host.py", TARGET_HOST_SOURCE)
        self.tree.write("conformance/ProbeKit/Linux/Stage/Stage.swift", "// SPDX-License-Identifier: Apache-2.0\n// the stage\n")
        self.tree.write(LIST, HEAD + "".join(area + "\n" for area in sorted(self.LISTED)))
        for area in ("Mod/Area", "Tgt/Other", "Tgt/Area"):
            self.tree.probe(area + "/one")
            self.tree.probe(area + "/two")
            self.tree.probe(area + "/kept", held=True)
        self.command = command()

    def runners(self):
        made = []
        for on_target in (False, True):
            one = self.command.AreaRunner(self.tree.root, self.LISTED, on_target, gateway=[self.tree.path("target-gateway" if on_target else "gateway")],
                                          registry=self.tree.runner.registry, limiter=[])
            one.launch_allowance = 2.0
            made.append(one)
        return tuple(made)

    def run_areas(self, prefix=None, kinds=(runner.PUBLIC, runner.HOLDOUT), **options):
        session = self.command.run_areas(self.runners(), self.LISTED, prefix, dict(kinds=kinds, timeout=runner.DEFAULT_TIMEOUT, **options))
        session.close()
        return session

    def lines(self, name):
        if not os.path.exists(self.tree.path(name)):
            return []
        with open(self.tree.path(name)) as f:
            return [json.loads(line) for line in f]

    def staged(self, name):
        """What each call of a gateway found staged: the probes by name, and whether the runner's own probes were all there."""
        calls = []
        for call in self.lines(name):
            files = sorted(os.path.basename(path) for path in call if path.endswith(".swift"))
            own = sorted(path for path in files if "ProbeKitSelfTest" in path)
            calls.append((sorted(path[len("probe_"):-len(".swift")] for path in files if path.startswith("probe_") and path not in own) +
                          ["<%d held>" % sum(1 for path in files if path.startswith(("held_", "again_")))], own))
        return calls

    def launched(self, name):
        return sorted(line.split(" ")[1] for launch in self.lines(name) for line in launch["plan"] if line.startswith("probe ") and "ProbeKitSelfTest" not in line)

    def value(self, identifier, held=False):
        return self.tree.document(identifier, held)["records"][0]["value"]

    def test_the_probes_of_each_area_are_staged_built_and_run_in_the_build_of_that_area_alone(self):
        session = self.run_areas()
        self.assertEqual(session.results, self.tree.path(".build", "conform", "conformance", stand.HELD, "results"))
        self.assertEqual(self.staged("gateway.calls"), [(["Mod_Area_one", "Mod_Area_two", "Tgt_Other_one", "Tgt_Other_two", "<2 held>"], SELF)])
        target_own = [name for name in SELF if "run_loop" not in name]
        self.assertEqual(self.staged("target.calls"), [(["Tgt_Area_one", "Tgt_Area_two", "<1 held>"], target_own)])
        self.assertEqual(self.launched("host.launches"), ["Mod/Area/kept", "Mod/Area/one", "Mod/Area/two", "Tgt/Other/kept", "Tgt/Other/one", "Tgt/Other/two"])
        self.assertEqual(self.launched("target.launches"), ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"])
        # Each result is the one its own host wrote, in the one directory that is judged.
        for area, value in (("Mod/Area", 1), ("Tgt/Other", 1), ("Tgt/Area", TARGET_VALUE)):
            self.assertEqual((self.value(area + "/one"), self.value(area + "/two"), self.value(area + "/kept", held=True)), (value, value, value), area)
            self.assertEqual(json.loads(self.tree.result(area + "/one", public=True))["records"][0]["value"], value)
        # While either build was made the stage of the other held nothing, and both are taken away afterwards.
        self.assertEqual((self.lines("gateway.other"), self.lines("target.other")), ([False], [False]))
        self.assertEqual(sorted(os.listdir(self.tree.path(*STAGE))), ["Stage.swift"])
        self.assertEqual(sorted(os.listdir(self.tree.path(*TARGET_STAGE))), ["Stage.swift"])
        with open(self.tree.path(*TARGET_STAGE, "Stage.swift")) as f:
            self.assertEqual(f.read(), "// SPDX-License-Identifier: Apache-2.0\n// the stage\n")

    def test_a_listed_probe_is_judged_by_what_the_host_of_the_target_recorded(self):
        for area in ("Mod/Area", "Tgt/Area"):
            self.tree.golden(area + "/one")
            self.tree.golden(area + "/kept", held=True)
        self.run_areas()
        judged = self.tree.judged(held=True)
        # The golden says 1, which the host of the toolchain's build records and the host of the target does not.
        self.assertEqual([(name, judged[name][0]) for name in ("Mod/Area/one", "Mod/Area/kept", "Tgt/Area/one", "Tgt/Area/kept")],
                         [("Mod/Area/one", judge.PASS), ("Mod/Area/kept", judge.PASS), ("Tgt/Area/one", judge.FAIL), ("Tgt/Area/kept", judge.FAIL)])

    def test_a_listed_probe_that_does_not_compile_for_the_target_is_fail_and_none_is_skipped(self):
        self.tree.probe("Tgt/Area/broken", extra="// DOES_NOT_COMPILE")
        self.tree.probe("Tgt/Area/held_broken", held=True, extra="// DOES_NOT_COMPILE")
        for name in ("one", "broken"):
            self.tree.golden("Tgt/Area/" + name)
        self.tree.golden("Tgt/Area/held_broken", held=True)
        session = self.run_areas()
        self.assertEqual(session.left_out, {"Tgt/Area/broken", "Tgt/Area/held_broken"})
        document = self.tree.document("Tgt/Area/broken")
        self.assertEqual((document["status"], document["detail"]), ("build_error", "conformance/probes/Tgt/Area/broken.swift:2:5: error: cannot find 'missingAPI' in scope"))
        self.assertEqual(self.tree.document("Tgt/Area/held_broken", held=True)["status"], "build_error")
        judged = self.tree.judged(held=True)
        self.assertEqual((judged["Tgt/Area/broken"][0], judged["Tgt/Area/held_broken"][0]), (judge.FAIL, judge.FAIL))
        self.assertEqual(sorted(name for name in judged if name.startswith("Tgt/Area/")),
                         ["Tgt/Area/broken", "Tgt/Area/held_broken", "Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"])
        # The others of the area were built without it and ran; the toolchain's build never held it.
        self.assertEqual([call[0] for call in self.staged("target.calls")],
                         [["Tgt_Area_broken", "Tgt_Area_one", "Tgt_Area_two", "<2 held>"], ["Tgt_Area_one", "Tgt_Area_two", "<1 held>"]])
        self.assertEqual(self.launched("target.launches"), ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"])
        self.assertEqual(len(self.lines("gateway.calls")), 1)
        self.assertNotIn("broken", json.dumps(self.lines("gateway.calls")))

    def test_a_probe_that_does_not_compile_with_the_toolchain_keeps_no_listed_probe_from_the_target(self):
        self.tree.probe("Mod/Area/broken", extra="// DOES_NOT_COMPILE")
        session = self.run_areas()
        self.assertEqual(session.left_out, {"Mod/Area/broken"})
        self.assertEqual(self.tree.document("Mod/Area/broken")["status"], "build_error")
        self.assertEqual((len(self.lines("target.calls")), self.value("Tgt/Area/one")), (1, TARGET_VALUE))

    def test_a_build_for_the_target_that_fails_outside_the_probes_ends_the_run_with_no_verdict(self):
        self.tree.mode("target", "stray")
        with self.assertRaises(runner.Stop) as caught:
            self.run_areas()
        self.assertEqual(caught.exception.status, runner.FAILED)
        self.assertIn("the build fails outside the probes, so no probe can be run", caught.exception.message)
        # No result of a listed probe is left for a judge to read, and the locks are given back.
        self.assertFalse(os.path.exists(self.tree.path(".build", "conform", "conformance", stand.HELD, "results", "Tgt", "Area")))
        self.assertEqual(sorted(os.listdir(self.tree.path(*TARGET_STAGE))), ["Stage.swift"])
        self.tree.mode("target", "")
        self.run_areas()
        self.assertEqual(self.value("Tgt/Area/one"), TARGET_VALUE)

    def test_a_result_of_the_other_build_does_not_outlive_the_run_of_a_listed_area(self):
        # The area was run on the toolchain's build before it was listed.
        made = self.tree.new_runner()
        made.run(kinds=(runner.PUBLIC, runner.HOLDOUT)).close()
        self.assertEqual((self.value("Tgt/Area/one"), self.value("Tgt/Area/kept", held=True)), (1, 1))
        self.run_areas()
        self.assertEqual((self.value("Tgt/Area/one"), self.value("Tgt/Area/kept", held=True)), (TARGET_VALUE, TARGET_VALUE))

    def test_under_a_filter_only_the_build_that_has_a_probe_under_it_is_made(self):
        cases = (("Tgt/Area", 0, 1, [], ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"]),
                 ("Tgt/Area/one", 0, 1, [], ["Tgt/Area/one"]),
                 ("Tgt/Other", 1, 0, ["Tgt/Other/kept", "Tgt/Other/one", "Tgt/Other/two"], []),
                 ("Mod", 1, 0, ["Mod/Area/kept", "Mod/Area/one", "Mod/Area/two"], []),
                 ("Tgt", 1, 1, ["Tgt/Other/kept", "Tgt/Other/one", "Tgt/Other/two"], ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"]))
        for prefix, toolchain, target, ran, ran_on_target in cases:
            with self.subTest(prefix=prefix):
                for name in ("gateway.calls", "target.calls", "host.launches", "target.launches"):
                    if os.path.exists(self.tree.path(name)):
                        os.remove(self.tree.path(name))
                self.run_areas(prefix)
                self.assertEqual((len(self.lines("gateway.calls")), len(self.lines("target.calls"))), (toolchain, target))
                self.assertEqual((self.launched("host.launches"), self.launched("target.launches")), (ran, ran_on_target))

    def test_which_builds_a_filter_reaches(self):
        listed = frozenset({"Tgt/Area", "Else/Where"})
        for prefix, wanted in ((None, (True, True)), ("Tgt", (True, True)), ("Tgt/Area", (False, True)), ("Tgt/Area/one", (False, True)),
                               ("Tgt/Other", (True, False)), ("Tgt/Areas", (True, False)), ("Mod", (True, False)), ("Tg", (True, False)),
                               ("Else", (True, True)), ("Else/Where/x", (False, True))):
            with self.subTest(prefix=prefix):
                self.assertEqual(self.command.builds_under(listed, prefix), wanted)

    def test_the_lock_of_the_toolchains_runner_is_held_while_the_target_alone_is_built_and_until_the_session_is_closed(self):
        lock = self.tree.path(".build", "conform", "runner.lock")

        def free():
            handle = os.open(lock, os.O_RDWR)
            try:
                fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                return False
            finally:
                os.close(handle)
            return True

        session = self.command.run_areas(self.runners(), self.LISTED, "Tgt/Area", dict(kinds=(runner.PUBLIC,), timeout=runner.DEFAULT_TIMEOUT))
        try:
            self.assertEqual((len(self.lines("gateway.calls")), len(self.lines("target.calls"))), (0, 1))
            self.assertFalse(free())
        finally:
            session.close()
        self.assertTrue(free())
        session = self.command.run_areas(self.runners(), self.LISTED, None, dict(kinds=(runner.PUBLIC,), timeout=runner.DEFAULT_TIMEOUT))
        self.assertFalse(free())
        session.close()
        self.assertTrue(free())
        # A run that stops gives it back too.
        self.tree.mode("target", "stray")
        with self.assertRaises(runner.Stop):
            self.command.run_areas(self.runners(), self.LISTED, "Tgt/Area", dict(kinds=(runner.PUBLIC,), timeout=runner.DEFAULT_TIMEOUT))
        self.assertTrue(free())

    def test_a_stage_that_an_ended_run_left_is_not_built_with_the_other_build(self):
        for stage in (STAGE, TARGET_STAGE):
            self.tree.write("/".join(stage + TABLE), "// left by a run that was ended\n")
            self.tree.write("/".join(stage + ("probes", "probe_Left_Over_one.swift")), "does not compile\n")
        self.run_areas()
        self.assertEqual((self.lines("gateway.other"), self.lines("target.other")), ([False], [False]))
        self.assertNotIn("Left_Over", json.dumps(self.lines("gateway.calls") + self.lines("target.calls")))
        # The same when the target alone is built.
        self.tree.write("/".join(STAGE + TABLE), "// left by a run that was ended\n")
        self.run_areas("Tgt/Area")
        self.assertEqual(self.lines("target.other"), [False, False])

    def test_with_modules_each_build_runs_the_probes_of_the_modules_named(self):
        self.run_areas(modules={"Tgt"})
        self.assertEqual(self.launched("host.launches"), ["Tgt/Other/kept", "Tgt/Other/one", "Tgt/Other/two"])
        self.assertEqual(self.launched("target.launches"), ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"])
        self.assertEqual(self.staged("gateway.calls")[0][0], ["Mod_Area_one", "Mod_Area_two", "Tgt_Other_one", "Tgt_Other_two", "<2 held>"])

    def main(self, *arguments, listed=True, plain=None):
        """tools/conform itself on the tree, its runners given the stand-ins (`plain` in place of the runner of a tree that
        lists no area); returns the exit status, what it printed, and the runners of areas it made."""
        real = self.command.AreaRunner
        made = []

        def stood_in(root, areas, on_target):
            one = real(root, areas, on_target, gateway=[self.tree.path("target-gateway" if on_target else "gateway")], registry=self.tree.runner.registry, limiter=[])
            one.launch_allowance = 2.0
            made.append((areas, on_target))
            return one

        def one_runner(root):
            one = runner_of_all(root, gateway=[self.tree.path("gateway")], registry=self.tree.runner.registry, limiter=[])
            one.launch_allowance = 2.0
            return one

        runner_of_all = runner.Runner
        if not listed:
            self.tree.write(LIST, HEAD)
        environment = dict(apart(self.tree.root), **{runner.SELFTEST: "1"})
        output = io.StringIO()
        with unittest.mock.patch.object(self.command, "AreaRunner", stood_in), unittest.mock.patch.object(self.command, "HERE", self.tree.path("tools")), \
                unittest.mock.patch.object(self.command.runner, "Runner", one_runner if plain is None else plain), \
                unittest.mock.patch.object(sys, "argv", ["conform"] + list(arguments)), unittest.mock.patch.dict(os.environ, environment, clear=True), \
                contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            status = self.command.main()
        return status, output.getvalue(), made

    def test_the_gate_of_a_listed_area_judges_it_on_the_target(self):
        for area in ("Mod/Area", "Tgt/Other"):
            for name, held in (("one", False), ("two", False), ("kept", True)):
                self.tree.golden("%s/%s" % (area, name), held)
        # The goldens of the listed area say what the host of the target records, and no other host does.
        for name, held in (("one", False), ("two", False), ("kept", True)):
            self.tree.golden("Tgt/Area/" + name, held)
            path = self.tree.path("conformance", "goldens", *((("_" + stand.HELD,) if held else ()) + ("Tgt", "Area", name + ".json")))
            with open(path) as f:
                golden = json.load(f)
            golden["records"][0]["value"] = TARGET_VALUE
            with open(path, "w") as f:
                json.dump(golden, f)
        status, out, made = self.main("--gate", "--" + stand.HELD, "--filter", "Tgt/Area")
        self.assertEqual(status, 0, out)
        self.assertEqual(made, [(self.LISTED, False), (self.LISTED, True)])
        self.assertIn("Tgt/Area: public 2/2 PASS; holdout 1/1 PASS\n", out)
        self.assertIn(JUDGED + "Tgt/Area\n", out)
        self.assertIn("conform: gate open\n", out)
        self.assertEqual(self.launched("target.launches"), ["Tgt/Area/kept", "Tgt/Area/one", "Tgt/Area/two"])
        # The gate of another area runs the listed probes on the target for its ratchet and names no target area.
        status, out, _ = self.main("--gate", "--" + stand.HELD, "--filter", "Mod/Area")
        self.assertEqual(status, 0, out)
        self.assertNotIn(JUDGED, out)
        # The same probes on the other build do not pass: the gate of the area closes when the list is empty.
        status, out, made = self.main("--gate", "--" + stand.HELD, "--filter", "Tgt/Area", listed=False)
        self.assertEqual((status, made), (1, []), out)
        self.assertIn("GATE Tgt/Area: 2 public and 1 holdout probes do not pass", out)

    def test_a_plain_run_under_a_listed_area_builds_the_target_alone_and_one_elsewhere_the_toolchain_alone(self):
        status, out, made = self.main("--filter", "Tgt/Area", "--no-write")
        self.assertEqual(made, [(self.LISTED, False), (self.LISTED, True)])
        self.assertEqual((len(self.lines("gateway.calls")), len(self.lines("target.calls"))), (0, 1))
        self.assertIn(JUDGED + "Tgt/Area\n", out)
        self.assertIn("NO_GOLDEN Tgt/Area/one\n", out)
        status, out, _ = self.main("--filter", "Mod/Area", "--no-write")
        self.assertEqual((len(self.lines("gateway.calls")), len(self.lines("target.calls"))), (1, 1))
        self.assertNotIn(JUDGED, out)

    def test_the_session_names_the_areas_whose_results_the_runner_of_the_target_wrote(self):
        both = (runner.PUBLIC, runner.HOLDOUT)
        for prefix, options, wrote in ((None, {}, {"Tgt/Area"}), ("Tgt", {}, {"Tgt/Area"}), ("Tgt/Area", {}, {"Tgt/Area"}), ("Tgt/Area/one", {}, {"Tgt/Area"}),
                                       ("Tgt/Area/kept", {"kinds": (runner.PUBLIC,)}, set()), ("Tgt/Area/none", {}, set()),
                                       ("Tgt/Other", {}, set()), ("Mod", {}, set()), (None, {"modules": {"Mod"}}, set()), (None, {"modules": {"Tgt"}}, {"Tgt/Area"}),
                                       (None, {"kinds": (runner.PUBLIC,)}, {"Tgt/Area"})):
            with self.subTest(prefix=prefix, options=options):
                session = self.run_areas(prefix, **dict({"kinds": both}, **options))
                self.assertEqual(session.target_areas, frozenset(wrote))
        # A run of the target that ended as none wrote nothing that a later reader may take for its own.
        runners = self.runners()
        session = self.command.run_areas(runners, self.LISTED, None, dict(kinds=both, timeout=runner.DEFAULT_TIMEOUT))
        session.close()
        self.assertEqual((runners[0].wrote, runners[1].wrote), (frozenset({"Mod/Area", "Tgt/Other"}), frozenset({"Tgt/Area"})))
        self.tree.mode("target", "stray")
        with self.assertRaises(runner.Stop):
            self.command.run_areas(runners, self.LISTED, None, dict(kinds=both, timeout=runner.DEFAULT_TIMEOUT))
        self.assertEqual(runners[1].wrote, frozenset())

    def marks(self):
        """area -> (the sets the file has counts of, the mark of the build or None)."""
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            document = json.load(f)
        return {"%s/%s" % (module, name): (sorted(set(area) - {"build"}), area.get("build"))
                for module, entry in document["modules"].items() for name, area in entry["areas"].items()}

    def test_a_run_that_writes_records_in_the_status_the_build_of_each_area_it_judged_in_full(self):
        sets = ["holdout", "public"]
        status, out, made = self.main("--" + stand.HELD)
        self.assertEqual((status, made), (1, [(self.LISTED, False), (self.LISTED, True)]), out)
        self.assertIn(JUDGED + "Tgt/Area\n", out)
        self.assertEqual(self.marks(), {"Mod/Area": (sets, None), "Tgt/Other": (sets, None), "Tgt/Area": (sets, "target")})
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            first = f.read()
        self.assertEqual(first.count('"build": "target"'), 1)
        # The same run again writes the same file, and the file is one every mode reads back.
        self.assertEqual(self.main("--" + stand.HELD)[0], 1)
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            self.assertEqual(f.read(), first)
        # A run of another area, or of one probe of the area, leaves the mark; so does one of the area on the target.
        for prefix in ("Mod/Area", "Tgt/Other", "Tgt/Area/one", "Tgt/Area", "Tgt"):
            with self.subTest(prefix=prefix):
                self.main("--filter", prefix)
                self.assertEqual(self.marks(), {"Mod/Area": (sets, None), "Tgt/Other": (sets, None), "Tgt/Area": (sets, "target")})

    def test_a_run_of_the_modules_named_records_the_build_as_a_run_of_all_does(self):
        status, out, made = self.main("--record", "--" + stand.HELD, "--modules", "Tgt")
        self.assertEqual(made, [(self.LISTED, False), (self.LISTED, True)], out)
        self.assertIn(JUDGED + "Tgt/Area\n", out)
        self.assertEqual(self.marks(), {"Tgt/Other": (["holdout", "public"], None), "Tgt/Area": (["holdout", "public"], "target")})
        status, out, _ = self.main("--record", "--" + stand.HELD, "--modules", "Mod")
        self.assertNotIn("Nashi target", out)
        self.assertEqual(self.marks(), {"Mod/Area": (["holdout", "public"], None), "Tgt/Other": (["holdout", "public"], None), "Tgt/Area": (["holdout", "public"], "target")})
        self.assertEqual(json.loads(self.main("--json", "--no-write", "--modules", "Tgt")[1])["target_areas"], ["Tgt/Area"])
        self.assertEqual(json.loads(self.main("--json", "--no-write", "--modules", "Mod")[1])["target_areas"], [])

    def test_an_area_judged_in_full_on_the_toolchains_build_loses_the_mark_and_the_counts_of_the_other_build(self):
        self.main("--" + stand.HELD)
        self.assertEqual(self.marks()["Tgt/Area"], (["holdout", "public"], "target"))
        # The tree as it was before the area was listed: the one runner runs it, without its holdout.
        status, out, made = self.main("--filter", "Tgt", listed=False)
        self.assertEqual(made, [], out)
        self.assertNotIn("Nashi target", out)
        self.assertEqual(self.marks(), {"Mod/Area": (["holdout", "public"], None), "Tgt/Other": (["holdout", "public"], None), "Tgt/Area": (["public"], None)})

    def test_a_run_of_results_from_elsewhere_runs_nothing_and_claims_and_records_no_build(self):
        self.main("--" + stand.HELD)
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            first = f.read()
        results = self.tree.path(".build", "conform", "conformance", stand.HELD, "results")
        for name in ("gateway.calls", "target.calls"):
            os.remove(self.tree.path(name))
        for arguments in (("--results", results), ("--results", results, "--" + stand.HELD, "--filter", "Tgt/Area"),
                          ("--results", results, "--gate", "--" + stand.HELD, "--filter", "Tgt/Area")):
            with self.subTest(arguments=arguments):
                status, out, made = self.main(*arguments)
                self.assertEqual(made, [], out)
                self.assertIn(status, (0, 1), out)
                self.assertNotIn("Nashi target", out)
                self.assertIn("Tgt/Area: public 0/2 PASS (2 NO_GOLDEN)", out)
        self.assertEqual(json.loads(self.main("--json", "--results", results)[1])["target_areas"], [])
        self.assertEqual((self.lines("gateway.calls"), self.lines("target.calls")), ([], []))
        with open(self.tree.path("conformance", "STATUS.json")) as f:
            self.assertEqual(f.read(), first)

    def test_the_tree_of_the_command_without_the_list_its_history_holds_is_refused_before_anything_is_built(self):
        def git(*arguments):
            subprocess.run(["git", "-C", self.tree.root] + list(arguments), env=apart(self.tree.root), check=True, capture_output=True)

        git("init", "-q", "-b", "main")
        git("add", "--", LIST)
        git("commit", "-q", "-m", "the list")
        os.remove(self.tree.path(*LIST.split("/")))
        for arguments in (("--no-write",), ("--filter", "Tgt/Area"), ("--gate", "--" + stand.HELD, "--filter", "Tgt/Area"), ("--verify-judges",)):
            with self.subTest(arguments=arguments):
                status, out, made = self.main(*arguments, plain=self.never)
                self.assertEqual((status, made), (2, []), out)
                self.assertTrue(out.startswith("conform: %s is missing, and commit " % LIST), out)
        self.assertEqual((self.lines("gateway.calls"), self.lines("target.calls")), ([], []))
        self.assertFalse(os.path.exists(self.tree.path("conformance", "STATUS.json")))

    def never(self, root):
        raise AssertionError("the one runner was made for a tree whose list is missing")

    def test_baseline_for_a_listed_area_is_refused_before_anything_is_built(self):
        status, out, made = self.main("--gate", "--" + stand.HELD, "--baseline", "--filter", "Tgt/Area")
        self.assertEqual((status, made), (2, []), out)
        self.assertIn("--baseline is refused: %s lists Tgt/Area" % LIST, out)
        self.assertEqual((self.lines("gateway.calls"), self.lines("target.calls")), ([], []))

    def test_with_no_area_listed_the_run_is_the_one_runners(self):
        calls = []

        class Stand:
            def __init__(self, root):
                calls.append(("root", root))

            def run(self, **options):
                calls.append(("run", sorted(options)))
                raise runner.Stop(runner.FAILED, "the stand-in ran")

        for text in (HEAD, None):
            with self.subTest(text=text):
                del calls[:]
                os.remove(self.tree.path(*LIST.split("/")))
                if text is not None:
                    self.tree.write(LIST, text)
                status, out, made = self.main("--filter", "Tgt/Area", "--no-write", plain=Stand)
                self.assertEqual((status, out, made), (3, "conform: the stand-in ran\n", []))
                self.assertEqual(calls, [("root", self.tree.root), ("run", ["kinds", "prefix", "timeout"])])


class TheRunnerOfTheTarget(unittest.TestCase):
    """Where the runner of the listed areas keeps its files, and what it shares with the other."""

    def test_it_stages_and_works_below_its_own_directories_and_writes_results_where_the_other_does(self):
        made = command()
        root = os.path.join(os.sep, "tree")
        toolchain, target = made.AreaRunner(root, {"M/A"}, False), made.AreaRunner(root, {"M/A"}, True)
        plain = runner.Runner(root)
        for name in ("host", "stage", "stage_parts", "work_parts", "sealed", "sealed_parts", "results", "public_results", "gateway"):
            self.assertEqual(getattr(toolchain, name), getattr(plain, name), name)
        self.assertEqual((target.results, target.public_results, target.gateway), (plain.results, plain.public_results, plain.gateway))
        self.assertEqual(target.stage, os.path.join(root, ".build", "nashi-target", "stage"))
        self.assertEqual(target.host, os.path.join(root, ".build", "nashi-target", "probes", "bin", "ProbeHost"))
        self.assertEqual(target.sealed, os.path.join(root, ".build", "conform", "target", "conformance", stand.HELD))
        self.assertEqual(target.work_parts, (".build", "conform", "target"))
        # Everything that may name a holdout probe lies below a path the hooks close (RULEBOOK R56).
        self.assertIn(os.path.join("conformance", stand.HELD), target.sealed)

    def test_the_stage_and_the_host_are_where_the_build_daemon_builds_them(self):
        made = command()
        daemon = {}
        with open(os.path.join(REPO, "harness", "build-daemon")) as f:
            source = f.read()
        for name in ("TARGET_OUT", "STAGE_DIR", "STAGE_TABLE", "PROBES_OUT"):
            line = [line for line in source.splitlines() if line.startswith(name + " = ")]
            self.assertEqual(len(line), 1, name)
            exec(line[0], {"os": os}, daemon)
        self.assertEqual(os.path.join(*made.TARGET_STAGE), os.path.join(daemon["TARGET_OUT"], daemon["STAGE_DIR"]))
        self.assertEqual(os.path.join(*made.TARGET_HOST), os.path.join(daemon["TARGET_OUT"], daemon["PROBES_OUT"], "bin", "ProbeHost"))
        # The table the runner writes into its stage is the file that tells the daemon a stage is there.
        self.assertEqual(daemon["STAGE_TABLE"], os.path.join(*TABLE))

    def test_the_self_probes_left_out_are_those_the_target_has_no_part_of_probekit_for(self):
        made = command()
        import target
        self.assertEqual(made.TARGET_WITHOUT, tuple(sorted(name for name, group in target.PROBE_SETS.items() if group not in target.TARGET_SETS)))
        self.assertTrue(set(made.TARGET_WITHOUT) <= set(runner.SELF_PROBES) - {"ok"})

    def test_a_session_of_one_build_is_not_taken_for_one_of_the_other(self):
        made = command()
        tree = stand.Tree(self)
        keys = [made.AreaRunner(tree.root, {"M/A"}, on_target, gateway=["none"]).session_key([], {}, (runner.PUBLIC,), 1.0, "UTC", []) for on_target in (False, True)]
        self.assertNotEqual(keys[0], keys[1])


class MergeQueue(unittest.TestCase):
    """harness/merge-request and the list, in the throwaway repository of test_merge_request.py with
    its stand-in for tools/conform (BaselineGateTest)."""

    git, write, commit, request = queue.MergeRequestTest.git, queue.MergeRequestTest.write, queue.MergeRequestTest.commit, queue.MergeRequestTest.request
    main_sha, on_main, checks_run = queue.MergeRequestTest.main_sha, queue.MergeRequestTest.on_main, queue.MergeRequestTest.checks_run
    assertMerged, assertSendback, assertLost = queue.MergeRequestTest.assertMerged, queue.MergeRequestTest.assertSendback, queue.MergeRequestTest.assertLost
    gates_run = queue.BaselineGateTest.gates_run
    RECORD, CONFORM = queue.BaselineGateTest.RECORD, queue.BaselineGateTest.CONFORM
    AREA = "Foundation/RunLoop"

    def setUp(self):
        queue.BaselineGateTest.setUp(self)

    def on_main_first(self, text):
        """Main holds the list with `text` before the unit is made."""
        self.write(self.root, LIST, text)
        self.git(self.root, "add", "--", LIST)
        self.git(self.root, "commit", "-q", "-m", "the list")
        self.git(self.shard, "merge", "-q", "--ff-only", "main")

    def assertNotJudged(self):
        self.assertEqual((self.checks_run(), self.gates_run()), (0, []))
        self.assertFalse(os.path.exists(self.push_log))

    def test_a_unit_that_lists_its_area_is_judged_by_the_ordinary_gate_of_that_area(self):
        self.on_main_first(HEAD)
        self.commit("U/a", {LIST: HEAD + self.AREA + "\n", "a.txt": "the implementation\n"})
        result = self.request("U/a", extra=["--area", self.AREA])
        self.assertMerged(result)
        self.assertEqual(self.gates_run(), ["--gate --holdout --filter " + self.AREA, self.RECORD])
        self.assertEqual((result["target_area"], result["baseline"], self.checks_run()), (self.AREA, False, 1))
        self.assertEqual(self.on_main(LIST), HEAD + self.AREA + "\n")

    def test_the_unit_that_creates_the_list_with_a_line_is_held_to_the_same(self):
        self.commit("U/a", {LIST: HEAD + self.AREA + "\n"})
        before = self.main_sha()
        self.assertLost(self.request("U/a"), before)
        self.assertNotJudged()
        self.assertMerged(self.request("U/a", extra=["--area", self.AREA]))

    def test_a_unit_that_lists_an_area_is_refused_for_any_other_request(self):
        self.on_main_first(HEAD)
        self.commit("U/a", {LIST: HEAD + self.AREA + "\n"})
        before = self.main_sha()
        for extra in ([], ["--area", self.AREA, "--baseline"], ["--area", "Foundation/Timer"], ["--area", "Foundation/Timer", "--baseline"],
                      ["--area", self.AREA + "/"], ["--area", "Foundation"]):
            with self.subTest(extra=extra):
                result = self.request("U/a", extra=extra)
                self.assertLost(result, before)
                self.assertEqual(result["reason"], "not judged (lost): the unit lists %s in %s, so it is judged by the ordinary gate of that area on the "
                                                   "Nashi target: ask again with --area %s and without --baseline (PROMPT_AMENDMENTS.md item 31)"
                                 % (self.AREA, LIST, self.AREA))
                self.assertNotJudged()
        self.assertEqual(self.on_main(LIST), HEAD)

    def test_a_unit_that_lists_more_than_one_area_is_sent_back(self):
        self.on_main_first(HEAD + "Foundation/NSObject\n")
        self.commit("U/a", {LIST: HEAD + "Foundation/NSObject\n%s\nFoundation/Timer\n" % self.AREA})
        before = self.main_sha()
        result = self.request("U/a", extra=["--area", self.AREA])
        self.assertSendback(result, before)
        self.assertIn("the unit adds 2 lines to %s (%s, Foundation/Timer)" % (LIST, self.AREA), result["reason"])
        self.assertNotJudged()

    def test_a_unit_that_removes_a_line_is_sent_back_whatever_it_asks_for(self):
        listed = HEAD + "Foundation/NSObject\n%s\n" % self.AREA
        changes = ({LIST: HEAD + self.AREA + "\n"}, {LIST: HEAD + "# Foundation/NSObject\n%s\n" % self.AREA}, {LIST: HEAD + "Foundation/NSObject \n%s\n" % self.AREA},
                   {LIST: HEAD + "Foundation/Timer\n%s\n" % self.AREA}, {LIST: ""}, None)
        for change in changes:
            for extra in ([], ["--area", "Foundation/NSObject"], ["--area", "Foundation/Timer"], ["--area", self.AREA, "--baseline"]):
                with self.subTest(change=change, extra=extra):
                    queue.BaselineGateTest.setUp(self)
                    self.on_main_first(listed)
                    if change is None:
                        self.commit("U/a", {}, removed=[LIST])
                    else:
                        self.commit("U/a", change)
                    before = self.main_sha()
                    result = self.request("U/a", extra=extra)
                    self.assertSendback(result, before)
                    self.assertTrue(result["reason"].startswith("the unit removes Foundation/NSObject"), result["reason"])
                    self.assertIn("a line of that list is never removed (PROMPT_AMENDMENTS.md item 31)", result["reason"])
                    self.assertNotJudged()
                    self.assertEqual(self.on_main(LIST), listed)

    def test_a_unit_that_leaves_the_lines_as_they_are_is_judged_as_before(self):
        self.on_main_first(HEAD + self.AREA + "\n")
        self.commit("U/a", {LIST: "# other comments\n\n%s\n" % self.AREA})
        result = self.request("U/a")
        self.assertMerged(result)
        self.assertIsNone(result["target_area"])
        self.commit("U/b", {"b.txt": "unit\n"})
        result = self.request("U/b", extra=["--area", "Foundation/IndexSet", "--baseline"])
        self.assertMerged(result)
        self.assertIsNone(result["target_area"])
        self.assertEqual(self.gates_run(), ["--gate --holdout --baseline --filter Foundation/IndexSet", self.RECORD])

    def test_a_repository_without_the_list_is_judged_as_before(self):
        self.commit("U/a", {"a.txt": "unit\n"})
        result = self.request("U/a", extra=["--area", "Foundation/IndexSet"])
        self.assertMerged(result)
        self.assertIsNone(result["target_area"])

    def test_the_merge_log_records_the_area_a_unit_listed(self):
        self.on_main_first(HEAD)
        self.commit("U/a", {LIST: HEAD + self.AREA + "\n"})
        self.request("U/a", extra=["--area", self.AREA])
        with open(os.path.join(self.root, "harness", "state", "merge-log.jsonl")) as f:
            entries = [json.loads(line) for line in f]
        self.assertEqual([(entry["item"], entry["status"], entry["target_area"]) for entry in entries], [("U/a", "merged", self.AREA)])


if __name__ == "__main__":
    unittest.main()
