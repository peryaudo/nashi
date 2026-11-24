# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-24
Last updated: 2026-11-24 (cycle 6)

## In progress

- No workflow is running.

## Next three things

1. `M1/item-trailer-block` first, alone or with units whose paths do not touch `harness/**`: until it
   merges, a fixer commit whose `Item:` line is not in the last trailer block is dropped by the merge
   queue without a word (ADR-0015). After every run check that `harness/shards sync` is clean and that
   `git diff --stat main shard-0` is empty before recording a unit as `ok`.
2. `M1/OracleHost` and `M1/oracle-daemon-run` (both under `oracle/**`: one after the other, or in one
   run only if their paths are split), then `M1/linux-probe-runner` (`M1/probekit-build` has merged)
   and `M1/implementer-commit-mark` (needed before `area-loop` retries can be trusted).
3. The three `area` trial lines through `area-loop` (2 reviewers), then roll out. The finding kinds
   `boundary-case` (95) and `spec-mismatch` (52) are catch-all names, already answered by R44-R51;
   `weak-test` stands at 7 and is covered by R46. Launch `rule-amend` when a specific kind recurs.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

- 2026-11-24 (cycle 6): one `task-loop` run, three units merged with 2 reviewers each:
  `M1/comparator` under R48, R49, R51 (8 findings, 1 must-fix), `M1/probekit-build` (15, 3; ProbeKit
  now builds and its 111 tests run in `make check`, `tools/gen-registry --check` runs over the real
  tree), `M1/workflow-commit-check` (17, 5; two parts declined, queued as `M1/implementer-commit-mark`).
  The fix commits of the first two were invisible to the merge queue and were merged afterwards by
  the supervisor through `harness/merge-request` (ADR-0015); `conformance/probes` and
  `conformance/holdout` now exist (empty).
- 2026-11-24 (cycle 5): two `task-loop` runs, four units merged, each with 2 reviewers and `make check`
  on main: `M1/merge-dirty-shard` (10 findings, 0 must-fix), then in one run `M1/workflow-lost-status`
  (18 findings, 3 must-fix; new result status `refused`, ADR-0014), `M1/ProbeKit` (16, 1) and
  `M1/gen-registry` (15, 2), both regenerated under R44-R51. Commit messages follow
  `harness/commit-template.txt` from `53d5ef0` on (PROMPT_AMENDMENTS item 21).
- 2026-11-24 (cycle 4): `task-loop` on the three regenerate items: `M1/comparator` merged (R44-R47 pass,
  15 findings); `M1/ProbeKit` (20 findings) and `M1/gen-registry` (13) were refused by the merge queue
  before judging and count as lost, not failed. `rule-amend-4` merged R48-R51 (`weakened-check` reached
  10 occurrences) and marked all three units for regeneration.
- 2026-11-24 (cycle 3): killed by the OOM killer after 8 minutes; nothing merged (ADR-0013, R47).
- 2026-11-23 (cycle 2): trial run of `task-loop` on `M1/ProbeKit`, `M1/gen-registry`, `M1/comparator`:
  all three merged (2 reviewers each, 65 findings, 14 must-fix). `rule-amend-2` merged R44-R46 and
  marked the three units for regeneration.
- 2026-11-23: `CLAUDE.md`, settings deny rules, and the pre-tool-use hook (first M0 task).
- 2026-11-23: two-reviewer adversarial review of the bootstrap and its fixes (ADR-0008).
- 2026-11-23: licenses, package skeleton, `nashiUnimplemented()`, tools, harness, workflows, role
  definitions, `RULEBOOK.md`, ADR-0001 and ADR-0003 to ADR-0008, environment pin, test fonts.
