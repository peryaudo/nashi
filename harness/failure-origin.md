<!-- SPDX-License-Identifier: Apache-2.0 -->
# Failure origin, version 1

After a failed landing, the root checkout's `harness/failure-origin <id>`
reads the item's `.build/check.out`. The flow sets `NASHI_CHECK_OUTPUT`
to the exact path from [landing](land-result.md). Relative paths start
at the item worktree. Each invocation reads the report anew.

Exit 0 gives one JSON object on one line. The three arrays partition the
original [check signature](check-signature.md), including its redaction
of sensitive fields. Each array is sorted and may be empty.

```json
{"item":[["tools/conform --changed Demo","Demo/One/p"]],"main":[["tools/license-check","missing notice"]],"varying":[]}
```

The command checks the item branch and recognizes the commands of
`tools/check` before running them. Each failed command runs once in the
item worktree without a rebase or repair, and once in a new detached
worktree of `refs/heads/main`. Each replay loads and runs that checkout’s
`tools/check` in a separate process using the
[checkout worker protocol, version 1](preland-lints.md#checkout-worker-protocol-version-1).
The command builds main first with
`tools/build --build-tests`, counting that as the replay if the build
itself failed. It repeats a script mode check by inspecting the file.
It removes the temporary worktree even after a failed build. Replay
output stays in memory.

- `varying` means the unit disappeared on the unchanged item, regardless
  of the replay on main.
- `main` means the unit failed again on both trees.
- `item` means it failed again on the item alone.

Only original units count. A command originally reported without details
still fails if its replay names details. If a failed replay loses all
details of a command that originally named units, the comparison is
unavailable. A checkout, build or replay error also makes it unavailable.
In these cases the result includes a nonempty `unavailable` diagnostic,
all units go in `item`, and the flow tells each worker why.

```json
{"item":[["tools/build --build-tests"]],"main":[],"varying":[],"unavailable":"main build failed"}
```

Invalid item or report inputs, including duplicate or unknown commands,
give exit 2 with a diagnostic on stderr and no JSON. The flow rejects
an invalid result or a partition that disagrees with the original
signature. See [item results](item-result.md) for retry and blocking
rules. `harness/tests/test_dispatch.py` exercises both sides.
