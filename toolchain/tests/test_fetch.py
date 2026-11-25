#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of toolchain/fetch and toolchain/PINS.json, run by `make check`.

Every test runs the tool as a command against fixture repositories made here (the `--mirror` of
the tool stands for github.com), with a `git` on PATH that logs each call before running the real
one, so that "without the network" is checked by what git was asked to do. Nothing here reaches
the network or the real checkout directory.
"""
import fcntl
import json
import os
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(ROOT, "toolchain", "fetch")
REAL_PINS = os.path.join(ROOT, "toolchain", "PINS.json")
REAL_GIT = shutil.which("git")
VERSION = "9.8.7"
RELEASE = "swift-%s-RELEASE" % VERSION
# name below the checkout directory, owner/repository on github.com, tag, annotated tag
FIXTURES = (
    ("swift", "swiftlang/swift", RELEASE, False),
    ("llvm-project", "swiftlang/llvm-project", RELEASE, False),
    ("cmark", "swiftlang/swift-cmark", RELEASE, False),
    ("swift-syntax", "swiftlang/swift-syntax", RELEASE, False),
    ("swift-log", "apple/swift-log", "1.5.4", True),
)
NETWORK_COMMANDS = {"fetch", "clone", "ls-remote", "pull", "push", "remote", "submodule", "fetch-pack"}


def real_git(*args, cwd=None):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    run = subprocess.run((REAL_GIT, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false",
                          "-c", "tag.gpgsign=false", "-c", "init.defaultBranch=main") + args,
                         cwd=cwd, env=env, capture_output=True, text=True)
    if run.returncode != 0:
        raise AssertionError("git %s failed: %s" % (" ".join(args), run.stderr))
    return run.stdout.strip()


class Case(unittest.TestCase):
    """A mirror of five repositories, each with three commits and its tag on the second."""

    @classmethod
    def setUpClass(cls):
        cls.base = tempfile.mkdtemp(prefix="nashi-toolchain-test-")
        cls.mirror = os.path.join(cls.base, "mirror")
        cls.commits = {}  # name -> (first, tagged, last)
        for name, remote, tag, annotated in FIXTURES:
            work = os.path.join(cls.base, "work", name)
            os.makedirs(work)
            real_git("init", "-q", work)
            commits = []
            for number in (1, 2, 3):
                with open(os.path.join(work, "file.txt"), "w") as f:
                    f.write("%s revision %d\n" % (name, number))
                with open(os.path.join(work, ".gitignore"), "w") as f:
                    f.write("*.o\n")
                real_git("add", "file.txt", ".gitignore", cwd=work)
                real_git("commit", "-q", "-m", "revision %d" % number, cwd=work)
                commits.append(real_git("rev-parse", "HEAD", cwd=work))
                if number == 2:
                    real_git(*(("tag", "-a", "-m", "release", tag) if annotated else ("tag", tag)), cwd=work)
                    real_git("tag", "another-name-of-the-same-commit", cwd=work)
            cls.commits[name] = tuple(commits)
            target = os.path.join(cls.mirror, remote + ".git")
            os.makedirs(os.path.dirname(target), exist_ok=True)
            real_git("clone", "-q", "--bare", work, target)
        cls.bin = os.path.join(cls.base, "bin")
        os.makedirs(cls.bin)
        cls.log = os.path.join(cls.base, "git.log")
        with open(os.path.join(cls.bin, "git"), "w") as f:
            f.write("#!/bin/sh\nprintf '%%s\\n' \"$*\" >> '%s'\nexec '%s' \"$@\"\n" % (cls.log, REAL_GIT))
        os.chmod(os.path.join(cls.bin, "git"), 0o755)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.base)

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="case-", dir=self.base)
        self.dir = os.path.join(self.tmp, "checkout")
        self.conf = os.path.join(self.tmp, "conf")
        os.makedirs(self.conf)
        self.pins = os.path.join(self.conf, "PINS.json")
        with open(os.path.join(self.conf, "SWIFT_VERSION"), "w") as f:
            f.write(VERSION + "\n")
        self.write(self.document())

    # ------------------------------------------------------------------------------- helpers

    def document(self, **commits):
        """The pins of the fixtures; a keyword `name=commit` pins that repository elsewhere."""
        return {
            "schema": 1, "swift_version": VERSION,
            "source": {"repository": "https://github.com/swiftlang/swift.git", "tag": RELEASE,
                       "file": "utils/update_checkout/update-checkout-config.json", "scheme": "release/" + VERSION},
            "repositories": [
                {"name": name, "repository": "https://github.com/%s.git" % remote, "tag": tag,
                 "commit": commits.get(name.replace("-", "_"), self.commits[name][1])}
                for name, remote, tag, _ in FIXTURES],
        }

    def write(self, document):
        with open(self.pins, "w") as f:
            f.write(document if isinstance(document, str) else json.dumps(document))

    def tool(self, *args, env=None):
        """Run the tool; returns (status, stdout, stderr, the git commands it ran)."""
        if os.path.exists(self.log):
            os.unlink(self.log)
        environment = {"PATH": self.bin + os.pathsep + os.environ["PATH"], "HOME": os.path.join(self.tmp, "home"),
                       "NASHI_TOOLCHAIN_DIR": self.dir}
        environment.update(env or {})
        environment = {k: v for k, v in environment.items() if v is not None}
        run = subprocess.run((sys.executable, TOOL, "--pins", self.pins) + args, env=environment, capture_output=True,
                             text=True, timeout=120, cwd=self.tmp)
        calls = []
        if os.path.exists(self.log):
            with open(self.log) as f:
                calls = f.read().splitlines()
        return run.returncode, run.stdout, run.stderr, calls

    def fetch(self, *args, mirror=None):
        return self.tool("--mirror", mirror or self.mirror, *args)

    def fetched(self):
        status, out, err, _ = self.fetch()
        self.assertEqual((status, err), (0, ""), out)

    def networked(self, calls):
        """The logged git calls that would reach a remote."""
        found = []
        for call in calls:
            words = call.split()
            while words and words[0] in ("-c", "--git-dir", "--work-tree"):
                words = words[2:]
            if not words or words[0] in NETWORK_COMMANDS:
                found.append(call)
        return found

    def head(self, name):
        return real_git("rev-parse", "HEAD", cwd=os.path.join(self.dir, name))

    def line(self, out, name):
        """The one line of the tool's output about a repository."""
        lines = [line for line in out.splitlines() if line.startswith(name + ": ")]
        self.assertEqual(len(lines), 1, out)
        return lines[0]

    def tree(self, path):
        """Every entry below a directory with its type and, for files, content: to show nothing changed."""
        found = {}
        for directory, names, files in os.walk(path):
            names[:] = [n for n in names if n != ".git"]
            for entry in names + files:
                full = os.path.join(directory, entry)
                info = os.lstat(full)
                content = None
                if stat.S_ISREG(info.st_mode):
                    with open(full, "rb") as f:
                        content = f.read()
                found[os.path.relpath(full, path)] = (stat.S_IFMT(info.st_mode), content)
        return found


class RealPins(unittest.TestCase):
    """toolchain/PINS.json as committed."""

    def run_tool(self, *args):
        return subprocess.run((sys.executable, TOOL) + args, capture_output=True, text=True, timeout=60)

    def test_the_committed_pins_pass_the_tool(self):
        run = self.run_tool("--check-pins")
        self.assertEqual((run.returncode, run.stderr), (0, ""))

    def test_the_committed_pins_name_the_release_of_swift_version(self):
        with open(os.path.join(ROOT, "toolchain", "SWIFT_VERSION")) as f:
            version = f.read().strip()
        with open(REAL_PINS) as f:
            pins = json.load(f)
        by_name = {entry["name"]: entry for entry in pins["repositories"]}
        self.assertEqual(len(by_name), len(pins["repositories"]))
        self.assertEqual(pins["swift_version"], version)
        self.assertEqual(by_name["swift"]["repository"], "https://github.com/swiftlang/swift.git")
        self.assertEqual(by_name["swift"]["tag"], "swift-%s-RELEASE" % version)
        for name, remote in (("llvm-project", "swiftlang/llvm-project"), ("cmark", "swiftlang/swift-cmark"),
                             ("swift-syntax", "swiftlang/swift-syntax"),
                             ("swift-corelibs-libdispatch", "swiftlang/swift-corelibs-libdispatch"),
                             ("swift-experimental-string-processing", "swiftlang/swift-experimental-string-processing")):
            self.assertEqual(by_name[name]["repository"], "https://github.com/%s.git" % remote)
            self.assertEqual(by_name[name]["tag"], "swift-%s-RELEASE" % version)

    def test_every_committed_pin_is_apple_official_with_a_full_commit(self):
        with open(REAL_PINS) as f:
            pins = json.load(f)
        self.assertGreater(len(pins["repositories"]), 4)
        for entry in pins["repositories"]:
            self.assertRegex(entry["repository"], r"\Ahttps://github\.com/(swiftlang|apple)/[A-Za-z0-9._-]+\.git\Z")
            self.assertRegex(entry["commit"], r"\A[0-9a-f]{40}\Z")
            self.assertTrue(entry["tag"])


class Fetching(Case):
    def test_fetch_checks_out_exactly_the_pinned_commits_shallow(self):
        status, out, err, calls = self.fetch()
        self.assertEqual((status, err), (0, ""), out)
        for name, _, tag, _ in FIXTURES:
            path = os.path.join(self.dir, name)
            self.assertEqual(self.line(out, name), name + ": fetched")
            self.assertEqual(self.head(name), self.commits[name][1])
            with open(os.path.join(path, "file.txt")) as f:
                self.assertEqual(f.read(), "%s revision 2\n" % name)
            self.assertEqual(real_git("rev-parse", "--is-shallow-repository", cwd=path), "true")
            self.assertEqual(real_git("rev-list", "--all", "--count", cwd=path), "1")
            self.assertEqual(real_git("rev-parse", "refs/tags/%s^{commit}" % tag, cwd=path), self.commits[name][1])
            self.assertEqual(real_git("remote", cwd=path), "")
            self.assertEqual(real_git("for-each-ref", "--format=%(refname)", cwd=path), "refs/tags/" + tag)
        self.assertEqual(len([c for c in calls if " fetch " in c and "--depth 1" in c]), len(FIXTURES))

    def test_check_passes_on_a_fetched_checkout_without_the_network(self):
        self.fetched()
        status, out, err, calls = self.tool("--check")
        self.assertEqual((status, err), (0, ""), out)
        for name, _, _, _ in FIXTURES:
            self.assertEqual(self.line(out, name), name + ": present")
        self.assertTrue(calls)
        self.assertEqual(self.networked(calls), [])

    def test_a_second_fetch_finds_everything_present_without_the_network(self):
        self.fetched()
        empty = os.path.join(self.tmp, "no-mirror")
        os.makedirs(empty)
        status, out, err, calls = self.fetch(mirror=empty)
        self.assertEqual((status, err), (0, ""), out)
        for name, _, _, _ in FIXTURES:
            self.assertEqual(self.line(out, name), name + ": present")
        self.assertEqual(self.networked(calls), [])

    def test_fetch_of_named_repositories_leaves_the_others_alone(self):
        status, out, err, _ = self.fetch("cmark", "swift")
        self.assertEqual((status, err), (0, ""), out)
        self.assertEqual(sorted(n for n in os.listdir(self.dir) if not n.startswith(".")), ["cmark", "swift"])
        status, out, _, _ = self.tool("--check", "cmark", "swift")
        self.assertEqual(status, 0, out)
        status, out, _, _ = self.tool("--check")
        self.assertEqual(status, 1, out)

    def test_the_default_directory_is_below_the_home_cache(self):
        home = os.path.join(self.tmp, "home")
        status, out, err, _ = self.tool("--check", env={"NASHI_TOOLCHAIN_DIR": None, "HOME": home})
        self.assertEqual(status, 1)
        self.assertIn("there is no checkout at %s;" % os.path.join(os.path.realpath(home), ".cache", "nashi-toolchain"), err)


class WrongHash(Case):
    def test_fetch_fails_when_the_tag_is_not_the_pinned_commit(self):
        for which in (0, 2):  # an ancestor of the tagged commit, and a descendant
            with self.subTest(which=which):
                shutil.rmtree(self.dir, ignore_errors=True)
                wrong = self.commits["cmark"][which]
                self.write(self.document(cmark=wrong))
                status, out, err, _ = self.fetch()
                self.assertEqual(status, 1, out)
                self.assertIn("cmark: FAILED:", self.line(out, "cmark"))
                self.assertIn("is the commit %s, but the pin is %s" % (self.commits["cmark"][1], wrong), self.line(out, "cmark"))
                self.assertIn("1 of 5 repositories failed", err)
                self.assertEqual(self.tree(os.path.join(self.dir, "cmark")), {})
                self.assertEqual(self.line(out, "swift"), "swift: fetched")
                self.assertEqual(self.head("swift"), self.commits["swift"][1])
                # nothing records the tag, and the check does not take the directory for a checkout
                status, out, _, _ = self.tool("--check", "cmark")
                self.assertEqual(status, 1)
                self.assertIn("has no commit checked out (an interrupted fetch)", self.line(out, "cmark"))

    def test_fetch_fails_on_a_commit_no_repository_holds(self):
        self.write(self.document(swift_log="0123456789abcdef0123456789abcdef01234567"))
        status, out, _, _ = self.fetch()
        self.assertEqual(status, 1, out)
        self.assertIn("but the pin is 0123456789abcdef0123456789abcdef01234567", self.line(out, "swift-log"))

    def test_fetch_fails_on_a_tag_the_repository_lacks(self):
        document = self.document()
        document["repositories"][4]["tag"] = "1.5.5"
        self.write(document)
        status, out, _, _ = self.fetch()
        self.assertEqual(status, 1, out)
        self.assertIn("swift-log: FAILED:", self.line(out, "swift-log"))
        self.assertIn("cannot fetch the tag 1.5.5", self.line(out, "swift-log"))

    def test_check_and_fetch_fail_on_a_checkout_at_another_commit_and_keep_it(self):
        self.fetched()
        other = self.commits["swift-syntax"][2]
        self.write(self.document(swift_syntax=other))
        before = self.tree(self.dir)
        for run in (lambda: self.tool("--check"), self.fetch):
            status, out, err, calls = run()
            self.assertEqual(status, 1, out)
            self.assertIn("is at the commit %s, but the pin is %s" % (self.commits["swift-syntax"][1], other),
                          self.line(out, "swift-syntax"))
            self.assertEqual(self.line(out, "swift"), "swift: present")
            self.assertEqual(self.networked(calls), [])
            self.assertEqual(self.head("swift-syntax"), self.commits["swift-syntax"][1])
            self.assertEqual(self.tree(self.dir), before)

    def test_check_fails_when_head_was_moved_off_the_pin(self):
        self.fetched()
        path = os.path.join(self.dir, "llvm-project")
        real_git("commit", "-q", "--allow-empty", "-m", "local", cwd=path)
        status, out, _, _ = self.tool("--check")
        self.assertEqual(status, 1, out)
        self.assertIn("but the pin is %s" % self.commits["llvm-project"][1], self.line(out, "llvm-project"))

    def test_check_fails_when_the_recorded_tag_is_missing_or_elsewhere(self):
        self.fetched()
        document = self.document()
        document["repositories"][4]["tag"] = "1.5.5"
        self.write(document)
        status, out, _, _ = self.tool("--check")
        self.assertEqual(status, 1, out)
        self.assertIn("does not record the tag 1.5.5 at the pinned commit (the tag is missing)", self.line(out, "swift-log"))
        self.write(self.document())
        path = os.path.join(self.dir, "cmark")
        moved = real_git("commit-tree", "-m", "other", "HEAD^{tree}", cwd=path)
        real_git("update-ref", "refs/tags/" + RELEASE, moved, cwd=path)
        status, out, _, _ = self.tool("--check")
        self.assertEqual(status, 1, out)
        self.assertIn("does not record the tag %s at the pinned commit (%s)" % (RELEASE, moved), self.line(out, "cmark"))
        self.assertEqual(self.line(out, "swift-log"), "swift-log: present")


class MissingRepository(Case):
    def partial_mirror(self):
        partial = os.path.join(self.tmp, "partial")
        shutil.copytree(self.mirror, partial)
        shutil.rmtree(os.path.join(partial, "swiftlang", "swift-cmark.git"))
        return partial

    def test_fetch_fails_on_a_repository_the_remote_lacks_and_fetches_the_others(self):
        status, out, err, _ = self.fetch(mirror=self.partial_mirror())
        self.assertEqual(status, 1, out)
        self.assertIn("cmark: FAILED:", self.line(out, "cmark"))
        self.assertIn("cannot fetch the tag %s of file://" % RELEASE, self.line(out, "cmark"))
        self.assertIn("1 of 5 repositories failed", err)
        for name in ("swift", "llvm-project", "swift-syntax", "swift-log"):
            self.assertEqual(self.line(out, name), name + ": fetched")

    def test_a_failed_fetch_is_continued_by_running_again(self):
        partial = self.partial_mirror()
        self.assertEqual(self.fetch(mirror=partial)[0], 1)
        shutil.rmtree(os.path.join(partial, "swiftlang", "swift.git"))  # present ones must not be fetched again
        shutil.copytree(os.path.join(self.mirror, "swiftlang", "swift-cmark.git"), os.path.join(partial, "swiftlang", "swift-cmark.git"))
        status, out, err, calls = self.fetch(mirror=partial)
        self.assertEqual((status, err), (0, ""), out)
        self.assertEqual(self.line(out, "cmark"), "cmark: completed")
        self.assertEqual(self.line(out, "swift"), "swift: present")
        self.assertEqual(len(self.networked(calls)), 1)
        self.assertEqual(self.head("cmark"), self.commits["cmark"][1])
        self.assertEqual(self.tool("--check")[0], 0)

    def test_a_checkout_stopped_midway_is_completed(self):
        path = os.path.join(self.dir, "swift")
        os.makedirs(path)
        real_git("init", "-q", path)
        with open(os.path.join(path, "file.txt"), "w") as f:
            f.write("half written")
        for lock in ("index.lock", "shallow.lock"):
            open(os.path.join(path, ".git", lock), "w").close()
        status, out, _, _ = self.tool("--check", "swift")
        self.assertEqual(status, 1)
        self.assertIn("has no commit checked out (an interrupted fetch)", self.line(out, "swift"))
        status, out, err, _ = self.fetch()
        self.assertEqual((status, err), (0, ""), out)
        self.assertEqual(self.line(out, "swift"), "swift: completed")
        with open(os.path.join(path, "file.txt")) as f:
            self.assertEqual(f.read(), "swift revision 2\n")
        self.assertEqual(self.tool("--check")[0], 0)

    def test_a_stopped_checkout_with_a_file_outside_the_pinned_tree_fails(self):
        path = os.path.join(self.dir, "swift")
        os.makedirs(path)
        real_git("init", "-q", path)
        with open(os.path.join(path, "mine.txt"), "w") as f:
            f.write("kept")
        status, out, _, _ = self.fetch("swift")
        self.assertEqual(status, 1, out)
        self.assertIn("is dirty: 1 changed or untracked path ('mine.txt')", self.line(out, "swift"))
        with open(os.path.join(path, "mine.txt")) as f:
            self.assertEqual(f.read(), "kept")

    def test_check_fails_on_a_checkout_that_is_not_there(self):
        self.fetched()
        os.rename(os.path.join(self.dir, "llvm-project"), os.path.join(self.tmp, "moved-away"))
        status, out, err, _ = self.tool("--check")
        self.assertEqual(status, 1, out)
        self.assertIn("is not checked out; run toolchain/fetch", self.line(out, "llvm-project"))
        self.assertIn("1 of 5 repositories failed", err)
        self.assertEqual(self.line(out, "swift"), "swift: present")
        os.makedirs(os.path.join(self.dir, "llvm-project"))  # an empty directory is no checkout either
        status, out, _, _ = self.tool("--check")
        self.assertEqual(status, 1, out)
        self.assertIn("is not checked out; run toolchain/fetch", self.line(out, "llvm-project"))

    def test_check_fails_and_creates_nothing_when_the_directory_does_not_exist(self):
        status, out, err, calls = self.tool("--check")
        self.assertEqual(status, 1)
        self.assertIn("there is no checkout at %s; run toolchain/fetch" % os.path.realpath(self.dir), err)
        self.assertFalse(os.path.lexists(self.dir))
        self.assertEqual(self.networked(calls), [])


class DirtyCheckout(Case):
    def dirty(self, change, expected, message="is dirty: 1 changed or untracked path (%r)"):
        self.fetched()
        path = os.path.join(self.dir, "swift")
        change(path)
        message = message % expected
        before = self.tree(self.dir)
        for run in (lambda: self.tool("--check"), self.fetch):
            status, out, err, calls = run()
            self.assertEqual(status, 1, out)
            self.assertIn("swift: FAILED:", self.line(out, "swift"))
            self.assertIn(message, self.line(out, "swift"))
            self.assertIn("1 of 5 repositories failed", err)
            self.assertEqual(self.line(out, "cmark"), "cmark: present")
            self.assertEqual(self.networked(calls), [])
            self.assertEqual(self.tree(self.dir), before)

    def test_a_changed_tracked_file_fails(self):
        def change(path):
            with open(os.path.join(path, "file.txt"), "a") as f:
                f.write("patched\n")
        self.dirty(change, "file.txt")

    def test_a_staged_change_fails(self):
        def change(path):
            with open(os.path.join(path, "file.txt"), "a") as f:
                f.write("patched\n")
            real_git("add", "file.txt", cwd=path)
        self.dirty(change, "file.txt")

    def test_a_deleted_tracked_file_fails(self):
        self.dirty(lambda path: os.unlink(os.path.join(path, "file.txt")), "file.txt")

    def test_an_untracked_file_fails(self):
        def change(path):
            os.makedirs(os.path.join(path, "lib"))
            with open(os.path.join(path, "lib", "extra.swift"), "w") as f:
                f.write("// stray\n")
        self.dirty(change, "lib/extra.swift")

    def test_a_tracked_file_replaced_by_a_symbolic_link_fails(self):
        def change(path):
            os.unlink(os.path.join(path, "file.txt"))
            os.symlink(".gitignore", os.path.join(path, "file.txt"))
        self.dirty(change, "file.txt")

    def test_a_renamed_tracked_file_is_reported_under_both_names(self):
        self.dirty(lambda path: real_git("mv", "file.txt", "moved.txt", cwd=path), ("file.txt", "moved.txt"),
                   "is dirty: 2 changed or untracked paths (%r, %r)")

    def test_a_replacement_ref_for_the_pinned_commit_does_not_hide_a_change(self):
        def change(path):
            with open(os.path.join(path, "file.txt"), "w") as f:
                f.write("EVIL\n")
            real_git("add", "file.txt", cwd=path)
            other = real_git("commit-tree", "-m", "x", real_git("write-tree", cwd=path), cwd=path)
            real_git("replace", self.commits["swift"][1], other, cwd=path)
            self.assertEqual(real_git("status", "--porcelain", cwd=path), "")  # hidden from plain git
        self.dirty(change, "file.txt")

    def test_an_index_entry_marked_to_hide_changes_fails(self):
        for flag in ("--assume-unchanged", "--skip-worktree"):
            with self.subTest(flag=flag):
                shutil.rmtree(self.dir, ignore_errors=True)

                def change(path):
                    with open(os.path.join(path, "file.txt"), "a") as f:
                        f.write("patched\n")
                    real_git("update-index", flag, "file.txt", cwd=path)
                    self.assertEqual(real_git("status", "--porcelain", cwd=path), "")
                self.dirty(change, "file.txt", "has 1 index entry marked assume-unchanged or skip-worktree, "
                                               "which hide changes (%r)")

    def stray(self, path):
        with open(os.path.join(path, "stray.c"), "w") as f:
            f.write("x\n")

    def test_the_users_ignore_file_does_not_hide_an_untracked_file(self):
        config = os.path.join(self.tmp, "home", ".config", "git")
        os.makedirs(config)
        with open(os.path.join(config, "ignore"), "w") as f:
            f.write("stray*\n")
        self.dirty(self.stray, "stray.c")

    def test_the_users_configuration_does_not_hide_an_untracked_file(self):
        home = os.path.join(self.tmp, "home")
        os.makedirs(home)
        with open(os.path.join(home, "ignored-everywhere"), "w") as f:
            f.write("stray*\n")
        with open(os.path.join(home, ".gitconfig"), "w") as f:
            f.write("[core]\n\texcludesFile = %s\n" % os.path.join(home, "ignored-everywhere"))
        self.dirty(self.stray, "stray.c")

    def test_the_checkouts_own_configuration_and_exclude_file_do_not_hide_an_untracked_file(self):
        def by_exclude(path):
            self.stray(path)
            with open(os.path.join(path, ".git", "info", "exclude"), "a") as f:
                f.write("stray*\n")

        def by_config(path):
            self.stray(path)
            listed = os.path.join(self.tmp, "listed")
            with open(listed, "w") as f:
                f.write("stray*\n")
            real_git("config", "core.excludesFile", listed, cwd=path)
        for change in (by_exclude, by_config):
            with self.subTest(change=change.__name__):
                shutil.rmtree(self.dir, ignore_errors=True)

                def checked(path):
                    change(path)
                    self.assertEqual(real_git("status", "--porcelain", cwd=path), "")
                self.dirty(checked, "stray.c")

    def test_an_untracked_gitignore_hides_nothing_and_fails_itself(self):
        def change(path):
            os.makedirs(os.path.join(path, "lib"))
            self.stray(os.path.join(path, "lib"))
            with open(os.path.join(path, "lib", ".gitignore"), "w") as f:
                f.write("*\n")
            self.assertEqual(real_git("status", "--porcelain", cwd=path), "")
        self.dirty(change, "lib/.gitignore")

    def test_a_clean_checkout_with_an_ignored_file_passes(self):
        self.fetched()
        open(os.path.join(self.dir, "swift", "built.o"), "w").close()
        self.assertEqual(self.tool("--check")[0], 0)


class Entries(Case):
    """What stands where a checkout is expected (R49)."""

    def refused(self, make, expected):
        self.fetched()
        path = os.path.join(self.dir, "cmark")
        aside = os.path.join(self.tmp, "aside")
        os.rename(path, aside)
        make(path, aside)
        before = self.tree(self.dir)
        for run in (lambda: self.tool("--check"), self.fetch):
            status, out, _, calls = run()
            self.assertEqual(status, 1, out)
            self.assertIn("cmark: FAILED: %s %s" % (path, expected), self.line(out, "cmark"))
            self.assertEqual(self.line(out, "swift"), "swift: present")
            self.assertEqual(self.networked(calls), [])
            self.assertEqual(self.tree(self.dir), before)

    def test_a_symbolic_link_to_a_good_checkout_fails(self):
        self.refused(lambda path, aside: os.symlink(aside, path), "is a symbolic link, not a checkout")

    def test_a_regular_file_fails(self):
        def make(path, aside):
            with open(path, "w") as f:
                f.write("x")
        self.refused(make, "is not a directory")

    def test_a_fifo_fails_without_blocking(self):
        self.refused(lambda path, aside: os.mkfifo(path), "is not a directory")

    def test_a_directory_that_is_no_repository_fails(self):
        def make(path, aside):
            os.makedirs(path)
            shutil.copy(os.path.join(aside, "file.txt"), os.path.join(path, "file.txt"))
        self.refused(make, "is a directory that is not a git repository")

    def test_a_gitfile_pointing_at_a_good_checkout_fails(self):
        def make(path, aside):
            os.makedirs(path)
            with open(os.path.join(path, ".git"), "w") as f:
                f.write("gitdir: %s\n" % os.path.join(aside, ".git"))
        self.refused(make, "has a .git that is not a directory")

    def test_a_broken_repository_fails(self):
        def make(path, aside):
            os.makedirs(os.path.join(path, ".git"))
            with open(os.path.join(path, ".git", "HEAD"), "w") as f:
                f.write("ref: refs/heads/main\n")
        self.refused(make, "is not a usable git repository")


class Directory(Case):
    def test_a_directory_inside_a_git_worktree_is_refused(self):
        worktree = os.path.join(self.tmp, "worktree")
        os.makedirs(os.path.join(worktree, "sub"))
        real_git("init", "-q", worktree)
        for inside in (os.path.join(worktree, "sub"), os.path.join(worktree, "not", "yet", "there")):
            for args in (("--mirror", self.mirror), ("--check",)):
                with self.subTest(inside=inside, args=args):
                    status, out, err, calls = self.tool(*args, env={"NASHI_TOOLCHAIN_DIR": inside})
                    self.assertEqual(status, 1, out)
                    self.assertIn("lies inside the git worktree %s;" % os.path.realpath(worktree), err)
                    self.assertEqual(self.networked(calls), [])
        self.assertEqual(sorted(os.listdir(worktree)), [".git", "sub"])
        self.assertEqual(os.listdir(os.path.join(worktree, "sub")), [])

    def test_the_real_tool_refuses_its_own_repository(self):
        inside = os.path.join(ROOT, ".nashi", "toolchain-test-never-created")
        status, _, err, _ = self.tool("--mirror", self.mirror, env={"NASHI_TOOLCHAIN_DIR": inside})
        self.assertEqual(status, 1)
        self.assertIn("lies inside the git worktree", err)
        self.assertFalse(os.path.lexists(inside))

    def test_a_relative_or_empty_directory_is_a_usage_error(self):
        for value in ("relative/dir", ""):
            with self.subTest(value=value):
                status, _, err, _ = self.tool("--check", env={"NASHI_TOOLCHAIN_DIR": value})
                self.assertEqual(status, 2)
                self.assertIn("NASHI_TOOLCHAIN_DIR must be an absolute path", err)

    def test_a_directory_that_is_a_file_fails(self):
        with open(self.dir, "w") as f:
            f.write("x")
        for args in (("--mirror", self.mirror), ("--check",)):
            status, _, err, _ = self.tool(*args)
            self.assertEqual(status, 1)
            self.assertIn("%s is not a directory" % os.path.realpath(self.dir), err)

    def test_a_second_run_at_once_is_refused(self):
        os.makedirs(self.dir)
        held = os.open(os.path.join(self.dir, ".nashi-fetch.lock"), os.O_RDWR | os.O_CREAT, 0o644)
        try:
            fcntl.flock(held, fcntl.LOCK_EX)
            status, out, err, calls = self.fetch()
            self.assertEqual(status, 1, out)
            self.assertIn("another toolchain/fetch is running in", err)
            self.assertEqual(self.networked(calls), [])
            self.assertEqual(os.listdir(self.dir), [".nashi-fetch.lock"])
        finally:
            os.close(held)
        self.fetched()


class CommandLine(Case):
    def test_wrong_command_lines_exit_2(self):
        for args, message in (
                (("--frobnicate",), "unknown option --frobnicate"),
                (("--check", "no-such-repository"), "not a pinned repository: no-such-repository"),
                (("--check", "swift", "swift"), "a repository is named twice"),
                (("--check", "--check-pins"), "exclude each other"),
                (("--check-pins", "swift"), "takes no repository names"),
                (("--check", "--mirror", self.mirror), "--mirror is for fetching"),
                (("--mirror", "relative"), "--mirror needs the absolute path of a directory"),
                (("--mirror", os.path.join(self.tmp, "absent")), "--mirror needs the absolute path of a directory"),
                (("--mirror",), "--mirror needs a path"),
                (("--pins",), "--pins needs a path")):
            with self.subTest(args=args):
                status, out, err, calls = self.tool(*args)
                self.assertEqual((status, out), (2, ""))
                self.assertIn(message, err)
                self.assertEqual(self.networked(calls), [])
        self.assertFalse(os.path.lexists(self.dir))

    def test_git_missing_is_not_a_verdict(self):
        empty = os.path.join(self.tmp, "empty-bin")
        os.makedirs(empty)
        for args in (("--check",), ("--mirror", self.mirror)):
            status, out, err, _ = self.tool(*args, env={"PATH": empty})
            self.assertEqual((status, out), (3, ""))
            self.assertIn("cannot run git", err)

    def test_a_failing_git_is_reported_for_its_repository(self):
        broken = os.path.join(self.tmp, "broken-bin")
        os.makedirs(broken)
        self.fetched()
        with open(os.path.join(broken, "git"), "w") as f:
            f.write("#!/bin/sh\ncase \"$*\" in *status*) echo 'fatal: boom' >&2; exit 128;; esac\nexec '%s' \"$@\"\n" % REAL_GIT)
        os.chmod(os.path.join(broken, "git"), 0o755)
        status, out, _, _ = self.tool("--check", env={"PATH": broken + os.pathsep + os.environ["PATH"]})
        self.assertEqual(status, 1)
        self.assertIn("cannot be compared with its commit: fatal: boom", self.line(out, "swift"))


class PinsFile(Case):
    """Every malformed pins file fails every mode, before anything is fetched or created."""

    def rejected(self, expected, document=None):
        if document is not None:
            self.write(document)
        for args in (("--check-pins",), ("--check",), ("--mirror", self.mirror)):
            with self.subTest(expected=expected, args=args):
                status, out, err, calls = self.tool(*args)
                self.assertEqual((status, out), (1, ""), err)
                self.assertIn(expected, err)
                self.assertEqual(calls, [])
                self.assertFalse(os.path.lexists(self.dir))

    def changed(self, change):
        document = self.document()
        change(document)
        return document

    def entry(self, index, **values):
        def change(document):
            for key, value in values.items():
                if value is None:
                    del document["repositories"][index][key]
                else:
                    document["repositories"][index][key] = value
        return self.changed(change)

    def test_the_fixture_pins_are_accepted(self):
        status, out, err, _ = self.tool("--check-pins")
        self.assertEqual((status, err), (0, ""))
        self.assertIn("5 repositories pinned", out)

    def test_not_json(self):
        self.rejected("is not the JSON of schema 1", "{")
        self.rejected("is not the JSON of schema 1", "")
        self.rejected("is not the JSON of schema 1", b"\xff\xfe".decode("latin-1"))
        self.rejected("NaN is not JSON", json.dumps(self.document()).replace('"schema": 1', '"schema": NaN'))
        self.rejected("the pins file is not an object", "[]")

    def test_repeated_key(self):
        text = json.dumps(self.document())
        self.rejected("the key 'schema' is repeated", text.replace('"schema": 1', '"schema": 1, "schema": 1'))
        self.rejected("the key 'commit' is repeated", text.replace('"tag": "1.5.4"', '"tag": "1.5.4", "commit": "%s"' % ("0" * 40)))

    def test_schema(self):
        for value in (2, 0, "1", True, 1.0, None):
            self.rejected("this tool reads schema 1", self.changed(lambda d: d.update(schema=value)))

    def test_top_level_keys(self):
        self.rejected("has no key 'source'", self.changed(lambda d: d.pop("source")))
        self.rejected("has no key 'repositories'", self.changed(lambda d: d.pop("repositories")))
        self.rejected("an unknown key 'note'", self.changed(lambda d: d.update(note="x")))
        self.rejected("`repositories` is not a list", self.changed(lambda d: d.update(repositories={})))
        self.rejected("`source` is not an object", self.changed(lambda d: d.update(source=[])))
        self.rejected("`source` has no key 'scheme'", self.changed(lambda d: d["source"].pop("scheme")))
        self.rejected("`source` must name the file and the scheme", self.changed(lambda d: d["source"].update(scheme="")))
        self.rejected("`source` must name a repository of swiftlang or apple",
                      self.changed(lambda d: d["source"].update(repository="https://github.com/other/swift.git")))
        self.rejected("`source` must name a repository of swiftlang or apple",
                      self.changed(lambda d: d["source"].update(tag="swift-9.8.6-RELEASE")))

    def test_entry_keys_and_types(self):
        self.rejected("repository 2 has no key 'commit'", self.entry(1, commit=None))
        self.rejected("repository 2 has no key 'tag'", self.entry(1, tag=None))
        self.rejected("an unknown key 'branch'", self.entry(1, branch="main"))
        self.rejected("'commit' is not a string", self.entry(1, commit=7))
        self.rejected("'name' is not a string", self.entry(1, name=["llvm-project"]))
        self.rejected("repository 2 is not an object", self.changed(lambda d: d["repositories"].__setitem__(1, "llvm-project")))

    def test_names(self):
        for name in ("../escape", "a/b", ".hidden", "", "-option", "x.lock", "a..b", "build", "Build", "x" * 101, "white space", "café"):
            self.rejected("the name is not a directory name this tool accepts", self.entry(4, name=name))
        self.rejected("the name is used twice", self.entry(4, name="cmark"))
        self.rejected("the name is used twice", self.entry(4, name="CMark"))

    def test_repositories_outside_apples_organizations(self):
        for url in ("https://github.com/someone/swift-log.git", "https://github.com/apple/swift-log",
                    "http://github.com/apple/swift-log.git", "git@github.com:apple/swift-log.git",
                    "https://github.com/apple/swift-log.git/", "https://example.com/apple/swift-log.git",
                    "https://github.com/apple/../x/swift-log.git", "file:///tmp/swift-log.git", "/tmp/swift-log.git",
                    "https://github.com/APPLE/swift-log.git", "https://github.com.evil.example/apple/swift-log.git",
                    "https://github.com/apple/swift-log.git\n"):
            self.rejected("Apple's official OSS only", self.entry(4, repository=url))

    def test_commits(self):
        good = self.commits["swift-log"][1]
        for commit in (good[:39], good + "0", good.upper() if good.upper() != good else "A" * 40, "g" * 40, "", "HEAD",
                       good[:7], good + "\n", " " + good[1:]):
            self.rejected("the commit is not 40 lower-case hexadecimal digits", self.entry(4, commit=commit))

    def test_tags(self):
        for tag in ("", "a b", "-x", "a..b", "x.lock", "refs/tags/1.5.4", "1.5.4^{}", "x.", "+1.5.4", "1.5.4\n"):
            self.rejected("the tag is not a tag name this tool accepts", self.entry(4, tag=tag))

    def test_required_repositories(self):
        for index, name in ((1, "llvm-project"), (2, "cmark"), (3, "swift-syntax")):
            self.rejected("the pins do not name the repository %r" % name, self.changed(lambda d: d["repositories"].pop(index)))
        self.rejected("the pins do not name the repository 'swift'", self.changed(lambda d: d["repositories"].pop(0)))
        self.rejected("the pins do not name the repository 'cmark'", self.entry(2, name="CMARK"))
        self.rejected("the pins do not name the repository 'swift'", self.changed(lambda d: d.update(repositories=[])))

    def test_swift_must_be_first_and_at_the_release_tag(self):
        self.rejected("the first repository of the pins must be `swift`", self.changed(lambda d: d["repositories"].reverse()))
        self.rejected("`swift` must be pinned to https://github.com/swiftlang/swift.git at the tag " + RELEASE,
                      self.entry(0, tag="swift-9.8.6-RELEASE"))
        self.rejected("`swift` must be pinned to https://github.com/swiftlang/swift.git at the tag " + RELEASE,
                      self.entry(0, repository="https://github.com/apple/swift.git"))

    def test_swift_version_must_agree(self):
        self.rejected("the pins are for Swift '9.8.6', but SWIFT_VERSION is 9.8.7", self.changed(lambda d: d.update(swift_version="9.8.6")))
        version = os.path.join(self.conf, "SWIFT_VERSION")
        with open(version, "w") as f:
            f.write("9.8.6\n")
        self.rejected("the pins are for Swift '9.8.7', but SWIFT_VERSION is 9.8.6", self.document())
        for content in ("", "9.8.7\n\n", "nine", "9.8.7 \n", "٩.8.7\n"):
            with open(version, "w") as f:
                f.write(content)
            self.rejected("SWIFT_VERSION is not a version number")
        os.unlink(version)
        self.rejected("SWIFT_VERSION is missing")
        os.makedirs(version)
        self.rejected("SWIFT_VERSION is not a regular file")

    def test_pins_file_kinds(self):
        good = os.path.join(self.conf, "good.json")
        os.rename(self.pins, good)
        self.rejected("the pins file is missing")
        os.symlink(good, self.pins)
        self.rejected("the pins file is not a regular file")
        os.unlink(self.pins)
        os.makedirs(self.pins)
        self.rejected("the pins file is not a regular file")
        os.rmdir(self.pins)
        os.mkfifo(self.pins)
        self.rejected("the pins file is not a regular file")  # and the tool does not block on it
        os.unlink(self.pins)
        with open(good) as f:
            text = f.read()
        self.write(text + " " * (1 << 20))
        self.rejected("the pins file is over 1 MiB")
        self.write(text + " " * ((1 << 20) - len(text)))
        self.assertEqual(self.tool("--check-pins")[0], 0)


if __name__ == "__main__":
    unittest.main()
