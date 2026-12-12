<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Schedulers

Spec memo for the two protocols with which Combine describes where and when a closure runs
(`Scheduler`, `SchedulerTimeIntervalConvertible`), the one scheduler the module itself has
(`ImmediateScheduler` with its time type and its stride), and the two operators of `Publisher`
that move messages onto a scheduler (`receive(on:options:)`, `subscribe(on:options:)`) with the
publishers they return (`Publishers.ReceiveOn`, `Publishers.SubscribeOn`) (PROMPT.md §7.6 step 2).
Every statement is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks
what the pages do not say; each such item states the inputs that make the open answers differ and
the value that tells them apart.

The oracle has run the probes of the area once (2026-11-28). What it refused to build and the calls
that ended the process are recorded under K1 in "Probes per item" and in "Ended the process"; what
the goldens of the public probes answer is in "Answers of the oracle run", and the items above it
state the questions as they were asked.

## Sources

Fetched 2026-11-28, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Scheduler] | https://developer.apple.com/documentation/combine/scheduler and its member pages `schedulertimetype`, `scheduleroptions`, `now`, `minimumtolerance`, `schedule(options:_:)`, `schedule(after:tolerance:options:_:)`, `schedule(after:interval:tolerance:options:_:)`, `schedule(_:)`, `schedule(after:_:)`, `schedule(after:tolerance:_:)`, `schedule(after:interval:_:)`, `schedule(after:interval:tolerance:_:)` |
| [Interval] | https://developer.apple.com/documentation/combine/schedulertimeintervalconvertible and its member pages `seconds(_:)` (two), `milliseconds(_:)`, `microseconds(_:)`, `nanoseconds(_:)` |
| [Immediate] | https://developer.apple.com/documentation/combine/immediatescheduler and its member pages `shared`, `scheduleroptions`, `now`, `minimumtolerance`, `schedule(options:_:)`, `schedule(after:tolerance:options:_:)`, `schedule(after:interval:tolerance:options:_:)` |
| [Time] | https://developer.apple.com/documentation/combine/immediatescheduler/schedulertimetype and its member pages `distance(to:)`, `advanced(by:)` |
| [Stride] | https://developer.apple.com/documentation/combine/immediatescheduler/schedulertimetype/stride and its member pages `init(_:)`, `init(exactly:)`, `init(floatliteral:)`, `init(integerliteral:)`, `seconds(_:)` (two), `milliseconds(_:)`, `microseconds(_:)`, `nanoseconds(_:)`, `floatliteraltype`, `integerliteraltype`, `magnitude` (the type alias and the property) |
| [receive] | https://developer.apple.com/documentation/combine/publisher/receive(on:options:) |
| [subscribe] | https://developer.apple.com/documentation/combine/publisher/subscribe(on:options:) |
| [ReceiveOn] | https://developer.apple.com/documentation/combine/publishers/receiveon and its member pages `init(upstream:scheduler:options:)`, `output`, `failure`, `upstream`, `scheduler`, `options` |
| [SubscribeOn] | https://developer.apple.com/documentation/combine/publishers/subscribeon and its member pages `init(upstream:scheduler:options:)`, `output`, `failure`, `upstream`, `scheduler`, `options` |
| [Article] | https://developer.apple.com/documentation/combine/receiving-and-handling-events-with-combine (the one paragraph on `receive(on:options:)`) |
| [Swift] | https://developer.apple.com/documentation/swift/comparable, https://developer.apple.com/documentation/swift/additivearithmetic, https://developer.apple.com/documentation/swift/numeric (only the lists of requirements, for the URLs of the operators the stride must have) |

Requests that answered 404, so that no page exists for the name:
- under `immediatescheduler/schedulertimetype/stride`: `+(_:_:)`, `-(_:_:)`, `*(_:_:)`,
  `_(_:_:)` (the spelling the site gives `<`), `==(_:_:)`, `+=(_:_:)`, `-=(_:_:)`, `*=(_:_:)`,
  `init(from:)`, `encode(to:)`, `zero`, and the collections `comparable-implementations`,
  `additivearithmetic-implementations`, `numeric-implementations`,
  `signednumeric-implementations`, `equatable-implementations`;
- under `immediatescheduler/schedulertimetype`: `_(_:_:)`, `==(_:_:)`, and the collections
  `comparable-implementations`, `strideable-implementations`, `equatable-implementations`;
- under `immediatescheduler`: `init()`, `schedule(_:)`, `scheduler-implementations`;
- `publishers/receiveon/receive(subscriber:)` and `publishers/subscribeon/receive(subscriber:)`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Cancellable`, and
`Subscribers.Demand` rest on `docs/spec/Combine/Protocols.md`; about `sink` and `Just` on
`docs/spec/Combine/Sink.md`; about `PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about
`Publishers.Sequence` on `docs/spec/Combine/Sequence.md`. What earlier oracle runs recorded of
calls that end the process (a request for no elements, an element before the subscription, a
demand below zero) is in the sections "Ended the process" and "Not probed" of the memos of those
areas; the items below that come near such a call say so.

## Scope

- In: the 86 entries `api-docs/Combine.json` lists under the area `Combine/Schedulers`: 2
  protocols, 2 associated types, 5 structures, 16 conformances, 8 type aliases, 12 properties, 7
  initializers, 28 methods, and 6 operators.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: the schedulers of Foundation and Dispatch (`RunLoop`, `DispatchQueue`, `OperationQueue`),
  which are not of this module and which [Scheduler] does not list among the conforming types of
  its own module; the operators that take a scheduler for the sake of time (`debounce`,
  `throttle`, `delay`, `timeout`, `measureInterval`, `collect(_:options:)` by time), which are
  `Combine/Timing`; `Timer` publishers. The examples of [receive] and [subscribe] use
  `RunLoop.main` and a dispatch queue; nothing here depends on them.

### The declarations

`Scheduler` ([Scheduler]) is a protocol whose primary associated type is `SchedulerTimeType`.

| Member | Declaration, in short | Requirement |
|---|---|---|
| `SchedulerTimeType` | associated type, `Strideable`, whose `Stride` is `SchedulerTimeIntervalConvertible` | yes |
| `SchedulerOptions` | associated type without a constraint | yes |
| `now` | read-only property of the type `SchedulerTimeType` | yes |
| `minimumTolerance` | read-only property of the type `SchedulerTimeType.Stride` | yes |
| `schedule(options:_:)` | `options` of the type `SchedulerOptions?`, then an unlabelled escaping closure `() -> Void`; no result | yes |
| `schedule(after:tolerance:options:_:)` | `after date` (a `SchedulerTimeType`), `tolerance` (a stride), `options`, the closure; no result | yes |
| `schedule(after:interval:tolerance:options:_:)` | `after date`, `interval` (a stride), `tolerance`, `options`, the closure; result `any Cancellable` | yes |
| `schedule(_:)` | the closure alone; no result | no |
| `schedule(after:_:)` | `after date`, the closure; no result | no |
| `schedule(after:tolerance:_:)` | `after date`, `tolerance`, the closure; no result | no |
| `schedule(after:interval:_:)` | `after date`, `interval`, the closure; result `any Cancellable` | no |
| `schedule(after:interval:tolerance:_:)` | `after date`, `interval`, `tolerance`, the closure; result `any Cancellable` | no |

The column "Requirement" is what the page data of [Scheduler] marks as required. The five members
it does not mark are declared in an extension of the protocol; they are the forms without
`options`, and without `tolerance` where the name has none. None of the eight declarations of
[Scheduler] shows `@discardableResult`.

`SchedulerTimeIntervalConvertible` ([Interval]) has five static requirements, each returning
`Self`: `seconds(_ s: Int)`, `seconds(_ s: Double)`, `milliseconds(_ ms: Int)`,
`microseconds(_ us: Int)`, `nanoseconds(_ ns: Int)`. All five are marked required and the page
shows no default implementation.

`ImmediateScheduler` ([Immediate]) is a structure that conforms to `Scheduler`.

| Member | Declaration, in short |
|---|---|
| `shared` | `static let`, of the type `ImmediateScheduler` |
| `SchedulerTimeType` | a nested structure ([Time]) |
| `SchedulerOptions` | a type alias of `Never` |
| `now` | read-only, `ImmediateScheduler.SchedulerTimeType` |
| `minimumTolerance` | read-only, `ImmediateScheduler.SchedulerTimeType.Stride` |
| `schedule(options:_:)`, `schedule(after:tolerance:options:_:)` | as the requirements, with the types of this scheduler |
| `schedule(after:interval:tolerance:options:_:)` | as the requirement; this one is shown with `@discardableResult` |

`ImmediateScheduler.SchedulerTimeType` ([Time]) conforms to `Strideable` (and so to `Comparable`
and `Equatable`) and has two members with a page: `distance(to other:)`, which returns a stride,
and `advanced(by n:)`, which returns a time. No initializer has a page.

`ImmediateScheduler.SchedulerTimeType.Stride` ([Stride]) conforms to `ExpressibleByFloatLiteral`,
`ExpressibleByIntegerLiteral`, `Comparable`, `Equatable`, `AdditiveArithmetic`, `Numeric`,
`SignedNumeric`, `Decodable`, `Encodable`, and `SchedulerTimeIntervalConvertible`.

| Member | Declaration, in short |
|---|---|
| `FloatLiteralType`, `IntegerLiteralType`, `Magnitude` | type aliases of `Double`, `Int`, `Int` |
| `magnitude` | `var magnitude: Int`, shown without `{ get }`: it can be assigned |
| `init(_ value: Int)` | |
| `init(integerLiteral value: Int)`, `init(floatLiteral value: Double)` | |
| `init?<T>(exactly source: T)` | `T` is a `BinaryInteger`; failable |
| `seconds(_:)` (`Int`), `seconds(_:)` (`Double`), `milliseconds(_:)`, `microseconds(_:)`, `nanoseconds(_:)` | static, each returns a stride |
| `==`, `<`, `+`, `-`, `*`, `*=`, `init(from:)`, `encode(to:)` | no page (404); the conformances the page lists require them |

The two operators and their publishers:

| Page | Declaration, in short | Result type |
|---|---|---|
| [receive] | `receive<S>(on scheduler: S, options: S.SchedulerOptions? = nil)`, `S` a `Scheduler` | `Publishers.ReceiveOn<Self, S>` |
| [subscribe] | `subscribe<S>(on scheduler: S, options: S.SchedulerOptions? = nil)`, `S` a `Scheduler` | `Publishers.SubscribeOn<Self, S>` |

| Type | Generic parameters | `Output` | `Failure` | Stored properties | Initializer |
|---|---|---|---|---|---|
| `Publishers.ReceiveOn` | `Upstream`, a publisher; `Context`, a scheduler | the upstream's | the upstream's | `upstream`, `scheduler`, `options` (a `Context.SchedulerOptions?`), all `let` | `init(upstream:scheduler:options:)`, no default value |
| `Publishers.SubscribeOn` | the same | the upstream's | the upstream's | the same | the same |

Neither publisher lists a conformance other than `Publisher`; in particular neither is
`Equatable`, whatever the upstream and the scheduler.

What follows from the types alone, and a compile probe can show:
- `Scheduler` can be written with its primary associated type: `any Scheduler<T>` and
  `some Scheduler<T>` name a scheduler whose time type is `T`.
- A type that declares the two associated types, the two properties, and the three `schedule`
  methods with `options` conforms to `Scheduler`; the five other `schedule` methods can then be
  called on it without being written.
- A type conforms to `SchedulerTimeIntervalConvertible` by writing the five static methods.
  `.seconds(1)` names the `Int` form and `.seconds(1.5)` the `Double` form.
- The stride of a scheduler's time type can be written as `.milliseconds(500)` and the like where
  a `SchedulerTimeType.Stride` is expected, as [Scheduler] says.
- `options` of the two operators has the default `nil`; the initializers of the two publishers
  have no default. Both spell the parameter as an optional of the scheduler's `SchedulerOptions`.
- For `ImmediateScheduler` the options are `Never?`, so the only value that can be passed is
  `nil`, to the operators and to its own `schedule` methods alike.
- `ImmediateScheduler.shared` has the type `ImmediateScheduler`. `now` has the type
  `ImmediateScheduler.SchedulerTimeType`, and `minimumTolerance` the type of its stride.
- `ImmediateScheduler.SchedulerTimeType.Stride` can be written as an integer literal and as a
  floating-point literal; its `magnitude` is an `Int` and can be assigned to on a `var`.
- The result of `schedule(after:interval:tolerance:options:_:)` of `ImmediateScheduler` may be
  left unused without a warning. Whether the same holds for the three forms of the protocol that
  return a `Cancellable` is not shown on their pages (see "Not probed").
- `receive(on:options:)` and `receive(subscriber:)`, and `subscribe(on:options:)` and
  `subscribe(_:)`, are told apart by their labels; `p.receive(on: s)` and `p.subscribe(on: s)`
  build for any publisher `p` and scheduler `s` and have the result types of the table.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The five `schedule` methods the page data does not mark as required are declared in an
  extension of `Scheduler` and recorded under the protocol's name with the URL of their own page.
- The eight members of the stride that the listed conformances require and that have no page
  (`==`, `<`, `+`, `-`, `*`, `*=`, `init(from:)`, `encode(to:)`) are declared, and recorded in
  `api-docs` with `requirementOf` and the page of the requirement in the Swift documentation, as
  earlier areas did for `Subscribers.Demand`. They are written out and not left to the compiler
  to synthesize; their bodies are the `Int` operations on `magnitude` and the keyed form with the
  one key `magnitude` that S1 to S14 under "Answers of the oracle run" show.
- Nothing else is declared for the conformances: `zero`, `+=`, `-=`, the negation of the stride,
  and `==` and `<` of the time type come from the default implementations of the standard
  library's protocols, add no public symbol, and get their behavior from the members above.
- `receive(subscriber:)` of the two publishers has no page; the entries cite the requirement of
  `Publisher`, with a `where` clause written from the two type aliases.
- No page lists `Sendable` for `ImmediateScheduler`, its time type, or its stride, and Nashi
  declares none. The Swift 6 language mode then rejects a plain `static let shared` of that type,
  so the declaration carries `nonisolated(unsafe)`; this changes nothing a caller can see.
- No initializer of `ImmediateScheduler` or of its time type is declared: none has a page, and
  [Immediate] says that only the shared instance is to be used.

## Documented behavior

### Scheduler and SchedulerTimeIntervalConvertible

- A scheduler decides when and how a closure is executed. It can run a closure as soon as it can,
  or after a date in the future. [Scheduler]
- Each scheduler keeps time in whatever way suits it and expresses an instant as its
  `SchedulerTimeType`. Because the stride of that type is a `SchedulerTimeIntervalConvertible`, a
  length of time can always be given through the five conversions. [Scheduler]
- A scheduler may accept options that govern how it executes what it is given, for instance on
  which thread or queue. The options type is the scheduler's own to define; an operation that
  takes a scheduler normally takes its options as well. [Scheduler]
- `now` is what the scheduler regards as the present instant; `minimumTolerance` is the smallest
  tolerance it allows. [Scheduler]
- `schedule(options:_:)` performs the action at the next opportunity.
  `schedule(after:tolerance:options:_:)` performs it at some time after the date.
  `schedule(after:interval:tolerance:options:_:)` performs it at some time after the date and
  then at the given frequency, taking the tolerance into account where it can, and returns
  something that can be cancelled. [Scheduler]
- `schedule(_:)` is `schedule(options:_:)` without options. `schedule(after:_:)` and
  `schedule(after:interval:_:)` are the forms that use the scheduler's minimum tolerance;
  `schedule(after:tolerance:_:)` and `schedule(after:interval:tolerance:_:)` take the tolerance
  and no options. [Scheduler]
- The five conversions turn a count of seconds (as an `Int` or as a `Double`), milliseconds,
  microseconds, or nanoseconds into a value of the conforming type. [Interval]

How the five conveniences reach the three requirements (which requirement, with which
arguments) is not stated: see P1 to P8.

### ImmediateScheduler

- It is a scheduler for synchronous actions and can be used for immediate actions only. Asked to
  schedule after a date, it disregards the date and performs the action at once. [Immediate]
- An instance cannot be made by the caller; `shared` is the one to use. [Immediate]
- Its options are `Never`. [Immediate]
- `schedule(after:tolerance:options:_:)` and `schedule(after:interval:tolerance:options:_:)`
  disregard `date` and perform the action immediately. [Immediate]
- `distance(to:)` of its time type is always zero, as a stride. `advanced(by:)` disregards its
  argument and returns an empty time value; advancing has no meaning for this scheduler. [Time]
- The stride is the step in which this scheduler counts time; its `magnitude` is the value of the
  interval in seconds. `init(_:)` makes a stride from an interval given as an `Int`;
  `init(integerLiteral:)` from a whole number of seconds; `init(floatLiteral:)` from a
  floating-point number of seconds; `init(exactly:)` from a binary integer, and is `nil` when the
  source cannot be converted to an `Int`. The five conversions are described in the words of
  [Interval]. [Stride]

The pages say nothing of the value of `now` and of `minimumTolerance`, of how a `Double` or a
count of milliseconds becomes an `Int` of seconds, of the arithmetic and the comparison of
strides, of the encoded form, of how often the repeating form runs its action, or of what it
returns: see I1 to I9, T1 to T4, and S1 to S14.

### receive(on:options:) and Publishers.ReceiveOn

- The operator names the scheduler on which elements of the publisher are received: the returned
  publisher delivers elements to its downstream subscriber by means of that scheduler. `options`
  customizes that delivery. [receive], [ReceiveOn]
- Results and the completion are received on the scheduler. The operator changes the execution
  context of the messages that go downstream, where `subscribe(on:options:)` affects those that
  go upstream. [receive]
- It does not change the scheduler on which the subscriber's `receive(subscription:)` is called.
  [receive]
- It is the recommended way to move work in a subscriber onto a scheduler, in place of hopping to
  a queue inside the subscriber's closure; with the main run loop's scheduler it makes Combine
  call the subscriber on the main run loop. [receive], [Article]
- `upstream` is the publisher the elements come from, `scheduler` the scheduler used for
  delivery, `options` the options for it. `Output` and `Failure` are the upstream's. [ReceiveOn]

### subscribe(on:options:) and Publishers.SubscribeOn

- The operator names the scheduler on which subscribing, cancelling, and requesting are
  performed: the returned publisher performs its operations on the upstream on that scheduler.
  [subscribe]
- It changes the execution context of the messages that go upstream, where
  `receive(on:options:)` affects those that go downstream. In the example of the page, the
  upstream publisher receives its requests on the scheduler of `subscribe(on:)` while the
  subscriber still receives elements and the completion on the scheduler of a later
  `receive(on:)`. [subscribe]
- The upstream's `cancel()` is performed by means of the scheduler as well. [subscribe]
- `upstream`, `scheduler`, and `options` hold what the initializer was given. `Output` and
  `Failure` are the upstream's. [SubscribeOn] The pages of [SubscribeOn] describe the publisher
  as receiving elements from the upstream on the scheduler and the options as customizing the
  delivery of elements, which reads against [subscribe]; what is scheduled and what is not is
  asked under U3 to U8.

## Means of observation

No scheduler of Foundation is used. Everything below except the items on `ImmediateScheduler` is
observed with a scheduler written in the probe:

- Its time type is a structure of the probe that wraps an `Int` and is `Strideable`; the stride
  is a structure of the probe that wraps an `Int`, is `Comparable` and `SignedNumeric`, and
  conforms to `SchedulerTimeIntervalConvertible` with conversions the probe chooses (they are not
  under test). A standard-library type is not made to conform to a protocol of Combine.
- Its options type is a structure of the probe that holds an `Int`, so that the options one call
  was given can be told from those of another and from `nil`.
- It is a class. Each of its three required methods appends a record to a log (which method, the
  options or `nil`, the date, the interval, the tolerance) and stores the action without running
  it. The probe then runs stored actions one at a time, in the order it chooses, also out of the
  order of arrival, also not at all, also twice. The repeating form returns an object of the
  probe that records its `cancel()`.
- `now` and `minimumTolerance` return fixed values that are not zero and differ from each other
  (so that a tolerance taken from `minimumTolerance` can be told from zero and from any argument
  of the call), and count how often they are read.
- Everything runs on the thread of the probe. No time passes and no clock is read.

A variant that runs every action inside the call (as `ImmediateScheduler` is documented to do) is
used where an item says "a synchronous scheduler of the probe", so that the item does not depend
on `ImmediateScheduler`.

The upstream is a `PassthroughSubject`, or a publisher of the probe that keeps the subscriber it
was given, hands it a subscription of the probe that logs `request(_:)` and `cancel()`, and lets
the probe call the subscriber's three methods directly and record what `receive(_:)` returns. The
downstream is a subscriber of the probe that logs its three methods, keeps the subscription, and
requests only when the probe tells it to. Where more than one subscriber is attached, each has
its own log and is recorded under its own key (R65).

What a probe records of a step is: the log of the scheduler (how many calls, which method, which
options), how many stored actions there are, the log of the upstream subscription, and the log of
the downstream, each taken before and after the stored actions are run.

## Unspecified: confirm with a probe

An item that says "last step, alone" asks for a call that came near an end of the process in
another area; it is the last statement of a probe that observes nothing else after it (R64).

### K: what the compiler decides

- K1. Whether `ImmediateScheduler`, its time type, and its stride are `Sendable` on the Mac. A
  generic function of the probe that requires `Sendable`, called with `ImmediateScheduler.shared`,
  with `shared.now`, and with a stride, builds with Xcode or is rejected; the diagnostic decides
  and `api-docs` is corrected from it (R28).
- K2. Whether the five conveniences can be replaced through the protocol: a scheduler of the
  probe declares its own `schedule(_:)` that writes a line of its own to the log, and a generic
  function `<S: Scheduler>` of the probe calls `schedule { }` on it. The log shows the line of
  the probe's method (the member is a requirement) or a call of `schedule(options:_:)` (it is
  not).

### P: the five conveniences of Scheduler

Receiver: the scheduler of the probe. Each convenience is called once with arguments that differ
from `now`, from `minimumTolerance`, and from each other.

- P1. `schedule(_:)`: which of the three required methods is called, how often, and whether the
  options it receives are `nil`.
- P2. `schedule(after:_:)`: which required method; whether the date received is the date given;
  whether the tolerance received equals `minimumTolerance` (and not zero); options `nil`.
- P3. `schedule(after:tolerance:_:)`: which required method; date and tolerance received equal
  those given; options `nil`.
- P4. `schedule(after:interval:_:)`: which required method; date and interval as given;
  tolerance equal to `minimumTolerance`; options `nil`.
- P5. `schedule(after:interval:tolerance:_:)`: which required method; date, interval, and
  tolerance as given; options `nil`.
- P6. For P4 and P5: whether the `Cancellable` returned to the caller is the object the required
  method returned. The probe calls `cancel()` on the result and records whether its own object
  saw it, and how often.
- P7. For each convenience: whether the action is run by the convenience itself (it has run
  before the scheduler was told to run anything), and whether running the stored action once
  runs the caller's closure exactly once.
- P8. How often each convenience reads `now` and `minimumTolerance` (the two counters after one
  call of each).

### I: ImmediateScheduler

Receiver: `ImmediateScheduler.shared`. An "order log" is a list to which the probe appends before
the call, inside the action, and after the call returned.

- I1. `minimumTolerance.magnitude`: the number.
- I2. `schedule(options: nil) { }`: the order log shows the action before the return (synchronous)
  or after it; the action has run exactly once.
- I3. `schedule(after: shared.now, tolerance: 0, options: nil) { }` and the same with
  `after: shared.now.advanced(by: .seconds(1000))` and a tolerance of 1000 seconds: the order log
  and the count, as I2. The pages say the date is disregarded; the item confirms it for a date
  that is not `now`.
- I4. `schedule(after:interval:tolerance:options:_:)` with an interval of 1 second: how often the
  action has run when the call returns (once, or more), and the order log.
- I5. The result of I4: whether it `is AnyCancellable`; whether `cancel()` on it, once and twice,
  returns without running the action again. The name of its type is not recorded.
- I6. The five conveniences of `Scheduler` called on `shared` (`schedule { }`,
  `schedule(after:_:)`, `schedule(after:tolerance:_:)`, `schedule(after:interval:_:)`,
  `schedule(after:interval:tolerance:_:)`): the order log and the count of each.
- I7. An action that schedules a second action on `shared` from inside itself: the order of
  "outer begins", "inner", "outer ends" (the inner action runs inside the outer one, or after
  it).
- I8. Two values of `shared` copied into variables behave alike: an action scheduled on a copy
  runs as in I2.
- I9. A stride whose magnitude is negative as the tolerance and as the interval of I3 and I4: the
  action still runs once and the call returns. Last step, alone.

### T: ImmediateScheduler.SchedulerTimeType

Values come from `shared.now` and from `advanced(by:)` only.

- T1. `now.distance(to: now).magnitude`, and the same for `now.distance(to: now.advanced(by:
  .seconds(10)))` and for the two swapped: the numbers (documented as zero).
- T2. `now == now`, `now == now.advanced(by: .seconds(10))`, and `!=` of the same pairs: the four
  booleans.
- T3. `now < now.advanced(by: .seconds(10))`, the same swapped, and `<=`, `>`, `>=` of the pair:
  the booleans.
- T4. `now.advanced(by: .seconds(10)).advanced(by: .seconds(-10)) == now`, and two values of
  `now` read one after the other compared with `==`: the booleans.

### S: ImmediateScheduler.SchedulerTimeType.Stride

- S1. `init(_:)`: `magnitude` for 5, 0, -3, `Int.max`, `Int.min` (the value as given, its
  absolute value, or zero).
- S2. `init(integerLiteral:)` and a stride written as an integer literal (`let s: Stride = 7`,
  `= -7`): `magnitude`.
- S3. `init(floatLiteral:)` and a stride written as a floating-point literal, for 2.0, 2.25, 2.5,
  2.75, 3.5, 0.5, -0.5, -2.5, -2.75: `magnitude`. The nine values tell truncation toward zero,
  rounding down, rounding half away from zero, and rounding half to even apart.
- S4. `init(floatLiteral:)` for a value an `Int` cannot hold (`1e30`, `-1e30`, infinity, NaN):
  whether the call returns, and `magnitude` if it does. Last step, alone, one value per probe.
- S5. `init(exactly:)` for `Int8(-5)`, `UInt8(200)`, `UInt64(Int.max)`, `Int64.min`: non-`nil`
  and `magnitude`. For `UInt64(Int.max) + 1` and `UInt64.max`: `nil` or not (documented as `nil`).
- S6. `seconds(_:)` with an `Int`: `magnitude` for 3, 0, -3. With a `Double`: `magnitude` for the
  nine values of S3 (the same rule as `init(floatLiteral:)`, or another).
- S7. `milliseconds(_:)`: `magnitude` for 0, 1, 499, 500, 999, 1000, 1500, 2500, -1, -999, -1000,
  -1500. `microseconds(_:)` for 0, 999_999, 1_000_000, 1_500_000, 2_500_000, -1_500_000.
  `nanoseconds(_:)` for 0, 999_999_999, 1_000_000_000, 1_500_000_000, 2_500_000_000,
  -1_500_000_000. The values tell apart: the count kept as it is, always zero, division that
  truncates, that rounds down, and that rounds to nearest.
- S8. The conversions with `Int.max` and `Int.min`: whether the call returns, and `magnitude`.
  Last step, alone.
- S9. `magnitude` assigned on a `var` (from 1 to 9, then to -9): the value read back, and whether
  the stride then equals `Stride(9)` and `Stride(-9)`.
- S10. `==` and `!=` for the pairs (`Stride(3)`, `Stride(3)`), (`Stride(3)`, `Stride(4)`),
  (`Stride(0)`, `Stride.seconds(0)`), (`Stride(2)`, `Stride.milliseconds(2000)`): the booleans.
- S11. `<`, `<=`, `>`, `>=` for the pairs (3, 4), (4, 3), (3, 3), (-1, 0), (`Int.min`,
  `Int.max`): the booleans.
- S12. `+`, `-`, `*` and `+=`, `-=`, `*=` for (3, 4), (-3, 4), (0, 4): `magnitude` of each
  result. `Stride.zero.magnitude`. `(-Stride(3)).magnitude` and `negate()` on a `var`.
- S13. Arithmetic that an `Int` cannot hold (`Stride(Int.max) + Stride(1)`,
  `Stride(Int.min) - Stride(1)`, `Stride(Int.max) * Stride(2)`, `-Stride(Int.min)`): whether the
  call returns, and `magnitude`. Last step, alone, one expression per probe.
- S14. The encoded form. `JSONEncoder` with sorted keys applied to `Stride(5)` and to
  `[Stride(5), Stride(-2)]`: the text (a bare number, or an object, and with which key).
  `JSONDecoder` applied to that same text: `magnitude` of the result. `JSONDecoder` applied to
  the text `5`, to `{"magnitude":5}`, to `5.5`, and to `"5"`: for each, whether it decodes (a
  boolean) and `magnitude` if it does; no text of an error is recorded.

### R: receive(on:options:)

Publisher under test: `upstream.receive(on: scheduler, options: Options(7))` unless the item says
otherwise, with the scheduler, the upstream, and the downstream of "Means of observation".

- R1. The properties: `scheduler` is the object given (`===`), `options` holds 7 when given
  through the operator and through the initializer, and is `nil` when the operator is called
  without `options`.
- R2. Subscribing: after `subscribe(downstream)` and before any stored action is run, whether the
  upstream has received a subscriber (subscribing is synchronous) and how many calls the
  scheduler's log has (none, or one).
- R3. The subscription: when the upstream hands over its subscription, whether the downstream has
  received `receive(subscription:)` before any stored action is run, and whether the scheduler's
  log grew (the page says the scheduler is not used for it).
- R4. One element, after the downstream requested 1: which method of the scheduler is called and
  how often; the options it received (7, or `nil` in the form without options); that the
  downstream has not received the element before the action is run and has received it after.
- R5. The demand the upstream is given back: what `receive(_:)` of the subscriber the upstream
  holds returns for that element (recorded as the description of the `Subscribers.Demand`), while
  the action is still stored.
- R6. The downstream returns `.max(2)` from its `receive(_:)` when the action is run: whether the
  upstream subscription then receives `request(.max(2))`, another amount, or nothing, and whether
  the scheduler's log grew.
- R7. Three elements sent before any action is run, with a request for 3: how many stored actions
  there are (three, or one). The actions are then run in order: the downstream's log.
- R8. As R7, with the actions run in the reverse order (and, if there is one action only, with it
  run once): whether the downstream receives 3, 2, 1 (each action carries its element) or
  1, 2, 3 (the actions drain a queue).
- R9. `.finished`, and in another probe `.failure(e)`, from the upstream with no element pending:
  whether the scheduler is called (which method, which options), that the downstream has not
  received the completion before the action is run, and what it receives after.
- R10. An element and then `.finished` before any action is run; the action of the completion is
  run first, then that of the element: the downstream's log (completion alone; completion and
  then the element; the element and then the completion).
- R11. As R10 with `.failure(e)` in place of `.finished`.
- R12. `request(_:)` of the downstream: `request(.max(2))`, then `request(.unlimited)`: what the
  upstream subscription has received before any stored action is run, and the scheduler's log
  (the request goes upstream synchronously and unchanged, or by means of the scheduler).
- R13. `cancel()` of the downstream: whether the upstream subscription has received `cancel()`
  before any stored action is run, and the scheduler's log. A second `cancel()`: the logs again.
- R14. An element sent, its action still stored, the downstream cancels, the action is then run:
  whether the downstream receives the element.
- R15. `.finished` sent, its action still stored, the downstream cancels, the action is then run:
  whether the downstream receives the completion.
- R16. More elements than requested: the downstream requests 1 and the upstream of the probe
  sends 3: how many calls the scheduler receives and what the downstream receives when all
  actions are run.
- R17. An element with no request at all (the downstream has its subscription and never called
  `request`): the scheduler's log and, when the action is run, the downstream's log. Last step,
  alone.
- R18. After the completion was delivered: a further element, and a second completion, sent by
  the upstream of the probe: whether the scheduler is called for either and what the downstream
  receives when the actions are run.
- R19. After the downstream cancelled: an element, and a completion, sent by the upstream of the
  probe: the scheduler's log and the downstream's.
- R20. An element sent by the upstream of the probe before it handed over a subscription: the
  scheduler's log and the downstream's. Last step, alone.
- R21. A stored action of an element run twice: whether the downstream receives the element
  once or twice. Last step, alone.
- R22. Actions never run: the downstream has received its subscription and nothing else; the
  probe ends without running them.
- R23. Reentrancy: the downstream, inside `receive(_:)` (so inside a stored action), makes the
  subject send a further element: whether the scheduler is called again from inside the action,
  and the order of the downstream's log once every action has been run.
- R24. The downstream cancels inside `receive(_:)` while two more actions are stored; those are
  then run: the downstream's log.
- R25. Two subscribers on one `ReceiveOn` over a `PassthroughSubject`, one element: the number of
  scheduler calls in all, and, under its own key, what each subscriber received once all actions
  have been run.
- R26. With a synchronous scheduler of the probe, and in another probe with
  `ImmediateScheduler.shared` (options left out): `[1, 2, 3].publisher.receive(on:)` collected by
  `sink`: the values and the completion; and for a `PassthroughSubject`, an order log around
  `send(1)` showing that the element arrived before `send` returned.
- R27. `Fail(error: e).receive(on:)` and `Empty().receive(on:)` with the scheduler of the probe:
  the scheduler's log after subscribing, and the downstream's before and after the actions.
- R28. How often `now` and `minimumTolerance` of the scheduler are read through R4 and R9 (the
  two counters).
- R29. `String(describing:)` of the subscription the downstream receives and of the subscriber
  the upstream is given, and `playgroundDescription` of each cast to `String` where it is one.
  Whether either is the downstream or the upstream's subscription itself is recorded as a boolean
  from `combineIdentifier`.
- R30. `request(.none)` of the downstream. Last step, alone.

### U: subscribe(on:options:)

Publisher under test: `upstream.subscribe(on: scheduler, options: Options(7))` unless the item
says otherwise.

- U1. The properties, as R1.
- U2. Subscribing: after `subscribe(downstream)` and before any stored action is run, whether the
  upstream has received a subscriber; which method of the scheduler was called, how often, and
  with which options (7, or `nil` in the form without options). After the action is run: whether
  the upstream has a subscriber.
- U3. Whether the downstream has received `receive(subscription:)` before the action of U2 is
  run (the operator hands out a subscription of its own early) or only after the upstream handed
  over its subscription; and whether that hand-over calls the scheduler again.
- U4. `request(.max(2))` of the downstream: whether the upstream subscription has received it
  before any stored action is run; which method of the scheduler was called and with which
  options; what the upstream subscription receives when the action is run (the amount).
- U5. `request(.max(1))` and then `request(.max(2))` before any action is run: how many actions
  are stored (two, or one); what the upstream subscription receives when they are run in order
  (two requests, or one of the sum), and in another probe when they are run in reverse order.
- U6. `cancel()` of the downstream: whether the upstream subscription has received it before any
  stored action is run; the scheduler's log; what the upstream subscription receives when the
  action is run. A second `cancel()`: whether the scheduler is called again.
- U7. Elements and the completion: with a request for 3 already carried out, the upstream sends
  3 elements and `.finished` (and in another probe `.failure(e)`): whether the scheduler's log
  grows (the page says downstream messages are not affected) and that the downstream has
  received everything without any action being run.
- U8. The demand the upstream is given back: the downstream returns `.max(2)` from `receive(_:)`:
  what `receive(_:)` of the subscriber the upstream holds returns, and whether the scheduler is
  called for it.
- U9. `cancel()` called, its action still stored, the upstream sends an element and then
  `.finished`: what the downstream receives (nothing, since it cancelled; or both, since the
  upstream has not been told). The action is then run: the upstream subscription's log.
- U10. `request(.max(1))` and `cancel()` both stored; the cancel's action is run first, then the
  request's: whether the upstream subscription receives the request after the cancel.
- U11. `request(.max(1))` stored, the upstream sends `.finished`, the action is then run: whether
  the upstream subscription receives the request.
- U12. If U3 shows a subscription before the action of U2 has run: `request(.max(1))` and
  `cancel()` on it at that time, the scheduler's log, and what the upstream receives once every
  action has been run in order (is it subscribed to at all, and what does its subscription
  receive). If U3 shows none, this item has no inputs and is "Not probed".
- U13. The action of subscribing never run: the upstream has no subscriber, the downstream's log,
  and the probe ends.
- U14. The action of subscribing run twice. Last step, alone: how many subscribers the upstream
  has received.
- U15. An explicit `subscription.request(.max(1))` made by the downstream inside its
  `receive(_:)`: whether the scheduler is called from there and what the upstream subscription
  receives before and after that action is run.
- U16. Two subscribers on one `SubscribeOn`: the number of scheduler calls after both subscribed,
  and, under its own key, what each received after the actions were run and one element was sent.
- U17. With a synchronous scheduler of the probe, and in another probe with
  `ImmediateScheduler.shared` (options left out): `[1, 2, 3].publisher.subscribe(on:)` collected
  by `sink`: the values and the completion; `Just(1)`, `Empty()`, and `Fail(error: e)` likewise.
- U18. How often `now` and `minimumTolerance` are read through U2, U4, and U6.
- U19. The descriptions, as R29.
- U20. `request(.none)` of the downstream, and running its action if one is stored. Last step,
  alone.
- U21. Both operators with two schedulers of the probe, `upstream.subscribe(on: a).receive(on:
  b)`: the number of calls each scheduler has received after each of these steps, every stored
  action being run before the next step: subscribing, `request(.max(1))`, one element,
  `.finished`; and in another probe subscribing, `request(.max(1))`, `cancel()`.
- U22. The same two operators in the other order, `upstream.receive(on: b).subscribe(on: a)`,
  with the same steps.

## Probes per item

Written by the probe author from the items above (PROMPT.md §4.4); no statement of a
behavior above was changed. Probe names are relative to `conformance/probes/Combine/Schedulers/`.
Each Unspecified item names the public probes whose goldens are to settle it (R59 of
`.claude/agents/nashi-probe-author.md`); "and a holdout probe" marks an item one of whose named
public probes has a sibling in the holdout, as the holdout files name it. Holdout probes are counted
but never named here (PROMPT.md §7.4). The items asked "last step, alone" are the last calls of
their probes, after a record `before`, and each probe makes one such call.

- K1: answered by the build of the oracle, not by a golden. Three compile probes passed
  `ImmediateScheduler.shared`, `ImmediateScheduler.shared.now`, and
  `ImmediateScheduler.SchedulerTimeType.Stride(1)` to a generic function of the probe that requires
  `Sendable`; Xcode rejected each of the three with a diagnostic that the structure does not
  conform to `Sendable` (oracle run of 2026-11-28). None of the three types is `Sendable` on the
  Mac, which agrees with `api-docs` and with Nashi's declarations (R28). A probe that does not
  build records nothing and stops the build of every other probe, so the three were removed; a
  conditional cast to `Sendable` cannot be written, so no probe that builds can record the answer.
- K2: `sched_convenience_through_generic`.
- P1: `sched_schedule_plain`, `sched_schedule_plain_twice`.
- P2: `sched_schedule_after`, `sched_schedule_after_now`, and a holdout probe.
- P3: `sched_schedule_after_tolerance`, `sched_schedule_after_tolerance_zero`.
- P4: `sched_schedule_after_interval`, `sched_schedule_after_interval_zero`.
- P5: `sched_schedule_after_interval_tolerance`, `sched_schedule_after_interval_tolerance_negative`,
  and a holdout probe.
- P6: `sched_schedule_after_interval_cancel`, `sched_schedule_after_interval_tolerance_cancel`, and
  a holdout probe.
- P7: `sched_schedule_plain`, `sched_schedule_plain_twice`, `sched_schedule_after`,
  `sched_schedule_after_tolerance`, `sched_schedule_after_interval`,
  `sched_schedule_after_interval_tolerance`, and a holdout probe.
- P8: `sched_convenience_reads`, and a holdout probe.
- I1: `immediate_minimum_tolerance`, `immediate_minimum_tolerance_twice`,
  `immediate_minimum_tolerance_compare`, and a holdout probe.
- I2: `immediate_schedule_options`.
- I3: `immediate_schedule_after_now`, `immediate_schedule_after_future`, and a holdout probe.
- I4: `immediate_schedule_repeating`, `immediate_repeating_discarded`, and a holdout probe.
- I5: `immediate_repeating_result`.
- I6: `immediate_convenience_schedule`, `immediate_convenience_after`,
  `immediate_convenience_after_tolerance`, `immediate_convenience_after_interval`,
  `immediate_convenience_after_interval_tolerance`, and a holdout probe.
- I7: `immediate_nested`, `immediate_nested_after`, and a holdout probe.
- I8: `immediate_copies`.
- I9: `immediate_negative_tolerance`, `immediate_negative_interval`.
- T1: `time_distance_same`, `time_distance_advanced`, `time_distance_negative`, and a holdout probe.
- T2: `time_equal`.
- T3: `time_compare`, and a holdout probe.
- T4: `time_advance_back`, `time_now_twice`.
- S1: `stride_init_int`, `stride_init_int_max`, `stride_init_int_min`, and a holdout probe.
- S2: `stride_integer_literal`, and a holdout probe.
- S3: `stride_float_literal`, and a holdout probe.
- S4: `stride_float_literal_largest_below_2_63`, `stride_float_literal_minus_2_63`,
  `stride_float_literal_fraction_near_limits`. The four values the item names ended the process
  ("Ended the process"); these probes give the nearest values an `Int` holds.
- S5: `stride_init_exactly`, `stride_init_exactly_int64_min`, `stride_init_exactly_too_large`,
  `stride_init_exactly_generic`, and a holdout probe.
- S6: `stride_seconds_int`, `stride_seconds_double`, and a holdout probe.
- S7: `stride_milliseconds`, `stride_microseconds`, `stride_nanoseconds`, and a holdout probe.
- S8: `stride_seconds_int_max`, `stride_seconds_int_min`, `stride_milliseconds_int_max`,
  `stride_milliseconds_int_min`, `stride_microseconds_int_max`, `stride_microseconds_int_min`,
  `stride_nanoseconds_int_max`, `stride_nanoseconds_int_min`.
- S9: `stride_magnitude_assign`, and a holdout probe.
- S10: `stride_equal`, and a holdout probe.
- S11: `stride_compare`, and a holdout probe.
- S12: `stride_add_subtract`, `stride_multiply`, `stride_compound`, `stride_zero_negate`, and a
  holdout probe.
- S13: `stride_overflow_add_bound`, `stride_overflow_subtract_bound`,
  `stride_overflow_multiply_bound`, `stride_overflow_negate_bound`. The four expressions the item
  names ended the process ("Ended the process"); these probes give operands whose exact result an
  `Int` holds, at and next to its two ends.
- S14: `stride_encode`, `stride_decode_roundtrip`, `stride_decode_texts`, and a holdout probe.
- R1: `receive_on_properties_operator`, `receive_on_properties_init`,
  `receive_on_properties_no_options`, and a holdout probe.
- R2: `receive_on_subscribe_sync`.
- R3: `receive_on_subscription_not_scheduled`, and a holdout probe.
- R4: `receive_on_value_scheduled`, `receive_on_value_scheduled_no_options`, and a holdout probe.
- R5: `receive_on_returned_demand`, and a holdout probe.
- R6: `receive_on_downstream_demand_returned`.
- R7: `receive_on_three_values_in_order`, and a holdout probe.
- R8: `receive_on_three_values_reverse`, and a holdout probe.
- R9: `receive_on_finished`, `receive_on_failure`, and a holdout probe.
- R10: `receive_on_value_then_finished_reversed`, and a holdout probe.
- R11: `receive_on_value_then_failure_reversed`.
- R12: `receive_on_request`, and a holdout probe.
- R13: `receive_on_cancel`.
- R14: `receive_on_cancel_pending_value`, and a holdout probe.
- R15: `receive_on_cancel_pending_finished`.
- R16: `receive_on_more_than_requested`, and a holdout probe.
- R17: `receive_on_value_without_request`.
- R18: `receive_on_after_completion`, and a holdout probe.
- R19: `receive_on_after_cancel`.
- R20: `receive_on_value_before_subscription`.
- R21: `receive_on_action_twice`.
- R22: `receive_on_actions_never_run`.
- R23: `receive_on_reentrant_send`, and a holdout probe.
- R24: `receive_on_cancel_inside_receive`, and a holdout probe.
- R25: `receive_on_two_subscribers`, and a holdout probe.
- R26: `receive_on_sync_scheduler_sequence`, `receive_on_immediate_sequence`,
  `receive_on_sync_scheduler_subject`, `receive_on_immediate_subject`, and a holdout probe.
- R27: `receive_on_fail`, `receive_on_empty`.
- R28: `receive_on_now_reads`.
- R29: `receive_on_descriptions`.
- R30: `receive_on_request_none`.
- U1: `subscribe_on_properties_operator`, `subscribe_on_properties_init`,
  `subscribe_on_properties_no_options`, and a holdout probe.
- U2: `subscribe_on_subscribe_scheduled`, `subscribe_on_subscribe_scheduled_no_options`, and a
  holdout probe.
- U3: `subscribe_on_subscription_handover`, and a holdout probe.
- U4: `subscribe_on_request`, and a holdout probe.
- U5: `subscribe_on_two_requests`, `subscribe_on_two_requests_reverse`, and a holdout probe.
- U6: `subscribe_on_cancel`, and a holdout probe.
- U7: `subscribe_on_values_not_scheduled`, `subscribe_on_failure_not_scheduled`, and a holdout
  probe.
- U8: `subscribe_on_returned_demand`, and a holdout probe.
- U9: `subscribe_on_cancel_pending_values`, and a holdout probe.
- U10: `subscribe_on_cancel_before_request`.
- U11: `subscribe_on_request_after_finished`, and a holdout probe.
- U12: `subscribe_on_early_subscription`. The probe makes the request and the cancel only on a
  subscription the downstream holds, and records whether it holds one, so that it answers both
  outcomes of U3.
- U13: `subscribe_on_never_run`.
- U14: `subscribe_on_subscribe_action_twice`.
- U15: `subscribe_on_request_inside_receive`, and a holdout probe.
- U16: `subscribe_on_two_subscribers`, and a holdout probe.
- U17: `subscribe_on_sync_sequence`, `subscribe_on_immediate_sequence`,
  `subscribe_on_sync_just_empty_fail`, `subscribe_on_immediate_just_empty_fail`, and a holdout
  probe.
- U18: `subscribe_on_now_reads`.
- U19: `subscribe_on_descriptions`.
- U20: `subscribe_on_request_none`.
- U21: `subscribe_receive_chain_complete`, `subscribe_receive_chain_cancel`, and a holdout probe.
- U22: `receive_subscribe_chain_complete`, `receive_subscribe_chain_cancel`, and a holdout probe.

## Probes of the documented statements and of each symbol

- [Immediate]: a date is disregarded and the action runs at once: `immediate_schedule_after_future`,
  `immediate_generic`, `immediate_convenience_after`, `immediate_schedule_after_now`, and a holdout
  probe.
- [Immediate]: the scheduler is synchronous: `immediate_schedule_options`,
  `immediate_any_scheduler`, `immediate_receive_on_order`, `receive_on_immediate_subject`.
- [Time]: `distance(to:)` is zero: `time_distance_same`, `time_distance_advanced`,
  `time_distance_negative`, and a holdout probe.
- [Time]: `advanced(by:)` disregards its argument: `time_advance_back`,
  `time_advanced_ignores_argument`, `time_equal`.
- [Stride]: `init(exactly:)` is nil where an `Int` cannot hold the source:
  `stride_init_exactly_too_large`, `stride_init_exactly`, `stride_init_exactly_generic`, and a
  holdout probe.
- [Stride]: `magnitude` is the interval in seconds; `init(_:)` and the literals: `stride_init_int`,
  `stride_integer_literal`, `stride_float_literal`, and a holdout probe.
- [receive]: elements and the completion are delivered by means of the scheduler:
  `receive_on_value_scheduled`, `receive_on_finished`, `receive_on_failure`, and a holdout probe.
- [receive]: `receive(subscription:)` is not moved onto the scheduler:
  `receive_on_subscription_not_scheduled`, `receive_on_subscribe_sync`, and a holdout probe.
- [subscribe]: subscribing, requesting, and cancelling are performed on the scheduler:
  `subscribe_on_subscribe_scheduled`, `subscribe_on_request`, `subscribe_on_cancel`, and a holdout
  probe.
- [subscribe]: the operator changes the context of the messages that go upstream, not of those that
  go downstream: `subscribe_on_values_not_scheduled`, `subscribe_on_failure_not_scheduled`,
  `subscribe_on_returned_demand`, and a holdout probe.
- [subscribe]: with a later `receive(on:)` the subscriber gets elements on that scheduler:
  `subscribe_receive_chain_complete`, `subscribe_receive_chain_cancel`, and a holdout probe.
- `Scheduler`: `sched_convenience_through_generic`, `immediate_generic`, `immediate_any_scheduler`,
  `time_generic_scheduler`.
- `Scheduler.SchedulerTimeType`: `sched_schedule_after`, `immediate_generic`,
  `time_generic_scheduler`, `stride_conversions_through_scheduler`, and a holdout probe.
- `Scheduler.SchedulerOptions`: `sched_schedule_plain`, `receive_on_value_scheduled`,
  `subscribe_on_subscribe_scheduled`, and a holdout probe.
- `Scheduler.now`: `sched_schedule_after_now`, `sched_convenience_reads`, `time_generic_scheduler`,
  `receive_on_now_reads`, `subscribe_on_now_reads`, and a holdout probe.
- `Scheduler.minimumTolerance`: `sched_schedule_after`, `sched_schedule_after_interval`,
  `sched_convenience_reads`, `time_generic_scheduler`, `receive_on_now_reads`,
  `subscribe_on_now_reads`, and a holdout probe.
- `Scheduler.schedule(options:_:)`: `sched_schedule_plain`, `receive_on_value_scheduled`,
  `subscribe_on_subscribe_scheduled`, `subscribe_on_request`, and a holdout probe.
- `Scheduler.schedule(after:tolerance:options:_:)`: `sched_schedule_after`,
  `sched_schedule_after_now`, `sched_schedule_after_tolerance`,
  `sched_schedule_after_tolerance_zero`, and a holdout probe.
- `Scheduler.schedule(after:interval:tolerance:options:_:)`: `sched_schedule_after_interval`,
  `sched_schedule_after_interval_tolerance`, `sched_schedule_after_interval_cancel`, and a holdout
  probe.
- `Scheduler.schedule(_:)`: `sched_schedule_plain`, `sched_schedule_plain_twice`,
  `sched_convenience_reads`, `sched_convenience_through_generic`, `immediate_convenience_schedule`,
  `immediate_any_scheduler`, and a holdout probe.
- `Scheduler.schedule(after:_:)`: `sched_schedule_after`, `sched_schedule_after_now`,
  `sched_convenience_reads`, `sched_convenience_through_generic`, `immediate_convenience_after`, and
  a holdout probe.
- `Scheduler.schedule(after:tolerance:_:)`: `sched_schedule_after_tolerance`,
  `sched_schedule_after_tolerance_zero`, `sched_convenience_reads`,
  `immediate_convenience_after_tolerance`, `immediate_generic`, and a holdout probe.
- `Scheduler.schedule(after:interval:_:)`: `sched_schedule_after_interval`,
  `sched_schedule_after_interval_zero`, `sched_schedule_after_interval_cancel`,
  `sched_convenience_reads`, `immediate_convenience_after_interval`, and a holdout probe.
- `Scheduler.schedule(after:interval:tolerance:_:)`: `sched_schedule_after_interval_tolerance`,
  `sched_schedule_after_interval_tolerance_negative`,
  `sched_schedule_after_interval_tolerance_cancel`, `sched_convenience_reads`,
  `immediate_convenience_after_interval_tolerance`, and a holdout probe.
- `SchedulerTimeIntervalConvertible`: `stride_conversions_generic`,
  `stride_conversions_generic_zero`, `stride_conversions_through_scheduler`, and a holdout probe.
- `SchedulerTimeIntervalConvertible.seconds(_:)` (both forms): `immediate_generic`,
  `stride_conversions_generic`, `stride_conversions_generic_zero`,
  `stride_conversions_through_scheduler`, and a holdout probe.
- `SchedulerTimeIntervalConvertible.milliseconds(_:)`: `immediate_generic`,
  `stride_conversions_generic`, `stride_conversions_generic_zero`,
  `stride_conversions_through_scheduler`, and a holdout probe.
- `SchedulerTimeIntervalConvertible.microseconds(_:)`: `stride_conversions_generic`,
  `stride_conversions_generic_zero`, `stride_conversions_through_scheduler`, and a holdout probe.
- `SchedulerTimeIntervalConvertible.nanoseconds(_:)`: `stride_conversions_generic`,
  `stride_conversions_generic_zero`, `stride_conversions_through_scheduler`, and a holdout probe.
- `ImmediateScheduler`: `immediate_schedule_options`, `immediate_copies`, `immediate_generic`.
- `ImmediateScheduler:Scheduler`: `immediate_generic`, `immediate_any_scheduler`,
  `time_generic_scheduler`, `stride_conversions_through_scheduler`.
- `TimeType`: `time_distance_same`, `time_equal`, `time_sorted`.
- `TimeType:Strideable`: `time_compare`, `time_sorted`, `time_generic_strideable`, and a holdout
  probe.
- `TimeType:Comparable`: `time_compare`, `time_advanced_ignores_argument`, `time_sorted`, and a
  holdout probe.
- `TimeType:Equatable`: `time_equal`, `time_advance_back`, `time_now_twice`,
  `time_advanced_ignores_argument`.
- `TimeType.distance(to:)`: `time_distance_same`, `time_distance_advanced`,
  `time_distance_negative`, `time_generic_strideable`, and a holdout probe.
- `TimeType.advanced(by:)`: `immediate_schedule_after_future`, `time_distance_advanced`,
  `time_distance_negative`, `time_equal`, `time_compare`, `time_advance_back`,
  `time_advanced_ignores_argument`, and a holdout probe.
- `Stride`: `stride_init_int`, `stride_equal`, `stride_sorted`, and a holdout probe.
- `Stride:ExpressibleByFloatLiteral`: `stride_float_literal`, `stride_literal_types_use`,
  `stride_in_scheduler_calls`, and a holdout probe.
- `Stride:ExpressibleByIntegerLiteral`: `immediate_schedule_after_now`, `stride_integer_literal`,
  `stride_literal_types_use`, `stride_in_scheduler_calls`, and a holdout probe.
- `Stride:Comparable`: `immediate_minimum_tolerance_compare`, `stride_compare`, `stride_sorted`, and
  a holdout probe.
- `Stride:Equatable`: `stride_magnitude_assign`, `stride_equal`, `stride_zero_negate`, and a holdout
  probe.
- `Stride:AdditiveArithmetic`: `stride_add_subtract`, `stride_compound`, `stride_zero_negate`,
  `stride_sum_generic`, `stride_compound_boundary`, `stride_difference_generic`, and a holdout
  probe.
- `Stride:Numeric`: `stride_init_exactly_generic`, `stride_multiply`, `stride_compound`,
  `stride_numeric_generic`, `stride_difference_generic`.
- `Stride:SignedNumeric`: `stride_zero_negate`, `stride_overflow_negate_bound`, `stride_numeric_generic`,
  and a holdout probe.
- `Stride:Decodable`: `stride_decode_roundtrip`, `stride_decode_texts`,
  `stride_codable_in_structure`, and a holdout probe.
- `Stride:Encodable`: `stride_encode`, `stride_decode_roundtrip`, `stride_codable_in_structure`, and
  a holdout probe.
- `Stride:SchedulerTimeIntervalConvertible`: `stride_seconds_int`, `stride_conversions_generic`,
  `stride_conversions_generic_zero`, `stride_conversions_through_scheduler`, and a holdout probe.
- `Stride.FloatLiteralType`: `stride_typealiases`, `stride_literal_types_use`,
  `stride_in_scheduler_calls`.
- `Stride.IntegerLiteralType`: `stride_typealiases`, `stride_literal_types_use`,
  `stride_in_scheduler_calls`.
- `Stride.Magnitude`: `stride_magnitude_assign`, `stride_typealiases`, `stride_magnitude_type_use`,
  and a holdout probe.
- `Stride.magnitude`: `immediate_minimum_tolerance`, `stride_init_int`, `stride_init_int_max`,
  `stride_init_int_min`, `stride_magnitude_assign`, `stride_magnitude_type_use`, and a holdout
  probe.
- `Stride.init(_:)`: `stride_init_int`, `stride_init_int_max`, `stride_init_int_min`, and a holdout
  probe.
- `Stride.init(integerLiteral:)`: `stride_integer_literal`, `stride_literal_types_use`,
  `stride_in_scheduler_calls`, and a holdout probe.
- `Stride.init(floatLiteral:)`: `stride_float_literal`, `stride_float_literal_largest_below_2_63`,
  `stride_float_literal_minus_2_63`, `stride_float_literal_fraction_near_limits`,
  `stride_literal_types_use`, `stride_in_scheduler_calls`, and a holdout probe.
- `Stride.init(exactly:)`: `stride_init_exactly`, `stride_init_exactly_int64_min`,
  `stride_init_exactly_too_large`, `stride_init_exactly_generic`, and a holdout probe.
- `Stride.seconds(_:)` (both forms): `stride_seconds_int`, `stride_seconds_double`,
  `stride_seconds_int_max`, `stride_seconds_int_min`, and a holdout probe.
- `Stride.milliseconds(_:)`: `stride_milliseconds`, `stride_milliseconds_int_max`,
  `stride_milliseconds_int_min`, and a holdout probe.
- `Stride.microseconds(_:)`: `stride_microseconds`, `stride_microseconds_int_max`,
  `stride_microseconds_int_min`.
- `Stride.nanoseconds(_:)`: `stride_nanoseconds`, `stride_nanoseconds_int_max`,
  `stride_nanoseconds_int_min`, and a holdout probe.
- `Stride.==(_:_:)`: `immediate_minimum_tolerance_compare`, `stride_magnitude_assign`,
  `stride_equal`, and a holdout probe.
- `Stride.<(_:_:)`: `immediate_minimum_tolerance_compare`, `stride_compare`, `stride_sorted`, and a
  holdout probe.
- `Stride.+(_:_:)`: `stride_add_subtract`, `stride_overflow_add_bound`, `stride_sum_generic`, and a
  holdout probe.
- `Stride.-(_:_:)`: `stride_add_subtract`, `stride_overflow_subtract_bound`,
  `stride_compound_boundary`, `stride_difference_generic`, and a holdout probe.
- `Stride.*(_:_:)`: `stride_multiply`, `stride_overflow_multiply_bound`, `stride_numeric_generic`.
- `Stride.*=(_:_:)`: `stride_compound`, `stride_compound_boundary`, `stride_difference_generic`, and
  a holdout probe.
- `Stride.init(from:)`: `stride_decode_roundtrip`, `stride_decode_texts`,
  `stride_codable_in_structure`, and a holdout probe.
- `Stride.encode(to:)`: `stride_encode`, `stride_decode_roundtrip`, `stride_codable_in_structure`,
  and a holdout probe.
- `ImmediateScheduler.SchedulerOptions`: `immediate_schedule_options`,
  `immediate_schedule_after_now`, `immediate_schedule_repeating`, and a holdout probe.
- `ImmediateScheduler.shared`: `immediate_schedule_options`, `immediate_copies`,
  `immediate_generic`, `immediate_receive_on_order`, `receive_on_immediate_sequence`,
  `receive_on_immediate_subject`, `subscribe_on_immediate_sequence`,
  `subscribe_on_immediate_just_empty_fail`.
- `ImmediateScheduler.now`: `immediate_schedule_after_now`, `time_distance_same`, `time_now_twice`,
  `time_generic_scheduler`.
- `ImmediateScheduler.minimumTolerance`: `immediate_minimum_tolerance`,
  `immediate_minimum_tolerance_twice`, `immediate_minimum_tolerance_compare`, and a holdout probe.
- `ImmediateScheduler.schedule(options:_:)`: `immediate_schedule_options`,
  `immediate_convenience_schedule`, `immediate_nested`, `immediate_copies`.
- `ImmediateScheduler.schedule(after:tolerance:options:_:)`: `immediate_schedule_after_now`,
  `immediate_schedule_after_future`, `immediate_convenience_after`,
  `immediate_convenience_after_tolerance`, `immediate_nested_after`, `immediate_negative_tolerance`,
  `stride_in_scheduler_calls`, and a holdout probe.
- `ImmediateScheduler.schedule(after:interval:tolerance:options:_:)`:
  `immediate_schedule_repeating`, `immediate_repeating_result`, `immediate_repeating_discarded`,
  `immediate_convenience_after_interval`, `immediate_convenience_after_interval_tolerance`,
  `immediate_negative_interval`, and a holdout probe.
- `Publisher.receive(on:options:)`: `immediate_receive_on_order`, `receive_on_properties_operator`,
  `receive_on_properties_no_options`, `receive_on_value_scheduled`,
  `receive_on_value_scheduled_no_options`, `receive_on_three_values_in_order`,
  `receive_on_three_values_reverse`, `receive_on_finished`, `receive_on_failure`,
  `receive_on_value_then_finished_reversed`, `receive_on_value_then_failure_reversed`,
  `receive_on_cancel_pending_value`, `receive_on_cancel_pending_finished`,
  `receive_on_more_than_requested`, `receive_on_value_without_request`,
  `receive_on_after_completion`, `receive_on_after_cancel`, `receive_on_value_before_subscription`,
  `receive_on_action_twice`, `receive_on_actions_never_run`, `receive_on_reentrant_send`,
  `receive_on_cancel_inside_receive`, `receive_on_sync_scheduler_sequence`,
  `receive_on_immediate_sequence`, `receive_on_sync_scheduler_subject`,
  `receive_on_immediate_subject`, `receive_on_fail`, `receive_on_empty`, `receive_on_now_reads`,
  `receive_on_nested_same_scheduler`, `receive_on_just`, `receive_on_generic`,
  `subscribe_receive_chain_complete`, `subscribe_receive_chain_cancel`,
  `receive_subscribe_chain_complete`, `receive_subscribe_chain_cancel`, and a holdout probe.
- `Publishers.ReceiveOn`: `receive_on_subscribe_sync`, `receive_on_sync_scheduler_sequence`,
  `receive_on_init_sink`, `receive_on_erased`, `receive_on_just`, `receive_on_generic`, and a
  holdout probe.
- `Publishers.ReceiveOn:Publisher`: `receive_on_erased`, `receive_on_receive_subscriber_sink`,
  `receive_on_generic`.
- `Publishers.ReceiveOn.Output`: `receive_on_typealiases`, `receive_on_typealias_completion`,
  `receive_on_erased`.
- `Publishers.ReceiveOn.Failure`: `receive_on_typealiases`, `receive_on_typealias_completion`,
  `receive_on_erased`.
- `Publishers.ReceiveOn.receive(subscriber:)`: `receive_on_subscribe_sync`,
  `receive_on_subscription_not_scheduled`, `receive_on_returned_demand`,
  `receive_on_downstream_demand_returned`, `receive_on_request`, `receive_on_cancel`,
  `receive_on_two_subscribers`, `receive_on_descriptions`, `receive_on_request_none`,
  `receive_on_receive_subscriber_direct`, `receive_on_receive_subscriber_sink`, and a holdout probe.
- `Publishers.ReceiveOn.init(upstream:scheduler:options:)`: `receive_on_properties_init`,
  `receive_on_init_sink`, `receive_on_init_same_as_operator`.
- `Publishers.ReceiveOn.upstream`: `receive_on_properties_operator`, `receive_on_properties_init`,
  `receive_on_upstream_subscribed_directly`, and a holdout probe.
- `Publishers.ReceiveOn.scheduler`: `receive_on_properties_operator`, `receive_on_properties_init`,
  `receive_on_nested_same_scheduler`, and a holdout probe.
- `Publishers.ReceiveOn.options`: `receive_on_properties_operator`, `receive_on_properties_init`,
  `receive_on_properties_no_options`, `receive_on_value_scheduled`,
  `receive_on_value_scheduled_no_options`, `receive_on_options_each_call`, and a holdout probe.
- `Publisher.subscribe(on:options:)`: `subscribe_on_properties_operator`,
  `subscribe_on_properties_no_options`, `subscribe_on_subscribe_scheduled`,
  `subscribe_on_subscribe_scheduled_no_options`, `subscribe_on_values_not_scheduled`,
  `subscribe_on_failure_not_scheduled`, `subscribe_on_sync_sequence`,
  `subscribe_on_immediate_sequence`, `subscribe_on_sync_just_empty_fail`,
  `subscribe_on_immediate_just_empty_fail`, `subscribe_on_now_reads`,
  `subscribe_receive_chain_complete`, `subscribe_receive_chain_cancel`,
  `receive_subscribe_chain_complete`, `receive_subscribe_chain_cancel`,
  `subscribe_on_nested_same_scheduler`, `subscribe_on_just`, `subscribe_on_generic`, and a holdout
  probe.
- `Publishers.SubscribeOn`: `subscribe_on_sync_sequence`, `subscribe_on_init_sink`,
  `subscribe_on_erased`, `subscribe_on_just`, `subscribe_on_generic`, and a holdout probe.
- `Publishers.SubscribeOn:Publisher`: `subscribe_on_erased`, `subscribe_on_receive_subscriber_sink`,
  `subscribe_on_generic`.
- `Publishers.SubscribeOn.Output`: `subscribe_on_typealiases`, `subscribe_on_typealias_completion`,
  `subscribe_on_erased`.
- `Publishers.SubscribeOn.Failure`: `subscribe_on_typealiases`, `subscribe_on_typealias_completion`,
  `subscribe_on_erased`.
- `Publishers.SubscribeOn.receive(subscriber:)`: `subscribe_on_subscribe_scheduled`,
  `subscribe_on_subscription_handover`, `subscribe_on_request`, `subscribe_on_two_requests`,
  `subscribe_on_two_requests_reverse`, `subscribe_on_cancel`, `subscribe_on_returned_demand`,
  `subscribe_on_cancel_pending_values`, `subscribe_on_cancel_before_request`,
  `subscribe_on_request_after_finished`, `subscribe_on_early_subscription`,
  `subscribe_on_never_run`, `subscribe_on_subscribe_action_twice`,
  `subscribe_on_request_inside_receive`, `subscribe_on_two_subscribers`,
  `subscribe_on_descriptions`, `subscribe_on_request_none`,
  `subscribe_on_receive_subscriber_direct`, `subscribe_on_receive_subscriber_sink`, and a holdout
  probe.
- `Publishers.SubscribeOn.init(upstream:scheduler:options:)`: `subscribe_on_properties_init`,
  `subscribe_on_init_sink`, `subscribe_on_init_same_as_operator`.
- `Publishers.SubscribeOn.upstream`: `subscribe_on_properties_operator`,
  `subscribe_on_properties_init`, `subscribe_on_upstream_subscribed_directly`, and a holdout probe.
- `Publishers.SubscribeOn.scheduler`: `subscribe_on_properties_operator`,
  `subscribe_on_properties_init`, `subscribe_on_nested_same_scheduler`, and a holdout probe.
- `Publishers.SubscribeOn.options`: `subscribe_on_properties_operator`,
  `subscribe_on_properties_init`, `subscribe_on_properties_no_options`,
  `subscribe_on_subscribe_scheduled_no_options`, `subscribe_on_options_each_call`, and a holdout
  probe.

`Stride` above is `ImmediateScheduler.SchedulerTimeType.Stride` and `TimeType` is
`ImmediateScheduler.SchedulerTimeType`. A probe is listed under a requirement of `Scheduler` when it
observes the calls an operator, a convenience, or `ImmediateScheduler` makes of it.

## Compile probes

One per entry of `api-docs` for the area, named there under `compileProbe`; the conformances of a
type share `compile_conformances_<Type>`, and the conformance to `Publisher`, the two aliases, and
`receive(subscriber:)` of each publisher share `compile_conformances_ReceiveOn` and
`compile_conformances_SubscribeOn`. Each refers to the symbol with the documented types (a method
assigned to a variable of its function type, a property to a key path, a type to a generic
requirement) and records one value, so that a build on the Mac confirms the signature and a build on
Linux the declaration.

`compile_protocol_Scheduler`, `compile_Scheduler_SchedulerTimeType`,
`compile_Scheduler_SchedulerOptions`, `compile_Scheduler_now`, `compile_Scheduler_minimumTolerance`,
`compile_Scheduler_schedule_options`, `compile_Scheduler_schedule_after_tolerance_options`,
`compile_Scheduler_schedule_after_interval_tolerance_options`, `compile_Scheduler_schedule`,
`compile_Scheduler_schedule_after`, `compile_Scheduler_schedule_after_tolerance`,
`compile_Scheduler_schedule_after_interval`, `compile_Scheduler_schedule_after_interval_tolerance`,
`compile_protocol_SchedulerTimeIntervalConvertible`,
`compile_SchedulerTimeIntervalConvertible_seconds_int`,
`compile_SchedulerTimeIntervalConvertible_seconds_double`,
`compile_SchedulerTimeIntervalConvertible_milliseconds`,
`compile_SchedulerTimeIntervalConvertible_microseconds`,
`compile_SchedulerTimeIntervalConvertible_nanoseconds`, `compile_type_ImmediateScheduler`,
`compile_conformances_ImmediateScheduler`, `compile_ImmediateScheduler_SchedulerOptions`,
`compile_ImmediateScheduler_shared`, `compile_ImmediateScheduler_now`,
`compile_ImmediateScheduler_minimumTolerance`, `compile_ImmediateScheduler_schedule_options`,
`compile_ImmediateScheduler_schedule_after_tolerance_options`,
`compile_ImmediateScheduler_schedule_after_interval_tolerance_options`,
`compile_type_SchedulerTimeType`, `compile_conformances_SchedulerTimeType`,
`compile_SchedulerTimeType_distance`, `compile_SchedulerTimeType_advanced`, `compile_type_Stride`,
`compile_conformances_Stride`, `compile_Stride_FloatLiteralType`,
`compile_Stride_IntegerLiteralType`, `compile_Stride_Magnitude_typealias`,
`compile_Stride_magnitude`, `compile_Stride_init`, `compile_Stride_init_integer_literal`,
`compile_Stride_init_float_literal`, `compile_Stride_init_exactly`, `compile_Stride_seconds_int`,
`compile_Stride_seconds_double`, `compile_Stride_milliseconds`, `compile_Stride_microseconds`,
`compile_Stride_nanoseconds`, `compile_Stride_equal`, `compile_Stride_less`, `compile_Stride_plus`,
`compile_Stride_minus`, `compile_Stride_times`, `compile_Stride_times_assign`,
`compile_Stride_init_from`, `compile_Stride_encode`, `compile_Publisher_receive_on`,
`compile_type_ReceiveOn`, `compile_conformances_ReceiveOn`, `compile_ReceiveOn_init`,
`compile_ReceiveOn_upstream`, `compile_ReceiveOn_scheduler`, `compile_ReceiveOn_options`,
`compile_Publisher_subscribe_on`, `compile_type_SubscribeOn`, `compile_conformances_SubscribeOn`,
`compile_SubscribeOn_init`, `compile_SubscribeOn_upstream`, `compile_SubscribeOn_scheduler`,
`compile_SubscribeOn_options`.

## Probes and holdout

262 public probes, 69 of them compile probes, and 68 holdout probes (20.6% of the 330). Every
Unspecified item has at least one public probe ("Probes per item"); every entry of `api-docs` has at
least three public probes besides its compile probe. The probes use the scheduler, options, time,
stride, upstream, and downstream of "Means of observation", written into each probe; where two
subscribers are attached each has a log of its own, recorded under its own key, and only the number
of scheduler calls in all is recorded (R65 of `.claude/agents/nashi-probe-author.md`).

Every holdout probe is the sibling of one public probe and names it in its header: the same calls in
the same order with other inputs (elements raised by 100, options 9 in place of 7, the other error
case, and other dates, intervals, tolerances, counts, and literal values). The 68 siblings are of 68
different public probes, each named above under its item, its documented statement, or its symbol,
so no behavior is observed by the holdout alone (R60 of `.claude/agents/nashi-probe-author.md`).

## Ended the process

Each call below was the last step of a public probe of the oracle run of 2026-11-28: the probe
recorded `before` and the host's process ended inside the call, in all runs, so no golden exists.
The fault is not in the probes' own code. The probes were removed and the probes named under S4 and
S13 in "Probes per item" take their place. The receiver is a value of
`ImmediateScheduler.SchedulerTimeType.Stride` (written `Stride`), whose `magnitude` is an `Int`;
`stride_float_literal` shows that `init(floatLiteral:)` truncates toward zero.

- `Stride(floatLiteral:)` with `1e30`, `-1e30`, `Double.infinity`, and `Double.nan` (S4).
  Precondition: the argument is finite and, truncated toward zero, lies within the range of `Int`.
  The four cases fail it; the bounding probes give the largest `Double` below 2^63, -2^63 itself,
  and large values with and without a fraction, which meet it.
- `Stride(Int.max) + Stride(1)`, `Stride(Int.min) - Stride(1)`, `Stride(Int.max) * Stride(2)`, and
  prefix `-` of `Stride(Int.min)` (S13). Precondition: the exact sum, difference, product, or
  negation of the operands' magnitudes lies within the range of `Int`. The four cases fail it; the
  bounding probes give for each operator operands whose exact result is `Int.max`, `Int.min`, or a
  neighbor of one, which meet it. The compound forms `+=`, `-=`, `*=` and `negate()` at the same
  ends were not run and come under the same precondition only by analogy ("Not probed").

## Answers of the oracle run

What the goldens of the public probes of 2026-11-28 show, per item, as the implementation uses it.
"Handed back" is what `receive(_:)` returns to the upstream.

Documented statements the simulator contradicts or narrows (PROMPT.md §3):
- [Stride] and [Interval] describe the five conversions as turning a count of seconds,
  milliseconds, microseconds, or nanoseconds into a stride. For
  `ImmediateScheduler.SchedulerTimeType.Stride` every one of them gives a stride whose `magnitude`
  is 0 for every argument the probes gave, `Int.max` and `Int.min` included, and finite `Double`
  values between -2.75 and 3.5 (`stride_seconds_int`,
  `stride_seconds_double`, `stride_milliseconds`, `stride_microseconds`, `stride_nanoseconds`,
  `stride_seconds_int_max`, `stride_nanoseconds_int_min`, `stride_conversions_through_scheduler`).
- [SubscribeOn] describes elements as received from the upstream on the scheduler. They are not:
  elements, the completion, and the demand handed back pass through without a call of the
  scheduler (`subscribe_on_values_not_scheduled`, `subscribe_on_failure_not_scheduled`,
  `subscribe_on_returned_demand`), as [subscribe] says.

K2. The five conveniences are not requirements: called through a generic function they reach the
required methods, never a method of the same name the scheduler declares
(`sched_convenience_through_generic`).

P1 to P8. `schedule(_:)` calls `schedule(options: nil, _:)` once. `schedule(after:_:)` calls
`schedule(after:tolerance:options:_:)` with the date given, `minimumTolerance`, and `nil`;
`schedule(after:tolerance:_:)` the same with the tolerance given. `schedule(after:interval:_:)`
calls the repeating requirement with the date and interval given, `minimumTolerance`, and `nil`;
`schedule(after:interval:tolerance:_:)` with the tolerance given. The `Cancellable` returned is the
requirement's own object, and each `cancel()` reaches it (`sched_schedule_after_interval_cancel`,
`sched_schedule_after_interval_tolerance_cancel`). No convenience runs the action itself; running
the stored action once runs the closure once (`sched_schedule_plain`, `sched_schedule_after`,
`sched_schedule_after_interval_tolerance`). Each reads `minimumTolerance` once where it supplies
it and `now` never (`sched_convenience_reads`).

I1 to I9. `minimumTolerance.magnitude` is 0 (`immediate_minimum_tolerance`). Every `schedule`
method of `ImmediateScheduler`, the conveniences included, runs the action once inside the call,
whatever the date, interval, or tolerance, negative ones included (`immediate_schedule_options`,
`immediate_schedule_after_future`, `immediate_schedule_repeating`, `immediate_convenience_*`,
`immediate_negative_tolerance`, `immediate_negative_interval`). The repeating form's result is not
an `AnyCancellable`, and cancelling it once or twice runs nothing (`immediate_repeating_result`).
An action scheduled from inside an action runs inside it (`immediate_nested`,
`immediate_nested_after`). Copies of `shared` behave alike (`immediate_copies`).

T1 to T4. `distance(to:)` is 0 for every pair, and `advanced(by:)` gives a value equal to `now`,
so any two values are equal and none is less than another (`time_distance_same`,
`time_distance_advanced`, `time_equal`, `time_compare`, `time_advance_back`, `time_now_twice`).

S1 to S14. `magnitude` is the value as given, sign included, for `init(_:)` and the integer
literal (`stride_init_int`, `stride_init_int_min`, `stride_integer_literal`).
`init(floatLiteral:)` and a floating-point literal truncate toward zero (`stride_float_literal`);
values an `Int` cannot hold end the process ("Ended the process"). `init(exactly:)` is `nil` when
`Int(exactly:)` is (`stride_init_exactly`, `stride_init_exactly_too_large`). `magnitude` can be
assigned, and equality and order are those of `magnitude` (`stride_magnitude_assign`,
`stride_equal`, `stride_compare`). `+`, `-`, `*`, the compound forms, `zero`, and negation are the
`Int` operations on `magnitude` (`stride_add_subtract`, `stride_compound`, `stride_zero_negate`,
`stride_overflow_add_bound`). The encoded form is an object with the one key `magnitude`
(`stride_encode`); a bare number or a string does not decode (`stride_decode_texts`).

R1 to R30. The properties hold what was given (`receive_on_properties_operator`). The upstream is
subscribed to at once with a subscriber of the operator, and the downstream receives a subscription
of the operator, not the upstream's, as soon as the upstream hands its own over, without the
scheduler (`receive_on_subscribe_sync`, `receive_on_subscription_not_scheduled`,
`receive_on_descriptions`). Each element and the completion is one call of
`schedule(options:_:)` with the options given, and each action carries its own message
(`receive_on_value_scheduled`, `receive_on_three_values_reverse`). An element is handed back
`.max(0)`; what the downstream returns, if more than none, is requested from the upstream inside
the action (`receive_on_returned_demand`, `receive_on_downstream_demand_returned`). Requests and
cancels go upstream at once and unchanged, `request(.max(0))` included, and a second cancel goes
nowhere (`receive_on_request`, `receive_on_cancel`, `receive_on_request_none`). An element's action
delivers while the downstream has neither cancelled nor received the completion, so running it
twice delivers twice and an element beyond the demand is delivered (`receive_on_action_twice`,
`receive_on_more_than_requested`, `receive_on_value_without_request`,
`receive_on_cancel_pending_value`, `receive_on_value_then_finished_reversed`). Once the upstream
has completed, a cancel does not reach the upstream and the stored completion is still delivered
(`receive_on_cancel_pending_finished`). Nothing is scheduled for an element or a completion that
comes before the subscription, after the downstream cancelled, or after the completion
(`receive_on_value_before_subscription`, `receive_on_after_cancel`, `receive_on_after_completion`).
Neither `now` nor `minimumTolerance` is read (`receive_on_now_reads`). The subscription and the
subscriber describe themselves as `ReceiveOn`.

R25. Two subscribers of one `ReceiveOn` each get their own subscriber of the operator: one
element is two calls of the scheduler, none while subscribing, and each subscriber receives the
element once (`receive_on_two_subscribers`).

R27. `Fail` and `Empty` through `receive(on:)`: the downstream gets its subscription at once, the
completion is one call of `schedule(options:_:)` with the options given, and it reaches the
downstream only when that action runs (`receive_on_fail`, `receive_on_empty`).

U1 to U22. Subscribing to the upstream is one call of `schedule(options:_:)`, and the downstream
gets no subscription before the upstream hands one over, which then passes on without the
scheduler (`subscribe_on_subscribe_scheduled`, `subscribe_on_subscription_handover`,
`subscribe_on_early_subscription`). Running that action twice subscribes twice
(`subscribe_on_subscribe_action_twice`). Each request and the first cancel is a call of
`schedule(options:_:)`; its action reaches the upstream subscription with the amount unchanged
when it runs, also after a cancel's action or a completion came first
(`subscribe_on_two_requests_reverse`, `subscribe_on_cancel_before_request`,
`subscribe_on_request_after_finished`). A second cancel schedules nothing (`subscribe_on_cancel`).
After a cancel, elements are handed back `.max(0)` and nothing reaches the downstream
(`subscribe_on_cancel_pending_values`). Neither `now` nor `minimumTolerance` is read
(`subscribe_on_now_reads`). The subscription and the subscriber describe themselves as
`SubscribeOn`.

U8. What the downstream returns from `receive(_:)` is handed back to the upstream unchanged,
`.max(2)` for `.max(2)`, without a call of the scheduler (`subscribe_on_returned_demand`).

U15. A request the downstream makes inside its `receive(_:)` is scheduled like any other: it is
one call of `schedule(options:_:)` and reaches the upstream subscription only when that action
runs (`subscribe_on_request_inside_receive`).

U16. Two subscribers of one `SubscribeOn` each get their own subscriber of the operator and
their own scheduler calls: two calls while subscribing, two upstream subscribers, two more for
one request each, none for the elements (`subscribe_on_two_subscribers`).

U20. `request(.none)` is scheduled as any request and reaches the upstream subscription as
`.max(0)` when its action runs (`subscribe_on_request_none`).

U21 and U22. Chained in either order, `subscribe(on: a)` schedules on `a` the subscribing, each
request, and the cancel, and `receive(on: b)` schedules on `b` each element and the completion;
neither scheduler is called for what the other operator handles (`subscribe_receive_chain_complete`,
`subscribe_receive_chain_cancel`, `receive_subscribe_chain_complete`,
`receive_subscribe_chain_cancel`).

## Not probed

Recorded so that the choice is on record as unobserved (R62). For each, the implementation takes
what the documentation permits and assumes the least.

- `receive(on:)`: an element still stored when the upstream completes and the downstream then
  cancels; Nashi delivers it when its action runs, as it delivers the completion. Inputs that
  would settle it: an element and `.finished` sent, `cancel()`, then both actions run in order.
- `receive(on:)`: the completion's action run twice; Nashi delivers it once. `subscribe(on:)`:
  a request or a cancel after the downstream cancelled or received the completion; Nashi
  schedules nothing. Either operator: a second subscription handed over by the upstream; Nashi
  cancels it.
- `subscribe(on:)`: an element or a completion the upstream sends after the subscribing action
  ran and before it hands over its subscription; Nashi drops both, as `receive(on:)` drops an
  early element (`receive_on_value_before_subscription`), hands back `.max(0)`, and still accepts
  the subscription handed over afterwards. Inputs that would settle it: in the upstream of the
  probe, `receive(1)`, then `receive(completion: .finished)`, then `receive(subscription:)`.
- `receive(on:)`: a completion the upstream sends before it hands over its subscription; Nashi
  drops it, schedules nothing, and still accepts the subscription handed over later. Inputs that
  would settle it: `.finished` sent, then the subscription handed over, then the scheduler's log.
- `receive(on:)`: `request(_:)` of the downstream after the upstream completed and before the
  completion's action ran; Nashi passes nothing upstream, as it does for a cancel in that state
  (`receive_on_cancel_pending_finished`). Inputs that would settle it: `.finished` sent, its
  action still stored, `request(.max(1))`, then the upstream subscription's log.
- The five conversions of the stride with a `Double` that is NaN, infinite, or outside the range
  of `Int`, such as `.seconds(Double.nan)`, `.seconds(Double.infinity)`, `.seconds(1e30)`: Nashi
  gives a `magnitude` of 0 as for every finite argument, while `init(floatLiteral:)` ends the
  process for such values. Inputs that would settle it: those three calls and their `magnitude`.

- Whether `ImmediateScheduler()` or an initializer of its time type builds with Xcode. A probe
  must build on both sides, so a call that the pages say does not exist cannot be asked. Nashi
  declares none.
- Whether `SchedulerTimeIntervalConvertible` has default implementations, for the same reason: a
  conforming type that leaves one out either builds or does not, and a probe that may not build
  records nothing.
- Whether the three forms of `Scheduler` that return `any Cancellable` may be called without
  using the result. Their pages show no `@discardableResult` and Nashi declares none; the answer
  on the Mac is a warning of the build or its absence, which is not a value a probe records.
- Anything on more than one thread: an action run on a second thread while the probe's thread
  sends, cancels, or requests; the locking of the two publishers. A probe that does this cannot
  give the same golden in three runs.
- Whether the two publishers and the stored actions keep the downstream, the upstream
  subscription, or the scheduler alive after the completion or the cancel, and when a stored
  action that is never run is released. Inputs that would settle it: weak references to a
  downstream and a scheduler of the probe, read after the last strong reference of the probe is
  dropped.
- The mirror (`customMirror`) of the subscriptions and subscribers of the two publishers, and
  `String(reflecting:)` of the five structures.
- `hashValue` and `debugDescription` of the stride and of the time type: no page lists
  `Hashable` or a description for either.
- A scheduler whose `schedule` methods call back into the publisher from inside `schedule`
  before returning in some calls and store the action in others, within one subscription.
- `+=`, `-=`, `*=`, and `negate()` of the stride with operands whose exact result leaves the range
  of `Int`, and the same operators at the ends of that range: inputs that would settle it are the
  operands of S13 and of its bounding probes applied to a `var`.
- A demand below zero and arithmetic on `Subscribers.Demand` that leaves its range, through
  either operator: these ended the process in `Combine/Protocols` and nothing here needs them.
