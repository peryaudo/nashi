<!-- SPDX-License-Identifier: Apache-2.0 -->
# Agent step, version 1

`harness/run-flow` invokes `harness/agent-run <role> [--schema <JSON>]`
with the task on stdin. The answer on stdout is one UTF-8 JSON line.
An unstructured answer is a nonblank string. A structured answer must
match the supplied schema. In the fix flow a summary must contain text,
`cappedCommand` is absent or empty when there is no command, and a
probe author's `areas` lists distinct Module/Area names.

Exit 0 supplies an answer. Exit 1 reports no answer and exit 2 reports
bad arguments. Exit 75 means every session in the configured batch hit
a usage limit or service overload and the runner has already waited.
The driver repeats the same invocation and task on 75.

For a missing or invalid answer the driver gives that step one fresh
session, adding a sentence identifying the failure just before the
final `ITEM:` line.
It keeps the worktree and checks protected paths after each implementer
session. A protected change stops the run immediately. Two answer
failures at one step end the run stuck with the role and both causes.
`harness/tests/test_dispatch.py` exercises the runner and driver.
