# Dispatcher event journal, version 1

`harness/dispatch_journal.py` appends one UTF-8 JSON object and newline per
event to `dispatch/events.jsonl` under the harness state directory.
Each object has an `event` string and a `t` timestamp with a UTC offset.

The pre-tool hook records a `monitor-hook-rejection` for a refused tool
call in a launched monitor session. The event carries the `session` ID,
the `tool` name, and the `command` (the submitted Bash command, or the
tool name for another tool). The unique `rejection_id` identifies one
refusal even when the same session attempts the same command again.

The dispatcher watch in `harness/dispatch_watch.py` uses the rejection ID
as the alarm subject and includes the recorded evidence in the alarm.
