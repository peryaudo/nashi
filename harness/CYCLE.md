# One supervisor cycle — concrete procedure

This is the how-to for PROMPT.md §4.2. The session that runs a cycle is the supervisor (Fable 5.2).
All state is in files; nothing is remembered between cycles.

1. Read `PROMPT.md` in full, `PROMPT_AMENDMENTS.md`, `PROGRESS.md`.
2. `tools/stop-check`. Exit code 10 means a stop condition holds: follow the stop row of PROMPT.md §3
   (wait for running workflows, merge what passed, write the resume procedure in `PROGRESS.md` and the
   stop report in `NOTES_FOR_HUMAN.md`), then end with `harness/cycle-done <n> --stopped`.
3. Once a day (compare the date in `PROGRESS.md`): `tools/preflight`. Record failures in `NOTES_FOR_HUMAN.md`.
4. `make check`. If it fails, repairing it is the only work of this cycle: launch `burndown`
   (or `compile-fix` for build errors) with the failures grouped by root cause.
5. `harness/shards init && harness/shards sync`, then `tools/next-work`. It prints
   `{milestone, concurrency, items: [{kind, id, module, workflow, paths, critical, reviewers, sampled, trial, fails, advice}]}`.
   - `advice: change-approach` — tell the workflow to take a different approach (say which was tried).
   - `advice: known-gap` — write the gap in `docs/known-gaps.md`, tick the item, redesign dependents.
   - An item moved to the end by repeated failure gets a note in `docs/stuck/<id>.md`.
6. Launch the workflow named by each item, by name, with at most `concurrency.agents` items in flight:
   - `area-loop`: `{milestone, shardDir, items: [{id, module, critical, reviewers, sampled}]}`
   - `task-loop`: `{milestone, shardDir, items: [{id, module, description, paths, critical, reviewers, sampled}]}`
     (the description is the text after `--` on the BACKLOG line plus the relevant PROMPT.md section numbers)
   - `burndown`: `{milestone, shardDir, groups: [{id, module, probes, hint, critical, reviewers}]}`
   - `compile-fix`: `{milestone, shardDir, critical, reviewers, files: [{file, errors}]}`
   - `fuzz-loop`: `{milestone, shardDir, module, seedStart, seedEnd, critical, reviewers}`
   - `app-bringup`: `{milestone, shardDir, apps: [name]}`
   - `rule-amend`: `{milestone, findingsLog: "harness/review-findings.jsonl"}`
   `shardDir` is the output of `harness/shards path <n>`. Items sharing a shard must not overlap in files.
   A new workflow or a new milestone starts with a trial run on 3 small items with 2 reviewers (§4.6);
   mark those BACKLOG lines `trial`.
7. When a workflow returns, do not trust its status field alone: run `make check` on main yourself
   (and `make conform FILTER=<area>` once the comparator exists). Then for each item:
   - merged and the judges pass: `tools/next-work --record <id> ok`
   - anything else: `tools/next-work --record <id> fail`; for `sendback`, add the flag `sendback` to
     the BACKLOG line (the implementer is told only the area name)
   - `sampled` items: `tools/next-work --yield <module> <id> <1 if secondReviewerNewDefects > 0 else 0>`
   - append every finding as one JSON line `{"unit", "module", "kind", "mustFix", "problem"}` to
     `harness/review-findings.jsonl`; when a kind reaches 5 occurrences, launch `rule-amend`.
8. If a model is unavailable or was replaced (see `tools/usage-log --verify`), stop that work, do not
   adopt its output, and write it in `NOTES_FOR_HUMAN.md` (§4.4.1).
9. Milestone bookkeeping (§9): when the completion conditions hold or the plateau rule applies, write
   the completion record in `DECISIONS.md`, update `PROGRESS.md` (`Current milestone:` and
   `Completed milestones:` lines), run `tools/readme-status`, update `README.md`, and decompose the
   next milestone into `BACKLOG.md` under a `## M<n>` heading.
10. Update `PROGRESS.md` (in-progress work, the next three things, recent completions) and commit the
    state files by explicit path: `PROGRESS.md BACKLOG.md DECISIONS.md NOTES_FOR_HUMAN.md README.md
    harness/usage.jsonl harness/attempts.json harness/review-yield.jsonl harness/review-findings.jsonl
    harness/concurrency.json` (those that changed).
11. Last action: `harness/cycle-done <n>` (add `--sleep-until <epoch>` when both models are at their
    usage limit and the reset time is known). The outer loop then starts the next cycle.

Keep a cycle to 1–3 workflow runs so that it ends before the context fills.
