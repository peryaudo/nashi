# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-24
Last updated: 2026-11-24 (cycle 8)

## In progress

- No workflow is running.

## Next three things

1. `M1/linux-probe-runner` and `M1/holdout-hook-oracle-dirs` (the hook lets an implementer's
   recursive search under `oracle/` reach holdout results and cache entries; close it before any
   `area` line runs). `M1/oracle-daemon-run` has merged, so with the Linux runner probes can run on
   both sides. `tools/next-work` lists the regenerate units first; give the runner a slot in every run.
2. The units `rule-amend-8` marked for regeneration under R56-R58: `M1/ProbeKit`, `M1/gen-registry`,
   `M1/comparator`, `M1/OracleHost`, `M1/oracle-daemon-run` (the last two share `oracle/**`, and
   `M1/r2-exists-status` shares `harness/oracle-daemon`: one after the other, never in one run).
   Still open from cycle 7: `M1/workflow-commit-check`, then `M1/implementer-commit-mark` (both
   `.claude/workflows/**`, one after the other), and `M1/cycle-step7-reverted` (`harness/CYCLE.md`).
3. The three `area` trial lines through `area-loop` (2 reviewers), then roll out. `boundary-case`
   (134), `spec-mismatch` (79), `weakened-check`, `weak-test` and `weak-check` are catch-all kind
   names answered by R44-R58; launch `rule-amend` again only when a specific kind newly reaches 5.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

- 2026-11-24 (cycle 8): one `task-loop` run, four critical units merged with 2 reviewers each
  (`make check` passes on main): `M1/oracle-daemon-run` (22 findings, 4 must-fix; the daemon's run
  job with cache and R2 route), `M1/workflow-lost-status` (14, 3), `M1/probekit-build` (19, 2),
  `M1/rulebook-r53-step` (10, 1; refused once because another unit's `Makefile` change was still
  uncommitted in the shard, merged by the supervisor through `harness/merge-request` once the shard
  was clean; it also added `harness/tests/test_rulebook_refs.py` and a `Makefile` line outside its
  `paths=`). Three out-of-scope must-fix findings were queued as `M1/holdout-hook-oracle-dirs`,
  `M1/cycle-step7-reverted`, `M1/r2-exists-status`. `weak-check` reached 5 occurrences, so
  `rule-amend-8` ran and merged R56-R58 (holdout leaks, stale output, number kinds across
  platforms); it marked five units for regeneration (un-ticked in `BACKLOG.md` with `sendback`).
- 2026-11-24 (cycle 7): one `task-loop` run, two critical units merged with 2 reviewers each and
  their fix commits (the merge log shows 2 commits per unit; `make check` passes on main):
  `M1/item-trailer-block` (12 findings, 3 must-fix; the hook rejects an `Item:` line git does not
  read as a trailer and the merge queue refuses a unit while an unattributed shard commit touches
  its paths) and `M1/OracleHost` (18, 6; `oracle/OracleHost` and `oracle/run.sh`). `test-coverage`
  reached 5 occurrences, so `rule-amend-7` ran and merged R52-R55; it marked three units for
  regeneration (un-ticked in `BACKLOG.md` with `sendback`).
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
