#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/holdout-names-check, run by `make check` (PROMPT.md §7.4).

The script runs on scratch repositories with a branch from main, a holdout probe, and the
repository's own .gitignore. Every run's stdout and stderr are searched for the name of every
holdout probe there. Paths below the holdout are put together from parts, since the check reads
this file too.
"""
import importlib.machinery
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
SCRIPT = os.path.join(HARNESS, "holdout-names-check")
SEALED, GOLDENS, PUBLIC = "conformance/holdout", "conformance/goldens/_holdout", "conformance/probes"
SECRET, OTHER, TWIN, ODD = "scratch_secret_one", "scratch_secret_two", "scratch_twin", "scratch-odd+name"
NAMES = (SECRET, OTHER, ODD)
CHANGE, TREE = SEALED + "/.holdout-names-change.txt", SEALED + "/.holdout-names-tree.txt"

sys.path.insert(0, HARNESS)
sys.dont_write_bytecode = True


def quoted(*parts, below=SEALED):
    return "/".join((below,) + parts)


def load(path):
    loader = importlib.machinery.SourceFileLoader(re.sub(r"\W", "_", os.path.basename(path)), path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


class Case(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.wt = os.path.realpath(self.tmp.name)
        self.git("init", "-q", "-b", "main")
        shutil.copy2(os.path.join(ROOT, ".gitignore"), os.path.join(self.wt, ".gitignore"))
        for name, area in ((SECRET, "Foundation/NSSet"), (OTHER, "Foundation/NSArray"), (ODD, "Foundation/NSArray"), (TWIN, "Foundation/NSSet")):
            self.write(quoted(area, name + ".swift"), "// probe\n")
        self.write(quoted("Foundation", "NSSet", "a.json", below=GOLDENS), '{"id": "%s"}\n' % SECRET)
        self.write(PUBLIC + "/Foundation/NSSet/%s.swift" % TWIN.upper(), "// probe\n")
        self.write("docs/old.md", "one\n%s was here before\nthree\n" % SECRET)
        self.write("docs/clean.md", "one\n")
        self.commit()
        self.git("checkout", "-q", "-b", "item/x")

    def git(self, *args):
        return subprocess.run(["git", "-C", self.wt, "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args],
                              check=True, capture_output=True, text=True).stdout

    def commit(self):
        self.git("add", "--", ".")
        self.git("commit", "-q", "-m", "c")

    def write(self, path, text):
        path = os.path.join(self.wt, path)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(text if isinstance(text, bytes) else text.encode("utf-8"))

    def read(self, path):
        with open(os.path.join(self.wt, path), encoding="utf-8") as f:
            return f.read()

    def there(self, path):
        return os.path.lexists(os.path.join(self.wt, path))

    def run_check(self, *argv, cwd=None):
        ran = subprocess.run([SCRIPT, *argv], cwd=cwd or self.wt, capture_output=True, text=True, timeout=HANG_LIMIT)
        for name in NAMES:
            self.assertNotIn(name, (ran.stdout + ran.stderr).lower())
        return ran

    def assert_passes(self, files):
        ran = self.run_check()
        self.assertEqual((ran.returncode, ran.stderr), (0, ""), ran.stdout)
        self.assertEqual(ran.stdout, "holdout-names-check: 0 of the %d files the change adds lines to name a holdout probe\n" % files)
        self.assertFalse(self.there(CHANGE))

    def assert_fails(self, files, *lines):
        ran = self.run_check()
        self.assertEqual((ran.returncode, ran.stderr), (1, ""), ran.stdout)
        self.assertEqual(ran.stdout.splitlines(), list(lines) + [
            "holdout-names-check: %d of the %d files the change adds lines to name a holdout probe; which, and where: %s" % (len(lines), files, CHANGE)])

    def assert_refused(self, words, *argv, cwd=None):
        ran = self.run_check(*argv, cwd=cwd)
        self.assertEqual((ran.returncode, ran.stdout), (2, ""), ran.stderr)
        self.assertRegex(ran.stderr, r"\Aholdout-names-check: [^\n]*\n\Z")
        self.assertIn(words, ran.stderr)


class CollisionTest(Case):
    def test_counts_only_distinct_private_names_in_each_areas_public_texts(self):
        for path, content in (
            ("docs/spec/Foundation/NSSet.md", f"{SECRET.upper()} and {TWIN}"),
            (f"{PUBLIC}/Foundation/NSSet/example.swift", f"{SECRET} and {OTHER}"),
            ("Sources/Foundation/Nested/File.swift", f"{SECRET} and prefix_{OTHER}"),
            ("Sources/Elsewhere/File.swift", OTHER),
        ):
            self.write(path, content)
            self.git("add", "--", path)
            result = self.run_check("--collision-counts")
            self.assertEqual((result.returncode, result.stdout, result.stderr),
                             (0, "Foundation/NSArray 0\nFoundation/NSSet 1\n", ""))
        self.assertFalse(self.there(CHANGE))
        self.assertFalse(self.there(TREE))

    def test_counts_names_in_each_kind_of_public_text(self):
        for path in ("docs/spec/Foundation/NSSet.md", f"{PUBLIC}/Foundation/NSSet/example.swift",
                     "Sources/Foundation/File.swift"):
            with self.subTest(path=path):
                self.write(path, SECRET.upper())
                result = self.run_check("--collision-counts")
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (0, "Foundation/NSArray 0\nFoundation/NSSet 1\n", ""))
                os.unlink(os.path.join(self.wt, path))

    def test_count_checks_symlink_text_and_refuses_nonfiles_without_a_path(self):
        path = "Sources/Foundation/Fixture.swift"
        self.write(path, "")
        self.git("add", "--", path)
        full_path = os.path.join(self.wt, path)
        os.unlink(full_path)
        os.symlink(SECRET, full_path)
        result = self.run_check("--collision-counts")
        self.assertEqual((result.returncode, result.stdout, result.stderr),
                         (0, "Foundation/NSArray 0\nFoundation/NSSet 1\n", ""))
        os.unlink(full_path)
        for make in (os.mkfifo, os.mkdir):
            make(full_path)
            self.assert_refused("neither a regular file nor a symbolic link: public collision text",
                                "--collision-counts")
            if os.path.isdir(full_path):
                os.rmdir(full_path)
            else:
                os.unlink(full_path)

    def test_probe_author_commit_refuses_a_new_collision_and_allows_existing_names(self):
        for path in ("holdout-names-check", "holdout_names.py", "git-hooks/commit-msg"):
            target = os.path.join(self.wt, "harness", path)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            shutil.copy2(os.path.join(HARNESS, path), target)
        memo = "docs/spec/Foundation/NSSet.md"
        colliding, distinct = "scratch_added_match", "scratch_added_distinct"
        self.write(memo, colliding.upper())
        self.git("add", "--", memo)
        self.git("commit", "-qm", "Add public text", "--", memo)
        self.git("config", "core.hooksPath", "harness/git-hooks")
        self.assert_refused("for the probe author's commit only", "--check-new")

        def attempt(name):
            path = quoted("Foundation", "NSSet", name + ".swift")
            self.write(path, "// changed probe\n")
            self.git("add", "--", path)
            env = dict(os.environ, NASHI_AGENT_SESSION="1", NASHI_ROLE="probe-author")
            return subprocess.run(
                ["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit", "-qm",
                 "[M4][Foundation] Exercise name checks\n\nCheck a scratch probe.", "--", path],
                cwd=self.wt, env=env, capture_output=True, text=True, timeout=HANG_LIMIT)

        # Editing a public file without committing it cannot hide the collision.
        self.write(memo, "uncommitted edit")
        before = self.git("rev-parse", "HEAD")
        refused = attempt(colliding)
        self.assertEqual((refused.returncode, refused.stdout, refused.stderr),
                         (1, "", f"holdout-names-check: Foundation/NSSet: rename {colliding!r}. "
                                 "Its name occurs in public text.\n"))
        self.assertEqual(self.git("rev-parse", "HEAD"), before)
        self.git("restore", "--staged", "--", quoted("Foundation", "NSSet", colliding + ".swift"))
        result = attempt(distinct)
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""))
        self.write(memo, colliding.upper())
        counts = self.run_check("--collision-counts")
        self.assertEqual((counts.returncode, counts.stdout, counts.stderr),
                         (0, "Foundation/NSArray 0\nFoundation/NSSet 1\n", ""))
        for name in (colliding, distinct):
            self.assertNotIn(name, (counts.stdout + counts.stderr).lower())

        self.write(memo, f"{colliding.upper()} and {SECRET}")
        self.git("add", "--", memo)
        self.git("commit", "-qm", "[M4][Foundation] Edit public text\n\nExercise an existing name.", "--", memo)
        result = attempt(SECRET)
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""))


class TheChangeTest(Case):
    def test_a_committed_an_uncommitted_and_an_untracked_line_are_read(self):
        self.assert_passes(0)
        self.write("docs/a.md", "x\nsee `%s`\n" % SECRET)
        self.commit()
        self.write("docs/clean.md", "one\ntwo\n%s\n" % OTHER.upper())
        self.write("docs/new.md", "%s and Foundation/NSSet/%s" % (OTHER, SECRET))
        self.assert_fails(3, "docs/a.md: Foundation/NSSet", "docs/clean.md: Foundation/NSArray", "docs/new.md: Foundation/NSArray, Foundation/NSSet")
        self.assertEqual(self.read(CHANGE).splitlines(), [
            "'docs/a.md':2: '%s'" % SECRET, "'docs/clean.md':3: '%s'" % OTHER.upper(), "'docs/new.md':1: '%s', '%s'" % (SECRET, OTHER)])

    def test_a_line_the_change_does_not_add_is_not_read(self):
        self.write("docs/old.md", "one changed\n%s was here before\nthree changed\n" % SECRET)
        self.assert_passes(1)
        self.write("docs/old.md", "one\nthree\n")
        self.commit()
        self.assert_passes(0)
        self.git("rm", "-q", "docs/old.md")
        self.assert_passes(0)

    def test_what_main_added_after_the_branch_began_is_not_the_changes(self):
        self.git("checkout", "-q", "main")
        self.write("docs/main.md", SECRET + "\n")
        self.commit()
        self.git("checkout", "-q", "item/x")
        self.write("docs/a.md", "x\n")
        self.assert_passes(1)

    def test_the_holdouts_own_directories_are_not_read_and_their_neighbours_are(self):
        self.write(quoted("Foundation", "NSSet", "notes.md"), SECRET + "\n")
        self.write(quoted("Foundation", "NSSet", "b.json", below=GOLDENS), SECRET + "\n")
        self.commit()
        self.write(quoted("Foundation", "NSSet", "more.md"), SECRET + "\n")
        self.assert_passes(0)
        self.write("conformance/holdout.md", SECRET + "\n")
        self.write("conformance/goldens/Foundation/NSSet/a.json", SECRET + "\n")
        self.write("x/" + quoted("notes.md"), SECRET + "\n")
        self.assert_fails(3, "conformance/goldens/Foundation/NSSet/a.json: Foundation/NSSet", "conformance/holdout.md: Foundation/NSSet",
                          "x/%s: Foundation/NSSet" % quoted("notes.md"))

    def test_a_probe_that_leaves_the_holdout_brings_its_lines(self):
        self.write(quoted("Foundation", "NSSet", "long.txt"), "".join("line %d\n" % n for n in range(50)) + SECRET + "\n")
        self.commit()
        self.git("branch", "-f", "main", "HEAD")
        self.git("mv", quoted("Foundation", "NSSet", "long.txt"), "docs/long.txt")
        self.assert_fails(1, "docs/long.txt: Foundation/NSSet")
        self.git("commit", "-q", "-m", "c")
        self.git("branch", "-f", "main", "HEAD")
        self.git("mv", "docs/long.txt", "docs/renamed.txt")
        self.assert_fails(1, "docs/renamed.txt: Foundation/NSSet")

    def test_the_run_starts_from_a_directory_below_the_worktree(self):
        self.write("a.md", SECRET + "\n")
        ran = self.run_check(cwd=os.path.join(self.wt, "docs"))
        self.assertEqual(ran.returncode, 1, ran.stderr)
        self.assertTrue(ran.stdout.startswith("a.md: Foundation/NSSet\n"), ran.stdout)

    def test_the_users_git_configuration_changes_nothing(self):
        for key, value in (("diff.noprefix", "true"), ("diff.mnemonicPrefix", "true"), ("color.ui", "always"), ("diff.external", "false"),
                           ("diff.interHunkContext", "9"), ("diff.context", "9"), ("diff.renames", "copies"), ("diff.relative", "true")):
            self.git("config", key, value)
        self.write("docs/old.md", "one changed\n%s was here before\nthree changed\n" % SECRET)
        self.assert_passes(1)
        self.write("docs/clean.md", "one\n%s\n" % SECRET)
        self.assert_fails(2, "docs/clean.md: Foundation/NSSet")

    def test_lines_that_look_like_a_patch(self):
        self.write("docs/clean.md", "++ b/elsewhere\n@@ -1 +1 @@\n%s\n" % SECRET)
        self.write("docs/old.md", "-- a/x\n%s was here before\n" % SECRET)
        self.commit()
        self.assert_fails(2, "docs/clean.md: Foundation/NSSet")
        self.assertEqual(self.read(CHANGE), "'docs/clean.md':3: '%s'\n" % SECRET)

    def test_files_of_every_kind(self):
        self.write("docs/binary.dat", b"\0\xff\n" + SECRET.encode() + b"\0\n")
        self.write(".gitattributes", "*.dat binary\n")
        os.symlink("nowhere/" + SECRET, os.path.join(self.wt, "docs", "link"))
        self.write("docs/a b.md", SECRET + "\n")
        self.write("docs/t\t\"q\"\né.md", SECRET)
        expected = ["docs/a b.md: Foundation/NSSet", "docs/binary.dat: Foundation/NSSet", "docs/link: Foundation/NSSet",
                    "'docs/t\\t\"q\"\\n\\xe9.md': Foundation/NSSet"]
        self.assert_fails(5, *expected)
        self.commit()
        self.assert_fails(5, *expected)

    def test_a_file_of_an_unfinished_merge_is_read(self):
        for branch, text in (("item/x", SECRET), ("main", "main")):
            self.git("checkout", "-q", branch)
            self.write("docs/clean.md", text + "\n")
            self.commit()
        self.git("checkout", "-q", "item/x")
        merged = subprocess.run(["git", "-C", self.wt, "merge", "main"], capture_output=True)
        self.assertNotEqual(merged.returncode, 0)
        self.assertIn("UU docs/clean.md", self.git("status", "--porcelain"))
        self.assert_fails(1, "docs/clean.md: Foundation/NSSet")

    def test_a_path_that_names_a_probe_is_not_printed(self):
        self.write("docs/%s.md" % SECRET, OTHER + "\n")
        self.assert_fails(1, "a path that itself names a holdout probe: Foundation/NSArray")
        self.assertEqual(self.read(CHANGE), "'docs/%s.md':1: '%s'\n" % (SECRET, OTHER))

    def test_a_quoted_path_gives_only_an_area_the_holdout_has(self):
        self.write("docs/a.md", quoted("foundation", "nsset", "gone.swift") + "\n")
        self.write("docs/b.md", quoted("Foundation", SECRET + "x", "b", below="goldens/_holdout") + "\n")
        self.assert_fails(2, "docs/a.md: Foundation/NSSet", "docs/b.md: no area of the holdout")

    def test_the_file_an_earlier_run_left_is_replaced_or_removed(self):
        self.write("docs/a.md", SECRET + "\n")
        self.assert_fails(1, "docs/a.md: Foundation/NSSet")
        self.write("docs/a.md", OTHER + "\n")
        self.assert_fails(1, "docs/a.md: Foundation/NSArray")
        self.assertEqual(self.read(CHANGE), "'docs/a.md':1: '%s'\n" % OTHER)
        self.assertEqual(self.git("status", "--porcelain", "--untracked-files=all"), "?? docs/a.md\n")
        self.write("docs/a.md", "x\n")
        self.assert_passes(1)
        target = os.path.join(self.wt, "docs", "a.md")
        os.symlink(target, os.path.join(self.wt, CHANGE))
        self.write("docs/b.md", SECRET + "\n")
        self.assert_fails(2, "docs/b.md: Foundation/NSSet")
        self.assertEqual(self.read("docs/a.md"), "x\n")
        self.assertFalse(os.path.islink(os.path.join(self.wt, CHANGE)))

    def test_a_change_of_200_files_is_answered_in_under_5_seconds(self):
        for n in range(5000):
            self.write(quoted("Foundation", "NSSet", "scratch_many_%d.swift" % n), "// probe\n")
        self.commit()
        self.git("branch", "-f", "main", "HEAD")
        text = "    let value = compare(left: first[index], right: second[index]) // a line of source\n" * 300
        for n in range(200):
            self.write("src/f%d.swift" % n, text + ("scratch_many_4999\n" if n == 7 else ""))
        self.commit()
        began = time.monotonic()
        self.assert_fails(200, "src/f7.swift: Foundation/NSSet")
        self.assertLess(time.monotonic() - began, 5)  # limit: asserts how fast it answers


class TheDefinitionTest(Case):
    def test_the_check_and_findings_holdout_read_one_text_alike(self):
        texts = {
            SECRET: True, SECRET.upper(): True, SECRET + ".json": True, "Foundation/NSSet/%s" % SECRET: True, ODD: True,
            SECRET + "x": False, "x" + SECRET: False, "_" + SECRET: False, SECRET + "1": False, ODD + "s": False,
            TWIN: False, TWIN.upper(): False, quoted("Foundation", "NSSet", TWIN + ".swift"): True,
            quoted("A", "B", "c"): True, quoted("A", "B", "c").upper(): True, quoted("A", "B", "c", below=GOLDENS): True,
            quoted("A", "B"): False, quoted("A", "B", ".c"): False, quoted("<Module>", "<Area>", "<name>.swift"): False, "plain words": False,
        }
        script = os.path.join(HARNESS, "findings-holdout")
        findings = load(script)
        for text, expected in texts.items():
            with self.subTest(text=text):
                self.write("docs/a.md", text + "\n")
                self.assertEqual(self.run_check().returncode, 1 if expected else 0)
                self.write(findings.FINDINGS, json.dumps([{"problem": text}]))
                ran = subprocess.run([script, findings.digest(findings.canonical([{"problem": text}]))], cwd=self.wt, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(ran.returncode, 0, ran.stderr)
                self.assertEqual(json.loads(ran.stdout)["holdout"], [0] if expected else [])
        self.assertIs(findings.HoldoutNames, load(SCRIPT).HoldoutNames)


class TheTreeTest(Case):
    def test_every_file_git_lists_is_counted(self):
        self.write("docs/a.md", "%s\nx\n%s %s\n%s\n" % (SECRET, SECRET, OTHER, SECRET))
        self.write("docs/ignored.pyc", SECRET + "\n")
        os.remove(os.path.join(self.wt, "docs", "clean.md"))
        ran = self.run_check("--tree")
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        listed = set(self.git("ls-files", "--cached", "--others", "--exclude-standard").splitlines())
        outside = [path for path in listed if not path.startswith((SEALED + "/", GOLDENS + "/"))]
        self.assertEqual(ran.stdout.splitlines(), [
            "3 docs/a.md: Foundation/NSArray, Foundation/NSSet", "1 docs/old.md: Foundation/NSSet",
            "holdout-names-check: 2 of the %d files git lists name a holdout probe; which, and where: %s" % (len(outside), TREE)])
        self.assertEqual(len(self.read(TREE).splitlines()), 4)
        self.assertFalse(self.there(CHANGE))

    def test_a_tree_without_a_name_leaves_no_file(self):
        self.run_check("--tree")
        self.assertTrue(self.there(TREE))
        self.write("docs/old.md", "one\n")
        ran = self.run_check("--tree")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertRegex(ran.stdout, r"\Aholdout-names-check: 0 of the \d+ files git lists name a holdout probe\n\Z")
        self.assertFalse(self.there(TREE))


class TheCheckCannotRunTest(Case):
    def test_a_bad_command_line(self):
        for argv in (["--all"], ["--tree", "--tree"], [""], ["docs"]):
            with self.subTest(argv=argv):
                self.assert_refused("usage:", *argv)

    def test_outside_a_worktree_or_without_main(self):
        with tempfile.TemporaryDirectory() as outside:
            self.assert_refused("not in a worktree", cwd=outside)
        self.git("branch", "-q", "-D", "main")
        self.assert_refused("git merge-base ended with status 128")

    def test_a_missing_or_odd_probe_directory(self):
        for below in (SEALED, PUBLIC):
            with self.subTest(below=below):
                full = os.path.join(self.wt, below)
                os.rename(full, full + "-moved")
                self.assert_refused("cannot read " + below)
                os.symlink(full + "-moved", full)
                self.assert_refused(below + " is not a directory")
                os.remove(full)
                os.rename(full + "-moved", full)
        os.mkfifo(os.path.join(self.wt, quoted("Foundation", "NSSet", "fifo.swift")))
        self.assert_refused("is not a regular file")

    def test_a_file_of_names_that_cannot_be_replaced(self):
        os.makedirs(os.path.join(self.wt, CHANGE))
        self.assert_refused("cannot run: Is a directory")

    def test_an_untracked_repository_whose_files_git_does_not_list(self):
        for name, said in (("nested", "nested/"), (SECRET, "a path that itself names a holdout probe")):
            with self.subTest(name=name):
                self.git("init", "-q", os.path.join(self.wt, name))
                self.assert_refused("neither a regular file nor a symbolic link: " + said)
                shutil.rmtree(os.path.join(self.wt, name))


class MakeCheckRunsItTest(unittest.TestCase):
    def test_it_is_a_lint_of_every_run(self):
        self.assertIn("harness/holdout-names-check", load(os.path.join(ROOT, "tools", "check")).LINT)


if __name__ == "__main__":
    unittest.main()
