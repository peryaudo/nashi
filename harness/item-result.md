# Item flow result, version 1

`harness/run-flow` prints the result of `area` or `fix` as one JSON object
on one line and writes it to the run's `result.json`. The strings `item`
and `branch` identify the backlog ID and its item branch. The string
`reason` gives the commit on success or explains why the run stopped.
An optional `forPlanner` object goes to the planner's inbox.

`tools/dispatch` matches `item` to the run and records its `status` as follows.

- `landed` closes the backlog line.
- `stuck` parks the branch and marks the line stuck, except that a reason
  starting with `root-dirty` follows the missing-result rule below.
- `waiting-for-oracle` parks the branch for an hour.
- `conflict-limit` means a fourth editable conflict stopped the run
  (ADR-0105). The dispatcher parks the branch, records `requeued` and leaves
  the backlog line and missing-result count unchanged. The next run can
  start after the normal retry hold with a fresh conflict count.

A missing or mismatched result or an unknown status counts toward the
three-run limit. The dispatcher parks the branch and retries after the
retry hold (five minutes by default). The third such failure marks the
item stuck.
