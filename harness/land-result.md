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

`harness/flows/fix.js` checks the dirty report before passing the paths to
a fresh implementer. Each of the first two editable reports in a run
returns to review on the same attempt (ADR-0106). Protected changes, a
third report or a baseline item without an implementer stop the run with
the paths in the reason. An invalid report stops the run without a retry.
`harness/tests/test_dispatch.py` exercises both sides for area and fix items.

`conflict` carries the conflicting `paths` and a `protected` flag.
`judge-changed` gives the affected `paths`. `check-failed` gives the
`output` file. `root-dirty` refers to the root checkout and follows
the retry rule in `harness/item-result.md`. A successful merge may
include a cleanup `warning` or a failed `push` diagnostic.
