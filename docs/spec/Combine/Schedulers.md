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

No oracle run of the area has taken place. Nothing below is an observation.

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
  earlier areas did for `Subscribers.Demand`. They are written out, with a trapping body, and not
  left to the compiler to synthesize, so that no behavior exists that no golden has shown.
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

## Not probed

Recorded so that the choice is on record as unobserved (R62). For each, the implementation takes
what the documentation permits and assumes the least.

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
- A demand below zero and arithmetic on `Subscribers.Demand` that leaves its range, through
  either operator: these ended the process in `Combine/Protocols` and nothing here needs them.
