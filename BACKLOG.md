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

- [ ] fuzz Foundation/fuzz-seeds-1100000 -- The Foundation fuzzer has run seeds 1100000 to 1299999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1100000 1299999 --record-only`.
- [!] fuzz Foundation/fuzz-seeds-1300000 -- The Foundation fuzzer has run seeds 1300000 to 1499999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1300000 1499999 --record-only`. -- stuck: the fuzz command failed: exit 4: loper/CoreSimulator/Devices/BECC05C4-0A20-4BCA-B59C-E6E3E4CFD443/data/tmp/launch_console-40070-1: Error 17 An error was encountered processing the command (domain=NSPOSIXErrorDomain, code=17): The operation couldn’t be completed. File exists File exists; the run stopped before this probe was decided
- [ ] fuzz Foundation/fuzz-seeds-1500000 -- The Foundation fuzzer has run seeds 1500000 to 1699999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1500000 1699999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-1700000 -- The Foundation fuzzer has run seeds 1700000 to 1899999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1700000 1899999 --record-only`.
- [ ] fuzz Foundation/fuzz-seeds-1900000 -- The Foundation fuzzer has run seeds 1900000 to 2099999 on main and its diffs, if any, are recorded for the planner and not repaired: `fuzz/Foundation/run --seeds 1900000 2099999 --record-only`.
