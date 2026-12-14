<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landing result, version 1

`harness/land <id>` writes one JSON object on one line. It contains the
`item` ID, `status`, `commit` (short hash on success, otherwise null) and
`phases` (timings when available). Only `merged` exits 0. A reported
failure exits 1. A command failure without a result stops the flow.

For `dirty`, `paths` is a nonempty array of distinct worktree-relative
paths. It includes staged and unstaged changes, both sides of moves and
individual untracked files that Git does not ignore. The boolean
`protected` is true if any path is off limits to the implementer, including
`api-docs/` and paths restricted by the root hook for that item. Holdout
paths stop at the area directory and queue paths at the queue directory.

`harness/flows/fix.py` compares the set of paths across editable dirty
reports from both landing and pre-landing lints (ADR-0122). A new set
goes to the implementer, then back to review. The second consecutive
report of the same set goes to the implementer with a warning that
the previous repair changed nothing. The third stops the run with the
paths in the reason. Protected changes and dirty baseline items stop
immediately with the paths. Invalid reports stop without a retry.
`harness/tests/test_dispatch.py` exercises both sides for area and fix items.

With `NASHI_REBASE_OWNERS=1`, `conflict` carries `pending: true` and
leaves the rebase paused. For a driver refusal, the optional `diagnostics`
object maps each unmerged path to `driver` (the executable basename),
`kind` (`conflict` or `malformed`), and `messages` (all diagnostic lines for
that path). The effective Git merge attribute identifies the driver. The
flow reads the index and resolves the stop through the
[shared owner rules](item-result.md#rebase-owners-adr-0177-adr-0182).
During a flow-owned rebase the Nashi drivers report a malformed side as a
conflict. The flow validates the completed file using the driver command
`--validate <file> <path>`. Exit 0 means the driver reader accepted it,
exit 2 gives a document diagnostic on standard error, and any other
failure is a harness error.
This covers both the initial rebase and the rebase under the main lock.
The command releases the lock before the flow calls any owner. After the rebase completes,
the flow runs the applicable Codex session checks and Review before
retrying the landing checks. Standalone calls
abort the rebase and report `paths` and `protected` with the same redaction
as a dirty report.

If a rebase fails without unmerged paths, `error` carries a `reason`.
The command aborts a rebase it started and reports any failure to inspect
or abort it. If a held branch ref leaves HEAD detached after a successful
abort, the command reattaches HEAD once it verifies the original tip.
The reason includes the exit status and the last 16 lines
and at most 2,048 characters of each output stream. Holdout paths stop
at the area and queue paths at the queue directory, with the rest of
that diagnostic line removed. A rebase found in progress before the
command attempts one is left in place.

The optional `cause` is one of the following. The flow uses it to end
the run `blocked` and sends the reason to the planner.

- `git-lock` for Git reporting a held lock or a ref changed by another writer.
- `rebase-in-progress` for a rebase already under way.
- `merge-driver` for Git reporting an internal merge failure with a
  custom merge driver exit above 128 recorded in its Trace2 events.

Other errors end the run `stuck` with the reason, including failures to
inspect unmerged paths, abort the rebase or restore HEAD. These rules also apply to
[pre-landing lints](preland-lints.md) (ADR-0159).

`judge-changed` gives the affected `paths`. `check-failed` gives the
`output` file. `root-dirty` refers to the root checkout and follows
the retry rule in `harness/item-result.md`. A successful merge may
include a cleanup `warning` or a failed `push` diagnostic.

For `check-failed`, the flow reads [failure units](check-signature.md)
from `output` and checks their [origin](failure-origin.md). Only `item`
units count below. A landing without any follows the retry and `blocked`
rules in [item results](item-result.md). A failure repeats if all units
of the preceding counted check fail again or the set equals any earlier
counted set in this run. Each repair gets a worker step and review,
with a warning on the first repeat. A second consecutive repeat stops
the run as stuck. The eighth counted failure also stops the run, even
when failures keep changing. A conflict preserves the check history.
`judge-changed` stops immediately.

The flow counts the full set of item units before assigning repairs.
Failures of `tools/conform --goldens` and `tools/gen-registry --check`,
and diagnostics against files in the probe or golden trees, go to the
probe author. The flow requests and commits goldens for each area the
author returns before resuming Work. A ratchet failure alone goes to
Work. If the implementer identifies a probe defect, the same probe and
oracle steps follow. Review runs again before the next landing (ADR-0125).
