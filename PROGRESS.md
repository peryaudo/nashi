# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-01 (cycle 48, closed)

## In progress

- The build daemon builds the package with the official toolchain, every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, ProbeKit's core and the probe host for the
  target, and (fourth step, `M4/probe-stage-on-target`, merged in cycle 48) the probes of
  the areas listed in `conformance/TARGET_AREAS.txt` for the target. The list is empty:
  the unit that implements an area adds its line (PROMPT_AMENDMENTS item 31).
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The full check: from cycle 49 every fourth cycle, at a milestone completion, and in the
  cycle after a commit that changes a judge (item 32, `harness/CYCLE.md` step 4). The last
  line of `harness/full-check.jsonl` is a pass of cycle 48 on `5b030a4e`
  (`harness/state/full-check-pass`). `M4/probe-stage-on-target` changed `tools/conform`
  and `harness/merge-request` before that pass, so the pass covers it. A full run on main
  collides with any merge that lands under it (ADR-0040, ADR-0044): start it only when
  nothing is at the merge queue.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- `make check` in the shard takes over an hour (`tools/conform --ratchet` reads the
  19,457 probes again and again); an agent that waits for it can end without an answer
  (`Foundation/NSAttributedString`, fixer, cycle 48: `lost`, resumed with
  `resumeFromRunId`). `M4/conform-reads-probes-once` is queued for it.
- No baseline area is launched until `M4/baseline-holdout-gap` has merged (ADR-0043, the
  human's instruction of 2026-12-01): `Foundation/NSString` (first run) and
  `Foundation/NSAttributedString` (cycle 48: public 351 of 559, holdout 105 of 141) were
  sent back only because the holdout was not a sample of the public set.
  `Foundation/NSAttributedString` has one failure and the flag `sendback`; its unit was
  reverted in the shard (`reverted: true`).
- M3: nineteen areas merged, API coverage 100.0%. `Combine/fuzz-6` (seeds 0 to 99999)
  found one diff, s50319 (`merge`), fixed; the confirming `Combine/fuzz-7` is queued.
  Then the narrow lines and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok` ticks a line of `## M4` as well.
  Four baseline areas are merged (NSNumber, NSError, NotificationCenter, NSString); each
  has its implementing line, which can run now that the probe stage is area by area.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `BACKLOG.md`, `NOTES_FOR_HUMAN.md`, `harness/review-findings.jsonl`,
  `docs/known-gaps.md` and `DECISIONS.md` are over their budgets: nothing in them meets
  the pruning rule of step 10 until M3 completes (BACKLOG holds open lines only).
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.

## Next three things

1. M4 first, the three critical tasks at the head of `## M4`, one at a time where they
   meet in `tools/conform`: `M4/conform-reads-probes-once` (`task-loop`; the human's
   instruction, launch it first and early in the cycle), then `M4/status-records-build`
   (out-of-scope must-fix of `M4/probe-stage-on-target`, before any area is listed).
   Beside the first, `M4/baseline-holdout-gap` (`task-loop`, `.claude/workflows/area-loop.js`;
   no `area-loop` run in flight while it is in the shard).
2. Then `Foundation/RunLoop` as the first implementing line (after
   `M4/status-records-build`), the implementing lines of NSNumber, NSError,
   NotificationCenter and NSString, and, once `M4/baseline-holdout-gap` has merged,
   `Foundation/NSAttributedString` again (baseline, sendback) and the collections.
3. `Combine/fuzz-7` (`fuzz-loop`, seeds 0 to 99999 from the BACKLOG line) when no unit in
   the shard edits the build daemon or `tools/conform`. Rework takes at most one slot in
   three: the R64 regenerations (`Combine/Filtering`, `Protocols`, `Buffering`; never two
   Combine areas together, none beside a fuzz unit), `M2/quarantine-holdout-path`, the
   three `M1/*` tasks. A run cut off by a usage limit or an agent without an answer is
   `lost`: resume with `resumeFromRunId`. A Bash command that names a judge output
   (`STATUS.json`, `PASSING.txt`) and opens or writes a file is rejected by the hook:
   read those with `jq` or `wc` alone.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 48, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 174 / 411.0k / 9.28M / 33.6k
- nashi-fixer, claude-opus-5-5: 168 / 180.7k / 4.90M / 22.1k
- nashi-fixer-critical, claude-fable-5-2: 52 / 103.1k / 2.00M / 13.0k
- nashi-helper, claude-opus-5-5: 272 / 583.8k / 5.13M / 46.4k
- nashi-helper-critical, claude-opus-5-5: 74 / 118.5k / 1.41M / 10.0k
- nashi-implementer, claude-opus-5-5: 40 / 73.0k / 1.03M / 6.7k
- nashi-implementer-critical, claude-fable-5-2: 254 / 395.5k / 38.38M / 150.3k
- nashi-probe-author, claude-opus-5-5: 246 / 494.2k / 13.76M / 141.8k
- nashi-reviewer, claude-fable-5-2: 70 / 403.0k / 2.80M / 57.1k
- nashi-spec-author, claude-fable-5-2: 84 / 473.0k / 3.99M / 83.6k

## Recently completed
- 2026-12-01 (cycle 48, no stop at a usage limit, about 5 hours): three workflow runs
  and one resumed, two units merged with one reviewer each. `M4/probe-stage-on-target`
  (`task-loop`, critical): the probes of listed areas are built and judged on the target,
  the list starts empty; 9 findings, 1 must-fix out of scope (STATUS.json does not record
  the build; queued as `M4/status-records-build`). `Combine/Timing` (`area-loop`, probes
  only): 15 public and 4 holdout probes bound `timeout` over `ImmediateScheduler`; 7
  findings, none must-fix. `Foundation/NSAttributedString` (`area-loop`, baseline): lost
  at the fixer, resumed, then sent back by the gate and reverted (ADR-0043). The first
  full check collided with the Timing merge, the second passed (ADR-0044). Queued by the
  human's instructions: `M4/conform-reads-probes-once`, `M4/baseline-holdout-gap`.
- 2026-12-01 (cycle 47): two units merged. `M4/probekit-on-target`, `Foundation/NSString`
  (baseline, second run; 1283 public and 341 holdout probes, 298 fail on Linux).

- 2026-12-01 (cycle 46): three units merged. `Foundation/NotificationCenter` (baseline,
  151 public and 38 holdout probes, 35 fail on Linux), `Combine/fuzz-6` (one diff,
  s50319, fixed); `M4/probe-stage-on-target` lost and split by ADR-0042.

- 2026-12-01 (cycle 45): four units merged. `Combine/fuzz-5` (one diff, s12049, fixed),
  `Foundation/NSError` (baseline, 209 public and 52 holdout probes, 80 fail on Linux),
  `M4/oracle-launch-retry`.

- 2026-12-01 (cycle 44): two units merged. `Combine/fuzz-4` clean, `Foundation/NSNumber`
  (baseline, 386 public and 105 holdout probes, 95 fail on Linux), `Combine/fuzz-exclusions`.
