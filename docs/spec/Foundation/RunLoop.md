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
apart. No statement of this memo rests on an observation, except the two under "Reported by the
oracle before" (K2 and B5), each marked as such.

The area is not a baseline area: its declarations lie under `Sources/Foundation/RunLoop/`, a
critical path, and their bodies are `nashiUnimplemented("<name>")` with the name `api-docs` gives
the symbol.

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

Fetched 2026-12-01, one page at a time, more than one second apart; [T], [Rps], [Rlim] and
[Ttol] were read again on 2026-12-02 and said the same. The developer.apple.com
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

[CF], [CFrun], [CFcm], [CFadd], [CFpb] and [CFT] describe Core Foundation's functions, not the
members of this area. They are used because [G-RL] says the two objects are one run loop seen
through two interfaces, and [T] and [CFT] say a `Timer` is interchangeable with Core
Foundation's timer. A statement taken from them is marked with its tag, and where it decides
something a probe can see, the same question is repeated as an Unspecified item, since no page
says that the Foundation method behaves as the function it is presumed to call.

## Scope

### The declarations

60 entries of `api-docs/Foundation.json` carry `"area": "Foundation/RunLoop"`:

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
  five initializers of [Tnew], `fire()`, `invalidate()`, `isValid`, `fireDate`, `timeInterval`,
  `userInfo`, `tolerance`; and the 6 conformances [T] lists (the same six as `RunLoop`). The
  two initializers of [Tsyn] have no entry (K2).
- `Port`, kind `class` [P], with `"membersTranscribed": false`: the type of the parameter of two
  members of `RunLoop`. None of its own members is recorded or declared; they belong to an area
  of their own that `BACKLOG.md` does not hold yet.

Every `declaration` is the Swift declaration the symbol's page shows. Availability is that of
the page: iOS 2.0 for all but `perform(_:)`, `perform(inModes:block:)`, and the three members of
`Timer` that take a block (iOS 10.0), and `tolerance` (iOS 7.0). No entry is deprecated.

### What Nashi declares

`Sources/Foundation/RunLoop/RunLoop.swift` and `Timer.swift` declare 57 of the 60 entries
(the conformances by inheritance from `NSObject`). They are Swift classes that carry the
Objective-C names of the pages (`NSRunLoop`, `NSTimer`, `NSPort`), `open` with `open` members as
an imported Objective-C class is.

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
- **The mode type.** `RunLoop.Mode` is a structure declared in an extension of the class, with
  `RawRepresentable`, `Equatable`, `Hashable` and `Sendable` stated, and `==` and `hash(into:)`
  written out so that their bodies can be unimplemented traps like the rest. `default` and
  `common` are `static let`, as their pages show.
- **`Port`.** The class alone, with the `init()` it inherits from `NSObject` overridden by a
  trap named `Port.init()`: [P] says that creating a `Port` yields an instance of the concrete
  class `NSMachPort`, which the inherited initializer would not do. The override adds no name
  a Swift source could not already spell (`Port()` is the inherited initializer of `NSObject`,
  whose entry belongs to the area of that class), so it has no entry of its own in `api-docs`.
  The items of P need `Port()` to return an object, so the implementer of this area gives the
  override a body or says in "Not probed" why P stays open.
- **Nothing else is public.** The implementation adds no public or `open` name beyond these
  declarations and the three of the next list: no type alias for a mode, no public type for an
  invocation, no name of Core Foundation, and no override of `init()` on `RunLoop` or `Timer`
  that a page does not give (K1 says what the compiler accepts). `tools/api-coverage` and
  RULEBOOK R13 hold the module to `api-docs`.

Not declared, though `api-docs` records them, because a type their signature names does not
exist on the target; each stays uncovered until that type does:

- `RunLoop.getCFRunLoop()` returns `CFRunLoop`, a type of Core Foundation, which has no module.
- `Timer.scheduledTimer(timeInterval:invocation:repeats:)` and
  `Timer.init(timeInterval:invocation:repeats:)` take an `NSInvocation`. [Inv] has an
  Objective-C declaration only, so no Swift source can form the argument on either platform;
  nothing of the two can be probed (X1).

Neither recorded nor declared:

- `Timer.init(fireDate:interval:repeats:block:)` and
  `Timer.init(fireDate:interval:target:selector:userInfo:repeats:)` [Tsyn]: the pages hold a
  declaration and nothing else, name no Objective-C counterpart, and their page data identifies
  each as synthesized from the same Objective-C initializer as `init(fire:…)` and
  `init(fireAt:…)`. The Mac's compiler rejects both spellings (K2, "Reported by the oracle
  before"), so by RULEBOOK R28 they are no entries of `api-docs`, and no probe names them.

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
  `NSObject` (D41) and no page listing it for either. Nashi's `RunLoop` inherits it and its
  `Timer` does not. If `Timer()` builds on the Mac, record `isValid` and `timeInterval` of the
  result and whether `fire()` on it returns; if `RunLoop()` builds, record
  `RunLoop() === RunLoop.current`.
- K2. Settled, by the oracle's build and not by a golden: neither `fireDate:` spelling of
  [Tsyn] builds ("Reported by the oracle before"). Nothing is left to probe; what a timer of
  `init(fire:…)` and `init(fireAt:…)` holds is F1 and F3.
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
- T11. `limitDate(forMode:)` called from inside a timer's own block, for the mode it fired in.
  The timer is repeating, its first date the past constant 0 and its interval 1000; the mode
  also holds a second timer at a far-future constant F. Record whether the result is `nil`,
  whether it equals F, whether it is later than `Date()`, and whether it is at most 1000
  seconds later than `Date()` (the firing timer's own next date). The same with the firing
  timer alone in the mode, and with a nonrepeating firing timer alone in the mode (is the
  result `nil`: does the timer still count while its block runs?). The block calls
  `limitDate` once, guarded by a flag.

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
- B5. `perform(inModes:block:)` with an empty array ends the process ("Reported by the oracle
  before"), so the call is not made. What bounds it instead is the nearest input, an array of
  one element (RULEBOOK R64): a block queued with `[.default]`, the count of its calls before a
  run, after a run of the default mode, and after a second one. B3 gives one mode and two modes
  of the probe's own, B4 `[.common]`. A probe that stops short of the call records something
  the API answers or is not written: one that calls nothing of the area bounds nothing.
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
  empty array, whether it is ever sent. The last case is asked alone, with nothing else
  recorded beside it: the block form ends the process on an empty array (B5), no source says
  whether this form does, and if it does the case is recorded as RULEBOOK R64 says.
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
  within the same call of `run(mode:before:)` (limit 0.2 seconds ahead) or not. Asked twice,
  since the two differ in whether the run goes round again after the method returned: in a
  mode that holds nothing else but a never-due timer, and in a mode that also holds a
  repeating timer with the interval 0.01, whose firings make the loop iterate while the call
  lasts (the timer's block only counts and is invalidated after the call).
- S12. Cancelling from inside a performed method a message that is scheduled with a higher
  order and not yet sent in the same pass: whether the second is still sent.
- S13. D23 places the message at the start of the next iteration of the loop, not of the next
  run. A message scheduled during a run, from a callout that is not a performed method, for
  the mode that is running: from the block of a timer that is due at once, and from a block
  queued with `perform(inModes:block:)`. For each, in a mode that also holds a repeating timer
  with the interval 0.01 (so that the same call goes on iterating), one call of
  `run(mode:before:)` with a limit 0.3 seconds ahead: whether the method had been called when
  the call returned. And the same in a mode that holds nothing else but a never-due timer
  (nothing makes the loop go round again): called when the call returned, or only in a second
  call, whose outcome is recorded too. Together the two say whether a message waits for an
  iteration that something else brings about, or itself brings one about.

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

## Reported by the oracle before

This unit ran once before and was reverted with its probes and goldens (the commits of
2026-12-01 that carry `Item: Foundation/RunLoop`; the probe stage of that run is commit
21813175). Two things the oracle reported for probes it rejected are kept here, because without
them the same probes would be written and rejected again. Neither rests on a golden that exists
now; a statement of this section is an oracle observation in the sense of RULEBOOK R1, and the
goldens of the probes that bound B5 confirm or contradict it in the run to come.

- K2. The Mac's compiler rejected `Timer(fireDate:interval:repeats:block:)` and
  `Timer(fireDate:interval:target:selector:userInfo:repeats:)`, naming
  `init(fire:interval:repeats:block:)` and
  `init(fireAt:interval:target:selector:userInfo:repeats:)` as what each had been renamed to.
  The two spellings are therefore not part of the API a Swift source can call.

### Ended the process

- B5. The call: `perform(inModes:block:)` on `RunLoop.current` (the main thread's loop, the
  probe running on it, nothing of the probe queued or scheduled before), with `modes` an empty
  array and a block that only counts. The process ended in the call itself, before any run of
  the loop. The precondition, as a property of the inputs: `modes` has at least one element.
  The implementation traps when `modes` is empty, whatever the receiver and the block, and on
  nothing else; a block queued with one mode or more is queued as D22 says. What bounds the
  case is listed under B5 of "Unspecified". Whether `perform(_:target:argument:order:modes:)`
  shares the precondition was not observed (S2).

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `RunLoop` (the class, its six conformances) | C1 | K1 | C2, E13 |
| `RunLoop.current` | C1 | C1 (read twice), K1 | C2, D27 with E10 |
| `RunLoop.main` | C1 | C1 (read twice) | C2 |
| `currentMode` | C3 | C4, C6 | C5, C7 |
| `limitDate(forMode:)` | T2 (one timer) | T2 (empty, invalidated, due), K4 | T1, T11, C7, P6, T2 (a queued block) |
| `add(_:forMode:)` (timer) | T3 | T5, E8, L5 | T4, T6, T8 |
| `add(_:forMode:)` (port) | P1 | P4 | P3, P7 |
| `remove(_:forMode:)` | P2 | P5 | P3, P4 |
| `run(mode:before:)` | E4, E5 | E1, E2, E3, E7, E9 | E6, E13, B6, B7, S4, P1 |
| `run(until:)` | E10 | E11 | E10 (a scheduled timer, a queued block) |
| `run()` | none probed (X2) | none probed (X2) | none probed (X2) |
| `acceptInput(forMode:before:)` | E12 | E1 | B7, E12 |
| `perform(_:)` | B1 | B2 | B8, B9, B10, B11 |
| `perform(inModes:block:)` | B3 | B4, B5 | B6, B7, B8, B12 |
| `perform(_:target:argument:order:modes:)` | S1, S3 | S2 (empty, common), S3 (negative, extremes) | S4, S5, S6, S11, S13 |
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
  future, again and again while it returns `true`.
- X3. `getCFRunLoop()`: its result is a type of Core Foundation, which has no module.
- X4. `userInfo` of an invalid timer: the page forbids reading it (D39). It would be settled by
  reading it after `invalidate()` and after a nonrepeating timer fired, as `nil` or `===`.
- X5. The class of a `Timer`, a `RunLoop`, or a `Port` that the API hands out
  (`type(of:) == Timer.self`, the name of the class): [T] says a timer is interchangeable with
  Core Foundation's and [P] that a new port is an `NSMachPort`, so the instances may be of
  classes that have no page. It would be settled by recording `type(of: t) == Timer.self` for a
  timer of each of the four ways of D27, and the same for `RunLoop.current` and `Port()`.
- X6. Descriptions and mirrors of the three classes: they hold addresses (D41).
- X7. Everything about a second thread: `RunLoop.current` on another thread being another
  object, a timer added to the loop of a thread that is not running, `invalidate()` and
  `perform` called from a thread other than the loop's (D3, D35). Needs `Thread`.
- X8. The effect of `tolerance` on when a timer fires (D40): only a duration would show it.
- X9. How many times a repeating timer fires in a stretch of time, how late a timer fires, and
  whether a timer ever fires before its date: durations.
- X10. A timer's interval or tolerance that is not a number or is infinite, and a fire date so
  far out that it is no finite time: no page says what they do, and R45 does not let a
  framework value hang a run. They would be settled by `timeInterval`, `tolerance` and
  `fireDate` read back for `.nan` and `.infinity`, and by that a run with such a timer in its
  mode returns at its limit.
- X11. The members of the common set on the simulator beyond the default mode (D6): adding a
  mode to the set needs Core Foundation, and the one other mode the system may put there is
  UIKit's. It would be settled by a timer added under `.common` and a run of
  `RunLoop.Mode.tracking`.
- X12. `RunLoop.Mode.common` given to a method that runs the loop (D6 forbids it for Core
  Foundation's function).

## Probes

289 probes: 229 public and 60 holdout (20.8%), under `conformance/probes/Foundation/RunLoop/` and
`conformance/holdout/Foundation/RunLoop/`.

- Compile probes (PROMPT.md §7.5 item 2): one per entry of the area, 60 in all, each named in
  `api-docs` under `compileProbe`. A method or initializer is bound to a constant of its
  function type (the two `add(_:forMode:)` are told apart by that type), a property to a key
  path of its type, a protocol requirement to a generic function over the protocol, and a
  conformance to a generic function that requires it. The entries the declarations leave out
  are probed too, so that the Mac's build answers for them (R28): `compile_runloop_getCFRunLoop`
  names `CFRunLoop`, and the two members with an invocation are bound without a type (X1). No
  compile probe is in the holdout, and none names a spelling of [Tsyn] (K2).
- Behavior probes: each name starts with the item it answers, and every item of "Unspecified"
  but K2 (settled) and V7 (which is E8, `e8_invalid_before_add`) has at least one public probe
  with the inputs the item names that records the value telling its open answers apart (R59).
  An item with several cases has a probe per case; T11 has one for each of its three timers,
  S11 one for the mode with only a never-due timer and one with the repeating timer of
  interval 0.01, and S13 one for each callout (a timer's block, a queued block) in each of the
  two modes. B5 is bounded by `b5_inModes_one_default` with B3 and B4; no probe calls
  `perform(inModes: [])`. S2's empty array is asked by `s2_empty_modes` alone.
  `d41_runloop_object_protocols`, `d41_timer_object_protocols`, and
  `d41_port_object_protocols` record Booleans and counts for D41 (X6).
- Every probe that schedules anything uses modes named `"probe.RunLoop.<probe>.<letter>"`,
  except where its item asks of the default mode, the common modes, a constant declared in an
  extension (K3), or the empty name (L5). Probes follow "Means of observation": constant dates,
  the clock read only for limits, margins and the comparisons the items name, weak references
  read after a pool of the probe's own drained, and every timer, message, port and block put
  away or made a no-op before the probe returns.
- The holdout, each probe beside the public probe that observes the same behavior with other
  inputs (R60):
  `b10_block_and_timer_other` beside `b10_block_and_timer`;
  `b12_block_capture_released_other` beside `b12_block_capture_released`;
  `b1_perform_returns_first_other` beside `b1_perform_returns_first`;
  `b3_inModes_one_mode_other` beside `b3_inModes_one_mode`;
  `b7_block_ends_run_other` beside `b7_block_ends_run`;
  `b8_order_same_mode_other` beside `b8_order_same_mode`;
  `c1_current_identity_other` beside `c1_current_identity`;
  `c3_mode_in_timer_block_other` beside `c3_mode_in_timer_block`;
  `c5_nested_modes_other` beside `c5_nested_modes`;
  `c6_mode_during_fire_other` beside `c6_mode_during_fire`;
  `e10_run_until_queued_block_other` beside `e10_run_until_queued_block`;
  `e12_accept_input_due_timer_other` beside `e12_accept_input_due_timer`;
  `e13_nested_same_mode_run_other` beside `e13_nested_same_mode_run`;
  `e1_empty_mode_results_other` beside `e1_empty_mode_results`;
  `e4_limit_reached_result_other` beside `e4_limit_reached_result`;
  `e5_due_timer_only_other` beside `e5_due_timer_only`;
  `e6_due_and_never_due_other` beside `e6_due_timer_with_other`;
  `e7_invalidated_timer_mode_other` beside `e7_invalidated_timer_mode`;
  `e9_after_fired_timer_other` beside `e9_after_fired_timer`;
  `f10_set_fire_date_advance_other` beside `f10_set_fire_date_advance`;
  `f10_set_fire_date_unscheduled_other` beside `f10_set_fire_date_unscheduled`;
  `f11_tolerance_values_other` beside `f11_tolerance_values`;
  `f12_state_after_invalidate_other` beside `f12_state_after_invalidate`;
  `f1_state_init_block_other` beside `f1_state_init_block`;
  `f1_state_init_fireAt_other` beside `f1_state_init_fireAt`;
  `f3_fire_date_exact_other` beside `f3_fire_date_exact`;
  `f4_interval_init_block_other` beside `f4_interval_init_block`;
  `f4_interval_nonrepeating_other` beside `f4_interval_nonrepeating`;
  `f6_isValid_in_block_nonrepeating_other` beside `f6_isValid_in_block_nonrepeating`;
  `f7_fire_date_after_fired_other` beside `f7_fire_date_after_fired`;
  `f8_fire_date_invalidated_unfired_other` beside `f8_fire_date_invalidated_unfired`;
  `f9_repeating_schedule_kept_other` beside `f9_repeating_schedule_kept`;
  `k3_mode_constants_other` beside `k3_mode_constants`;
  `l2_equality_other` beside `l2_equality`;
  `l2_hash_and_set_other` beside `l2_hash_and_set`;
  `l3_raw_value_unchanged_other` beside `l3_raw_value_unchanged`;
  `p1_port_only_result_other` beside `p1_port_only_result`;
  `p3_two_modes_remove_one_other` beside `p3_two_modes_remove_one`;
  `s10_cancel_all_for_target_other` beside `s10_cancel_all_for_target`;
  `s13_from_timer_iterating_other` beside `s13_from_timer_iterating`;
  `s1_returns_before_send_other` beside `s1_returns_before_send`;
  `s2_one_mode_other` beside `s2_one_mode`;
  `s3_order_sorted_other` beside `s3_order_sorted`;
  `s7_cancel_before_run_other` beside `s7_cancel_before_run`;
  `t11_limitDate_in_block_with_other_other` beside `t11_limitDate_in_block_with_other`;
  `t2_limitDate_one_timer_other` beside `t2_limitDate_one_timer`;
  `t2_limitDate_two_timers_other` beside `t2_limitDate_two_timers`;
  `t3_other_mode_not_fired_other` beside `t3_other_mode_not_fired`;
  `t4_two_modes_once_other` beside `t4_two_modes_once`;
  `t5_added_twice_once_other` beside `t5_added_twice_once`;
  `t6_common_in_default_other` beside `t6_common_in_default`;
  `t7_order_past_dates_other` beside `t7_order_past_dates`;
  `v1_fire_unscheduled_nonrepeating_other` beside `v1_fire_unscheduled_nonrepeating`;
  `v1_fire_unscheduled_repeating_other` beside `v1_fire_unscheduled_repeating`;
  `v2_fire_keeps_schedule_unscheduled_other` beside `v2_fire_keeps_schedule_unscheduled`;
  `v3_fire_scheduled_not_due_other` beside `v3_fire_scheduled_not_due`;
  `v6_invalidate_in_block_third_other` beside `v6_invalidate_in_block_third`;
  `v6_invalidate_state_other` beside `v6_invalidate_state`;
  `v8_target_kept_unscheduled_other` beside `v8_target_kept_unscheduled`;
  `v9_selector_receives_timer_other` beside `v9_selector_receives_timer`.
- Nothing under `Sources/` was read or written for the probes, and whether a probe builds or
  passes on Linux shaped none of them.

## For the implementer

Not a statement about Apple's behavior.

- The run loop of the main thread is what ProbeKit's run-loop part and its host start probes
  from: `RunLoop.main.perform`, `RunLoop.current.run(mode: .default, before: Date.distantPast)`
  as a pass without waiting, `Timer(fire: Date.distantFuture, interval: 0, repeats: false)`
  added to the default mode as what keeps a mode non-empty, and runs with a limit a hundredth
  of a second ahead.
- Probes compare a timer's dates with `Date()` and with limits they build from `Date()`. The
  loop therefore keeps its timers and its limits by the time `Date()` gives on the target, or
  every "(margin)" item and every comparison of F2, F7, F9 and T11 differs for a reason that
  is not the run loop's. RULEBOOK R17 lets framework code take time only through the virtual
  clock and never from the wall clock; the two requirements meet when the loop has one source
  of time, the one behind `Date()` on the target, and waits by it. If the target has no such
  source that the loop can wait by, that is a finding to report as blocking the unit, not
  something an ADR of the unit settles against the rule.
- D23 and S13: a scheduled message belongs to the next iteration of the loop. A run that goes
  on iterating (the main thread's default mode under `run()`) sends messages scheduled while
  it lasts; sending them only on entry of a run method is not what D23 says.
- `limitDate(forMode:)` and the wait of a run look for the next timer the same way (T11).
- An item whose answer three runs of the oracle do not agree on is quarantined by the oracle
  (PROMPT.md §7.2); T1 and V8 are the likeliest.
