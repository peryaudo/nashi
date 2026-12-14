<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/FoundationIntegration

Spec memo for the parts of Combine that Foundation (and Dispatch) supply: the publisher of a
notification center, the timer publisher, `RunLoop`, `OperationQueue` and `DispatchQueue` as
schedulers, the key-value observing publisher, and the conformances of Foundation's JSON and
property-list coders to `TopLevelEncoder` and `TopLevelDecoder` (PROMPT.md §7.6 step 2; BACKLOG
line `Combine/FoundationIntegration`). Every statement is an own-words summary of a cited page or
file; nothing is quoted. "Unspecified: confirm with a probe" items are numbered by part (N, T, R,
Q, D, K, C, M) and each names the inputs and the answers a probe must tell apart. The oracle has
answered the area's probes: "Oracle results" and "Ended the process" state only what the goldens
under `conformance/goldens/Combine/FoundationIntegration/` record, and "Not probed" lists what no
golden settles yet.

## Sources

Fetched 2026-12-14, one request at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of every symbol is in
`api-docs/Foundation.json` under `url`.

| Tag | Page or file |
|---|---|
| [NCpub] | https://developer.apple.com/documentation/foundation/notificationcenter/publisher(for:object:) |
| [NCP] | https://developer.apple.com/documentation/foundation/notificationcenter/publisher and its member pages `output`, `failure`, `init(center:name:object:)`, `center`, `name`, `object` |
| [Tpub] | https://developer.apple.com/documentation/foundation/timer/publish(every:tolerance:on:in:options:) |
| [TP] | https://developer.apple.com/documentation/foundation/timer/timerpublisher and its member pages `init(interval:tolerance:runloop:mode:options:)`, `interval`, `tolerance`, `runloop`, `mode`, `options` |
| [RL] | https://developer.apple.com/documentation/foundation/runloop (relationships), `runloop/scheduler-implementations`, `now`, `minimumtolerance`, `schedule(options:_:)`, `schedule(after:tolerance:options:_:)`, `schedule(after:interval:tolerance:options:_:)`, `scheduleroptions` |
| [RLT] | https://developer.apple.com/documentation/foundation/runloop/schedulertimetype and its member pages `init(_:)`, `date`, `advanced(by:)`, `distance(to:)` |
| [RLS] | https://developer.apple.com/documentation/foundation/runloop/schedulertimetype/stride and its member pages `init(_:)`, `init(exactly:)`, `init(floatliteral:)`, `init(integerliteral:)`, `seconds(_:)-48wwk` (Int), `seconds(_:)-4kk8j` (Double), `milliseconds(_:)`, `microseconds(_:)`, `nanoseconds(_:)`, `magnitude`, `timeinterval`, `*(_:_:)`, `*=(_:_:)`, `+(_:_:)`, `+=(_:_:)`, `-(_:_:)`, `-=(_:_:)`, `_(_:_:)` (the `<`) |
| [OQ] | https://developer.apple.com/documentation/foundation/operationqueue (relationships), `operationqueue/scheduler-implementations`, `now`, `minimumtolerance`, the three `schedule` pages, `scheduleroptions` |
| [OQT] | https://developer.apple.com/documentation/foundation/operationqueue/schedulertimetype and its member pages `init(_:)`, `date`, `advanced(by:)`, `distance(to:)` |
| [OQS] | https://developer.apple.com/documentation/foundation/operationqueue/schedulertimetype/stride and its member pages `init(_:)`, `init(exactly:)`, `init(floatliteral:)`, `init(integerliteral:)`, `magnitude`, `timeinterval` |
| [DQ] | https://developer.apple.com/documentation/dispatch/dispatchqueue (relationships) and `dispatchqueue/scheduler-implementations` |
| [DQT] | https://developer.apple.com/documentation/dispatch/dispatchqueue/schedulertimetype and its member pages `init(_:)`, `dispatchtime`, `advanced(by:)`, `distance(to:)` |
| [DQO] | https://developer.apple.com/documentation/dispatch/dispatchqueue/scheduleroptions and its member pages `init(qos:flags:group:)`, `qos`, `flags`, `group` |
| [KVOP] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/keyvalueobservingpublisher and its member pages `init(object:keypath:options:)`, `object`, `keypath`, `options`, `didchange()` |
| [KVOpub] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/publisher(for:options:) |
| [Coders] | https://developer.apple.com/documentation/foundation/jsonencoder, `jsondecoder`, `propertylistencoder`, `propertylistdecoder` (their "Conforms To" lists) |
| [DTP] | https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher and the two `dataTaskPublisher(for:)` entries listed on https://developer.apple.com/documentation/foundation/urlsession (existence only) |
| [OSS-NC] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Publishers+NotificationCenter.swift |
| [OSS-T] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Publishers+Timer.swift |
| [OSS-RL] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Schedulers+RunLoop.swift |
| [OSS-OQ] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Schedulers+OperationQueue.swift |
| [OSS-DQ] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Dispatch/Schedulers+DispatchQueue.swift |
| [OSS-KVO] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Publishers+KeyValueObserving.swift |
| [OSS-JSON] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/JSONEncoder.swift and `PlistEncoder.swift` (read only to see that they do not declare the top-level conformances) |

The [OSS-*] files are Apple's official OSS: the Darwin overlays of Foundation and Dispatch as the
Swift project published them at the tag `swift-5.2-RELEASE` (2020). Later the overlays left the
Swift repository, so they describe the shape and behavior of iOS 13/14-era Foundation, not
necessarily the simulator's runtime today. Where this memo says "OSS reads", the statement is what
that file does; whether today's simulator does the same is stated as an Unspecified item whenever
a probe can observe it.

Pages that do not exist (the request answered 404), so the member has no page of its own:
`foundation/notificationcenter/publisher/==(_:_:)` and `.../receive(subscriber:)`;
`foundation/timer/timerpublisher/connect()`, `.../receive(subscriber:)`, `.../output`;
`objectivec/nsobject-swift.class/keyvalueobservingpublisher/==(_:_:)`;
`dispatch/dispatchqueue/schedulertimetype/stride`; under `operationqueue/schedulertimetype/stride`
the pages of `seconds(_:)` (both), `milliseconds(_:)`, `microseconds(_:)`, `nanoseconds(_:)` and
the seven operators; and `foundation/nsobject/keyvalueobservingpublisher`. `DispatchQueue`'s
`now`, `minimumTolerance` and three `schedule` methods are absent from [DQ]'s scheduler
implementations, which lists only the two structures.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Subscribers.Demand` and `Cancellable`
rest on `docs/spec/Combine/Protocols.md`; about `Scheduler`, `SchedulerTimeIntervalConvertible`,
`receive(on:)` and `subscribe(on:)` on `docs/spec/Combine/Schedulers.md`; about `autoconnect()` and
`ConnectablePublisher` on `docs/spec/Combine/Connectable.md`; about `encode(encoder:)`,
`decode(type:decoder:)`, `TopLevelEncoder` and `TopLevelDecoder` on
`docs/spec/Combine/Buffering.md`; about `NotificationCenter`, `RunLoop`, `Timer`,
`OperationQueue`, key-value observing, `JSONEncoder` and the property-list coders on the memos
`docs/spec/Foundation/NotificationCenter.md`, `RunLoop.md`, `Threading.md`, `KVO.md`,
`JSONEncoder.md`, `JSONDecoder.md` and `PropertyListEncoder.md`.

## Scope

- In: the notification and timer publishers, the `RunLoop`, `OperationQueue` and `DispatchQueue`
  schedulers, key-value observing, and the four coder conformances. The 242 API entries are split
  between `api-docs/Foundation.json` (173) and `api-docs/Combine.json` (69) as described below.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6). visionOS: 1.0 on the Foundation pages; no visionOS version on the Dispatch and
  Objective-C pages ([DQT], [DQO], [KVOP], [KVOpub]), recorded as `null` as `Foundation/KVO` does
  for its pages. Nothing is deprecated or beta.
- Out, and recorded in `docs/known-gaps.md`: `URLSession.dataTaskPublisher(for:)` (two overloads,
  one taking a `URL`, one a `URLRequest`) and `URLSession.DataTaskPublisher` ([DTP]) stay open
  until `URLSession` exists; the BACKLOG line `Combine/URLSessionPublisher` takes them. Not
  declared here.
- Out: `Date`'s `Strideable` members (`Foundation/Date` lists them); the operators that take a
  scheduler (`Combine/Timing`, `Combine/Schedulers`), which this area only feeds with new
  schedulers.

### Where the symbols are listed and declared

- Placement follows ADR-0180 Decision (4). Each entry is in the api-docs file of the Nashi
  module that declares it, with the URL of its originating framework. The documented
  Dispatch ([DQ], [DQT], [DQO]) extension is implemented in Combine because Nashi uses the
  toolchain's Dispatch and the oracle's Combine-and-Dispatch compile probe succeeds without
  importing Foundation. Foundation already imports Combine and re-exports Dispatch.
- Foundation declares the notification and timer publishers, the RunLoop and OperationQueue
  schedulers, the coder conformances, and the Objective-C runtime publisher extension ([KVOP],
  [KVOpub]). These entries have the area `Foundation/CombineIntegration`; the DispatchQueue
  scheduler entries have the area `Combine/FoundationIntegration`.
  All probes of this item are under `Combine/FoundationIntegration`.
- On Apple's side the OSS shows the run-loop, operation-queue, timer, notification and KVO parts in
  the Foundation overlay, which imports Combine, and the dispatch-queue scheduler in the Dispatch
  overlay, which imports Combine ([OSS-DQ]). Which imports make each part visible in today's SDK
  is M1 and M2 below.

### The declarations

`NotificationCenter` gains `publisher(for:object:)` ([NCpub]): a name of type
`Notification.Name` and an optional `AnyObject` that defaults to nil; it returns a
`NotificationCenter.Publisher`. That structure ([NCP]) conforms to `Publisher` and `Equatable`,
has `Output` = `Notification` and `Failure` = `Never`, three constants `center`, `name`, `object`
of the obvious types, and `init(center:name:object:)` with `object` defaulting to nil.
`receive(subscriber:)` and `==` have no page; [OSS-NC] declares both.

`Timer` gains the static `publish(every:tolerance:on:in:options:)` ([Tpub]): interval and optional
tolerance (default nil) as `TimeInterval`, a `RunLoop`, a `RunLoop.Mode`, optional
`RunLoop.SchedulerOptions` (default nil); it returns a `Timer.TimerPublisher`. That is a final
class ([TP]) conforming to `ConnectablePublisher` (and so `Publisher`), with five `final let`
properties `interval`, `tolerance`, `runLoop`, `mode`, `options` and
`init(interval:tolerance:runLoop:mode:options:)` with the same defaults. `Output` (`Date`),
`Failure` (`Never`), `receive(subscriber:)` and `connect()` have no page; [OSS-T] declares them,
`connect()` returning `Cancellable`.

`RunLoop` and `OperationQueue` each conform to `Scheduler` ([RL], [OQ]) with nested
`SchedulerTimeType` (a structure that is `Strideable`, `Codable`, `Hashable`, `Comparable`,
`Sendable`, holding `var date: Date`, with `init(_ date:)`, `distance(to:)`, `advanced(by:)`),
`SchedulerTimeType.Stride` (a structure that is `ExpressibleByFloatLiteral`,
`ExpressibleByIntegerLiteral`, `Comparable`, `SignedNumeric`, `Codable`,
`SchedulerTimeIntervalConvertible`, `Sendable`, with `var magnitude: TimeInterval`, the read-only
`timeInterval: TimeInterval`, `init(_:)` from a `TimeInterval`, `init?(exactly:)` from any
`BinaryInteger`, `init(floatLiteral:)` and `init(integerLiteral:)` both taking a `TimeInterval`,
the five static conversions of `SchedulerTimeIntervalConvertible`, and `+ - * += -= *= <`), an
empty `SchedulerOptions` structure (`Sendable`), and the members `now`, `minimumTolerance` and the
three required `schedule` methods. The literal types and `Magnitude` are `TimeInterval` in
[OSS-RL] and [OSS-OQ]; [RLS] shows `init(integerLiteral value: TimeInterval)`, which agrees.

`DispatchQueue` conforms to `Scheduler` ([DQ]). Its `SchedulerTimeType` ([DQT]) holds
`var dispatchTime: DispatchTime` with `init(_ time: DispatchTime)`, `distance(to:)`,
`advanced(by:)`, and the same conformances as the run loop's. Its `SchedulerOptions` ([DQO]) has
`var qos: DispatchQoS`, `var flags: DispatchWorkItemFlags`, `var group: DispatchGroup?`, and
`init(qos:flags:group:)` defaulting to unspecified QoS, no flags, no group. Its `Stride`, `now`,
`minimumTolerance` and the three `schedule` methods have no page; [OSS-DQ] declares them: the
stride holds `var magnitude: Int` (nanoseconds), `timeInterval` is a `DispatchTimeInterval`,
`init(_:)` takes a `DispatchTimeInterval`, the float literal type is `Double`, the integer literal
type and `Magnitude` are `Int`, and it is also `Hashable`.

The key-value observing part ([KVOpub], [KVOP], [OSS-KVO]): a public underscored protocol
`_KeyValueCodingAndObservingPublishing` to which `NSObject` conforms; in its extension constrained
to `Self: NSObject`, `publisher(for:options:)` takes a `KeyPath<Self, Value>` and
`NSKeyValueObservingOptions` defaulting to `[.initial, .new]` and returns
`NSObject.KeyValueObservingPublisher<Self, Value>`. That generic structure (`Subject: NSObject`,
`Value`) conforms to `Publisher` and `Equatable`, has `Output` = `Value`, `Failure` = `Never`, the
constants `object`, `keyPath`, `options`, `init(object:keyPath:options:)`, and `didChange()`
returning `Publishers.Map<NSObject.KeyValueObservingPublisher<Subject, Value>, Void>`.

The coders ([Coders]): `JSONEncoder` and `PropertyListEncoder` list `TopLevelEncoder`,
`JSONDecoder` and `PropertyListDecoder` list `TopLevelDecoder` among their conformances. No page
says what `Output` or `Input` is; each coder's own `encode(_:)` returns `Data` and `decode(_:from:)`
takes `Data`, so the associated types are inferred as `Data`. [OSS-JSON] does not declare these
conformances in the overlay.

## Documented behavior

The pages say little beyond the declarations. What they do say:

- N-doc: the notification publisher emits an element when the center broadcasts a notification
  with the given name; with `object` nil it emits for any sender, otherwise only for that sender
  ([NCpub], [NCP]).
- T-doc: the timer publisher emits the current date repeatedly on the interval; nil tolerance
  allows any variance; it is a connectable publisher, so nothing is published until `connect()`
  is called or `autoconnect()` is used ([Tpub]).
- R-doc: the run loop's scheduler options have no options ([RL] `scheduleroptions`); the run loop
  `schedule(options:_:)` page's abstract describes running after a date with minimum tolerance
  although the method takes no date (a page defect; the OSS runs the action at the run loop's
  next turn). `advanced(by:)` of a run loop time returns that time moved by the stride (the page's
  return-value text names a dispatch-queue time, again a defect). The `init(exactly:)` page says
  the stride is nil when the integer cannot be converted to an `Int`.
- Q-doc: `schedule(options:_:)` of an operation queue runs the action at the next opportunity;
  the dated forms take tolerance into account when possible ([OQ]).
- K-doc: the KVO publisher emits a new element whenever the observed property changes; with
  options `[]` it emits only on changes; `publisher(for:options:)` defaults to initial and new
  ([KVOP], [KVOpub]).

## What Apple's OSS reads (swift-5.2-RELEASE)

Not oracle answers; each point that a probe can observe reappears as an Unspecified item.

- [OSS-NC]: subscribing registers a block observer (`addObserver(forName:object:queue: nil)`) at
  once, before any demand. A notification arriving while demand is zero is dropped. Each delivered
  notification uses one unit of demand; the demand the subscriber returns is added. `cancel()`
  removes the observer; nothing completes. Equality: identical center, equal name, identical
  object. The subscription describes itself as "NotificationCenter Observer".
- [OSS-T]: `publish(every:...)` passes interval, run loop, mode and options to the initializer but
  not the tolerance. One routing subscription per publisher, shared by every subscriber; all
  subscribers receive the same subscription object, so their requests add to one demand and each
  fire goes to all subscribers. The underlying `Timer` (repeating, target-selector, tolerance from
  the publisher or 0) is added to the run loop in the mode at the first `connect()`; a fire when
  the demand is zero is dropped; each delivered date is `Date()` at the fire. `cancel()` on the
  subscription (from any subscriber) drops all subscribers and invalidates the timer; `connect()`
  returns that same routing subscription. The subscription describes itself as "Timer".
- [OSS-RL]: time values wrap a `Date`; distance is the difference of the dates; the stride keeps
  the signed number of seconds in `magnitude` (so `magnitude` can be negative) and `timeInterval`
  returns the same; `*` multiplies seconds; the conversions divide by 1e3, 1e6, 1e9 in `Double`;
  `init(exactly:)` yields nil when the integer has no exact `Double`. `schedule(options:)` calls
  `RunLoop.perform(_:)`; the dated form performs a selector after the delay from now to the date;
  the repeating form makes a repeating `Timer` firing first at the date, with the tolerance, adds
  it in the default mode, and returns a cancellable that invalidates the timer. `now` is `Date()`,
  `minimumTolerance` is 0. Codable and Hashable are synthesized from the stored property.
- [OSS-OQ]: the time and stride types are the run loop's, renamed. `schedule(options:)` adds a
  `BlockOperation`. The dated form adds an operation that is not ready until a private dispatch
  queue marks it ready at the date. The repeating form adds one such operation ready at
  date + interval and returns a cancellable that cancels it: the action runs once, not repeatedly.
- [OSS-DQ]: the stride counts nanoseconds as `Int`; float literal and `seconds(Double)` multiply
  by 1e9 and convert to `Int`; integer literal multiplies by 1e9; `init(exactly:)` takes the
  integer as nanoseconds; `seconds(Int)`, `milliseconds`, `microseconds` scale with clamping to
  `Int.max`/`Int.min` on overflow; `*` multiplies nanosecond counts. Distance between times is the
  signed difference of their raw values. A time encodes as the single value of its
  `uptimeNanoseconds` and hashes its raw value. `schedule(options:)` is `async` with the options'
  QoS, flags, and group when one is given; the dated form is `asyncAfter` with the date as
  deadline (tolerance ignored); the repeating form is a timer source with the date as deadline, the
  interval as repeat and the tolerance as leeway, cancelled by the returned cancellable. `now` is
  `DispatchTime.now()`, `minimumTolerance` zero.
- [OSS-KVO]: the subscription observes with `observe(_:options:changeHandler:)` using the given
  options, and on every callback reads the property's current value. With demand it delivers the
  value; without demand it drops it, except that the first value of an observation with
  `.initial` is kept and delivered at the next request. A request finding no kept value subtracts
  one from the demand it has just added. `cancel()` invalidates the observation. Equality:
  identical object, equal key path, equal options. `didChange()` maps every element to `()`. The
  subscription describes itself as "KVOSubscription".

## Unspecified: confirm with a probe

Every item names the inputs and the answers that tell the open cases apart. "Count" probes run the
main run loop for a bounded time and allow a range, since firing is timed.

### Notification publisher (N)

- N1 Fields: `NotificationCenter.default.publisher(for: n, object: o)` — is `center` identical to
  `.default`, `name == n`, `object === o`; and `object == nil` when omitted.
- N2 Equality: two publishers from the same center, name and object compare equal; a different
  name, a different object instance (even of equal value, such as two `NSNumber(value: 1)` made
  with `NSNumber(value:)` on values outside the tagged range, or two distinct `NSObject()`), or a
  different center (`NotificationCenter()`) compare unequal; nil vs nil object equal.
- N3 Filtering: subscribe with object `a`; post the name from `a`, from `b`, and from nil. Which
  arrive: only `a` (expected from [NCpub]) or also nil-object posts. With object nil, all three
  arrive.
- N4 Demand and dropping: a custom subscriber requests `.max(1)` in `receive(subscription:)` and
  returns `.none` from `receive(_:)`; post three notifications (userInfo `i` = 1, 2, 3), then
  request `.max(1)`, post 4. Received: `[1, 4]` (OSS: dropped while no demand), `[1, 2]`
  (buffered), or other.
- N5 Registration time: subscribe with a subscriber that requests nothing, post 1, then request
  `.max(1)`, post 2. Received `[2]` or `[1]` (kept) or `[1, 2]`.
- N6 Extra demand: a subscriber that requests `.max(1)` and returns `.max(1)` from each
  `receive(_:)`; post three; all three arrive or one.
- N7 Synchrony and thread: after `post` returns on the main thread the sink has already run
  (a flag set in the sink is true right after `post`); posting from a background thread runs the
  sink on that thread (`Thread.isMainThread` false in the sink) — or on the main thread.
- N8 Cancel: after `cancel()` of the `AnyCancellable`, a post delivers nothing; a second
  `cancel()` is harmless.
- N9 Order among observers: register a block observer A, subscribe P, register block observer B,
  post once; the order of the three calls (A, P, B expected if the subscription registers at
  subscribe time).
- N10 Two subscribers to one publisher value each receive every notification (count 1 each per
  post).
- N11 Description: the line `print("x", to: &stream)` of a `.print` operator placed after the
  publisher shows the subscription as `(NotificationCenter Observer)` or another text; record the
  whole line.
- N12 Completion: no completion arrives after the center is released or after the posts end
  (sink's completion closure never called within the probe).

### Timer publisher (T)

- T1 `Timer.publish(every: 0.5, tolerance: 0.25, on: .main, in: .common).tolerance`: `0.25` or
  `nil` (OSS drops the argument). With no tolerance: `nil`.
- T2 Properties: `interval`, `runLoop === RunLoop.main`, `mode == .common`, `options == nil`
  and the same through the initializer with nil options, where `tolerance` is kept or not.
- T3 Connect needed: with interval 0.05, subscribe with unlimited demand, run the main run loop
  0.3 s: 0 values (documented); then `connect()`, run 0.3 s: between 3 and 7 values.
- T4 `autoconnect()`: values arrive without `connect()`, count in the same window.
- T5 Values: each value is a `Date` ≥ the time just before `connect()` and ≤ the time after the
  run; consecutive values non-decreasing; mean spacing within 0.03–0.1 s for interval 0.05.
- T6 Mode: a timer published in `.default` mode while the probe runs the main run loop in a
  private mode (`RunLoop.Mode("probe")`) with `run(mode:before:)` for 0.3 s: 0 values; in
  `.common` and run in `.default`: values arrive.
- T7 Demand: a subscriber that requests `.max(2)` once, interval 0.05, run 0.4 s: exactly 2
  values; then request `.max(1)` and run 0.1 s: the third value's date is later than the time of
  that request (dropped fires not kept) or earlier (kept).
- T8 Two subscribers, unlimited, `connect()`: both receive the same dates (equal values, equal
  counts ±1).
- T9 Cancel one of two: after `cancel()` of the first subscriber's cancellable, does the second
  still receive values (OSS: no, the shared subscription stops the timer)?
- T10 Calling `connect()` twice: values do not double (count in a window as T3); are the two
  returned cancellables the same object (`===` after casting to `AnyObject`)?
- T11 Cancel the connection: `connect().cancel()` stops values; `connect()` again afterwards:
  values resume or not.
- T12 Description: the repaired `timer_description` golden records one
  `receive subscription:` line, beginning with `x: receive subscription: (`.
  The line contains `TimerPublisher.Inner<`, `Combine.Publishers.Print<`, and
  `Combine.Subscribers.Sink<Foundation.Date, Swift.Never>`. The golden also
  records the presence of a private-context address. It compares the presence
  of the address without recording its digits or the surrounding line.
- T13 Interval 0 and negative: `Timer.publish(every: 0, ...)` with `prefix(5)`, run 0.2 s: 5
  values arrive (clamped to a small positive interval) or none.
- T14 Completion: none within the probe (Failure is `Never`; `prefix` supplies the only finish).

### RunLoop scheduler (R)

- R1 `RunLoop.SchedulerTimeType(d).date == d` for `d = Date(timeIntervalSinceReferenceDate: 1000)`.
- R2 `distance(to:)` from 1000 to 1002.5 gives a stride whose `timeInterval` is 2.5; reverse
  gives -2.5; `advanced(by: 1.5)` gives date 1001.5.
- R3 `Stride(-2).magnitude`: -2.0 (OSS) or 2.0; `Stride(-2).timeInterval`: -2.0.
- R4 Conversions: `.seconds(3)`, `.seconds(0.25)`, `.milliseconds(1500)`, `.microseconds(3)`,
  `.nanoseconds(3)` give `timeInterval` 3.0, 0.25, 1.5, 3e-06, 3e-09 (exact `Double` results of
  the divisions; print with `%.17g`).
- R5 Literals: `let s: Stride = 2` and `= 0.5` give 2.0 and 0.5.
- R6 `init(exactly:)`: from `3` gives 3.0; from `Int.max` nil (no exact `Double`) or a value; from
  `UInt64.max` nil or a value; from `Int64(1 << 53) + 1` nil or a value.
- R7 Arithmetic: `Stride(2) * Stride(3)` is 6.0; `+`, `-`, `+=`, `-=`, `*=` on 2 and 3; prefix
  `-Stride(2)` is -2.0; `Stride.zero` is 0.0.
- R8 Comparison: `Stride(-1) < Stride(0)` true; `Stride(1) == Stride(1.0)` true;
  `SchedulerTimeType` at 1000 < at 1001 true.
- R9 Coding: `JSONEncoder` with `.sortedKeys` of `SchedulerTimeType(Date(timeIntervalSinceReferenceDate: 1000))`
  gives `{"date":1000}` (synthesized key) or another shape; of `Stride(2.5)` gives
  `{"magnitude":2.5}` or `2.5`; decoding each back gives an equal value.
- R10 Hashing: equal times have equal `hashValue` (relation only).
- R11 `now`: `RunLoop.main.now.date` lies between `Date()` read before and after.
- R12 `minimumTolerance.timeInterval` is 0.0.
- R13 `schedule(options: nil)` on `RunLoop.main` from the main thread: the action has not run when
  the call returns; it has run after `RunLoop.main.run(until: now + 0.05)`.
- R14 Mode of `schedule(options:)`: run the main run loop only in a private mode for 0.05 s:
  does it run outside default mode? R25 tests common-mode membership separately.
- R15 `schedule(after: now - 1, tolerance: 0, options: nil)`: not run on return; run after a
  0.05 s turn. `schedule(after: now + 0.2, ...)`: not run after 0.1 s, run after 0.3 s.
- R16 Repeating: `schedule(after: now + 0.05, interval: 0.05, ...)`, run 0.4 s: between 4 and 8
  calls; after `cancel()` no further call in another 0.2 s.
- R17 Repeating in a private mode: no call while the loop runs only in that mode (OSS adds in
  default mode).
- R18 `receive(on: RunLoop.main)`: `Just(1).receive(on: RunLoop.main).sink` delivers nothing
  before the call chain returns and delivers value then finished after a 0.05 s turn.
- R19 `subscribe(on: RunLoop.main)`: the subscription (seen through `handleEvents`) happens only
  after a run-loop turn.
- R20 `debounce(for: .milliseconds(100), scheduler: RunLoop.main)` of three subject sends 20 ms
  apart delivers only the last, about 100 ms after it (bounds 80–300 ms).
- R21 `Stride.seconds(Double.infinity).timeInterval` is `inf` (no trap expected from OSS).
- R22 `Stride(exactly: -5)` gives -5.0.
- R23 `distance(to:)` between `Date.distantPast` and `Date.distantFuture` is finite (prints the
  number).
- R24 `SchedulerTimeType` `<` uses dates: 1000 vs 1000 false both ways; `==` true.
- R25 Immediate, dated, and repeating schedules each run first in a custom mode registered
  with `CFRunLoopAddCommonMode`, then in default mode. Does the action run in the custom
  mode, or only by the default-mode turn? The goldens of `run_loop_immediate_common_mode`,
  `run_loop_dated_common_mode`, and `run_loop_repeating_common_mode` each record `false`
  for a run in the custom common mode and `true` for a run by the end of the default-mode
  turn.
  https://developer.apple.com/documentation/corefoundation/cfrunloopaddcommonmode(_:_:)
  The target build reports `no such module 'CoreFoundation'` for these probes.
  Foundation can attach a timer to the common set, but it has no public API to add
  a custom mode to that set. The probes need CoreFoundation support on the target
  to exercise the same common-mode setup as the oracle. Running an ordinary
  private mode tests delivery outside default mode without testing membership in
  the common set. R14 and R17 already cover that case. The three probes stay as they are,
  unskipped and failing to compile on the target; `docs/known-gaps.md` names them with the
  missing `CoreFoundation` module.

### OperationQueue scheduler (Q)

- Q1 The time and stride types answer R1 to R9, R21 and R22 the same way with
  `OperationQueue.SchedulerTimeType` (one probe each for R2, R3, R4, R6, R9).
- Q2 `now` and `minimumTolerance` as R11, R12 (with any queue).
- Q3 `schedule(options:)` on `OperationQueue()`: `operationCount` right after the call is 1 (an
  operation was added) or 0; after `waitUntilAllOperationsAreFinished()` the action has run.
- Q4 The operation's class: `queue.operations.first` is a `BlockOperation` (`is BlockOperation`)
  or another `Operation`.
- Q5 `schedule(after: now + 0.2, ...)` on a fresh queue: `operationCount` right after the call
  (1 or 0); action not run after 0.1 s, run after 0.4 s (wait with a semaphore of bounded time).
- Q6 Repeating on a queue, `after: now, interval: 0.1`, wait 0.55 s: the action ran once (OSS:
  one operation ready at date + interval) or between 4 and 6 times.
- Q7 Repeating's first run: in Q6, the time of the first run is ≥ 0.1 s after the call (OSS) or
  close to 0.
- Q8 Cancelling the repeating's cancellable before it runs: the action never runs; the operation
  in `operations` reports `isCancelled` true.
- Q9 On `OperationQueue.main`: `schedule(options:)` from the main thread does not run before the
  call returns; it runs on the main thread after a 0.05 s run-loop turn.
- Q10 `receive(on: OperationQueue.main)` delivers on the main thread after a turn, as R18.
- Q11 With `maxConcurrentOperationCount = 1` and `isSuspended = true`, a scheduled action does not
  run until `isSuspended = false`.
- Q12 A past date (`now - 1`): the action runs promptly (within 0.2 s).
- Q13 Repeating intervals of zero, minus one second, NaN, and both infinities: record
  whether zero, one, or at least two actions arrive within 0.2 s, or the call ends the
  process. The five `operation_repeat_interval_*` goldens record two deliveries (the
  observation cap) for zero, a negative interval, and negative infinity, and one
  delivery for NaN and positive infinity.
- Q14 Repeating with a 40 ms interval on a suspended queue: after several deadlines,
  `operation_repeat_suspended` records that multiple operations do not accumulate
  before the queue resumes.
- Q15 With concurrency set to two and a 40 ms interval, `operation_repeat_overlap`
  records that the first action starts and that a second action does not start
  during the 250 ms observation window while the first is blocked. The target
  keeps one operation outstanding per repeating schedule.

### DispatchQueue scheduler (D)

Inputs use `DispatchTime(uptimeNanoseconds:)` with multiples of 1 000 000 000 so that conversion
to the host's tick unit and back is exact on every simulator host.

- D1 `SchedulerTimeType(t).dispatchTime == t`.
- D2 Distance from `uptimeNanoseconds` 1e9 to 3e9: stride `magnitude` 2 000 000 000 and
  `timeInterval == .nanoseconds(2000000000)`; reverse gives -2 000 000 000.
- D3 `advanced(by: .seconds(1))` from 1e9 gives `uptimeNanoseconds` 2e9.
- D4 Literals: `let s: Stride = 2` gives magnitude 2 000 000 000; `= 1.5` gives 1 500 000 000.
- D5 `init(exactly: 7)`: magnitude 7 (nanoseconds, OSS) or 7 000 000 000; `init(exactly: UInt64.max)` nil.
- D6 Conversions: `.seconds(2)`, `.seconds(0.5)`, `.milliseconds(3)`, `.microseconds(3)`,
  `.nanoseconds(3)` give magnitudes 2e9, 5e8, 3e6, 3e3, 3.
- D7 Overflow: `.seconds(10_000_000_000)` gives `Int.max` (clamped) or ends the process;
  `.seconds(-10_000_000_000)` gives `Int.min` or ends it; `.milliseconds(Int.max)` likewise.
  Each on its own probe, since a trap ends it.
- D8 `Stride.seconds(Double.nan)` and `.seconds(1e300)`: end the process (conversion of a
  non-representable `Double` to `Int`) or a value. Each on its own probe.
- D9 `*`: `.seconds(1) * .seconds(2)` magnitude 2e18 (product of nanoseconds) or another number;
  `.nanoseconds(3) * .nanoseconds(4)` magnitude 12.
- D10 Coding: `JSONEncoder` of `SchedulerTimeType(DispatchTime(uptimeNanoseconds: 1_000_000_000))`
  gives `1000000000` (one number) or a keyed object; of `Stride(.seconds(1))` gives
  `{"magnitude":1000000000}` or another shape; decoding back gives an equal value.
- D11 `Stride(.never)`: magnitude `Int.max`.
- D12 `now.dispatchTime` lies between `DispatchTime.now()` read before and after.
- D13 `minimumTolerance.magnitude` is 0.
- D14 `schedule(options:)` on a serial queue does not run before the call returns; it runs on that
  queue (a `DispatchSpecificKey` value set on the queue is seen in the action).
- D15 Options with a group: `schedule(options: .init(group: g))`, then `g.wait(timeout: .now() + 1)`
  is `.success` and the action has run; without the group in the options, `g.wait` on an empty
  group returns at once.
- D16 `SchedulerOptions()` defaults: `qos == .unspecified`, `flags == []`, `group == nil`.
- D17 `schedule(after: now + 0.2s)`: not run at 0.1 s, run by 0.4 s.
- D18 Repeating `after: now, interval: .milliseconds(50)`, wait 0.4 s: between 5 and 9 calls;
  after `cancel()` none for 0.2 s.
- D19 `receive(on: DispatchQueue.main)`: `Just(1).receive(on: DispatchQueue.main).sink` does not
  deliver synchronously on the main thread and delivers after a run-loop turn.
- D20 `DispatchQueue.SchedulerTimeType` `<` and `==` follow the raw time order (1e9 < 2e9 true).
- D21 `Stride.seconds(Double)` with each infinity: record the integer magnitude if
  conversion returns. `dispatch_stride_positive_infinity` records Int.max and
  `dispatch_stride_negative_infinity` records Int.min.
- D22 `Stride(exactly:)` with signed integers of ±10 billion, which fit in Int but
  overflow if converted to nanoseconds: `dispatch_exact_scaled_overflow_positive`
  and `dispatch_exact_scaled_overflow_negative` both record nil.
- D23 Repeating intervals constructed from zero, minus one second, NaN, and both
  infinities: use Q13's delivery observation. D21 separately observes the stride
  conversion for each infinity, and D8 observes conversion of NaN.
- D24 Schedule with a minus-one-nanosecond interval on a fresh serial queue,
  a deadline 20 ms ahead, zero tolerance and nil options. If the call returns,
  record whether any action runs within 0.2 s.
  `dispatch_repeat_interval_zero` and `dispatch_repeat_interval_one_nanosecond`
  reach the cap of two deliveries, and `dispatch_repeat_interval_positive_infinity`
  records one delivery. The other inputs ended the process as described below.
- D25 Repeating scheduling with `.nanoseconds(-2)` ended the simulator process
  with the D24 setup. `dispatch_stride_minus_two_nanoseconds` records the
  magnitude of that stride before scheduling.

### Key-value observing publisher (K)

The observed class is an `NSObject` subclass with `@objc dynamic var value: Int`.

- K1 Default options: `obj.publisher(for: \.value).sink` receives the current value at once, then
  each change: setting 1 → 2 → 3 from 0 gives `[0, 1, 2, 3]`.
- K2 `options: []`: `[1, 2, 3]`; `options: [.new]`: `[1, 2, 3]`; `options: [.initial]`:
  `[0, 1, 2, 3]` or `[0]`.
- K3 `options: [.prior]`: one change 0 → 1 gives `[0, 1]` (the value read at the prior callback
  and after) or `[1]` or `[1, 1]`.
- K4 Kept initial: a subscriber that requests nothing, then the value changes 0 → 5, then it
  requests `.max(1)`: receives `[0]` (kept initial), `[5]`, or nothing.
- K5 Lost unit: options `[.new]`, a subscriber that requests `.max(2)` in
  `receive(subscription:)` and returns `.none`; three changes: received count 1 (OSS: the request
  that finds no kept value subtracts one) or 2.
- K6 Changes without demand are dropped: requests `.max(1)` with options `[]`, three changes, then
  `.max(1)`, one change: `[1, 4]` or another list.
- K7 `didChange()`: with default options and two changes, the sink is called 3 times.
- K8 Cancel: no element after `cancel()`; the object can be observed again afterwards.
- K9 Synchrony and thread: after the setter returns the sink has run; a change on a background
  thread runs the sink on that thread.
- K10 Description: `.print` shows the subscription as `(KVOSubscription)` or another text.
- K11 Retention: the publisher keeps its object alive (a weak reference stays non-nil while only
  the publisher value holds the object) — and while only a subscription holds it.
- K12 Equality: same object, same key path, same options → equal; other options or another
  instance → unequal.
- K13 Properties: `publisher(for: \.value).options == [.initial, .new]`; `keyPath == \.value`;
  `object === obj`.
- K14 Two subscribers to one publisher value each get their own observation: both receive every
  change.

### Coders (C)

- C1 `JSONEncoder` used where a `TopLevelEncoder` is required builds; its `Output` is `Data`
  (`String(describing: E.Output.self)` in a generic function gives `Data`).
- C2 `JSONDecoder` as `TopLevelDecoder`: `Input` is `Data`.
- C3 `PropertyListEncoder` and C4 `PropertyListDecoder` likewise (`Data`).
- C5 `Just(Point(x: 1, y: 2)).encode(encoder: encoder)` with `.sortedKeys` gives the same bytes as
  `encoder.encode`; `.decode(type: Point.self, decoder: JSONDecoder())` of those bytes gives the
  value; malformed bytes give a failure whose error is a `DecodingError.dataCorrupted`.
- C6 `PropertyListEncoder` with `outputFormat = .xml` through `encode(encoder:)` gives the XML
  text the encoder gives directly.

### Module placement (M)

- M1 Compile probes with only `import Combine` and `import Dispatch` (no Foundation): does
  `DispatchQueue.main` serve as a `Scheduler` (`Just(1).receive(on: DispatchQueue.main)`)? With only
  `import Combine`? With only `import Foundation`?
- M2 With only `import Foundation` (no `import Combine`): do `NotificationCenter.default.publisher`,
  `Timer.publish`, `RunLoop.main` as a scheduler, and `JSONEncoder` as `TopLevelEncoder` compile?
  With only `import Combine`?

## Oracle results

The pinned simulator compiler resolved the Foundation integration members on imported
Foundation types with Foundation alone in the notification, timer, and run loop probes.
With Combine alone, the compiler could not resolve those Foundation type names, JSONEncoder,
or DispatchQueue. Foundation alone resolved DispatchQueue and its minimum tolerance, but
did not put the TopLevelEncoder protocol name in scope. With Combine and Dispatch imported,
the DispatchQueue scheduler probe compiled. The repaired compile probes use the imports
needed for their positive checks. These results come from the FoundationIntegration oracle
compile probes.

The same compiler rejected a Sendable requirement on DispatchQueue scheduler stride and
rejected constructing timer options with an empty initializer. The direct timer initializer
probe now supplies nil for options and still checks the explicit tolerance.

### Runtime results

Probe names below are relative to `Combine/FoundationIntegration`.

- Notification fields and equality follow N1–N2 (`notification_fields`, `notification_equality`).
  The filter delivers only the matching sender, and a nil filter delivers all three posts
  (`notification_sender_filter`). Demand is debited for each delivered post, returned demand is
  credited, and posts without demand are dropped (`notification_initial_demand`,
  `notification_dropped_demand`, `notification_returned_demand`). Delivery is synchronous on
  the posting thread (`notification_synchronous_post`, `notification_posting_thread`).
  Cancellation removes the subscription and leaves other observers registered
  (`notification_cancel`, `notification_other_observers`). Each subscriber receives its own
  subscription and delivery (`notification_subscriber_logs`). The description reads
  “NotificationCenter Observer”, and the completion callback did not run
  (`notification_description`, `notification_completion`).
- The timer factory drops explicit tolerance while the direct initializer keeps it
  (`timer_factory_tolerance`, `timer_factory_fields`, `timer_initializer_fields`). Manual
  connection and autoconnection both start delivery (`timer_connect_required`,
  `timer_autoconnect`). The timer dates were within the run window, nondecreasing, and
  spaced an average of 0.03 to 0.1 seconds apart (`timer_date_values`).
  The timer uses the requested mode (`timer_mode`, `timer_common_mode`). Demand gates delivery
  and a new request receives a later fire (`timer_demand`). Both subscribers receive the same
  dates and cancellation of one leaves the other active (`timer_two_subscribers`,
  `timer_cancel_subscriber`). Two connections have distinct identities and both deliver
  (`timer_connect_twice`). Cancelling the connection stops delivery and reconnecting does not
  restore the former subscribers (`timer_reconnect`). These observations supersede the older
  OSS shared-subscription behavior. Zero and negative intervals both delivered all five
  requested values (`timer_zero_interval`, `timer_negative_interval`), and cancellation did
  not complete the subscriber (`timer_completion`). The repaired `timer_description` golden
  records exactly one `receive subscription:` line, with the `x: receive subscription: (`
  prefix, the `TimerPublisher.Inner<`, `Combine.Publishers.Print<` and
  `Combine.Subscribers.Sink<Foundation.Date, Swift.Never>` type names, and a private-context
  address (`unknown context at $` followed by hex digits) whose digits differ per process and
  are not recorded (T12).
- RunLoop date and stride follow R1–R12 and R21–R24 in the corresponding `run_loop_*` probes.
  In particular, `run_loop_exact` rejects integers that cannot convert exactly to Double,
  including Int.max, contradicting the documentation's Int conversion criterion.
  `run_loop_coding` records the keys `date` and `magnitude`. Actions ran on a subsequent
  turn in default mode and did not run in the private mode the probes created
  (`run_loop_immediate_schedule`, `run_loop_immediate_mode`, `run_loop_repeating_mode`). The dated, repeating, and operator behavior is recorded by
  `run_loop_dated_past`, `run_loop_dated_future`, `run_loop_repeating_cancel`,
  `run_loop_receive_on`, `run_loop_subscribe_on`, and `run_loop_debounce`.
- OperationQueue matches the RunLoop value types (`operation_date`, `operation_distance`,
  `operation_magnitude`, `operation_units`, `operation_literals`, `operation_exact`,
  `operation_negative_exact`, `operation_infinity`, `operation_coding`,
  `operation_arithmetic`, `operation_ordering`). Now and minimum tolerance follow Q2
  (`operation_now`, `operation_tolerance`). Immediate scheduling enqueues a BlockOperation
  (`operation_enqueue`, `operation_operation_class`). A future operation is pending before
  its deadline, and a past deadline runs promptly (`operation_dated_future`,
  `operation_dated_past`). Repeating schedules deliver multiple times and, with a 100 ms
  interval, the first delivery took less than 95 ms, superseding the older OSS
  (`operation_repeating`, `operation_repeating_first`). Cancelling a pending repeat marks its
  operation cancelled (`operation_cancel_repeating`). Main-queue and suspension behavior are
  recorded by `operation_main_schedule`, `operation_receive_on`, and `operation_suspended`.
- DispatchQueue time and unit conversions follow D1–D4 and D6 (`dispatch_time`,
  `dispatch_distance`, `dispatch_advance`, `dispatch_literals`, `dispatch_units`).
  The exact initializer reads seconds, with 7 producing 7 billion nanoseconds, and rejects
  UInt64.max (`dispatch_exact`). Scaling saturates in the recorded integer overflow cases
  (`dispatch_positive_overflow`, `dispatch_negative_overflow`, `dispatch_millisecond_overflow`).
  NaN produces Int.min and a large positive Double produces Int.max (`dispatch_nan`,
  `dispatch_large_double`). Multiplication scales back to nanoseconds from seconds, including
  2 billion for one second times two and zero for three times four nanoseconds
  (`dispatch_multiply`, `dispatch_arithmetic`). The old OSS differs for both the exact
  initializer and product. The encoded time is a single uptime value and the stride key is
  `_nanoseconds` (`dispatch_coding`). `.never` produces Int.max (`dispatch_never`).
  Clock, tolerance, ordering, context, options, group and deadline behavior follow D12–D20
  (`dispatch_now`, `dispatch_tolerance`, `dispatch_compare`, `dispatch_queue_context`,
  `dispatch_options`, `dispatch_options_fields`, `dispatch_group`, `dispatch_dated_future`,
  `dispatch_repeat_cancel`, `dispatch_receive_on`).
- KVO emits the current value on every callback, including prior callbacks and observations
  without .new (`kvo_defaults`, `kvo_empty_options`, `kvo_new_option`, `kvo_initial_option`,
  `kvo_prior_option`). It retains the initial value for later demand, but a request with no
  saved value spends one unit, producing [1] in K5 and [] in K6 (`kvo_retained_initial`,
  `kvo_request_unit`, `kvo_dropped_changes`). Delivery is synchronous on the setter's thread
  (`kvo_setter_thread`, `kvo_synchronous_setter`). Mapping, cancellation, description,
  equality, properties and multiple subscribers follow K7–K10 and K12–K14
  (`kvo_did_change`, `kvo_cancel`, `kvo_description`, `kvo_equality`, `kvo_properties`,
  `kvo_two_subscribers`). The publisher retains the object, but the subscription alone does
  not (`kvo_publisher_retention`, `kvo_subscription_retention`).
- The coder associated types are Data. Publisher operators use the same encoders and decoders,
  including their failure paths (`json_encoder_*`, `json_decoder_*`, `plist_encoder_*`,
  `plist_decoder_*`).

## Ended the process

- D23. The simulator process ended during the repeating
  `schedule(after:interval:tolerance:options:_:)` probe on a fresh serial
  `DispatchQueue`, with a deadline 20 ms ahead, zero tolerance and nil options.
  The three inputs were strides built with `.seconds(-1)`, `.seconds(Double.nan)`,
  and `.seconds(-Double.infinity)`. The last two conversions return `Int.min`
  in `dispatch_nan` and `dispatch_stride_negative_infinity`. The new
  `dispatch_stride_negative_interval` stops at construction of the finite negative
  stride. A zero interval delivered twice in `dispatch_repeat_interval_zero`.
  The adjacent positive input is tested by `dispatch_repeat_interval_one_nanosecond`.
- D24. The simulator process also ended when the same serial queue and scheduling
  options received an interval constructed by `.nanoseconds(-1)`. The adjacent
  zero interval returned and delivered twice, and the one-nanosecond interval
  has its own golden. `dispatch_stride_minus_one_nanosecond` records the stride's
  magnitude as −1 without making the scheduling call.
- D25. The simulator process also ended during
  `schedule(after:interval:tolerance:options:_:)` on a fresh serial
  `DispatchQueue` with an interval of `.nanoseconds(-2)`, a deadline 20 ms ahead,
  zero tolerance and nil options. The oracle reported a crash and produced no
  golden. D24 records the adjacent −1 ns crash and the zero and +1 ns delivery
  observations.

Nashi requires a nonnegative stride magnitude when scheduling a repeating DispatchQueue
action. This uses the sign boundary observed in D23–D25 as the precondition for a repeat
duration. The oracle observations cover the listed inputs. Zero remains valid, and negative
strides remain valid for time arithmetic.

## Not probed

- Whether concurrent subscriptions serialize into the same order on multiple posting threads.
  Simultaneous sends from two threads to two subscribers would distinguish ordering guarantees.
- Subscription mirror children, observable via `Mirror(reflecting: subscription)`.
- RunLoop repeating delivery after missing several due dates. Block the run-loop thread for
  more than two intervals, then count deliveries before the next interval.
- URLSession.dataTaskPublisher is covered by the separate backlog item.

## Target results

`make conform FILTER=Combine/FoundationIntegration` reported 176 of 179 public probes
passing on the Nashi target, with 9 of 9 regression cases passing. The three R25
probes could not compile because their setup imports CoreFoundation.

- `dispatch_receive_on` passes with the main run loop servicing the Dispatch main queue
  as described by X17 in `docs/spec/Foundation/RunLoop.md`.
- `timer_description` passes against the refreshed golden. The timer and Print
  subscriptions are nested types, so Swift reflection supplies the qualified type
  names and the private-context marker whose presence T12 records.
