# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-23
Last updated: 2026-11-24 (cycle 4)

## In progress

- No workflow is running.

## Next three things

1. `M1/merge-dirty-shard` alone (first line of `tools/next-work`): the merge queue refuses a unit while
   another unit of the same run has uncommitted files in the shard. Until it merges, give `task-loop`
   ONE item per run, or reviewed work is reverted unjudged as in cycle 4.
2. `M1/ProbeKit`, then `M1/gen-registry` (regenerate under R44-R51). Their cycle 4 commits passed two
   reviewers and the fixer but were reverted in shard-0 unjudged (`8fceec0`, `f74d6fd`, `e50e140` and
   their reverts are in the shard-0 history; the next implementer may restore them instead of starting
   over). Then `M1/comparator` again under R48, R49, R51, and `M1/probekit-build` (never in the same
   run as `M1/ProbeKit`: both touch `conformance/ProbeKit/**`).
3. `M1/workflow-commit-check`, `M1/OracleHost`, `M1/oracle-daemon-run`, `M1/linux-probe-runner`; after
   those the three `area` trial lines through `area-loop` (2 reviewers), then roll out.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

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
