#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of toolchain/rebase, run by `make check` through test_build.py.

Every test runs the tool as a command against a fixture `swift` repository made here (the
`--mirror` of the tool stands for github.com), with a pins file that pins one of its tags and a
`df` on PATH that answers from a file. The fixture has one release the series is made on and
three later ones: one that changed lines near those the series changes, one that changed the
same line, and one that holds the last patch already. Nothing here reaches the network, the real
checkout directory or the real series.
"""
import fcntl
import importlib.machinery
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(ROOT, "toolchain", "rebase")
REAL_GIT = shutil.which("git")
REAL_DF = shutil.which("df")
OLD, NEAR, SAME, HELD = ("swift-9.8.%d-RELEASE" % n for n in (6, 7, 8, 9))
PINNED_VERSION = "9.8.7"  # NEAR is the pinned release
GIB = 1 << 30
LINES = ["line %d\n" % n for n in range(1, 21)]
NAMES = ["0001-fixture-change-line-ten.patch", "0002-fixture-change-line-ten-again.patch",
         "0003-fixture-add-the-file-NEW.patch"]
FAKE_DF = r'''#!/bin/sh
if [ -f "$STANDIN_DIR/df" ]; then
  read -r size available < "$STANDIN_DIR/df"
  case "$size" in fail) echo "df: standin failure" >&2; exit 1 ;; esac
  echo "Filesystem 1-blocks Used Available Capacity Mounted on"
  echo "/dev/standin $size 0 $available 0% /"
  exit 0
fi
echo "df: no standin answer" >&2
exit 1
'''


def load_tool():
    loader = importlib.machinery.SourceFileLoader("nashi_toolchain_rebase", TOOL)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    sys.dont_write_bytecode = True
    loader.exec_module(module)
    return module


TOOL_MODULE = load_tool()


def real_git(*args, cwd=None, ok=True):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
    run = subprocess.run((REAL_GIT, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false",
                          "-c", "init.defaultBranch=main") + args, cwd=cwd, env=env, capture_output=True, text=True)
    if ok and run.returncode != 0:
        raise AssertionError("git %s failed: %s" % (" ".join(args), run.stderr))
    return run.stdout.strip() if ok else run


def write(path, content):
    with open(path, "w") as f:
        f.write(content)


def read(path):
    with open(path) as f:
        return f.read()


def lines(**changed):
    """The fixture file with the lines named `l<n>` replaced."""
    result = list(LINES)
    for key, value in changed.items():
        result[int(key[1:]) - 1] = value + "\n"
    return "".join(result)


class Case(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.base = tempfile.mkdtemp(prefix="nashi-rebase-test-")
        work = os.path.join(cls.base, "upstream")
        os.makedirs(os.path.join(work, "lib"))
        real_git("init", "-q", work)

        def commit(subject, tag=None, **files):
            for name, content in files.items():
                write(os.path.join(work, name.replace("__", "/")), content)
            real_git("add", "-A", cwd=work)
            real_git("commit", "-q", "-m", subject + "\n\nThe one purpose of this change.", cwd=work)
            if tag:
                real_git("tag", tag, cwd=work)

        commit("the release the series is made on", OLD, lib__a=lines(), README="swift\n")
        # The series: two changes of line 10, the second on top of the first, and a new file.
        commit("fixture: change line ten", lib__a=lines(l10="line ten"))
        commit("fixture: change line ten again", lib__a=lines(l10="line ten of the fork"))
        commit("fixture: add the file NEW", NEW="new\n")
        cls.patches = os.path.join(cls.base, "patches")
        real_git("format-patch", "-q", *TOOL_MODULE.EXPORT_OPTIONS, "-o", os.path.join(cls.patches, "swift"), OLD, cwd=work)
        # Upstream after the release: a change two lines from the fork's, inside the context of its patches.
        real_git("checkout", "-q", "--detach", OLD, cwd=work)
        commit("upstream changes line eight", NEAR, lib__a=lines(l8="line eight upstream"), README="swift, later\n")
        real_git("checkout", "-q", "--detach", OLD, cwd=work)
        commit("upstream changes line ten", SAME, lib__a=lines(l10="line ten upstream"))
        real_git("checkout", "-q", "--detach", OLD, cwd=work)
        commit("upstream adds the file NEW", HELD, NEW="new\n")
        cls.commits = {tag: real_git("rev-parse", tag + "^{commit}", cwd=work) for tag in (OLD, NEAR, SAME, HELD)}
        cls.mirror = os.path.join(cls.base, "mirror")
        os.makedirs(os.path.join(cls.mirror, "swiftlang"))
        real_git("clone", "-q", "--bare", work, os.path.join(cls.mirror, "swiftlang", "swift.git"))
        cls.bin = os.path.join(cls.base, "bin")
        os.mkdir(cls.bin)
        write(os.path.join(cls.bin, "df"), FAKE_DF)
        os.chmod(os.path.join(cls.bin, "df"), 0o755)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.base, ignore_errors=True)

    def setUp(self):
        self.assertEqual(sorted(os.listdir(os.path.join(self.patches, "swift"))), NAMES)
        self.dir = tempfile.mkdtemp(prefix="case-", dir=self.base)
        self.root = os.path.join(self.dir, "toolchain")
        self.home = os.path.join(self.root, "swift-rebase")
        self.work = os.path.join(self.home, "work")
        self.standin = os.path.join(self.dir, "standin")
        os.mkdir(self.standin)
        self.df(1000 * GIB, 500 * GIB)
        self.pins = self.write_pins(self.commits[NEAR])

    def df(self, size, available):
        write(os.path.join(self.standin, "df"), "%s %s\n" % (size, available))

    def write_pins(self, commit, name="pins"):
        directory = os.path.join(self.dir, name)
        os.mkdir(directory)
        write(os.path.join(directory, "SWIFT_VERSION"), PINNED_VERSION + "\n")
        entries = [{"name": "swift", "repository": "https://github.com/swiftlang/swift.git", "tag": NEAR, "commit": commit}]
        for number, (name, repository) in enumerate((("llvm-project", "llvm-project"), ("cmark", "swift-cmark"),
                                                     ("swift-syntax", "swift-syntax")), 1):
            entries.append({"name": name, "repository": "https://github.com/swiftlang/%s.git" % repository,
                            "tag": NEAR, "commit": "%040x" % number})
        path = os.path.join(directory, "PINS.json")
        write(path, json.dumps({"schema": 1, "swift_version": PINNED_VERSION,
                                "source": {"repository": "https://github.com/swiftlang/swift.git", "tag": NEAR,
                                           "file": "utils/update_checkout/update-checkout-config.json",
                                           "scheme": "release/" + PINNED_VERSION},
                                "repositories": entries}))
        return path

    def tool(self, *args, defaults=True, env=None):
        environment = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        environment.update(NASHI_TOOLCHAIN_DIR=self.root, STANDIN_DIR=self.standin,
                           PATH=self.bin + os.pathsep + environment["PATH"])
        environment.update(env or {})
        argv = [TOOL] + list(args)
        if defaults:
            argv += ["--patches", self.patches, "--pins", self.pins, "--mirror", self.mirror]
        run = subprocess.run(argv, env=environment, capture_output=True, text=True, timeout=300, cwd=self.dir)
        return run.returncode, run.stdout, run.stderr

    def passes(self, *args, **kw):
        status, out, err = self.tool(*args, **kw)
        self.assertEqual((status, err), (0, ""), out)
        return out.splitlines()

    def fails(self, status, said, *args, **kw):
        got, out, err = self.tool(*args, **kw)
        self.assertEqual(got, status, out + err)
        self.assertIn(said, err)
        self.assertEqual(len(err.splitlines()), 1, err)
        return out, err

    def first_line(self, old, new):
        return "toolchain/rebase: %s is %s, %s is %s" % (old, self.commits[old], new, self.commits[new])

    def subjects(self):
        return real_git("log", "--format=%s", "--reverse", cwd=self.work).splitlines()


class Applying(Case):
    def test_a_series_upstream_changed_beside_is_applied_patch_by_patch(self):
        out = self.passes(OLD, NEAR)
        self.assertEqual(out, [self.first_line(OLD, NEAR)] + [name + ": applied" for name in NAMES]
                         + ["toolchain/rebase: 3 of 3 patches applied to %s, 0 dropped, 0 conflicting" % NEAR])
        self.assertEqual(read(os.path.join(self.work, "lib", "a")), lines(l8="line eight upstream", l10="line ten of the fork"))
        self.assertEqual(read(os.path.join(self.work, "NEW")), "new\n")
        self.assertEqual(read(os.path.join(self.work, "README")), "swift, later\n")
        self.assertEqual(self.subjects(), ["upstream changes line eight", "fixture: change line ten",
                                           "fixture: change line ten again", "fixture: add the file NEW"])
        self.assertEqual(real_git("status", "--porcelain", "--untracked-files=all", cwd=self.work), "")

    def test_the_fixture_series_does_not_apply_to_the_later_release_as_it_is(self):
        # What makes the test above one of merging: the exact application toolchain/build does is refused.
        clone = os.path.join(self.dir, "clone")
        real_git("clone", "-q", os.path.join(self.mirror, "swiftlang", "swift.git"), clone)
        real_git("checkout", "-q", "--detach", NEAR, cwd=clone)
        run = real_git("apply", "--check", os.path.join(self.patches, "swift", NAMES[0]), cwd=clone, ok=False)
        self.assertNotEqual(run.returncode, 0)
        self.assertIn("patch does not apply", run.stderr)

    def test_a_patch_upstream_changed_the_line_of_conflicts_and_the_others_are_still_tried(self):
        out_dir = os.path.join(self.dir, "out")
        status, out, err = self.tool(OLD, SAME, "--out", out_dir)
        self.assertEqual((status, err), (1, ""), out)
        self.assertEqual(out.splitlines(), [
            self.first_line(OLD, SAME), NAMES[0] + ": conflict (lib/a)", NAMES[1] + ": conflict (lib/a)", NAMES[2] + ": applied",
            "toolchain/rebase: 1 of 3 patches applied to %s, 0 dropped, 2 conflicting; no series written" % SAME])
        self.assertFalse(os.path.lexists(out_dir))
        self.assertEqual(self.subjects(), ["upstream changes line ten", "fixture: add the file NEW"])
        self.assertEqual(read(os.path.join(self.work, "lib", "a")), lines(l10="line ten upstream"))
        self.assertEqual(real_git("status", "--porcelain", "--untracked-files=all", cwd=self.work), "")

    def test_a_conflict_without_out_ends_with_the_count_alone(self):
        status, out, err = self.tool(OLD, SAME)
        self.assertEqual((status, err), (1, ""), out)
        self.assertEqual(out.splitlines()[-1], "toolchain/rebase: 1 of 3 patches applied to %s, 0 dropped, 2 conflicting" % SAME)

    def test_a_patch_the_later_release_holds_is_dropped_and_the_series_is_shorter(self):
        out_dir = os.path.join(self.dir, "out")
        out = self.passes(OLD, HELD, "--out", out_dir)
        self.assertEqual(out[1:], [NAMES[0] + ": applied", NAMES[1] + ": applied",
                                   NAMES[2] + ": dropped (%s holds the change already)" % HELD,
                                   "toolchain/rebase: 2 of 3 patches applied to %s, 1 dropped, 0 conflicting; 2 written to %s"
                                   % (HELD, os.path.join(out_dir, "swift"))])
        self.assertEqual(sorted(os.listdir(os.path.join(out_dir, "swift"))), NAMES[:2])
        self.assertIn("Subject: [PATCH 2/2] fixture: change line ten again", read(os.path.join(out_dir, "swift", NAMES[1])))
        self.assertEqual(self.subjects(), ["upstream adds the file NEW", "fixture: change line ten", "fixture: change line ten again"])

    def test_the_series_written_is_one_made_on_the_later_release_and_goes_back_to_the_bytes_it_came_from(self):
        forth, back = os.path.join(self.dir, "forth"), os.path.join(self.dir, "back")
        out = self.passes(OLD, NEAR, "--out", forth)
        self.assertTrue(out[-1].endswith("; 3 written to %s" % os.path.join(forth, "swift")), out[-1])
        self.assertEqual(sorted(os.listdir(forth)), ["swift"])
        self.assertEqual(sorted(os.listdir(os.path.join(forth, "swift"))), NAMES)
        self.assertEqual(os.listdir(self.home).count("export"), 0)
        # Made on NEAR: its first patch carries upstream's line 8 as context, and it applies there exactly.
        self.assertIn(" line eight upstream\n", read(os.path.join(forth, "swift", NAMES[0])))
        clone = os.path.join(self.dir, "clone")
        real_git("clone", "-q", os.path.join(self.mirror, "swiftlang", "swift.git"), clone)
        real_git("checkout", "-q", "--detach", NEAR, cwd=clone)
        real_git("am", "-q", "--no-3way", *(os.path.join(forth, "swift", name) for name in NAMES), cwd=clone)
        self.assertEqual(real_git("rev-parse", "HEAD^{tree}", cwd=clone), real_git("rev-parse", "HEAD^{tree}", cwd=self.work))
        # And back: the tool takes its own output as a series, and the first release gets its series again.
        status, out, err = self.tool(NEAR, OLD, "--patches", forth, "--out", back, "--pins", self.pins, "--mirror", self.mirror,
                                     defaults=False)
        self.assertEqual((status, err), (0, ""), out)
        for name in NAMES:
            with open(os.path.join(back, "swift", name), "rb") as got, open(os.path.join(self.patches, "swift", name), "rb") as made:
                self.assertEqual(got.read(), made.read(), name)

    def test_a_series_that_was_not_made_on_the_first_tag_is_refused_and_nothing_is_judged(self):
        out, err = self.fails(4, "refused: the series was not made on %s: %s does not apply there (git am exited with status"
                              % (NEAR, os.path.join(self.patches, "swift", NAMES[0])), NEAR, OLD)
        self.assertEqual(out.splitlines(), [self.first_line(NEAR, OLD)])

    def test_a_series_that_is_not_of_the_form_of_build_is_refused(self):
        broken = os.path.join(self.dir, "broken")
        shutil.copytree(self.patches, broken)
        os.unlink(os.path.join(broken, "swift", NAMES[1]))
        out, err = self.fails(4, "the patches must be numbered from 0001 without a gap", OLD, NEAR, "--patches", broken,
                              "--pins", self.pins, "--mirror", self.mirror, defaults=False)
        self.assertEqual(out, "")
        self.fails(4, "there is no patch directory at", OLD, NEAR, "--patches", os.path.join(self.dir, "none"),
                   "--pins", self.pins, "--mirror", self.mirror, defaults=False)


class Tags(Case):
    def logged_git(self):
        """A `git` first on PATH that writes each command line to a file and runs the real one: (environment, log)."""
        directory, log = os.path.join(self.dir, "logged"), os.path.join(self.dir, "git.log")
        os.mkdir(directory)
        write(os.path.join(directory, "git"), '#!/bin/sh\necho "$*" >> "%s"\nexec "%s" "$@"\n' % (log, REAL_GIT))
        os.chmod(os.path.join(directory, "git"), 0o755)
        return {"PATH": os.pathsep.join((directory, self.bin, os.environ["PATH"]))}, log

    def transfers(self, log):
        """The transfers in the log, in order, and the log emptied: [`ls-remote` or `fetch`]."""
        found = [word for line in read(log).splitlines() for word in line.split() if word in ("ls-remote", "fetch")]
        write(log, "")
        return found

    def other_mirror(self, tag, commit):
        """A mirror like the fixture's whose `tag` stands for `commit`."""
        mirror = os.path.join(self.dir, "other-mirror")
        os.makedirs(os.path.join(mirror, "swiftlang"))
        repository = os.path.join(mirror, "swiftlang", "swift.git")
        real_git("clone", "-q", "--bare", os.path.join(self.mirror, "swiftlang", "swift.git"), repository)
        real_git("tag", "--force", tag, commit, cwd=repository)
        return mirror

    def test_a_tag_the_remote_still_answers_as_the_commit_held_is_asked_for_and_not_fetched_again(self):
        env, log = self.logged_git()
        first = self.passes(OLD, NEAR, env=env)
        self.assertEqual(self.transfers(log), ["ls-remote", "fetch", "ls-remote", "fetch"])
        self.assertEqual(self.passes(OLD, NEAR, env=env), first)
        self.assertEqual(self.transfers(log), ["ls-remote", "ls-remote"])
        # One tag held, one not: only the one that is not there is fetched.
        self.assertEqual(self.tool(OLD, SAME, env=env)[0], 1)
        self.assertEqual(self.transfers(log), ["ls-remote", "ls-remote", "fetch"])

    def test_tags_that_are_there_are_not_judged_when_the_remote_cannot_be_asked(self):
        self.passes(OLD, NEAR)
        aside = self.mirror + ".aside"
        os.rename(self.mirror, aside)
        os.mkdir(self.mirror)
        try:
            out, err = self.fails(3, "toolchain/rebase: cannot ask file://%s for the tag %s: git exited with status 128"
                                  % (os.path.join(self.mirror, "swiftlang", "swift.git"), OLD), OLD, NEAR)
            self.assertEqual(out, "")
        finally:
            os.rmdir(self.mirror)
            os.rename(aside, self.mirror)
        self.assertEqual(len(self.passes(OLD, NEAR)), 5)

    def test_a_tag_fetched_from_one_remote_is_not_taken_for_the_tag_of_another(self):
        # The store is one for every remote. In the other mirror SAME is the commit that holds the last patch.
        other = self.other_mirror(SAME, self.commits[HELD])
        conflicting = [self.first_line(OLD, SAME), NAMES[0] + ": conflict (lib/a)", NAMES[1] + ": conflict (lib/a)",
                       NAMES[2] + ": applied",
                       "toolchain/rebase: 1 of 3 patches applied to %s, 0 dropped, 2 conflicting" % SAME]
        status, out, err = self.tool(OLD, SAME)
        self.assertEqual((status, err, out.splitlines()), (1, "", conflicting))
        status, out, err = self.tool(OLD, SAME, "--patches", self.patches, "--pins", self.pins, "--mirror", other, defaults=False)
        self.assertEqual((status, err), (0, ""), out)
        self.assertEqual(out.splitlines(), [
            "toolchain/rebase: %s is %s, %s is %s" % (OLD, self.commits[OLD], SAME, self.commits[HELD]),
            NAMES[0] + ": applied", NAMES[1] + ": applied", NAMES[2] + ": dropped (%s holds the change already)" % SAME,
            "toolchain/rebase: 2 of 3 patches applied to %s, 1 dropped, 0 conflicting" % SAME])
        # And back: the first remote's tag is judged again, not what the other left in the store.
        status, out, err = self.tool(OLD, SAME)
        self.assertEqual((status, err, out.splitlines()), (1, "", conflicting))

    def test_a_tag_the_remote_moved_since_it_was_fetched_is_fetched_again(self):
        other = self.other_mirror(SAME, self.commits[SAME])
        arguments = (OLD, SAME, "--patches", self.patches, "--pins", self.pins, "--mirror", other)
        self.assertEqual(self.tool(*arguments, defaults=False)[0], 1)
        real_git("tag", "--force", SAME, self.commits[HELD], cwd=os.path.join(other, "swiftlang", "swift.git"))
        status, out, err = self.tool(*arguments, defaults=False)
        self.assertEqual((status, err), (0, ""), out)
        self.assertEqual(out.splitlines()[0], "toolchain/rebase: %s is %s, %s is %s" % (OLD, self.commits[OLD], SAME, self.commits[HELD]))
        self.assertEqual(self.subjects(), ["upstream adds the file NEW", "fixture: change line ten", "fixture: change line ten again"])

    def test_an_annotated_tag_is_asked_for_by_the_commit_it_stands_for(self):
        other = self.other_mirror(SAME, self.commits[SAME])
        repository = os.path.join(other, "swiftlang", "swift.git")
        real_git("tag", "--force", "--annotate", "-m", "the release", SAME, self.commits[HELD], cwd=repository)
        self.assertNotEqual(real_git("rev-parse", "refs/tags/" + SAME, cwd=repository), self.commits[HELD])
        env, log = self.logged_git()
        arguments = (OLD, SAME, "--patches", self.patches, "--pins", self.pins, "--mirror", other)
        for transfers in (["ls-remote", "fetch", "ls-remote", "fetch"], ["ls-remote", "ls-remote"]):
            status, out, err = self.tool(*arguments, defaults=False, env=env)
            self.assertEqual((status, err), (0, ""), out)
            self.assertEqual(out.splitlines()[0],
                             "toolchain/rebase: %s is %s, %s is %s" % (OLD, self.commits[OLD], SAME, self.commits[HELD]))
            self.assertEqual(self.transfers(log), transfers)

    def test_a_tag_the_repository_does_not_have_is_refused(self):
        out, err = self.fails(4, "refused: file://%s has no tag swift-1.0-RELEASE" % os.path.join(self.mirror, "swiftlang", "swift.git"),
                              OLD, "swift-1.0-RELEASE")
        self.assertEqual(out, "")

    def test_the_pinned_tag_must_be_the_pinned_commit_as_either_tag(self):
        wrong = self.write_pins(self.commits[SAME], "wrong")
        said = "refused: the tag %s is the commit %s, but the pin is %s" % (NEAR, self.commits[NEAR], self.commits[SAME])
        for tags in ((OLD, NEAR), (NEAR, OLD)):
            out, err = self.fails(4, said, *tags, "--patches", self.patches, "--pins", wrong, "--mirror", self.mirror, defaults=False)
            self.assertEqual(out, "")
            store = os.path.join(self.home, "repository.git")
            self.assertNotIn("refs/tags/" + NEAR, real_git("for-each-ref", "--format=%(refname)", "refs/tags", cwd=store).split())
        # The tag did not stay, so that the next run asks the repository again: with the right pins it passes.
        self.assertEqual(len(self.passes(OLD, NEAR)), 5)
        # A tag that was fetched under the right pins is still held to other pins.
        self.fails(4, said, OLD, NEAR, "--patches", self.patches, "--pins", wrong, "--mirror", self.mirror, defaults=False)

    def test_pins_that_are_not_of_their_form_are_refused(self):
        write(self.pins, "{}")
        out, err = self.fails(4, "refused: ", OLD, NEAR)
        self.assertEqual(out, "")
        os.unlink(self.pins)
        self.fails(4, "is missing", OLD, NEAR)


class Directory(Case):
    def test_what_an_earlier_run_left_in_the_work_tree_does_not_reach_the_next_run(self):
        expected = self.passes(OLD, NEAR)
        self.tool(OLD, SAME)
        write(os.path.join(self.work, "NEW"), "left behind\n")  # would stop patch 3 if it stayed
        write(os.path.join(self.work, "lib", "a"), "changed\n")
        os.mkdir(os.path.join(self.home, "export"))
        write(os.path.join(self.home, "export", "0009-left.patch"), "left\n")
        out_dir = os.path.join(self.dir, "out")
        out = self.passes(OLD, NEAR, "--out", out_dir)
        self.assertEqual(out[:-1], expected[:-1])
        self.assertEqual(sorted(os.listdir(os.path.join(out_dir, "swift"))), NAMES)

    def test_a_run_cut_off_inside_git_am_does_not_reach_the_next_run(self):
        expected = self.passes(OLD, NEAR)
        self.assertEqual(self.tool(OLD, SAME)[0], 1)  # leaves the work tree on the release that conflicts
        run = real_git("am", "--3way", os.path.join(self.patches, "swift", NAMES[0]), cwd=self.work, ok=False)
        self.assertNotEqual(run.returncode, 0)
        self.assertIn("UU lib/a", real_git("status", "--porcelain", cwd=self.work))
        self.assertEqual(self.passes(OLD, NEAR), expected)

    def test_a_link_where_the_work_tree_goes_is_removed_and_not_followed(self):
        target = os.path.join(self.dir, "elsewhere")
        os.mkdir(target)
        write(os.path.join(target, "kept"), "kept\n")
        self.passes(OLD, NEAR)
        shutil.rmtree(self.work)
        os.symlink(target, self.work)
        self.passes(OLD, NEAR)
        self.assertFalse(os.path.islink(self.work))
        self.assertEqual(os.listdir(target), ["kept"])

    def test_what_is_no_directory_where_the_tool_keeps_its_own_is_refused(self):
        os.makedirs(self.root)
        write(self.home, "a file\n")
        self.fails(4, "refused: %s is not a directory; move it away" % self.home, OLD, NEAR)
        os.unlink(self.home)
        os.mkdir(self.home)
        write(os.path.join(self.home, "repository.git"), "a file\n")
        self.fails(4, "refused: %s is not a directory; move it away" % os.path.join(self.home, "repository.git"), OLD, NEAR)

    def test_a_lock_that_is_held_or_is_no_file_is_refused(self):
        self.passes(OLD, NEAR)
        path = os.path.join(self.home, "nashi-rebase.lock")
        with open(path) as held:
            fcntl.flock(held, fcntl.LOCK_EX)
            out, err = self.fails(4, "refused: another toolchain/rebase is running in %s" % self.home, OLD, NEAR)
            self.assertEqual(out, "")
        self.passes(OLD, NEAR)
        os.unlink(path)
        os.mkdir(path)
        self.fails(4, "refused: %s cannot be opened as the lock file" % path, OLD, NEAR)
        os.rmdir(path)
        os.symlink(os.path.join(self.dir, "lock-target"), path)
        self.fails(4, "refused: %s cannot be opened as the lock file" % path, OLD, NEAR)
        self.assertFalse(os.path.lexists(os.path.join(self.dir, "lock-target")))

    def test_the_checkout_and_the_copy_of_build_are_left_alone(self):
        for name in ("swift", "swift-nashi"):
            os.makedirs(os.path.join(self.root, name))
            write(os.path.join(self.root, name, "file"), name)
        self.passes(OLD, NEAR)
        self.assertEqual(sorted(os.listdir(self.root)), ["swift", "swift-nashi", "swift-rebase"])
        for name in ("swift", "swift-nashi"):
            self.assertEqual(os.listdir(os.path.join(self.root, name)), ["file"])
        self.assertEqual(sorted(os.listdir(self.home)), ["nashi-rebase.lock", "repository.git", "work"])

    def test_a_toolchain_directory_inside_a_worktree_or_relative_is_not_used(self):
        inside = os.path.join(ROOT, "toolchain", "tests", "no-such-directory")
        if real_git("rev-parse", "--show-toplevel", cwd=ROOT, ok=False).returncode != 0:
            self.skipTest("the tree under test is no git worktree")
        self.fails(4, "lies inside the git worktree", OLD, NEAR, env={"NASHI_TOOLCHAIN_DIR": inside})
        self.assertFalse(os.path.lexists(inside))
        self.fails(2, "NASHI_TOOLCHAIN_DIR must be an absolute path", OLD, NEAR, env={"NASHI_TOOLCHAIN_DIR": "relative"})

    def test_the_disk_rule_at_its_boundary(self):
        size = 1000 * GIB
        self.df(size, size // 10 + TOOL_MODULE.WORK_BYTES - 1)
        out, err = self.fails(4, "would leave less than 10% available", OLD, NEAR)
        self.assertEqual(out, "")
        self.assertFalse(os.path.lexists(os.path.join(self.home, "repository.git")))
        self.df(size, size // 10 + TOOL_MODULE.WORK_BYTES)
        self.passes(OLD, NEAR)
        self.df("fail", "x")
        self.fails(3, "toolchain/rebase: cannot read the free disk space: df exited with status 1", OLD, NEAR)


class CommandLine(Case):
    def test_wrong_command_lines(self):
        nonempty = os.path.join(self.dir, "nonempty")
        os.mkdir(nonempty)
        write(os.path.join(nonempty, "file"), "x")
        for args, said in (
                ((), "two tags are needed, <from-tag> and <to-tag>; 0 were given"),
                ((OLD,), "two tags are needed, <from-tag> and <to-tag>; 1 were given"),
                ((OLD, NEAR, SAME), "two tags are needed, <from-tag> and <to-tag>; 3 were given"),
                ((OLD, OLD), "<from-tag> and <to-tag> are both " + OLD),
                ((OLD, "a/b"), "'a/b' is not the name of a tag"),
                ((OLD, NEAR, "--force"), "unknown option --force"),
                ((OLD, NEAR, "--out", "relative"), "--out needs an absolute path"),
                ((OLD, NEAR, "--out", nonempty), "--out needs a directory that is empty or not there yet"),
                ((OLD, NEAR, "--out", os.path.join(nonempty, "file")), "--out needs a directory that is empty or not there yet"),
                ((OLD, NEAR, "--out", os.path.join(self.dir, "a", "b")), "--out: there is no directory"),
                ((OLD, NEAR, "--patches", self.patches), "--patches is given twice"),
                ((OLD, NEAR, "--mirror", os.path.join(self.dir, "none")), "--mirror is given twice")):
            with self.subTest(args=args):
                out, err = self.fails(2, said, *args)
                self.assertEqual(out, "")
                self.assertFalse(os.path.lexists(self.root))
        self.fails(2, "--out needs a path", OLD, NEAR, "--out", defaults=False)
        self.fails(2, "--mirror needs the path of a directory", OLD, NEAR, "--patches", self.patches, "--pins", self.pins,
                   "--mirror", os.path.join(self.dir, "none"), defaults=False)

    def test_an_empty_out_directory_is_filled(self):
        out_dir = os.path.join(self.dir, "out")
        os.mkdir(out_dir)
        self.passes(OLD, NEAR, "--out", out_dir)
        self.assertEqual(sorted(os.listdir(os.path.join(out_dir, "swift"))), NAMES)

    def test_help_states_the_exit_statuses(self):
        status, out, err = self.tool("--help", defaults=False)
        self.assertEqual((status, err), (0, ""))
        self.assertIn("toolchain/rebase <from-tag> <to-tag>", out)
        self.assertIn("Exit status: 0 when no patch conflicts; 1 when at least one does", out)


class RealSeries(unittest.TestCase):
    def test_the_export_options_are_those_the_series_of_the_tree_was_written_with(self):
        # --zero-commit, --full-index and --no-stat show in every patch of toolchain/patches.
        directory = os.path.join(ROOT, "toolchain", "patches", "swift")
        names = sorted(os.listdir(directory))
        self.assertTrue(names)
        for name in names:
            content = read(os.path.join(directory, name))
            self.assertTrue(content.startswith("From " + "0" * 40 + " Mon Sep 17 00:00:00 2001\n"), name)
            message, diff = content.split("\ndiff --git ", 1)
            self.assertNotIn("\n---\n", message, name)
            self.assertRegex(diff, r"\nindex [0-9a-f]{40}\.\.[0-9a-f]{40}", name)
            self.assertFalse(content.rstrip("\n").endswith("--"), name)
        self.assertEqual(TOOL_MODULE.EXPORT_OPTIONS, ("--zero-commit", "--no-signature", "--full-index", "--no-stat"))


if __name__ == "__main__":
    unittest.main()
