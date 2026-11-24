# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-23
Last updated: 2026-11-23 (cycle 2)

## In progress

- No workflow is running.

## Next three things

1. `tools/next-work` now returns the three regenerate items (`M1/ProbeKit`, `M1/gen-registry`,
   `M1/comparator`, flag `sendback`, rules R44-R46 from `rule-amend-2`). Run them through `task-loop`.
   `M1/ProbeKit` and `M1/probekit-build` both touch `conformance/ProbeKit/**`: never in the same run.
2. `M1/probekit-build`: ProbeKit is on main but has never been compiled (Package.swift has no ProbeKit
   target; the fixer could not add it, the file was outside the unit's paths). Until this merges,
   treat ProbeKit as unverified and start no area. Then `M1/workflow-commit-check`.
3. `M1/OracleHost`, `M1/oracle-daemon-run`, `M1/linux-probe-runner`; after those the three `area`
   trial lines through `area-loop` (2 reviewers), then roll out.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

- 2026-11-23 (cycle 2): trial run of `task-loop` on `M1/ProbeKit`, `M1/gen-registry`, `M1/comparator`:
  all three merged (2 reviewers each, 65 findings, 14 must-fix). `rule-amend-2` merged R44-R46 and
  marked the three units for regeneration.
- 2026-11-23: `CLAUDE.md`, settings deny rules, and the pre-tool-use hook (first M0 task).
- 2026-11-23: two-reviewer adversarial review of the bootstrap and its fixes (ADR-0008).
- 2026-11-23: licenses, package skeleton, `nashiUnimplemented()`, tools, harness, workflows, role
  definitions, `RULEBOOK.md`, ADR-0001 and ADR-0003 to ADR-0008, environment pin, test fonts.
