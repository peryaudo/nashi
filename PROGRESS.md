# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-25
Last updated: 2026-11-25 (cycle 16)

## In progress

- No workflow is running. `shard-0` is synced with main and holds no unmerged unit. The 20
  target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- M2 has not started: `## M2` of `BACKLOG.md` is decomposed (ADR-0023), nothing of it has run.

## Next three things

1. The M2 trial run (§4.6): one `task-loop` run on the three `trial` lines `M2/toolchain-pins`,
   `M2/objc4-vendor`, `M2/acceptance-tests` (all critical, one reviewer; their paths do not
   overlap). None starts a compiler build. Read the findings, amend `RULEBOOK.md` and the
   workflow prompts where the trial shows a need (wording by the supervisor, item 22(e)), then
   roll out. The lines after the trial are a first decomposition: refine them with what the
   trial shows (their `toolchain/tests/**` and `toolchain/patches/**` paths overlap, so launch
   those one at a time or narrow the paths).
2. `M2/toolchain-build-stock` next: it is the long pole (hours on 6 cores and 15 GB; the build
   runs in the background outside the worktrees in `$NASHI_TOOLCHAIN_DIR`). While it builds,
   §9.1 allows M3 Combine in parallel: decompose a few Combine areas (pure Swift, a `Combine`
   target in `Package.swift`, ordinary gate, not baseline) and trial `area-loop` on three of
   them. `tools/next-work` reads only the current milestone's section, so such lines go under
   `## M2` with a note that they are M3 work.
3. Rework, one slot in three (now under `## M2`): `M1/implementer-commit-mark`,
   `M1/r2-exists-status`, `M1/judge-hardening`. `make check` takes about 20 minutes on an
   unchanged tree; run it and `harness/merge-request` in the background.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
- 2026-11-25 (cycle 16): **M1 complete** (ADR-0023). One `task-loop` run on
  `M1/quarantine-discard` (7 findings, 1 must-fix, fixed; the first attempt came back lost when
  the fixer hit an API 529 and the same run was resumed from the cached review): merged, and
  `tools/conform --discard` removed the one quarantined probe (`622888c`). `make check` passed
  on main before the cycle and after the discard, printing verification (a), (b) and (c) as
  holding: 6,639 public and 1,638 holdout probes, 7,771 listed by the ratchet. M2 decomposed
  under `## M2` with three trial lines; the three open M1 rework lines moved there.

- 2026-11-25 (cycle 15, about 10.5 hours): three workflow runs, five units merged; `make check`
  passed on main before the cycle, after the two tasks (19 minutes), and after the last merge
  (58 minutes). `task-loop`: `M1/runner-exclusion-reuse` (7 findings, 3 must-fix; exclusions are
  kept per probe, a filtered run still builds the whole tree, ADR-0022) and
  `M1/area-loop-long-commands` (12, 3; helpers start long judges in the background). `area-loop`
  on `Foundation/DateFormatter`, `ISO8601DateFormatter`, `PropertyListEncoder`: the first run
  came back lost for all three (Claude Code refused the long-judge start command; fixed on main
  by the overseeing session, `7ef4ee3`; nothing recorded), the second merged all three through
  the baseline gate (43 findings, 10 must-fix). 106 more public probes fail on Linux
  (DateFormatter 98, ISO8601DateFormatter 8): in `docs/known-gaps.md`, queued under `## M4`.
  M1 is not recorded as complete: verification (a) does not hold while one probe is quarantined
  (ADR-0022); queued `M1/quarantine-discard`.

- 2026-11-24 (cycle 14, about 8 hours): two workflow runs, five units merged; `make check` passed
  on main before the cycle, after `M1/check-probe-runs`, after `Foundation/NumberFormatter`, and
  after the last merge (56 minutes). `task-loop`: `M1/check-probe-runs` (8 findings, 1 must-fix; the
  cycle 13 false fail was the runner's 16-round limit on failed builds; the comparator's tests no
  longer build the real probes). `area-loop` on five baseline areas (71 findings, 22 must-fix):
  `Foundation/NumberFormatter` merged in the run; `JSONDecoder`, `JSONEncoder` and `URL` came back
  lost after review and fix because helpers gave up on judges that ran past 600 s, and the
  supervisor merged the three through `harness/merge-request` (baseline gate); `DateFormatter` was
  sent back (NO_GOLDEN: its goldens were never committed), recorded as one failure and restored
  in the shard for review. 197 more public probes fail on Linux (NumberFormatter 144, JSONDecoder
  10, JSONEncoder 2, URL 41): in `docs/known-gaps.md`, queued under `## M4`; one JSONEncoder probe
  is quarantined. Queued: `M1/runner-exclusion-reuse`, `M1/area-loop-long-commands`.

- 2026-11-24 (cycle 13): four workflow runs, eight units merged; `make check` passed in the merge queue for each, and
  failed once of two runs on main afterwards on a test that passes alone (`M1/check-probe-runs`).
  `task-loop`: `M1/ratchet-on-main` (8 findings, 2 must-fix; the merge queue commits the
  comparator's record after a gate). `area-loop` on four baseline areas (46 findings, 10 must-fix,
  all fixed): `Foundation/Date` merged; the record commit it caused broke a runner test on main,
  so `Foundation/String` and `Foundation/Data` came back `sendback` and `Foundation/Calendar`
  `refused` (api-docs conflict). `burndown` `M1/runner-test-tracked-record` repaired main (7, 1);
  `task-loop` `M1/api-docs-merge` added the entry-wise merge driver (10, 1); the supervisor put
  String and Data back in the shard and merged the three areas through the baseline gate
  (ADR-0021; no failure recorded). 85 more public probes fail on Linux (String 26, Data 14,
  Date 22, Calendar 23): in `docs/known-gaps.md`, queued under `## M4`. R59-R61 added to
  `RULEBOOK.md` from the cycle 11 trial. Cycle 12 ended after 7 minutes with nothing done.

- 2026-11-24 (cycle 11): two workflow runs, six units merged, `make check` passes on main.
  `area-loop` trial on the three baseline areas (34 findings, 2 must-fix, both fixed):
  `Foundation/Measurement` merged; `Foundation/IndexSet` and `Foundation/URLComponents` were sent
  back unjudged on a replay conflict over the shared `api-docs/Foundation.json` and reverted; the
  supervisor restored them under their trailers and merged them through the baseline gate, and
  changed the merge queue to answer such a conflict as lost (ADR-0020, `08631c8`). 15 public
  probes fail on Linux (IndexSet 11, URLComponents 3, Measurement 1): listed in
  `docs/known-gaps.md`, queued under `## M4`. `task-loop`: `M1/api-usage` (8 findings, 1 must-fix;
  ADR-0019, `docs/api-usage.md`), `M1/judge-verification` (8, 1; verification (a), (b), (c) runs
  in `make check`), `M1/item-revert-empty` (6, 1). Queued: `M1/ratchet-on-main`.
- 2026-11-24 (cycle 10): three workflow runs. `area-loop` trial on `Foundation/IndexSet`,
  `URLComponents`, `Measurement`: spec, probes and goldens written (604 of 618 public probes pass
  on Linux), all three `lost` at the implement stage because nothing under `Sources/` reaches a
  probe that imports the toolchain's Foundation; decided as ADR-0018 and PROMPT_AMENDMENTS item 24
  (baseline areas). `task-loop`: `M1/target-apps` merged (8 findings, 1 must-fix: mlem's
  submodule), `M1/api-usage` lost (needs `Package.swift` and `Makefile`; paths widened).
  `task-loop`: `M1/baseline-gate` (10 findings, 2 must-fix) first refused because two untrailed
  reverts of cycle 9 lay on its files; the supervisor paired them off in the shard (tree unchanged)
  and merged it through `harness/merge-request`. `M1/workflows-one-reviewer` ticked: `10d3b28` on
  main already does it. `make check` passes on main.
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
