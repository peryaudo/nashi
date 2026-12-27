# SPDX-License-Identifier: Apache-2.0
"""Check the task examples as shell calls in both harnesses."""
import json
import os
from pathlib import Path
import runpy
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

HARNESS = Path(__file__).resolve().parents[1]
ROOT = HARNESS.parent
sys.path.insert(0, str(HARNESS))
from hang_limit import HANG_LIMIT
from role_read_forms import GOLDEN, LITERAL_PROGRAM, ORACLE, RECORDING, json_read

agent_run = runpy.run_path(str(HARNESS / "agent-run"))


class RoleReadFormsTests(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        for path in (".claude/hooks/codex.py", ".claude/hooks/pretool.py", "harness/checkout_env.py",
                     "harness/rebase_forms.py", "harness/role_read_forms.py"):
            target = self.root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / path, target)

    def hook(self, hook, role, directory, command):
        if hook == "codex.py":
            command = shlex.join(["cd", "--", str(directory)]) + " && " + command
        event = dict(tool_name="Bash", tool_input={"command": command}, cwd=str(directory),
                     hook_event_name="PreToolUse", agent_type=f"nashi-{role}")
        env = dict(os.environ, CLAUDE_PROJECT_DIR=str(self.root), NASHI_ROLE=role,
                   NASHI_STATE_DIR=str(self.root / "state"))
        for key in ("NASHI_AGENT_SESSION", "NASHI_REBASE_PATHS", "NASHI_ITEM", "NASHI_CODEX_WORKDIR_SAMPLE"):
            env.pop(key, None)
        return subprocess.run(
            [sys.executable, self.root / ".claude/hooks" / hook], env=env, input=json.dumps(event),
            text=True, capture_output=True, timeout=HANG_LIMIT)

    def test_each_task_shows_one_short_set_of_examples_admitted_by_its_hooks(self):
        roles = {p.stem.removeprefix("nashi-") for p in (ROOT / ".claude/agents").glob("nashi-*.md")}
        worker_task = agent_run["worker_task"]
        for role in sorted(roles):
            for item in ("UIKit/Demo", "harness/demo") if role == "implementer" else ("UIKit/Demo",):
                wt = self.root / ".worktrees" / item.replace("/", "_")
                wt.mkdir(parents=True, exist_ok=True)
                directory = self.root if role in {"console", "planner", "reviewer"} else wt
                with patch.dict(worker_task.__globals__, ROOT=str(self.root), item_worktree=lambda: directory):
                    with patch.dict(os.environ):
                        os.environ.pop("NASHI_REBASE_PATHS", None)
                        task = worker_task(role, "Do the task.")
                head, examples = task.split("Read forms (")
                self.assertNotIn("Do the task.", head)
                block, tail = examples.split("\n\n", 1)
                self.assertEqual(tail, "Do the task.")
                self.assertLessEqual(len(block.splitlines()), 15)
                commands = [line[3:-1] for line in block.splitlines() if line.startswith("- `")]
                self.assertEqual(len(commands), 7 if role == "reviewer" else 8)
                self.assertEqual(commands[:3], [json_read(path) for path in (GOLDEN, self.root / ORACLE, RECORDING)])
                # The console has no Codex hook registration.
                for hook in ("pretool.py", "codex.py") if role != "console" else ("pretool.py",):
                    for command in commands:
                        with self.subTest(role=role, item=item, hook=hook, command=command):
                            result = self.hook(hook, role, directory, command)
                            self.assertEqual((result.returncode, result.stderr), (0, ""))

    def test_refusals_keep_the_rule_and_give_the_read_form(self):
        wt = self.root / ".worktrees/UIKit_Demo"
        wt.mkdir(parents=True)
        codex_home = self.root / "codex"
        cases = (
            (f"python3 -c 'print(open(\"{GOLDEN}\").read())'",
             "cat conformance/goldens/<Module>/<Area>/<probe>.json | python3 -c "),
            (f"python3 -c 'print(open(\"{RECORDING}\").read())'", json_read(RECORDING)),
            (f"python3 -c 'open(\"{self.root / ORACLE}\", \"w\")'",
             json_read(self.root / ORACLE)),
            ("git diff main", "git diff main HEAD -- Sources/Foundation/"),
            ("git show main", "git show main:Sources/Foundation/"),
            ("rg SPDX", "rg -n SPDX Sources/Foundation/"),
            ("PROGRAM=printf && $PROGRAM x", LITERAL_PROGRAM),
            ("git commit --dry-run", "git commit --dry-run -- Sources/Foundation/"),
            (f"cat {codex_home}/sessions/result.jsonl", "sed -n '1,80p'"),
        )
        with patch.dict(os.environ, CODEX_HOME=str(codex_home)):
            for command, form in cases:
                for hook in ("pretool.py", "codex.py"):
                    with self.subTest(hook=hook, command=command):
                        result = self.hook(hook, "implementer", wt, command)
                        self.assertEqual(result.returncode, 2, result.stderr)
                        self.assertIn(form, result.stderr)

    def test_reviewer_oracle_refusal_offers_a_read_form(self):
        path = self.root / ORACLE
        for hook in ("pretool.py", "codex.py"):
            with self.subTest(hook=hook):
                result = self.hook(hook, "reviewer", self.root, f"python3 -c 'open(\"{path}\", \"w\")'")
                self.assertEqual(result.returncode, 2, result.stderr)
                self.assertIn(json_read(path), result.stderr)

    def test_recording_example_reads_the_committed_json(self):
        result = subprocess.run(["bash", "-o", "pipefail", "-c", json_read(RECORDING)],
                                cwd=ROOT, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(result.stdout.strip())


if __name__ == "__main__":
    unittest.main()
