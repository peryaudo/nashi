# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-24
Last updated: 2026-11-24 (cycle 5)

## In progress

- No workflow is running.

## Next three things

1. `M1/comparator` (regenerate under R48, R49, R51) and `M1/probekit-build` and `M1/workflow-commit-check`
   in one `task-loop` run: their paths do not overlap, and since `M1/merge-dirty-shard` the merge queue
   judges a unit while other units have uncommitted files elsewhere in the shard (three units merged
   from one run in cycle 5). A `refused` result is handled by `harness/CYCLE.md` step 7 (ADR-0014).
2. `M1/OracleHost`, `M1/oracle-daemon-run`, `M1/linux-probe-runner` (the last one after
   `M1/probekit-build` has merged: both touch `conformance/ProbeKit/**` and `Package.swift`).
3. The three `area` trial lines through `area-loop` (2 reviewers), then roll out. Findings about weak
   tests are spread over several kind names (`weak-test` 4, `test-quality` 3, `test-coverage` 3); none
   has reached 5, and R46 already covers them; launch `rule-amend` when one does.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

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
