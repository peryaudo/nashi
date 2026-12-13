# SPDX-License-Identifier: Apache-2.0
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

HARNESS = Path(__file__).resolve().parents[1]
VALID = "## ADR-0001 — Title\n\n- Purpose: Record the reason.\n"
DIAGNOSTIC = "adr-purpose: DECISIONS.md: expected exactly one nonempty Purpose line in "


class AdrPurposeTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.decisions = self.root / "DECISIONS.md"
        self.other = self.root / "other"
        self.env = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1",
                        GIT_AUTHOR_NAME="Test", GIT_AUTHOR_EMAIL="test@example.invalid",
                        GIT_COMMITTER_NAME="Test", GIT_COMMITTER_EMAIL="test@example.invalid")

    def run_command(self, *args):
        return subprocess.run(args, cwd=self.root, env=self.env, capture_output=True,
                              text=True, timeout=10)

    def git(self, *args):
        result = self.run_command("git", *args)
        self.assertEqual(result.returncode, 0, result.stderr)
        return result.stdout

    def init_repo(self, content):
        self.git("init", "-q", "-b", "main")
        (self.root / "harness").mkdir()
        for name in ("adr-purpose", "commit-main"):
            shutil.copy2(HARNESS / name, self.root / "harness" / name)
        self.decisions.write_text(content, encoding="utf-8")
        self.other.write_text("before\n")
        self.git("add", "--", "harness", "DECISIONS.md", "other")
        self.git("commit", "-qm", "base")

    def assert_result(self, result, status, stderr):
        self.assertEqual((result.returncode, result.stdout, result.stderr), (status, "", stderr))

    def test_purpose_lines(self):
        for body, invalid in (
            ("- Decision: choose this.\n", "ADR-0152"),
            ("- Purpose:\n", "ADR-0152"),
            ("- Purpose: \t\n", "ADR-0152"),
            ("- Purpose: Record this.\n- Purpose: Repeat it.\n", "ADR-0152"),
            ("- Purpose: Record this.\n", None),
        ):
            with self.subTest(body=body):
                self.decisions.write_text(VALID + "\n## ADR-0152 — Title\n" + body, encoding="utf-8")
                result = self.run_command(HARNESS / "adr-purpose")
                if invalid:
                    self.assert_result(result, 1, DIAGNOSTIC + invalid + "\n")
                else:
                    self.assert_result(result, 0, "")

    def test_reports_all_numbers_including_0001(self):
        self.decisions.write_text("## ADR-0001 — First\n## ADR-10000 — Later\n", encoding="utf-8")
        self.assert_result(self.run_command(HARNESS / "adr-purpose"), 1,
                           DIAGNOSTIC + "ADR-0001, ADR-10000\n")

    def test_rejects_bad_inputs(self):
        for name, create in (
            ("missing", lambda: None),
            ("case-only match", lambda: (self.root / "decisions.md").write_text(VALID)),
            ("hidden match", lambda: (self.root / ".DECISIONS.md").write_text(VALID)),
            ("symlink", lambda: self.decisions.symlink_to(self.root / "decisions.md")),
            ("directory", self.decisions.mkdir),
            ("FIFO", lambda: os.mkfifo(self.decisions)),
            ("bad encoding", lambda: self.decisions.write_bytes(b"\xff")),
            ("no headings", lambda: self.decisions.write_text("# Decisions\n")),
            ("malformed heading", lambda: self.decisions.write_text("## ADR-unknown\n")),
            ("duplicate number", lambda: self.decisions.write_text(VALID + VALID)),
        ):
            with self.subTest(name=name), tempfile.TemporaryDirectory() as scratch:
                original = self.root
                self.root = Path(scratch)
                self.decisions = self.root / "DECISIONS.md"
                try:
                    create()
                    result = self.run_command(HARNESS / "adr-purpose")
                    self.assertEqual(result.returncode, 1, result.stderr)
                    self.assertTrue(result.stderr.startswith("adr-purpose: DECISIONS.md: "), result)
                finally:
                    self.root = original
                    self.decisions = original / "DECISIONS.md"

    def test_commit_refusal_preserves_head_index_and_worktree(self):
        self.init_repo(VALID)
        self.other.write_text("staged\n")
        self.git("add", "--", "other")
        self.other.write_text("unstaged\n")
        invalid = "## ADR-0001 — Title\n".encode()
        self.decisions.write_bytes(invalid)
        head = self.git("rev-parse", "HEAD")
        index = (self.root / ".git/index").read_bytes()
        result = self.run_command("harness/commit-main", "./DECISIONS.md", "other", "-m", "bad")
        self.assert_result(result, 1, DIAGNOSTIC + "ADR-0001\n")
        self.assertEqual(self.git("rev-parse", "HEAD"), head)
        self.assertEqual((self.root / ".git/index").read_bytes(), index)
        self.assertEqual(self.decisions.read_bytes(), invalid)
        self.assertEqual(self.other.read_text(), "unstaged\n")

    def test_commit_validates_clean_filtered_content(self):
        self.init_repo(VALID)
        self.git("config", "filter.strip-purpose.clean", "sed '/^- Purpose:/d'")
        (self.root / ".gitattributes").write_text("DECISIONS.md filter=strip-purpose\n")
        result = self.run_command("harness/commit-main", "DECISIONS.md", ".gitattributes", "-m", "bad")
        self.assert_result(result, 1, DIAGNOSTIC + "ADR-0001\n")

    def test_commit_accepts_valid_worktree_content_over_staged_content(self):
        self.init_repo(VALID)
        self.decisions.write_text("## ADR-0001 — Title\n", encoding="utf-8")
        self.git("add", "--", "DECISIONS.md")
        self.decisions.write_text(VALID.replace("reason", "purpose"), encoding="utf-8")
        result = self.run_command("harness/commit-main", "DECISIONS.md", "-m", "valid")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.git("log", "-1", "--format=%s"), "valid\n")
        self.assertEqual(self.git("diff", "HEAD", "--", "DECISIONS.md"), "")

    def test_commit_of_other_paths_leaves_invalid_decisions_unjudged(self):
        self.init_repo("## ADR-0001 — Title\n")
        self.other.write_text("after\n")
        result = self.run_command("harness/commit-main", "other", "-m", "unrelated")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.git("log", "-1", "--format=%s"), "unrelated\n")
        self.assertEqual(self.git("diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD"), "other\n")


if __name__ == "__main__":
    unittest.main()
