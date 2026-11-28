# DECISIONS — architecture decision records

Format: number, date, situation, decision, rationale, rejected alternatives.
ADR-0002 is reserved for the means of realization adopted in M2 (PROMPT.md §9.1).

## ADR-0001 — Execution approach: Linux-native with an ObjC runtime

- 2026-11-23. The execution approach is the one PROMPT.md §6.1 fixes (objc4 ported to ELF and glibc, swiftc and the standard library rebuilt for a custom target with ObjC interop, the frameworks on top); no other approach is considered, only the means of realization may change (§6.2).

## ADR-0003 — Pinned oracle environment and Swift toolchain

- Date: 2026-11-23
- Situation: §3 asks for the latest officially released iOS runtime installed on the Mac, its standard-size iPhone, and the latest official Swift release.
- Decision: Xcode 26.3 (17C529) on macOS 15.7.4; runtime iOS 26.2 (23C54); device iPhone 17; simulator device name `Nashi-Oracle-iPhone-17`; probes run with locale `en_US_POSIX` and time zone UTC unless they set their own. Linux toolchain: Swift 6.4.3 from swift.org (Ubuntu 24.04 aarch64), installed under `~/.local/toolchains`. All of it is recorded in `oracle/ORACLE_ENV.json` and `toolchain/SWIFT_VERSION`.
- Rationale: iOS 26.2 is the highest installed runtime and its build number has no seed suffix, so it is an official release; the Mac has 18.2–26.2 installed. iPhone 17 is the base model of the current line. Swift 6.4.3 is the newest entry in swift.org's release list.
- Consequence to watch: Xcode 26.3 ships Swift 6.2.4, older than the Linux toolchain. Probes are built by both, so probe and ProbeKit source must stay within the language accepted by Swift 6.2.
- Rejected alternatives: iPhone 17 Pro or Air (not the standard size); pinning Linux to 6.2.x to match Xcode (§3 says the latest official release).

## ADR-0004 — Test fonts: BIZ UDGothic Regular and Bold

The test fonts are BIZ UDGothic 1.05 Regular and Bold (SIL OFL 1.1) in `conformance/fonts/`.

## ADR-0005 — Mechanical enforcement design

The prohibitions are enforced by deny rules and the model restriction in `.claude/settings.json` plus one pre-tool-use hook, `.claude/hooks/pretool.py`, with a subagent's role taken from its agent type, tested by `tools/hook-test` and guarded by `tools/lint-integrity`.

## ADR-0006 — Harness design and starting concurrency

The harness has one build daemon per worktree, one oracle daemon, a merge queue that replays one unit's commits onto main and judges them there, a supervisor that starts each cycle in its own tmux window, the added `task-loop` workflow, and a starting concurrency of 1 shard and 3 agents.

## ADR-0007 — Bootstrap sessions used models outside the table

The two bootstrap sessions that ran on models outside the table are recorded as cycle 0 and their output is treated as discarded (`output_discarded: ADR-0007`); agents are launched only as `nashi-*` types with explicit models.

## ADR-0008 — Adversarial review of the M0 bootstrap, and live rejection attempts

Two Fable 5.2 reviewers read the bootstrap diff, their must-fix findings were fixed (the rest left as `M1/judge-hardening`), and every prohibited operation of §8.3 was attempted live and rejected.

## ADR-0009 — The live holdout-read attempt cannot be made; the hook test stands for it

The live holdout-read attempt is not retried; for that one operation the M0 condition is taken as met by `tools/hook-test` running the real hook on the real tool-call payloads.

## ADR-0010 — M0 completion record

M0 was recorded complete on 2026-11-23 (cycle 1): `make build` and `make check` succeed, the supervisor completed a cycle, and the prohibited operations are rejected.

## ADR-0011 — Instructions from the human on 2026-11-23: workflow approval, pushing, R2 uploads

- 2026-11-23. On the human's instruction workflows are pre-approved (allow rule `Workflow`), `main` is pushed to `origin/main` by `harness/push-main` only (PROMPT_AMENDMENTS item 18), and R2 uploads are allowed while the lifecycle rule answers 403 (item 19); the two amendments state the terms in full.

## ADR-0012 — Patent-royalty codecs are allowed as optional external libraries

- 2026-11-23. On the human's instruction a patent-royalty codec may be used as an optional, system-installed, dynamically linked external library, never vendored, under the conditions PROMPT_AMENDMENTS item 20 states in full; no library is chosen yet and HEIC decoding stays in `docs/known-gaps.md`.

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

- 2026-11-24 (cycle 6). Two fixer commits whose `Item:` line lay outside the last trailer block, and which the merge queue therefore left behind, were reverted in the shard and committed again unchanged under a readable trailer, then judged and merged by `harness/merge-request`; nothing was rewritten, and the cause was closed by `M1/item-trailer-block`.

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

- 2026-11-24 (cycle 10). `tools/api-usage` parses with the swift-syntax copy the pinned official toolchain carries in `usr/lib/swift/host` (Apple's official OSS, Apache-2.0 with the runtime exception; recorded in `THIRD_PARTY_NOTICES.md` as kind `toolchain`), not with a package dependency or a vendored copy: no network, no build time, and only the tool depends on it; if a toolchain drops the host libraries, switch to the pinned package and revise this ADR.

## ADR-0020 — A unit that cannot be replayed is not a judged failure; two reviewed areas restored

- 2026-11-24 (cycle 11). A unit whose replay onto main stops on a conflict with a sibling's unmerged file was not judged: `harness/merge-request` answers `lost`, not `sendback`, and the two reviewed areas reverted for that reason were restored unchanged in the shard and merged through the baseline gate.

## ADR-0021 — A sendback caused by main's own broken judge is not a failure; `api-docs` files merge by entries

- 2026-11-24 (cycle 13). A sendback caused by a test that fails on main itself is not recorded as a failure (the two units were restored unchanged and merged after main was repaired through `burndown`), and `api-docs/*.json` is merged by its entries with the merge driver `tools/api-docs-merge`, an entry's identity being `name`, `kind`, `declaration`, and `where`.

## ADR-0022 — M1 is not complete while a probe is quarantined; a filtered run keeps building the whole tree

Decision (2026-11-25, cycle 15): completion condition (a) of M1 is read literally, so a quarantined probe is fixed or discarded with the reviewed command `tools/conform --discard` before the milestone is recorded complete (done in cycle 16, ADR-0023); the filtered build of the whole tree it left as it was has since been narrowed by `M2/conform-filtered-build`.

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

## ADR-0024 — objc4's LLVM-derived headers stay inside the vendored directory; M2 trial record

- Date: 2026-11-25 (supervisor cycle 17)
- Situation: `M2/objc4-vendor` placed objc4-951.7 unmodified in `ThirdParty/objc4/`. Its review found that six `runtime/llvm-*.h` files are not APSL: five carry the University of Illinois/NCSA license, which the allowlist of §2.2 item 3 does not name, and one is Apache-2.0 WITH LLVM-exception. The runtime's side tables are built on them.
- Decision: the files stay, as part of objc4, which §2.2 item 8 names as usable; they are not adopted as a dependency of their own. They remain inside `ThirdParty/objc4/` and its separate library with their original headers, are never copied into Apache-2.0 files, and `NOTICE` and `THIRD_PARTY_NOTICES.md` name them. `M2/objc4-license-files` makes `tools/license-check` hold the per-file licenses instead of one license for the directory. The point is listed for legal review in `NOTES_FOR_HUMAN.md`.
- Rationale: an unmodified release of Apple's official runtime cannot be vendored without them, and the same data structures ship in the Swift toolchain §2.2 item 8 also permits. Treating NCSA as allowlisted in general would widen §2.2 item 3, which this does not do.
- Rejected alternatives: adding NCSA to the allowlist (§2 cannot be changed by a decision); deleting the headers at vendoring time (the directory would no longer be the original the port is diffed against); rewriting the side tables without them now (possible later inside the port if legal review asks for it).
- Trial record (§4.6): one `task-loop` run on `M2/toolchain-pins`, `M2/objc4-vendor`, `M2/acceptance-tests`, one reviewer each: 25 findings, 7 must-fix, all fixed, all three merged. What the trial showed: a unit that adds a test file needs `Makefile` in its `paths=` or the tests run under no judge (queued `M2/acceptance-in-check`; `M2/toolchain-build-stock` now carries the path); expected outputs written before a compiler exists are predictions and are confirmed by the first real build. No new rule was needed.

## ADR-0025 — Pruning past the criteria of CYCLE.md step 10 when a state file stays over its budget

- Date: 2026-11-26 (cycle 20)
- Situation: `tools/state-budget` named `docs/known-gaps.md`, `DECISIONS.md`, and `harness/review-findings.jsonl`, and the overseeing session asked that they be pruned. The criteria of `harness/CYCLE.md` step 10 removed almost nothing: every gap still holds, only the M0 ADRs predate the previous milestone and they were one sentence already, and no finding is of a unit merged before M1.
- Decision: by the purpose of PROMPT_AMENDMENTS item 25 (what every cycle reads holds only what is live): (1) the findings of units merged in a completed milestone are deleted from the log; (2) an ADR of a completed milestone that records a one-off repair, or whose decision an amendment states in full, is cut to its heading and one sentence, and an ADR that a rule, an amendment, or `harness/CYCLE.md` cites stays whole; (3) a gap that is a list of probe names the judges can print is kept as the areas and their counts, with the way to list the names.
- Rationale: nothing that still holds was dropped: every gap is still listed, every decision is still stated, and git history keeps the text (`git log -p -- <file>`).
- Rejected alternatives: raising the budgets (the files would keep growing); leaving the files over budget every cycle.

## ADR-0026 — `Published` declares the two members the compiler requires of a property wrapper, though no documentation page lists them

- Date: 2026-11-26 (cycle 22)
- Situation: `Combine/Published` merged with two public members of `Published` that have no developer.apple.com page: an unavailable `wrappedValue` and `static subscript(_enclosingInstance:wrapped:storage:)`. PROMPT.md §3 says an API the documentation does not describe is not implemented, and RULEBOOK R6 says the same of declarations; the reviewer asked for the decision to be on record (`docs/spec/Combine/Published.md`, "The members of `Published` without a page").
- Decision: the two members stay, as requirements of the language feature and not as API of the framework. They are in `api-docs/Combine.json` with `requirementOf: "@propertyWrapper"` and the URL of the source that describes them; no probe calls either by name, and the exception covers only a member that the official compiler requires for a documented declaration to build and behave as its page says, described in Apple's official open-source repositories (§2.1.4). Any other member without a page is still not declared.
- Rationale: the page documents `@Published` on properties of classes and excludes structures. The compiler does not build a `@propertyWrapper` type without `wrappedValue`, and the only way the official compiler offers to reach the enclosing object (needed to send `objectWillChange`) and to refuse use outside a class is this pair. `compile_Published_wrapped_property` builds on the Mac, which shows the documented use that the pair provides.
- Rejected alternatives: an available `wrappedValue` alone (the attribute would build in a structure and the object's publisher could not be reached, against the page and the goldens); leaving `@Published` undeclared as a known gap (most SwiftUI-centric target apps use it; M3 could not complete).

## ADR-0027 — A sendback whose only cause is the judge's own time bound is not counted against the unit

- 2026-11-27 (cycle 24): such a result is read as `lost` (PROMPT_AMENDMENTS item 17); nothing is recorded and the line gets no `sendback` flag. The fault was fixed by `M2/conform-pending-cost`.

## ADR-0028 — The merge queue's full run on the commit main is at counts as the cycle's full run

- 2026-11-27 (cycle 25): no second full run is started on a commit the merge queue has judged in full; that run is the cycle's line in `harness/full-check.jsonl`.

## ADR-0029 — A sendback caused by a build the memory limit killed is not counted against the unit

- 2026-11-27 (cycle 25): as in ADR-0027 the result is read as `lost`. The fault was fixed by `M2/conform-build-memory` (a build the limit ended is asked again and ends with status 6).

## ADR-0030 — A golden of three runs that agreed by chance: the failure is counted, and a rule keeps the order of two subscribers out of probes

- Date: 2026-11-27 (cycle 26)
- Situation: `Combine/Reducing` reached the gate for the first time with the judge working and was sent back: 647 of 652 public probes pass, four are quarantined, and `try_min_subject_two_sinks` fails. All five (and four holdout siblings) attach two sinks to one `PassthroughSubject` and write the closure calls of both to one log; the simulator serves the two sinks in an order that varies between runs, so four public probes were quarantined and the fifth has a golden only because its three runs happened to agree. Nothing under `Sources/` can match that golden without depending on the probe (§2.3 item 1), and the golden may not be edited (§2.3 item 3). The two quarantined probes of `Combine/Mapping` have the same cause.
- Decision: (1) the sendback is recorded as a judged failure (`fails: 1`, flag `sendback`): the judge was right about the tree it was given. (2) The supervisor adds R65 to `RULEBOOK.md`: a probe never records anything whose value or order depends on which of several subscribers of one publisher is served first; each subscriber gets its own log, recorded under its own key. A probe written that way has another source, so the oracle runs it anew and the chance golden in the cache is not used. (3) The next run of the area writes its two-sink probes under R65; the workflow is not told more than the area name.
- Rationale: §3 quarantines nondeterministic behavior and lets the implementation take any permitted one; a probe that records the order cannot be made deterministic by running it again, only by not recording the order. A rule is the process fix of §4.4 for a cause that has now stopped two areas, and one sentence by the supervisor costs less than a `task-loop` run on the completion path (PROMPT_AMENDMENTS item 22(f)).
- Rejected alternatives: reading the sendback as `lost` like ADR-0027 and ADR-0029 (the judge gave a verdict this time); matching the golden's order in the subject (a branch on a probe's input, and the order is not stable); asking the oracle again for the one probe (the cache is keyed by the unchanged source, and a fourth agreeing run would prove nothing).

## ADR-0031 — A Nashi process runs on the libdispatch the toolchain build makes for the host

- Date: 2026-11-27 (cycle 27)
- Situation: since `M2/stdlib-overlays`, `toolchain/build` copies the host's `libdispatch.so` beside the target's libraries, where the target's `libswift_Concurrency.so` loads it at run time: a required dependency that nothing recorded (§2.2 items 6 and 7, R15).
- Decision: the dependency is swift-corelibs-libdispatch at the commit `toolchain/PINS.json` pins (`swift-6.4.3-RELEASE`, `2017c8a7`), which §2.2 item 8 names as usable. It is built unmodified from the pinned checkout (no patch of the series changes it) and none is built for the target. It is recorded with kind `toolchain`, as BlocksRuntime is, and named in `NOTICE`. Its license was read from the checkout's `LICENSE` file: Apache 2.0 with the Runtime Library Exception (`Apache-2.0 WITH Swift-exception`, on the allowlist) and no file of the checkout carries a BSD, MIT, GNU, Mozilla or NCSA notice.
- Rationale: by §2.2 item 6 it is allowlisted, is what Swift programs on Linux run on, is released with each Swift release for x86_64 and arm64, and needs no network. It is a C library whose objects are no Objective-C objects, so the host's build serves the target, and it loads the same `libBlocksRuntime.so` as `libobjc.so`.
- Rejected alternatives: a second libdispatch built for the target triple; vendoring it (`toolchain/fetch` already checks it out by commit); a system libdispatch found with `pkg-config` (another version than the pinned Concurrency is built against); an executor of Nashi's own (a generic component Apple's official OSS provides, §2.2 item 2).
- Not judged: `tools/license-check` does not know what `toolchain/build` copies, so removing the row would not fail `make check`; that check is outside this unit's files and left to an item of its own.

## ADR-0032 — The headers of the ObjectiveC module are written from the documentation; no header of objc4 is taken

- Date: 2026-11-28 (cycle 28, `M2/objc-headers-provenance`)
- Situation: the review of `M2/root-class` found that the Apache-2.0 headers in `Sources/ObjCRuntime/include/objc/` held constructs that read like the text of the APSL headers of objc4 (§2.2 item 4): the dispatch prototypes with their parameters in a comment, the `OBJC_OLD_DISPATCH_PROTOTYPES` switch, the `YES`/`NO`/`nil`/`Nil` blocks, `OBJC_SUPER`, `OBJC_BOOL_DEFINED`.
- Decision: every such construct is written anew from its documentation page; no header is taken from `ThirdParty/objc4/`, and the module's include directory holds Apache-2.0 files only. Facts the pages do not state are still read in objc4, which §2.1 item 4 allows, and each header says so where it uses one. By header:
  - `objc/objc-api.h`: `OBJC_OLD_DISPATCH_PROTOTYPES` is one `#if`/`#elif`/`#else` of the module's own; that a client's definition stands and that 0 means "cast before a call" are from the page `dispatch-function-prototypes`, and that Swift sees 1 is a fact read in objc4's `runtime/objc-api.h`. The `OBJC_EXTERN` conditional and the parameters of `OBJC_ENUM`/`OBJC_OPTIONS` are rewritten. The one-line attribute macros stay: the page `objective-c-macros` names each, and its expansion is the attribute of the pinned clang.
  - `objc/objc.h`: `IMP` is `void (*)(void)` as the page `imp` declares it, or the variadic function that page describes, without a comment in the parameter list. `YES` and `NO` are the Boolean literals of the toolchain's clang, unconditionally (page `boolean-values`). `nil` and `Nil` are each one conditional on the language (page `null-values`: `nullptr` from C++11 on, `__null` in older C++, `((void *)0)` in C), inside a guard that leaves a client's earlier definition alone, as it was before this unit: the page does not say that the header replaces one, and the review of this unit found that replacing it was a change of behavior. `OBJC_BOOL_DEFINED` stays as `#define OBJC_BOOL_DEFINED`, which is the whole declaration on its page.
  - `objc/message.h`: the three functions are declared as `(void)`, as their pages declare them, or with the parameters the pages list; the receiver of `method_invoke` stays nullable: its page states the precondition in prose and no annotation, so the declaration that assumes the least is kept (R62). `objc_super` has its two fields written type first. `OBJC_SUPER` stays as its page declares it.
  - `objc/objc-sync.h`: only the two enumerators with their values resembled objc4. They stay: the page `objective-c-enums` names them and the values are facts read in objc4's `runtime/objc-sync.h`.
  - `objc/runtime.h`: the cases of `objc_AssociationPolicy` are in the order of their page, with the values (facts read in objc4's `runtime/runtime.h`) written in the module's notation; the headings are marked as topics of the documentation page.
  - All nine headers: include guards of the module's own (`NASHI_OBJC_<NAME>_H`).
  - `objc/objc-exception.h`, `objc/NSObject.h`, `objc/NSObjCRuntime.h`, `objc/Protocol.h`: only the include guard was changed; the judge below finds no three lines and no comment that they share with objc4.
- What still coincides with objc4, knowingly: single lines (a type, a function, a field, an enumerator, a one-line macro; among them the pair `#define YES __objc_yes`, `#define NO __objc_no`, two lines), and four runs of three lines or more, which the judge lists by their text and excuses by name:
  - `objc/objc.h`: `Class`, `struct objc_object` with its field `isa`, and `id` (page `objective-c-runtime`, "Class-Definition Data Structures" and "Instance Data Types": each declaration as the pages of `class`, `objc_object` and `id` give it).
  - `objc/runtime.h`: `Method`, `Ivar`, `Category`, `objc_property_t`, `struct objc_method_description` and `objc_property_attribute_t` with their fields (the same topic of that page; each declaration as its own page gives it).
  - `objc/objc-sync.h`: the enumeration of `OBJC_SYNC_SUCCESS` and `OBJC_SYNC_NOT_OWNING_THREAD_ERROR` (page `objective-c-enums` for the names; the values are facts read in objc4).
  - `ObjectiveC.modulemap`: an umbrella directory with every header a submodule that exports what it includes, the usual module map of a directory of headers; nothing in it is particular to objc4.
- Judge: `Sources/ObjCRuntime/Tests/HeaderProvenanceTests.swift` fails when a header of the module shares with a source file of `ThirdParty/objc4/` (a name ending in `.h`, `.c`, `.m`, `.mm`, `.cpp`, `.s`, `.S` or `.modulemap`) three consecutive code lines of any kind, a whole comment, or six consecutive words of a comment. Three lines are excused only inside one of the four runs above; the judge checks that each run is in its header, is shared in full, holds no preprocessor directive, and excuses no line beside it. It also proves on objc4's own headers that it finds such passages, with and without a directive among the lines, and a run of twenty lines without one. `ObjCFrameworkTests.swift` and the program `Runtime` hold the rewritten constructs to their behavior from C, Objective-C (manual and automatic reference counting) and Swift.
- Rejected alternatives: staging objc4's own `objc.h`, `objc-api.h` and `message.h` for the module (they would have to be installed by `Sources/ObjCRuntime/build-frameworks`, outside this unit's files, and they declare functions the documentation does not list); comparing single lines (every documented declaration would fail); counting three shared lines only when one is a preprocessor directive (the first form of the judge: the review found that it passed any run of objc4's code without a directive, however long).
- Not observed: that Swift sees `OBJC_OLD_DISPATCH_PROTOTYPES == 1` and the values of the two enumerations come from objc4, not from an oracle run; the module has no probes yet.
