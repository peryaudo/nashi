#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The commit hook and the range check use only synthetic declaration fixtures."""
import os
import shutil
import subprocess
import sys
import unittest

import test_private_text as fixture


class PrivateDeclarations(unittest.TestCase):
    setUp = fixture.CommitTests.setUp
    git = fixture.CommitTests.git
    commit = fixture.CommitTests.commit
    name = "LanternKeeperView"
    reason = "a declaration of the private app"

    def assert_refusal(self, place, line, **kwargs):
        code, error = self.commit(**kwargs)
        self.assertEqual(code, 1)
        self.assertIn(f"private-text: {place}: lines {line}: {self.reason}\n", error)
        self.assertNotIn(self.name, error)

    def test_prose(self):
        self.assert_refusal("notes.md", 2, path="notes.md", content=f"Overview\nStart at {self.name}.\n")

    def test_code(self):
        self.assert_refusal("Sources/new.swift", 1, content=f"let view = {self.name}()\n")

    def test_message(self):
        self.assert_refusal("commit message", 3, content="let count = 0\n",
                            message=f"[M14][harness] Add a file\n\nSee {self.name}.\n")

    def test_longer_word_in_content_and_in_main(self):
        fixture.write(self.root, "longer.md", self.name + "Controller\n")
        self.git(self.root, "add", "--", "longer.md")
        self.git(self.root, "commit", "-qm", fixture.SUBJECT, "--", "longer.md")
        self.assertEqual(self.commit(f"Use {self.name}Controller.\n", path="longer-use.md"), (0, ""))
        self.assert_refusal("notes.md", 1, path="notes.md", content=f"Start at {self.name}.\n")

    def test_already_on_main(self):
        fixture.write(self.root, "shared.md", f"The public documentation uses {self.name}.\n")
        self.git(self.root, "add", "--", "shared.md")
        self.git(self.root, "commit", "-qm", fixture.SUBJECT, "--", "shared.md")
        self.assertEqual(self.commit(f"Use {self.name}.\n", path="notes.md"), (0, ""))

    def test_apple_api_on_main(self):
        path = "api-docs/SwiftUI.json"
        fixture.write(self.root, "apps/tiny/src/App/Caption.swift", "struct Text {}\n")
        fixture.write(self.root, path, fixture.api_docs(fixture.entry("Text", "text", kind="struct"), types=[]))
        self.git(self.root, "add", "--", path)
        self.git(self.root, "commit", "-qm", fixture.SUBJECT, "--", path)
        self.assertEqual(self.commit("Use Text in the example.\n", path="notes.md"), (0, ""))

    def test_compound_declaration(self):
        name = "kindleNextLantern"
        fixture.write(self.root, "apps/tiny/src/App/Lighting.swift", f"func {name}() {{}}\n")
        code, error = self.commit(f"Call {name} next.\n", path="notes.md")
        self.assertEqual(code, 1)
        self.assertIn(f"private-text: notes.md: lines 1: {self.reason}\n", error)
        self.assertNotIn(name, error)

    def test_short_single_word_declaration(self):
        self.assertEqual(self.commit("Add a banner here.\n", path="notes.md"), (0, ""))

    def test_no_clone(self):
        shutil.rmtree(os.path.join(self.root, "apps", "tiny", "src"))
        self.assertEqual(self.commit(f"Use {self.name}.\n", path="notes.md"), (0, ""))

    def test_unparseable_source_blocks_hook_and_range(self):
        self.assertEqual(self.commit(f"Use {self.name}.\n", path="old.md", worker=False), (0, ""))
        path = "apps/tiny/src/App/Broken.swift"
        for content in ("struct {{{\n", "struct Candle {}\n".encode("utf-16")):
            with self.subTest(encoding=type(content).__name__):
                fixture.write(self.root, path, content)
                code, error = self.commit(f"Use {self.name}.\n", path="notes.md")
                diagnostic = ("private-text: cannot check the commit: a Swift source of a private app "
                              "cannot be read for its declarations\n")
                self.assertEqual((code, error), (1, diagnostic))
                done = self.check_range()
                self.assertEqual((done.returncode, done.stderr), (2, diagnostic))

    def test_path_keeps_a_shared_word_and_withholds_a_private_word(self):
        fixture.write(self.root, "apps/tiny/src/App/Preferences.swift", "struct PetPreferences {}\n")
        fixture.write(self.root, "shared.md", "Use PetPreferences for the public example.\n")
        self.git(self.root, "add", "--", "shared.md")
        self.git(self.root, "commit", "-qm", fixture.SUBJECT, "--", "shared.md")
        self.assert_refusal("PetPreferences/[withheld].md", 1,
                            path=f"PetPreferences/{self.name}.md", content=f"Use {self.name}.\n")

    def check_range(self):
        return subprocess.run([sys.executable, "-I", "harness/private_text.py", "--range"], cwd=self.work,
                              env=fixture.environment(False), capture_output=True, text=True,
                              timeout=fixture.HANG_LIMIT)

    def test_middle_commit_is_checked_after_removal(self):
        self.assertEqual(self.commit("Overview\n", path="notes.md"), (0, ""))
        self.assertEqual(self.commit(f"Use {self.name}.\n", path="notes.md", worker=False), (0, ""))
        middle = self.git(self.work, "rev-parse", "HEAD").strip()
        self.assertEqual(self.commit("Revised overview\n", path="notes.md"), (0, ""))
        done = self.check_range()
        self.assertEqual(done.returncode, 1)
        self.assertIn(f"private-text: commit {middle}\n", done.stderr)
        self.assertIn(f"private-text: notes.md: lines 1: {self.reason}\n", done.stderr)
        self.assertNotIn(self.name, done.stderr)


if __name__ == "__main__":
    unittest.main()
