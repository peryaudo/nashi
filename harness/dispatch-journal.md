# Dispatcher event journal, version 1

`harness/dispatch_journal.py` appends one UTF-8 JSON object and newline per
event to `dispatch/events.jsonl` under the harness state directory.
Each object has an `event` string and a `t` timestamp with a UTC offset.

Legacy `monitor-hook-rejection` records carry the `session` ID,
the `tool` name, and the `command` when available (the submitted Bash
command, or the tool name for another tool). The unique `rejection_id` identifies one
refusal even when the same session attempts the same command again.

The dispatcher watch in `harness/dispatch_watch.py` uses the rejection ID
as the alarm subject and includes the recorded evidence in the alarm.

Launched sessions record the role, item (null outside an item), tool and
rule message. Worker refusals use the event name `worker-hook-rejection`
and have a unique `rejection_id`. New records include a session ID when
the hook event supplies one. New records can include `command` for
implementers. They omit it when a
holdout rule refused the call or the command names a holdout path.
For roles that may refer to holdout probes by bare name, `command_shape`
contains recognized program names and option spellings, with operands and
option values omitted. An unrecognized program is recorded as
`(other program)`. A rebase refusal may end with an admitted command
to inspect the assigned path. The journal stores the rule message without
this path-specific guidance. A journal write failure leaves the hook's
verdict unchanged.

A refusal that concerns only the form of a Codex call has `"form": true`: a
command that does not begin with `cd` to its directory or leaves it unclear, or
a patch or image path that is not absolute. The hook refuses it as strictly as
any other and says how to write it. The flow and the alarms below pass over it,
so it does not decide how a run ends. A row without the field is no such refusal.

The watch also raises one `worker-hook-rejection-burst` alarm per session
when five worker refusals with the same rule message fall within a rolling
60-second window, including its endpoints. The session ID is the alarm
subject and the first qualifying five refusals are the evidence.

For dispatcher-launched items, a generated `run_id` is passed to the
flow as `NASHI_DISPATCH_RUN_ID` and included in its refusal records and
`item-ended` event. When the item ends stuck or blocked, the watch raises a
`worker-hook-rejection` alarm if the end reason or worker's `unmet` names a
hook refusal, or a refusal from that run matches the end event's `step_id`.
The run ID is the alarm subject. Evidence includes the end event and any
refusals from that step. Earlier refusals remain in the journal.

For an implementer Work step, the flow supplies a unique
`NASHI_WORK_STEP_ID`. The pre-tool hook includes it as `step_id` on
refusals from that step. The flow uses the item, role and step ID to
find the most recent rule message for its one follow-up on `unmet`.
When that step ends the run with an exception, the flow includes the step ID
in its [result](item-result.md). The dispatcher copies it into `item-ended`.

`item-ended` events for results blocked by failing harness tests on main
include `main_test_failures`, an object mapping test commands to the number
of failing units on main. The watch uses these counts for
`main-test-failure-burst` without copying case identifiers into the event.

The dispatcher persists each alarm kind's first evaluation time in
`memory.json` under `alarm_starts`. An alarm needs evidence at or after
that time. A repeated stuck item uses the preceding 24 hours of distinct
stuck runs as context and needs a new stuck end after its last alarm to
notify again. A later landing clears an item alarm based on earlier
evidence.

If several new notifications of the same kind would all use evidence older
than the last `dispatcher-replacing` event, the dispatcher writes one
`dispatcher-alarm-batch-suppressed` event with `kind`, `count`, and the
`replacement` time in Unix seconds. The alarms can appear in status
without sending requests to the planner.
