#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The tests that run .claude/hooks/pretool.py leave the event record of the checkout and of the item
that runs them as it was: a worker's refusals are recorded there, the ones a test provokes are not."""

import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TESTS = Path(__file__).resolve().parent
sys.path.insert(0, str(TESTS.parent))

from hang_limit import HANG_LIMIT

ITEM = "harness/hook-state-witness"
# One or more tests for each way harness/tests reaches the hook: directly, through codex.py, through
# the stand-in agent of a scratch flow and through harness/agent-run.
HOOK_TESTS = (
    "test_app_recording.Guard",
    "test_findings_holdout.TheReviewerWritesTheFindingsByItsWriteToolTest",
    "test_findings_holdout.WorkflowsKeepHoldoutNamesFromTheImplementerTest.test_findings_without_a_holdout_name_reach_the_implementer",
    "test_dispatch.CodexHookTest",
    "test_dispatch.StartRebaseTest.test_land_after_check_releases_main_lock_before_asking_the_owner",
    "test_dispatch.FixConflictTest.test_work_hook_refusal_hands_rule_back_and_lands_after_work",
    "test_dispatch.DispatcherWatchTest.test_rebase_refusal_ends_with_one_admitted_command_on_named_assigned_path",
    "test_long_run.CodexSessionCheckTest.test_sandbox_preflight_requires_the_detached_run_to_survive",
)


class HookStateTest(unittest.TestCase):
    def test_hook_tests_leave_a_workers_event_record_as_it_was(self):
        with tempfile.TemporaryDirectory() as state:
            events = Path(state, "dispatch", "events.jsonl")
            events.parent.mkdir()
            before = b'{"event": "earlier"}\n'
            env = dict(os.environ, NASHI_AGENT_SESSION="1", NASHI_ITEM=ITEM, NASHI_STATE_DIR=state)
            # A process for each module: some drop a variable of the environment when imported.
            for module in dict.fromkeys(name.partition(".")[0] for name in HOOK_TESTS):
                with self.subTest(module=module):
                    names = [name for name in HOOK_TESTS if name.partition(".")[0] == module]
                    events.write_bytes(before)
                    ran = subprocess.run([sys.executable, "-B", "-m", "unittest", *names], cwd=TESTS, env=env,
                                         capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertEqual(ran.returncode, 0, ran.stdout + ran.stderr)
                    self.assertTrue(ran.stderr.endswith("\nOK\n"), ran.stderr)  # no test was skipped
                    self.assertEqual(events.read_bytes(), before)
        # A hook given no state directory records in its checkout's.
        checkout = TESTS.parent / "state" / "dispatch" / "events.jsonl"
        if checkout.exists():
            self.assertNotIn(ITEM.encode(), checkout.read_bytes())


if __name__ == "__main__":
    unittest.main()
