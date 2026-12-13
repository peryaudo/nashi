<!-- SPDX-License-Identifier: Apache-2.0 -->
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
- `blocked` parks the branch for an hour, leaves the line `[ ]` and keeps
  the missing-result count unchanged. The planner receives
  `forPlanner.failures` with the redacted `main` and `varying` arrays from
  [failure origin](failure-origin.md). On a retry, varying units from
  both landings appear once each. Other planner fields are preserved.
- `conflict-limit` means a fourth editable conflict stopped the run
  (ADR-0105). The dispatcher parks the branch, records `requeued` and leaves
  the backlog line and missing-result count unchanged. The next run can
  start after the normal retry hold with a fresh conflict count.

## Repeated failures within one run (ADR-0122)

Each repair gets a fresh worker. On the second occurrence the prompt
says the previous repair changed nothing of that failure. A third
consecutive occurrence ends the run `stuck`. A changed failure starts
a new streak. Review rounds have no limit.

- [Landing](land-result.md) and [pre-landing lints](preland-lints.md)
  keep separate histories of [failure units](check-signature.md).
  A report repeats if it contains all units of the preceding failure
  or equals any set seen earlier for that judge. For a failed landing,
  only `item` units enter this history. Each worker receives the
  output path, its units to repair and a separate list to leave alone.
  Eight landings with `item` failures end the run stuck even when the
  failures keep changing.
- A landing with no `item` failure consumes no attempt and leaves the
  history unchanged. Any `main` failure then ends the run `blocked`.
  For `varying` failures alone the flow retries landing once, including
  pre-landing lints, without another worker. A second consecutive
  landing with only `varying` failures ends the run `blocked`.
- The flow compares nonempty `probeFindings` reports from Work as sets
  of finding strings across the run. As with lint failures, a report
  repeats if it contains the preceding set or matches any earlier set.
  The first repeat warns the probe author. A second consecutive repeat
  stops the run before another probe repair, even if the author returned
  no areas for the oracle.
- Editable `dirty` reports go to the implementer. Compare the exact
  path sets from both commands, ignoring order.
- For each probe missing a golden, compare its [repair key](repair-sources.md).
  For an oracle refusal, compare the two committed probe trees of the
  refused area. After one unchanged repair the next probe author must
  change each named probe, discard it with `tools/conform --discard`
  where allowed, or explain why neither is possible.

Invalid command results, protected edits by an implementer, protected
conflicts or dirty paths, dirty baseline items and `judge-changed` still
stop the run immediately.

Baseline items skip initial implementation and go straight to Review
after probe-only repairs. Explicit code findings, lint failures,
editable conflicts and check failures assigned to Work still go to the
implementer for repair, with instructions to leave `Sources/` alone.
Review runs again before landing.

## Missing results across runs

A missing or mismatched result or an unknown status counts toward the
three-run limit. The dispatcher parks the branch and retries after the
retry hold (five minutes by default). The third such failure marks the
item stuck.
