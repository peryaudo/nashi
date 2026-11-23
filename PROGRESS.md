# PROGRESS

Current milestone: M0 (bootstrap)
Completed milestones: none
Last preflight: 2026-11-23
Last updated: 2026-11-23 (bootstrap session)

## In progress

- No workflow is running.
- M0 deliverables are committed; what remains of M0 is listed under "Next".

## Next three things

1. Cycle 1 (M0): run `make check` and `tools/preflight`, confirm each M0 completion condition of
   PROMPT.md §9.1, and write the M0 completion record in `DECISIONS.md`. Then set
   `Current milestone: M1`, `Completed milestones: M0`, and run `tools/readme-status`.
2. Start M1 with the trial run of §4.6: the three BACKLOG lines marked `trial`, 2 reviewers,
   through `task-loop`. Read the findings, amend `RULEBOOK.md` and the workflow prompts, then roll out.
3. Continue down the M1 section of `BACKLOG.md` (`tools/next-work`).

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

- 2026-11-23: `CLAUDE.md`, settings deny rules, and the pre-tool-use hook (first M0 task).
- 2026-11-23: licenses, package skeleton, `nashiUnimplemented()`, tools, harness, workflows, role
  definitions, `RULEBOOK.md`, ADR-0001 and ADR-0003 to ADR-0007, environment pin, test fonts.
