<!-- SPDX-License-Identifier: Apache-2.0 -->
# Pre-landing lint result, version 1

Before each landing, `harness/flows/fix.py` runs `harness/preland-lints <id>`
from the root checkout. The command requires a clean worktree before it
rebases the item branch onto main. It then uses the rebased worktree's
`tools/check` command list and lint runner.
Start uses `harness/preland-lints --rebase-only <id>` from the root checkout for
kept branches that lack main's tip, and for retries after repair. This mode
uses the same worktree and rebase checks and returns before linting. See the
[flow's Start rules](item-result.md#start-rebase-adr-0175) for conflict routing,
retry timing and branch-tip records.

Both modes print one JSON object on one line. The exit code and `status` must agree.

| Exit | `status` | Other fields and flow action |
| --- | --- | --- |
| 0 | `clean` | Rebase-only mode completed. The flow can proceed. |
| 0 | `passed` | `output` identifies the successful run. Proceed to `harness/land`. |
| 1 | `failed` | At least one lint exited 1 and the rest exited 0 or 1. Apply the repeat rule below before sending `output` to a fresh implementer and reviewing the repair. |
| 1 | `conflict` | After aborting the rebase, report `item`, `paths` and `protected`. Count editable conflicts across Start and landing (ADR-0105 and ADR-0175). |
| 1 | `dirty` | Tracked changes or untracked files stopped the command before rebase and linting. Handle `item`, `paths` and `protected` as in [landing result version 1](land-result.md). |
| 2 | `error` | Report `reason` and, when available, `output`. A lint exit outside 0 and 1 takes precedence over any lint findings. |

Rebase errors use the cleanup, bounded and redacted diagnostics, and
`cause` rules in [landing result version 1](land-result.md). The flow
ends `blocked` for `git-lock`, `rebase-in-progress` or `merge-driver`
and gives the planner the reason. Other errors end `stuck` with the
reason and, when available, the output path.

`output` is the absolute path of a fresh file under the item's `.build/`.
It records each command, exit status and combined standard output and error.
The runner keeps a copy with the step. An absent or invalid result stops the
item as stuck. The two item flows exercise this contract in
`harness/tests/test_dispatch.py`.

For `failed`, compare the [failure units](check-signature.md) with
earlier lint failures in this run (ADR-0122). A report repeats if every
unit of the preceding lint failure remains or the set matches any
earlier lint failure. On the first repeat, tell the fresh implementer
the preceding repair changed nothing of this failure. Two consecutive
repeats end the run stuck. A new failure starts a new streak. Lint
failures never consume the eight failed landings allowed in a run.
An invalid signature stops the run immediately.
