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
goes to a fresh implementer, then back to review. The second consecutive
report of the same set goes to another implementer with a warning that
the previous repair changed nothing. The third stops the run with the
paths in the reason. Protected changes and dirty baseline items stop
immediately with the paths. Invalid reports stop without a retry.
`harness/tests/test_dispatch.py` exercises both sides for area and fix items.

`conflict` carries the conflicting `paths` and a `protected` flag.
`judge-changed` gives the affected `paths`. `check-failed` gives the
`output` file. `root-dirty` refers to the root checkout and follows
the retry rule in `harness/item-result.md`. A successful merge may
include a cleanup `warning` or a failed `push` diagnostic.

For `check-failed`, the flow reads [failure units](check-signature.md)
from `output` and checks their [origin](failure-origin.md). Only `item`
units count below. A landing without any follows the retry and `blocked`
rules in [item results](item-result.md). A failure repeats if all units
of the preceding counted check fail again or the set equals any earlier
counted set in this run. Each repair gets a fresh worker and review,
with a warning on the first repeat. A second consecutive repeat stops
the run as stuck. The eighth counted failure also stops the run, even
when failures keep changing. A conflict preserves the check history.
Protected conflicts and `judge-changed` still stop immediately.

The flow counts the full set of item units before assigning repairs.
Failures of `tools/conform --goldens` and `tools/gen-registry --check`,
and diagnostics against files in the probe or golden trees, go to the
probe author. The flow requests and commits goldens for each area the
author returns before resuming Work. A ratchet failure alone goes to
Work. If the implementer identifies a probe defect, the same probe and
oracle steps follow. Review runs again before the next landing (ADR-0125).
