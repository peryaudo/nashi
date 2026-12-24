#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""harness/record_files.py: the one list of record files, and the check that no build, unit test,
probe or tools/conform reads one (land-result.md; ADR-0340)."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "harness"))
from hang_limit import HANG_LIMIT
import record_files


class ListTests(unittest.TestCase):
    def test_the_list(self):
        for path in ("DECISIONS.md", "THIRD_PARTY_NOTICES.md", "NOTICE", "docs/spec/M/A.md", "docs/api-usage.md",
                     "docs/known-gaps-notes.md"):
            self.assertTrue(record_files.is_record(path), path)
        for path in ("docs/known-gaps.md", "docs/known-gaps/M/A.md", "api-docs/M.json", "Sources/NOTICE",
                     "ThirdParty/objc4/NOTICE", "docs.md", "BACKLOG.md", "NOTES_FOR_HUMAN.md", "conformance/PASSING.txt"):
            self.assertFalse(record_files.is_record(path), path)

    def test_nothing_built_or_judged_in_this_tree_reads_one(self):
        self.assertEqual(record_files.readers(str(ROOT)), [])


class ReaderTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.git("init", "-qb", "main")

    def git(self, *args):
        subprocess.run(["git", "-C", self.root, *args], check=True, capture_output=True, timeout=HANG_LIMIT)

    def readers(self, path, text):
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
        (self.root / path).write_text(text)
        self.git("add", "-A")
        found = record_files.readers(str(self.root))
        (self.root / path).unlink()
        return found

    def test_a_read_by_a_build_a_test_a_probe_or_conform_is_found(self):
        cases = (
            ("Package.swift", 'let text = read("NOTICE")\n'),
            ("Makefile", "check:\n\tcat DECISIONS.md\n"),
            ("Sources/M/a.swift", 'let memo = "docs/spec/M/A.md" // why\n'),
            ("Tests/T/a.py", 'open(ROOT / "docs" / "note.md")\n'),
            ("Tests/T/b.py", 'path = os.path.join(ROOT, "../../THIRD_PARTY_NOTICES.md")\n'),
            ("conformance/probes/M/A/p.swift", 'let url = root.appending(path: "DECISIONS.md")\n'),
            ("tools/conform", '#!/usr/bin/env python3\nopen("docs/api-usage.md")\n'),
            ("tools/comparator/judge.py", 'open(os.path.join(root, "DECISIONS.md"))\n'),
            ("tools/build", "#!/bin/bash\ncp NOTICE out # the notice\n"),
        )
        for path, text in cases:
            with self.subTest(path=path):
                found = self.readers(path, text)
                self.assertEqual(len(found), 1, found)
                self.assertTrue(found[0].startswith(path + ":"), found)

    def test_a_comment_a_known_gap_a_document_and_another_tree_are_no_reader(self):
        cases = (
            ("Sources/M/a.swift", "// docs/spec/M/A.md\n/* NOTICE\n docs/repacker.md */\nlet a = 1 // DECISIONS.md\n"),
            ("Tests/T/a.py", '"""See docs/spec/M/A.md."""\nx = 1  # NOTICE\n'),
            ("tools/build", "#!/bin/bash\ntrue # docs/x.md\n"),
            ("tools/comparator/judge.py", 'GAPS = ("docs", "known-gaps.md")\nopen("docs/known-gaps/M/A.md")\n'),
            ("Sources/M/notes.md", "docs/spec/M/A.md\n"),
            ("harness/land", 'open("DECISIONS.md")\n'),
        )
        for path, text in cases:
            with self.subTest(path=path):
                self.assertEqual(self.readers(path, text), [])

    def test_a_symbolic_link_to_a_record_file_is_a_reader(self):
        (self.root / "Tests").mkdir()
        (self.root / "NOTICE").write_text("notice\n")
        (self.root / "docs").mkdir()
        (self.root / "docs/a.md").write_text("a\n")
        os.symlink("../NOTICE", self.root / "Tests/notice")
        os.symlink("../docs", self.root / "Tests/memos")
        self.git("add", "-A")
        self.assertEqual(record_files.readers(str(self.root)),
                         ["Tests/memos: links to docs", "Tests/notice: links to NOTICE"])

    def test_the_command_fails_on_a_reader_and_on_no_repository(self):
        (self.root / "harness").mkdir()
        shutil.copy2(ROOT / "harness/record_files.py", self.root / "harness")
        (self.root / "Makefile").write_text("check:\n\tcat NOTICE\n")

        def check():
            return subprocess.run([self.root / "harness/record_files.py", "--check"], capture_output=True, text=True,
                                  timeout=HANG_LIMIT, env=dict(os.environ, GIT_CEILING_DIRECTORIES=str(self.root.parent)))

        self.git("add", "-A")
        done = check()
        self.assertEqual(done.returncode, 1, done)
        self.assertIn("record-files: Makefile:2: names NOTICE", done.stdout)
        shutil.rmtree(self.root / ".git")
        done = check()
        self.assertEqual(done.returncode, 3, done)
        self.assertIn("cannot look for readers", done.stderr)


if __name__ == "__main__":
    unittest.main()
