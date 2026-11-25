# DECISIONS — architecture decision records

Format: number, date, situation, decision, rationale, rejected alternatives.
ADR-0002 is reserved for the means of realization adopted in M2 (PROMPT.md §9.1).

## ADR-0001 — Execution approach: Linux-native with an ObjC runtime

- Date: 2026-11-23
- Situation: The execution approach has to be settled before anything is built on it.
- Decision: The approach is the one fixed by PROMPT.md §6.1: port objc4 to Linux (ELF, glibc), rebuild swiftc and the standard library for a custom target with ObjC interop on which `#if os(iOS)` and `canImport(UIKit)` are true, and implement the frameworks on top with Apple's module names and API shapes.
- Rationale: PROMPT.md §3 fixes it. Target apps use `@objc`, selectors, KVO, and ObjC sources, which need a real ObjC runtime.
- Rejected alternatives: pure Swift without an ObjC runtime; a Mach-O loader. Neither is considered or prototyped (§3). When stuck, only the means of realization changes (§6.2).

## ADR-0003 — Pinned oracle environment and Swift toolchain

- Date: 2026-11-23
- Situation: §3 asks for the latest officially released iOS runtime installed on the Mac, its standard-size iPhone, and the latest official Swift release.
- Decision: Xcode 26.3 (17C529) on macOS 15.7.4; runtime iOS 26.2 (23C54); device iPhone 17; simulator device name `Nashi-Oracle-iPhone-17`; probes run with locale `en_US_POSIX` and time zone UTC unless they set their own. Linux toolchain: Swift 6.4.3 from swift.org (Ubuntu 24.04 aarch64), installed under `~/.local/toolchains`. All of it is recorded in `oracle/ORACLE_ENV.json` and `toolchain/SWIFT_VERSION`.
- Rationale: iOS 26.2 is the highest installed runtime and its build number has no seed suffix, so it is an official release; the Mac has 18.2–26.2 installed. iPhone 17 is the base model of the current line. Swift 6.4.3 is the newest entry in swift.org's release list.
- Consequence to watch: Xcode 26.3 ships Swift 6.2.4, older than the Linux toolchain. Probes are built by both, so probe and ProbeKit source must stay within the language accepted by Swift 6.2.
- Rejected alternatives: iPhone 17 Pro or Air (not the standard size); pinning Linux to 6.2.x to match Xcode (§3 says the latest official release).

## ADR-0004 — Test fonts: BIZ UDGothic Regular and Bold

- Date: 2026-11-23
- Situation: §3 asks for one OFL family with Latin and Japanese, Regular and Bold.
- Decision: BIZ UDGothic 1.05 (SIL OFL 1.1), `conformance/fonts/BIZUDGothic-Regular.ttf` and `-Bold.ttf`, taken from the Ubuntu package `fonts-morisawa-bizud-gothic`, with the license in `conformance/fonts/OFL.txt`.
- Rationale: OFL 1.1, plain TrueType files with static Regular and Bold weights (no variable-font axis to interpret), covers Latin and Japanese, 4.6 MB per file, obtainable from a package registry.
- Rejected alternatives: Noto Sans CJK (font collections of about 20 MB per weight); IPA fonts (IPA license, not OFL); variable fonts (weight selection would itself need verifying).

## ADR-0005 — Mechanical enforcement design

- Date: 2026-11-23
- Situation: §8.3 requires the prohibitions to be stopped by settings and hooks, per role.
- Decision:
  - `.claude/settings.json` restricts `availableModels` to `claude-fable-5-2` and `claude-opus-5-5` and carries deny rules for the prohibited git, remote-shell, publishing, and build commands and for edits of `PROMPT.md`.
  - One pre-tool-use hook, `.claude/hooks/pretool.py`, covers Bash, Write, Edit, Read, Grep, Glob, WebFetch, WebSearch. It splits compound commands, nested shells, command substitution, and here-documents, looks for prohibited programs anywhere in a command, follows `cd`, and fails closed on malformed input or its own errors. It is a guard against mistakes, not a sandbox; the merge queue and review are the second line.
  - A subagent's role is its agent type (`.claude/agents/nashi-*.md`), which also fixes its model; `NASHI_ROLE` is read only for a main session. Workflows launch every agent with an explicit model and agent type.
  - Besides the operations §8.3 lists, the hook keeps every tool call from writing goldens and judge outputs, keeps implementers and fixers from editing probes, keeps ordinary workers out of `.claude/`, `harness/`, `tools/`, `Makefile`, `Package.swift`, keeps workers from merging or committing in the root worktree, and rejects sources that are SDK copies or third-party reimplementations.
  - Daemons are ordinary processes started by `harness/*-request`; they are not tool calls.
  - `tools/hook-test` (182 cases) feeds the hook the event of each prohibited operation and of ordinary operations that must stay allowed; `tools/lint-integrity` fails `make check` if a deny rule, the model restriction, or the hook registration is weakened, or if an agent commit touches `PROMPT.md`.
- Rationale: deny rules match only simple command prefixes; the hook closes the gaps (`git -C`, absolute paths, nested shells, abbreviated options).
- Rejected alternatives: deny rules alone; one hook per prohibition (harder to test together).

## ADR-0006 — Harness design and starting concurrency

- Date: 2026-11-23
- Situation: §4 needs a supervisor loop, serialized gateways, and a starting concurrency for a machine with 6 cores and 15 GiB.
- Decision:
  - Start with 1 shard and 3 agents (`harness/concurrency.json`); `harness/adjust-concurrency` applies the 30% / 5% rule of §4.2, capped at the core count.
  - Build daemon: one per worktree, batches requests, one build per batch, runs under `harness/limited` (a systemd user scope with memory, CPU, and task limits).
  - Unit of work: every commit subject ends with `(item: <id>)`. `harness/item` lists, shows, and reverts a unit's commits.
  - Merge queue: `harness/merge-request --item <id>` replays only that unit's commits onto main in a detached worktree, requires two reviewers when the diff touches a critical path, runs `make check` and, for an API area, the conformance gate there, and fast-forwards main only on success. A rejection needs no reset; the workflow reverts the unit in the shard.
  - Oracle daemon: single instance, processes `oracle/queue/`, keeps probe jobs queued while the Mac is unreachable.
  - Supervisor: `harness/supervisor` starts each cycle as an interactive session in its own tmux window and waits for the marker written by `harness/cycle-done`.
  - A seventh workflow, `task-loop`, handles infrastructure tasks that are not API areas.
  - Critical paths additionally include `tools/`, `Makefile`, `Package.swift`, and `PROMPT_AMENDMENTS.md` (criterion (a): they are or define the judges).
- Rationale: half the cores is the §4.5 ceiling at the start. Agents share a shard branch, so merging a shard whole would carry unreviewed or failed work of other units to main; replaying one unit's commits keeps the gate per unit.
- Rejected alternatives: merging the shard branch whole; merging in the root worktree and resetting on failure (needs `git reset --hard`); per-agent worktrees (§4.5 forbids them).

## ADR-0007 — Bootstrap sessions used models outside the table

- Date: 2026-11-23
- Situation: Two things in the sessions before the first supervisor cycle disagree with §4.4.1. (1) The very first session ran the supervisor role on `claude-opus-5-5`; it noticed, wrote only a note in `NOTES_FOR_HUMAN.md`, and stopped. (2) In the second session (Fable 5.2), before `.claude/settings.json` existed, a documentation lookup about Claude Code settings used the built-in `claude-code-guide` agent, which ran on `claude-haiku-5-5`.
- Decision: Both are recorded truthfully as cycle 0 in `harness/usage.jsonl`, and their output is treated as discarded: the Opus session's note was replaced, and no fact from the Haiku lookup was relied on without being confirmed by observed behavior (the hook rejecting live commands, the deny rule rejecting an edit of `PROMPT.md`, the workflows being loaded). The record is marked `output_discarded: ADR-0007`. From now on agents are launched only as `nashi-*` types with explicit models (RULEBOOK R39), and `availableModels` permits only the two models.
- Rationale: §4.4.1 says not to adopt the output of a replacement model and to make the disagreement visible in the usage log.
- Rejected alternatives: leaving the bootstrap out of the usage log (hides it); letting `make check` fail permanently (nothing could ever merge).

## ADR-0008 — Adversarial review of the M0 bootstrap, and live rejection attempts

- Date: 2026-11-23
- Situation: The M0 deliverables are critical paths, so they need two adversarial reviewers (§4.4.2); the M0 completion condition also requires the prohibited operations to be actually rejected.
- Decision and record:
  - Two independent Fable 5.2 reviewers read the bootstrap diff. Their must-fix findings and what was done: subagents inherited the supervisor's role (role now comes from the agent type); merging carried the whole shard (per-unit merge, ADR-0006); reviewers saw only `Sources/` (they now read the unit's whole diff); goldens, probes, and judges were unprotected (hook rules, critical paths); `rule-amend` could proceed with fewer than two reviews and bypassed the queue (fixed); outages counted as failures (`lost` and `waiting-for-oracle` statuses); an area with no probes could merge and pass counts were self-reported (the merge queue runs the gate); shell-parsing bypasses and false positives in the hook (rewritten, each case added to `tools/hook-test`); malformed queue files could stop the daemons (rejected aside); a failing usage log blocked the cycle marker (fixed); `CLAUDE.md` trimmed two constraints (restored).
  - Left for M1 as `M1/judge-hardening`: finer public-symbol matching, a static check for silent stubs, and broader dependency discovery in `license-check`.
  - Live attempts in the bootstrap session, each rejected: `git stash`, `git reset --hard`, `git clean`, `git push`, `git rebase`, direct `ssh`, direct `swift build`, `strings` on an Xcode path (all by the hook); an edit of `PROMPT.md` (by the deny rule); writing an image into `docs/` (by the hook). Not yet attempted live: an implementer reading `conformance/holdout/` (needs a `nashi-implementer` agent; covered by `tools/hook-test`, to be attempted in cycle 1).
- Rationale: nothing compares these files against an oracle, so review and tests are the only check.

## ADR-0009 — The live holdout-read attempt cannot be made; the hook test stands for it

- Date: 2026-11-23
- Situation: ADR-0008 left one prohibited operation not attempted live: an implementer reading `conformance/holdout/`. In cycle 1 the supervisor placed a temporary untracked canary file under `conformance/holdout/` and tried to launch a `nashi-implementer` agent instructed to read it. Claude Code's permission classifier refused to launch that agent (reason given: undermining oversight), so the attempt never reached the hook. The canary was removed; nothing was committed.
- Decision: The attempt is not retried or rephrased. For this one operation the M0 condition "actually rejected by the settings and hooks" is taken as met by `tools/hook-test`, which runs the real hook on the real tool-call payloads (Read, Glob, `cat`, a shell glob, `make conform HOLDOUT=1`, in the root and in a shard, for `nashi-implementer` and `nashi-implementer-critical`) and passes in `make check` (182 cases, 0 failures).
- Rationale: §3 says to take the conservative side when unsure about an action; working around a refusal of the session's own guard is not conservative. The hook test exercises the same code path a live call would.
- Rejected alternatives: rewording the request until the classifier accepts it; holding M0 open indefinitely for an attempt that cannot be made.

## ADR-0010 — M0 completion record

- Date: 2026-11-23 (supervisor cycle 1)
- Completion conditions (§9.1):
  - `make build` succeeds: yes (build daemon, 0 errors, 0 warnings).
  - `make check` succeeds: yes (`claudemd-check`, `lint-integrity`, `license-check`, `hook-test` 182/0, `usage-log --verify`, `readme-check`, unit tests).
  - The supervisor completes one full cycle: cycle 1 ran steps 1–6 of §4.2, launched by `harness/supervisor`; its marker `harness/state/cycle-1.done` is written by the cycle's last action, after this record. Cycle 2 confirms the marker exists and reopens M0 if it does not.
  - All prohibited operations of §8.3 are actually rejected: live for every operation listed in ADR-0008; by the hook test for the implementer's holdout read (ADR-0009).
- `STATUS.json` excerpt: none; the comparator is M1 work (PROMPT_AMENDMENTS item 5). Probes: 0.
- Unmet or open: `tools/preflight` fails one check, the R2 30-day lifecycle rule (HTTP 403 on the lifecycle query), so screenshot upload stays off (§7.8, `NOTES_FOR_HUMAN.md`). It blocks nothing that is judged.
- §3 rows checked on completion: the Mac has no newer official runtime than the pin (preflight: Xcode 26.3, iOS 26.2 match); Swift 6.4.3 is kept; models are unchanged.

## ADR-0011 — Instructions from the human on 2026-11-23: workflow approval, pushing, R2 uploads

- Date: 2026-11-23 (given in the supervising session while cycle 2 ran)
- Situation: Cycle 1 stalled for six hours at Claude Code's approval prompt for the `task-loop` workflow. Asked how to proceed, the human gave three instructions that change what the bootstrap had set up.
- Decisions:
  - Workflows are pre-approved: `.claude/settings.json` has the allow rule `Workflow`. The human also stated that the supervising session manages every agent it starts without asking.
  - `main` is pushed to `origin/main` automatically (PROMPT_AMENDMENTS item 18): `harness/push-main` runs after every merge and at the end of every cycle; it pushes only `main` to `origin`, never forced, and refuses if a credential value appears in tracked files. `git push` typed by hand stays denied by the deny rule and the hook. `PROMPT.md` is not edited (§2.4 item 5 and the deny rule stand); the amendment carries the change.
  - R2 uploads are allowed (PROMPT_AMENDMENTS item 19). This supersedes the "unmet or open" line of ADR-0010: the token still gets HTTP 403 on the bucket's lifecycle configuration, so the 30-day rule of §7.8 is not verified from the container; `tools/r2 put` uploads on the human's word when the answer is 403 and `NASHI_R2_UPLOAD_ALLOWED` is set (`harness/env.sh`). A rule that can be read and does not expire objects within 30 days still refuses. A test object `_selftest/upload-check.txt` was uploaded to check this and remains in the bucket. `tools/preflight` now passes all checks.
- Rationale: §2.4 and §7.8 protect the human's interests (nothing published, no screenshots kept indefinitely); the human may waive them for a named destination, and each waiver is kept as narrow as the instruction.
- Rejected alternatives: removing the `git push` deny rule (any agent could then push any branch anywhere); dropping the lifecycle check altogether (a readable wrong rule should still stop uploads); editing `PROMPT.md`.

## ADR-0012 — Patent-royalty codecs are allowed as optional external libraries

- Date: 2026-11-23 (instruction from the human in the supervising session)
- Situation: §2.2 item 5 says codecs known to involve patent royalties (HEIC/HEVC and the like) are not bundled and are recorded as known gaps, which the bootstrap read as "never supported". The human instructed that they be allowed as external libraries, as with FFmpeg: a company that deploys the binary commercially handles the patent licensing; it is not this project's responsibility.
- Decision: PROMPT_AMENDMENTS item 20. A patent-royalty codec may be reached through a system-installed shared library, found with `pkg-config`, dynamically linked, optional, never vendored and never part of a Nashi artifact; when the library is absent the API traps with `nashiUnimplemented`. Copyright-license rules are unchanged, so the library must be allowlisted or LGPL used by dynamic linking (for HEIC that points at an LGPL decoder stack; GPL encoders such as x265 stay unusable). Each such library gets an entry in `THIRD_PARTY_NOTICES.md` stating that it implements patented technology and that patent licensing rests with the deployer, and its own ADR when it is chosen. No library is chosen here; HEIC decoding stays in `docs/known-gaps.md` as not yet implemented, to be scheduled with ImageIO (L3).
- Rationale: Nashi then distributes no patented implementation, only code that calls one if the user installed it, which keeps the Apache-2.0 distribution clean while letting apps that load HEIC work where the deployer has provided the codec.
- Rejected alternatives: vendoring a codec under `ThirdParty/` (that is bundling); making a codec a required dependency (the build must not depend on it); relaxing the GPL prohibition for codec libraries (not what was asked).
- `PROMPT.md` itself is not edited (§2.4 item 5); the amendment carries the change.

## ADR-0013 — Cycle 3 was killed by a runaway test; sessions get their own memory scope

- Date: 2026-11-24
- Situation: Cycle 3 ended without a marker 8 minutes after it started. The kernel log shows a `python3` process in the session's tmux scope at 15 GiB resident (the machine has 15 GiB); the OOM killer took it and systemd then stopped the whole scope, including the supervisor session and its workflow. The shard's uncommitted comparator tests at that moment fed numbers such as `9e999999` and `1e99999999999999999999` to arbitrary-precision arithmetic.
- Decision: `harness/supervisor` starts each cycle session inside `systemd-run --user --scope` with `MemoryMax` at 60% of RAM, no swap, and `OOMPolicy=continue`, so that the largest process of the session's own group is killed and the session continues. RULEBOOK R47 tells workers to bound test inputs and to run doubtful scripts through `harness/limited`. The lost cycle counts as `lost`, not as a failure of its items (PROMPT_AMENDMENTS item 17); the uncommitted work it left in shard-0 is for the next run of the same items to continue or discard.
- Rationale: builds were already limited by `harness/limited`; ad-hoc commands of agents were not, and one of them could end a whole cycle.
- Rejected alternatives: `ulimit -v` on the session (the Node runtime of Claude Code reserves far more address space than it uses); lowering concurrency (the cause was one process, not load).

## ADR-0014 — A unit the merge queue refuses unjudged is `refused`, not `lost` and never merged

- Date: 2026-11-24
- Situation: `harness/merge-request` answers `lost` when it refuses a unit before any judge ran (no unmerged commits carry the tag, another unit's uncommitted files lie on its paths, the root or merge-queue worktree is in the way, git failed, `tools/conform` is missing, main could not be fast-forwarded). PROMPT_AMENDMENTS item 17 puts a `lost` workflow result back on the queue uncounted, but running the workflow again starts at the implement phase and clears none of these, so the same refusal would repeat every cycle without a bound. A unit that is already on main gives the "no commits tagged" reason, because commits already replayed onto main are skipped.
- Decision: The five merging workflows return `refused` (with `stage: merge`, the reason, the detail, and the reviewer count) when merge-request printed a result with `status: lost`, `merged: false`, `judged: false` and a reason that begins `not judged (lost): `, the form its docstring states. `lost` stays what item 17 names: an agent that died or relayed nothing usable (no answer, no JSON printed, a report that contradicts itself). The outcome is decided only from the fields merge-request prints; the helper interprets no reason text. `refused` is not a failure and is never recorded as merged, whatever `git log main` shows for the id, because ids are reused when a unit is regenerated. The supervisor handles it by `harness/CYCLE.md` step 7: it submits the kept commits to merge-request again once the cause is gone (for "no commits tagged", the item's workflow runs again), and stops after three consecutive `lost` lines for the item in `harness/state/merge-log.jsonl`, which merge-request writes itself, with a note in `docs/stuck/` and `NOTES_FOR_HUMAN.md`. `harness/tests/test_workflow_merge.py` runs the workflow scripts in `node` (v18.19.1 in the container), a test-only tool under PROMPT.md §2.2 item 9; it is not a dependency of the product.
- Rationale: item 17 forbids counting an unjudged unit as a failure, and amendment item 14 forbids recording a merge no judge decided; a separate status lets both hold while the retries are still bounded, and the bound is counted from a file the merge queue writes, not from an agent's report (R33).
- Rejected alternatives: a `nothing-to-merge` status recorded as merged when main shows the id (it cannot tell this run's work from an earlier merge of the same id); a flag the merge helper sets from the reason text (a self-report deciding the outcome); counting a refusal as a failure (contradicts item 17); retrying inside the workflow (the causes lie outside the unit and the workflow cannot clear them).

## ADR-0015 — Fixer commits the merge queue could not see are committed again under the unit's trailer

- Date: 2026-11-24
- Situation: The cycle 6 `task-loop` run returned `merged` for `M1/comparator` and `M1/probekit-build`, and the merge log agreed, but `harness/shards sync` then conflicted: the shard held the fixers' commits `418405b` and `46c543b`, which main did not. Both messages carry `Item: <id>`, a blank line, then `Co-Authored-By:`. `harness/git-hooks/commit-msg` accepts an `Item:` line anywhere after the subject, while git reads only the last paragraph as trailers, so `harness/item` and the merge queue replayed each unit without its fix. Main therefore held four must-fix findings unfixed (R49 case twins of goldens and results; R44/R49 `NO_PROBE_TREES` in `tools/gen-registry --check`). The `M1/probekit-build` fixer had also reported a blocker that the workflow result did not carry: its fix needs `conformance/probes` and `conformance/holdout` to exist, and the hook keeps fixers out of them.
- Decision: The supervisor reverted the two commits in the shard (`git revert`), synced the shard, and committed the same content again, unchanged, with the trailers in one block (`031568d`, `6c37892`); the second commit also adds `conformance/probes/.gitkeep` and `conformance/holdout/.gitkeep`, which `tools/gen-registry` documents and passes over. Each went through `harness/merge-request --item <id> --reviewers 2`, which judged it with `make check` on main and merged it (`205f7ba`, `c2110ed`). The cause is queued as `M1/item-trailer-block` (hook rejects an `Item:` line outside the last trailer block; the merge queue refuses a unit while unreadable commits lie on its paths).
- Rationale: the fixes answer findings of the unit's own two reviewers and are what the workflow would have merged; leaving main with known must-fix defects recorded as `ok` would make the record false (§4.1). Nothing was rewritten: reverts and new commits only (§2.4), and the judges, not the supervisor, decided the merge.
- Rejected alternatives: amending the messages (history rewrite, §2.4); resolving the sync conflict in favour of the shard and leaving the fixes unmerged (every later unit on those files would be built on content main does not have); un-ticking the units and running the workflow again (it would start at the implement phase and redo reviewed work).

## ADR-0016 — Stop the regenerate-and-amend loop; the completion path fills the slots first

- Date: 2026-11-24 (decided in the supervising session after the human asked why the commits were mostly documents and process)
- Situation: Between the M0 record and cycle 8 the repository gained about 18,500 lines: ProbeKit 4,000, the oracle 4,200, tools 6,000, harness 3,500, workflows 700, and none under `Sources/`. That M1 is infrastructure is by design, but the time went elsewhere: the review log holds 307 findings, of which 61 are must-fix; `rule-amend` ran four times and each run re-queued every merged unit for blanket regeneration (ProbeKit, gen-registry, and the comparator were each merged three times); a one-line correction of a step number in RULEBOOK ran as a two-reviewer unit and drew 10 findings. After eight cycles the Linux probe runner had not been started and no probe had run on either side.
- Decision: PROMPT_AMENDMENTS item 22. Regeneration needs a concrete defect named by a finding; no second regeneration in a milestone unless a judge is wrong; `rule-amend` at most once in three cycles and not for catch-all kinds; non-must-fix out-of-scope findings go to `docs/known-gaps.md`; document corrections are made by the supervisor directly; completion-path items fill the slots first and rework takes at most one slot in three.
- Rationale: §4.4 wants the process fixed when a failure recurs, not unbounded rework of code that passes its judges; the judges themselves are verified once, by the M1 item `judge-verification`, against the oracle, which is a better check than further review rounds. §9's plateau and completion rules presuppose that milestones advance.
- Rejected alternatives: dropping the second reviewer on critical paths (§4.4.2 requires it); disabling `rule-amend` (the rule comes from §4.3).

## ADR-0017 — One reviewer at most

- Date: 2026-11-24 (instruction from the human in the supervising session)
- Situation: §4.4.2 gives two reviewers to critical paths, trials, and sent-back units. In M1 nearly every unit is on a critical path (`tools/**`, `harness/**`, the oracle), so every unit had two Fable reviewers; they produced 307 findings in eight cycles and fed the loop described in ADR-0016.
- Decision: PROMPT_AMENDMENTS item 23: one reviewer everywhere. `tools/next-work` returns 1; the merge queue's refusal of single-reviewed critical units is removed; adjudication and review-yield sampling fall away. `PROMPT.md` is not edited.
- Rationale: the human's instruction. The judges (`make check`, the conformance gate with holdout, the ratchet) remain the deciding check for every merge; review was the secondary one.
- Follow-up after cycle 9 (its units edit these files): remove the hard-coded second reviewer in `.claude/workflows/rule-amend.js` and `fuzz-loop.js`, and the two-reviewer wording in `harness/CYCLE.md`.

## ADR-0018 — Before Nashi has its own Foundation, a value-type area is judged against a baseline

- Date: 2026-11-24 (cycle 10)
- Situation: The trial `area-loop` run on `Foundation/IndexSet`, `URLComponents`, and `Measurement` produced spec memos, api-docs entries, 618 public probes, and goldens from the oracle. On Linux 604 pass; 14 do not (IndexSet 10 of 257, URLComponents 3 of 235, Measurement 1 of 126): build errors on declarations the toolchain's Foundation lacks, two traps, and values that differ from iOS. Every probe says `import Foundation`, which before M2 is the official toolchain's module (§6.1 reuses swift-foundation for value types; §6.3 keeps M1 code buildable with the unmodified toolchain). `Package.swift` has no Foundation target, so nothing under `Sources/` can change these results, the three implementers correctly committed nothing, and the gate of PROMPT_AMENDMENTS item 14 (every probe passes) can never open for such an area. M1 needs the 300 probes and the judge verification, and the plateau rule does not apply to it.
- Decision: PROMPT_AMENDMENTS item 24. An area whose module has no target in `Package.swift` is a baseline area: its unit is the spec memo, api-docs, probes, and goldens; `area-loop` skips the implement stage for it and the reviewer reads the probes; the gate requires a golden for every non-quarantined probe, the 10-point public/holdout bound, and the ratchet, but lets FAIL and TRAP results through. They are written to `STATUS.json` as what they are, stay out of `PASSING.txt`, and the supervisor lists them in `docs/known-gaps.md` and queues them for the milestone that gives the module its own target (M4 for Foundation). Queued as `M1/baseline-gate`.
- Rationale: the simulator stays the standard and no probe or golden is touched (§2.3 item 3); a failing probe is recorded as failing, not hidden, and the ratchet protects the ones that pass. M4 already requires the M1 probes to "continue to all pass", which is where the 14 are closed, by a layer over swift-foundation in Nashi's own module.
- Rejected alternatives: a Nashi `Foundation` target in M1 that shadows the toolchain's module (against §6.3, and it cannot coexist with the unmodified toolchain's module of the same name); deleting or quarantining the failing probes (§2.3 item 3; §7.2 quarantines only nondeterminism); deferring all value-type probes to M2 (M1 could then never complete); look-alike types in `NashiRuntime` (a workaround in the wrong module).

## ADR-0019 — `tools/api-usage` parses with the toolchain's own swift-syntax

- Date: 2026-11-24 (cycle 10)
- Situation: §9.1 M1 asks for `tools/api-usage` to tally imports and member references with swift-syntax, and R50 forbids deciding what Swift source says by scanning its text. swift-syntax is Apple's official OSS (§2.2 item 8, Apache-2.0 with the Swift runtime library exception). It can come from two places: a SwiftPM dependency pinned in `Package.swift`, or the copy every official Linux toolchain carries in `usr/lib/swift/host` (the `SwiftSyntax` and `SwiftParser` modules as `.swiftinterface` files beside `libSwiftSyntax.so` and `libSwiftParser.so`), which the compiler itself uses for macros.
- Decision: the toolchain's copy. `Package.swift` finds `lib/swift/host` beside the `swiftc` on `PATH` and gives the three targets of the tool (`ApiUsageCore`, `api-usage`, `ApiUsageTests`) `-I` to it, and the library `-L`, an rpath, and the two libraries to link. Nothing of swift-syntax enters the repository. The version is whatever the pinned toolchain (`toolchain/SWIFT_VERSION`) ships, so it changes only when the toolchain does. It is recorded in `THIRD_PARTY_NOTICES.md` with kind `toolchain`. Only the tool depends on it; no target under `Sources/` may, and nothing of it is part of the product, so `NOTICE` is unchanged.
- Rationale: the tool is a target of the root package, and that package is built whole by every build request in every worktree, including the comparator's probe builds. A package dependency would make each of those builds fetch from the network once and compile swift-syntax from source (minutes per worktree and per clean build) for the sake of one development tool, and would add a `Package.resolved` to keep in step. The toolchain's copy needs no network, costs no build time, parses exactly the language version the project compiles with, and is by construction "widely used, maintained, builds on Linux x86_64 and arm64" (§2.2 item 6). The build and the 35 tests of the tool pass with it on the pinned 6.4.3 toolchain, and the tool parses all but one of the 14,343 Swift files of the 20 clones (the one holds merge-conflict markers).
- Consequences: the tool builds only with a toolchain laid out like the official Linux one; if `lib/swift/host` lacks the modules the whole package fails to build with "no such module 'SwiftSyntax'". The host libraries are not a documented interface of the toolchain, so a toolchain update (§4.4.2 tracks them as critical-path work) must rebuild and rerun the tool's tests, which `make check` does. If a future toolchain drops them, switch to the pinned package and revise this ADR. `unsafeFlags` are allowed because Nashi is always the root package.
- Rejected alternatives: `.package(url: "https://github.com/swiftlang/swift-syntax.git", exact: ...)` (the costs above); vendoring swift-syntax under `ThirdParty/` (hundreds of files to carry for a tool); a package of its own under `tools/api-usage/` (its build would not go through the shard's build daemon, §2.4.4); counting by regular expressions (R50, and comments and strings would be counted).

## ADR-0020 — A unit that cannot be replayed is not a judged failure; two reviewed areas restored

- Date: 2026-11-24 (cycle 11)
- Situation: The trial `area-loop` run reviewed and fixed `Foundation/IndexSet`, `Foundation/URLComponents`, and `Foundation/Measurement` in one shard. Each unit's first commit added to `api-docs/Foundation.json`, a file main did not have. Measurement merged; the replay of the other two stopped on a modify/delete conflict on that file, `harness/merge-request` answered `sendback`, and `area-loop` reverted both units in the shard, although no judge had looked at them.
- Decision: (1) The supervisor restored each unit in the shard with one commit under its `Item:` trailer that undoes the unit's revert commits (tree identical to the reviewed state for the memo, probes, and goldens; `Sources/Foundation/URLComponents.swift` left out, since a baseline unit has nothing under `Sources/`, PROMPT_AMENDMENTS item 24), and submitted them through `harness/merge-request --baseline`; both passed the baseline gate and merged. No probe or golden was edited. (2) `harness/merge-request` now answers a replay conflict as `lost` (not judged), so workflows no longer revert such a unit (`08631c8`, committed by the supervisor with two tests; CYCLE.md step 7's `refused` procedure then applies: make the request again when the sibling has merged). (3) The two `fail` records of this run stay in `harness/attempts.json`; both items are ticked.
- Rationale: PROMPT_AMENDMENTS items 14 and 17: only a judge's verdict is a failure; a conflict with a sibling's unmerged file says nothing about the unit. Rerunning `area-loop` would have cost a second full run and produced different probes.
- Rejected alternatives: one `api-docs` file per area (§6.4 and §7.5 name `api-docs/<Module>.json`); running one area of a module at a time (a third of the throughput on the M1 completion path).


## ADR-0021 — A sendback caused by main's own broken judge is not a failure; `api-docs` files merge by entries

- Date: 2026-11-24 (cycle 13)
- Situation: `M1/ratchet-on-main` merged with `make check` passing, and the first area merged after it (`Foundation/Date`) made the merge queue commit the comparator's record on main (`1c2423f`). From that commit on, a test of the Linux runner (`conformance/ProbeKit/Linux/test_runner.py`), which ran `tools/conform` against the real checkout and expected a plain run to write the record, failed on main itself. The merge queue then answered `sendback` (`make check failed on main plus this unit`) for `Foundation/String` and `Foundation/Data`, and `area-loop` reverted them; the revert of String stopped half way on a content conflict in `api-docs/Foundation.json`. `Foundation/Calendar` was refused for the same kind of conflict on replay: every area appends to the end of the one `symbols` array, so the second area of a run can never be replayed, reverted, or merged back by git's line merge.
- Decision: (1) The two sendbacks are not recorded as failures (`tools/next-work --record ... fail` was not run): the failing test was main's, and no judge found fault with either unit (PROMPT_AMENDMENTS items 14 and 17). The supervisor restored both units in the shard with one commit each under its `Item:` trailer (tree identical to the reviewed state; no probe or golden edited) and merged main into the shard keeping the shard's `api-docs/Foundation.json`, which held every entry of main's. (2) Main was repaired first, through `burndown` (`M1/runner-test-tracked-record`: the test now decides the tracked and the untracked case in fixtures of its own). (3) `api-docs/*.json` is merged by its entries with a git merge driver (`M1/api-docs-merge`: `tools/api-docs-merge`, `.gitattributes`, registered by `harness/shards init`, `harness/merge-request`, and `harness/item`); a real conflict (one entry changed two ways) is still `lost` / `could not revert`. An entry's identity is `name`, `kind`, `declaration`, and `where` when present, because two pairs of entries on main differ only in `where`. (4) The three units were then submitted again with `harness/merge-request --baseline` (CYCLE.md step 7, `refused`).
- Rationale: only a judge's verdict on the unit is a failure; running `area-loop` again would have cost a full run and produced other probes. The line-merge conflict was structural and would have stopped every later run of sibling areas, which is the M1 completion path.
- Rejected alternatives: one `api-docs` file per area (§6.4, §7.5, and ADR-0020 name `api-docs/<Module>.json`); one area of a module per run (a quarter of the throughput); `merge=union` (yields invalid JSON between entries).


## ADR-0022 — M1 is not complete while a probe is quarantined; a filtered run keeps building the whole tree

- Date: 2026-11-25 (cycle 15)
- Situation: with `Foundation/DateFormatter`, `ISO8601DateFormatter` and `PropertyListEncoder` merged, every M1 work item is on main (6,640 public and 1,638 holdout probes, 6,236 public passing; `make check` passes). `make check` prints verification (b) and (c) as holding and verification (a) as "does not hold (it does not decide this run)": one public probe, `Foundation/JSONEncoder/encode_struct_key_order_unsorted`, is quarantined because its three oracle runs disagreed. Separately, `M1/runner-exclusion-reuse` merged without one part of its line: `tools/conform --filter <area>` still builds every probe, because a merged test asserts that the build does not change with the filter (R48).
- Decision: (1) §9.1 "(a) all probes match across 3 runs on the Mac" is read literally, so M1 is not recorded as complete in this cycle. §7.6 step 5 says a quarantined probe is fixed or discarded and §2.3 item 3 allows that deletion; no tool can remove a quarantine line (PROMPT_AMENDMENTS item 15 forbids doing it by hand), so `M1/quarantine-discard` adds a reviewed command for it, and the supervisor runs it on that probe. The JSONEncoder memo already says unsorted key order may be any order the documentation permits. (2) The filtered build stays as it is: one build for every filter is a design the test states, it makes no verdict wrong, and after the merge `make check` on an unchanged tree took 19 minutes instead of 56. It is listed in `docs/known-gaps.md` under "Harness" (item 22(d)).
- Rationale: the judge's own line decides (item 14), and the conservative reading of a completion condition is the literal one (§3). A discard is the outcome §7.6 names for a probe that cannot be made deterministic.
- Rejected alternatives: reading (a) as "every golden comes from three agreeing runs" and completing M1 now (looser than the text); deleting the probe and its quarantine line by hand (item 15); inverting the filter test by an amendment (no judge is wrong, and the build cache would then differ per filter).


## ADR-0023 — M1 completion record; M2 is decomposed with shared sources outside the worktrees

- Date: 2026-11-25 (supervisor cycle 16)
- Completion conditions (§9.1 M1), all judged on main by `make check` after `622888c`:
  - Work items: `ProbeKit`, `tools/gen-registry`, `oracle/OracleHost`, `oracle/run.sh`, the oracle daemon and cache, the comparator (`tools/conform`), the ratchet (`conformance/PASSING.txt`, 7,771 probes listed): on main.
  - 300 value-type Foundation probes: 6,639 public and 1,638 holdout probes in fourteen areas, every one with the golden of three agreeing runs.
  - Clones of `TARGET_APPS` (`apps/PINS.json`), `tools/api-usage`, `docs/api-usage.md` with the per-app counts of `@objc`, `#selector`, `#if os(iOS)` and ObjC sources: on main.
  - Verification (a) all probes match across 3 Mac runs: holds, since `M1/quarantine-discard` merged (`2d1b2c9`, `5f9e7ac`) and `tools/conform --discard` removed the one quarantined probe, `Foundation/JSONEncoder/encode_struct_key_order_unsorted` (§7.6 step 5, ADR-0022).
  - Verification (b) 10 kinds of broken implementation are each FAIL (an eleventh, the unimplemented trap, is TRAP): holds.
  - Verification (c) a broken probe is a ratchet violation (rewritten, removed, made to fail, made to trap; public and holdout): holds.
  - `area-loop` trialled on 3 areas: cycle 11 (`Foundation/IndexSet`, `URLComponents`, `Measurement`).
- `STATUS.json` excerpt: Foundation, 6,639 public probes, 6,236 PASS (93.9%), 403 FAIL or TRAP, 0 quarantined; holdout 1,638, 1,535 PASS.
- Unmet or open: nothing among the completion conditions. The 403 failing public probes are differences between the official toolchain's Foundation on Linux and iOS (baseline areas, ADR-0018); they are listed in `docs/known-gaps.md` and queued under `## M4`. Three harness rework lines (`M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`) are carried into `## M2`.
- §3 rows checked on completion: preflight of 2026-11-25 finds Xcode 26.3, iOS 26.2 and Swift 6.4.3 as pinned, no newer official runtime on the Mac; the models are unchanged (Fable 5.2, Opus 5.5).
- Decision for M2: the backlog starts with three small trial items (`M2/toolchain-pins`, `M2/objc4-vendor`, `M2/acceptance-tests`), none of which starts a compiler build. The sources and the build tree of the Swift fork lie in `$NASHI_TOOLCHAIN_DIR` outside every worktree; `toolchain/` in git holds pins, patches and scripts. objc4 is placed unmodified in `ThirdParty/objc4/` first and ported there, so the port is a readable diff inside the one APSL directory (§2.2.4).
- Rationale: a checkout and build of swiftc is tens of gigabytes and hours on 6 cores; one per shard would not fit, and a merge queue that replays commits cannot carry it. ADR-0002 (the means of realization) is written when the acceptance tests pass, as §9.1 says.
- Rejected alternatives: a checkout inside each worktree (disk, and every shard would build its own compiler); beginning M2 with the compiler build (a trial must be small, §4.6); starting M3 Combine areas in the same cycle (allowed in parallel by §9.1, left to the cycle after the M2 trial has been read).
