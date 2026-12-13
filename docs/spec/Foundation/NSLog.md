<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSLog

Spec memo of Foundation's two logging functions `NSLog(_:_:)` and `NSLogv(_:_:)` (PROMPT.md §7.6
step 2; queued by ADR-0142 Decision 2). Every statement is an own-words summary of the cited page;
nothing is quoted. "Unspecified: confirm with a probe" marks what the pages leave open; each item
is numbered (U1, U2, ...) and names the inputs and the answers a probe must tell apart. "Oracle
results" records only what a cited golden holds; "Not probed" lists what remains.

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart, read as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`).

| Tag | Page |
|---|---|
| [Log] | https://developer.apple.com/documentation/foundation/nslog(_:_:) |
| [Logv] | https://developer.apple.com/documentation/foundation/nslogv(_:_:) |
| [fmtSpec] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html (not fetched again; summarized in `docs/spec/Foundation/String.md`, "Format initializers") |
| [stringBridge] | https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/String/String%2BBridging.swift |
| [TI] | `docs/spec/Foundation/TypeIndex.md` and its public goldens `Foundation/TypeIndex/compile_NSLog`, `Foundation/TypeIndex/compile_NSLogv` |

## Scope

- In: the two entries of `api-docs/Foundation.json` of kind `function` named `NSLog(_:_:)` and
  `NSLogv(_:_:)`, moved here from `Foundation/TypeIndex`. Their compile probes are to be named
  `Foundation/NSLog/compile_func_NSLog` and `Foundation/NSLog/compile_func_NSLogv` (the names the
  entries carry).
- Out: `NSLogPageSize()` (a memory-page function whose name only begins with `NSLog`; it stays in
  `Foundation/TypeIndex`); the unified logging system (`os_log`, `Logger`), which is another
  module; the format machinery itself, which `Foundation/String` specifies for
  `String(format:)`.

## Declarations

- [Log] `func NSLog(_ format: String, _ args: any CVarArg...)`. Available iOS 8.0, iPadOS 8.0,
  Mac Catalyst 8.0, macOS 10.10, tvOS 9.0, visionOS 1.0, watchOS 2.0; not deprecated. Both
  functions are grouped under "Diagnostics and Debugging".
- [Logv] `func NSLogv(_ format: String, _ args: CVaListPointer)`. Available iOS 2.0, iPadOS 2.0,
  Mac Catalyst 13.0, macOS 10.0, tvOS 9.0, visionOS 1.0, watchOS 2.0; not deprecated.
- Neither returns a value and neither throws.

## Documented behavior

- [Log], [Logv] Each sends an error-level message to the system's log facility. [Log] says
  nothing beyond that one line; [Logv] carries the discussion, and `NSLog` is the variadic form
  of it (the page of `NSLogv` recommends `NSLog` for normal use).
- [Logv] The message is the format filled from the arguments by the same rules as `NSString`
  formatting ([fmtSpec]): the specifiers are not exactly C's `printf` ones (`%@` takes an object).
- [Logv] What is logged is the filled-in text preceded by a time stamp and the process id. A
  line break is appended unless the format already ends with one.
- [Logv] Besides the system log, the message also goes to the standard error descriptor when that
  descriptor is a terminal or has been redirected from its default destination. Sending it
  anywhere else needs a logging facility of one's own.
- [Logv] Calls are serialized within the process: one thread logs at a time and each write is
  complete before the next one starts. They are not serialized with the C standard I/O library,
  and they do not affect it: in particular nothing buffered there is flushed.
- [Logv] A caller of `NSLogv` must build the argument list itself (in C with `va_start`, ended with
  `va_end`). In Swift that list is a `CVaListPointer`, as `withVaList(_:_:)` gives one.

## What a probe can read

The line itself is not a stable datum: its time stamp and process id differ from run to run, and
the goal of this item forbids recording it. A probe can still point descriptor 2 at a temporary
file (`tmpfile`, `dup2`), which [Logv] counts as redirected, and record facts that do not change
between runs (U7). What a probe can read through public API is:

- that the call returns (the probe records a value after it);
- the effect on the arguments: how often the object behind `%@` is asked for its description;
- the probe's own state around the call (values written to stdout buffers, other threads);
- from a redirected standard error: whether anything arrived, how the text ends, how many line
  feeds and lines it has, and whether its beginning has a given shape.

## Unspecified: confirm with a probe

- U1. Return for each kind of format argument. For each call below the probe records `true`
  after the call; the answers to tell apart are "returns" or "the process ends" (which leaves no
  golden; a run that ends is recorded under "Not probed" with its inputs, never with its message):
  `NSLog("plain")`, `NSLog("")`, `NSLog("ends with newline\n")`, `NSLog("two\nlines")`,
  `NSLog("%d", Int32(-7))`, `NSLog("%ld", Int.max)`, `NSLog("%u", UInt32.max)`,
  `NSLog("%x %X %o", 255, 255, 8)`, `NSLog("%f %e %g", 1.5, 1.5, 1.5)`,
  `NSLog("%@", "swift string")`, `NSLog("%@", NSString(string: "ns"))`,
  `NSLog("%@", NSNumber(value: 3))`, `NSLog("%@", [1, 2] as NSArray)`, `NSLog("%c", CChar(65))`,
  `NSLog("%%")`, `NSLog("%2$@ %1$@", "a", "b")`, `NSLog("non-ASCII é 日本 😀")`,
  a format of 1,000 characters, `NSLog("%@", ...)` with a text of 1,000 characters, and `NSLog`
  with 20 `%d` arguments. A format of 10,000 characters was asked too and is under "Ended the
  process".
- U2. `NSLogv` through `withVaList`: `withVaList([Int32(42)]) { NSLogv("%d", $0) }`, the same with
  `[]` and format `"no args"`, and with `["x" as NSString]` and format `"%@"`; record `true` after
  each and the value `withVaList` returns when the closure returns a sentinel after the call
  (e.g. `7`).
- U3. Description calls. An `NSObject` subclass whose `description` override counts its calls,
  passed once to `NSLog("%@", obj)`: record the count after the call (0, 1 or more). The same
  object passed twice (`NSLog("%@ %@", obj, obj)`) and once through `NSLogv`: record each count.
  A second subclass that also overrides `description(withLocale:)` (if visible) records which of
  the two counters moves.
- U4. Concurrency. Eight threads (`DispatchQueue.concurrentPerform(iterations: 8)`) each call
  `NSLog("%d", i)` 50 times; record that all 400 calls returned (a counter guarded by a lock reads
  400 after the block).
- U5. Main-thread requirement: a call from a background `Thread` and from a `DispatchQueue.global()`
  task, waited on with a semaphore; record `true` from each (returns or not).
- U6. Standard I/O untouched: after `print("x", terminator: "")` into a stdout that `setvbuf`
  made fully buffered, call `NSLog("y")` and record whether the subsequent `fflush(stdout)`
  returns 0. Separate probes read a fully buffered stream through its pipe after logging
  and after flushing it.
- U7. The text on a redirected standard error. Each probe records booleans and counts only.
  `NSLog("captured %d", Int32(7))` and `NSLogv("%@ %d", ...)`: anything written, and whether the
  text ends with the message and one line feed. `NSLog("")`, `NSLog("tail\n")`,
  `NSLog("tail\n\n")`: the number of line feeds. `NSLog("%@", "from argument\n")`: one line feed
  or two, which tells whether the rule of [Logv] looks at the format or at the filled-in text.
  Two calls: two lines in call order. Four iterations of 20 calls: whether all 80 messages end a
  line of their own. One call: whether the text starts with `dddd-dd-dd dd:dd:dd` and whether
  it holds `[` followed by the process id ([Logv] names a time stamp and the id, not their form).
  `NSLog("%@", "")` and `NSLogv("%@", ...)` with one empty `NSString`: whether anything is
  written and the number of line feeds. The empty-format case alone cannot tell
  two rules apart: if only an empty format suppresses output these write a line, and if an empty
  filled-in message does they write nothing.
- U8. What `%@` prints and what it passes. An object whose `description` returns a different
  marker on each call (`call-1;`, `call-2;`, ...) is logged once, twice in one call and once
  through `NSLogv`, and one whose `description(withLocale:)` does so is logged once: each probe
  records the call count and the call indices found in the captured text, in order. An object
  whose `description(withLocale:)` notes its argument is logged by `NSLog` and, twice, by
  `NSLogv`: each probe records how many calls received `nil` and how many an `NSLocale`.
- U9. The rest of the prefix, as shape only. The number of fraction digits after the seconds (0
  for none) and whether an offset sign or a space comes next; whether the process name or a space
  stands right before `[`; whether `:` and digits follow the process id, then `] ` and the
  message; and whether that field stays the same for two calls on one thread and differs for a
  call on another thread. An `NSLogv` call records its fields too.
- U10. Order of description calls across distinct objects. Objects that append their names to one
  shared history, each returning a marker with its name and position in that history, are logged by
  `NSLog("%@ %@", a, b)`, by `NSLog("%2$@ %1$@", a, b)` and by `NSLogv` with two arguments named
  in reverse; each probe records the history and the markers printed. The answers to tell apart:
  whether the calls go through all objects and then through all again (`a b a b`) or finish one
  object before the next (`a a b b`), and whether a pass follows the order of the arguments or the
  order in which the format names them.

- U11. Time zone of the stamp. The pages name a time stamp without a zone. With the `TZ`
  environment variable set to a zone of fixed nonzero offset (`Asia/Kathmandu`, +05:45, for
  `NSLog`; `Pacific/Marquesas`, -09:30, for `NSLogv`) and, on Darwin, the cached system time
  zone reset (`NSTimeZone.resetSystemTimeZone()`), each probe records whether that zone took effect and
  whether the stamp's hour and minute are those of that zone or of UTC at the time of the call
  (`u11_stamp_zone`, `u11_stamp_zone_logv`). The answers to tell apart: the process's local zone,
  UTC, or neither (both false).

## Oracle results

- [TI] With `import Foundation`, a probe that forms the function reference `NSLog(_:_:)` builds
  and runs (`Foundation/TypeIndex/compile_NSLog`, `compiled` = true), and so does one that forms
  `NSLogv(_:_:)` (`Foundation/TypeIndex/compile_NSLogv`, `compiled` = true).
- The area compile probes `compile_func_NSLog` and `compile_func_NSLogv` each record
  `compiled = true`.
- U1. Every retained `u1_*` probe records `returned = true`, including dynamic width and
  precision (`u1_width_precision`), both 1,000-character cases, and the 20-argument call.
- U2. `u2_logv_int`, `u2_logv_no_args`, `u2_logv_object`, `u2_logv_empty_format`, and
  `u2_logv_mixed` each record `returned = true` and `closure_value = 7`.
- U3. `u3_once` and `u3_logv` record two description calls each. `u3_twice` records four,
  and `u3_unused_argument` records zero. `u3_with_locale` records zero plain calls and two
  locale calls.
- U4. `u4_concurrent` records 400 returned calls and `u4_concurrent_logv` records 200.
- U5. `u5_background_thread`, `u5_global_queue`, and `u5_global_queue_logv` each record
  `returned = true`.
- U6. `u6_stdout_fflush` records `buffered = true` and `fflush = 0`.
  `u6_stream_not_flushed` reads zero bytes after logging and one after flushing.
  `u6_stream_not_flushed_logv` reads zero bytes after logging and seven after flushing.

- U7. `u7_stderr_message` and `u7_stderr_logv` both record a write ending in the expected
  formatted message and LF. `u7_stderr_empty`, `u7_stderr_empty_argument`, and
  `u7_stderr_logv_empty_argument` each record no write and zero line feeds. Both entry points
  suppress output when the nonempty format `%@` produces an empty message. The
  single and double trailing-newline cases (`u7_stderr_trailing_newline` and
  `u7_stderr_two_trailing_newlines`) record one and two line feeds respectively.
  `u7_stderr_newline_argument` records one LF even though the format itself ends in a
  specifier. This differs from the rule as worded in [Logv]: the final LF in the
  formatted message is sufficient. `u7_stderr_two_calls` records two lines in call
  order, and `u7_stderr_concurrent` records 80 lines with 80 whole messages.
  `u7_stderr_prefix` records the date-time shape described under U7 and an opening
  bracket followed by the process ID.
- U8. `u8_printed_once`, `u8_printed_logv`, and `u8_printed_localized` each record two
  calls and only the second result in the message. `u8_printed_twice` records four calls
  and the third and fourth results, in that order, for two occurrences of the same object.
  `u8_locale_argument` records two calls with `nil` and none with an `NSLocale`.
  `u8_locale_argument_logv` records four calls with `nil` and none with an `NSLocale`.
- U9. `u9_prefix_fraction` records three fraction digits followed by a space.
  `u9_prefix_process_name` records the process name immediately before the opening bracket.
  `u9_prefix_thread_id` records a colon and digits after the process ID, then the closing
  bracket, a space, and the message. `u9_prefix_two_threads` finds the field on all three
  lines, with the same value on one thread and a different value on another.
  `u9_prefix_logv` records a point after the seconds, the name before the bracket, a colon
  after the process ID, and the closing bracket and message at the end.
- U10. `u10_two_objects` records description order `a, b, a, b` and printed markers
  `a3, b4`. `u10_two_objects_positional` records `b, a, b, a` and prints `b3, a4`,
  following the order of specifiers in the format. `u10_two_objects_logv` records
  `y, x, y, x` and prints `y3, x4`.
- U11. `u11_stamp_zone` (Asia/Kathmandu) and `u11_stamp_zone_logv` (Pacific/Marquesas)
  both record that the configured zone took effect and that the stamp's hour and minute
  matched local time. Both record that the stamp did not match UTC.

## Ended the process

- `NSLog(String(repeating: "a", count: 10_000))`, the global function (no receiver), a format of
  10,000 characters without a specifier and no argument: the call was followed by no record within
  the oracle's time limit, and the oracle terminated the host (public probe `u1_long_format`,
  2026-12-13, discarded; no golden). Precondition: none can be given; one length was observed, and
  the run does not tell the call apart from the capture of the host's console. One step short and
  nearest inputs: `u1_format_1000` and `u1_argument_1000`.

## Not probed

- A format or filled-in text longer than 1,000 characters.
- A format whose specifiers ask for more arguments than are given, or for an argument of another
  type (`NSLog("%@", 5)`, `NSLog("%s", "swift")`, `NSLog("100%")`): C variadic rules make these
  undefined, so a probe may end the process. If one is probed it is bounded by the cases of U1 that
  return, and only "returned" or "the process ended" is recorded.
- The values of the time stamp and the process id, the fraction of a second, and the values of
  any further field: they differ between runs or hosts, and the goal excludes the line. U7, U9 and
  U11 ask only for the shapes and booleans named there.

## What Nashi does

- [stringBridge] The Swift overlay conforms `String` to `CVarArg`. Nashi passes its
  bridged NSString to the formatter, so a native string works with `%@`.
- Both functions use the formatting machinery shared with `String(format:)` and send the
  resulting UTF-8 message directly to the standard error descriptor. Empty formatted messages
  produce no write, as observed in U7 for an empty format and for `%@` with empty text.
  The prefix formats the call time from `Date()` in the process's local zone as
  `yyyy-MM-dd HH:mm:ss.SSS` (U9, U11).
  It then includes the process name and the bracketed process ID and POSIX
  thread identifier separated by a colon. Concurrent writes are serialized and leave C
  standard I/O buffers alone. A newline is appended when the formatted message lacks a final LF.
- Object formatting uses `descriptionWithLocale:` with `nil` when the object implements it
  and uses its regular description otherwise. Argument slots are read before calling any
  description method. One pass calls the description of each object occurrence in format
  order. The formatting pass calls each description again and uses those results.
