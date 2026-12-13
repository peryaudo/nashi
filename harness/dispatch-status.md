# Dispatcher status, version 1

`tools/dispatch status --json` writes one JSON object on success. A nonzero
exit means there is no usable snapshot. `tools/profiler` reads this snapshot
without consulting the queue, processes or load itself.

- `dispatcher` has a positive integer `pid` or null when stopped, and a
  boolean `paused` independent of the pid. While running it also has a
  `cgroup` string giving the loop's path from `/proc/<pid>/cgroup` (unified
  hierarchy, then the systemd or memory controller on v1).
- `load` is the object from `tools/load`. It reports `cpu_busy` as a
  percentage, `mem_available_gib` in GiB, the integer count `items` and
  the boolean decision `room`. An empty object means load was unavailable.
- `runs` is an array. Each entry gives the strings `item`, `flow` and
  `phase`, integer elapsed `minutes`, and boolean `alive`. A run can remain
  listed after it ends. `ended_unrecorded` is then true. `last` is the
  last log line, truncated to 200 characters. Missing log text gives empty
  strings for `phase` and `last`.
- `runnable` gives item IDs in queue order. `held` maps IDs to display
  strings in dispatcher local time (`HH:MM`) or `until released`. An item
  can appear in both.
- `stuck` is an array of backlog lines truncated to 240 characters each.
  `planner_inbox` is the integer count of pending entries.
- `events` contains up to ten recent event records. An `item-ended` event
  with status `blocked` means the dispatcher parked the branch and
  held the item for one hour, as for `waiting-for-oracle`. The backlog
  line stays `[ ]` and the missing-result count stays unchanged. The
  [item result](item-result.md) sends the blocking failure units to
  the planner's inbox with holdout names redacted.

The profiler omits the cgroup, events and log lines and sends only the count of stuck
items. Its timestamps record when each attempt finished.
