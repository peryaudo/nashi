#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of harness/private_text.py as harness/git-hooks/commit-msg runs it, on a repository of
its own with a small app marked private. Every text of that app is invented here."""
import json
import os
import re
import resource
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.append(os.path.join(REPO, "harness"))
from hang_limit import HANG_LIMIT

COPIED = ("harness/git-hooks/commit-msg", "harness/private_text.py", "harness/scenario_assets.py",
          "harness/declared_names.swift")

APP = """struct LanternKeeperView: View {
    @State private var lanternsLit = 0
    var glowRadius: Double { Double(lanternsLit) * 2.5 }
    func kindle() {
        lanternsLit += 1
    }
}
let banner = "Seventeen paper lanterns drift"
let mountain = "山の上の灯台が光る"
"""
FIRST, SECOND, THIRD = APP.splitlines()[1:4]
QUOTE = "paper lanterns drift"
JAPANESE = "灯台が光る夜"
MIXED = ("残り7灯です", "Lampの明かり", "灯りは 3 個")
NOTES = "灯台が光る夜に\n" + "".join('"%s"\n' % text for text in MIXED)
SYMBOLS = ("灯を点灯中…", "※灯を確認せよ", "朝の灯―夜の灯", "港→灯台まで", "灯りは×③です",
           "彼の“灯”です")
NOTES += "".join('"%s"\n' % text for text in SYMBOLS)
NOTES += "run()  // 丸い石\n"
ON_MAIN = """shared first line of everyone
shared second line of everyone
shared third line of everyone
"""
SUBJECT = "[M14][harness] add a file\n\nIt says what changed.\n"
# The check of private text may use this much processor time, with the processes it starts.
CHECK_SECONDS = 2.0
# The check with work added where it reads the clone: in itself and in a process it starts, each
# less than the bound and both together more.
SLOW_CHECK = """import subprocess, sys, time
sys.path.insert(0, sys.argv[1])
import private_text

BURN = "import time\\nwhile time.process_time() < 1.1: pass"
read = private_text.clone_files

def slow(root):
    subprocess.run([sys.executable, "-I", "-c", BURN], check=True)
    exec(BURN)
    return read(root)

private_text.clone_files = slow
sys.exit(private_text.main(["private_text.py", sys.argv[2]]))
"""


def environment(worker=True):
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "NASHI_"))}
    env.update(GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.com",
               GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.com")
    if worker:
        env.update(NASHI_AGENT_SESSION="1", NASHI_ROLE="implementer")
    return env


def write(root, path, data):
    path = os.path.join(root, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data if isinstance(data, bytes) else data.encode())


def children_cpu_seconds():
    """User and system time of the ended processes this one has waited for, and of theirs."""
    used = resource.getrusage(resource.RUSAGE_CHILDREN)
    return used.ru_utime + used.ru_stime


def assert_check_is_quick(case, argv, root):
    """Runs a check of private text in root: it passes and uses less than CHECK_SECONDS of processor
    time. Waiting for a processor that other work holds does not count."""
    before = children_cpu_seconds()
    done = subprocess.run(argv, cwd=root, env=environment(False), capture_output=True, text=True,
                          timeout=HANG_LIMIT)
    used = children_cpu_seconds() - before
    case.assertEqual((done.returncode, done.stderr), (0, ""))
    case.assertLess(used, CHECK_SECONDS)


class CommitTests(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.scratch)
        self.root = os.path.join(self.scratch, "root")
        os.mkdir(self.root)
        self.git(self.root, "init", "-q", "-b", "main")
        for path in COPIED:
            os.makedirs(os.path.dirname(os.path.join(self.root, path)), exist_ok=True)
            shutil.copy2(os.path.join(REPO, path), os.path.join(self.root, path))
        write(self.root, ".gitignore", "apps/*/src/\n.worktrees/\n")
        write(self.root, "apps/PINS.json", json.dumps({"apps": [{"name": "tiny", "private": True}, {"name": "open"}]}))
        write(self.root, "Sources/shared.txt", ON_MAIN)
        self.git(self.root, "add", "--", ".gitignore", "apps/PINS.json", "Sources/shared.txt", *COPIED)
        self.git(self.root, "commit", "-q", "-m", "base", worker=False)
        self.git(self.root, "config", "core.hooksPath", "harness/git-hooks")
        write(self.root, "apps/tiny/src/App/Lantern.swift", APP)
        write(self.root, "apps/tiny/src/notes.strings", NOTES.encode("utf-16"))
        self.work = os.path.join(self.root, ".worktrees", "item")
        self.git(self.root, "worktree", "add", "-q", "-b", "item", self.work)

    def git(self, where, *args, worker=False):
        return subprocess.run(["git", *args], cwd=where, env=environment(worker), check=True,
                              capture_output=True, text=True).stdout

    def commit(self, content, message=SUBJECT, path="Sources/new.swift", worker=True):
        """Commits content at path in the item worktree; (exit status, stderr). Undoes nothing."""
        write(self.work, path, content)
        self.git(self.work, "add", "--", path)
        head = self.git(self.work, "rev-parse", "HEAD")
        done = subprocess.run(["git", "commit", "-q", "-m", message, "--", path], cwd=self.work,
                              env=environment(worker), capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(self.git(self.work, "rev-parse", "HEAD") != head, done.returncode == 0)
        return done.returncode, done.stderr

    def assertPasses(self, *args, **kwargs):
        status, errors = self.commit(*args, **kwargs)
        self.assertEqual((status, errors), (0, ""))

    def assertRefused(self, place, lines, reason, *args, **kwargs):
        status, errors = self.commit(*args, **kwargs)
        self.assertNotEqual(status, 0)
        self.assertIn("private-text: %s: lines %s: %s\n" % (place, lines, reason), errors)
        for text in (FIRST.strip(), SECOND.strip(), THIRD.strip(), QUOTE, JAPANESE[:6], "灯台", *MIXED, *SYMBOLS):
            self.assertNotIn(text, errors)

    def test_ordinary_code_passes(self):
        self.assertPasses("import Foundation\n\nfunc add(_ a: Int, _ b: Int) -> Int {\n    a + b\n}\n"
                          "let greeting = \"an ordinary sentence of our own\"\n// ふつうの説明の文章です\n")

    def test_three_lines_in_the_apps_order_are_refused(self):
        self.assertRefused("Sources/new.swift", "2-4", "three or more lines in the app's order",
                           "let a = 1\n%s\n%s\n%s\nlet b = 2\n" % (FIRST, SECOND, THIRD))

    def test_indentation_does_not_hide_them(self):
        self.assertRefused("Sources/new.swift", "1-3", "three or more lines in the app's order",
                           "".join("\t\t%s\n" % line.strip() for line in (FIRST, SECOND, THIRD)))

    def test_two_lines_or_three_out_of_order_pass(self):
        self.assertPasses("%s\n%s\n" % (FIRST, SECOND))
        self.assertPasses("%s\n%s\n%s\n" % (FIRST, THIRD, SECOND), path="Sources/other.swift")

    def test_only_added_lines_are_consecutive(self):
        self.assertPasses("%s\n%s\n" % (FIRST, SECOND))
        self.assertPasses("%s\n%s\n%s\n" % (FIRST, SECOND, THIRD))

    def test_lines_in_the_message_are_refused(self):
        self.assertRefused("commit message", "4-6", "three or more lines in the app's order", "let a = 1\n",
                           message=SUBJECT + "%s\n%s\n%s\n" % (FIRST, SECOND, THIRD))

    def test_lines_that_main_holds_do_not_count(self):
        write(self.root, "apps/tiny/src/shared.txt", ON_MAIN)
        self.assertPasses(ON_MAIN)

    def test_lines_that_only_the_bulk_of_main_holds_do_not_count(self):
        write(self.root, "conformance/probes/A/B/p.swift", "%s\n%s\n%s\n" % (FIRST, SECOND, THIRD))
        self.git(self.root, "add", "--", "conformance/probes/A/B/p.swift")
        self.git(self.root, "commit", "-q", "-m", SUBJECT)
        self.assertPasses("%s\n%s\n%s\n" % (FIRST, SECOND, THIRD))

    def test_a_quoted_text_of_twenty_characters_is_refused(self):
        self.assertEqual(len(QUOTE), 20)
        for number, (opening, closing) in enumerate((('"', '"'), ("'", "'"), ("`", "`"), ("“", "”"))):
            with self.subTest(opening):
                self.assertRefused("Sources/q%d" % number, "2", "a quoted text of the app",
                                   "one\nsay %s%s%s\n" % (opening, QUOTE, closing), path="Sources/q%d" % number)

    def test_a_mark_before_a_quoted_text_does_not_hide_it(self):
        lines = ("the app's '%s'", "the lamps' glow: '%s'", "it's the '90s '%s'", 'a 5" lamp says "%s"',
                 'one " mark, then "%s"', "one ` mark, then `%s`", "Tom's note `%s`")
        for number, line in enumerate(lines):
            with self.subTest(line):
                self.assertRefused("Sources/m%d" % number, "1", "a quoted text of the app", line % QUOTE + "\n",
                                   path="Sources/m%d" % number)

    def test_a_mark_before_a_quoted_text_in_the_message_does_not_hide_it(self):
        self.assertRefused("commit message", "4", "a quoted text of the app", "let a = 1\n",
                           message=SUBJECT + "It copies the app's '%s'.\n" % QUOTE)

    def test_a_shorter_or_unquoted_text_passes(self):
        self.assertPasses('say "%s"\n' % QUOTE[1:])
        self.assertPasses("say %s\n" % QUOTE, path="Sources/unquoted.swift")

    def test_a_quoted_text_in_the_message_is_refused(self):
        self.assertRefused("commit message", "4", "a quoted text of the app", "let a = 1\n",
                           message=SUBJECT + 'It copies "%s".\n' % QUOTE)

    def test_a_quoted_text_that_main_holds_passes(self):
        write(self.root, "apps/tiny/src/shared.txt", ON_MAIN)
        self.assertPasses('say "second line of everyone"\n')

    def test_japanese_of_six_characters_is_refused(self):
        self.assertRefused("Sources/new.swift", "1", "Japanese text of the app", "// ここで%sと書く\n" % JAPANESE)

    def test_japanese_in_the_message_is_refused(self):
        self.assertRefused("commit message", "4", "Japanese text of the app", "let a = 1\n",
                           message=SUBJECT + "Adds 灯台が光る夜.\n")

    def test_japanese_mixed_with_digits_latin_letters_or_spaces_is_refused(self):
        for number, text in enumerate(MIXED):
            with self.subTest(text):
                self.assertGreaterEqual(len(text), 6)
                self.assertRefused("Sources/j%d" % number, "1", "Japanese text of the app", 'say("%s")\n' % text,
                                   path="Sources/j%d" % number)

    def test_japanese_with_punctuation_or_symbols_is_refused(self):
        for number, text in enumerate(SYMBOLS):
            with self.subTest(text):
                self.assertGreaterEqual(len(text), 6)
                self.assertRefused("Sources/s%d" % number, "1", "Japanese text of the app", 'say("%s")\n' % text,
                                   path="Sources/s%d" % number)

    def test_code_before_a_short_comment_is_not_part_of_its_text(self):
        self.assertPasses('stop()  // 丸い窓\n')

    def test_japanese_of_five_characters_passes(self):
        self.assertPasses("// %s。\n" % JAPANESE[:5])

    def test_japanese_that_main_holds_passes(self):
        write(self.root, "docs/words.txt", "よく知られた%sの話\n" % JAPANESE)
        self.git(self.root, "add", "--", "docs/words.txt")
        self.git(self.root, "commit", "-q", "-m", SUBJECT)
        self.assertPasses("// %s\n" % JAPANESE)

    def test_without_a_clone_the_check_passes(self):
        shutil.rmtree(os.path.join(self.root, "apps", "tiny", "src"))
        self.assertPasses("%s\n%s\n%s\n// %s\n" % (FIRST, SECOND, THIRD, JAPANESE))

    def test_an_app_that_is_not_private_is_not_compared(self):
        os.rename(os.path.join(self.root, "apps", "tiny"), os.path.join(self.root, "apps", "open"))
        self.assertPasses("%s\n%s\n%s\n" % (FIRST, SECOND, THIRD))

    def test_special_entries_of_the_clone_are_passed_over(self):
        source = os.path.join(self.root, "apps", "tiny", "src")
        os.mkfifo(os.path.join(source, "pipe"))
        os.symlink("nowhere", os.path.join(source, "dangling"))
        write(source, "image.bin", b"\0%s" % QUOTE.encode())
        self.assertPasses("let a = 1\n")

    def test_only_a_workers_commit_is_checked(self):
        self.assertPasses("%s\n%s\n%s\n" % (FIRST, SECOND, THIRD), worker=False)

    def test_a_check_that_cannot_decide_refuses(self):
        write(self.root, "apps/PINS.json", "{")
        status, errors = self.commit("let a = 1\n")
        self.assertNotEqual(status, 0)
        self.assertIn("cannot check the commit: apps/PINS.json cannot be read", errors)

    def test_a_missing_checker_refuses(self):
        os.remove(os.path.join(self.work, "harness", "private_text.py"))
        status, errors = self.commit("let a = 1\n")
        self.assertNotEqual(status, 0)
        self.assertIn("private_text.py", errors)


    def test_a_slow_check_is_over_the_bound(self):
        write(self.work, "message", SUBJECT)
        argv = [sys.executable, "-I", "-c", SLOW_CHECK, os.path.join(REPO, "harness"), "message"]
        with self.assertRaisesRegex(AssertionError, "not less than %s" % CHECK_SECONDS):
            assert_check_is_quick(self, argv, self.work)


class PresentCloneTests(unittest.TestCase):
    def test_the_check_ends_within_two_seconds(self):
        common = subprocess.check_output(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"],
                                         cwd=REPO, env=environment(False), text=True).strip()
        source = os.path.join(os.path.dirname(common), "apps", "fizzlemo-ios", "src")
        if not os.path.isdir(source):
            self.skipTest("there is no clone of the private app")
        with tempfile.TemporaryDirectory() as scratch:
            root = os.path.join(scratch, "root")

            def git(*args, **kwargs):
                return subprocess.run(["git", *args], env=environment(False), check=True,
                                      capture_output=True, **kwargs).stdout.decode().strip()

            git("clone", "-q", "--shared", "--no-checkout", common, root)
            git("update-ref", "--no-deref", "HEAD", git("rev-parse", "refs/remotes/origin/main", cwd=root), cwd=root)
            git("update-ref", "refs/heads/main", "HEAD", cwd=root)
            git("read-tree", "HEAD", cwd=root)
            os.makedirs(os.path.join(root, "apps", "fizzlemo-ios"))
            os.symlink(source, os.path.join(root, "apps", "fizzlemo-ios", "src"))
            code = "".join("import SwiftUI\n\nstruct Panel%d: View {\n    var body: some View {\n"
                           "        VStack {\n            Text(verbatim: \"panel %d\")\n        }\n    }\n}\n" % (n, n)
                           for n in range(40))
            blob = git("hash-object", "-w", "--stdin", input=code.encode(), cwd=root)
            git("update-index", "--add", "--cacheinfo", "100644,%s,Sources/Panels.swift" % blob, cwd=root)
            write(scratch, "message", SUBJECT)
            assert_check_is_quick(self, [sys.executable, "-I", os.path.join(REPO, "harness", "private_text.py"),
                                         os.path.join(scratch, "message")], root)


# Names of an invented Apple module; the invented app's strings quote every one of them.
MEMBER = "PaperMoon.tiltTheOrbit(by:)"
PROPERTY = "PaperMoon.orbitTiltInDegrees"
NESTED = "PaperMoon.Phase.waningCrescentShare"
OWN = "LanternGrove.kindleEveryLantern()"
UNFORMED = ("tiltTheOrbitOfMoon(by:)", "PaperMoon.tiltTheOrbit(by: Int)", "PaperMoon tilt.theOrbit")
LONGER = "call PaperMoon.tiltTheOrbit(by:) twice"
PAGES = "https://developer.apple.com/documentation/swiftui/"
MOON_APP = "".join('let text%d = "%s"\n' % (n, text) for n, text in enumerate(
    (MEMBER, PROPERTY, NESTED, OWN, LONGER, *UNFORMED)))


def entry(name, page, **fields):
    return dict({"name": name, "kind": "func", "url": PAGES + page}, **fields)


MOON_TYPES = [entry("PaperMoon", "papermoon"), entry("PaperMoon.Phase", "papermoon/phase")]
MOON_ENTRY = entry(MEMBER, "papermoon/tilttheorbit(by:)-5dwxf")


def api_docs(*entries, module="SwiftUI", types=MOON_TYPES):
    return json.dumps({"module": module, "symbols": [*types, *entries]}, indent=2) + "\n"


class AppleMemberNameTests(unittest.TestCase):
    API = "api-docs/SwiftUI.json"
    MEMO = "docs/spec/SwiftUI/Moon.md"
    git = CommitTests.git

    def setUp(self):
        CommitTests.setUp(self)
        shutil.copy2(os.path.join(REPO, "harness", "declared_names.swift"), os.path.join(self.work, "harness"))
        self.source = os.path.join(self.root, "apps", "tiny", "src")
        write(self.source, "App/Moon.swift", MOON_APP)

    def commit(self, files, message=SUBJECT, role="implementer"):
        """Commits the files {path: content} together in the item worktree; (exit status, stderr)."""
        for path, content in files.items():
            write(self.work, path, content)
        self.git(self.work, "add", "--", *files)
        head = self.git(self.work, "rev-parse", "HEAD")
        done = subprocess.run(["git", "commit", "-q", "-m", message, "--", *files], cwd=self.work,
                              env=dict(environment(), NASHI_ROLE=role), capture_output=True, text=True,
                              timeout=HANG_LIMIT)
        self.assertEqual(self.git(self.work, "rev-parse", "HEAD") != head, done.returncode == 0)
        return done.returncode, done.stderr

    def assertFree(self, files):
        self.assertEqual(self.commit(files), (0, ""))

    def assertRefused(self, place, files, **kwargs):
        status, errors = self.commit(files, **kwargs)
        self.assertNotEqual(status, 0)
        self.assertRegex(errors, "private-text: %s: lines [0-9, -]+: a quoted text of the app\n" % re.escape(place))
        for text in (MEMBER, PROPERTY, NESTED, OWN, LONGER, *UNFORMED, "tiltTheOrbit", "PaperMoon"):
            self.assertNotIn(text, errors)
        return errors

    def assertEntryRefused(self, text, **kwargs):
        self.assertRefused(self.API, {self.API: text}, **kwargs)

    def test_the_name_passes_in_its_entry_and_its_documents(self):
        docs = api_docs(MOON_ENTRY, entry(PROPERTY, "papermoon/orbittiltindegrees"),
                        entry(NESTED, "papermoon/phase/waningcrescentshare"))
        self.assertFree({self.API: docs,
                         self.MEMO: "`%s` tilts; see “%s” and \"%s\".\n" % (MEMBER, PROPERTY, NESTED),
                         "docs/known-gaps/SwiftUI/Moon.md": "- `%s` traps.\n" % MEMBER})

    def test_the_name_passes_in_a_document_of_a_later_commit(self):
        self.assertFree({self.API: api_docs(MOON_ENTRY)})
        self.assertFree({self.MEMO: "`%s`\n" % MEMBER})

    def test_a_document_without_an_entry_is_refused(self):
        self.assertRefused(self.MEMO, {self.MEMO: "`%s`\n" % MEMBER})

    def test_text_that_is_not_a_type_and_a_member_is_refused(self):
        for name in UNFORMED:
            with self.subTest(name):
                page = name.replace(".", "/").lower()
                types = MOON_TYPES + [entry(name.split("(")[0].rpartition(".")[0], "papermoon")]
                self.assertEntryRefused(api_docs(entry(name, page), types=types))

    def test_an_entry_whose_page_does_not_spell_it_is_refused(self):
        pages = ("papermoon/tilttheorbit", "papermoon/tiltTheOrbit(by:)", "othermoon/tilttheorbit(by:)",
                 "papermoon/tilttheorbit(by:)-swift.method", "papermoon/tilttheorbit(by:)/more")
        urls = [PAGES + page for page in pages]
        urls += ["https://developer.apple.com/documentation/uikit/papermoon/tilttheorbit(by:)",
                 "https://example.com/documentation/swiftui/papermoon/tilttheorbit(by:)", None]
        for url in urls:
            with self.subTest(url):
                self.assertEntryRefused(api_docs(dict(MOON_ENTRY, url=url)))

    def test_a_type_without_a_page_of_its_own_is_refused(self):
        for types in ([], [entry("PaperMoon", "papermoon/phase")], [entry("PaperMoon:Sendable", "papermoon")]):
            with self.subTest(types=types):
                self.assertEntryRefused(api_docs(MOON_ENTRY, types=types))

    def test_a_declared_type_or_member_is_refused(self):
        declarations = (
            "struct PaperMoon {}", "typealias PaperMoon = Int", "func tiltTheOrbit() {}",
            "extension Text { private func tiltTheOrbit(by x: Int) {} }", "var tiltTheOrbit = 1",
            "enum E { case tiltTheOrbit }", "class `tiltTheOrbit` {}",
            "#if os(iOS)\nfunc tiltTheOrbit() {}\n#endif", "#if false\n#else\nstruct PaperMoon {}\n#endif",
            "func f(_ x: Int?) { if case let .some(tiltTheOrbit) = x { _ = tiltTheOrbit } }",
            "func f() { let (a, tiltTheOrbit) = (1, 2) }")
        for declaration in declarations:
            with self.subTest(declaration):
                write(self.source, "App/Declared.swift", declaration + "\n")
                self.assertEntryRefused(api_docs(MOON_ENTRY))

    def test_a_mention_that_declares_nothing_leaves_the_name_free(self):
        write(self.source, "App/Uses.swift", "extension PaperMoon { func use() { tiltTheOrbit(by: 1) } }\n")
        self.assertFree({self.API: api_docs(MOON_ENTRY)})

    def test_a_name_of_the_apps_own_with_a_made_up_page_is_refused(self):
        write(self.source, "App/Grove.swift", "final class LanternGrove {\n"
                                              "    func kindleEveryLantern() {}\n}\n")
        types = [entry("LanternGrove", "lanterngrove")]
        self.assertEntryRefused(api_docs(entry(OWN, "lanterngrove/kindleeverylantern()"), types=types))

    def test_a_name_of_the_apps_own_declared_in_another_language_is_refused(self):
        types = [entry("LanternGrove", "lanterngrove")]
        docs = api_docs(entry(OWN, "lanterngrove/kindleeverylantern()"), types=types)
        script = "class LanternGrove {\n  kindleEveryLantern() {}\n}\n"
        cases = {"grove.ts": script, "grove.js": script.encode("utf-16"), "grove": "#!/bin/sh\n" + script,
                 "grove.py": "class LanternGrove:\n    def kindleEveryLantern(self): pass\n",
                 "grove.sql": "CREATE FUNCTION kindleEveryLantern() RETURNS int;\n",
                 "grove.json": '{"kindleEveryLantern": {}}\n'}
        for name, content in cases.items():
            with self.subTest(name):
                write(self.source, "server/" + name, content)
                self.assertEntryRefused(docs)
                os.remove(os.path.join(self.source, "server", name))
        self.assertFree({self.API: docs})

    def test_an_asset_set_declares_the_member_named_after_it(self):
        for number, directory in enumerate(("tilt-the-orbit.colorset", "TiltTheOrbitImage.imageset")):
            with self.subTest(directory):
                path = os.path.join(self.source, "Assets%d.xcassets" % number, directory)
                os.makedirs(path)
                self.assertEntryRefused(api_docs(MOON_ENTRY))
                os.rmdir(path)

    def test_prose_and_media_declare_nothing(self):
        write(self.source, "README.md", "PaperMoon has tiltTheOrbit.\n")
        write(self.source, "moon.png", b"\0tiltTheOrbit")
        write(self.source, ".DS_Store", b"\0\1")
        self.assertFree({self.API: api_docs(MOON_ENTRY)})

    def test_a_source_that_cannot_be_read_frees_nothing(self):
        cases = {
            "syntax": lambda path: write(path, "Bad.swift", "struct {{{\n"),
            "encoding": lambda path: write(path, "Bad.swift", b"let a = \"\xff\"\n"),
            "other language": lambda path: write(path, "Bridge.h", "void f(void);\n"),
            "link out": lambda path: os.symlink("/nowhere/x.swift", os.path.join(path, "Out.swift")),
            "fifo": lambda path: os.mkfifo(os.path.join(path, "Pipe.swift")),
            "binary": lambda path: write(path, "lib.a", b"\0\1\2"),
            "data model": lambda path: os.mkdir(os.path.join(path, "Store.xcdatamodeld")),
            "intents": lambda path: write(path, "Ask.intentdefinition", "<plist/>\n"),
            "script link out": lambda path: os.symlink("/nowhere/x.ts", os.path.join(path, "out.ts")),
        }
        for number, (case, make) in enumerate(cases.items()):
            with self.subTest(case):
                directory = os.path.join(self.source, "case%d" % number)
                os.mkdir(directory)
                make(directory)
                errors = self.assertRefused(self.API, {self.API: api_docs(MOON_ENTRY)})
                self.assertIn("private-text: no Apple name is free", errors)
                shutil.rmtree(directory)

    def test_an_api_docs_file_that_cannot_be_parsed_frees_nothing(self):
        good = api_docs(MOON_ENTRY)
        cases = {"no JSON": good + "}", "a key twice": good.replace('"module"', '"module": "SwiftUI",\n  "module"'),
                 "another module": api_docs(MOON_ENTRY, module="UIKit"),
                 "no list": json.dumps({"module": "SwiftUI", "name": MEMBER}, indent=2)}
        for case, text in cases.items():
            with self.subTest(case):
                self.assertRefused(self.MEMO, {self.API: text, self.MEMO: "`%s`\n" % MEMBER})

    def test_the_name_is_refused_elsewhere(self):
        self.assertFree({self.API: api_docs(MOON_ENTRY)})
        for place in ("Sources/moon.swift", "docs/spec/UIKit/Moon.md", "docs/known-gaps/UIKit/Moon.md",
                      "docs/spec/SwiftUI/Moon.txt", "docs/SwiftUI/Moon.md", "api-docs/UIKit.json"):
            with self.subTest(place):
                self.assertRefused(place, {place: '"name": "%s",\n' % MEMBER})
        with self.subTest("BACKLOG.md"):
            self.assertRefused("BACKLOG.md", {"BACKLOG.md": "`%s`\n" % MEMBER}, role="planner")
        with self.subTest("commit message"):
            self.assertRefused("commit message", {"Sources/plain.swift": "let a = 1\n"},
                               message=SUBJECT + "Adds `%s`.\n" % MEMBER)

    def test_another_field_of_the_api_docs_file_is_refused(self):
        self.assertEntryRefused(api_docs(dict(MOON_ENTRY, note=MEMBER)))

    def test_part_of_a_longer_quoted_text_is_refused(self):
        self.assertFree({self.API: api_docs(MOON_ENTRY)})
        for number, line in enumerate(('"%s"' % LONGER, "“use `%s` here”" % MEMBER)):
            with self.subTest(line):
                place = "docs/spec/SwiftUI/Longer%d.md" % number
                self.assertRefused(place, {place: line + "\n"})


if __name__ == "__main__":
    unittest.main()
