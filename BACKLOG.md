# BACKLOG

Input of `tools/next-work`. One item per line, in priority order:
`- [ ] <kind> <id> [after=<id>,...] -- <one-sentence goal>`; a stuck item is `- [!] ... -- stuck: <reason>`.
Only live work is here: a finished item's line is deleted, and an `after=` id is satisfied once its
line is gone. A completed milestone is one line under "Completed milestones". Other lines are ignored.

## Completed milestones: M0, M1, M2, M3

- M0 Bootstrap: complete 2026-11-23, ADR-0010
- M1 Judges and oracle infrastructure: complete 2026-11-25, ADR-0023
- M2 Toolchain and ObjC runtime: complete 2026-11-28, ADR-0037
- M3 Combine: complete 2026-12-07, ADR-0066

- [ ] fuzz Foundation/fuzz-seeds-100000 after=harness/fuzz-record-only -- The Foundation fuzzer has run seeds 100000 to 199999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 100000 199999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-200000 after=harness/fuzz-record-only -- The Foundation fuzzer has run seeds 200000 to 299999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 200000 299999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-300000 after=harness/fuzz-record-only -- The Foundation fuzzer has run seeds 300000 to 399999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 300000 399999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-400000 after=harness/fuzz-record-only -- The Foundation fuzzer has run seeds 400000 to 499999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 400000 499999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-500000 after=harness/fuzz-record-only -- The Foundation fuzzer has run seeds 500000 to 599999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 500000 599999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-600000 -- The Foundation fuzzer has run seeds 600000 to 699999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 600000 699999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-700000 -- The Foundation fuzzer has run seeds 700000 to 799999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 700000 799999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-800000 -- The Foundation fuzzer has run seeds 800000 to 899999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 800000 899999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-900000 -- The Foundation fuzzer has run seeds 900000 to 999999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 900000 999999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-1000000 -- The Foundation fuzzer has run seeds 1000000 to 1099999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1000000 1099999 --record-only`.
- [ ] fix harness/planner-pause after=harness/console-rename,harness/blocked-hold-released,harness/dispatch-tests-closed -- The planner can stop the starting of items through `BACKLOG.md` (PROMPT.md §4.6 "Planner pause", ADR-0236): `tools/dispatch` and `tools/next-work` read a line `- pause: <reason> review=<ISO-8601 time>`; while it is there no item and no nightly is started, and runs alive, recording, the watch, the harness monitor and the planner go on; at the review time the planner is run with the cause `pause-review`; `tools/dispatch status` and the events show the pause, its reason and its review time; `tools/dispatch resume --planner` makes the dispatcher disregard the line until `BACKLOG.md` next changes, and the human's `tools/dispatch pause` stays a separate hold; a line of that form with no reason, no review time or a time that does not parse is reported in status and as an event and pauses nothing; `.claude/agents/nashi-planner.md` gives the form of the line and says when to write, move and delete it; the status no longer lists a run the planner ended once that item has started or ended again; tests cover a pause with runs alive, the nightly held, the planner run at the review time, the resume that lasts until the file changes, the two holds side by side, and the malformed line, and a cancelled item that later lands leaving no such line in the status.
