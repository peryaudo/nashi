<!-- SPDX-License-Identifier: Apache-2.0 -->
# Check signature, version 1

`harness/flows/fix.py` runs `../../harness/check-signature <output file>`
in the item worktree after a failed check or lint run. The file is a
regular UTF-8 file ending in a newline. The command reads the file anew
on every invocation and writes one JSON line on success (exit 0).

```json
{"units":[["tools/build --build-tests"],["tools/license-check","license-check: missing notice"]]}
```

`units` is a nonempty sorted set of distinct arrays of nonempty strings.
Every array starts with the failed command. A second string identifies
one failing probe, area, regression case, test case, suite or lint line.
If the report identifies none, the command alone counts as one unit.
Repeated diagnostics for one unit count once. Each field naming a
holdout probe under the shared `holdout_names.py` rules becomes
`sha256:` followed by the lowercase hexadecimal SHA-256 of its UTF-8
bytes. The flow compares these redacted units. After a landing it also
checks the [failure origin](failure-origin.md) partition against them
before naming units in a repair prompt or planner result.

- `tools/check` prints a `$ <command>` header for each failure and a
  matching `make check: FAILED (status <nonzero>): <command>` line.
  Its final `make check: FAILED: ` list must match those commands in
  order, separated by `; `. Successful output outside these blocks
  contributes no units.
- `harness/preland-lints` prints three `$ <command> (exit <code>)`
  headers, each followed by that command's output. Only exit 1
  contributes units. All other commands must have exited 0.

Missing, unreadable, incomplete or conflicting reports, duplicate
commands, reports without failures and unreadable probe trees give
exit 2 with a diagnostic on stderr and no units. The flow stops on
an invalid answer. `harness/tests/test_dispatch.py` exercises the
command and the flow.
