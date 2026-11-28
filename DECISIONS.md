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

- 2026-11-24. When `harness/merge-request` refuses a unit before any judge ran (`status: lost`, `judged: false`, reason `not judged (lost): ...`), the merging workflows return `refused`: not a failure (PROMPT_AMENDMENTS item 17), never recorded as merged whatever `git log main` shows for the id, decided only from the fields merge-request prints. The supervisor follows `harness/CYCLE.md` step 7 and stops after three consecutive `lost` lines of the item in `harness/state/merge-log.jsonl`. Rejected: recording it as merged when main shows the id; counting it as a failure; retrying inside the workflow.

## ADR-0015 — Fixer commits the merge queue could not see are committed again under the unit's trailer

- 2026-11-24 (cycle 6). Two fixer commits whose `Item:` line lay outside the last trailer block, and which the merge queue therefore left behind, were reverted in the shard and committed again unchanged under a readable trailer, then judged and merged by `harness/merge-request`; nothing was rewritten, and the cause was closed by `M1/item-trailer-block`.

## ADR-0016 — Stop the regenerate-and-amend loop; the completion path fills the slots first

- 2026-11-24. After eight cycles of rules, regeneration and rework with no probe run, PROMPT_AMENDMENTS item 22 was written: a regeneration needs a concrete defect named by a finding and happens once per milestone unless a judge is wrong; `rule-amend` at most once in three cycles and not for catch-all kinds; open non-must-fix findings go to `docs/known-gaps.md`; document corrections are the supervisor's; completion-path items fill the slots first and rework takes at most one in three.


## ADR-0017 — One reviewer at most

- 2026-11-24. By the human's instruction no unit has more than one reviewer, on critical paths and in trial runs as well; no adjudicator is launched and review yield is no longer recorded (PROMPT_AMENDMENTS item 23). The models per role are unchanged.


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

- 2026-11-25 (cycle 16). M1 complete on main after `622888c`: every work item of §9.1 M1 merged; 6,639 public and 1,638 holdout value-type Foundation probes in fourteen areas, each with a golden of three agreeing runs; verifications (a), (b) and (c) hold; `area-loop` was trialled on three areas in cycle 11. `STATUS.json`: Foundation public 6,236 of 6,639 PASS (93.9%), 403 FAIL or TRAP (baseline areas, ADR-0018; queued under `## M4`), none quarantined. No newer runtime, toolchain or model at completion.
- Decision for M2: the sources and the build tree of the Swift fork lie in `$NASHI_TOOLCHAIN_DIR` outside every worktree (`toolchain/` in git holds pins, patches and scripts), and objc4 is vendored unmodified in `ThirdParty/objc4/` and ported there. ADR-0002 is written when the acceptance tests pass.


## ADR-0024 — objc4's LLVM-derived headers stay inside the vendored directory; M2 trial record

- 2026-11-25 (cycle 17). Six `runtime/llvm-*.h` files of objc4-951.7 are not APSL (five NCSA, one Apache-2.0 WITH LLVM-exception). They stay as part of objc4 (§2.2 item 8), inside `ThirdParty/objc4/` and its library with their original headers, never copied into Apache-2.0 files, named in `NOTICE` and `THIRD_PARTY_NOTICES.md`, and checked per file by `tools/license-check`; NCSA is not added to the allowlist. Listed for legal review in `NOTES_FOR_HUMAN.md`.
- M2 trial (§4.6): `M2/toolchain-pins`, `M2/objc4-vendor`, `M2/acceptance-tests` merged, 25 findings, 7 must-fix, all fixed; a unit that adds a test file needs `Makefile` in its `paths=`.


## ADR-0025 — Pruning past the criteria of CYCLE.md step 10 when a state file stays over its budget

- Date: 2026-11-26 (cycle 20)
- Situation: `tools/state-budget` named `docs/known-gaps.md`, `DECISIONS.md`, and `harness/review-findings.jsonl`, and the overseeing session asked that they be pruned. The criteria of `harness/CYCLE.md` step 10 removed almost nothing: every gap still holds, only the M0 ADRs predate the previous milestone and they were one sentence already, and no finding is of a unit merged before M1.
- Decision: by the purpose of PROMPT_AMENDMENTS item 25 (what every cycle reads holds only what is live): (1) the findings of units merged in a completed milestone are deleted from the log; (2) an ADR of a completed milestone that records a one-off repair, or whose decision an amendment states in full, is cut to its heading and one sentence, and an ADR that a rule, an amendment, or `harness/CYCLE.md` cites stays whole; (3) a gap that is a list of probe names the judges can print is kept as the areas and their counts, with the way to list the names.
- Rationale: nothing that still holds was dropped: every gap is still listed, every decision is still stated, and git history keeps the text (`git log -p -- <file>`).
- Rejected alternatives: raising the budgets (the files would keep growing); leaving the files over budget every cycle.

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

- Date: 2026-11-28 (cycle 28, `M2/objc-headers-provenance`)
- Situation: the review of `M2/root-class` found that the Apache-2.0 headers in `Sources/ObjCRuntime/include/objc/` held constructs that read like the text of the APSL headers of objc4 (§2.2 item 4): the dispatch prototypes with their parameters in a comment, the `OBJC_OLD_DISPATCH_PROTOTYPES` switch, the `YES`/`NO`/`nil`/`Nil` blocks, `OBJC_SUPER`, `OBJC_BOOL_DEFINED`.
- Decision: every such construct is written anew from its documentation page; no header is taken from `ThirdParty/objc4/`, and the module's include directory holds Apache-2.0 files only. Facts the pages do not state are still read in objc4, which §2.1 item 4 allows, and each header says so where it uses one. By header:
  - `objc/objc-api.h`: `OBJC_OLD_DISPATCH_PROTOTYPES` is one `#if`/`#elif`/`#else` of the module's own; that a client's definition stands and that 0 means "cast before a call" are from the page `dispatch-function-prototypes`, and that Swift sees 1 is a fact read in objc4's `runtime/objc-api.h`. `OBJC_EXTERN`: the pages `objc_extern` and `objc_export` declare the macros without a value; the page of every function the macros precede (for one, `objc_setassociatedobject(_:_:_:_:)`) shows its Objective-C declaration beginning with `extern`, and the functions are C functions of libobjc, which C++ names by a linkage specification. C has no such specification and C++ needs it, so the structure is one definition per language; it cannot be written otherwise, and its two lines are the same in objc4 (below). `OBJC_ENUM`, `OBJC_OPTIONS`: the pages `objc_enum` and `objc_options` give the parameters `(_type, _name)` and nothing else. The use, `typedef OBJC_ENUM(type, name) { ... };`, is the one the page `swift/grouping-related-objective-c-constants` shows for `NS_ENUM` and `NS_OPTIONS`; that these two macros are used so is a fact read in objc4's `runtime/runtime.h` and in swiftlang/swift (`lib/ClangImporter/ImportEnumInfo.cpp`). The expansion is derived from that use and from the compiler of the toolchain, by language. In Objective-C (which Swift reads) the type is an enumeration of the name: it is declared as the type's name and begun again, the one way to do both between `typedef` and the braces, with the attributes clang documents (swiftlang/llvm-project, `clang/include/clang/Basic/AttrDocs.td`) for what the page says of each kind, `enum_extensibility(open)` for an enumeration and `flag_enum` for options. Outside Objective-C the pinned clang refuses that declaration (its diagnostic `elaborated-enum-base`, which a test holds). In C the name is therefore the integer type and the constants are an enumeration of that type without a name. In C++ from C++11 on the type is the same enumeration as in Objective-C++, because a header that a C++ and an Objective-C++ file both include must give them one type, or a function that takes it has two names for the linker: C++ has the name of an enumeration as a type without a type definition, so `typedef` there defines a reserved name of the macro's own (`__objc_enum_type_<name>`) for the integer type and the enumeration of the name follows. Before C++11 an enumeration is the integer type in C++ and in Objective-C++ alike; that C++11 is where an enumeration of the name begins is a fact read in objc4's `runtime/objc-api.h`. An option type is the integer type in every C++, Objective-C++ included, because the combination of two enumerators is an integer in C++ and the page says options are combined. A test holds that C++ and Objective-C++ give a function of these types one symbol in C++98, C++11 and C++17. Before this unit the two macros had the first form in every language, which a C or C++ client could not compile. The one-line attribute macros stay: the page `objective-c-macros` names each, and its expansion is the attribute of the pinned clang.
  - `objc/objc.h`: `IMP` is `void (*)(void)` as the page `imp` declares it, or the variadic function that page describes, without a comment in the parameter list. `YES` and `NO` are the Boolean literals of the toolchain's clang, unconditionally (page `boolean-values`). `nil` and `Nil` are each one conditional on the language (page `null-values`: `nullptr` from C++11 on, `__null` in older C++, `((void *)0)` in C), inside a guard that leaves a client's earlier definition alone, as it was before this unit: the page does not say that the header replaces one, and the review of this unit found that replacing it was a change of behavior. `OBJC_BOOL_DEFINED` stays as `#define OBJC_BOOL_DEFINED`, which is the whole declaration on its page.
  - `objc/message.h`: the three functions are declared as `(void)`, as their pages declare them, or with the parameters the pages list; the receiver of `method_invoke` stays nullable: its page states the precondition in prose and no annotation, so the declaration that assumes the least is kept (R62). `objc_super`: the page `objc_super-swift.struct` lists the fields `receiver` and `super_class` in that order, and their pages (`objc_super-swift.struct/receiver`, `.../super_class`) declare them `id receiver;` and `Class super_class;`, in Swift `Unmanaged<AnyObject>` and `AnyClass`. The header writes those two declarations with what the Swift types state, not null and not owned, behind the type, where every declaration of these headers has its qualifiers; a test holds the fields and the initializer to the Swift declarations of the pages. `OBJC_SUPER` stays as its page declares it.
  - `objc/objc-sync.h`: only the two enumerators with their values resembled objc4. They stay: the page `objective-c-enums` names them and the values are facts read in objc4's `runtime/objc-sync.h`.
  - `objc/runtime.h`: `objc_AssociationPolicy` is declared as its page `objc_associationpolicy` declares it, `enum objc_AssociationPolicy : uintptr_t`, without `OBJC_ENUM`, with the five cases in the order of the page, the attribute `enum_extensibility(open)` (Swift has it on the page as an enumeration with a failable `init(rawValue:)`), and a type definition of the same name, because the page of `objc_setAssociatedObject` names the type without `enum`. No page states a value, neither that page nor the five pages of the cases: the five numbers are facts read in objc4's `runtime/runtime.h`, written as decimal numbers. The headings are marked as topics of the documentation page.
  - All nine headers: include guards of the module's own (`NASHI_OBJC_<NAME>_H`).
  - `objc/objc-exception.h`, `objc/NSObject.h`, `objc/NSObjCRuntime.h`, `objc/Protocol.h`: only the include guard was changed; the judge below finds no three lines and no comment that they share with objc4.
- What still coincides with objc4, knowingly: single lines (a type, a function, a field, an enumerator, a one-line macro; among them the pair `#define YES __objc_yes`, `#define NO __objc_no`, two lines; of the four constructs of `M2/objc-headers-paraphrase` exactly five lines, which the judge lists: the two definitions of `OBJC_EXTERN`, the enumerators `OBJC_ASSOCIATION_ASSIGN = 0,` and `OBJC_ASSOCIATION_COPY_NONATOMIC = 3,`, and `struct objc_super {`), and four runs of three lines or more, which the judge lists by their text and excuses by name:
  - `objc/objc.h`: `Class`, `struct objc_object` with its field `isa`, and `id` (page `objective-c-runtime`, "Class-Definition Data Structures" and "Instance Data Types": each declaration as the pages of `class`, `objc_object` and `id` give it).
  - `objc/runtime.h`: `Method`, `Ivar`, `Category`, `objc_property_t`, `struct objc_method_description` and `objc_property_attribute_t` with their fields (the same topic of that page; each declaration as its own page gives it).
  - `objc/objc-sync.h`: the enumeration of `OBJC_SYNC_SUCCESS` and `OBJC_SYNC_NOT_OWNING_THREAD_ERROR` (page `objective-c-enums` for the names; the values are facts read in objc4).
  - `ObjectiveC.modulemap`: an umbrella directory with every header a submodule that exports what it includes, the usual module map of a directory of headers; nothing in it is particular to objc4.
- Judge: `Sources/ObjCRuntime/Tests/HeaderProvenanceTests.swift` fails when a header of the module shares three consecutive code lines of any kind, a whole comment, or six consecutive words of a comment with a file of `ThirdParty/objc4/` whose name ends in one of eight suffixes: `.h`, `.c`, `.m`, `.mm`, `.cpp`, `.s`, `.S`, `.modulemap`. It reads no other file of objc4: not the `.swift`, `.apinotes`, `.d`, `.i`, `.pl` and `.sh` files, the project files, or the files without a suffix. A comment is compared by itself; `//` comments on lines that follow each other are also compared as one comment, and nothing else is joined, so words that objc4 has in one comment and a header has spread over two `/* */` comments, or over a `/* */` comment and a `//` comment, are not found. For the four constructs of `M2/objc-headers-paraphrase` it also compares single lines: the lines of `OBJC_EXTERN`, `OBJC_ENUM`, `OBJC_OPTIONS`, `objc_AssociationPolicy` and `objc_super` in the module share with all of those files the five lines named above and no other. `ObjCFrameworkTests.swift` holds the four to their behavior: the linkage `OBJC_EXTERN` and `OBJC_EXPORT` give in Objective-C and Objective-C++, what the two macros declare in C, C++, Objective-C, Objective-C++ and Swift, the type of `objc_AssociationPolicy` in each, and the Swift types of the fields of `objc_super`. Three lines are excused only inside one of the four runs above; the judge checks that each run is in its header, is shared in full, holds no preprocessor directive, and excuses no line beside it. It also proves on objc4's own headers that it finds such passages, with and without a directive among the lines, and a run of twenty lines without one. `ObjCFrameworkTests.swift` and the program `Runtime` hold the rewritten constructs to their behavior from C, Objective-C (manual and automatic reference counting) and Swift.
- Rejected alternatives: staging objc4's own `objc.h`, `objc-api.h` and `message.h` for the module (they would have to be installed by `Sources/ObjCRuntime/build-frameworks`, outside this unit's files, and they declare functions the documentation does not list); comparing single lines (every documented declaration would fail); counting three shared lines only when one is a preprocessor directive (the first form of the judge: the review found that it passed any run of objc4's code without a directive, however long).
- Not observed: that Swift sees `OBJC_OLD_DISPATCH_PROTOTYPES == 1` and the values of the two enumerations come from objc4, not from an oracle run; the module has no probes yet. A probe that records the `rawValue` of the five cases of `objc_AssociationPolicy` would replace objc4 as the source of those numbers.
- 2026-11-28 (cycle 29, `M2/objc-headers-paraphrase`): the review of this ADR's unit found that `OBJC_EXTERN`, the expansions of `OBJC_ENUM`/`OBJC_OPTIONS`, the values of `objc_AssociationPolicy` and the fields of `objc_super` had been changed at the level of tokens and rested on no cited page. The entries above for the four are those of that unit, each with the pages its structure is from, and the sentence on what the judge covers is corrected. Taking a construct in a header of `ThirdParty/objc4/` was open for each and not chosen: `Sources/ObjCRuntime/build-frameworks` stages the `.h` files of the module's directory alone, so a header of objc4 would have to be installed by that tool and by `ThirdParty/objc4/elf/build`, both outside the unit's files. What a page cannot give is said as such: the expansion of `OBJC_EXTERN` has one form, and the five numbers are facts of the library's interface that no page states. The review of that unit then found that `OBJC_ENUM` named the integer type in C++ and an enumeration in Objective-C++, two C++ types for one name of one header; it is now the same enumeration in both from C++11 on and the integer type in both before, and the reasons the header gave in a comment are here alone.


## ADR-0033 — Four members without a documentation page in the bridge are not settled; a task decides each from swiftlang/swift

- Date: 2026-11-28 (cycle 28)
- Situation: `M2/bridge-minimal` merged (`acdebea3`) and acceptance test 3 passes. Its reviewer found, not as must-fix, that `Sources/Foundation/Bridge/StandardLibrary.m` implements `-[NSObject isNSString__]`, `+[NSString newTaggedNSStringWithASCIIBytes_:length_:]`, `-[NSString _fastCStringContents:]` and `-[NSString _fastCharacterContents]`. None has a documentation page; they come from swiftlang/swift, whose standard library sends them. §2.1 item 1 forbids implementing non-public APIs, and §2 is not open to a decision.
- Decision: the merge is not presented as compliant on this point. `M2/bridge-private-selectors` (critical) is queued ahead of the other M2 tasks: a member the standard library does not send is removed; for one it sends, the standard library of the Nashi target is patched not to send it where that is possible; what then remains is kept undeclared in every header, with the place in swiftlang/swift that sends it on record here and in `docs/known-gaps.md`. M2 is not complete while the task is open (`NOTES_FOR_HUMAN.md`).
- Rationale: the only source used is Apple's official open source (§2.1 item 4), no Apple binary or header was examined, and none of the four is declared as API of Nashi; but whether answering a selector that the open-source standard library sends counts as implementing a non-public API is a question of §2 that the conservative row of §3 does not let the supervisor answer in its own favour.
- Rejected: reverting the merge at once (the facts come from a permitted source and the task settles each member; acceptance tests 4 to 6 do not build on them); recording the four as an exception like ADR-0026 (that ADR is about members the compiler requires of a documented declaration, not about §2.1 item 1).

## ADR-0034 — The four bridge members known from swiftlang/swift stay; `M2/bridge-private-selectors` is closed without running

- Date: 2026-11-28 (cycle 29)
- Situation: ADR-0033 left open whether answering the four selectors the standard library sends is against §2.1 item 1, and queued a critical task to remove them or patch them away. While cycle 29 ran that task, the human answered in the supervising session (PROMPT_AMENDMENTS item 28, commit `78cab7f9`): official OSS is a permitted source for such an API and what is implemented stays.
- Decision: this supersedes the open question of ADR-0033. The four members stay as merged. The run was stopped before it committed; its uncommitted files in `shard-0` (a patch 0024 that made the target's standard library send none of the four, the removal, tests) were discarded, nothing was recorded for the item, its BACKLOG line is ticked, and the shared toolchain tree it had built from 24 patches is rebuilt from main's 23. M2 completion no longer waits for it.
- Rejected: keeping patch 0024 for its own sake (it costs the fast paths of bridged strings and is one more patch to rebase); letting the run finish and reverting it.
- Still open from the same review, not must-fix: `NSMutableArray`, `NSDictionary`, `NSSet`, `NSEnumerator` are empty classes (`docs/known-gaps.md`) until their areas in M4.
