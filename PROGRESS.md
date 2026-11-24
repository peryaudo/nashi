# PROGRESS

Current milestone: M1 (judges and oracle infrastructure)
Completed milestones: M0
Last preflight: 2026-11-24
Last updated: 2026-11-24 (cycle 9)

## In progress

- No workflow is running. `shard-0` equals main.

## Next three things

1. Completion path first (PROMPT_AMENDMENTS item 22(f)): the three `area` trial lines
   (`Foundation/IndexSet`, `URLComponents`, `Measurement`) through `area-loop` with one reviewer
   (item 23). The oracle run, the Linux probe runner and the hook for `oracle/` holdout data are all
   merged, so probes can now run on both sides. `tools/next-work` lists harness items before them:
   give rework and harness items at most one slot in three and pass the areas explicitly.
2. `M1/target-apps` and `M1/api-usage` (independent of each other and of the areas), then the
   remaining areas of the 300 probes and `M1/judge-verification`.
3. One rework slot per run, in this order: `M1/item-revert-empty` (until it merges, after a
   `sendback` check `git status` in the shard and that `git diff main` is empty, and finish a stuck
   revert by hand with `git revert --skip` and `git revert --no-edit <sha>`), `M1/workflows-one-reviewer`
   and `M1/implementer-commit-mark` (both `.claude/workflows/**`: one after the other),
   `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend` last ran in cycle 8: not before cycle 11,
   and not for catch-all kinds (`holdout-leak` stands at 5 and is answered by R56).

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed

- 2026-11-24 (cycle 9): one `task-loop` run of six units (launched with 2 reviewers before
  PROMPT_AMENDMENTS items 22-23 were written mid-cycle; 104 findings). Merged, `make check` passes
  on main: `M1/linux-probe-runner` (25 findings, 12 must-fix; `tools/conform` builds and runs the
  probes on Linux before judging), `M1/OracleHost` (22, 12), `M1/cycle-step7-reverted` (12, 2),
  and `M1/holdout-hook-oracle-dirs` (13, 4; first refused because main had moved under the merge
  queue, merged by the supervisor through `harness/merge-request`). Sent back and reverted:
  `M1/gen-registry` (withholding holdout rows broke its two readers) and `M1/workflow-commit-check`
  (its test conflicted with the merged `M1/cycle-step7-reverted`; `harness/item revert` stuck on an
  empty revert and was finished by hand, queued as `M1/item-revert-empty`). Under item 22(a) the
  five blanket "regenerate under" lines were ticked without further runs; six out-of-scope findings
  went to `docs/known-gaps.md` under "Harness". `harness/CYCLE.md` now says one reviewer.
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
