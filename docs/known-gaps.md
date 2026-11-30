# Known gaps

Things Nashi does not do, with the reason. Entries are added by the decision rules of PROMPT.md §3.

| Gap | Reason | Since |
|---|---|---|
| HEIC / HEVC image decoding | Patent-royalty codec; never bundled. Available only as an optional external library when one is installed (PROMPT_AMENDMENTS item 20, ADR-0012); absent otherwise. Not yet implemented. | 2026-11-23 |

## Foundation (baseline areas, before M4)

Public probes whose golden the toolchain's Foundation does not match on Linux (FAIL or TRAP at the baseline gate, PROMPT_AMENDMENTS item 24). They stay out of `PASSING.txt` and are queued under M4 in `BACKLOG.md`.

- 2026-11-25 403 public probes in thirteen areas: IndexSet 11, URLComponents 3, Measurement 1, String 26, Data 14, Date 22, Calendar 23, NumberFormatter 144, JSONDecoder 10, JSONEncoder 2, URL 41, DateFormatter 98, ISO8601DateFormatter 8. In each area they are the probes `conformance/PASSING.txt` does not list (`tools/conform --filter Foundation/<Area>` prints each).
- 2026-11-24 `Foundation/IndexSet`: the 17 conformance-requirement members added to api-docs in review point at the conformance compile probes; no compile probe binds each member to its documented type (out-of-scope part of a must-fix finding, cycle 11).
- 2026-11-24 `Foundation/IndexSet`, `Foundation/URLComponents`: probes that record several values under one id, and compile probes that cannot tell a `Range<Int>` overload from the generic one or verify `@discardableResult`, were kept as they are (cycle 11).

- 2026-11-24 `Foundation/NumberFormatter`, `Foundation/JSONDecoder`: behaviors only a holdout probe observes, reported out of scope by the fixers and left open (R60): `multiplier` under a per mille pattern; assigning nil to `perMillSymbol`, `currencyGroupingSeparator`, `positiveSuffix`.
- 2026-11-24 `Foundation/JSONEncoder`: `encode_struct_key_order_unsorted` was discarded after a quarantine (2026-11-25); no probe observes the order of unsorted keys, and the implementation may order them in any way the documentation permits.

## Combine

- 2026-11-29 `Combine/AsyncValues` (cycles 38 and 39, 9 open): no golden decides an element beyond the demand of the throwing iterator (Nashi traps), a kept failure after a task's cancel (memo C3 to C5, R63).
- 2026-11-29 `Combine/Sequence` (cycle 41, 6 open): the trap of `Optional.Publisher.output(in:)` from an end of `Int.max - 1` is the edge of the crashed inputs; no golden bounds it from below.
- 2026-11-29 `Combine/Buffering` (cycle 37, 7 open): no golden decides a completion after a cancel inside `receive(_:)` or a failure inside the buffer's first request; `dropOldest` trap queued (R64).
- 2026-11-29 `Combine/Debugging` (cycle 36, five open): no golden decides a subscription handed to `handleEvents` or `print` after a completion or a cancel, a completion before any subscription, or the description of `Subscriptions.empty` (Nashi answers "Empty"); the oracle's diagnostic for `HandleEvents.init` without `receiveRequest:` is not on record.
- 2026-11-29 `Combine/Future` (cycle 35, seven open): no golden decides a settled future's hold on a waiting subscriber without demand, a promise called inside `receive(subscription:)`, or `request(.none)` after a cancel or a delivery (Nashi traps); memo items D5, F34 (R63).
- 2026-11-29 `Combine/Connectable` (cycle 34, seven open): no golden decides a cancel during `connect()` of `autoconnect()`, a `multicast` closure reaching its publisher, the mirror children of a `PassthroughSubject` subscription, or that `Autoconnect` cannot be subclassed; the memo keeps "Unspecified" items as worded before the run (R63).
- 2026-11-28 `Combine/Timing` (cycle 33, four open): the five subscriptions answer made-up descriptions; no golden separates subscription from first element in `throttle`, or decides a request or cancel between an upstream's completion and its delivery.
- 2026-11-28 `Combine/Schedulers` (cycle 31, five open): no golden observes `Stride.seconds(_:)` of a non-finite `Double`, or a completion before the subscription through `receive(on:)`.
- 2026-11-28 `Combine/ErrorHandling` (cycle 31, eight open): the traps of `catch`, `tryCatch` and `retry` hold in states no golden observes (after `cancel()`, after the end, a second failure before the handover).
- 2026-11-29 `flatMap` (cycle 40, s234): the simulator's order among inner publishers under `request(.unlimited)` varied between runs; Nashi takes creation order.
- 2026-11-28 `Combine/Flattening` (cycle 29, six open): no probe settles a finite-to-unlimited request of `flatMap` with inner publishers active, a late hand-over in `switchToLatest` after a failure or cancel, or `request(.none)` after the end; the memo says how holdout probes derive from public ones (R56).
- 2026-11-28 `Combine/Combining` (cycle 28, five open): no golden decides an element of `combineLatest` or `zip` after its own `.finished`, a `.finished` of `merge` after a failure, or an early end in `zip`; `combine_latest_same_subject` was discarded (cycle 34).
- 2026-11-27 `Combine/SequenceOperators` (cycle 27, four open): no golden decides `drop(untilOutputFrom:)` whose second publisher ends inside its subscription, `output` after a cancel or with an empty range above zero, or the identities of `prefix(untilOutputFrom:)` (three discarded, cycle 34).
- 2026-11-27 `Combine/Reducing` (cycle 26, five open): no golden decides a `try` closure that throws after it made the upstream finish, a cancel inside a deciding closure, or an overflowing request of `collect(_:)`.
- 2026-11-27 `Combine/Filtering` (cycle 24, five open): Nashi traps on a memo line alone where the simulator crashed (an element before the subscription to the `try` and `removeDuplicates` operators, `replaceError` without demand).
- 2026-11-26 `Combine/Mapping` (cycle 23): two `scan` probes were discarded (cycle 34), so no golden shows a second subscriber of `scan` that arrives after elements; `Just(x).map(\.name).upstream.output[keyPath:]` builds on Nashi and not with Xcode.
- 2026-11-26 `Combine/Published` (cycle 22, open): the publisher of an `ObservableObject` without published properties is kept in a table that is pruned only at 64 entries, so its subscribers outlive the deallocated object for an undetermined time.
- 2026-11-26 `Combine/Subjects` (cycle 21, open): no golden decides whether a subject asks a subscription sent after `.finished`, or after its only subscriber cancelled, for values, what `request(.none)` on a subject's subscription does.
- `docs/spec/Combine/Subjects.md` (cycle 22): eight wording findings open.
- 2026-11-26 `Combine/Sink` (cycle 20, open): `request(.none)` on the subscription of `Just` has no golden and Nashi traps there in every state (queued, R64); mirrors, release after the end and a racing `cancel()` are unprobed.
- 2026-11-25 `Combine/Protocols` (cycle 19, open): no probe observes `Subscribers.Demand` below zero and Nashi traps there, against the pages that say `max(0)`; queued (R64).


## Foundation on the target (for `M4/probe-stage-on-target`)

- 2026-11-30 `M4/foundation-value-types` (ADR-0041): Nashi's `Foundation` for the target now exports swift-foundation (`Data`, `Date`, `URL`, `URLComponents`, `TimeZone`, `Locale`, `Calendar`, `JSONEncoder`, `JSONDecoder`, the property-list coders, `UUID`, `Decimal`, `IndexPath`, `AttributedString`, the format styles, `FileManager`, `ProcessInfo`) and the C library. Not yet provided, each checked by compiling `import Foundation` and the name for the target:
  - used by ProbeKit, the probe host or the oracle host core: `RunLoop`, `Timer`, `FileHandle`, `NSNumber`, `NSLock`, `Thread`, `NSNull`, `NSTimeZone`, `NSDictionary`, `JSONSerialization`, `NSStringFromClass`, `Bundle`, and `DispatchTime` (the target has `libdispatch.so` and no module `Dispatch`);
  - value-type areas of M1 that swift-foundation does not hold (they are in swift-corelibs-foundation): `NumberFormatter`, `DateFormatter`, `ISO8601DateFormatter` and the other `Formatter` classes, `IndexSet`, `Measurement` and the units, `CharacterSet` and the `String` members that take one, `Notification`, `URLResourceValues`;
  - the other classes of the Objective-C layer (`NSData`, `NSDate`, `NSURL`, `NSError`, `NSValue`, `NSSet`, the mutable classes, coders, predicates, `UserDefaults`, `Process`, `URLSession`), and with them every bridge between a value type and its class (`Data as NSData`).
- 2026-11-30 the same unit, differences from iOS that the build has: a type of swift-foundation describes itself with its module (`FoundationEssentials.Data`; the Linux baseline does the same); `#Predicate`, `#Expression` and `#bundle` are declared and have no plugin; `URL.homeDirectory` and the current time zone take the branches upstream gives the simulator; ICU is the official toolchain's library, not built from the pinned sources; x86_64 is untried.

## ObjC runtime (`ThirdParty/objc4`, the ELF port)

- 2026-11-28 `M2/bridge-minimal` (cycle 28, seven open; `harness/review-findings.jsonl`): four members without a documentation page, which stay (PROMPT_AMENDMENTS item 28, ADR-0034); `NSMutableArray`, `NSDictionary`, `NSSet`, `NSEnumerator` are empty classes.
- 2026-11-28 `M2/objc-headers-paraphrase` (cycle 29, nine open; ADR-0032): the lines of `OBJC_EXTERN`, the association values and the fields of `objc_super` differ from objc4 by tokens only, which the single-line judge passes; fixed underlying types warn in C++98; `nil` is `nullptr` in every C++ mode.
- 2026-11-26 `M2/objc4-elf` (cycle 23), not ported (`ThirdParty/objc4/elf/README.md`): **x86_64** (no ELF messenger: `elf/build` exits 2 and `toolchain/tests/test_objc4.py` fails there, so `make check` is red on an x86_64 host; this aarch64 machine cannot run one); blocks as method implementations (`imp_implementationWithBlock` aborts); upstream's tests are not run.
- 2026-11-26 `M2/objc4-elf` (cycle 23, ten findings open, none must-fix; in full in `harness/review-findings.jsonl`): old method caches are never freed in a multithreaded process; the thread count needs a readable `/proc/self/stat`.
- 2026-11-26 `M2/blocks-runtime` (cycle 23): blocks are objects over the toolchain's BlocksRuntime; the names of the three block classes are placeholders until `Foundation/BlockClasses` observes them (queued).

## Toolchain (the patch series of the Swift fork)

- 2026-11-28 `M2/patch-rebase` (cycle 31, acceptance test 6). From 6.4.2 to the pinned 6.4.3 `toolchain/rebase` applies all 23 patches, but upstream changed none of the files they touch, so no merge decided anything. Over a minor release the series does not move mechanically: on 6.3.3 three of 23 conflict (0004, 0021, 0022). Procedure: `toolchain/README.md`.

## Harness

Left open by PROMPT_AMENDMENTS item 22(d): real, but no judge gives a wrong verdict. Each is in full in `harness/review-findings.jsonl` under its unit.

- `Combine/fuzzer`, `fuzz-exclusions`, `fuzz-2` (cycles 40 to 42): 24 open; five cases of `fuzz-2` have no golden (queued).
- `Combine/fuzz-exclusions` (cycle 43, 6 open): the rules X12 to X14 are as narrow as the one recorded case each, so nearby shapes not tried in the simulator are still generated (a `prepend` before the `tryMap`, two passing operators between `replaceEmpty` and `retry`, a counted `flatMap`) and may end the host or run unstable in `fuzz-3` to `fuzz-5`; `check.py` does not pin what an excluded seed now gives; the comment of `mutate` on kind 1 is out of date; s14256 differs on Linux (queued with `Combine/Buffering`).
- `M3/area-loop-no-implementation` (cycle 43, 7 open): an implementer that left files uncommitted or gave up now reaches the gate and a `sendback` that reverts the memo and goldens, where the run was `lost` before; a dead branch and dead assertions of the earlier behavior remain in `area-loop.js` and `test_workflow_merge.py`; a workflow changed during a cycle is launched by `scriptPath`, since the name gives the script the session loaded at its start.
- 2026-11-28 `tools/api-coverage` (cycle 33, nine open): traps outside `Sources/<Module>/` or inside comments are misread; the fewer-than-three list counts by name, skips types and requirements and never reads the holdout; `--verdicts` and `PASSING.txt` are trusted unchecked; any version counts as current iOS.
- 2026-11-28 `M3/coverage-audit`: `make check` does not run `tools/tests/test_api_coverage.py`. A step of the Makefile must be entered in `MakeCheck.BY_GROUP` of `harness/tests/test_check_scope.py`, which lay outside the unit; with the line `$(call reached,harness)python3 tools/tests/test_api_coverage.py` alone that test fails 28 times. Queue both lines as one task.
- 2026-11-28 `M2/build-with-nashi-toolchain` (cycle 32, ADR-0036; eight open, none must-fix): the probes, ProbeKit and the probe host are built with the official toolchain only, so a difference on the Nashi target alone is caught by compilation and the acceptance tests, not by a probe, until `M4/probe-stage-on-target`.
- 2026-11-28 open from cycle 28 (`M2/oracle-daemon-start`, eleven): a run job left queued after exit 6 gets no daemon and each retry queues another (R57); exit 6 also means a busy Mac; `oracle/README.md` lacks `--area` and `--unreachable`.
- 2026-11-28 open from cycle 27 (`M2/root-class`, ten open): a program linked with `libobjc.so` alone still gets the port's `description` that answers nil and no forward handler.
- 2026-11-27 open from cycle 27 (`M2/libdispatch-notice`, five): the notices name libdispatch but not the `libBlocksRuntime.so` copied beside it, and give it the kind `toolchain` ("not bundled") although it ships.
- 2026-11-27 `M2/stdlib-overlays` (cycle 26, six open, none must-fix): a Swift program that passes a closure to ObjC as a block links only with `-lBlocksRuntime` by hand; the libraries are built for one iOS version, so a few later declarations are accepted unguarded.
- 2026-11-28 open from cycle 25 (`M2/conform-build-memory`): the line of `harness/limited` that names the memory limit may reach the build log late or glued to a cut line; smaller points of `NASHI_MEM_MAX` and of the bound of a part.
- 2026-11-27 open from cycle 25 (`M2/stdlib-objc-interop`): `-[SwiftObject zone]` answers nil and the runtime presents patch version 0, neither observed on the simulator; `__isPlatformVersionAtLeast` answers 0 for every platform id but iOS; smaller points on `toolchain/build`.
- 2026-11-27 open from cycle 24 (`M2/conform-pending-cost`): two cases in which a kept `build_error` entry is not tried again (`conformance/ProbeKit/Linux/README.md`; remove `excluded.json`).
- 2026-11-27 open from cycle 24 (`M2/conform-filtered-build`): a public-only build under a filter decides for the wider `--holdout` build; `--record --filter` records verdicts of the narrower build.
- 2026-11-27 open from cycle 24 (`M2/clang-objc-default`): clang gets the Apple runtime and `objcrt.o` from a configuration file found by the triple's name, with four edge cases (`-r`, `-nostartfiles`, a one-component OS version, x86_64) that a patched clang driver would remove.
- 2026-11-26 open from cycle 22 (`M2/target-availability`): patch 0004 falls back to the pinned iOS 26.2 only for an all-zero triple version, so a kernel-style version in the triple is read as an iOS version; smaller points of the README and the tests.
- 2026-11-26 open from cycle 21 (`M2/judges-by-change`): when `tools/check-scope` answers the queue and then fails inside the Makefile's own call (a transient `swift package dump-package` failure), the unit is reported as a sendback though no judge ran (record such a result as lost, not as a failure).
- 2026-11-26 open from cycle 20 (`M2/acceptance-in-check`): `NASHI_TOOLCHAIN_DIR` means two different directories in `harness/env.sh` and `toolchain/acceptance/README.md`; `test_run.py` has no test that changes what test 5 prints and reads `make -n` only.
- 2026-11-26 open from cycle 20 (`M2/check-during-build`): two short `toolchain/build` jobs during one `make check` can remove the kept compiler copy under the running tests; a read error on a good record when a job begins removes it.
- 2026-11-25 `tools/license-check`: it reads `harness/review-findings.jsonl` like source, so a finding that quotes an Apple license header marker or an APSL SPDX line fails `make check` (reword the marker when appending).
- 2026-11-25 open from cycle 18, none must-fix: a `toolchain/build` job killed with SIGKILL leaves the build running and holding the lock; `tools/license-check` searches `NOTICE` by substring.
- 2026-11-25 `tools/conform --discard`, `harness/oracle-daemon --forget`: left open from `M1/quarantine-discard`: removing the last line of a `quarantine.txt` without a final newline also drops the newline of the line before; a cache entry with status `golden` is forgotten without a refusal.
- 2026-11-25 `conformance/ProbeKit/Linux/runner.py`: open from `M1/runner-exclusion-reuse` and `M1/area-loop-long-commands`: an exclusion kept under an equal signature is not confirmed by a build; the long-judge pid file is never removed and distinct ids can map to one run directory; `burndown` still runs `make conform` in the foreground.
- 2026-11-24 `harness/build-daemon`: a probe build that includes the holdout leaves diagnostics and probe names in `.harness/build/` and `.build/out`, which no hook closes to implementers; needs a sealed build mode or a hook rule (from `M1/linux-probe-runner`).
- 2026-11-24 holdout names outside holdout-named paths (in full in `harness/review-findings.jsonl`): the job file `oracle/queue/<id>.json`, the oracle report, the Mac's `<work>/shots/<id>/`, and the public `conformance/quarantine.txt` for a quarantined holdout probe (`M2/quarantine-holdout-path` queued).
- 2026-11-24 `tools/gen-registry`: the JSON table on standard output includes holdout rows, and `oracle/OracleHost/run.py` and `conformance/ProbeKit/Linux/runner.py` read it that way (from `M1/gen-registry`).
- 2026-11-24 shard worktrees: `tools/conform` leaves untracked `conformance/STATUS.json` and `PASSING.txt` in a shard, and `make check` run there then stops at `tools/readme-check` (status block out of date); the merge queue's worktree is not affected (from `M1/target-apps`, `M1/baseline-gate`).
- 2026-11-24 `tools/api-usage`: `docs/api-usage.md` holds the 300 most referenced types and members without totals or module attribution, so a cumulative top-95% list cannot be read from it; `--check` compares only names where the clones are absent.
- 2026-11-29 `fuzz-loop`, `M3/regressions-in-gate` (cycle 41, 13 open): with several groups' cases in a shard, `make check` and `make conform` fail for each fixer until every group is fixed; a sent-back unit of cases is dropped; a unit that deletes a case or rewrites its `expected` passes the judges; `NASHI_CONFORM_SELFTEST` skips the cases without saying so.
- `M4/oracle-build-blame` (cycle 43, 7 open, none must-fix): the number of builds is still linear in the number of failing probes after the alone stage; a probe that compiles only beside another requested probe is `build_error` when the joint build fails; a worker that raises leaves `<work>/build/alone`; details quote paths that no longer exist.
- `M4/foundation-value-types` (cycle 43, 7 open, none must-fix): `import Foundation` exports every public declaration of swift-foundation's modules and of `Glibc`; the non-Darwin branches (`FileManager.urls(for:in:)` and others) are not in the list of differences; the cache key and the entry check are weaker than their docstrings say.
- `Combine/fuzz-exclusions` (cycle 43, second run, 5 open): X13 is widened from one host exit with no bounding case run; `first`, `firstWhere` and `outputAt` are not in `handingOn`; four entries of the list can never decide the rule.
