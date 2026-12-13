<!-- SPDX-License-Identifier: Apache-2.0 -->
# Agent step, version 1

`harness/run-flow` invokes `harness/agent-run <role> [--schema <JSON>]`
with the task on stdin. The answer on stdout is one UTF-8 JSON line.
An unstructured answer is a nonblank string. A structured answer must
match the supplied schema. In the fix flow a summary must contain text,
`cappedCommand` is absent or empty when there is no command, and a
probe author's `areas` lists distinct Module/Area names.

Exit 0 supplies an answer. Exit 1 reports no answer and exit 2 reports
bad arguments. Exit 143 reports a stopped session. Exit 75 means every session in the configured batch hit
a usage limit or service overload and the runner has already waited.
The driver repeats the same invocation and task on 75.

For a missing or invalid answer the driver gives that step one fresh
session, adding a sentence identifying the failure just before the
final `ITEM:` line.
Each session leads its own process group. If its leader exits while
descendants are still running, the runner waits for them to exit,
including descendants in separate groups. It then resumes the recorded
Codex session with the observed process exit statuses and item worktree
state, and uses the continued answer. The runner also gives Codex one
continuation for a stopped rebase, merge, cherry-pick or revert that it
finds after a turn without live descendants. There are at most three
continuations in all, sharing the original six-hour cap. A required
continuation that cannot run or supply an answer fails the step.

On a stop signal or cap expiry the runner kills and reaps any remaining
session processes. In `steps.jsonl`, `continuations` lists the session id,
`reason`, and `seconds_waited` for each continuation. `descendant_waits`
lists each wait in seconds, including waits that end without a
continuation. The record includes `terminated_descendants: true` if
cleanup had to kill descendants, and `terminated_session: true` if it
killed the leader.

The driver keeps the worktree and checks protected paths after the runner
exits. For implementer sessions, it checks for a Git operation in progress
or an index lock before comparing paths. Either condition or a protected
change stops the run immediately. Two answer
failures at one step end the run stuck with the role and both causes.
`harness/tests/test_dispatch.py` exercises the runner and driver.
