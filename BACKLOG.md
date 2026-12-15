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
- [ ] fix harness/monitor-code-removed -- Nothing of the abolished harness monitor is left in the harness, and what remains behaves as before (ADR-0240): `tools/dispatch` no longer holds the monitor's schedule, memory, record path or status fields, nor the `plan --from harness-monitor` path; `.claude/hooks/pretool.py` holds none of its rules and `tools/hook-test` none of its cases; `tools/profiler` has no row for it, `harness/agent-run` no session handling for it, the settings message of `tools/lint-integrity` does not name it, and no file under `harness/` that ends in `.md` mentions it; the tests of these parts go with them; the dispatcher's watch, every alarm kind it raises and the alarms' way into the planner's inbox and `tools/dispatch status` stay and their tests pass unchanged, as does every hook rule and hook test of the other roles; a state file written by the dispatcher before the change, with the monitor's fields in it, is read without error; after that a search of the tracked files for `harness-monitor` and `harness monitor` finds them only in `DECISIONS.md`, `BACKLOG.md` and `NOTES_FOR_HUMAN.md`, which the item does not change.
