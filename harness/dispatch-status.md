# Dispatcher status, version 1

`tools/dispatch status --json` writes one JSON object on success. A nonzero
exit means there is no usable snapshot. `tools/profiler` reads this snapshot
without consulting the queue, processes or load itself.

- `dispatcher` has a positive integer `pid` or null when stopped, and a
  boolean `paused` independent of the pid. A pause with exceptions
  (`tools/dispatch pause --except <id>...`) adds their sorted ids as
  `except`; the planner goes on under it, so `planner_decision` is not
  `paused` then. While running it also has a
  `cgroup` string giving the loop's path from `/proc/<pid>/cgroup` (unified
  hierarchy, then the systemd or memory controller on v1). The loop publishes
  its PID when it acquires the dispatcher lock, before startup checkout
  cleanup. The `dispatcher-started` event follows cleanup, before item adoption
  and the first tick.
- `load` is the object from `tools/load`. It reports `cpu_busy` as a
  percentage, `mem_available_gib` in GiB, the integer count `items`,
  the integer count `waiting` of those that wait for the oracle's answer
  about an area and take no place, `landing_waiting` for landings exempt
  from the full-CPU count, and the boolean decision `room`. An empty object means load was unavailable.
- `deferred` is present while `tools/dispatch defer` keeps the items of a
  milestone and later from starting: `milestone`, and `until` in epoch
  seconds. They stay in the queue, and nothing is asked of the planner for it.
- `usage_limits` is present while a service is at its usage limit: an object
  from `claude` or `codex` to the reason it gave. No item is started
  meanwhile (`harness/agent-step.md`, "Usage limits").
- `runs` is an array. Each entry gives the strings `item`, `flow` and
  `phase`, integer elapsed `minutes`, and boolean `alive`. A run can remain
  listed after it ends. `ended_unrecorded` is then true. `last` is the
  last log line, truncated to 200 characters. Missing log text gives empty
  strings for `phase` and `last`. Once the item driver selects the first
  phase after Start, `start_phase` and `start_reason` give that phase and
  the reason it began there. Live entries include `phase_changes_last_hour`,
  `patch_changed_at` (a Unix timestamp or null before the first observed
  patch-id), and `agent_starts`. Counts come from the run log. If the log
  cannot be read or parsed for activity, all three fields are null and text
  status marks the run's figures unreadable.
  [Item flow result](item-result.md). A live run in Land whose landing waits
  for a clean root checkout has `root_wait`: `since`, a Unix timestamp, and
  `paths`, the dirty paths, from the
  [root wait record](land-result.md#a-dirty-root); or `error` when that record
  cannot be read. Text status shows the wait under the run.
  A live run waiting for [check admission](land-result.md#admission-to-the-landing-check)
  has `check_wait` with `since` (the run log timestamp) and `ahead` (the
  number ahead at the start of the wait). Text status shows the same fields.
  A live run in Land with a live wait ticket has `landing_waiting: true`.
  Text status marks it as taking no full-CPU place. See [priority of item runs](run-priority.md#full-processors).
- `first_rank` is the array of that name of [the queue snapshot](next-work.md),
  present while the backlog has one; [the rank](run-priority.md) says what rests
  on it. Text status lists it. A run entry has `lower_priority: true` if the run
  was started with the lower CPU priority, and text status marks it.
- `runnable` gives item IDs in queue order. `held` maps IDs to display
  strings in dispatcher local time (`HH:MM`) or `until released`. An item
  can appear in both.
- `stuck` is an array of backlog lines truncated to 240 characters each.
  `planner_inbox` is the integer count of pending entries. `planner_results`
  counts the results in that inbox. `planner_batch_due` is the Unix timestamp
  at which the oldest result reaches the batch age, or null with no results.
- `starved` is true when the runnable queue is empty or every runnable item
  is held until released. `planner_decision` gives the current scheduling
  reason. It is `running`, `paused`, `held`, `waiting-for-batch`,
  `nothing-new`, or a start cause listed below. `planner_cause` is the
  running planner's recorded start cause, or null when no live planner
  has a recorded cause. Text status shows it in parentheses after `running`.
- `planner_review_started` is the Unix timestamp of the last daily review
  start, or null before the first review. `planner_review_due` is the Unix
  timestamp of the next review deadline, or null before the first planning
  tick. A failed review's deadline is the end of the planner hold (zero
  if the hold has been cleared). `planner_review_answer` is the last line
  of the latest successful review's answer, or null before one has succeeded.
- `planner_underfilled_since` is the Unix timestamp when the current
  underfilled wait began, or null when no interval is in progress.
  `planner_underfilled_wait` is the required duration in seconds.
- `events` contains up to ten recent event records. An `item-ended` event
  with status `blocked` means the dispatcher parked the branch and
  held the item for one hour, as for `waiting-for-oracle`. The backlog
  line stays `[ ]` and the missing-result count stays unchanged. The
  [item result](item-result.md) sends the blocking failure units to
  the planner's inbox with holdout names redacted.
- `planner_cancellations` contains up to 100 recent `item-cancelled` events
  caused by planner commits under ADR-0232. Each records the item, commit
  and reason. Text status shows these under runs until the item starts
  or ends again.
- The optional `planner_pause` follows [the queue snapshot](next-work.md)
  and adds an `active` boolean for a valid line. The independent human
  hold remains in `dispatcher.paused`. The queue in status lists candidates
  even during a pause.

The commit hook records the planner session as `Nashi-Role: planner`.
Each new item run records the main commit used to read its starting queue.
The dispatcher checks subsequent first-parent backlog transitions before
recording results or starting items. It parks a live run when the planner
marks its line `[!]` with `stuck: planner:` or changes the goal on a queued
line. The stuck line stays in the queue as written. A goal edit clears the
phase checkpoint so the queued item can start from its first phase.

Each inbox entry records its arrival time. On the next eligible tick a human
request takes priority and the planner receives only requests. A dispatcher
alarm also carries the waiting results and stuck lines if it reports
starvation or includes an `item-ended` event for a run with a waiting result.
The inbox records the run ID on the result and the evidence's run IDs on the
alarm request. A successful planner run removes the entries it received.
If the assembled planner task exceeds the UTF-8 byte budget in
[agent-step.md](agent-step.md), the dispatcher saves the complete selected
task in a read-only `planner-task.txt` in the planner's run directory and
sends a short task naming that file. This snapshot excludes later arrivals
and is archived with the run. The inbox acknowledgement remains based on
the entries selected for that start.
When starved, the dispatcher
starts the planner if results are waiting or the committed backlog changed since
the last backlog pass, even while other runs are active. A starvation run gets
all waiting results and stuck lines. A temporary hold still counts as runnable
work. While runnable work exists, the dispatcher hands over all results and
stuck lines together once the oldest result has waited three hours.
Set `NASHI_DISPATCH_PLANNER_BATCH_S`
to override that age in seconds. Results queued before arrival times were
recorded are due immediately. Stuck items stay parked with their `[!]` lines
until the planner decides on them. The failed planner hold applies to every
cause. After requests and before starvation or batch work, the dispatcher starts a
daily review with every waiting result and the stuck lines. It is due 24 hours
after the last review started, or 24 hours after the first planning tick if
there has been no review. The times survive dispatcher restarts.
`NASHI_DISPATCH_PLANNER_REVIEW_S` overrides the interval in seconds. A failed
review retries the same period when the planner hold ends. The `planner-started`
event records `cause` as `request`, `review`, `starved`, `batch` or `underfilled`, along with
the `starved` flag. Text status shows the starvation state, planner decision,
waiting result count, batch due time, last review start, next review due time
and last review answer line.

Under ADR-0235, the `underfilled` cause is due after 30 continuous minutes
of starvation while `tools/load` reports room, with or without live runs.
A completed underfilled run that leaves the committed backlog unchanged
restarts the wait at twice its previous duration. Any committed backlog
change sets the wait back to 30 minutes and keeps its start, so a landing
that leaves nothing runnable does not delay the run. The count starts anew
only when something becomes runnable, the room is gone, the dispatcher is
paused or a planner run has ended. A failure to read the load or the backlog
also clears the start. The dispatcher persists the start and duration across
restarts, and reports both in text and JSON status.

A valid planner pause stops new items, nightly runs and varying confirmations.
Recording, the watch and planner continue. At the deadline
the planner starts with cause `pause-review`, ahead of ordinary planner
causes. The review waits while the human hold or failed planner hold is active
or while a planner session is already running.
A successful review of the same line runs once. Moving the deadline schedules
another review. `tools/dispatch resume --planner` disregards the pause until
the next committed change to `BACKLOG.md`. It leaves the human hold in force.
Transitions emit `planner-pause`, `planner-pause-invalid` or
`planner-pause-cleared` with the corresponding pause details. The override
command emits `planner-resumed` with the backlog revision.

The profiler omits the cgroup, events and log lines and sends only the count of stuck
items. Its timestamps record when each attempt finished.

The `flaky_tests` array lists committed unit-test quarantines. Each entry
has `command`, `case` and `repair`. Text status prints the same tests
with their repair items. Before reading the work queue each tick, the
dispatcher calls `harness/flaky sync` and emits `flaky-listed` with
`tests` and `repair` for each new listing group. It reports a persistent
sync failure once as `flaky-sync-failed` and continues the tick.
After sync, a hold from a varying-only blocked result ends early if all
of its units have listings or landed repairs. The dispatcher records
`item-released` and can start the item that tick. If the resolution check
fails, it records `varying-hold-check-failed` once while the error persists.

For a result blocked by failures also seen on main, the dispatcher
replays the commands for those units in a detached main checkout. It
tries a changed main tip when it has at least 10% free disk space,
`tools/load` reports room, and no recheck is running. It retries an
unchanged tip after five minutes under the same conditions. A successful result
for the current tip releases the hold when every recorded unit clears
the check. A missing or invalid replay result emits `main-recheck-failed`.
The normal one-hour hold expiry still applies.

The dispatcher loop owns these repair lines. The planner may reword
goals and reorder the lines among process items. Every line stays after
the product items and deletion belongs to the loop's repair workflow.

## Flaky probe repairs

- `flaky_probes` lists varying and quarantined areas and their repairs.
  Each row has `area`, `kind` (`varying` or `quarantined`), `repair`
  (the item ID), `line` (the committed backlog line or null), and `state`
  as defined in [failure-origin.md](failure-origin.md). The text status
  labels explained areas and areas awaiting judgment, and reports a missing
  backlog line only for actionable areas.
  Quarantined areas here are those with disagreeing simulator runs.
- An active `varying-confirm` run confirms one observed area on main alongside
  item runs. It is exclusive with the nightly and other confirmations,
  with at most one start per area in six hours.
  `varying-confirm-started` has `areas` and `pid`.
  `varying-confirm-ended` has `areas`, `ok`, and `taken_off` (public probe
  IDs and holdout areas for entries taken off the passing lists).
  Sync puts missing repairs after product work, deferring a landed
  varying repair until confirmation shows whether it is still needed.

## Dispatcher alarms

Every tick, including while paused, the dispatcher compares its events, main's
backlog history and retained run logs. Its JSON status adds `alarms`, an array
of standing alarms. Each has `kind`, `subject` and `evidence`. Text status
prints the same entries. An alarm clears when its condition is absent. The
dispatcher refreshes evidence while the condition stands and remembers each
delivery for the lookback. A returning key within that window requires an
evidence record newer than its last delivery. The dispatcher records each
notification as a `dispatcher-alarm` event, with an
`alarm_id` and the alarm object. It queues that event as a planner request
with `source: "dispatcher-alarm"` and the same `alarm_id`. The planner sees
these requests under “Dispatcher alarms”. Delivery retries after a write
failure. Alarms make no changes to the backlog, run holds or pause state.

The lookback is seven nightly periods, using the records still available in
each source.

- `live-run-prerequisite` reports newly added prerequisites still listed in
  the backlog for a live run. Evidence maps each prerequisite to the commit
  and timestamp that added it. The run continues.
- `repeated-item` reports a closed item queued by a commit outside the
  planner's `[M<n>][backlog]` convention or consecutive landings of an item
  without a planner queue transition between them. Evidence includes the
  landing events and the close and requeue commits when available.
- `repeated-stuck-item` reports an item with at least three stuck
  ends in the preceding 24 hours. Its evidence contains those end
  events.
- `shared-reason` groups current stuck and blocked items by reason, ignoring
  case and repeated whitespace. It compares distinct items sharing a reason
  with 1.5 times the median size of groups for other recent reasons. A single item is
  the baseline before there are other groups to compare.
  `reason-phrase` reports matches from `harness/dispatch-alarm-phrases.txt`
  case-insensitively and includes the reasons and item IDs.
- `worker-hook-rejection` includes the refusal records for an item run
  that ended stuck or blocked. The watch sends it once per run.
  `worker-hook-rejection-burst` reports five refusals with the same rule
  message in one minute and sends one alarm per session.
  `monitor-hook-rejection` reports refusals from legacy journal records.
  These use the [dispatcher event journal](dispatch-journal.md).
- `main-test-failure-burst` reports one alarm per blocked result when
  more than five failing units on main belong to the same Python test
  command under `harness/tests/`. Evidence includes the end event and
  the counts for commands above the threshold.
- `starvation` requires an empty runnable queue or one held until released,
  waiting stuck lines or planner results, and room according to `tools/load`.
  CPU busy must be at most the median measured at recent item starts with room
  and the nearest recorded item worktree count.
  The detector needs that history and does not fire during a pause or disk
  space stop. Evidence includes the load and queue snapshot and the inbox
  numbers and recorded arrival times of waiting results.
- `nightly-uncommitted` compares a completed nightly's start and end events
  with full-run record commits for that date on main. A later completed
  nightly with a matching commit clears the condition. `nightly-status-stale`
  reports a status record when `tools/nightly --due` has continuously found
  the nightly due for longer than one nightly period without a new
  `conformance/STATUS.json` commit on main. The dispatcher persists when it
  first observed the nightly due for that record. A new record or a
  `not due` verdict clears the timer.
- `repeated-landing-patch` reports entry into Land with the patch-id of a
  completed Review when an earlier Land in the same run used that reviewed
  patch-id and `harness/land` exited 1. Evidence includes the run and the
  timestamps of the failed command and the repeated phase entry.
- `repeated-phase-completion` reports the third completion of a phase with
  the same patch-id in a live run. `repeated-phase-return` reports the third
  return to an earlier phase in a live run with no intervening branch-tip
  change or agent step lasting more than ten seconds. A branch-tip change
  includes commits of oracle results. A failed goldens check's return to
  Spec and probes does not count. The watch checks for progress through the
  destination phase before counting the return. Evidence includes the run,
  phases, patch-id, timestamp and branch tip when recorded.
- `live-run-unchanged-patch` reports a live run whose patch-id has stayed
  unchanged for at least two hours. `live-run-agent-starts` reports a live
  run whose agent starts since the current patch-id first appeared exceed
  three times the median total starts of at least five recent runs of the
  same backlog kind that ended before the live run started. The comparison
  uses one as the minimum median. Both require at least two phase changes
  since the patch-id changed and within the last hour. The agent-start alarm
  also requires a return to a phase visited on the same patch-id. Both stay
  quiet in Oracle or during an oracle request and each is delivered once per
  run.
- `slow-Land` and `slow-failure-origin` compare completed or in-progress
  intervals with earlier completed intervals of the same kind and outcome. A Land with a
  complete check timing record is compared with other Lands that reached
  that point. Failure-origin calls are grouped by command exit status. An
  in-progress Land uses Lands with complete check timings, and an in-progress
  failure-origin call uses calls that exited successfully. At least five samples must share the nearest peer count, measured by other
  runs overlapping the start. Once an interval is observed complete, its
  peer count is retained for the rest of the interval's lookback. The alarm
  fires at three times the longest sample duration, recorded in the evidence
  as `typical_seconds`. Evidence identifies the run log, interval and samples.
  A slow interval is identified by its start
  even if it later completes or the comparison samples change.
- `varying-unrecorded` identifies an expected observation from a recent
  failure-origin step whose identity is missing from the flaky ledger.
  Evidence includes the step record and expected row. Both active and
  archived runs are checked. The alarm clears when the row appears or
  the step falls outside the lookback.
