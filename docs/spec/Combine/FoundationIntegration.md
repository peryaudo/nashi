<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/FoundationIntegration

Spec memo for the parts of Combine that Foundation (and Dispatch) supply: the publisher of a
notification center, the timer publisher, `RunLoop`, `OperationQueue` and `DispatchQueue` as
schedulers, the key-value observing publisher, and the conformances of Foundation's JSON and
property-list coders to `TopLevelEncoder` and `TopLevelDecoder` (PROMPT.md §7.6 step 2; BACKLOG
line `Combine/FoundationIntegration`). Every statement is an own-words summary of a cited page or
file; nothing is quoted. "Unspecified: confirm with a probe" items are numbered by part (N, T, R,
Q, D, K, C, M) and each names the inputs and the answers a probe must tell apart. The oracle has
not run for this area: no golden exists, so "Oracle results" is empty and every behavior below is
either documented, read from Apple's OSS, or open.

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

- In: 243 entries of `api-docs/Foundation.json`, all with the area `Foundation/CombineIntegration`
  (see "Where the symbols are listed and declared"): the publisher of a notification center (12),
  the timer publisher (14), the scheduler of `RunLoop` (64) and of `OperationQueue` (64), the
  scheduler of `DispatchQueue` (70), key-value observing (15), and the four coder conformances (4).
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

- Placement follows ADR-0180 Decision (4): an entry goes into the api-docs file of the Nashi
  module under `Sources/` that declares the symbol; where the documentation page is under a
  framework Nashi has no module for, the entry still goes into that file, and this memo cites the
  page under its own framework (the [DQ], [DQT], [DQO], [KVOP] and [KVOpub] URLs above). Should a
  `Dispatch` or Objective-C module be made later, the item that makes it moves those entries.
  The documentation places these under Foundation (notification, timer, run loop, operation
  queue, coders), Dispatch ([DQ], [DQT], [DQO]: module "Dispatch") and the Objective-C runtime
  ([KVOP], [KVOpub]: module "Objective-C Runtime", the method's page naming Foundation as the
  extending module). Nashi has no module of its own for Dispatch or for the Objective-C runtime's
  Swift API: `Sources/` holds `Combine`, `Foundation`, `UIKit`, and the runtime layers, and
  `tools/lint-integrity` takes the public names of a directory `Sources/<M>` from
  `api-docs/<M>.json` alone. `api-docs/Foundation.json` already lists symbols whose pages are under
  `objectivec`, `swift`, `corefoundation` and `kernel`. So all 243 entries are in
  `api-docs/Foundation.json`, each with the URL of its own documentation page (or of the OSS file
  where no page exists), and their declarations are in `Sources/Foundation/CombineIntegration/`.
  Nothing is added to `api-docs/Combine.json`.
- The api-docs area of every entry is `Foundation/CombineIntegration`, because a Foundation entry's
  area must begin with `Foundation/` (`tools/api-coverage`). This memo is the memo of that area;
  `docs/spec/Foundation/CombineIntegration.md` points here. The probes of the item are under
  `Combine/FoundationIntegration`; a `compileProbe` may name them.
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
- T12 Description: `.print` shows the subscription as `(Timer)` or other; record the line.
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
  ran (common modes) or not (default mode only).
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

## Not probed

- Whether the timer publisher, notification publisher and KVO publisher behave the same when
  subscribed from several threads at once (needs a stress probe; no inputs bound it).
- The `customMirror` children of the three subscriptions (OSS lists center/name/object/demand,
  downstream/interval/tolerance, observation/demand); a probe would print `Mirror(reflecting:)`
  children labels of the subscription received in a custom subscriber.
- `URLSession.dataTaskPublisher` (out of scope, see Scope).
- The run loop's `schedule(after:interval:)` when the run loop is not running at the date (fires
  late or are coalesced): needs a probe that blocks the main thread for longer than two intervals
  and counts calls afterwards.

## Implementation notes for Nashi

- The declarations are in `Sources/Foundation/CombineIntegration/` (seven files), each body a
  `nashiUnimplemented` trap; Nashi's Foundation already imports Combine
  (`Sources/Foundation/CombineAliases/`) and re-exports Dispatch. The implementer makes the
  framework build compile the new directory for the target and lists the area in
  `conformance/TARGET_AREAS.txt` if the flow requires it.
- Where an answer of M1/M2 shows a part comes from another import on Apple's side, the declaration
  moves to the module that provides it.
