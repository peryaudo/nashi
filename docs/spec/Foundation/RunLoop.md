<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/RunLoop

Spec memo for the class `RunLoop` (the loop of the current and of the main thread, its modes,
the methods that run it, timers and ports as what a mode holds, blocks and messages queued with
`perform`), for the structure `RunLoop.Mode`, and for the class `Timer` (scheduled and
unscheduled, repeating and not, `fire()`, `invalidate()`, the fire date, the interval, the
tolerance, the user info), with the class `Port` as far as two members of `RunLoop` name it
(PROMPT.md §7.6 steps 2 and 3). Every statement under "Documented behavior" is an own-words
summary of the cited source; nothing is quoted. "Unspecified" marks what the sources do not say;
each such item states the inputs that make the open answers differ and the value that tells them
apart. No statement under "Documented behavior" rests on an observation; what the oracle run
answered is under "Observed by the oracle" (K2, B5, and the answer to every Unspecified item
with the public probe whose golden shows it).

The area is not a baseline area: its declarations lie under `Sources/Foundation/RunLoop/`, a
critical path, and are implemented there for the Nashi target ("What Nashi declares", "The
implementation").

The reference pages say what each method is for, when a run method returns at once, that a
timer is no input source, how a repeating timer keeps to its schedule, and what `invalidate()`
and `fire()` do. The order of events inside one run, the meaning of a mode, and the recursion of
runs are said by the archived threading guide and by the pages of Core Foundation's run loop,
with which the class shares its loop and of whose timer type `Timer` is the bridged counterpart.
No source gives the raw strings of the two modes, what a run returns when the limit has already
passed, whether a queued block or message makes an otherwise empty mode runnable or ends a run,
the order between timers, blocks and messages that are ready together, what `limitDate(forMode:)`
does to a timer that is due, or what the properties of a timer read after it has fired or been
invalidated.

## Sources

Fetched 2026-12-01, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guides were read as the HTML
pages named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [R] | https://developer.apple.com/documentation/foundation/runloop (overview, the lists of members and conformances) |
| [Rcur] | https://developer.apple.com/documentation/foundation/runloop/current |
| [Rmain] | https://developer.apple.com/documentation/foundation/runloop/main |
| [Rcm] | https://developer.apple.com/documentation/foundation/runloop/currentmode |
| [Rlim] | https://developer.apple.com/documentation/foundation/runloop/limitdate(formode:) |
| [Rcf] | https://developer.apple.com/documentation/foundation/runloop/getcfrunloop() |
| [RaddT] | https://developer.apple.com/documentation/foundation/runloop/add(_:formode:)-392ag (a timer) |
| [RaddP] | https://developer.apple.com/documentation/foundation/runloop/add(_:formode:)-6z982 (a port) |
| [RrmP] | https://developer.apple.com/documentation/foundation/runloop/remove(_:formode:) |
| [Rrun] | https://developer.apple.com/documentation/foundation/runloop/run() |
| [Rrmb] | https://developer.apple.com/documentation/foundation/runloop/run(mode:before:) |
| [Rru] | https://developer.apple.com/documentation/foundation/runloop/run(until:) |
| [Rai] | https://developer.apple.com/documentation/foundation/runloop/acceptinput(formode:before:) |
| [Rpb] | https://developer.apple.com/documentation/foundation/runloop/perform(_:) |
| [Rpm] | https://developer.apple.com/documentation/foundation/runloop/perform(inmodes:block:) |
| [Rps] | https://developer.apple.com/documentation/foundation/runloop/perform(_:target:argument:order:modes:) |
| [Rcp] | https://developer.apple.com/documentation/foundation/runloop/cancelperform(_:target:argument:) |
| [Rcps] | https://developer.apple.com/documentation/foundation/runloop/cancelperformselectors(withtarget:) |
| [M] | https://developer.apple.com/documentation/foundation/runloop/mode and its seven member pages `default`, `common`, `init(_:)`, `init(rawvalue:)`, `tracking`, `eventtracking`, `modalpanel` |
| [T] | https://developer.apple.com/documentation/foundation/timer (overview: repeating and nonrepeating timers, tolerance, scheduling; the lists of members and conformances) |
| [Tnew] | the eight pages under [T] that create a timer: `scheduledtimer(withtimeinterval:repeats:block:)`, `scheduledtimer(timeinterval:target:selector:userinfo:repeats:)`, `scheduledtimer(timeinterval:invocation:repeats:)`, `init(timeinterval:repeats:block:)`, `init(timeinterval:target:selector:userinfo:repeats:)`, `init(timeinterval:invocation:repeats:)`, `init(fire:interval:repeats:block:)`, `init(fireat:interval:target:selector:userinfo:repeats:)` |
| [Tsyn] | the two pages under [T] `init(firedate:interval:repeats:block:)` and `init(firedate:interval:target:selector:userinfo:repeats:)`, which hold a declaration and no text |
| [Tfire] | https://developer.apple.com/documentation/foundation/timer/fire() |
| [Tinv] | https://developer.apple.com/documentation/foundation/timer/invalidate() |
| [Tval] | https://developer.apple.com/documentation/foundation/timer/isvalid |
| [Tfd] | https://developer.apple.com/documentation/foundation/timer/firedate |
| [Tti] | https://developer.apple.com/documentation/foundation/timer/timeinterval |
| [Tui] | https://developer.apple.com/documentation/foundation/timer/userinfo |
| [Ttol] | https://developer.apple.com/documentation/foundation/timer/tolerance |
| [P] | https://developer.apple.com/documentation/foundation/port (overview and the list of members, read to decide the scope) |
| [Inv] | https://developer.apple.com/documentation/foundation/nsinvocation (read to decide the scope) |
| [G-RL] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Multithreading/RunLoopManagement/RunLoopManagement.html (archived "Threading Programming Guide", chapter "Run Loops") |
| [G-T] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Timers/Articles/usingTimers.html (archived "Timer Programming Topics", 2009: "Using Timers") and the introduction of the same guide, https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Timers/Timers.html |
| [CF] | https://developer.apple.com/documentation/corefoundation/cfrunloop (overview) |
| [CFrun] | https://developer.apple.com/documentation/corefoundation/cfrunloopruninmode(_:_:_:) |
| [CFcm] | https://developer.apple.com/documentation/corefoundation/cfrunloopaddcommonmode(_:_:) |
| [CFadd] | https://developer.apple.com/documentation/corefoundation/cfrunloopaddtimer(_:_:_:) |
| [CFpb] | https://developer.apple.com/documentation/corefoundation/cfrunloopperformblock(_:_:_:) |
| [CFT] | https://developer.apple.com/documentation/corefoundation/cfrunlooptimer (overview) and the pages of six of its functions: `cfrunlooptimercreate(_:_:_:_:_:_:_:)`, `cfrunlooptimergetnextfiredate(_:)`, `cfrunlooptimersetnextfiredate(_:_:)`, `cfrunlooptimergetinterval(_:)`, `cfrunlooptimerisvalid(_:)`, `cfrunlooptimerinvalidate(_:)` |

| [CFsrc] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFRunLoop.c (Apple's open source of Core Foundation's run loop, PROMPT.md §2.1.4; read 2026-12-01 for what "The implementation" names) |

[CF], [CFrun], [CFcm], [CFadd], [CFpb] and [CFT] describe Core Foundation's functions, not the
members of this area. They are used because [G-RL] says the two objects are one run loop seen
through two interfaces, and [T] and [CFT] say a `Timer` is interchangeable with Core
Foundation's timer. A statement taken from them is marked with its tag, and where it decides
something a probe can see, the same question is repeated as an Unspecified item, since no page
says that the Foundation method behaves as the function it is presumed to call.

## Scope

### The declarations

60 entries of `api-docs/Foundation.json` carry `"area": "Foundation/RunLoop"` (62 until the
oracle's build rejected the two of [Tsyn], K2):

- `RunLoop`, kind `class` [R]; 17 entries for its members: `current`, `main`, `currentMode`,
  `limitDate(forMode:)`, `getCFRunLoop()`, `add(_:forMode:)` twice (a timer, a port),
  `remove(_:forMode:)`, `run()`, `run(mode:before:)`, `run(until:)`,
  `acceptInput(forMode:before:)`, `perform(_:)`, `perform(inModes:block:)`,
  `perform(_:target:argument:order:modes:)`, `cancelPerform(_:target:argument:)`,
  `cancelPerformSelectors(withTarget:)`; and 6 of the conformances [R] lists: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSObjectProtocol`.
- `RunLoop.Mode`, kind `struct` [M]; the 4 members that have pages: `default`, `common`,
  `init(_:)`, `init(rawValue:)`; 3 members that have no page and are recorded as requirements
  of the protocols the type conforms to (`requirementOf`): `rawValue`, `==(_:_:)`,
  `hash(into:)`; and the 5 conformances [M] lists: `Equatable`, `Hashable`, `RawRepresentable`,
  `Sendable`, `SendableMetatype`.
- `Timer`, kind `class` [T]; 15 entries for its members: the three `scheduledTimer` methods, the
  five initializers of [Tnew], `fire()`, `invalidate()`, `isValid`,
  `fireDate`, `timeInterval`, `userInfo`, `tolerance`; and the 6 conformances [T] lists (the
  same six as `RunLoop`).
- `Port`, kind `class` [P], with `"membersTranscribed": false`: the type of the parameter of two
  members of `RunLoop`. None of its own members is recorded or declared; they belong to an area
  of their own that `BACKLOG.md` does not hold yet.

Every `declaration` is the Swift declaration the symbol's page shows. Availability is that of
the page: iOS 2.0 for all but `perform(_:)`, `perform(inModes:block:)`, and the three members of
`Timer` that take a block (iOS 10.0), and `tolerance` (iOS 7.0). No entry is deprecated.

### What Nashi declares

`Sources/Foundation/RunLoop/RunLoop.swift` and `Timer.swift` declare all 60 entries (the
conformances by inheritance from `NSObject`). `RunLoop`, `Timer` and `Port` are Swift classes
that carry the Objective-C names of the pages (`NSRunLoop`, `NSTimer`, `NSPort`), `open` with
`open` members as an imported Objective-C class is.

- **Selectors.** The Objective-C side of each page gives the selector. A member whose types
  Objective-C can express carries it now; a member whose signature names `Date` or
  `RunLoop.Mode` cannot, because neither converts to an Objective-C class yet (`NSDate` has no
  class on the target, and the mode type has no conversion to `NSString`). The implementer adds
  the missing selectors in the unit that gives those conversions; until then the members exist
  for Swift callers only.

  | Swift | Selector | Carried now |
  |---|---|---|
  | `RunLoop.current` | `currentRunLoop` (class property) | yes |
  | `RunLoop.main` | `mainRunLoop` (class property) | yes |
  | `currentMode` | `currentMode` | no (mode) |
  | `limitDate(forMode:)` | `limitDateForMode:` | no |
  | `add(_:forMode:)` (timer) | `addTimer:forMode:` | no (mode) |
  | `add(_:forMode:)` (port) | `addPort:forMode:` | no (mode) |
  | `remove(_:forMode:)` | `removePort:forMode:` | no (mode) |
  | `run()` | `run` | yes |
  | `run(mode:before:)` | `runMode:beforeDate:` | no |
  | `run(until:)` | `runUntilDate:` | no (date) |
  | `acceptInput(forMode:before:)` | `acceptInputForMode:beforeDate:` | no |
  | `perform(_:)` | `performBlock:` | yes |
  | `perform(inModes:block:)` | `performInModes:block:` | no (mode) |
  | `perform(_:target:argument:order:modes:)` | `performSelector:target:argument:order:modes:` | no (mode) |
  | `cancelPerform(_:target:argument:)` | `cancelPerformSelector:target:argument:` | yes |
  | `cancelPerformSelectors(withTarget:)` | `cancelPerformSelectorsWithTarget:` | yes |
  | `Timer.scheduledTimer(withTimeInterval:repeats:block:)` | `scheduledTimerWithTimeInterval:repeats:block:` (class method) | yes |
  | `Timer.scheduledTimer(timeInterval:target:selector:userInfo:repeats:)` | `scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:` (class method) | yes |
  | `Timer.init(timeInterval:repeats:block:)` | `timerWithTimeInterval:repeats:block:` (class method) | no (an initializer cannot carry it) |
  | `Timer.init(timeInterval:target:selector:userInfo:repeats:)` | `timerWithTimeInterval:target:selector:userInfo:repeats:` (class method) | no (the same) |
  | `Timer.init(fire:interval:repeats:block:)` | `initWithFireDate:interval:repeats:block:` | no (date) |
  | `Timer.init(fireAt:interval:target:selector:userInfo:repeats:)` | `initWithFireDate:interval:target:selector:userInfo:repeats:` | no (date) |
  | `fire()`, `invalidate()` | `fire`, `invalidate` | yes |
  | `isValid` | `isValid` (the getter of the property `valid`) | yes |
  | `fireDate` | `fireDate`, `setFireDate:` | no (date) |
  | `timeInterval`, `userInfo` | the same names | yes |
  | `tolerance` | `tolerance`, `setTolerance:` | yes |

  On the Objective-C side `order` is an unsigned integer and the modes of the two `perform`
  methods are an array of strings; the Swift pages show `Int` and `[RunLoop.Mode]`.
- **Discardable results.** `limitDate(forMode:)`, `run(mode:before:)` and the two
  `scheduledTimer` methods are declared `@discardableResult`. Their pages show no such
  attribute, and none is needed there: the Swift compiler lets the result of any method it
  imports from Objective-C go unused without a diagnostic. A Swift declaration needs the
  attribute to behave the same.
- **Initializers.** `Timer.init(fireAt:interval:target:selector:userInfo:repeats:)` is the
  designated initializer; the other three are convenience initializers. The pages mark only
  `init(fire:interval:repeats:block:)` as `convenience`; the two `init(timeInterval:…)` are
  class methods of Objective-C that Swift shows as initializers, which a Swift class can only
  write as convenience initializers. A caller cannot see the difference.
- **The mode type.** L4 shows what the type is on iOS: a value of it prints as
  `NSRunLoopMode(_rawValue: …)`, with the module `__C` when reflected and one child in its
  mirror, which is how Swift prints the structure it imports for an Objective-C string type
  declared as one. Nashi declares it the same way: `NSRunLoopMode` is such a string type in
  `Sources/Foundation/RunLoop/include/Foundation/NSRunLoop.h`, `RunLoop.Mode` is a type alias
  of it in an extension of the class, and `default` and `common` are `static let` in an
  extension of the structure. The compiler gives the structure its two initializers,
  `rawValue`, `==`, `hash(into:)` and the conformances, so none of them has a body in Nashi.
- **`Port`.** The class alone, with the initializer it inherits from `NSObject`: the probes of
  P make ports with `Port()`. [P] says that creating a `Port` yields an instance of the
  concrete class `NSMachPort`; Nashi's is an instance of `Port` itself (X5), which has no
  member, so nothing can signal it.
- **`Timer()`.** K1: the initializer inherited from `NSObject` builds on the Mac and gives a
  timer that is not valid. `Timer.swift` overrides it to make that timer.
- **`getCFRunLoop()`** is declared and is an unimplemented trap. Its result type, `CFRunLoop`,
  is declared in `NSRunLoop.h` as Core Foundation declares a type of its own (the reference
  alone, no function), until that module exists.
- **The two members that take an `NSInvocation`** are declared and are unimplemented traps.
  The class is declared in `Sources/Foundation/RunLoop/include/Foundation/NSInvocation.h`
  with no member. As on the Mac, the Swift compiler lets no Swift source name the class
  [Inv], so nothing can call the two members; a Swift source can refer to them, which is what
  their compile probes do. `Timer.swift` names the class through a second name of that
  header, `_NashiInvocation`, which is Nashi's own and no part of the API.

Not declared:

- `Timer.init(fireDate:interval:repeats:block:)` and
  `Timer.init(fireDate:interval:target:selector:userInfo:repeats:)` [Tsyn]: the pages hold a
  declaration and nothing else. The oracle's build rejected both spellings (K2, "Observed by
  the oracle"), so the two entries left `api-docs` (RULEBOOK R28) and Nashi declares neither.

### What this area added outside itself

The probes of D41 and the start of a probe on the target need three things that belong to
other areas; each is the least that those uses take, and the area named completes it:

- `NSObject.description` and `debugDescription` of an instance, with Foundation loaded: the
  name of the class and the address, `<NSTimer: 0x…>` (`Sources/Foundation/Root/Description.swift`;
  the area of `NSObject`). The class methods of the same names stay unimplemented traps.
  `NSString.description` is the string itself.
- `String(format:_:)` and `String(format:arguments:)`
  (`Sources/Foundation/Bridge/StringFormat.swift`; `docs/spec/Foundation/String.md`, whose
  probes judge it when that area moves to the target).
- ProbeKit's run-loop set is built for the target (`conformance/ProbeKit/README.md`).

### Not in this area

- The members [R] and [T] list under Combine: `RunLoop`'s conformance to `Scheduler` with
  `schedule(options:_:)`, `schedule(after:tolerance:options:_:)`,
  `schedule(after:interval:tolerance:options:_:)`, `minimumTolerance`, `now`,
  `RunLoop.SchedulerTimeType`, `RunLoop.SchedulerOptions`, and `Timer.publish(every:tolerance:on:in:options:)`
  with `Timer.TimerPublisher`. They are the BACKLOG line `Combine/FoundationIntegration`.
- `RunLoop.Mode.tracking`: its page lies under Foundation, lists iOS and no macOS, and its page
  data identifies the constant as UIKit's; it belongs to UIKit. `eventTracking` and `modalPanel`
  are for macOS alone [M].
- The delayed performs of `NSObject` (`perform(_:with:afterDelay:)` and the like) and those that
  target another thread, which [G-RL] lists beside the run loop: members of `NSObject` and of
  the area that holds `Thread`.
- Run-loop observers, custom input sources, `CFRunLoopStop`, `CFRunLoopWakeUp`, and adding a
  mode to the common set: reached only through Core Foundation [G-RL] [CFcm].
- Every member of `Port` and its subclasses [P].

## Documented behavior

### The run loop and its modes

- D1. Every thread has exactly one run loop. A program neither creates nor destroys it: the
  system makes it when it is first asked for. `RunLoop.current` is the loop of the calling
  thread and makes it if it does not exist yet [R] [Rcur] [CF] [G-RL].
- D2. `RunLoop.main` is the loop of the main thread [Rmain].
- D3. The class is not safe to use across threads: the methods of a loop are to be called from
  the thread the loop belongs to [R] [G-RL].
- D4. A mode is a named set of input sources and timers. A run is always in one mode, and during
  it only the sources and timers of that mode are watched; what belongs to other modes waits
  for a run in one of its own modes [G-RL] [CF]. A mode is identified by a string; any string
  names a mode, which need not be created, but a mode must hold at least one source or timer
  for the loop to run in it [G-RL] [CFrun].
- D5. `RunLoop.Mode.default` is the mode most runs use and the one for input sources in general
  [M] [G-RL].
- D6. `RunLoop.Mode.common` is no mode to run in but a name for a set of modes: what is added
  under it is watched in every mode of the loop's common set [M]. Each loop has its own set;
  the default mode is always in it, and with Core Foundation alone it is the only member at
  first [CF] [G-RL]. A mode can be added to the set only through Core Foundation; what was
  registered under the common name is then added to the new member too, and a member is never
  removed [CFcm]. Core Foundation's function for running must not be given the common name
  [CFrun].
- D7. `RunLoop.Mode(_:)` and `RunLoop.Mode(rawValue:)` each make a mode from a string, neither
  failable [M]. The type is `RawRepresentable`, `Equatable`, `Hashable`, and `Sendable` [M].
- D8. `currentMode` is the mode the loop is running in, and `nil` when it is not running. The
  methods that run the loop set it [Rcm].

### Running

- D9. `run(mode:before:)` runs the loop once in the mode. With no input source and no timer
  attached it returns `false` at once. Otherwise it returns when the first input source has
  been handled or when the limit date is reached, whichever is first, and the result is `true`
  in both cases; `false` means the loop could not be started [Rrmb].
- D10. A timer is not an input source. Timers fire during a run, any number of times, and their
  firing does not make `run(mode:before:)` or `acceptInput(forMode:before:)` return [R] [Rrmb]
  [Rai] [G-RL].
- D11. `acceptInput(forMode:before:)` returns at once with nothing attached; otherwise it runs
  the loop once in the mode and returns as soon as one input source has handled a message or
  the date is reached. It returns nothing [Rai].
- D12. `run(until:)` returns at once with nothing attached; otherwise it runs the loop in the
  default mode by calling `run(mode:before:)` again and again until the date [Rru].
- D13. `run()` does the same without an end: it returns at once with nothing attached and
  otherwise loops for good in the default mode. The pages advise a loop of one's own around
  `run(mode:before:)` when the loop has to end [Rrun].
- D14. Removing every source and timer one knows of does not promise that a run returns: the
  system may attach input sources of its own to a thread's loop [Rrmb] [Rru] [Rrun] [Rai]
  [G-RL]. (The pages say this of macOS.)
- D15. `limitDate(forMode:)` makes one pass through the loop in the mode without waiting for
  input, and returns the date at which the next timer of the mode is due, or `nil` when the
  mode has no input source [Rlim].
- D16. One run goes through these steps in this order [G-RL]: timers that are ready; input
  sources that are not ports and are ready; a port that is ready, which is handled at once;
  otherwise the thread sleeps until a port has an event, a timer is due, the limit of the run
  passes, or the loop is woken; after waking, a timer that became due is fired and the steps
  start again, an input source's event is delivered, and a wake-up without anything to do
  starts the steps again while the limit has not passed.
- D17. A run may be started from inside a callout of a run (the handler of a timer or of a
  source), in any mode, the mode of the outer run included [G-RL] [CF] [CFrun].
- D18. If a timer becomes due while a callout is running or while the loop runs in a mode the
  timer is not in, the timer fires the next time the loop checks it in one of its modes; it
  never fires when the loop does not run [T] [G-RL] [CFT].

### Timers and ports in a mode

- D19. `add(_:forMode:)` with a timer registers the timer in the mode. A timer may be in several
  modes of one loop, and in one loop only. While the loop runs in a mode the timer is in, the
  timer fires on or after its fire date. The loop keeps a strong reference to the timer. The
  only way to take a timer out is `invalidate()`, which takes it out of every mode [RaddT] [T]
  [Tinv].
- D20. Adding a timer to a mode that already holds it does nothing [CFadd].
- D21. `add(_:forMode:)` with a port makes the port an input source of the mode: while the loop
  runs in that mode, messages for the port go to the port's handler. A port may be in several
  modes [RaddP]. `remove(_:forMode:)` takes it out of one mode; a port that is in several is
  removed from each separately [RrmP].

### Blocks and messages queued on the loop

- D22. `perform(_:)` queues a block that the loop calls; `perform(inModes:block:)` queues one
  that the loop calls when it runs in any of the given modes [Rpb] [Rpm]. Core Foundation's
  function of the same purpose copies the block, runs it when the loop runs in the mode it was
  queued for, and does not wake the loop: the block waits until the loop next goes round
  [CFpb].
- D23. `perform(_:target:argument:order:modes:)` schedules a message to the target for the
  start of the next iteration of the loop, and returns before the message is sent. The pages
  describe it as a timer set up for the given modes: when it fires, the message is taken off
  the queue and sent if the loop is running in one of those modes, and otherwise it waits until
  the loop is. The method named by the selector takes one object and returns nothing of use;
  the argument may be `nil`. Of several scheduled messages, one with a lower `order` is sent
  before one with a higher [Rps].
- D24. The loop keeps strong references to the target and the argument of such a message until
  it has been sent, and drops them then [Rps].
- D25. `cancelPerform(_:target:argument:)` cancels a message scheduled with the same selector,
  target, and argument, in all modes [Rcp]. `cancelPerformSelectors(withTarget:)` cancels every
  message scheduled for the target, whatever its selector and argument, in all modes [Rcps].
- D26. The guide says of the perform requests of Cocoa in general that the loop handles all that
  are queued each time round, not one per iteration, that a request leaves the loop once it has
  been performed, and (of the delayed performs of `NSObject`) that they are performed in the
  order they were queued [G-RL].

### Creating a timer

- D27. `scheduledTimer(withTimeInterval:repeats:block:)` and
  `scheduledTimer(timeInterval:target:selector:userInfo:repeats:)` make a timer and add it to
  the current thread's loop in the default mode. The two `init(timeInterval:…)` make a timer
  that is in no loop. `init(fire:interval:repeats:block:)` and
  `init(fireAt:interval:target:selector:userInfo:repeats:)` make a timer in no loop whose first
  fire date is given apart from the interval [T] [Tnew].
- D28. A timer made from a time interval first fires when that many seconds have passed since
  it was made; a timer made with a date first fires at that date [Tnew].
- D29. An interval of zero or less is replaced by 0.0001 seconds [Tnew]. (For the two
  initializers with a date the page says this of the interval of a repeating timer.)
- D30. A timer made with a block calls the block with the timer as its argument. A timer made
  with a target and a selector sends the selector to the target with the timer as the
  argument [Tnew].
- D31. A timer keeps strong references to its target and to its user info until it is
  invalidated [Tnew] [Tinv] [G-T]. A timer that is in no loop is kept alive only by whoever
  made it [G-T].

### What a timer does

- D32. A nonrepeating timer fires once and is invalid from then on, by itself. A repeating timer
  fires and schedules itself again on the same loop until `invalidate()` [T] [G-T] [CFT].
- D33. A repeating timer keeps to the schedule laid down by its first fire date and its
  interval, not to the times it actually fired: after firing late it is next due at the next
  point of that schedule that lies in the future. Schedule points that passed while it could
  not fire are not made up: it fires once for all of them [T] [G-RL] [CFT].
- D34. `fire()` makes the timer send its message at once. A repeating timer's schedule is not
  disturbed by it. A nonrepeating timer is invalid after it, even when its fire date had not
  come [Tfire].
- D35. `invalidate()` stops the timer from ever firing again and asks its loop to let go of it.
  The effect on firing is immediate; the loop drops its strong reference before `invalidate()`
  returns or some time after. The timer drops its references to its target and user info. An
  invalid timer cannot be used again. It is to be called on the thread whose loop holds the
  timer [Tinv] [T] [CFT].
- D36. `isValid` is `true` while the timer can still fire and `false` once it has been
  invalidated [Tval], which includes a nonrepeating timer that has fired [CFT].
- D37. `fireDate` is the date at which the timer will fire next; for a timer that is no longer
  valid it is the last date at which it fired. It can be set, which moves the next firing of
  a repeating timer; setting it on an invalid timer is something the page says not to do
  [Tfd]. The next fire date can lie in the past when the loop has not got to the timer yet
  [CFT].
- D38. `timeInterval` is the timer's interval in seconds, and 0 for a nonrepeating timer
  whatever interval it was made with [Tti] [CFT].
- D39. `userInfo` is the object the timer was made with. The page says not to read it once the
  timer is invalid [Tui].
- D40. `tolerance` is 0 unless set. With a tolerance the timer may fire anywhere between its
  fire date and that date plus the tolerance, never before the date; the schedule of a
  repeating timer is still counted from the original fire dates. The system may add a small
  tolerance of its own and may cap the value [Ttol] [T].
- D41. `RunLoop`, `Timer`, and `Port` inherit from `NSObject` [R] [T] [P]; equality, hashing,
  and descriptions are those of that class.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Real time.** On the simulator a run loop follows the real clock. A probe therefore records
  what happened and in what order, never a duration or a date read from the clock. Three ways
  to stay independent of the time of the run:
  - *Fixed dates.* A date the probe builds from a constant
    (`Date(timeIntervalSinceReferenceDate: 0)`, a constant far in the future,
    `Date.distantPast`, `Date.distantFuture`) may be handed to a timer or a run and may be
    recorded and compared exactly. A timer whose fire date is a constant in the past is due at
    once; one whose date is a constant far in the future never fires within a probe.
  - *Counts the probe bounds itself.* The number of times a repeating timer fires in a stretch
    of real time is never recorded. A probe that needs several firings lets the block
    invalidate the timer at the n-th call and records the final count.
  - *Wide margins.* Where an item asks whether a call returned early or waited for its limit,
    the probe records one `Bool` (`Date() < limit`, read right after the call returns) and
    chooses the limit so that the two answers lie at least 0.25 seconds apart (an event due at
    once, a limit 0.3 seconds or more ahead). No other use of `Date()` is recorded. Items that
    need this are marked "(margin)".
- **Bounded waiting.** A probe has one second. Every run it starts has a limit at most 0.5
  seconds ahead or is a pass without waiting (`before: Date.distantPast`), unless the item
  states that the call returns at once. A call that the documentation lets run for good
  (`run()` with something attached) is never made (X2).
- **A mode of the probe's own.** The main thread's loop is shared by every probe of the
  process and, on the simulator, by the system, whose sources sit in the default mode (D14).
  What a mode holds is therefore asked of a mode named after the probe
  (`RunLoop.Mode("probe.RunLoop.<probe>.<n>")`), which holds only what the probe put there.
  Questions about the default mode are limited to what does not depend on its other contents:
  that something the probe scheduled there ran.
- **Leaving the loop as it was found.** Before it returns, a probe invalidates every timer it
  made, scheduled or not, cancels every message it scheduled and that may not have been sent,
  removes every port it added, and lets every block it queued run or makes the block a no-op
  through a flag. A block or timer of one probe must not be able to run during another.
- **Waiting for something that is due.** Whether something due is handled by the first pass
  without waiting may depend on the host's timing; items that ask about one pass say so. Every
  other probe runs until a condition holds: repeated `run(mode:before:)` in its mode with a
  limit a few hundredths of a second ahead each time, at most 0.5 seconds in all, with a timer
  of its own in the mode whose fire date is a far-future constant so that the mode is never
  empty (the pattern of ProbeKit's `ProbeRunLoop`, which does the same for the default mode).
- **The thread.** No probe records anything that depends on which thread the host calls it on
  (RULEBOOK R67). `RunLoop.current` is used as "the loop the probe can run"; whether it is the
  main loop is asked only inside a block that the probe queued on `RunLoop.main` and that it
  saw run, and only if ProbeKit states that the probe's body runs on the main thread.
- **Values.** Record `Bool`, `Int`, `String`, `Double` built from constants, and arrays of them.
  Never hand a `RunLoop`, a `Timer`, a `Port`, a `RunLoop.Mode`, or a `Date` read from the clock
  to the recorder. A mode is recorded as its `rawValue`; a date as a `Bool` of a comparison or,
  when it is one of the probe's constants, as `timeIntervalSinceReferenceDate`; an object as a
  `Bool` (`===`). Descriptions of the three classes hold addresses and are not recorded.
- **Order.** Calls are logged by appending a short string to an array held in a class of the
  probe; the blocks of this area are `@Sendable`, so the class is marked `@unchecked Sendable`.
  Everything in this area happens on the one thread that runs the loop.
- **Targets of selectors.** A target is an instance of a class of the probe that derives from
  `NSObject` and has `@objc` methods taking one argument (`Timer` for a timer's method, `Any?`
  for a performed message).
- **Lifetimes.** A probe that asks whether something is still referenced holds it in a `weak`
  variable, drops its own reference inside an `autoreleasepool` of its own, and reads the weak
  variable after the pool has drained (R67).

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `RunLoop()` and `Timer()` build, the two classes inheriting `init()` from
  `NSObject` (D41) and no page listing it for either. If `Timer()` builds on the Mac, record `isValid` and `timeInterval` of the
  result and whether `fire()` on it returns; if `RunLoop()` builds, record
  `RunLoop() === RunLoop.current`.
- K2. Settled by the oracle's build, not by a golden: neither `fireDate:` spelling of [Tsyn]
  builds ("Observed by the oracle"). What a timer of `init(fire:…)` and `init(fireAt:…)` holds
  is F1 and F3.
- K3. Whether the two initializers of `RunLoop.Mode` build without unwrapping, whether
  `.default` and `.common` are accepted where a parameter is declared `RunLoop.Mode`, and
  whether a `static let` declared in an extension of `RunLoop.Mode` is accepted the same way:
  record that a timer added under such a constant fired in a run of that mode.
- K4. Whether a call of `run(mode:before:)`, of `limitDate(forMode:)`, and of the two
  `scheduledTimer` methods builds as a statement that does not use the result (see "Discardable
  results"). A warning does not stop a build, so the build says little; the item is kept so
  that a diagnostic of the Mac that says otherwise is noticed.

### L: the mode type

- L1. The raw strings of the two modes: record `RunLoop.Mode.default.rawValue` and
  `RunLoop.Mode.common.rawValue`.
- L2. Whether two modes are equal exactly when their raw strings are: record `==` of
  `Mode("a")` and `Mode(rawValue: "a")`, of `Mode("a")` and `Mode("b")`, of `Mode("a")` and
  `Mode("A")`, of `Mode(RunLoop.Mode.default.rawValue)` and `.default`; whether the hash values
  of two equal modes are equal; and the count of a `Set` of four modes of which two are equal.
- L3. Whether `rawValue` returns the string given, unchanged: record it for `""`, for a string
  with a space, and for a string of non-ASCII characters.
- L4. What `String(describing:)` and `String(reflecting:)` give for `Mode("probe.x")`, and the
  count of the children of its `Mirror`.
- L5. Whether a mode named by the empty string can be used: a timer due at once added under
  `Mode("")`, a run of `Mode("")` until it fired; record that it fired, and that a timer added
  under another name did not fire in that run.

### C: the loop objects and the current mode

- C1. Whether `RunLoop.current` read twice is one object (`===`), and `RunLoop.main` read twice
  (D1, D2 imply it). `==` and equal `hashValue` for the same (D41).
- C2. Inside a block queued with `RunLoop.main.perform` and seen to run: whether
  `RunLoop.current === RunLoop.main` (only under the condition of "The thread" above).
- C3. `currentMode` inside a callout: a timer due at once in a mode of the probe, a run of that
  mode; the block records `RunLoop.current.currentMode?.rawValue` (D8 gives the mode's name).
  The same from a block queued with `perform(inModes:block:)` and from a performed message.
- C4. `currentMode` around a run: record whether the value read after `run(mode:before:)`
  returned equals the value read before the call (as a `Bool`; the value itself depends on the
  host and is not recorded).
- C5. `currentMode` in nested runs (D17): the block of a timer in mode A starts a run of mode B
  in which a second timer fires; record the mode names seen in the inner block, and in the
  outer block after the inner run returned (does it read A again?). The same with B equal to A.
- C6. `currentMode` inside a block that runs because the probe called `fire()` itself, outside
  any run of its own: record whether it equals the value read just before `fire()`.
- C7. `currentMode` during `limitDate(forMode:)`: a timer due at once in the mode; if the pass
  fires it (T1), the block records the mode name.

### E: when a run returns and what it returns

Every item uses a mode of the probe's own; "the limit" is the date given to the call.

- E1. An empty mode (D9): record the result of `run(mode:before:)` with the limit
  `Date.distantFuture` (the call must come back; `false` is documented), with the limit
  `Date.distantPast`, and (margin) that `acceptInput(forMode:before:)` with a limit 0.4 seconds
  ahead came back before the limit.
- E2. A mode that never held anything but whose name was used before in a run that returned
  `false`: the same result again (no state is left behind by the first call).
- E3. A mode holding one timer that is not due (fire date a far-future constant):
  the result of `run(mode:before:)` with the limit `Date.distantPast`, a limit that has already
  passed. `true` (the limit was reached) and `false` are both readings of D9.
- E4. The same mode with a limit 0.05 seconds ahead: the result (`true` is documented: the
  limit was reached), and (margin, with a limit 0.3 seconds ahead) that the call did not come
  back before the limit.
- E5. A mode holding one nonrepeating timer that is due at once, run with a limit 0.4 seconds
  ahead: the result; that the timer fired once; and (margin) whether the call came back before
  the limit. D10 says a timer's firing does not end the run; after the firing the mode holds
  nothing, and no source says whether the run then goes on to its limit.
- E6. The same with a second timer in the mode that is never due: the result, and (margin)
  whether the call came back before the limit. Here D10 says it did not.
- E7. A mode whose only timer was invalidated before the run (added, then `invalidate()`): the
  result of `run(mode:before:)` with the limit `Date.distantFuture`. D35 leaves open when the
  loop lets go of the timer, so `false` at once and a wait are both possible; the probe makes
  the call only after a first call with a limit 0.05 seconds ahead whose result it also
  records, and makes the second call with a limit 0.05 seconds ahead as well.
- E8. A mode whose only timer was invalid before it was added (`invalidate()`, then
  `add(_:forMode:)`): the result of a run with a limit 0.05 seconds ahead, and that the timer
  did not fire.
- E9. A mode whose only timer is nonrepeating and has fired in an earlier run: the result of a
  second run with a limit 0.05 seconds ahead (is the mode empty again?).
- E10. `run(until:)` (default mode): that a block queued with `perform(_:)` ran during a call
  with a limit 0.05 seconds ahead; that a timer the probe scheduled with `scheduledTimer`, due
  at once, fired during it; and that a timer in a mode of the probe's own did not. (margin)
  Whether a call with a limit 0.3 seconds ahead came back before the limit after such a timer
  fired: D12 says it runs until the date when something is attached.
- E11. `run(until:)` with a limit that has passed (`Date.distantPast`): that the call returns,
  and whether a block queued with `perform(_:)` before it ran during it.
- E12. `acceptInput(forMode:before:)` for the cases E3 to E6: the same records without a result.
- E13. A run started inside a callout of a run of the same mode (D17): the block of a timer
  calls `run(mode:before:)` with a limit 0.05 seconds ahead in the mode it fired in, which
  holds a second timer due at once; record the result of the inner call, the order of the two
  blocks' entries and exits in the log, and that the outer call returned.

### T: timers in a mode

- T1. A timer that is due when `limitDate(forMode:)` is called (D15 says one pass is made):
  whether the pass fires it. Record the count of calls of the block after one call of
  `limitDate(forMode:)`, and after a second. This asks about a pass without waiting; if three
  runs of the oracle disagree, the item moves to "Not probed".
- T2. What `limitDate(forMode:)` returns:
  - for an empty mode (`nil` is documented);
  - for a mode with one timer whose fire date is a far-future constant F: whether the result
    equals F, and its `timeIntervalSinceReferenceDate` if it does;
  - for a mode with two such timers at F1 < F2, added in both orders: which date;
  - for a mode with one repeating timer whose first date is a past constant and whose interval
    is 1000 seconds: whether the result is `nil`, whether it is later than `Date()`, and the
    count of firings after the call (T1);
  - for a mode with one nonrepeating timer that is due: whether the result is `nil` after the
    call that may have fired it, and after one more call;
  - for a mode that holds only a queued block (`perform(inModes:block:)`): whether the result
    is `nil`, whether it equals `Date.distantFuture`, and whether the block ran;
  - for a mode that holds only an invalidated timer.
- T3. A timer added to mode A does not fire in a run of mode B and fires in a later run of A
  (D4, D18): the count after each run.
- T4. A timer added to A and to B (D19): a nonrepeating one fires once in all, in whichever
  mode is run first; record the count after a run of A and then after a run of B.
- T5. A timer added twice to the same mode (D20): a nonrepeating one that is due fires once.
- T6. A timer added under `RunLoop.Mode.common` (D6): that it fires in a run of the default
  mode, and that it does not fire in a run of a mode of the probe's own (which is in no common
  set); `limitDate(forMode: .default)` is not asked, the default mode holding other timers.
- T7. Two timers due at once in one mode: the order of their firing when their fire dates are
  two past constants F1 < F2, added F2 first; and when their fire dates are the same constant,
  added in one order and in the other. No source gives an order.
- T8. A timer whose block adds a second timer, due at once, to the mode that is running: that
  the second fires before the same run ends (limit 0.3 seconds ahead, the probe runs until
  both fired); the order in the log.
- T9. Two timers due at once, each of whose blocks invalidates the other: the total count of
  calls (1 if invalidation takes effect at once, D35). Which of the two fired is T7's question
  and is not recorded here.
- T10. A repeating timer whose own block runs the loop in its mode (limit 0.05 seconds ahead)
  while the timer, by its small interval (0.001), has become due again: the greatest depth of
  nested calls of the block that is reached (1 if a timer does not fire again while its own
  block is running). The block invalidates the timer at its third call.

### F: a timer's state

- F1. A timer that is in no loop, made each of the four ways (D27) with the interval 5:
  `isValid` (`true` follows from D36), `timeInterval` for `repeats` true and false (D38),
  `tolerance` (D40), `userInfo == nil` for the block forms (no page says what it is), and for
  the selector forms `userInfo` given as an object of the probe (`===`) and given as `nil`.
- F2. `fireDate` of a new timer made from an interval: record `Bool`s only:
  the date lies after `Date()` read before the timer was made plus 4 seconds, and before
  `Date()` read after plus 6 seconds (interval 5, D28).
- F3. `fireDate` of a new timer made with a constant date F: whether it equals F exactly, for F
  a far-future constant with a whole number of seconds, for one with a fraction of
  0.123456789 seconds, for `Date.distantFuture`, for `Date.distantPast`, and for a past
  constant. [CFT] allows the fire date to be adjusted below a millisecond; record equality and,
  when not equal, whether the difference is under 0.001.
- F4. `timeInterval` of a repeating timer made with the intervals 0, -1, 0.00001, 0.0001, 0.5,
  and 1e10 (D29 gives 0.0001 for the first two; for a positive value below 0.0001 nothing is
  said), with each of the four ways of D27; and of a nonrepeating timer made with 0 and -1
  (D38 gives 0).
- F5. That a timer made with a nonpositive interval fires: `Timer(timeInterval: 0, repeats:
  false)` and `-1`, added to a mode, run until fired (D28, D29).
- F6. `isValid` read inside the timer's own block: for a nonrepeating timer (D32 says invalid
  after firing; during?) and for a repeating one; and after the run for both.
- F7. `fireDate` after a nonrepeating timer with the past constant date F has fired (D37: the
  last date at which it fired): whether it equals F, whether it is later than F, whether it is
  later than `Date()` read before the run. The same read inside the block.
- F8. `fireDate` of a timer invalidated before it ever fired, made with the constant F: whether
  it equals F.
- F9. `fireDate` of a repeating timer made with the first date
  `Date(timeIntervalSinceReferenceDate: 0)` and the interval 1000, after it has fired in a run
  (D33): the count of firings after running 0.1 seconds more (1: missed points are not made
  up), whether `fireDate` is later than `Date()`, whether it is at most 1000 seconds later, and
  whether `fireDate.timeIntervalSinceReferenceDate` is a whole multiple of 1000 (the remainder
  of the division, rounded to three places, is 0).
- F10. Setting `fireDate` (D37):
  - on a timer in no loop: read back, equal to the constant set;
  - on a scheduled nonrepeating timer that is due, to a far-future constant before any run:
    that it does not fire in a run of 0.1 seconds, and stays valid;
  - on a scheduled timer that is never due, to `Date.distantPast` and to a past constant: that
    it fires in the next run;
  - on the repeating timer of F9 after its first firing, to a past constant G that is not on
    its schedule (G = 500.25): after the next firing, whether
    `fireDate.timeIntervalSinceReferenceDate` minus G is a whole multiple of 1000 (the schedule
    restarts at the date set) or the date is a whole multiple of 1000 (the schedule stays);
  - from inside the timer's own block, on a repeating timer, to a far-future constant: read
    back after the block returned and after the run (does the rescheduling after the firing
    overwrite it?);
  - on an invalidated timer: read back (the page advises against it; if the process ends, R64).
- F11. `tolerance`: read back after setting 0.5, 0, 1e10, and -1 (no source says what a negative
  value becomes); set on an invalidated timer and read back; and that setting it changes
  neither `fireDate` nor `timeInterval`. Whether a new repeating timer reads 0 (D40) although
  the system may add a tolerance of its own.
- F12. `timeInterval`, `tolerance`, and `isValid` after `invalidate()`: the interval of a
  repeating timer made with 0.5 (still 0.5?).
- F13. `userInfo` during the timer's own method, for the selector forms (`===` with the object
  given). Reading it after invalidation is X4.

### V: `fire()` and `invalidate()`

- V1. `fire()` on a timer in no loop: the block has been called once when `fire()` returns;
  for a nonrepeating timer `isValid` is then `false` (D34), for a repeating one `true`. A
  second and third `fire()`: the count for each kind (does an invalid timer call its block?).
- V2. `fire()` on a repeating timer does not move its schedule (D34): `fireDate` before and
  after are equal, for a timer in no loop made with a far-future constant date, and for a
  scheduled one.
- V3. `fire()` on a scheduled nonrepeating timer that is not yet due: called once, invalid, and
  no second call in a run of 0.1 seconds after its date would have come (date 0.02 seconds
  ahead of the `fire()`).
- V4. `fire()` on an invalidated timer, repeating and not, block and selector: the count of
  calls.
- V5. `fire()` called from inside the timer's own block (once, guarded by a flag), for a
  repeating timer: the count and the order of entries and exits.
- V6. `invalidate()`: `isValid` is `false` right after (D35); a second `invalidate()` changes
  nothing; a due scheduled timer invalidated before any run never fires; a repeating timer
  invalidated in its own block at the third call has been called three times after 0.1 seconds
  more of running.
- V7. `invalidate()` on a timer that was never in a loop, then `add(_:forMode:)` and a run: E8.
- V8. References (D31, D35), each read as a `weak` variable being `nil` or not:
  - the target of a valid timer in no loop, after the probe dropped its reference (kept alive
    by the timer); and after `invalidate()` (released);
  - the user info, the same;
  - the target after a nonrepeating timer has fired in a run (invalid by itself);
  - an object captured by the block of a block timer, after `invalidate()`, and after a
    nonrepeating one fired (no page speaks of the block);
  - a scheduled timer itself, after the probe dropped its reference (kept alive by the loop,
    D19); after `invalidate()` followed by one more run of its mode with a limit 0.05 seconds
    ahead (D35 leaves the moment open; the item asks whether it is released by then); and a
    nonrepeating scheduled timer after it fired and one more such run.
- V9. A timer's method called through the selector form receives the timer itself (`===`),
  when the loop fires it and when `fire()` does (D30).

### B: blocks queued with `perform`

- B1. `perform(_:)` returns before the block runs: a flag read right after the call is `false`
  (D22); the block runs once in a run of the default mode and not again in a later one.
- B2. Which modes a block queued with `perform(_:)` runs in: queue one, run a mode of the
  probe's own (kept non-empty by a never-due timer) for 0.05 seconds, record whether it ran;
  then run the default mode and record again. No page names the modes.
- B3. `perform(inModes:block:)` with one mode of the probe's own: does not run in a run of the
  default mode or of another own mode, runs in a run of the mode named (D22). With two modes:
  runs once in all, in whichever is run first; the count after a run of each.
- B4. `perform(inModes:block:)` with `[.common]`: whether the block runs in a run of the
  default mode, and whether in a run of a mode of the probe's own.
- B5. `perform(inModes:block:)` with an empty array ends the process ("Ended the process"
  under "Observed by the oracle"). The public probes that take its place: the state one step
  short of the call (`b5_inModes_empty_short`), and the nearest input with an element, a block
  queued with `[.default]` (`b5_inModes_one_default`: the count before a run, after a run of
  the default mode, and after a second one); B3 gives the same for one mode of the probe's
  own.
- B6. Whether a queued block alone makes a mode runnable: a mode of the probe's own that holds
  nothing, one block queued for it; the result of `run(mode:before:)` with a limit 0.05
  seconds ahead and whether the block ran during the call (D9 speaks of sources and timers
  only; D22 says the block does not wake the loop).
- B7. Whether running a block ends a run as an input source does: a mode kept non-empty by a
  never-due timer, one block queued, `run(mode:before:)` with a limit 0.4 seconds ahead; the
  result, that the block ran, and (margin) whether the call came back before the limit. The
  same for `acceptInput(forMode:before:)`.
- B8. Order: three blocks queued one after the other for the same mode run in which order; two
  blocks queued with `perform(_:)` and `perform(inModes: [.default])` alternately.
- B9. A block queued from inside a block: whether it runs within the same call of
  `run(mode:before:)` (limit 0.2 seconds ahead; record the log when the call returns) or needs
  another call.
- B10. A block and a timer that are both ready when a run starts (the timer's date a past
  constant): the order in the log. D16 puts timers first in a pass but does not place queued
  blocks.
- B11. A block queued inside a timer's block during a run: whether it runs before that run
  returns (limit 0.2 seconds ahead).
- B12. Whether the loop keeps what a queued block captured only until the block has run: an
  object captured by the block, read through a `weak` variable after the block ran and the
  probe dropped its reference.

### S: messages scheduled with `perform(_:target:argument:order:modes:)`

- S1. The method returns before the message is sent (D23): a flag is `false` right after the
  call; after a run of the mode given the target's method has been called once, with the
  argument given (`===`), and with `nil` when `nil` was given; it is not called again in a
  later run (D26).
- S2. Modes (D23): scheduled for one mode of the probe's own, the message is not sent in a run
  of another and is sent in a run of that mode; scheduled for two, it is sent once in all;
  scheduled for `[.common]`, whether it is sent in a run of the default mode; scheduled for an
  empty array, whether it is ever sent (R64 if the process ends).
- S3. Order (D23): three messages scheduled with the orders 2, 0, 1 are sent 0, 1, 2. Two
  messages of the same order: in the order scheduled or the reverse (no source). The orders
  -1, 0, 1 and `Int.max`, `Int.min`: the sequence sent (the Objective-C parameter is unsigned,
  so a negative order may sort last).
- S4. Whether a scheduled message alone makes a mode runnable, and whether sending it ends a
  run: as B6 and B7 with a message in place of the block. D23 calls it a timer (D10: a timer
  does not end a run); [G-RL] calls the perform requests of Cocoa an input source.
- S5. Messages, blocks and timers ready together in one mode: the order in the log for one of
  each, the timer's date a past constant, scheduled in each of two different orders.
- S6. References (D24): the target and the argument, read as `weak` variables, are still alive
  after the probe dropped its references and before the message is sent, and released after it
  was sent; and after `cancelPerform`.
- S7. `cancelPerform(_:target:argument:)` (D25): a message cancelled before any run is not
  sent; one scheduled for two modes is sent in neither; with another selector, another target,
  or another argument the message is still sent; a call with nothing scheduled does nothing.
- S8. How the argument of `cancelPerform` is matched: schedule with the argument A and cancel
  with B, where A and B are two objects of a class of the probe whose `isEqual(_:)` and `hash`
  make them equal; record whether the message is still sent (matched by identity) or not
  (matched by equality). The same question for the target. Scheduled with `nil` and cancelled
  with an object, and the reverse: still sent?
- S9. The same message scheduled twice and cancelled once: sent zero times, or once.
- S10. `cancelPerformSelectors(withTarget:)` (D25): two messages with different selectors and
  arguments for one target and one for another target; after the call and a run only the
  other target's method was called. A call for a target with nothing scheduled does nothing.
- S11. A message scheduled from inside a performed method, for the mode that is running: sent
  within the same call of `run(mode:before:)` (limit 0.2 seconds ahead) or not.
- S12. Cancelling from inside a performed method a message that is scheduled with a higher
  order and not yet sent in the same pass: whether the second is still sent.

### P: ports as input sources

A port is made with `Port()` and nothing is ever sent to it; no member of `Port` is called
(none is declared). [P] asks that a port be invalidated before it is released, which a probe
cannot do without those members; a probe keeps every port it made referenced until it returns.

- P1. A mode that holds only a port (D21, D9): the result of `run(mode:before:)` with a limit
  0.05 seconds ahead (`true`: something is attached and the limit was reached), and (margin,
  limit 0.3 seconds ahead) that the call did not come back before the limit.
- P2. After `remove(_:forMode:)` the mode is empty again: the result of a run with the limit
  `Date.distantFuture` after a first run with a limit 0.05 seconds ahead gave `false` (the
  second call is made only then).
- P3. A port added to two modes and removed from one: the other still holds it (D21); the
  results of a run of each with a limit 0.05 seconds ahead.
- P4. A port added twice to one mode and removed once: whether the mode still holds it.
- P5. `remove(_:forMode:)` of a port that was never added, and from a mode that was never used:
  that the call returns and a run of the mode gives `false`.
- P6. `limitDate(forMode:)` for a mode that holds only a port: whether the result is `nil`
  (D15 says `nil` without input sources, and nothing about a source without a timer), and
  whether it equals `Date.distantFuture`.
- P7. A timer in a mode that also holds a port fires as in a mode without one.

## Observed by the oracle

These statements rest on what the oracle reported for probes it rejected, not on a page.

- K2. The Mac's compiler rejects `Timer(fireDate:interval:repeats:block:)` and
  `Timer(fireDate:interval:target:selector:userInfo:repeats:)`: each diagnostic says the name
  was renamed, to `init(fire:interval:repeats:block:)` and to
  `init(fireAt:interval:target:selector:userInfo:repeats:)` respectively. The two spellings
  are therefore not part of the API a Swift source can call.

### Answers to the Unspecified items

What the oracle run answered, item by item, each with the public probes whose goldens show it
(all of `conformance/probes/Foundation/RunLoop/`). The implementation uses every one of them.

| Item | Answer | Probes |
|---|---|---|
| K1 | `RunLoop()` and `Timer()` build. `RunLoop()` is neither the current nor the main loop. `Timer()` is not valid, its interval and tolerance are 0, `fire()` and `invalidate()` on it return. | `k1_runloop_init`, `k1_timer_init` |
| K3 | Both initializers of the mode type build without unwrapping and give equal modes; `.default`, `.common` and a constant of an extension are accepted as a mode. | `k3_mode_constants` |
| K4 | The four calls build as statements. | `k4_discarded_results` |
| L1 | `kCFRunLoopDefaultMode` and `kCFRunLoopCommonModes`. | `l1_raw_strings` |
| L2 | Two modes are equal exactly when their raw strings are, by case too; equal modes hash equally. | `l2_equality`, `l2_hash_and_set` |
| L3 | `rawValue` is the string given, unchanged. | `l3_raw_value_unchanged` |
| L4 | `NSRunLoopMode(_rawValue: probe.x)`, reflected `__C.NSRunLoopMode(_rawValue: probe.x)`, one child. | `l4_description` |
| L5 | The empty string names a mode like any other. | `l5_empty_name_mode` |
| C1 | `RunLoop.current` and `RunLoop.main` are each one object, equal to itself with equal hashes. | `c1_current_identity`, `c1_main_identity` |
| C2 | Inside a block queued on the main loop, `RunLoop.current` is `RunLoop.main`. | `c2_main_inside_block` |
| C3 | Inside a timer's block, a queued block and a performed message, `currentMode` is the mode of the run. | `c3_mode_in_timer_block`, `c3_mode_in_queued_block`, `c3_mode_in_performed_message` |
| C4 | After a run `currentMode` is what it was before it. | `c4_mode_around_run` |
| C5 | A nested run sets `currentMode` to its own mode and the outer mode is back when it returns. | `c5_nested_modes`, `c5_nested_same_mode` |
| C6 | `fire()` called by the probe leaves `currentMode` as it is. | `c6_mode_during_fire` |
| C7 | Not answered: the three runs disagreed (quarantined, `c7_mode_during_limitDate`). Nashi sets `currentMode` during the pass of `limitDate(forMode:)` as during any pass. | none |
| E1, E2 | A run of an empty mode returns `false` at once whatever the limit, and again the second time; `acceptInput` returns at once. | `e1_empty_mode_results`, `e1_empty_accept_input`, `e2_empty_mode_again` |
| E3, E4 | A mode with a timer that is not due: a run returns `true`, at once when the limit has passed and at the limit otherwise. | `e3_past_limit_with_timer`, `e4_limit_reached_result`, `e4_waits_for_limit` |
| E5, E6 | A firing does not end a run. With only a nonrepeating timer due at once, the run returns `true` before its limit because the mode holds nothing after the firing; with a second timer that is never due it lasts to the limit. | `e5_due_timer_only`, `e6_due_timer_with_other` |
| E7, E8 | An invalid timer is not in a mode: invalidated after it was added, or added when invalid, the mode is empty. | `e7_invalidated_timer_mode`, `e8_invalid_before_add` |
| E9 | A nonrepeating timer that has fired is gone from its mode. | `e9_after_fired_timer` |
| E10, E11 | `run(until:)` runs the default mode, with the timers scheduled there and the blocks queued, until the date; with a date in the past it makes one pass. | `e10_run_until_waits`, `e10_run_until_scheduled_timer`, `e10_run_until_queued_block`, `e11_run_until_past_limit` |
| E12 | `acceptInput(forMode:before:)` returns as `run(mode:before:)` does. | `e12_accept_input_due_timer`, `e12_accept_input_due_with_other`, `e12_accept_input_past_limit`, `e12_accept_input_waits` |
| E13 | A run started inside a callout of a run of the same mode runs and returns `true`, and the outer run goes on. | `e13_nested_same_mode_run` |
| T1 | Not answered: the three runs disagreed (quarantined, with two cases of T2). Nashi's `limitDate(forMode:)` makes the same pass as a run with a limit that has passed, so a due timer fires in it. | none |
| T2 | `nil` for an empty mode, for a mode whose timer was invalidated, and for a mode that held only a queued block, which runs in the call. Otherwise the date of the timer that is due first: with two timers the earlier date in either order of adding. | `t2_limitDate_empty`, `t2_limitDate_invalidated_timer`, `t2_limitDate_queued_block`, `t2_limitDate_one_timer`, `t2_limitDate_two_timers` |
| T3, T4, T5 | A timer fires only in runs of a mode it was added to, once for a date however many modes hold it, and once when added twice to one mode. | `t3_other_mode_not_fired`, `t4_two_modes_once`, `t5_added_twice_once` |
| T6 | A timer added under `.common` fires in the default mode and not in a mode of the probe's own. | `t6_common_in_default`, `t6_common_not_in_own_mode` |
| T7 | A date in the past counts as the moment the timer was made: of two timers with past dates the one made first fires first, whatever the two dates and whichever was added first. Nashi fires timers of exactly one time in the order they were added. | `t7_order_same_date`, `t7_order_past_dates` |
| T8 | A timer added by a timer's block, due at once, fires in the same run. | `t8_added_in_block` |
| T9 | Of two timers due at once that invalidate each other, one fires. | `t9_mutual_invalidate` |
| T10 | A repeating timer does not fire again while its own block is running, in a nested run either. | `t10_reentrant_repeat` |
| F1 | A new timer is valid, its tolerance 0, its `userInfo` the object given or `nil`; the interval of a timer that does not repeat reads 0. | `f1_state_init_block`, `f1_state_init_fire`, `f1_state_init_fireAt`, `f1_state_init_selector`, `f1_state_scheduled`, `f4_interval_nonrepeating` |
| F2 | The fire date of a timer made from an interval is that interval after the moment of the call. | `f2_fire_date_from_interval` |
| F3 | The fire date reads back exactly as given, in the past too; `Date.distantFuture` does not (Nashi keeps no date later than 4039289856 seconds after the reference date, the limit of [CFsrc]). | `f3_fire_date_exact`, `f3_fire_date_distant` |
| F4, F5 | A repeating timer made with an interval of 0 or less has the interval 0.0001; a smaller positive interval and 1e10 are kept; such a timer fires. | `f4_interval_init_block`, `f4_interval_init_fire`, `f4_interval_init_fireAt`, `f4_interval_init_selector`, `f4_interval_scheduled`, `f5_nonpositive_interval_fires` |
| F6 | Inside its own block a timer is valid; after it a nonrepeating timer is not. | `f6_isValid_in_block_nonrepeating`, `f6_isValid_in_block_repeating` |
| F7, F8 | Inside the block of a nonrepeating timer `fireDate` is still the date given; once the timer is invalid, fired or not, it is neither that date nor later than the clock. Nashi reads the reference date then, as [CFsrc] returns 0 for an invalid timer. | `f7_fire_date_after_fired`, `f8_fire_date_invalidated_unfired` |
| F9 | Not answered: the three runs disagreed (quarantined). Nashi keeps a repeating timer on the schedule of its first date and interval, as D36 says. | none |
| F10 | A fire date set on a timer in no loop reads back; set to the past it makes a scheduled timer due; set later it postpones the firing; set inside the block of a repeating timer it stands; set on an invalid timer it does nothing. | `f10_set_fire_date_unscheduled`, `f10_set_fire_date_advance`, `f10_set_fire_date_postpone`, `f10_set_fire_date_in_block`, `f10_set_fire_date_invalidated` |
| F11 | The tolerance of a repeating timer reads back as set but never above half the interval; below zero is kept; it can be set on an invalid timer; it leaves date and interval alone. | `f11_tolerance_values`, `f11_tolerance_new_scheduled`, `f11_tolerance_leaves_date`, `f11_tolerance_invalidated` |
| F12 | `timeInterval` and `tolerance` keep their values after `invalidate()`. | `f12_state_after_invalidate` |
| F13 | `userInfo` is readable in the timer's own method. | `f13_user_info_in_method` |
| V1 | `fire()` on a timer in no loop calls it; a nonrepeating one is invalid afterwards and fires no more, a repeating one stays valid and fires at every call. | `v1_fire_unscheduled_nonrepeating`, `v1_fire_unscheduled_repeating` |
| V2 | `fire()` leaves the fire date of a repeating timer as it was. | `v2_fire_keeps_schedule_scheduled`, `v2_fire_keeps_schedule_unscheduled` |
| V3 | `fire()` on a scheduled nonrepeating timer that is not due calls it and takes it out of the loop. | `v3_fire_scheduled_not_due` |
| V4 | `fire()` on an invalid timer does nothing. | `v4_fire_invalidated` |
| V5 | `fire()` inside the timer's own block calls the block again, nested. | `v5_fire_inside_own_block` |
| V6 | An invalidated timer that was due never fires; `invalidate()` twice is as once; a repeating timer invalidated in its third call has fired three times. | `v6_invalidate_due_never_fires`, `v6_invalidate_state`, `v6_invalidate_in_block_third` |
| V8 | A loop keeps a scheduled timer and lets go of it when it is invalid; a valid timer keeps its block's captures, its target and its user info, and lets go of them when it is invalidated or has fired without repeating. | `v8_scheduled_timer_kept`, `v8_fired_timer_released`, `v8_block_capture`, `v8_target_kept_unscheduled`, `v8_target_after_fired`, `v8_user_info_kept` |
| V9 | The method of the selector form receives the timer itself, from the loop and from `fire()`. | `v9_selector_receives_timer` |
| B1 | `perform(_:)` returns before the block runs; the block runs once. | `b1_perform_returns_first` |
| B2, B4 | A block of `perform(_:)` and one queued for `.common` run in the default mode and not in a mode of the probe's own. | `b2_perform_modes`, `b4_inModes_common` |
| B3 | A block queued for modes runs in a run of one of them, once in all. | `b3_inModes_one_mode`, `b3_inModes_two_modes_once`, `b5_inModes_one_default` |
| B6, B7 | A queued block alone makes a mode runnable: the run returns `true`. Running a block does not end a run that has something else to wait for. | `b6_block_alone_runnable`, `b7_block_ends_run`, `b7_block_ends_accept_input` |
| B8 | Blocks run in the order they were queued, whichever of the two methods queued them. | `b8_order_same_mode`, `b8_order_mixed` |
| B9, B11 | A block queued from a block or from a timer's block runs in the same run. | `b9_block_from_block`, `b11_block_from_timer` |
| B10 | Of a block and a timer ready at the start of a run the block runs first. | `b10_block_and_timer` |
| B12 | The loop lets go of a block once it has run. | `b12_block_capture_released` |
| S1 | The method returns before the message is sent; the message is sent once, with the argument given, `nil` too. | `s1_returns_before_send`, `s1_nil_argument` |
| S2 | A message is sent in a run of one of its modes, once in all; `.common` stands for the default mode; with no mode it is never sent. | `s2_one_mode`, `s2_two_modes_once`, `s2_common_in_default`, `s2_empty_modes` |
| S3 | Messages are sent by rising order and, of one order, as scheduled; the order compares as an unsigned number capped at `Int.max`, so every negative order sorts with `Int.max`, behind it only by being scheduled later. | `s3_order_sorted`, `s3_same_order`, `s3_negative_and_extremes` |
| S4 | A scheduled message alone does not make a mode runnable and is not sent then; sending one does not end a run. | `s4_message_alone_runnable`, `s4_message_ends_run` |
| S5 | Ready together, the message is sent first, then the block runs, then the timer fires. | `s5_mixed_order` |
| S6 | The loop keeps target and argument until the message is sent or cancelled. | `s6_refs_kept_until_sent`, `s6_refs_released_on_cancel` |
| S7 | `cancelPerform` cancels the messages of that selector, target and argument in every mode, and nothing when one of the three differs. | `s7_cancel_before_run`, `s7_cancel_two_modes`, `s7_cancel_mismatch`, `s7_cancel_nothing` |
| S8 | Target and argument are matched by `isEqual`; `nil` matches only `nil`. | `s8_cancel_equal_target`, `s8_cancel_equal_argument`, `s8_cancel_nil_vs_object` |
| S9 | One cancel removes every matching message. | `s9_scheduled_twice_cancel_once` |
| S10 | `cancelPerformSelectors(withTarget:)` cancels every message of that target and of no other. | `s10_cancel_all_for_target`, `s10_cancel_all_nothing` |
| S11, S12 | A message scheduled from a performed method is not sent with the messages being sent, and scheduling it does not make the run go round again: in a run that only waits for its limit it stays until the next run. One cancelled from a performed method is not sent. | `s11_schedule_from_method`, `s12_cancel_from_method` |
| P1, P6 | A port makes a mode runnable: a run waits for its limit and returns `true`, and `limitDate(forMode:)` is the distant future. | `p1_port_only_result`, `p1_port_only_waits`, `p6_limitDate_port_only` |
| P2, P3, P5 | A port is removed from the mode named and from no other; removing one that was not added does nothing. | `p2_removed_port_empty`, `p3_two_modes_remove_one`, `p5_remove_from_other_mode`, `p5_remove_never_added` |
| P4 | A port added twice to a mode is removed by the second removal. | `p4_added_twice_removed_once` |
| P7 | A timer fires in a mode that also holds a port. | `p7_timer_with_port` |

V7 is E8. One case of F10 (a fire date set on a repeating timer restarting its schedule) was
quarantined with F9; Nashi's repeating timer goes on from the date set by its interval.

A documented statement the simulator contradicts: D41's reading that an object prints as its
`description` does not hold for a run loop, whose description is not the same text twice
(`d41_runloop_object_protocols`): it holds a reading of the clock [CFsrc]. Nashi's holds the
time of the call for the same reason.

### Ended the process

- B5. The call: `perform(inModes:block:)` on `RunLoop.current` (the main thread's loop, the
  probe running on it, nothing of the probe queued or scheduled before), with `modes` an empty
  array and a block that only counts. The process ended with an uncaught
  `NSInvalidArgumentException` raised by the call itself, before any run of the loop; its
  reason says that the modes given to a block performer may be neither `nil` nor without
  elements. The precondition, as a property of the inputs: `modes` has at least one element.
  The implementation traps when `modes` is empty, whatever the receiver and the block, and on
  nothing else; a block queued with one mode or more is queued as D22 says. The goldens that
  bound the case: `b5_inModes_empty_short` (the receiver and the empty array, one step short
  of the call), `b5_inModes_one_default` and B3 (one element: the default mode, and a mode of
  the probe's own), B3's two-mode case, and B4 (`[.common]`).

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `RunLoop` (the class, its six conformances) | C1 | K1 | C2, E13 |
| `RunLoop.current` | C1 | C1 (read twice), K1 | C2, D27 with E10 |
| `RunLoop.main` | C1 | C1 (read twice) | C2 |
| `currentMode` | C3 | C4, C6 | C5, C7 |
| `limitDate(forMode:)` | T2 (one timer) | T2 (empty, invalidated, due), K4 | T1, C7, P6, T2 (a queued block) |
| `add(_:forMode:)` (timer) | T3 | T5, E8, L5 | T4, T6, T8 |
| `add(_:forMode:)` (port) | P1 | P4 | P3, P7 |
| `remove(_:forMode:)` | P2 | P5 | P3, P4 |
| `run(mode:before:)` | E4, E5 | E1, E2, E3, E7, E9 | E6, E13, B6, B7, S4, P1 |
| `run(until:)` | E10 | E11 | E10 (a scheduled timer, a queued block) |
| `run()` | none probed (X2) | none probed (X2) | none probed (X2) |
| `acceptInput(forMode:before:)` | E12 | E1 | B7, E12 |
| `perform(_:)` | B1 | B2 | B8, B9, B10, B11 |
| `perform(inModes:block:)` | B3 | B4, B5 | B6, B7, B8, B12 |
| `perform(_:target:argument:order:modes:)` | S1, S3 | S2 (empty, common), S3 (negative, extremes) | S4, S5, S6, S11 |
| `cancelPerform(_:target:argument:)` | S7 | S8, S9 | S6, S12 |
| `cancelPerformSelectors(withTarget:)` | S10 | S10 (nothing scheduled) | S10 (another target) |
| `RunLoop.Mode`, its conformances, `==`, `hash(into:)` | L2 | L2 (case, the default's string) | K3, L5 |
| `Mode.default`, `Mode.common` | L1, T6 | B4, S2 | T6, K3 |
| `Mode.init(_:)`, `Mode.init(rawValue:)`, `rawValue` | L2, L3 | L3 (empty, non-ASCII), L5 | K3, L4 |
| `Timer` (the class, its six conformances) | F1 | K1 | V8, V9 |
| `scheduledTimer(withTimeInterval:repeats:block:)` | E10, F1 | F4, F5 | V8 (kept by the loop), T3 (not in an own mode) |
| `scheduledTimer(timeInterval:target:selector:userInfo:repeats:)` | E10, F1, V9 | F4 | V8, F13 |
| `init(timeInterval:repeats:block:)` | F1, F2 | F4, F5 | T3, V1 |
| `init(timeInterval:target:selector:userInfo:repeats:)` | F1, V9 | F4 | V8, F13 |
| `init(fire:interval:repeats:block:)` | F3, T7 | F3 (distant dates), F4 | F9, T2 |
| `init(fireAt:interval:target:selector:userInfo:repeats:)` | F3, V9 | F3, F4 | V8, T2 |
| the two members with an invocation | none probed (X1) | none probed (X1) | none probed (X1) |
| `fire()` | V1 | V4, V5 | V2, V3, C6 |
| `invalidate()` | V6 | V6 (twice), V7 | T9, V8, E7 |
| `isValid` | F1, V6 | F6 | V1, V3, F12 |
| `fireDate` | F3 | F2, F8, F10 (invalid) | F7, F9, F10, V2 |
| `timeInterval` | F1 | F4 | F12 |
| `userInfo` | F1 | F1 (`nil`, block forms) | F13 |
| `tolerance` | F1, F11 | F11 (negative, huge, invalid) | F11 (leaves the date alone) |
| `Port` | P1 | P5 | P3, P7 |
| `getCFRunLoop()` | none probed (X3) | none probed (X3) | none probed (X3) |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named (RULEBOOK
R62).

- X1. The two members of `Timer` that take an `NSInvocation`: the class has no Swift
  declaration [Inv], so no probe can make the argument. They would be settled by an
  Objective-C test program, which the probe format does not allow.
- X2. `run()`: with anything attached it does not return (D13), and on the simulator the main
  thread's default mode always holds the system's sources, so a probe that calls it never
  ends. It would be settled on a thread of the probe's own, whose loop holds only what the
  probe adds: `run()` with nothing attached (returns at once), with one nonrepeating timer due
  at once (does it return after the firing?), and with a block that ends the thread. That
  needs `Thread` on the target (the BACKLOG line `Foundation/Threading`). Until then Nashi's
  `run()` is what D13 says: `run(mode:before:)` in the default mode with a limit in the distant
  future, again and again while it returns `true`. Nashi's main loop is never without
  something in its default mode, as the simulator's is not, so `run()` on the main thread does
  not return.
- X3. `getCFRunLoop()`: its result is a type of Core Foundation, which has no module. Nashi's
  is an unimplemented trap.
- X4. `userInfo` of an invalid timer: the page forbids reading it (D39). It would be settled by
  reading it after `invalidate()` and after a nonrepeating timer fired, as `nil` or `===`.
  Nashi's is `nil` then, since the timer has let go of the object (V8).
- X5. The class of a `Timer`, a `RunLoop`, or a `Port` that the API hands out
  (`type(of:) == Timer.self`, the name of the class): [T] says a timer is interchangeable with
  Core Foundation's and [P] that a new port is an `NSMachPort`, so the instances may be of
  classes that have no page. It would be settled by recording `type(of: t) == Timer.self` for a
  timer of each of the four ways of D27, and the same for `RunLoop.current` and `Port()`.
- X6. Descriptions and mirrors of the three classes: they hold addresses (D41). Nashi's timer
  and port print as the root class prints an object, `<NSTimer: 0x…>`; its run loop prints
  that, its current mode, its common modes, the count of timers and ports of each mode, and
  the time of the call. The text of the simulator would be settled only by recording it, which its
  addresses forbid.
- X7. Everything about a second thread: `RunLoop.current` on another thread being another
  object, a timer added to the loop of a thread that is not running, `invalidate()` and
  `perform` called from a thread other than the loop's (D3, D35). Needs `Thread`. Nashi does
  what D1 to D3 say: every thread but the first has a loop of its own that holds nothing until
  something is added, and a block queued or a timer added from another thread wakes a loop
  that waits (`Sources/Foundation/Bridge/Tests/RunLoopTests.swift` holds this with threads of
  the C library).
- X8. The effect of `tolerance` on when a timer fires (D40): only a duration would show it.
- X9. How many times a repeating timer fires in a stretch of time, how late a timer fires, and
  whether a timer ever fires before its date: durations.
- X10. A timer's interval or tolerance that is not a number or is infinite, and a fire date so
  far out that it is no finite time: no page says what they do, and R45 does not let a
  framework value hang a run. They would be settled by `timeInterval`, `tolerance` and
  `fireDate` read back for `.nan` and `.infinity`, and by that a run with such a timer in its
  mode returns at its limit. Nashi keeps such an interval and tolerance as given, treats a time
  that is no number as never due, waits for no timer longer than 504911232 seconds (the limit
  of [CFsrc]), and returns from every such run at its limit.
- X11. The members of the common set on the simulator beyond the default mode (D6): adding a
  mode to the set needs Core Foundation, and the one other mode the system may put there is
  UIKit's. It would be settled by a timer added under `.common` and a run of
  `RunLoop.Mode.tracking`.
- X12. `RunLoop.Mode.common` given to a method that runs the loop (D6 forbids it for Core
  Foundation's function). Nashi treats it as a mode that holds nothing: the run returns `false`.
- X13. A timer added to a second loop while it is in one. [CFadd] says a timer is in one loop
  at a time; it would be settled by a second thread's loop. Nashi adds it to no other loop.
- X14. What `fire()` does to a repeating timer's place in its loop, and `fire()` called while
  the loop is firing that timer from another thread: durations and a second thread.
- X15. A message scheduled while a run still has iterations ahead of it: from a timer's block
  or a queued block, in a mode whose timers wake the run again before its limit. S11's golden
  is of a run that never goes round again, so it does not tell "at the start of a run" from
  "at the start of an iteration". Nashi does what D23 says: the messages for the mode are sent
  at the start of every iteration, so such a message is sent in the same run when the loop
  next goes round (after a timer fired or a block was queued); scheduling one wakes no loop,
  from the loop's thread (S11) or from another (X7). A wake that was asked for before a run
  started is dropped when the run starts, since S11's run, entered after a block was queued
  on the loop, does not go round a second time.
  `Sources/Foundation/RunLoop/Tests/Programs/Loops/main.swift` holds this.

## Probes

280 probes: 222 public and 58 holdout (20.7%). The oracle rejected five of an earlier set: the
four of K2 (build errors, the probes discarded) and the one of B5 (it ended the process, R64;
two public probes took its place).

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  entry of the area, 60 in all, named `compile_class_<type>`, `compile_struct_Mode`,
  `compile_runloop_<member>`, `compile_mode_<member>`, `compile_timer_<member>`, and
  `compile_<type>_conforms_<protocol>`. A method or initializer is bound to a constant of its
  function type (the two `add(_:forMode:)` are told apart by that type), a property to a
  `KeyPath` of its type (`ReferenceWritableKeyPath` for `fireDate` and `tolerance`), a protocol
  requirement to a generic function over the protocol, and a conformance to a generic function
  that requires the protocol. The entries the declarations leave out are probed too, so that
  the Mac's build answers for them (R28): `compile_runloop_getCFRunLoop` names `CFRunLoop`;
  `compile_timer_scheduledTimer_invocation` and `compile_timer_init_invocation` bind the
  member without a type, since `NSInvocation` cannot be written (X1). The two compile probes
  of [Tsyn] were discarded with their entries once the oracle's build rejected them (K2).
- Behavior probes: each name starts with the item it answers (`k2_`, `l4_`, `c5_`, `e7_`,
  `t2_`, `f10_`, `v8_`, `b6_`, `s8_`, `p4_`, ...), and every item of "Unspecified" has at least
  one public probe with the inputs the item names that records the value telling its open
  answers apart (R59). Items with separate cases have a probe each: K1 for each class, C1 for each loop, C3 for a timer, a block and a message, C5 for two modes
  and for one, E1, E4 and P1 for the result and for the margin, E10 for the block, the timer
  and the margin, E12 for each of E3 to E6, T2 for each of its seven cases, T6 for the default
  mode and for a mode of the probe's own, F1 for each of the four initializers and for the two
  `scheduledTimer` methods, F3 for exact and for distant dates, F4 for each way of making a
  timer and for nonrepeating timers, F6 for each kind, F10 for each of its six cases, F11 for
  the values, an invalid timer, the date, and a new scheduled timer, V1 and V2 for each kind,
  V6 for the state, a due timer and the third call, V8 for the target, the user info, the
  target after a firing, a block's capture, a scheduled timer, and a fired one, B3, B7, S2, S4,
  S6, S7, S8, S10 and P5 for each case they name. `d41_runloop_object_protocols`,
  `d41_timer_object_protocols`, and `d41_port_object_protocols` give the conformances of D41
  their behavior probes; they record only Booleans and counts, since the descriptions hold
  addresses (X6).
- Means of observation as applied: every probe that schedules anything uses modes named
  `"probe.RunLoop.<probe>.<letter>"`, except K3 (a constant declared in an extension), L5
  (the empty name), and the probes that ask about the default mode or the common modes (C2,
  E10, E11, T6, F13, B1, B2, B4, B5, B8, B12, S2); those drive the default mode through
  ProbeKit's `ProbeRunLoop` or `run(until:)`. A mode that must not be empty during a wait holds a
  nonrepeating timer at a far-future constant; every timer is invalidated, every message
  cancelled, and every port removed before the probe returns, and a block that may never run is
  made a no-op through a flag (E11, T2, B5, B6). Dates handed to timers are constants, except
  V3, whose date is 0.02 or 0.03 seconds ahead of the clock by its item; the clock is otherwise
  read only for the limits of runs, for the margins, and for the comparisons F2, F7, F9 and T2
  name, and is never recorded. The probes that ask about lifetimes drain an autorelease pool of
  their own before reading a weak reference (R67). K4 leaves its two `scheduledTimer` results
  unused by its item; they are due in about 31 years and call nothing.
- The holdout repeats, with other mode names, dates, intervals, counts, orders, limits, or kinds
  of timer (a target and a selector in place of a block), the items K3, L2, L3, C1, C3, C5, C6,
  E1, E4 to E7, E9, E10, E12, E13, T2 (one timer and several timers), T3 to T7, F1, F3, F4, F6
  to F12, V1 to V3, V6, V8, V9, B1, B3, B7, B8, B10, B12, S1 to S3, S7, S10, P1, and P3. Each
  holdout probe was checked against the public probe of its item: it observes the same behavior
  with other inputs and records nothing that no public probe records (R60). No compile probe is
  in the holdout.
- Nothing under `Sources/` was written or read for the probes. Whether a probe builds on Linux
  was not checked and did not shape any probe; the oracle's build decides the names and types.

## The implementation

Not a statement about Apple's behavior; where a choice is not settled by a golden it follows
[CFsrc] and is named under "Not probed".

- One run is one pass: until the limit is reached or the mode holds nothing, the messages
  scheduled for the mode are sent (D23, X15), the queued blocks run, the loop waits for the
  limit, the next timer, or a wake, the due timers fire in the order of their times, and the
  blocks run again. A mode holds something when it has a valid timer, a port, or a
  queued block; the main thread's default mode always does (C4's probe shows that the main
  loop is in no run of a mode while a probe runs, and E1 that a mode of the probe's own can be
  empty on it).
- A timer's time on the loop is never earlier than the moment its date was given (T7) and
  never further ahead than the longest wait; the date it reads back is the date given (F3).
  A repeating timer that fired moves to the next point of its schedule that lies ahead, unless
  its block set another date (F10).
- Time is read in one file, `RunLoopClock.swift`, from the clock `Date()` reads (ADR-0045).
- All state is behind one lock; a callout is made without it.

## For the implementer

Not a statement about Apple's behavior.

- The run loop of the main thread is what ProbeKit's run-loop part and its host start probes
  from: `RunLoop.main.perform`, `RunLoop.current.run(mode: .default, before: Date.distantPast)`
  as a pass without waiting, `Timer(fire: Date.distantFuture, interval: 0, repeats: false)`
  added to the default mode as what keeps a mode non-empty, and runs with a limit a hundredth
  of a second ahead.
- Probes compare a timer's dates with `Date()` and with limits they build from `Date()`. The
  clock the loop keeps its timers by (RULEBOOK R17) has to be the one `Date()` reads on the
  target, or every "(margin)" item and every comparison of F2, F7 and F9 differs for a reason
  that is not the run loop's.
- An item whose answer three runs of the oracle do not agree on is quarantined by the oracle
  (PROMPT.md §7.2); T1 and V8 are the likeliest.
