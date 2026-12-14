# Dispatcher event journal, version 1

`harness/dispatch_journal.py` appends one UTF-8 JSON object and newline per
event to `dispatch/events.jsonl` under the harness state directory.
Each object has an `event` string and a `t` timestamp with a UTC offset.

The pre-tool hook records a `monitor-hook-rejection` for a refused tool
call in a launched monitor session. The event carries the `session` ID,
the `tool` name, and the `command` when available (the submitted Bash
command, or the tool name for another tool). The unique `rejection_id` identifies one
refusal even when the same session attempts the same command again.

The dispatcher watch in `harness/dispatch_watch.py` uses the rejection ID
as the alarm subject and includes the recorded evidence in the alarm.

Launched sessions record the role, item (null outside an item), tool and
rule message. Worker refusals use the event name `worker-hook-rejection`
and have a unique `rejection_id`. New records include a session ID when
the hook event supplies one. New records can include `command` for
implementers, the planner and the harness monitor. They omit it when a
holdout rule refused the call or the command names a holdout path.
Commands from roles that may refer to holdout probes by bare name are
withheld. A journal write failure leaves the hook's verdict unchanged.

For dispatcher-launched items, a generated `run_id` is passed to the
flow as `NASHI_DISPATCH_RUN_ID` and included in its refusal records and
`item-ended` event. The watch raises a `worker-hook-rejection` alarm with
the end event and matching refusals when the item ends stuck or blocked.
The run ID is the alarm subject.

For an implementer Work step, the flow supplies a unique
`NASHI_WORK_STEP_ID`. The pre-tool hook includes it as `step_id` on
refusals from that step. The flow uses the item, role and step ID to
find the most recent rule message for its one follow-up on `unmet`.
