# DECISIONS — architecture decision records

Format: number, date, situation, decision, rationale, rejected alternatives.

## ADR-0001 — Execution approach: Linux-native with an ObjC runtime

- 2026-11-23. The execution approach is the one PROMPT.md §6.1 fixes (objc4 ported to ELF and glibc, swiftc and the standard library rebuilt for a custom target with ObjC interop, the frameworks on top); no other approach is considered, only the means of realization may change (§6.2).

## ADR-0002 — The means of realization adopted in M2

- 2026-11-28 (cycle 32). Situation: §9.1 M2 asks for a record of the means by which the approach of §6.1 was realized, once the acceptance tests pass. They passed in cycle 31 (tests 1 to 5 in one run of `toolchain/acceptance/run` on `c66ee185`; test 6 by `toolchain/rebase`).
- Decision, the compiler: the fork is the official Swift 6.4.3 sources (pins in `toolchain/PINS.json`) with a series of 23 patches to `swiftlang/swift` alone, kept as `git format-patch` files in `toolchain/patches/swift/` and applied by `toolchain/build`; no other repository of the release is patched. The series adds a target of its own, `<arch>-nashi-linux-gnu`: an ELF and glibc target on which `os(iOS)`, `targetEnvironment(simulator)` and Objective-C interop are true, availability is answered for one iOS version, clang compiles for the Apple Objective-C runtime ABI, the driver links with lld and puts `objcrt.o` into every image, and Concurrency runs on Linux's libdispatch (ADR-0031). The standard library of the target is built from the same sources by the same job. This is the first means of §6.2, with the changes held toward the target definition, the driver and the build configuration of the standard library; the compiler proper is touched in few places.
- Decision, the runtime: objc4-951.7 is vendored in `ThirdParty/objc4/` and ported there to ELF and glibc as a shared library of its own, `libobjc.so.A` (APSL, isolated: §2.2 item 4, ADR-0024). Apple's sources are used almost whole; what depended on Mach-O and dyld (image registration, section lookup, image notifications) is written anew in `ThirdParty/objc4/elf/`: each image registers its metadata sections from a constructor of `objcrt.o` by the linker's `__start_`/`__stop_` symbols, and the arm64 messenger is the original rewritten for an ELF assembler. The compilers emit Apple-format metadata unchanged. Blocks are objects over the toolchain's Blocks runtime. That is the first fallback of §6.2 ("rewrite the parts that depend on Mach-O and dyld for ELF"); the second (a runtime of our own) was not needed.
- Decision, on top: the module `ObjectiveC` is `Sources/ObjCRuntime/` with headers written from the documentation (ADR-0032); Foundation has the root class with memory management on the runtime and the bridge of `String` and `Array` (with four members known from swiftlang/swift, ADR-0034); `UIKit` is an empty importable module. The build daemon builds every module of `Sources/` for the target as its second step (ADR-0036).
- What this leaves open is in `docs/known-gaps.md` (aarch64 only, blocks, the block class names, the rebase over a minor release).
- Rejected: a runtime written from scratch, a Mach-O loader, and pure Swift without a runtime (the last two are outside §6.1 and were never tried).

## ADR-0003 — Pinned oracle environment and Swift toolchain

- Date: 2026-11-23
- Situation: §3 asks for the latest officially released iOS runtime installed on the Mac, its standard-size iPhone, and the latest official Swift release.
- Decision: Xcode 26.3 (17C529) on macOS 15.7.4; runtime iOS 26.2 (23C54); device iPhone 17; simulator device name `Nashi-Oracle-iPhone-17`; probes run with locale `en_US_POSIX` and time zone UTC unless they set their own. Linux toolchain: Swift 6.4.3 from swift.org (Ubuntu 24.04 aarch64), installed under `~/.local/toolchains`. All of it is recorded in `oracle/ORACLE_ENV.json` and `toolchain/SWIFT_VERSION`.
- Rationale: iOS 26.2 is the highest installed runtime and an official release (no seed suffix); iPhone 17 is the base model; Swift 6.4.3 is the newest release.
- Consequence to watch: Xcode 26.3 ships Swift 6.2.4, older than the Linux toolchain. Probes are built by both, so probe and ProbeKit source must stay within the language accepted by Swift 6.2.
- Rejected: iPhone 17 Pro or Air (not the standard size); pinning Linux to 6.2.x (§3 says the latest release).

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

- 2026-11-24. When `harness/merge-request` refuses a unit before any judge ran (`status: lost`, `judged: false`, reason `not judged (lost): ...`), the merging workflows return `refused`: not a failure (PROMPT_AMENDMENTS item 17), never recorded as merged whatever `git log main` shows for the id, decided only from the fields merge-request prints. The supervisor follows `harness/CYCLE.md` step 7 and stops after three consecutive `lost` lines of the item in `harness/state/merge-log.jsonl`. Rejected: recording it as merged when main shows the id; counting it as a failure; retrying inside the workflow.

## ADR-0015 — Fixer commits the merge queue could not see are committed again under the unit's trailer

- 2026-11-24 (cycle 6). Two fixer commits whose `Item:` line lay outside the last trailer block, and which the merge queue therefore left behind, were reverted in the shard and committed again unchanged under a readable trailer, then judged and merged by `harness/merge-request`; nothing was rewritten, and the cause was closed by `M1/item-trailer-block`.

## ADR-0016 — Stop the regenerate-and-amend loop; the completion path fills the slots first

- 2026-11-24. After eight cycles of rules, regeneration and rework with no probe run, PROMPT_AMENDMENTS item 22 was written: a regeneration needs a concrete defect named by a finding and happens once per milestone unless a judge is wrong; `rule-amend` at most once in three cycles and not for catch-all kinds; open non-must-fix findings go to `docs/known-gaps.md`; document corrections are the supervisor's; completion-path items fill the slots first and rework takes at most one in three.

## ADR-0017 — One reviewer at most

- 2026-11-24. By the human's instruction no unit has more than one reviewer, on critical paths and in trial runs as well; no adjudicator is launched and review yield is no longer recorded (PROMPT_AMENDMENTS item 23).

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

- 2026-11-25 (cycle 16). M1 complete on main after `622888c`: every work item of §9.1 M1 merged; 6,639 public and 1,638 holdout value-type Foundation probes in fourteen areas, each with a golden of three agreeing runs; verifications (a), (b) and (c) hold; `area-loop` was trialled on three areas in cycle 11.

## ADR-0024 — objc4's LLVM-derived headers stay inside the vendored directory; M2 trial record

- 2026-11-25 (cycle 17). Six `runtime/llvm-*.h` files of objc4-951.7 are not APSL (five NCSA, one Apache-2.0 WITH LLVM-exception). They stay as part of objc4 (§2.2 item 8), inside `ThirdParty/objc4/` and its library with their original headers, never copied into Apache-2.0 files, named in `NOTICE` and `THIRD_PARTY_NOTICES.md`, and checked per file by `tools/license-check`; NCSA is not added to the allowlist. Listed for legal review in `NOTES_FOR_HUMAN.md`.
- M2 trial (§4.6): `M2/toolchain-pins`, `M2/objc4-vendor`, `M2/acceptance-tests` merged, 25 findings, 7 must-fix, all fixed; a unit that adds a test file needs `Makefile` in its `paths=`.


## ADR-0025 — Pruning past the criteria of CYCLE.md step 10 when a state file stays over its budget

- Date: 2026-11-26 (cycle 20)
- Decision: by the purpose of PROMPT_AMENDMENTS item 25 (what every cycle reads holds only what is live): (1) the findings of units merged in a completed milestone are deleted from the log; (2) an ADR of a completed milestone that records a one-off repair, or whose decision an amendment states in full, is cut to its heading and one sentence, and an ADR that a rule, an amendment, or `harness/CYCLE.md` cites stays whole; (3) a gap that is a list of probe names the judges can print is kept as the areas and their counts, with the way to list the names.

## ADR-0026 — `Published` declares the two members the compiler requires of a property wrapper, though no documentation page lists them

- 2026-11-26 (cycle 22). `Published` keeps two public members that have no documentation page, an unavailable `wrappedValue` and `static subscript(_enclosingInstance:wrapped:storage:)`, as requirements of the language feature and not as API of the framework: `api-docs/Combine.json` marks them `requirementOf: "@propertyWrapper"` with the URL of the official open source that describes them, and no probe calls either by name. The exception covers only a member the official compiler requires for a documented declaration to build and behave as its page says; any other member without a page is still not declared (§3, R6).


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

- 2026-11-27 (cycle 27). The target's `libswift_Concurrency.so` loads the host's `libdispatch.so`, which `toolchain/build` copies beside the target's libraries: swift-corelibs-libdispatch at the commit `toolchain/PINS.json` pins, built unmodified, none built for the target (§2.2 item 8; Apache-2.0 WITH Swift-exception, read from the checkout's `LICENSE`). It is recorded with kind `toolchain` and named in `NOTICE`. Rejected: a second build for the target, vendoring, a system libdispatch, an executor of Nashi's own.
- Not judged: `tools/license-check` does not know what `toolchain/build` copies.


## ADR-0032 — The headers of the ObjectiveC module are written from the documentation; no header of objc4 is taken

- Date: 2026-11-28 (cycle 28, `M2/objc-headers-provenance`; cycle 29, `M2/objc-headers-paraphrase`). The header-by-header record is in this file at commit `1daec88a` (`git show 1daec88a:DECISIONS.md`); cut to its main points in cycles 29 and 32 (ADR-0025); the judge is `Sources/ObjCRuntime/Tests/HeaderProvenanceTests.swift`.
- Situation: reviews found that the Apache-2.0 headers in `Sources/ObjCRuntime/include/objc/` held constructs that read like the APSL headers of objc4 (§2.2 item 4), and after a first rewrite that four of them (`OBJC_EXTERN`, the expansions of `OBJC_ENUM`/`OBJC_OPTIONS`, the values of `objc_AssociationPolicy`, the fields of `objc_super`) had changed only at the level of tokens.
- Decision: every such construct is written from its documentation page; no header is taken from `ThirdParty/objc4/`, and the include directory holds Apache-2.0 files only. Facts no page states (that Swift sees `OBJC_OLD_DISPATCH_PROTOTYPES == 1`, the values of the enumerations, that C++11 is where `OBJC_ENUM` names an enumeration) are read in objc4 (§2.1 item 4) and each header says so. `OBJC_ENUM` gives C++ and Objective-C++ one type (the enumeration from C++11 on, the integer type before); `OBJC_OPTIONS` is the integer type in every C++; `objc_AssociationPolicy` is declared as its page declares it, without `OBJC_ENUM`.

## ADR-0033 — Four members without a documentation page in the bridge (superseded by ADR-0034)

- 2026-11-28 (cycle 28). `Sources/Foundation/Bridge/StandardLibrary.m` implements `-[NSObject isNSString__]`, `+[NSString newTaggedNSStringWithASCIIBytes_:length_:]`, `-[NSString _fastCStringContents:]` and `-[NSString _fastCharacterContents]`, which have no documentation page; their names and behavior come from swiftlang/swift only, whose standard library sends them, and none is declared in a header. Whether that is against §2.1 item 1 was left open and a task queued; PROMPT_AMENDMENTS item 28 answered it and ADR-0034 closed the task.

## ADR-0034 — The four bridge members known from swiftlang/swift stay; `M2/bridge-private-selectors` is closed without running

Decision (2026-11-28, cycle 29): the four bridge selectors known only from swiftlang/swift stay implemented and `M2/bridge-private-selectors` is closed without running, as PROMPT_AMENDMENTS item 28 now states in full (pruned under ADR-0025).

## ADR-0035 — A spec memo does not record the text or the source file of a crash of Apple's code

- Date: 2026-11-28 (cycle 31, review of `Combine/ErrorHandling`)
- Situation: the memo of `Combine/ErrorHandling` recorded, for a second failure of the upstream of `catch` and `tryCatch`, what the host log said of the fatal error and the name of the Apple source file it came from. The oracle returns the log of a crashed probe to its author (§7.2 item 5), but §2.1 item 3 lists what may be recorded of Apple's software: values of public APIs, screenshots, compiler diagnostics. The reviewer left the choice to the supervisor.
- Decision: by the §3 row on doubtful actions, the conservative side. A memo says of such a case only that the process ended, with the precondition and the bounding probes (R64). The sentence was cut from `docs/spec/Combine/ErrorHandling.md` by the supervisor (PROMPT_AMENDMENTS item 22 (e)). The implementation stays: one subscription type for both operators follows from their documented behavior being the same up to the throwing closure, and the precondition it traps on is the one the probes bound.
- Rejected: keeping the sentence as an observation (a file name of Apple's sources is not a public-API value); reverting the merged unit (nothing in `Sources/` depends on the sentence).

## ADR-0036 — `M2/build-with-nashi-toolchain` delivers the build of `Sources/` for the target; the probe stage follows Nashi's Foundation

- 2026-11-28 (cycle 32). Situation: the item asked that the build daemon, `make check` and the probe runner build with Nashi's toolchain (§6.3). ProbeKit, the probe host and the 6,236 listed Foundation probes import the Foundation of the official toolchain (RunLoop, Timer, Date, Data, NSNumber and all the value types), and Nashi's Foundation for the target holds the root class, `NSString` and `NSArray` until M4. Building the probe stage for the target now would make every listed probe fail (§2.3 item 4).
- Decision: the unit merged as it is (`6bb74dd4`, judged by a full `make check`): a build of the daemon is the package with the official toolchain and then every module of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers, and either step failing fails the build. The probes still run against the first step's build. Building ProbeKit, the host and the probes for the target and running the ratchet list against that build is queued as `M4/probe-stage-on-target` under `## M4`, to run when Nashi's Foundation provides what they import; until then a difference that exists only on the target is caught by compilation and by the acceptance tests, not by probes (`docs/known-gaps.md`, "Harness"). §6.3 ("after M2 all modules are built with Nashi's toolchain") holds for the modules of `Sources/`.

## ADR-0037 — M2 completion record; M3 continues without a new trial run

- 2026-11-28 (cycle 32). M2 complete on main at `6bb74dd4`, on which a full `make check` passed. Acceptance tests of §9.1: 1 to 5 pass (one run of `toolchain/acceptance/run` with Nashi's toolchain and modules on `c66ee185`, cycle 31); test 6 passes from 6.4.2 to the pinned 6.4.3, and what that run does not show and the tracking procedure are in `docs/known-gaps.md` ("Toolchain"). The means of realization are in ADR-0002. The plateau rule was not used.
- `STATUS.json` at completion: public 12,020 PASS of 12,429 (Combine 5,784 of 5,790 with 6 quarantined and none failing, in thirteen areas; Foundation 6,236 of 6,639, the 403 baseline failures of ADR-0018 queued under `## M4`); holdout 3,008 PASS of 3,111 (Combine 1,473 of 1,473). No TRAP, no NO_GOLDEN.
- Unmet, none a completion condition: the probe stage on the target (ADR-0036), aarch64 only, the block class names.
- §3 rows at completion: the Mac's newest installed runtime is the pinned iOS 26.2 (Xcode 26.3; `harness/oracle-request --kind env`), the newest Swift release tag is the pinned 6.4.3, and no successor of Fable 5.2 or Opus 5.5 is available: nothing switches.
- Decision for M3: thirteen Combine areas were merged beside M2 through `area-loop`, more than the trial of §4.6 measures, so M3 goes on without a separate trial run; M4 may start (§9.1 M2) and its first units get that trial.

## ADR-0038 — A repaired quarantined probe returns under a new id; `Combine/Future` runs twice in cycle 35

Decision (2026-11-29, cycle 35): the first run of `Combine/Future` ended `oracle-refused` (status 4) as `conformance/quarantine.txt` still listed `deferred_subscription_passed` after its author repaired it, so the supervisor discarded it with `tools/conform --discard` (§7.6 step 5), and in the second run the repaired source came back as the new probe `deferred_subscription_handed_over` with a golden of three agreeing oracle runs, which §7.6 step 5, §2.3 item 3 and R57 allow (new id, source and cache key; nothing written by hand). Rejected: editing the list by hand (PROMPT_AMENDMENTS item 15).

## ADR-0039 — The compile-probe names of `Combine/ErrorHandling` and `Combine/Future` are a task, not two area lines

Decision (2026-11-29, cycle 39): `area-loop` ends `lost` for a line that changes no memo, declaration or implementation (its spec author and implementer must each commit), as it did for `Combine/ErrorHandling`, so the two coverage lines became the task `Combine/compile-probe-names` on `api-docs/Combine.json` through `task-loop`: naming an existing compile probe edits no probe or golden and `make check` judges it. Rejected: a placeholder commit under the unit's trailer.

## ADR-0040 — The failed full check of cycle 39 was a collision with a merge, not a miss

Decision (2026-11-29, cycle 39): the full `make check` started on `9ff9725a` failed its ratchet only for the probes of `Combine/AsyncValues` that the merge of `53f2bcbd` rewrote in the root worktree under it ("produced from a different version of the probe source"); started again on `84a98ce8` it passed. `harness/full-check.jsonl` holds the first as `fail` with `missed: false` and the second as `pass` (PROMPT_AMENDMENTS item 26); nothing is queued for `tools/check-scope`.

## ADR-0041 — The value types of Foundation are swift-foundation, built for the target and exported by the module

- 2026-11-30 (cycle 43, `M4/foundation-value-types`). Situation: §6.1 asks that the value types reuse swift-foundation; Nashi's `Foundation` for `<arch>-nashi-linux-gnu` held the root class, `NSString` and `NSArray` (ADR-0036).
- Decision. The sources of `FoundationEssentials`, `FoundationInternationalization` and `_FoundationCShims` of swift-foundation, and of swift-collections the four modules that make `_FoundationCollections`, lie under `ThirdParty/` at the commits of `toolchain/PINS.json` (Apache-2.0 with the Runtime Library Exception, §2.2 items 7 and 8). `Sources/ObjCRuntime/build-frameworks` builds them with Nashi's compilers as shared libraries of their own, with upstream's options for a toolchain build and with library evolution, and keeps the build by a hash of all it is made from. The module `Foundation` exports the two modules and the C library again (`Sources/Foundation/ValueTypes`), beside the classes of the Objective-C layer. ICU is not built: its library and headers are copied from the official toolchain of the pinned release (kind `toolchain`, as the Blocks runtime is).
- Changes to swift-foundation, eight files, recorded in `ThirdParty/swift-foundation/README.md`: every `os(Linux)` also holds on the target (the condition of patch 0020), and five internal calls of two members that are unavailable on iOS are replaced by what those members do.
- Availability. Upstream's build gives every `FoundationPreview <version>` macro the one value `iOS 26`, since outside Apple's platforms no availability is checked; the target checks that of iOS (patch 0004), so the build states the iOS version that introduces the declarations of each: 6.0.2 is iOS 18.2, 6.3 is 26.4 and 6.4 is 27.0 (developer.apple.com: `Calendar.RecurrenceRule.End.occurrences`, `UUID.random(using:)` and `Data.Base64EncodingOptions.base64URLAlphabet`, `ProgressManager` and `Subprogress`), 6.2 is 26.0 (the release of Swift 6.2 in `utils/availability-macros.def` of swiftlang/swift), and 6.4.2, which only two `@backDeployed(before:)` of `Date` name and no released iOS has, is 9999 as that file writes such a version. A client at the default version 26.2 therefore needs a guard for the declarations of 6.3 and 6.4, as on iOS, and the library itself takes the branches of 26.2 at its `#available` questions. The sources use five of those declarations unguarded (`Data+Base64.swift`), which a build for 26.2 refuses, so the two modules are compiled with `-disable-availability-checking`: it silences the check of their own bodies and leaves the versions of the declarations to their clients. Rejected: building the modules for a later version (their `#available` questions would be answered at compile time as on that version); changing the five uses (more of upstream changed for nothing a client sees). One page was read per version; a declaration whose page states another version than its macro's would differ and is not looked for.
- Rationale: export, not one module, because that is the configuration upstream builds and tests outside Apple's platforms; the single module needs `FOUNDATION_FRAMEWORK`, which draws in the closed parts of Apple's Foundation. The toolchain's ICU, because it is the binary the Linux results of today were recorded with, and its 224 MB of sources belong in no repository.
- Left open, listed in `docs/known-gaps.md` ("Foundation on the target") for `M4/probe-stage-on-target`: what swift-foundation does not hold (the formatters of `NSFormatter`, `IndexSet`, `Measurement`, `CharacterSet`, `RunLoop`, `Timer`, the lock, thread, file-handle and serialization classes, Dispatch as a module); the name of the module in a type's description (`FoundationEssentials.Data`, as on Linux today, where iOS says `Foundation.Data`); no bridging between the value types and Objective-C classes; the macro plugin of `#Predicate`; ICU built from the pinned sources; x86_64 untried.
- Rejected: `-module-abi-name Foundation` for the two modules now (members of the same name in both libraries would bind to one of them unseen; to be tried with the probe stage, which can judge it); swift-corelibs-foundation as a whole (its classes are not the Objective-C layer §6.1 asks for); the system's ICU (another version and symbol names, so other results).

## ADR-0042 — The probe stage moves to the target area by area, ProbeKit first

- 2026-12-01 (cycle 46). Situation: `M4/probe-stage-on-target` asked for the whole probe stage on the target in one merge, with no listed probe failing, "once Nashi's Foundation provides what ProbeKit, the host and the listed probes import". Its implementer committed nothing and showed the queue is circular: the lines that implement `NSNumber`, `NSError`, `NotificationCenter`, `NSObject` and `RunLoop` wait for that task, while the task needs those classes, the formatters, `IndexSet`, `Measurement`, the lock and thread classes and a `Dispatch` module on the target first (at least 2,141 of the 6,772 listed Foundation probes, and 96 Combine probe files through `NSLock`). Nothing under `Sources/Foundation/` could then be judged by a probe until all of it existed.
- Decision: two critical tasks replace the line. `M4/probekit-on-target`: ProbeKit's core and the Linux host build for the target on what Nashi's Foundation has today, their run-loop part waiting for `Foundation/RunLoop`. `M4/probe-stage-on-target`: `conformance/TARGET_AREAS.txt` names the areas whose probes are built and judged on the target; the unit that implements an area adds its line and is judged by the ordinary gate on the target; a line is never removed; the other areas stay on the official toolchain's build, and those of the ObjC layer stay baseline areas (PROMPT_AMENDMENTS item 31). `Foundation/RunLoop` is the first implementing line. M4 is complete only when every Foundation area is listed; the M1 value-type areas move by `Foundation/baseline-failures` and Combine once the lock classes exist.
- Rationale: every probe is still compared with the same golden under §7.3, and the list only records which Linux build answers; the ratchet holds at each step, since an area is listed by the unit that makes its listed probes pass there. Implementers get a judge for one area at a time (§7.6).
- Rejected: implementing all the missing classes under unit tests only and switching once (months of `Sources/` with no probe as judge, §4.1); building for the target now (every listed probe fails, §2.3 item 4); letting probes that do not compile on the target be skipped (a weaker judge).

## ADR-0043 — A baseline area's holdout gap is measured after the oracle stage and repaired within the run

- 2026-12-01 (cycle 48). Situation: the baseline gate (PROMPT_AMENDMENTS item 24) closes when the public and holdout pass rates differ by more than 10 points. `Foundation/NSString` (first run, cycle 47: public 76%, holdout 60%) and `Foundation/NSAttributedString` (cycle 48: public 351 of 559, holdout 105 of 141) were sent back and reverted for that alone, each after hours of memo, probes, oracle and review. A baseline area has no implementation, so the gap cannot be overfitting: it says the holdout is not a sample of what the public set observes. The human instructed, in the supervising session, that the gap be found early.
- Decision: the critical task `M4/baseline-holdout-gap` makes `area-loop` measure the gap for a baseline area right after the oracle stage and, when it is over the limit, hand the holdout back to the probe author within the run, to be drawn again as a sample of the same behaviours as the public set without knowing which probes pass; the changed probes go to the oracle again. The gate of item 24 is unchanged and still judges the unit at the end. No baseline area is launched before the task has merged.
- Rationale: the gate keeps its meaning (§7.4), and what it would refuse is learned when the repair costs one stage, not the unit. The author is told only that the holdout is not a sample, so the holdout is not fitted to results (§2.3 item 3: probes are not rewritten to fit; they are drawn again before any implementation exists).
- Rejected: loosening or waiving the 10 points for baseline areas (a weaker judge); telling the probe author which probes fail (the holdout would be chosen by result); moving probes between the sets after the gate has failed, by the supervisor (nobody edits probes by hand).


## ADR-0044 — The failed full check of cycle 48 was a collision with a merge, not a miss

Decision (2026-12-01, cycle 48): the full `make check` started on `50543f54` failed its ratchet only for the 15 public and 4 holdout probes that the merge of `Combine/Timing` (`1e747370`) added to the passing lists in the root worktree under it ("there is no Linux result for this probe": the run had read 19,438 probes before they existed); started again on `5b030a4e` with nothing at the merge queue it passed. `harness/full-check.jsonl` holds the first as `fail` with `missed: false` and the second as `pass` (PROMPT_AMENDMENTS items 26 and 32); nothing is queued for `tools/check-scope`. As in ADR-0040, a full run on main collides with any merge that lands while it runs.

## ADR-0045 — The run loop of the target reads the clock `Date()` reads, in one file

- 2026-12-01 (cycle 50, `Foundation/RunLoop`). Situation: RULEBOOK R17 has time read only through the virtual clock, and the target has none: `conformance/ProbeKit/VirtualClock.swift` is the probes' own instrument, and `Date()` of the target is swift-foundation's, which reads the system's real-time clock (ADR-0041). The probes of the area build every limit and every comparison from `Date()` (the memo's "For the implementer"), and a run has to wait for such a limit.
- Decision: `Sources/Foundation/RunLoop/RunLoopClock.swift` is the one place where the run loop reads the time and waits, and it reads the same clock the same way `Date()` does. Nothing else of `RunLoop` or `Timer` asks the system for the time. When Nashi's runtime gets its clock (§8), that file and `Date()` move to it together.
- Rationale: a loop on another clock than `Date()` would fail every "before the limit" comparison for a reason that is not the run loop's; one seam keeps the later change to one file.
- Rejected: a clock of the run loop's own with a conversion to `Date()` at each use (two readings that drift apart by the time between them, which the comparisons of F2 and F7 see); waiting for the runtime's clock (the first area on the target would wait for a milestone that needs it).
- The same unit, what the first area on the target took besides its own files (PROMPT.md §3, the least that the probes need, each named in the memo under "What the area needed outside its own files"): the description of an instance of the root class and of a string; `String(format:)`, whose arguments the C library formats one at a time through `StringFormatSupport.m`, because a Swift source cannot pass the C library a variable argument list on the target (`docs/known-gaps.md`); `libFoundation.so` links the Blocks runtime by name.
- Listed since cycle 51: the unit that merged adds `Foundation/RunLoop` to `conformance/TARGET_AREAS.txt` and builds ProbeKit's run-loop set for the target, the self-probe `run_loop` waiting for a set `main-queue` of no file (ADR-0046).

## ADR-0046 — The third failure of `Foundation/RunLoop` changes how the unit reaches main, not the unit

- 2026-12-02 (cycle 51). Situation: the third run of `Foundation/RunLoop` was sent back by the gate, the third judged failure of the item (PROMPT.md §3: change the approach). The cause was again outside the unit's work: the oracle daemon had appended seven quarantine lines for the area to `conformance/quarantine.txt` in the shard, the runs after the first were answered from the oracle's cache and their helper committed goldens only, so the lines were never committed and main judged the seven probes NO_GOLDEN. Every other probe passed on the target (public 223 of 223, holdout 59 of 59), and the review of the run had no must-fix finding.
- Decision: the area is not written again and `area-loop` is not run a fourth time. The supervisor restored the unit in shard-0 by reverting its five reverts (each commit with the trailer), committed the quarantine file exactly as the daemon wrote it under the same trailer, as the golden commits of earlier areas did, ran `harness/build-daemon --self-test` on that tree, and ran `harness/merge-request --item Foundation/RunLoop --reviewers 1 --area Foundation/RunLoop` in the shard. The queue judged it with the full `make check` and the gate on the target and merged it (main 121a40eb).
- Rationale: the changed approach of §3 is aimed at what failed, the path to main; the reviewed tree was the one judged, and the one file added is oracle output no agent edits (PROMPT_AMENDMENTS item 15).
- Rejected: a fourth full run (it would not have committed the file either); writing the area anew (the human's instruction of 2026-12-02); counting the item stuck.
- Left open: `area-loop`'s oracle stage commits the quarantine list only together with new goldens; queued as `M4/oracle-stage-commits-quarantine`, to run from cycle 53 (item 33 (c)). One of the seven lines names a holdout probe (`M2/quarantine-holdout-path`).

## ADR-0047 — `Foundation/NSError` waits for `NSMutableArray` on the target; the class is declared by a unit of its own

- 2026-12-02 (cycle 52). Situation: the implementing run of `Foundation/NSError` (lost twice at an API error, "Output blocked by content filtering policy", once in the implementer and once in the fixer, and resumed each time) was sent back by the queue's `make check`: the ratchet named holdout probes of the area that passed against the toolchain's Foundation and no longer pass on the target. The fixer reported public 226 of 227 PASS (1 quarantined) and holdout 54 of 57 (1 FAIL, 2 TRAP). Three causes, none of them the implementer's to see: a probe makes an `NSMutableArray()` as an object of some class, and the target declares no such class, so it does not compile (seven probes of `Foundation/NotificationCenter` do the same; no public probe of either area does); the texts of the Cocoa, POSIX and Mach domains have goldens only for the codes the public probes read, and the fixer made every other code trap; and `q5_description_several_entries` records an order its quarantined sibling shows to vary. First judged failure of the item.
- Decision: (a) `NSMutableArray` is declared on the target by its own critical unit, `M4/target-declares-nsmutablearray`, with a working empty initializer and everything else it declares trapping; it blocks the NSError and NotificationCenter runs (PROMPT_AMENDMENTS item 33 (b)) and changes `Sources/`. (b) No probe is redrawn or removed to avoid the class: a listed area's probe that does not compile is FAIL (item 31 (c)), and the probes passed at the baseline. (c) The NSError unit is restored from shard-0's history when it runs again, and that run's probe author adds the public probes of the system domains and rewrites the order-dependent probe, as the BACKLOG line says; the line carries `sendback`. (d) The BACKLOG lines say nothing of which set a probe is in or what it records beyond the class it makes.
- Rationale: the gate cannot open for NSError or NotificationCenter without the class, and a declaration with one working initializer is the smallest change that is not a special case; the rest of the class belongs to `Foundation/NSArray`.
- Rejected: telling the NSError implementer to declare the class (it would carry a holdout probe's content into the unit, §7.4); redrawing the probes (§2.3 item 3); running `Foundation/NSArray` whole before NSError (its baseline unit has not run).
- Left open: the kind `special-casing` reached five findings in `harness/review-findings.jsonl`; `rule-amend` waits for cycle 53 (items 22 (c) and 33 (b)).

## ADR-0048 — `Foundation/NSError` sent back by the gate a second time: the Mach and POSIX inputs of N16 become public probes, and the tables come from goldens

- 2026-12-02 (cycle 53). Situation: the unit was restored from shard-0's history (seven reverts of the reverts) and `area-loop` went on from it: the probe author widened P11 and rewrote `q5_description_several_entries`, the implementer filled the system-domain texts from the new goldens. The gate on main closed: public 236 of 237 PASS (1 quarantined), holdout 59 of 60 (1 TRAP); `make check` was not the cause this time. The reviewer's two must-fix findings are one defect: the public Mach probes read only kernel return codes, numbers past them and systems without a table, the implementation traps on every Mach code of another subsystem or range, and the simulator answers a text for at least one such code; the fixer could fix nothing because the text is in no public golden. The memo's own N16 lists the inputs that would settle the item, and none was probed. The reviewer also reports that the implementer read xnu's `libsyscall/mach/error_codes.c` and `mach_error_string.c` (APSL 2.0) and took from them which systems and ranges have tables; every text in the Apache-2.0 file matches a public golden. Second judged failure of the item.
- Decision: (a) the unit is restored again from shard-0's history and the next run's probe author adds public probes of every input N16 names (Mach codes of other subsystems, systems and the compatibility ranges; POSIX codes past 32 bits), as the BACKLOG line says; no holdout probe is named, moved or described to anyone. (b) Which Mach systems and ranges answer a text is taken from those goldens: the structure read from the APSL files is not a source for the Apache-2.0 file (§2.2 item 4 and §3 "unsure about a license", the conservative side; PROMPT_AMENDMENTS item 28 (e)), and no text of those files enters the repository. (c) A third judged failure changes the approach (§3): the system-domain texts are then cut from the unit into an area of their own and NSError merges with the trap bounded by public probes.
- Rationale: the gate measures a behavior the public set never observed (R60, R59); the remedy is probes, not implementation. Facts of an APSL file are not its text, but the file that would carry them is Apache-2.0 and the oracle can supply the same facts without the question arising.
- Rejected: redrawing the holdout (§2.3 item 3: the probe passed at the baseline); telling the implementer which code failed (§7.4); an APSL-licensed table in its own library (the goldens give the texts).
- Left open: the `rule-amend` for the kind `special-casing` still waits (one harness slot in three went to `M4/oracle-stage-commits-quarantine`).

## ADR-0049 — Third sendback of `Foundation/NSError`: the approach changes to the workflow, and the item waits for it

- 2026-12-02 (cycle 53). Situation: restored again and run again by ADR-0048, the unit came back from the gate with public 282 of 283 PASS (1 quarantined) and holdout 70 of 72 (2 TRAP): third judged failure, `tools/next-work` advises `change-approach`. The probe author added the N16 inputs as public probes and, in the same stage, holdout probes that read subsystems of Mach system 56 no public probe reads; the implementer answered what the public goldens hold and trapped between the sampled subsystems; the reviewer found it (must-fix, and a dependence on the probes' sample under `Sources/`); the fixer, who may not edit probes, changed nothing, reported that its own `make conform HOLDOUT=1` did not pass, and `area-loop` submitted the unit all the same. Runs one and two of the cycle failed the same way: in an implementing area the workflow has no way from the review back to the probe author, which a baseline area has (`probe-review`). The reviewer also marked the rewrite of `q5_description_several_entries` (asked for by ADR-0047) must-fix as an edited probe with a weakened check.
- Decision: (a) the change of approach of §3 is made in the workflow, not in the area: `M4/area-loop-probe-findings-return` (critical) gives must-fix findings in probes and the fixer's requests for probes to the probe author, runs the oracle and the implementer again, bounded at two rounds, and ends a run whose fixer still sees the judge fail without a merge request. `Foundation/NSError` is not launched until it has merged. This replaces ADR-0048 (c): cutting the system-domain texts into an area of their own would move the same holdout probes and the same gap with them. (b) The next run restores the sixteen commits from shard-0's history. Its probe author records each Mach field whole, so that the implementation holds a table and no rule over a sample. (c) `q5_description_several_entries` goes back to the probe and golden recorded before cycle 53, which three oracle runs agreed on and the implementation passed; the order-free facts become a probe of their own. The oracle decides what is nondeterministic (§7.2), not an inference; this withdraws that part of ADR-0047 (c). (d) `Foundation/NotificationCenter` and `Foundation/NSString` go on meanwhile; a run of theirs that returns with a must-fix finding in probes unfixed is the same defect and is restored, not rewritten, once the task has merged.
- Rationale: three runs, about 4.5 hours of agents, were spent on a failure the fixer could name before the gate each time; the remedy that stops it for every later area is in the loop.
- Rejected: a fourth run as is; telling the implementer what the holdout reads (§7.4); removing or redrawing the holdout probes (§2.3 item 3).

## ADR-0050 — `Foundation/NotificationCenter` waits for the areas whose types its probes name

- 2026-12-03 (cycle 53). Situation: the implementing run of `Foundation/NotificationCenter` (3.5 hours, 13 agents) was sent back by the queue's `make check` at the ratchet and reverted. The implementer reported public 185 of 193, the fixer after one fix public 186 of 193 and holdout 42 of 49: every probe that compiles for the target passes, and the ones that do not name `NSMutableString` (`Foundation/NSString`), `NSCoder` (`Foundation/NSCoding`), and `NSLock`, `Thread` and members of `OperationQueue` (`Foundation/Threading`); several are in `PASSING.txt` from the baseline. Four of them pass only when an `OperationQueue` runs a block. First judged failure of the item. The fixer's judge had already failed when the unit was submitted (the defect of ADR-0049).
- Decision: (a) the area is not run again until `Foundation/NSString`, `Foundation/Threading` (baseline unit, then its implementing line) and `Foundation/NSCoding` have merged on the target; its BACKLOG line moves below them and says so, and `Foundation/Threading` moves up behind `Foundation/NSString`. (b) Unlike ADR-0047, no declaring unit is cut out: a declaration that traps turns a probe that does not compile into one that traps, and the gate stays shut. (c) The unit's five commits are restored from shard-0's history then; nothing is written again. (d) No probe is redrawn or removed, and the area stays unlisted in `conformance/TARGET_AREAS.txt` until its unit merges (item 31 (a)). (e) Before an implementing line of Foundation is launched, the supervisor reads which types of other areas its public probes name (the build daemon's diagnostics of the area's probes for the target say so) and orders the lines by that.
- Rationale: the order of the implementing lines was by `docs/api-usage.md` alone; the probes written at the baseline use the whole of the toolchain's Foundation, so an area can only be listed when what its probes name exists on the target.
- Rejected: stand-in declarations of `Thread`, `NSLock` and `NSCoder` in this unit (no api-docs entries, and the lint refuses public symbols without them); unlisting the area to merge the implementation under the baseline gate (the implementation would merge unjudged).


## ADR-0051 — The failed full check of cycle 54 was the supervisor's own edit of `harness/CYCLE.md`, not a miss

- 2026-12-03 (cycle 54). Situation: the full `make check` on `fade75f4` failed in `lint` after two minutes: `harness/tests/test_workflow_merge.py`, `test_the_usage_text_cites_the_cycle_procedure_only_for_a_status_that_procedure_names`. `M4/area-loop-probe-findings-return` merged with the procedure and the bound of the status `judge-failing` written in the workflow's own entry, which the test accepts as long as step 7 of `harness/CYCLE.md` does not name the status. Closing cycle 53 the supervisor wrote the same procedure into step 7 (`f15a0f9e`), a commit no judge ran on, and the test then asked the result's reason to cite the file.
- Decision: the paragraph is taken out of step 7 again (a correction of a document, PROMPT_AMENDMENTS item 22 (e)); the procedure and the bound of `judge-failing` are read from the entry of `area-loop`, as merged. `harness/full-check.jsonl` holds the run as `fail` with `missed: false`: the two narrowed merges it covered were judged with this test and passed it, and nothing is queued for `tools/check-scope`. The full run is started again on the corrected main.
- Rationale: one place for the procedure, the one the judged unit chose; the other way round is a critical task on `area-loop.js` for one sentence.
- From now on: `harness/CYCLE.md` is not in the list of state files of step 10; after a commit that changes it the supervisor runs `python3 harness/tests/test_workflow_merge.py` before the commit.

## ADR-0052 — Code of Apple's official OSS under Apache-2.0 may be adapted into Nashi's files, with a record

- 2026-12-03 (cycle 54, `Foundation/NSString`, and `Foundation/NSNumber` of cycle 51). Situation: the string comparison, the character clusters, the case mapping and `hash` of `NSString` are adapted from `CFString.c` and `CFUniChar.c` of swiftlang/swift-corelibs-foundation (Apache-2.0 with the Swift runtime exception, tag swift-6.4.3-RELEASE), as the number rules of `NSNumber` are from `CFNumber.c`; the reviewer marked the missing record must-fix (§2.2.7) and the fixer asked for an ADR on how PROMPT_AMENDMENTS item 28 (e) is read.
- Decision: §2.2 item 8 lets Apple's official OSS be used, and its Apache-2.0 code has the license of Nashi's own files, so it may be adapted into them. Item 28 (e) is kept as it stands: the adapted text keeps its license, which here is the file's own, and APSL text stays in its own directory and library and is never adapted into an Apache-2.0 file. Each file that holds an adaptation names the repository, the file and the tag in its header; `THIRD_PARTY_NOTICES.md` records the source, and `NOTICE` carries its attribution (`M4/notices-ported-algorithms`); `tools/license-check` learns the kind (`M4/license-check-adapted-kind`). Data taken from the Unicode Character Database is recorded the same way under the Unicode license of the allowlist.
- Rationale: CoreFoundation's sources are named in §6.1 and §2.2 item 8 as a base; what was missing is the record, not the permission.
- Rejected: taking the adapted functions out until the record exists (the unit passed its gate and the record is two files away); a separate library for Apache-2.0 sources of the same license.

## ADR-0053 — An oracle run replaces the holdout golden of a probe that moved to the public set

- 2026-12-03 (cycle 55, `Foundation/Threading`). Situation: the redraw of ADR-0043 has the probe author move holdout probes to the public set with their source unchanged, and the workflow then asks the oracle for them. `oracle/OracleHost/run.py` refused the public golden of every such probe because the golden of an earlier run lay in `conformance/goldens/_holdout/` for the same id, and no tool may remove a golden: the first redraw that moved probes (40 of Threading) ended `oracle-refused` with status 4 and could not finish on any later run.
- Decision: the critical task `M4/oracle-moved-holdout-golden` (main `a00a0333`) changes the oracle run and nothing else. For a public probe whose three runs agreed and that the quarantine list does not name, the run writes the public golden and then removes the holdout golden of the same id; the oracle stage commits that removal beside the new golden. The opposite direction (a holdout probe with a public golden) is still refused, a run that gives no golden removes nothing, and no agent removes a golden. The review left one point for a later decision: the daemon also removes the holdout golden when the agreed outcome is replayed from its cache (`docs/known-gaps.md`, "Harness").
- Rationale: §2.3 item 3 lets a golden change only by an oracle run, and here it is the oracle run that changes it, with the document its three runs recorded; a probe is in one set, so one id has one golden. What was a holdout golden becomes public only together with its probe, which the redraw made public before any implementation of the area exists (PROMPT_AMENDMENTS item 24).
- Rejected: removing the stale goldens by hand or by the probe author (item 15); renaming the moved probes (their old goldens would stay without a probe); repairing the proportions with new public probes only (the holdout held two in five of the behavior probes: the public set would have to double); forbidding moves in the redraw (ADR-0043 rests on them).
