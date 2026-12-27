<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landing rows, version 1

`harness/land` keeps one row per invocation in `harness/state/landings.jsonl`
(or in `NASHI_STATE_DIR`). Its ordinary result carries the optional
`landing_row` ID so the flow can attach the validated failure-origin answer
to that invocation. A telemetry write failure leaves the landing result and
exit status alone.

Each line is an independent JSON object.

- `version` (1), `id` (unique call ID), `item`, and `run` (dispatcher run
  ID or the flow run directory when available).
- `start` and `end` are UTC Unix seconds. An interrupted call has a null
  `end` and `observed_end` gives the time recovery observed it, when known.
- `status` is the landing result and `cause` is a protocol label. An
  interrupted call has status `interrupted` and a cause such as `stopped`
  or `process-gone`. Optional `warnings` identifies cleanup or push
  failures. Optional `command_exit` is the exit status of the item command.
- `phases` and `waits` map timing names to elapsed seconds. Each invocation of
  the check also has an entry in `checks` with target, start and end times,
  elapsed seconds, completed check phase timings and an `early` flag when
  known. The row's `early` flag records whether any check ended early.
- `start_sample` and `end_sample` on both a landing and a check give
  `other_checks`, the number of other live landing checks at that
  boundary, and `cpu_busy_15_min`, whole-machine CPU utilization as a
  percentage over the trailing 15 minutes from the profiler. A sample or
  field is null when unavailable. A kept check starts no new check.
- `failures` lists entries with `command`, `unit`, `holdout` and
  `verdict`. Public units use the check-signature fields. Holdout units
  carry only their area in `unit` and a null `command`. Verdicts are
  failure-origin group names, or null when the flow has no verdict.
- `recovered` marks rows published from a pending record by a subsequent
  landing or the dispatcher. `backfilled` marks imports from retained runs.
  Fields that those runs did not record are null or empty. In particular,
  archived shell timings give landing boundaries. They do not give the
  boundaries or processor samples of the individual checks.

The dispatcher imports retained run records once and the report command can
also perform the import. The importer matches landing shell log entries
to numbered step outputs and uses retained check signatures and
failure-origin answers when available. Run-history rotation is independent
of the ledger. Maintenance removes rows 60 days after their end or recorded
observation. Pending records distinguish live calls from stopped or gone
processes by boot and process identity. A recovered call keeps its ID if it
resumes. Check boundaries, final results, and verdict updates are staged atomically
before taking the shared lock. Maintenance publishes these checkpoints and
applies retention under that lock. Abandoned temporary files are ignored,
and invalid staging entries are diagnosed individually.

Run `python3 -B harness/landing_rows.py 2026-12-20 2026-12-27` to print a
JSON report for UTC dates, including the first date and excluding the last.
For each UTC hour with a recorded check completion the report gives counts
by the number of *other* checks running at the start and at the end.
Failed landings in the span are counted once per failed unit and verdict.
