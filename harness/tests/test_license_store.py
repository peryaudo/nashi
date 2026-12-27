#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The store of tools/license-check, which answers for files git finds as main has them: output
and status are the same with it and without it, and it never answers for what a branch brings."""
import importlib.machinery
import importlib.util
import os
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

sys.dont_write_bytecode = True
TOOL = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "tools", "license-check")


def load():
    loader = importlib.machinery.SourceFileLoader("license_check_for_store_tests", TOOL)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    sys.modules[loader.name] = module
    loader.exec_module(module)
    return module


lc = load()
IDENTITY = {"GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.org", "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.org"}


def on_main(root):
    """Makes what the tree holds its refs/heads/main and returns what puts the index and the ref back."""
    environment = dict({k: v for k, v in os.environ.items() if not k.startswith("GIT_")}, **IDENTITY)

    def git(*arguments, check=True):
        run = subprocess.run(["git", "-C", root] + list(arguments), capture_output=True, env=environment, check=check)
        return None if run.returncode else run.stdout.strip()

    if git("ls-files", check=False) is None:
        return None
    index = os.path.join(root, ".git", "index")
    before = None
    if os.path.exists(index):
        with open(index, "rb") as f:
            before = f.read(), os.stat(index).st_mtime_ns
    head = git("rev-parse", "-q", "--verify", "refs/heads/main", check=False)
    # A repository inside the tree with no commit cannot be added; the rest is.
    git("add", "-A", "--ignore-errors", check=False)
    git("update-ref", "refs/heads/main", git("commit-tree", "-m", "main", git("write-tree").decode()).decode())

    def back():
        git("update-ref", *(["refs/heads/main", head.decode()] if head else ["-d", "refs/heads/main"]))
        if before is None:
            if os.path.exists(index):
                os.remove(index)
        else:
            with open(index, "wb") as f:
                f.write(before[0])
            os.utime(index, ns=(before[1], before[1]))

    return back


def entry_files(directory):
    return sorted(os.path.join(directory, name) for name in os.listdir(directory) if name.endswith(".entries")) if os.path.isdir(directory) else []


def damage(directory):
    """Changes one digit of the SHA-256 of every second entry and cuts the last one short."""
    for path in entry_files(directory):
        with open(path, "rb") as f:
            lines = f.read().split(b"\n")
        for index in range(1, len(lines) - 1, 2):
            check_sum, blob, digest, rest = lines[index].split(b" ", 3)
            lines[index] = b" ".join((check_sum, blob, (b"0" if digest[:1] != b"0" else b"1") + digest[1:], rest))
        with open(path, "wb") as f:
            f.write(b"\n".join(lines[:-2] + [lines[-2][:len(lines[-2]) // 2]]))  # limit: byte slicing for a truncated entry


class Counted:
    """How many files the check read and judged while this was open."""

    def __enter__(self):
        self.count, original = 0, lc.file_facts

        def counted(content):
            self.count += 1
            return original(content)

        self.patcher = mock.patch.object(lc, "file_facts", counted)
        self.patcher.start()
        return self

    def __exit__(self, *exception):
        self.patcher.stop()


def once(name):
    """A patch that lets the function of lc ask git once for each tree while the patch holds."""
    answers, ask = {}, getattr(lc, name)

    def answer(root):
        if root not in answers:
            answers[root] = ask(root)
        return type(answers[root])(answers[root])

    return mock.patch.object(lc, name, answer)


class SelfTestWithStore(lc.SelfTest):
    """Every case of the self-test, with the one part of the check that reads the store,
    apsl_isolation, run without it and then, with the tree as its main, with a store that is empty,
    warm, damaged and of another version of the check. The rest of the check is the same either way."""

    def setUp(self):
        super().setUp()
        holder = tempfile.TemporaryDirectory()
        self.addCleanup(holder.cleanup)
        self.directory = os.path.join(holder.name, "store")
        patcher = mock.patch.object(lc, "apsl_isolation", self.every_way(lc.apsl_isolation))
        patcher.start()
        self.addCleanup(patcher.stop)

    def every_way(self, isolate):
        def answer(root, files, apsl, errors, rows, given, adapted, directory=None):
            def outcome(store):
                found = []
                isolate(root, files, apsl, found, rows, given, adapted, store)
                return found

            back = on_main(root)
            try:  # the tree stays as it is until back(), so git need not be asked for each state
                with once("unchanged_since_main"), Counted() as without:
                    expected = outcome(None)
                    listed = without.count
                    for state in ("empty", "warm", "damaged", "other version"):
                        if state == "damaged":
                            damage(self.directory)
                        with mock.patch.object(lc, "version", (lambda: "f" * 64) if state == "other version" else lc.version):
                            with Counted() as counted:
                                self.assertEqual(outcome(self.directory), expected, state)
                        if state == "warm":  # it did answer for files
                            self.assertLess(counted.count, listed)
            finally:
                if back:
                    back()
                for path in entry_files(self.directory):
                    os.remove(path)
            errors.extend(expected)

        return answer


class Store(lc.SelfTest):
    """The command on a tree whose main holds what each case begins with."""

    def setUp(self):
        super().setUp()
        holder = tempfile.TemporaryDirectory()
        self.addCleanup(holder.cleanup)
        self.directory = os.path.join(holder.name, "store")
        patcher = mock.patch.object(lc, "store_directory", lambda: self.directory)
        patcher.start()
        self.addCleanup(patcher.stop)

    def commit(self):
        """Makes the tree as it stands, violations and all, its main."""
        self.errors()
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.org", "commit", "-qm", "main")
        self.git("update-ref", "refs/heads/main", "HEAD")

    def begin(self):
        self.assertEqual(self.errors(), [])
        self.commit()

    def both(self):
        """What the command prints and ends with, the same with the store as without it."""
        without = self.run_main(["--no-store", "--root", self.root])
        self.assertEqual(self.run_main(["--root", self.root]), without)
        return without

    def violations(self):
        self.write("copied.h", lc.MARKED)
        self.write("spdx.h", "// " + lc.SPDX + "Apache-2.0 WITH LLVM-exception\n")
        self.write("same.m", "int main(void) { return 0; }\n")
        self.write("ThirdParty/objc4/own.h", "// " + lc.SPDX + "Apache-2.0\n")
        self.write("ThirdParty/objc4/llvm.h", lc.NCSA_HEADER)
        self.write("Sources/empty", "")
        self.write("ThirdParty/objc4/empty", "")

    def test_violations_that_main_has_are_reported_alike_from_every_state_of_the_store(self):
        self.violations()
        self.commit()
        with Counted() as without:
            status, out = self.run_main(["--no-store", "--root", self.root])
        self.assertEqual((status, len(out.splitlines())), (1, 5), out)
        self.assertFalse(os.path.exists(self.directory))
        self.assertEqual(self.both(), (status, out))
        with Counted() as warm:
            self.assertEqual(self.both(), (status, out))
        # `both` reads every file once without the store.
        self.assertEqual(warm.count, without.count)
        path, = entry_files(self.directory)
        damage(self.directory)
        self.assertEqual(self.both(), (status, out))
        with Counted() as repaired:
            self.assertEqual(self.both(), (status, out))
        self.assertEqual(repaired.count, without.count)
        for content in (b"", b"another form\n", b"\xff" * 100, lc.STORE_FORM + b"a b c d e f\n\x00\n"):
            with self.subTest(content=content):
                with open(path, "wb") as f:
                    f.write(content)
                self.assertEqual(self.both(), (status, out))
        with mock.patch.object(lc, "version", lambda: "f" * 64):
            self.assertEqual(self.both(), (status, out))
        self.assertEqual(len(entry_files(self.directory)), 2)

    def test_a_store_that_cannot_be_read_or_written_changes_nothing(self):
        self.violations()
        self.commit()
        expected = self.both()
        path, = entry_files(self.directory)
        for kind in ("directory", "fifo", "link"):
            with self.subTest(kind):
                os.remove(path) if not os.path.isdir(path) else os.rmdir(path)
                if kind == "directory":
                    os.mkdir(path)
                elif kind == "fifo":
                    os.mkfifo(path)
                else:
                    os.symlink(self.path("copied.h"), path)
                self.assertEqual(self.both(), expected)
                with open(self.path("copied.h")) as f:
                    self.assertEqual(f.read(), lc.MARKED)
        for directory in (self.path("LICENSE"), "/proc/no-such/store"):
            with self.subTest(directory), mock.patch.object(lc, "store_directory", lambda: directory):
                self.assertEqual(self.both(), expected)

    def falsify(self, *contents):
        """Entries that say these contents hold no mark."""
        kept = lc.Kept(self.directory, lc.version())
        for content in contents:
            encoded = content.encode()
            kept.put(lc.blob_id(encoded, b"0" * 40), ([], None, False, bytes(32)))
        kept.save(set())

    def test_a_false_entry_answers_only_for_what_main_has_unchanged(self):
        self.write("main.h", lc.MARKED)
        self.commit()
        found = (1, "license-check: main.h" + lc.MARKED_ERROR + "\n")
        self.assertEqual(self.both(), found)
        self.falsify(lc.MARKED)
        # The entry is used, so the cases below show that it is not used for them.
        self.assertEqual(self.run_main(["--root", self.root]), (0, ""))
        self.assertEqual(self.run_main(["--no-store", "--root", self.root]), found)

    def test_a_false_entry_hides_nothing_that_a_branch_brings(self):
        clean = "int clean;\n"
        for name in ("changed.h", "staged.h", "assumed.h", "skipped.h", "touched.h", "moved.h", "converted.h"):
            self.write(name, clean + "//" + name + "\n" if name != "touched.h" else " " * len(lc.MARKED))
        self.begin()
        marked = {name: lc.MARKED + "//" + name + "\n" for name in ("new.h", "changed.h", "staged.h", "assumed.h", "skipped.h", "moved.h", "tracked.h")}
        marked["touched.h"] = lc.MARKED
        self.git("update-index", "--assume-unchanged", "assumed.h")
        self.git("update-index", "--skip-worktree", "skipped.h")
        status = os.stat(self.path("touched.h"))
        for name, content in marked.items():
            if name != "moved.h":
                self.write(name, content)
        os.utime(self.path("touched.h"), ns=(status.st_atime_ns, status.st_mtime_ns))  # its size and time as before
        self.git("add", "staged.h", "tracked.h")
        os.remove(self.path("moved.h"))
        self.write("elsewhere/moved.h", marked["moved.h"])
        self.falsify(*marked.values())
        status, out = self.both()
        self.assertEqual(status, 1)
        self.assertEqual(out.splitlines(), ["license-check: %s%s" % (name, lc.MARKED_ERROR) for name in sorted(
            ["elsewhere/moved.h" if name == "moved.h" else name for name in marked])])

    def test_a_file_committed_on_a_branch_is_read(self):
        self.begin()
        self.git("checkout", "-q", "-b", "item")
        self.write("brought.h", lc.MARKED)
        self.git("add", "brought.h")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.org", "commit", "-qm", "item")
        self.falsify(lc.MARKED)
        self.assertEqual(self.both(), (1, "license-check: brought.h" + lc.MARKED_ERROR + "\n"))

    def test_a_converted_file_is_read_and_leaves_no_entry(self):
        stored = "int ident; // $Id$\n"
        self.write("kept.h", stored)
        self.begin()
        trusted = lc.unchanged_since_main(self.root)
        self.assertIn(b"kept.h", trusted)
        for attribute in ("text", "eol=crlf", "ident", "filter=x", "working-tree-encoding=UTF-16", "text=auto", "crlf"):
            with self.subTest(attribute):
                self.write(".gitattributes", "kept.h %s\n" % attribute)
                self.assertNotIn(b"kept.h", lc.unchanged_since_main(self.root))
                self.assertIn(b"LICENSE", lc.unchanged_since_main(self.root))
        for attribute in ("-text", "-diff", "merge=x", "binary"):
            with self.subTest(attribute):
                self.write(".gitattributes", "kept.h %s\n" % attribute)
                self.assertIn(b"kept.h", lc.unchanged_since_main(self.root))
        os.remove(self.path(".gitattributes"))
        for value, used in (("true", False), ("input", False), ("false", True)):
            with self.subTest(autocrlf=value):
                self.git("config", "core.autocrlf", value)
                self.assertEqual(b"kept.h" in lc.unchanged_since_main(self.root), used)

    def test_without_a_main_every_file_is_read(self):
        self.errors()
        self.git("add", "-A")
        self.assertEqual(lc.unchanged_since_main(self.root), {})

    def test_an_entry_holds_no_path_and_no_text_but_the_marks(self):
        self.write("Sources/secretName.swift", "// " + lc.SPDX + "Apache-2.0\nlet secretText = 1\n")
        self.begin()
        self.both()
        path, = entry_files(self.directory)
        with open(path, "rb") as f:
            content = f.read()
        self.assertIn(b"an SPDX line that names `Apache-2.0`", content)
        for word in (b"secret", b"Sources", b".swift", b"runtime"):
            self.assertNotIn(word, content)

    def test_entries_of_versions_long_unused_are_removed(self):
        self.begin()
        os.makedirs(self.directory)
        old = time.time() - (lc.lint_store.STORE_DAYS + 1) * 86400
        for name, age in (("a" * 64 + ".entries", old), (".new-left", old), ("b" * 64 + ".entries", time.time()), ("another", old)):
            with open(os.path.join(self.directory, name), "w"):
                pass
            os.utime(os.path.join(self.directory, name), (age, age))
        self.both()
        self.assertEqual(sorted(os.listdir(self.directory)), sorted(["another", "b" * 64 + ".entries", lc.version() + ".entries"]))

    def test_a_store_over_its_limit_keeps_the_blobs_in_use(self):
        kept = lc.Kept(self.directory, "c" * 64)
        for blob in (b"1" * 40, b"2" * 40, b"3" * 40):
            kept.put(blob, ([], None, False, bytes(32)))
        with mock.patch.object(lc.lint_store, "STORE_ENTRIES_LIMIT", 2):
            kept.save({b"2" * 40})
        self.assertEqual(list(lc.Kept(self.directory, "c" * 64).lines), [b"2" * 40])

    def test_the_version_follows_the_check_and_what_it_loads(self):
        with tempfile.TemporaryDirectory() as scratch:
            module = os.path.join(scratch, "module.py")
            with open(module, "w") as f:
                f.write("one\n")
            with mock.patch.object(lc, "IMPORTED", [("module", module)]):
                first = lc.version()
                self.assertEqual(lc.version(), first)
                with open(module, "w") as f:
                    f.write("two\n")
                self.assertNotEqual(lc.version(), first)
                second = lc.version()
                with mock.patch.object(lc, "__file__", module):
                    self.assertNotEqual(lc.version(), second)
                os.remove(module)
                self.assertIsNone(lc.version())
        self.assertIn("re", dict(lc.IMPORTED))


# The cases of the self-test run once without a store, in the check itself, and once with one.
for name in [name for name in dir(lc.SelfTest) if name.startswith("test_")]:
    setattr(Store, name, None)


def load_tests(loader, tests, pattern):
    suite = unittest.TestSuite()
    suite.addTests(loader.loadTestsFromTestCase(SelfTestWithStore))
    suite.addTests(Store(name) for name in loader.getTestCaseNames(Store) if getattr(Store, name) is not None)
    return suite


if __name__ == "__main__":
    unittest.main()
