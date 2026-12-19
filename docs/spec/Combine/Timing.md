<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Timing

Spec memo for the five operators of `Publisher` that the documentation groups as controlling
timing (`debounce(for:scheduler:options:)`, `throttle(for:scheduler:latest:)`,
`delay(for:tolerance:scheduler:options:)`, `timeout(_:scheduler:options:customError:)`,
`measureInterval(using:options:)`) and the publishers they return (`Publishers.Debounce`,
`Publishers.Throttle`, `Publishers.Delay`, `Publishers.Timeout`, `Publishers.MeasureInterval`)
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item states the inputs that make
the open answers differ and the value that tells them apart.

The oracle ran for this area in cycle 33. The items under "Unspecified" are kept as they were
asked; the answers the goldens give, and the public probe that shows each, are in "Answers from
the oracle run" below.

The cases B1 to B4 under "Ended the process" were added in cycle 48 and ran on the oracle in that
cycle; the cases keep what was expected when they were asked, and "Answers of B1 to B4" there
gives what the goldens show.

## Sources

Fetched 2026-11-28, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [debounce] | https://developer.apple.com/documentation/combine/publisher/debounce(for:scheduler:options:) |
| [throttle] | https://developer.apple.com/documentation/combine/publisher/throttle(for:scheduler:latest:) |
| [delay] | https://developer.apple.com/documentation/combine/publisher/delay(for:tolerance:scheduler:options:) |
| [timeout] | https://developer.apple.com/documentation/combine/publisher/timeout(_:scheduler:options:customerror:) |
| [measure] | https://developer.apple.com/documentation/combine/publisher/measureinterval(using:options:) |
| [Debounce] | https://developer.apple.com/documentation/combine/publishers/debounce and its member pages `init(upstream:duetime:scheduler:options:)`, `output`, `failure`, `upstream`, `duetime`, `scheduler`, `options` |
| [Throttle] | https://developer.apple.com/documentation/combine/publishers/throttle and its member pages `init(upstream:interval:scheduler:latest:)`, `output`, `failure`, `upstream`, `interval`, `scheduler`, `latest` |
| [Delay] | https://developer.apple.com/documentation/combine/publishers/delay and its member pages `init(upstream:interval:tolerance:scheduler:options:)`, `output`, `failure`, `upstream`, `interval`, `tolerance`, `scheduler`, `options` |
| [Timeout] | https://developer.apple.com/documentation/combine/publishers/timeout and its member pages `init(upstream:interval:scheduler:options:customerror:)`, `output`, `failure`, `upstream`, `interval`, `scheduler`, `options`, `customerror` |
| [MeasureInterval] | https://developer.apple.com/documentation/combine/publishers/measureinterval and its member pages `init(upstream:scheduler:)`, `output`, `failure`, `upstream`, `scheduler` |
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (only the list of the topic "Controlling timing", which names the five operators and no other) |
| [Processing] | https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers (the list of buffering and timing operators under back pressure) |
| [Article] | https://developer.apple.com/documentation/combine/receiving-and-handling-events-with-combine (the one paragraph on `debounce`) |

Requests that answered 404, so that no page exists for the name: `receive(subscriber:)` under each
of `publishers/debounce`, `publishers/throttle`, `publishers/delay`, `publishers/timeout`, and
`publishers/measureinterval`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Cancellable`, and
`Subscribers.Demand` rest on `docs/spec/Combine/Protocols.md`; about `sink` and `Just` on
`docs/spec/Combine/Sink.md`; about `PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about
`Scheduler`, `SchedulerTimeIntervalConvertible`, and `ImmediateScheduler` on
`docs/spec/Combine/Schedulers.md`. What earlier oracle runs recorded of calls that end the process
(a request for no elements, an element before the subscription, a demand below zero, arithmetic of
`ImmediateScheduler`'s stride outside the range of `Int`) is in the sections "Ended the process"
and "Not probed" of those memos; the items below that come near such a call say so.

## Scope

- In: the 55 entries `api-docs/Combine.json` lists under the area `Combine/Timing`: 5 structures,
  5 conformances, 10 type aliases, 20 properties, 5 initializers, and 10 methods (the five
  operators and `receive(subscriber:)` of each publisher).
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out of the original baseline: `collect(_:options:)` by time and `Publishers.TimeGroupingStrategy` (see the additional observations below); `Timer` publishers;
  `buffer(size:prefetch:whenFull:)`; the schedulers of Foundation and Dispatch (`RunLoop`,
  `DispatchQueue`, `OperationQueue`). Every example of the five operator pages uses one of those
  schedulers, a `Timer`, or the current date; nothing here depends on them, and the outputs the
  examples print are used only as the pages' account of the order of events.

### The declarations

The five operators, each an instance method of `Publisher` generic over `S`, a `Scheduler`:

| Page | Parameters, in order | Defaults | Result type |
|---|---|---|---|
| [debounce] | `for dueTime: S.SchedulerTimeType.Stride`, `scheduler: S`, `options: S.SchedulerOptions?` | `options` is `nil` | `Publishers.Debounce<Self, S>` |
| [throttle] | `for interval: S.SchedulerTimeType.Stride`, `scheduler: S`, `latest: Bool` | none | `Publishers.Throttle<Self, S>` |
| [delay] | `for interval: S.SchedulerTimeType.Stride`, `tolerance: S.SchedulerTimeType.Stride?`, `scheduler: S`, `options: S.SchedulerOptions?` | `tolerance` and `options` are `nil` | `Publishers.Delay<Self, S>` |
| [timeout] | unlabelled `interval: S.SchedulerTimeType.Stride`, `scheduler: S`, `options: S.SchedulerOptions?`, `customError: (() -> Self.Failure)?` | `options` and `customError` are `nil` | `Publishers.Timeout<Self, S>` |
| [measure] | `using scheduler: S`, `options: S.SchedulerOptions?` | `options` is `nil` | `Publishers.MeasureInterval<Self, S>` |

The five publishers. Each is a structure nested in `Publishers` with the generic parameters
`Upstream`, a publisher, and `Context`, a scheduler; each lists `Publisher` as its only
conformance, whatever the upstream and the scheduler. "Stride" stands for
`Context.SchedulerTimeType.Stride` and "Options?" for `Context.SchedulerOptions?`.

| Type | `Output` | `Failure` | Stored properties, all `let` | Initializer |
|---|---|---|---|---|
| `Publishers.Debounce` | the upstream's | the upstream's | `upstream`, `dueTime` (Stride), `scheduler`, `options` (Options?) | `init(upstream:dueTime:scheduler:options:)`, no default value |
| `Publishers.Throttle` | the upstream's | the upstream's | `upstream`, `interval` (Stride), `scheduler`, `latest` (`Bool`) | `init(upstream:interval:scheduler:latest:)`, no default value |
| `Publishers.Delay` | the upstream's | the upstream's | `upstream`, `interval` (Stride), `tolerance` (Stride, not optional), `scheduler`, `options` (Options?) | `init(upstream:interval:tolerance:scheduler:options:)`; `tolerance` is not optional here; `options` has the default `nil` |
| `Publishers.Timeout` | the upstream's | the upstream's | `upstream`, `interval` (Stride), `scheduler`, `options` (Options?), `customError` (an optional closure without parameters that returns the publisher's `Failure`) | `init(upstream:interval:scheduler:options:customError:)`, no default value |
| `Publishers.MeasureInterval` | Stride | the upstream's | `upstream`, `scheduler` | `init(upstream:scheduler:)` |

What follows from the types alone, and a compile probe can show:
- For any publisher `p` and scheduler `s` the five calls `p.debounce(for: d, scheduler: s)`,
  `p.throttle(for: d, scheduler: s, latest: true)`, `p.delay(for: d, scheduler: s)`,
  `p.timeout(d, scheduler: s)`, and `p.measureInterval(using: s)` build and have the result types
  of the first table, with `Self` the type of `p` and `S` the type of `s`.
- The length of time is a stride of the scheduler's time type, so it can be written with the five
  conversions of `SchedulerTimeIntervalConvertible` (`.seconds(2)`, `.milliseconds(500)`); for
  `ImmediateScheduler` it can be written as an integer or a floating-point literal.
- `throttle` takes no options and has no default for `latest`; `Publishers.Throttle` has no
  `options` property.
- `measureInterval` takes options, but `Publishers.MeasureInterval` has neither a parameter of
  its initializer nor a property for them.
- The `tolerance` of the operator `delay` is optional with the default `nil`; the parameter of
  the initializer and the property are not optional.
- Of the five initializers only that of `Publishers.Delay` has a default value (`options`); the
  call `Publishers.Delay(upstream: p, interval: d, tolerance: d, scheduler: s)` builds.
- `Publishers.MeasureInterval<P, S>.Output` is `S.SchedulerTimeType.Stride`, so a subscriber of
  it has that stride as its `Input`; for the four others `Output` is `P.Output`. `Failure` is
  `P.Failure` for all five.
- `customError` of the operator is spelled with `Self.Failure`, and the parameter and the
  property of `Publishers.Timeout` with the publisher's own `Failure`; both are the upstream's
  failure type. For an upstream that cannot fail the closure type is `(() -> Never)?`.
- For `ImmediateScheduler` the options are `Never?`, so the only value that can be passed is
  `nil`.

### Decisions taken from the pages

- `receive(subscriber:)` of the five publishers has no page; the entries cite the requirement of
  `Publisher`, with a `where` clause written from the two type aliases (for
  `Publishers.MeasureInterval` the subscriber's `Input` is the stride, not the upstream's
  output).
- No conformance other than `Publisher` is declared for the five publishers, and no `Sendable`:
  no page lists one.
- Each publisher is declared in a file of its own, `Sources/Combine/Publishers<Name>.swift`,
  together with its operator. The five operators, the five initializers, and the five
  `receive(subscriber:)` have the body `nashiUnimplemented("<Type.member>")`; the stored
  properties and the type aliases have no body.
- The default value of `options` in the initializer of `Publishers.Delay` is declared because
  its page shows it, although the four other initializers show none.
- `Publishers.MeasureInterval` gets no stored options: no page gives it one. What the operator
  does with the options it is given is M2.

## Documented behavior

### debounce(for:scheduler:options:) and Publishers.Debounce

- The returned publisher republishes an element only once a given length of time has gone by
  without a further event from the upstream. [debounce], [Debounce]
- It serves to bound how many values reach the downstream and how closely they follow each
  other, for upstreams that send in bursts or in great number. [debounce]
- `dueTime` is how long the publisher waits before it publishes an element; `scheduler` is the
  scheduler on which it delivers elements; `options` customizes that delivery. [debounce],
  [Debounce]
- The example of [debounce] sends six numbered elements through a subject at 0, 0.25, 1, 1.25,
  1.5, and 2 seconds with a due time of half a second, and the downstream receives the second,
  the fifth, and the sixth: an element that is still waiting when the next one arrives is
  discarded, and an element is published once the due time has passed after it with nothing
  newer. In the page's timeline the fifth element (sent at 1.5) is published at 2, the instant at
  which the sixth is sent, and the sixth at 2.5. [debounce]
- It publishes only when the upstream has stopped publishing for the given time. Because it
  limits how many elements the subscriber gets, a subscriber that asks for an unlimited number
  can be attached to it; the page lists it among the ways to apply back pressure without writing
  a subscriber. [Processing]
- It sets a least length of time that must pass before the publisher emits an event, for example
  to wait until a user has stopped typing. [Article]
- `upstream` is the publisher the elements come from; `dueTime`, `scheduler`, and `options` hold
  what the descriptions of the parameters say. `Output` and `Failure` are the upstream's.
  [Debounce]

The pages say nothing of the completion, of a failure, of cancelling, of the demand, of which
method of the scheduler is used and with which date and tolerance, or of what becomes of the
waiting element when the upstream ends: see D1 to D22.

### throttle(for:scheduler:latest:) and Publishers.Throttle

- The returned publisher republishes, for each interval of the given length, either the newest or
  the first element the upstream published in it; the other elements the upstream sent during
  the interval are not republished. [throttle], [Throttle]
- `interval` is the length, in the time system of the scheduler, at which the element to emit is
  looked for and emitted. `scheduler` is the scheduler on which the elements are published.
  `latest` says whether the most recent element is published; when it is `false`, the first
  element received during the interval is. [throttle], [Throttle]
- The example of [throttle] has an upstream that sends every 3 seconds and an interval of 10
  seconds with `latest: true`. Its prose says that the operator delivers the first event and then
  republishes only the latest event in each of the following ten-second intervals. Its listing
  shows five elements entering the operator; the downstream receives the first as soon as it is
  sent, and the next element it is shown to receive is the fifth (sent 12 seconds after the
  first), again directly after it was sent; the second, third, and fourth are not shown as
  received. A reading in which the newest element is emitted when each interval ends would have
  delivered the fourth (sent 9 seconds after the first) before the fifth was sent, which the
  listing does not show: H5 to H9 ask for the rule. [throttle]
- It yields elements at no more than a given rate: of several elements that arrive within one
  interval only the newest or the oldest is sent on. It is listed with `debounce` among the
  operators after which a subscriber may ask for an unlimited number. [Processing]
- `upstream`, `interval`, `scheduler`, and `latest` hold what the initializer was given. `Output`
  and `Failure` are the upstream's. [Throttle]

The operator takes no scheduler options. The pages say nothing of where an interval begins, of
the completion, of a failure, of cancelling, or of the demand: see H1 to H21.

### delay(for:tolerance:scheduler:options:) and Publishers.Delay

- The returned publisher holds back everything the upstream sends to the downstream by the given
  length of time, on the given scheduler. Elements and the completion are delayed; the original
  subscription is not. [delay], [Delay]
- `interval` is how long to delay. `tolerance` is the leeway allowed in delivering a delayed
  event: the publisher may deliver that much sooner or later than the interval says. `scheduler`
  is the scheduler that delivers the delayed events. `options` are options that bear on the
  scheduler's behavior. [delay], [Delay]
- The example of [delay] has an upstream that sends the current date every second and a delay of
  3 seconds: each element reaches the downstream 3 seconds after it was sent, in the order sent,
  and elements sent in the meantime do not wait for earlier ones (the fourth is sent before the
  first is received). The prose of the example speaks of a tolerance of half a second, while its
  code passes no tolerance. [delay]
- `upstream`, `interval`, `tolerance`, `scheduler`, and `options` hold what the descriptions of
  the parameters say; the page of `tolerance` calls it the leeway in firing delayed events.
  `Output` and `Failure` are the upstream's. [Delay]

The pages do not say what tolerance the publisher has when the operator is given none, whether a
failure is delayed like a normal completion, which method of the scheduler is used, or what a
cancellation does to events already held back: see L1 to L20.

### timeout(_:scheduler:options:customError:) and Publishers.Timeout

- The returned publisher ends publishing when the upstream lets more than the given length of
  time go by without producing an element. [timeout], [Timeout]
- `interval` is the longest time the publisher may go without emitting an element, in the time
  system of the scheduler. `scheduler` is the scheduler on which events are delivered. `options`
  customizes the delivery of elements. [timeout], [Timeout]
- `customError` is a closure that is executed when the publisher times out; the failure it
  returns is sent to the subscriber as the reason for the termination. When it is `nil`, the
  publisher completes normally on a timeout; when a closure is given, the upstream is terminated
  at the timeout and the error goes to the downstream. [timeout], [Timeout]
- The example of [timeout] has an interval of 5 seconds and no closure; the upstream sends one
  element after 2 seconds and nothing more. The downstream receives the element at 2 seconds and
  a normal completion at 7 seconds: the time is counted anew from the element, not from the
  subscription. [timeout]
- The description of the result of [timeout] speaks of an interval that passes with no events
  from the upstream, where the summary speaks of elements; the upstream's own completion is the
  only event that is not an element, and T12 and T13 cover it.
- `upstream`, `interval`, `scheduler`, `options`, and `customError` hold what the initializer was
  given. `Output` and `Failure` are the upstream's. [Timeout]

The pages do not say when the first period begins, whether elements and the upstream's completion
pass through the scheduler, how often and when the closure is called, or what happens to the
upstream at a timeout without a closure: see T1 to T24.

### measureInterval(using:options:) and Publishers.MeasureInterval

- The returned publisher measures the time between the events it receives from the upstream and
  emits it: its elements stand for the time between the elements it received. [measure],
  [MeasureInterval]
- `scheduler` is the scheduler used to track the timing of events; the operator reads the
  scheduler's `now` to measure. `options` is described as customizing the delivery of elements.
  [measure]
- The output type is the stride of the scheduler's time type; the failure type is the
  upstream's. [measure], [MeasureInterval]
- The example of [measure] has an upstream that sends every second on the main run loop and
  prints two elements of the result, each a stride close to one second. The listing does not
  show how many elements the upstream had sent when the first was printed. [measure]
- `upstream` is the publisher the elements come from and `scheduler` the scheduler used to track
  timing. [MeasureInterval]

The pages do not say whether the first element of the upstream yields an interval and from which
instant, how the interval is computed, or what the options are used for: see M1 to M16.

## Means of observation

No scheduler of Foundation or Dispatch is used and no time passes: the probe owns the clock.
Everything below except the items that name `ImmediateScheduler` is observed with a scheduler
written in the probe, called "the clock scheduler":

- Its time type is a structure of the probe that wraps an `Int` (ticks) and is `Strideable`; the
  stride is a structure of the probe that wraps an `Int`, is `Comparable` and `SignedNumeric`,
  and conforms to `SchedulerTimeIntervalConvertible` with conversions the probe chooses (they are
  not under test). A standard-library type is not made to conform to a protocol of Combine.
- Its options type is a structure of the probe that holds an `Int`, so that the options one call
  was given can be told from those of another and from `nil`.
- It is a class. `now` is a stored value only the probe changes; it starts at a value that is not
  zero (the items below use 1000) so that a date can be told from a length of time.
  `minimumTolerance` is a fixed stride that is not zero and equals no interval or tolerance a
  probe passes (the items use 7). Both count how often they are read.
- Each of its three required methods appends a record to a log: which method, the options or
  `nil`, the date, the interval and the tolerance where the method has them, and the value of
  `now` at the call. It stores the action without running it. The repeating form returns an
  object of the probe that records each `cancel()`; a cancelled repeating action is marked in the
  store and not removed, so that the probe can still run it.
- The probe drives the stored actions in one of two ways and says which. "Advance to t": the
  actions whose date is not after t are run in the order of their dates, those of one date in the
  order of arrival, `now` being set to each action's date before it runs and to t at the end; an
  action scheduled by a running action is taken into account in the same advance; the one-shot
  form with no date (`schedule(options:_:)`) counts as due at once; a repeating action is run
  once per period that fits and is skipped once cancelled. "By hand": the probe runs one stored
  action it picks, without changing `now`, also before its date, also out of order, also twice,
  also after it was cancelled.
- Everything runs on the thread of the probe. No wall clock is read and nothing sleeps (R20,
  R21).

The upstream is a `PassthroughSubject`, or "the manual upstream": a publisher of the probe that
keeps the subscriber it was given, hands it a subscription of the probe that logs `request(_:)`
and `cancel()`, and lets the probe call the subscriber's three methods directly and record what
`receive(_:)` returns (as the description of the `Subscribers.Demand`). The downstream is a
subscriber of the probe that logs its three methods together with the value of the scheduler's
`now` at each, keeps the subscription, requests only when the probe tells it to, and returns from
`receive(_:)` the demand the probe set (`.none` unless an item says otherwise). Where more than
one subscriber is attached, each has its own log and is recorded under its own key (R65).

What a probe records of a step is: the log of the scheduler (how many calls, which method, which
options, date, interval, tolerance), how many stored actions there are, the counters of `now` and
`minimumTolerance`, the log of the upstream subscription, and the log of the downstream, each
taken before and after stored actions are run.

Unless an item says otherwise: `now` is 1000 at the start; the length of time given to the
operator is 50 ticks; the options, where the operator takes them, are `Options(3)`; the downstream
has requested `.unlimited` before the first element; elements are the integers 1, 2, 3 in that
order; the failure is a value of an error enumeration of the probe.

A call that came near an end of the process in another area (a second subscription, an element
before the subscription, a request of `.none`, an element after the completion) is, where an item
asks for it, the last statement of a probe that observes nothing else after it; such items say
"last step, alone" (R64). The same is asked for every item that gives a negative length of time or
uses `ImmediateScheduler` with an operator that waits, since the pages do not exclude that such a
call ends the process or does not return.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether the stride of the operators can be given in every documented spelling: with the
  clock scheduler `.seconds(1)`, `.seconds(1.5)`, `.milliseconds(500)`, `.microseconds(1)`,
  `.nanoseconds(1)`; with `ImmediateScheduler.shared` an integer literal and a floating-point
  literal. The build decides; `api-docs` is corrected from a diagnostic (R28).
- K2. Whether `timeout` on an upstream whose failure is `Never` builds without `customError`,
  with `customError: nil`, and with a closure whose body is a call that never returns
  (`{ fatalError() }` written but never run). The build decides.
- K3. Whether the result of each operator can be assigned to a variable of the type the table
  gives, written out in full, and whether `eraseToAnyPublisher()` of each has the `Output` and
  `Failure` of the table (for `measureInterval` the stride). The build decides.

### D: debounce

Publisher under test: `upstream.debounce(for: 50, scheduler: clock, options: Options(3))`.

- D1. The properties: `upstream` and `scheduler` are what was given (`scheduler` by `===`),
  `dueTime` is 50, `options` holds 3 when given through the operator and through the
  initializer, and is `nil` when the operator is called without `options`. Whether building the
  publisher reads `now` or `minimumTolerance` or calls the scheduler (counters and log directly
  after the operator returned, before any subscriber).
- D2. Subscribing, manual upstream: after `subscribe(downstream)`, whether the upstream has
  received a subscriber and the scheduler's log is empty; after the upstream handed over its
  subscription, whether the downstream has received `receive(subscription:)` at once (before any
  stored action is run) and whether the scheduler's log grew.
- D3. What the upstream subscription is asked for, and when: its log directly after it was handed
  over, with a downstream that has requested nothing (nothing; `.unlimited`; another amount), and
  again after the downstream requested `.max(1)` (unchanged; `request(.max(1))`;
  `request(.unlimited)`).
- D4. One element at 1000: which method of the scheduler is called and how often; the options it
  received (3, or `nil` in the form without options); the date (1050, or another); the tolerance
  (7, that is `minimumTolerance`; zero; another); for the repeating form the interval; the
  counters of `now` and `minimumTolerance` after the call. The downstream has not received the
  element before the action is run.
- D5. The demand the upstream is given back: what `receive(_:)` of the subscriber the upstream
  holds returns for that element, while the action is still stored.
- D6. One element at 1000, then advance to 1049: the downstream's log is empty. Advance to 1050:
  the downstream has the element, and the `now` its log shows.
- D7. The burst: element 1 at 1000, element 2 at 1020, element 3 at 1040, then advance to 2000.
  The downstream's log with the `now` of each entry (3 alone at 1090; or others). The scheduler's
  log shows whether each element caused a call of its own, and the log of the cancellables
  whether an earlier action was cancelled when a newer element arrived (if the repeating form is
  used) or was left to run.
- D8. The stale action, by hand: element 1 at 1000, element 2 at 1020; the action scheduled for
  element 1 is run by hand first: whether the downstream receives nothing, element 1, or element
  2. Then the action of element 2: the final log.
- D9. The early action, by hand: one element at 1000; its action is run by hand with `now` still
  1000: whether the element is delivered (the operator trusts the scheduler) or not (it compares
  with `now`), and whether `now` was read (counter).
- D10. The action twice, by hand: one element, its action run twice: one delivery or two.
- D11. Separate elements: element 1 at 1000, advance to 1050, element 2 at 1100, advance to 1150:
  both delivered, with their `now`; the number of scheduler calls.
- D12. The tie of the page's timeline: element 1 at 1000; `now` set to 1050 by the probe without
  running anything; element 2 sent; then advance to 2000: whether element 1 is delivered (its
  action runs although a newer element arrived at its very date) or only element 2.
- D13. No demand when due: the downstream has requested nothing; one element at 1000, advance to
  1050: nothing delivered. Then `request(.max(1))`: whether the element is delivered now
  (kept), never (dropped), and whether the scheduler's log grew.
- D14. Demand of one: the downstream requested `.max(1)`; element 1 at 1000, advance to 1050,
  element 2 at 1100, advance to 1150: whether element 2 is delivered. In a second probe the
  downstream returns `.max(1)` from `receive(_:)` for element 1: whether element 2 is then
  delivered, and what the upstream subscription's log shows.
- D15. `.finished` with an element waiting: element 1 at 1000, `.finished` at 1020 (manual
  upstream or subject). Directly after: the downstream's log (nothing; the completion alone; the
  element and then the completion) and the scheduler's log (did the completion cause a call:
  which method, date, options). Then advance to 2000: the final log, with the `now` of each
  entry. The answers to tell apart: the waiting element is dropped; it is delivered at once
  before the completion; it is delivered at its date and the completion after it.
- D16. As D15 with `.failure(e)`.
- D17. `.finished`, and in another probe `.failure(e)`, with nothing waiting (no element sent, and
  after an element was delivered): whether the downstream receives it before any stored action
  is run, and whether the scheduler was called.
- D18. `cancel()` of the downstream with an element waiting: the upstream subscription's log (one
  `cancel()`, at once or only after an action ran), the log of the cancellables, and, after
  advance to 2000, that the downstream received nothing. A second `cancel()` adds nothing.
- D19. After the end: an element sent by the manual upstream after `.finished` was delivered, and
  after the downstream cancelled: the scheduler's log does not grow and the downstream receives
  nothing; what `receive(_:)` returns. Last step, alone.
- D20. A due time of zero: one element at 1000: whether the scheduler is still called (date 1000)
  and the downstream has nothing before the action runs, or the element is delivered inside the
  upstream's call. A due time of -10: the date the scheduler receives (990). Last step, alone,
  for the negative case.
- D21. Two subscribers of one debounce publisher over one subject (each with its own log): each
  element causes one scheduler call per subscriber, and each subscriber receives the last element
  of a burst once.
- D22. With `ImmediateScheduler.shared`, due time 1: three elements sent through a subject one
  after another: the downstream's log after each send (each element at once, or none). Last step,
  alone, per send.

### H: throttle

Publisher under test: `upstream.throttle(for: 50, scheduler: clock, latest: true)` unless the item
says `latest: false`.

- H1. The properties: `upstream`, `scheduler` (`===`), `interval` 50, and `latest` as given,
  through the operator and through the initializer, for both values of `latest`; counters and log
  directly after the operator returned.
- H2. Subscribing, manual upstream: as D2 (the subscriber reaches the upstream at once; whether
  the downstream gets its subscription at once; whether the scheduler is called at subscribing,
  which would show an interval that begins with the subscription).
- H3. What the upstream subscription is asked for, and when: as D3.
- H4. The first element, at 1010 after subscribing at 1000: whether the downstream receives it
  inside the upstream's call (its log before any stored action is run) or only through the
  scheduler; in either case which method the scheduler's log shows, with which options (`nil`
  is expected, the operator having none; the log decides), date, tolerance, and interval, and
  the counters of `now` and `minimumTolerance`.
- H5. Where the interval begins: subscribe at 1000, element 1 at 1030, element 2 at 1040. The
  date of the action that will deliver element 2 tells the readings apart: 1050 (intervals
  counted from the subscription), 1080 (from the delivery of element 1), 1090 (from the arrival
  of element 2), or no action at all.
- H6. `latest: true`, several in one interval: element 1 at 1000, elements 2, 3, 4 at 1010, 1020,
  1030, then advance to 2000: which of them the downstream receives and at which `now` (4 at
  1050; or others), and how many scheduler calls the three caused (one, or one each).
- H7. As H6 with `latest: false`: whether the element delivered for the interval is 2 (the first
  that arrived after the delivery of 1), or another.
- H8. An element after a quiet interval: element 1 at 1000, advance to 1200 (nothing waiting),
  element 2 at 1200: delivered inside the upstream's call or through the scheduler, and the date.
  Then element 3 at 1210 and advance to 2000: the date at which 3 is delivered (1250, 1260, or
  another) shows whether the interval restarted at 1200.
- H9. The pattern of the page's example in ticks: interval 100, elements 1 to 5 at 1030, 1060,
  1090, 1120, 1150, advancing to each instant before sending, then advance to 2000: the
  downstream's log with the `now` of each entry.
- H10. A single element and silence: element 1 at 1000, advance to 2000: delivered once only (no
  repetition at 1050, 1100, ...), and the number of stored actions and scheduler calls after the
  advance (whether the operator keeps scheduling while nothing arrives).
- H11. The stale and the early action, by hand: element 1 at 1000, element 2 at 1010; the action
  that is to deliver element 2 is run by hand with `now` still 1010: delivered or not, and
  whether `now` was read. The same action run a second time: nothing more, or element 2 again.
- H12. No demand when due: the downstream has requested nothing; element 1 at 1000, advance to
  1100: nothing delivered; then `request(.max(1))`: delivered now, at a later date through a new
  scheduler call, or never.
- H13. Demand of one: the downstream requested `.max(1)`; element 1 at 1000, element 2 at 1010,
  advance to 2000: whether element 2 is delivered. In a second probe the downstream returns
  `.max(1)` from `receive(_:)` for element 1.
- H14. The demand the upstream is given back: what `receive(_:)` returns for the first element
  and for an element that is held.
- H15. `.finished` with an element held: element 1 at 1000, element 2 at 1010, `.finished` at
  1020. Directly after: the downstream's log and the scheduler's log. Then advance to 2000: the
  final log with the `now` of each entry. The answers to tell apart: element 2 dropped and the
  completion at once; element 2 and the completion at once; element 2 at its date (1050) and the
  completion after it; the completion scheduled by itself.
- H16. As H15 with `.failure(e)`.
- H17. `.finished`, and in another probe `.failure(e)`, with nothing held (before any element,
  and after element 1 was delivered at once): at once or through the scheduler (method, date).
- H18. `cancel()` of the downstream with an element held: the upstream subscription's log, the
  log of the cancellables, and, after advance to 2000, that nothing was delivered.
- H19. After the end: an element from the manual upstream after the completion was delivered and
  after a cancel: nothing delivered, the scheduler's log unchanged. Last step, alone.
- H20. An interval of zero: elements 1, 2, 3 at 1000 without advancing: how many the downstream
  has before any action is run, and after advance to 1000. An interval of -10: the same, last
  step, alone.
- H21. With `ImmediateScheduler.shared`, interval 1, for both values of `latest`: three elements
  through a subject: the downstream's log after each send. Last step, alone, per send. Two
  subscribers of one throttle publisher over one subject, clock scheduler: each has its own
  intervals and receives element 1 once.

### L: delay

Publisher under test:
`upstream.delay(for: 50, tolerance: 5, scheduler: clock, options: Options(3))` unless the item
says otherwise.

- L1. The tolerance when none is given: `upstream.delay(for: 50, scheduler: clock)`: the value
  of the property `tolerance` (7, that is the scheduler's `minimumTolerance`; zero; another) and
  the counter of `minimumTolerance` directly after the operator returned (read when the publisher
  is built, or not at all).
- L2. The properties: `upstream`, `scheduler` (`===`), `interval` 50, `tolerance` 5, `options` 3
  through the operator and through the initializer; `options` is `nil` when the operator or the
  initializer is called without it.
- L3. Subscribing, manual upstream: the subscriber reaches the upstream at once; when the
  upstream hands over its subscription, the downstream has received `receive(subscription:)`
  before any stored action is run and the scheduler's log is empty (the page says the
  subscription is not delayed).
- L4. One element at 1000: which method of the scheduler is called and how often; the options
  (3; `nil` in the form without); the date (1050); the tolerance (5 as given; in the form of L1
  the value L1 found); the counters of `now` and `minimumTolerance`. The downstream has not
  received the element before advance to 1050 and has it after, at `now` 1050; at 1049 it has
  not.
- L5. The demand the upstream is given back: what `receive(_:)` returns for the element while
  its action is stored. Then the downstream returns `.max(2)` from its own `receive(_:)` when
  the action runs: whether the upstream subscription receives `request(.max(2))`, another
  amount, or nothing.
- L6. `request(_:)` of the downstream, `.max(2)` and then `.unlimited`: what the upstream
  subscription's log shows and whether the scheduler was called for it (requests pass at once
  and unchanged, or are delayed).
- L7. Elements at different instants: 1 at 1000, 2 at 1010, 3 at 1030, then advance to 2000: one
  scheduler call per element with the dates 1050, 1060, 1080, and the downstream's log with the
  `now` of each entry.
- L8. Out of order, by hand: three elements at 1000; the stored actions are run in the reverse
  order: whether the downstream receives 3, 2, 1 (each action carries its element) or 1, 2, 3
  (the actions drain a queue); if there is one action only, it is run once.
- L9. `.finished` at 1020 after element 1 at 1000: whether the scheduler is called for the
  completion (method, date 1070, tolerance, options); the downstream has nothing before the
  advance; after advance to 2000 it has the element at 1050 and the completion at 1070.
- L10. `.failure(e)` in place of `.finished` in L9: whether the failure is held back like the
  normal completion (date 1070) or delivered at once, and whether the element still stored is
  then delivered at 1050, or never.
- L11. The completion before its element, by hand: element 1 and `.finished` at 1000; the action
  of the completion is run first, then that of the element: the downstream's log (completion
  alone; completion and then the element; the element and then the completion).
- L12. A completion alone: `.finished`, and in another probe `.failure(e)`, with no element: the
  scheduler call and the `now` at which the downstream receives it.
- L13. `cancel()` of the downstream with an element stored: the upstream subscription receives
  `cancel()` at once or through the scheduler (its log, and the scheduler's log); after advance
  to 2000 the downstream has received nothing. A second `cancel()` adds nothing.
- L14. An element without demand: the downstream has requested nothing and the manual upstream
  sends an element all the same: whether it is scheduled and delivered. Last step, alone.
- L15. The action twice, by hand: one element, its action run twice: one delivery or two.
- L16. An interval of zero: one element at 1000: the scheduler is still called (date 1000) and
  the downstream has nothing before the action runs, or the element is delivered inside the
  upstream's call. An interval of -10: the date received (990). Last step, alone, for the
  negative case.
- L17. A tolerance of zero and a tolerance larger than the interval (80): the tolerance the
  scheduler receives is the one given, unchanged.
- L18. `Just(1).delay(...)` with the clock scheduler and a downstream that requests
  `.unlimited`: how many scheduler calls there are (one for the element and one for the
  completion, or one), their dates, and the downstream's log after advance to 2000.
- L19. With `ImmediateScheduler.shared`, interval 1: `[1, 2, 3].publisher.delay(...)` into a
  `sink`: the elements and the completion in order, received before `sink` returns.
- L20. Two subscribers of one delay publisher over one subject: each element causes one
  scheduler call per subscriber and each subscriber receives each element once.

### T: timeout

Publisher under test: `upstream.timeout(50, scheduler: clock, options: Options(3))`, and with
`customError: { calls += 1; return e }` where the item says "with the closure".

- T1. The properties: `upstream`, `scheduler` (`===`), `interval` 50, `options` 3 through the
  operator and through the initializer, `nil` without; `customError` is `nil` when the operator
  is called without it, and with the closure the stored closure, called by the probe, returns
  `e` and raises the probe's counter. Building the publisher does not call the closure (the
  counter is 0) and does not call the scheduler.
- T2. When the first period begins, manual upstream, subscribing at 1000, the upstream handing
  over its subscription at 1010, the downstream requesting at 1020: the scheduler's log after
  each of the three steps shows the step at which the first call is made, which method (the
  one-shot or the repeating form), its date (1050, 1060, 1070), its tolerance, its interval, and
  its options (3, or `nil`).
- T3. The downstream's subscription and the demand: whether `receive(subscription:)` reaches the
  downstream at once, and what the upstream subscription is asked for before and after the
  downstream requested `.max(1)` (as D3).
- T4. Silence without the closure: subscribe at 1000, advance to 1049: the downstream has
  nothing. Advance to the date T2 found: the downstream receives `.finished`, and the upstream
  subscription's log shows whether it was cancelled, and how often.
- T5. Silence with the closure: as T4: the downstream receives `.failure(e)`; the counter of the
  closure is 0 before the timeout and 1 after; the upstream subscription's log.
- T6. An element in time: element 1 at 1020: whether the downstream receives it inside the
  upstream's call or only when a stored action runs (and then the method, the options, and the
  date of that call); what `receive(_:)` returns to the upstream.
- T7. The period starts anew: element 1 at 1020; the scheduler's log shows whether a new action
  was scheduled (date 1070) and the log of the cancellables whether the earlier one was
  cancelled. Advance to 1069: no completion. Advance to 1070: the completion, at `now` 1070.
- T8. The stale action, by hand: element 1 at 1020; the action scheduled before it is run by
  hand: whether the downstream receives a completion (the action times out whatever arrived) or
  nothing.
- T9. The early action, by hand: no element; the first action is run by hand with `now` still
  1000: whether the publisher times out (it trusts the scheduler) or not (it compares with
  `now`), and whether `now` was read.
- T10. Elements that keep coming: elements at 1040, 1080, 1120, 1160, advancing to each instant
  before sending: no timeout, all four delivered; then advance to 2000: the completion at 1210.
- T11. After the timeout: an element and a completion from the manual upstream, and
  `request(.max(1))` from the downstream: nothing more reaches the downstream, the upstream
  subscription's log, the scheduler's log unchanged. Each a last step, alone.
- T12. The upstream finishes in time: `.finished` at 1020: whether the downstream receives it at
  once or through the scheduler (method, date, options); the log of the cancellables; after
  advance to 2000 the downstream has exactly one completion and, with the closure, the counter
  is 0.
- T13. As T12 with `.failure(f)`, `f` another value than `e`: the downstream receives
  `.failure(f)` and the closure is not called.
- T14. `cancel()` of the downstream at 1020: the upstream subscription's log, the log of the
  cancellables; after advance to 2000 the downstream has received nothing and the closure was
  not called.
- T15. No demand: the downstream never requests; advance to 2000: whether the timeout still
  ends the stream (a completion needs no demand), and at which `now`.
- T16. The timeout action twice, by hand: after the timeout the same action is run again: one
  completion; the closure's counter stays 1.
- T17. An interval of zero: the date of the first call (equal to `now`) and whether the
  downstream is completed before any stored action is run. An interval of -10: last step,
  alone.
- T18. An upstream that completes while subscribing: `Just(1).timeout(...)` and
  `Empty<Int, Never>().timeout(...)` into the downstream, clock scheduler: the downstream's log
  before any stored action is run and after advance to 2000 (the element and one `.finished`,
  no second completion from the timer), and the scheduler's log.
- T19. An upstream that never sends: `Empty<Int, Never>(completeImmediately: false)` with the
  clock scheduler: `.finished` after the advance, without the closure.
- T20. Two subscribers of one timeout publisher with the closure, each with its own log: each
  has its own period, and the counter of the closure is 2 after both timed out.
- T21. The closure returns a different value at each call (the counter is part of the error):
  the value the downstream receives is that of the first call.
- T22. With `ImmediateScheduler.shared`, interval 1, a subject as the upstream, into a `sink`:
  the log directly after `sink` returned (already completed, or not), then after one `send`.
  Last step, alone, per step. The oracle ended the process in both steps (cycle 33); the case
  is recorded under "Ended the process", and the cases B1 to B4 there bound it.
- T23. The demand the upstream is given back when the downstream returns `.max(2)` from
  `receive(_:)`: what `receive(_:)` of the publisher's subscriber returns, or what the upstream
  subscription is asked for.
- T24. An element sent from inside the closure through the subject the publisher is subscribed
  to: whether the downstream receives it before the failure, after it, or not at all. Last
  step, alone.
- T25. Repeated demand before completion: on receiving the subscription at 1000, request
  `.max(1)` or `.unlimited` in separate runs. At 1025 request `.max(2)` in each run, with no
  upstream elements. The scheduled dates, timer cancellations, upstream requests and completion
  time distinguish a timer that restarts on subsequent finite requests from one that keeps the
  original deadline of 1050. A restarted timer is due at 1075.
- T26. First request is zero: the manual upstream hands over its subscription at 1000. The
  downstream requests `.none` at 1010 and `.max(1)` at 1025, with no elements. Timer scheduling,
  cancellations, upstream requests and completion distinguish a restart at zero demand (due
  1060) from a restart only when positive demand arrives (due 1075), or neither (due 1050).
- T27. An element before any request: the manual upstream hands over its subscription at 1000
  and sends an element at 1010. The downstream first requests `.max(1)` at 1025. Timer scheduling,
  cancellations and completion distinguish a restart on that request (due 1075) from leaving
  the timer restarted by the element in place (due 1060). The returned demand and downstream
  delivery are logged to show the exchange.

### M: measureInterval

Publisher under test: `upstream.measureInterval(using: clock)`. The downstream's elements are
strides; it records their ticks.

- M1. The properties: `upstream` and `scheduler` (`===`) through the operator and through the
  initializer. Building the publisher does not read `now` (counter) and does not call the
  scheduler.
- M2. The options: `measureInterval(using: clock, options: Options(3))` over a whole exchange
  (subscription, two elements, completion): whether any method of the scheduler is ever called
  (the log is empty, or shows calls with 3); the elements and the completion reach the downstream
  inside the upstream's calls.
- M3. The first element: manual upstream, subscribing at 1000, the upstream handing over its
  subscription at 1010, the downstream requesting at 1025, element at 1060: what the downstream
  receives (60, 50, 35, or nothing), and the counter of `now` after each of the four steps.
- M4. Later elements: elements at 1060, 1090, 1150: the strides for the second and third (30 and
  60: each from the element before; or 80 and 140: each from the start).
- M5. No time between: two elements at the same `now`: a stride of zero is emitted (or nothing).
- M6. Time going back: `now` set from 1090 to 1070 between two elements: the stride is -20
  (computed as it is), zero, or 20.
- M7. How the stride is computed: the probe's time type logs its `distance(to:)` and
  `advanced(by:)`: for one interval, which is called, on which receiver, with which argument (the
  earlier instant's `distance(to:)` the later, or another form).
- M8. The demand: the downstream requests `.max(2)`: what the upstream subscription is asked
  for. If M3 found that the first element yields nothing: whether the upstream is asked for one
  more, at subscription or when the first element arrives (what `receive(_:)` returns for it),
  so that two strides can still arrive from three elements.
- M9. The demand given back: the downstream returns `.max(2)` from `receive(_:)` for a stride:
  what `receive(_:)` returns to the upstream for that element.
- M10. `.finished` at 1100 after an element at 1060: the downstream receives the completion
  inside the upstream's call and no stride for the 40 ticks before it (the completion is an
  event; the abstract speaks of events and the result of elements).
- M11. `.failure(e)`: passed on unchanged, at once; with no element before it.
- M12. `cancel()` of the downstream: the upstream subscription receives one `cancel()`; an
  element the manual upstream sends afterwards yields nothing (last step, alone).
- M13. A single element: `Just(7).measureInterval(using: clock)`: the downstream's log (a stride
  and the completion, or the completion alone).
- M14. A synchronous sequence: `[1, 2, 3].publisher.measureInterval(using: clock)`, `now`
  fixed: how many strides (two or three) and that each is zero. With a scheduler of the probe
  whose `now` grows by 10 at each read: the strides, which show how many reads lie between two
  elements.
- M15. With `ImmediateScheduler.shared`: `[1, 2, 3].publisher.measureInterval(using:)` into a
  `sink`: how many strides and their `magnitude` (0 is what `distance(to:)` of that scheduler's
  time type is documented to give).
- M16. Two subscribers of one publisher over one subject, subscribed at 1000 and at 1030, element
  at 1060 and at 1100: each has its own reference instant (its own log shows it).

## Boundaries and interactions of each symbol

The items above are grouped by behavior; for each of the 55 symbols the normal case, the boundary,
and the interaction with another API are these.

- The five operators. Normal: one element, or one period, with the clock scheduler (D4 to D6, H4
  to H6, L4, T4 to T7, M3 and M4). Boundary: a length of zero and a negative one (D20, H20, L16,
  T17), no demand (D13, H12, L14, T15), time that does not advance or goes back (M5, M6).
  Interaction: with `Just`, `Empty`, and a sequence publisher as the upstream, with `sink` as the
  downstream, and with `ImmediateScheduler` (D22, H21, L18, L19, T18, T19, M13 to M15; T22
  ended the process, and B1 to B4 under "Ended the process" are the cases on its near side);
  one operator after another, `upstream.delay(for: 50, ...).measureInterval(using: clock)` with
  elements at 1000 and 1030 giving strides measured at 1050 and 1080, and
  `upstream.debounce(for: 50, ...).timeout(100, ...)` over the same clock, where each element
  delivered at its debounce date restarts the timeout.
- The five structures and their conformance to `Publisher`. Normal: subscribing a subscriber of
  the probe with `subscribe(_:)` and through `receive(subscriber:)` directly gives the same logs.
  Boundary: a publisher value subscribed twice, and a copy of the value subscribed, behave as
  two independent subscriptions (D21, H21, L20, T20, M16). Interaction: `eraseToAnyPublisher()`
  of each behaves as the publisher itself, and each can be the upstream of `map` and `collect()`.
- `Output` and `Failure`. Normal: a subscriber whose `Input` and `Failure` are the upstream's
  (the stride, for `Publishers.MeasureInterval`) can be attached (K3). Boundary: an upstream
  whose failure is `Never` (K2) and one whose output is `Void` or an optional. Interaction: the
  failure passes through unchanged (D16, D17, H16, H17, L10, L12, T13, M11).
- `receive(subscriber:)`. Normal, boundary, and interaction as for the structures; the subscriber
  receives exactly one subscription per call (D2, H2, L3, T3).
- The five initializers. Normal: the publisher built with the initializer has the properties
  given (D1, H1, L2, T1, M1) and behaves as the one the operator returns with the same
  arguments (one element through each). Boundary: `options: nil`, `customError: nil`, a length
  of zero, and for `Publishers.Delay` the form without `options`. Interaction: the initializer
  given the properties of an operator's result (`upstream`, the length, `scheduler`, and the
  rest) yields a publisher that behaves the same.
- The 20 properties. Normal: the value given (D1, H1, L1, L2, T1, M1). Boundary: `nil` options
  and closure, a zero and a negative length stored unchanged (reading a property calls nothing),
  both values of `latest`, the tolerance left out (L1). Interaction: `upstream` of the result,
  subscribed by itself, is the upstream unchanged; `scheduler` of the result is the object given
  and schedules for the probe when called directly; `customError` of the result can be called.

## Answers from the oracle run

Observed in the goldens of the public probes named; the implementation follows them (R63). "Reads"
are the counters of `now` and `minimumTolerance`.

- K1 to K3: every spelling and assignment builds (`compile_strides_clock`,
  `compile_strides_immediate`, `compile_timeout_never`, `compile_result_types`).
- D1, H1, L2, T1, M1: the properties hold what was given; building reads nothing and calls
  nothing (`debounce_properties_operator`, `throttle_properties_operator`,
  `delay_properties_operator`, `timeout_properties_operator`, `measure_properties_operator`).
- D2, D3: the downstream gets its subscription inside the upstream's hand-over, and then the
  upstream is asked for `.unlimited`; the downstream's requests never reach the upstream and the
  scheduler is not called (`debounce_subscribe`, `debounce_upstream_demand`).
- D4, D5: each element reads `now` and `minimumTolerance` once and calls the repeating form with
  the date `now + dueTime`, the interval `dueTime`, the tolerance `minimumTolerance` and the
  operator's options (`nil` without them); `receive(_:)` returns `.none`
  (`debounce_one_element`, `debounce_one_element_no_options`, `debounce_returned_demand`).
- D6, D7, D11, D12: a newer element schedules its own action and then cancels the one of the
  element it replaces; only the newest is delivered, when its action runs, and the action first
  cancels itself (`debounce_due_boundary`, `debounce_burst`, `debounce_separate_elements`,
  `debounce_tie_at_due_date`).
- D8 to D10: a replaced action delivers nothing; the action of the newest element delivers when it
  is run early, without reading `now`; a second run delivers nothing
  (`debounce_stale_action_by_hand`, `debounce_early_action_by_hand`, `debounce_action_twice`).
- D13, D14: the action delivers only while the downstream has demand; without it the element is
  dropped and a later request delivers nothing; demand returned from `receive(_:)` is counted
  (`debounce_no_demand_when_due`, `debounce_demand_one`, `debounce_demand_returned_from_receive`).
- D15 to D17: a completion cancels the waiting element's action (the element is dropped) and is
  delivered through `schedule(options:_:)` with `nil` options, also with nothing waiting
  (`debounce_finished_waiting`, `debounce_failure_waiting`, `debounce_finished_nothing_waiting`,
  `debounce_failure_nothing_waiting`, `debounce_finished_after_delivery`,
  `debounce_failure_after_delivery`).
- D18, D19: `cancel()` cancels the waiting action and then the upstream, once; later elements are
  ignored and get `.none` (`debounce_cancel_waiting`, `debounce_element_after_cancel`,
  `debounce_element_after_finished`).
- D20: zero and negative due times are passed unchanged (dates 1000 and 990, intervals 0 and -10)
  (`debounce_zero_due`, `debounce_negative_due`).
- D21: each subscriber schedules for itself (`debounce_two_subscribers`).
- D22: with `ImmediateScheduler` nothing is ever delivered: the action runs inside the call that
  schedules it, before its element is the waiting one (`debounce_immediate_three_sends`).
- H2, H3: the subscriber reads `now` once when it is made and once when the subscription arrives;
  the downstream gets its subscription and then the upstream is asked for `.unlimited`; requests
  are not passed on (`throttle_subscribe`, `throttle_upstream_demand`).
- H4, H5, H8, H9: every element reads `now` once. The first element ever, and an element that
  arrives one interval or more after the last emission, is emitted through
  `schedule(options:_:)` with `nil` options; an element that arrives sooner schedules
  `schedule(after:tolerance:options:)` at the last emission plus the interval, with
  `minimumTolerance` and `nil` options. The emission reads `now` and that instant is the last
  emission (`throttle_first_element`, `throttle_interval_start`, `throttle_after_quiet`,
  `throttle_page_pattern`).
- H6, H7, H10: while an emission is scheduled, later elements only replace the held one
  (`latest: true`) or are dropped (`latest: false`), and nothing more is scheduled; nothing
  repeats in silence (`throttle_latest_burst`, `throttle_first_burst`, `throttle_single_silence`).
- H11: the emission delivers when run early; a second run delivers nothing and reads nothing
  (`throttle_early_action_by_hand`, `throttle_action_twice`).
- H12, H13: before any demand, with `latest: true`, an element is held and nothing is
  scheduled; a request then reads `now` and schedules the emission
  (`throttle_no_demand_when_due`). After demand is exhausted, a new element schedules
  nothing (`throttle_demand_one`, `throttle_demand_returned_from_receive`).
- H14: `receive(_:)` returns `.none` (`throttle_returned_demand`).
- H15 to H17: a completion reads `now`; while an emission is scheduled it is delivered right after
  that emission, in the same action and without a further read; otherwise it is scheduled by
  itself through `schedule(options:_:)` with `nil` (`throttle_finished_held`,
  `throttle_failure_held`, `throttle_finished_nothing_waiting`,
  `throttle_finished_after_delivery`).
- H18, H19: `cancel()` cancels the upstream only; a scheduled emission then runs without
  delivering or reading; later elements get `.none` without a read (`throttle_cancel_held`,
  `throttle_element_after_cancel`, `throttle_element_after_finished`).
- H20, H21: with an interval of zero or below the burst behaves as one held element emitted at
  once; with `ImmediateScheduler` every element is delivered; each subscriber has its own
  intervals (`throttle_zero_interval`, `throttle_negative_interval`,
  `throttle_immediate_latest_true_three_sends`, `throttle_two_subscribers`).
- L1: the operator without a tolerance reads `minimumTolerance` once and stores it (7)
  (`delay_tolerance_default`).
- L3, L6: the subscription and every request pass at once and unchanged, without the scheduler
  (`delay_subscribe`, `delay_request_passthrough`).
- L4, L7, L16, L17: each element reads `now` once and calls `schedule(after:tolerance:options:)`
  with `now + interval`, the stored tolerance and the options; zero, negative, and large values
  pass unchanged (`delay_one_element`, `delay_three_instants`, `delay_zero_interval`,
  `delay_negative_interval`, `delay_zero_tolerance`, `delay_large_tolerance`).
- L5, L14: `receive(_:)` returns `.none`; an element is scheduled without demand; demand the
  downstream returns is requested from the upstream (`delay_returned_demand`,
  `delay_element_without_demand`, `delay_downstream_demand_forwarded`).
- L8, L15: each action carries its own element and delivers it each time it runs
  (`delay_reverse_by_hand`, `delay_action_twice`).
- L9 to L12: the completion, also a failure, is scheduled like an element; once it is delivered,
  element actions deliver nothing (`delay_finished_after_element`, `delay_failure_after_element`,
  `delay_completion_before_element_by_hand`, `delay_finished_alone`, `delay_failure_alone`).
- L13: `cancel()` cancels the upstream at once; stored actions then deliver nothing
  (`delay_cancel_stored`).
- L18 to L20: `Just` gives two calls; with `ImmediateScheduler` everything arrives before `sink`
  returns; each subscriber schedules for itself (`delay_just`, `delay_immediate_sequence`,
  `delay_two_subscribers`).
- T2, T3: the repeating form is called with `now + interval`, the interval, `minimumTolerance`
  and the options when the subscription arrives, before the downstream gets it, and again on the first
  request. The new timer is scheduled before the old one is
  cancelled and the request then passes on (`timeout_first_period`, `timeout_subscription_demand`).
  `timeout_repeated_demand` records that both initial `.max(1)` and initial `.unlimited`
  restart the timer at 1000 for a deadline of 1050. A subsequent `.max(2)` at 1025 passes
  upstream without scheduling or cancelling a timer, and completion arrives at 1050 in both cases.
  T27 (`timeout_element_before_request`) records an element at 1010 restarting the timer for
  1060, then the first request at 1025 replacing that timer with one due at 1075, when completion
  arrives. T26 (`timeout_none_then_finite`) records that a first `.none` request at 1010
  restarts the timer for 1060 and passes upstream. The later `.max(1)` at 1025 passes upstream
  without restarting the timer, and completion arrives at 1060.
  The oracle regression `conformance/regressions/Combine/s19183.json` records that after initial
  unlimited demand, a further finite request during silence does not postpone completion to the
  requested time plus the interval.
- T4, T5, T15: a timeout cancels the current timer, calls the closure once, cancels the upstream,
  and delivers `.finished` or the closure's failure in the timer's action, demand or not
  (`timeout_silence_finished`, `timeout_silence_closure`, `timeout_no_demand`).
- T6, T7, T10, T23: an element cancels the timer, starts a new one, and is delivered through
  `schedule(options:_:)` with the options; `receive(_:)` returns `.none`
  (`timeout_element_in_time`, `timeout_period_restarts`, `timeout_elements_keep_coming`,
  `timeout_downstream_demand`).
- T8, T9, T16: any run of a timer action while the stream is live times out, also a stale or an
  early one, without reading `now`; a second run does nothing (`timeout_stale_action_by_hand`,
  `timeout_early_action_by_hand`, `timeout_action_twice`).
- T11: after the timeout, elements, completions, and requests have no effect
  (`timeout_element_after_timeout`, `timeout_finished_after_timeout`,
  `timeout_request_after_timeout`).
- T12, T13: the upstream's completion cancels the timer and is delivered through
  `schedule(options:_:)` with the options; the closure is not called (`timeout_upstream_finishes`,
  `timeout_upstream_fails`).
- T14: `cancel()` cancels the timer and then the upstream (`timeout_cancel`).
- T17 to T21, T24: zero and negative intervals pass unchanged; `Just` and `Empty` complete once;
  each subscriber has its own timer; the downstream gets the first value the closure returns; an
  element sent from inside the closure is not delivered (`timeout_zero_interval`, `timeout_just`,
  `timeout_empty`, `timeout_empty_never_completes`, `timeout_two_subscribers`,
  `timeout_closure_values`, `timeout_send_inside_closure`).
- M2: the scheduler is never called; the options are not used (`measure_options_never_used`).
- M3, M4, M7: `now` is read when the subscription arrives, before the downstream gets it, and at
  each element; each element yields the earlier instant's `distance(to:)` the later one, from the
  subscription for the first (`measure_first_element`, `measure_later_elements`,
  `measure_distance_calls`).
- M5, M6, M14, M15: zero and negative strides are emitted as computed; a synchronous sequence
  yields one stride per element (`measure_same_now`, `measure_time_back`,
  `measure_sequence_fixed_now`, `measure_sequence_growing_now`, `measure_immediate_sequence`).
- M8, M9: requests pass unchanged; demand the downstream returns is requested from the upstream
  and `receive(_:)` returns `.none` (`measure_demand`, `measure_returned_demand`).
- M10 to M13, M16: completions pass at once with no stride; `cancel()` cancels the upstream and
  later elements yield nothing; `Just` gives one stride; each subscriber measures from its own
  subscription (`measure_finished`, `measure_failure`, `measure_cancel`, `measure_just`,
  `measure_two_subscribers`).

## Probes per item

Written by the probe author from the items above (PROMPT.md §4.4); no statement of a
behavior above was changed. Probe names are relative to `conformance/probes/Combine/Timing/`. Each
Unspecified item names the public probes whose goldens are to settle it (R59 of
`.claude/agents/nashi-probe-author.md`); "and a holdout probe" marks an item one of whose named
public probes has a sibling in the holdout, as the holdout files name it. Holdout probes are counted
but never named here (PROMPT.md §7.4). The items asked "last step, alone" make that call after a
record `before` and observe nothing else after it; each such probe makes one such call.

How the probes realize "Means of observation": every probe that uses the clock scheduler carries it
in its own source (`Clock`, with `PTime`, `PStride`, `Opt`, the manual upstream `Source`, and the
downstream `Down`), and records one interleaved log under `events`, in which the scheduler's calls
(method, date, interval, tolerance, options, and `now` at the call, numbered `#0`, `#1`, ... in
order of arrival), the runs and cancellations of stored actions, the upstream subscription's
requests and cancels, what the upstream got back from `receive(_:)`, and the downstream's events
with the `now` of each stand in the order they happened; state lines `--` give the number of calls,
the actions still stored, the cancellations, `now`, and the reads of `now` and `minimumTolerance`.
"Advance to t" never sets `now` back: an action whose date lies before `now` (a negative length)
runs at the `now` it finds; it runs at most 100 actions in one advance and logs that it stopped, so
that a repeating action with a period of zero or less cannot hang the probe. Running by hand ignores
the date and the cancellation. Where two subscribers are attached, each has its own log under its
own key, and of the scheduler only the number of calls and the call lines sorted are recorded
(R65 of `.claude/agents/nashi-probe-author.md`). D13 and H12 take a `PassthroughSubject` as the
upstream, so that no element is sent without the operator's demand.

- K1: answered by the oracle's build; the probe records only `compiles`: `compile_strides_clock`,
  `compile_strides_immediate`.
- K2: answered by the oracle's build; the probe records only `compiles`: `compile_timeout_never`.
- K3: answered by the oracle's build; the probe records only `compiles`: `compile_result_types`.
- D1: `debounce_properties_init`, `debounce_properties_no_options`, `debounce_properties_operator`.
- D2: `debounce_subscribe`.
- D3: `debounce_upstream_demand`.
- D4: `debounce_one_element`, `debounce_one_element_no_options`, and a holdout probe.
- D5: `debounce_returned_demand`, and a holdout probe.
- D6: `debounce_due_boundary`, and a holdout probe.
- D7: `debounce_burst`, and a holdout probe.
- D8: `debounce_stale_action_by_hand`.
- D9: `debounce_early_action_by_hand`, and a holdout probe.
- D10: `debounce_action_twice`.
- D11: `debounce_separate_elements`, and a holdout probe.
- D12: `debounce_tie_at_due_date`, and a holdout probe.
- D13: `debounce_no_demand_when_due`.
- D14: `debounce_demand_one`, `debounce_demand_returned_from_receive`, and a holdout probe.
- D15: `debounce_finished_waiting`, and a holdout probe.
- D16: `debounce_failure_waiting`, and a holdout probe.
- D17: `debounce_failure_after_delivery`, `debounce_failure_nothing_waiting`,
  `debounce_finished_after_delivery`, `debounce_finished_nothing_waiting`, and a holdout probe.
- D18: `debounce_cancel_waiting`, and a holdout probe.
- D19: `debounce_element_after_cancel`, `debounce_element_after_finished`.
- D20: `debounce_negative_due`, `debounce_zero_due`, and a holdout probe.
- D21: `debounce_two_subscribers`, and a holdout probe.
- D22: `debounce_immediate_one_send`, `debounce_immediate_three_sends`.
- H1: `throttle_properties_init`, `throttle_properties_latest_false`,
  `throttle_properties_operator`.
- H2: `throttle_subscribe`, and a holdout probe.
- H3: `throttle_upstream_demand`.
- H4: `throttle_first_element`, and a holdout probe.
- H5: `throttle_interval_start`, and a holdout probe.
- H6: `throttle_latest_burst`, and a holdout probe.
- H7: `throttle_first_burst`, and a holdout probe.
- H8: `throttle_after_quiet`, and a holdout probe.
- H9: `throttle_page_pattern`.
- H10: `throttle_single_silence`, and a holdout probe.
- H11: `throttle_action_twice`, `throttle_early_action_by_hand`.
- H12: `throttle_no_demand_when_due`.
- H13: `throttle_demand_one`, `throttle_demand_returned_from_receive`.
- H14: `throttle_returned_demand`, and a holdout probe.
- H15: `throttle_finished_held`, and a holdout probe.
- H16: `throttle_failure_held`, and a holdout probe.
- H17: `throttle_failure_after_delivery`, `throttle_failure_nothing_waiting`,
  `throttle_finished_after_delivery`, `throttle_finished_nothing_waiting`.
- H18: `throttle_cancel_held`, and a holdout probe.
- H19: `throttle_element_after_cancel`, `throttle_element_after_finished`.
- H20: `throttle_negative_interval`, `throttle_zero_interval`.
- H21: `throttle_immediate_latest_false_one_send`, `throttle_immediate_latest_false_three_sends`,
  `throttle_immediate_latest_true_one_send`, `throttle_immediate_latest_true_three_sends`,
  `throttle_two_subscribers`.
- L1: `delay_one_element_default_tolerance`, `delay_properties_init`, `delay_properties_operator`,
  `delay_tolerance_default`.
- L2: `delay_properties_no_options`.
- L3: `delay_subscribe`.
- L4: `delay_one_element`, `delay_one_element_default_tolerance`, and a holdout probe.
- L5: `delay_downstream_demand_forwarded`, `delay_returned_demand`, and a holdout probe.
- L6: `delay_request_passthrough`, and a holdout probe.
- L7: `delay_three_instants`, and a holdout probe.
- L8: `delay_reverse_by_hand`, and a holdout probe.
- L9: `delay_finished_after_element`, and a holdout probe.
- L10: `delay_failure_after_element`, and a holdout probe.
- L11: `delay_completion_before_element_by_hand`.
- L12: `delay_failure_alone`, `delay_finished_alone`, and a holdout probe.
- L13: `delay_cancel_stored`, and a holdout probe.
- L14: `delay_element_without_demand`.
- L15: `delay_action_twice`.
- L16: `delay_negative_interval`, `delay_zero_interval`.
- L17: `delay_large_tolerance`, `delay_zero_tolerance`, and a holdout probe.
- L18: `delay_just`, and a holdout probe.
- L19: `delay_immediate_sequence`.
- L20: `delay_two_subscribers`.
- T1: `timeout_properties_closure`, `timeout_properties_init`, `timeout_properties_no_options`,
  `timeout_properties_operator`.
- T2: `timeout_first_period`, and a holdout probe.
- T3: `timeout_subscription_demand`.
- T4: `timeout_silence_finished`, and a holdout probe.
- T5: `timeout_silence_closure`, and a holdout probe.
- T6: `timeout_element_in_time`, and a holdout probe.
- T7: `timeout_period_restarts`, and a holdout probe.
- T8: `timeout_stale_action_by_hand`, and a holdout probe.
- T9: `timeout_early_action_by_hand`.
- T10: `timeout_elements_keep_coming`, and a holdout probe.
- T11: `timeout_element_after_timeout`, `timeout_finished_after_timeout`,
  `timeout_request_after_timeout`.
- T12: `timeout_upstream_finishes`, and a holdout probe.
- T13: `timeout_upstream_fails`, and a holdout probe.
- T14: `timeout_cancel`, and a holdout probe.
- T15: `timeout_no_demand`.
- T16: `timeout_action_twice`.
- T17: `timeout_negative_interval`, `timeout_zero_interval`.
- T18: `timeout_empty`, `timeout_just`, and a holdout probe.
- T19: `timeout_empty_never_completes`.
- T20: `timeout_two_subscribers`.
- T21: `timeout_closure_values`, and a holdout probe.
- T22: none with a golden; the oracle ended the process for both probes written for it, and the
  probes that bound the case are listed under "Ended the process".
- T23: `timeout_downstream_demand`.
- T24: `timeout_send_inside_closure`.
- T25: `timeout_repeated_demand`.
- T26: `timeout_none_then_finite`.
- T27: `timeout_element_before_request`.
- M1: `measure_properties_init`, `measure_properties_operator`.
- M2: `measure_options_never_used`.
- M3: `measure_first_element`, and a holdout probe.
- M4: `measure_later_elements`, and a holdout probe.
- M5: `measure_same_now`.
- M6: `measure_time_back`, and a holdout probe.
- M7: `measure_distance_calls`, and a holdout probe.
- M8: `measure_demand`, and a holdout probe.
- M9: `measure_returned_demand`, and a holdout probe.
- M10: `measure_finished`, and a holdout probe.
- M11: `measure_failure`, and a holdout probe.
- M12: `measure_cancel`.
- M13: `measure_just`, and a holdout probe.
- M14: `measure_sequence_fixed_now`, `measure_sequence_growing_now`, and a holdout probe.
- M15: `measure_immediate_sequence`.
- M16: `measure_two_subscribers`, and a holdout probe.

## Probes of each symbol

The items above give each operator, structure, property, and initializer its normal case, a
boundary, and an interaction, as "Boundaries and interactions of each symbol" assigns them. These
probes take the cases that section names and the items do not:

- Boundaries and interactions of Output and Failure: `debounce_optional_output`,
  `delay_optional_output`, `measure_optional_output`, `throttle_optional_output`,
  `timeout_optional_output`.
- Boundaries and interactions of receive(subscriber:): `debounce_receive_subscriber_direct`,
  `delay_receive_subscriber_direct`, `measure_receive_subscriber_direct`,
  `throttle_receive_subscriber_direct`, `timeout_receive_subscriber_direct`.
- Boundaries and interactions of the initializers: `debounce_init_from_properties`,
  `debounce_init_same_as_operator`, `delay_init_from_properties`, `delay_init_same_as_operator`,
  `measure_init_from_properties`, `measure_init_same_as_operator`, `throttle_init_from_properties`,
  `throttle_init_same_as_operator`, `timeout_init_from_properties`, `timeout_init_same_as_operator`.
- Boundaries and interactions of the operators: `debounce_just_sink`, `debounce_then_timeout`,
  `delay_then_measure`.
- Boundaries and interactions of the operators and the properties: `timeout_empty_with_closure`.
- Boundaries and interactions of the properties: `debounce_properties_boundary`,
  `debounce_properties_use`, `delay_properties_boundary`, `delay_properties_use`,
  `measure_properties_use`, `throttle_properties_boundary`, `throttle_properties_use`,
  `timeout_properties_boundary`, `timeout_properties_use`.
- Boundaries and interactions of the structures: `debounce_erased`, `debounce_map_collect`,
  `delay_erased`, `delay_map_collect`, `measure_erased`, `measure_map_collect`, `throttle_erased`,
  `throttle_map_collect`, `timeout_erased`, `timeout_map_collect`.

## Compile probes

One per entry of `api-docs` for the area, named there under `compileProbe`; the conformance to
`Publisher`, the two type aliases, and `receive(subscriber:)` of each publisher share
`compile_conformances_<Type>`. Each refers to the symbol with the documented types (an operator
called inside a generic function and assigned to a variable of its result type, an initializer
assigned to a variable of its function type, a property to a key path, a type built with its
initializer) and records `compiles`, so that a build on the Mac confirms the signature and a build
on Linux the declaration. K1 to K3 have compile probes of their own ("Probes per item").

`compile_Debounce_dueTime`, `compile_Debounce_init`, `compile_Debounce_options`,
`compile_Debounce_scheduler`, `compile_Debounce_upstream`, `compile_Delay_init`,
`compile_Delay_interval`, `compile_Delay_options`, `compile_Delay_scheduler`,
`compile_Delay_tolerance`, `compile_Delay_upstream`, `compile_MeasureInterval_init`,
`compile_MeasureInterval_scheduler`, `compile_MeasureInterval_upstream`,
`compile_Publisher_debounce`, `compile_Publisher_delay`, `compile_Publisher_measureInterval`,
`compile_Publisher_throttle`, `compile_Publisher_timeout`, `compile_Throttle_init`,
`compile_Throttle_interval`, `compile_Throttle_latest`, `compile_Throttle_scheduler`,
`compile_Throttle_upstream`, `compile_Timeout_customError`, `compile_Timeout_init`,
`compile_Timeout_interval`, `compile_Timeout_options`, `compile_Timeout_scheduler`,
`compile_Timeout_upstream`, `compile_conformances_Debounce`, `compile_conformances_Delay`,
`compile_conformances_MeasureInterval`, `compile_conformances_Throttle`,
`compile_conformances_Timeout`, `compile_type_Debounce`, `compile_type_Delay`,
`compile_type_MeasureInterval`, `compile_type_Throttle`, `compile_type_Timeout`.

## Probes and holdout

243 public probes, 44 of them compile probes, and 64 holdout probes (20.8% of the 307). Every
Unspecified item but T22 has at least one public probe (T22 is under "Ended the process") ("Probes per item"); every entry of `api-docs` has at
least three public probes besides its compile probe.

Every holdout probe is the sibling of one public probe and names it in its header: the same calls in
the same order with other inputs (other lengths, dates, start times, and demands; elements raised by
100, options 9 in place of 3, the other error case, the other value of `latest`). The 64 siblings
are of 64 different public probes, each named above under its item or its symbol, so no behavior is
observed by the holdout alone (R60 of `.claude/agents/nashi-probe-author.md`). No holdout probe
makes a call that the items ask for as "last step, alone".

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 33) of this area. Both public probes written for T22
ended the oracle host's process in every run; the oracle keeps no record of a probe that ends, so
no golden exists. The fault is not in the probes' own code. The probes were removed (R64).

- Call: `sink(receiveCompletion:receiveValue:)` on `subject.timeout(1, scheduler:
  ImmediateScheduler.shared)` (probes `timeout_immediate_subscribe` and `timeout_immediate_send`,
  removed). The process ended inside that call, before it returned; the second probe's
  `send(1)` was never reached.
- Receiver and state: a `Publishers.Timeout<PassthroughSubject<Int, Never>, ImmediateScheduler>`
  to which nothing had subscribed; its upstream had sent nothing and had not ended.
- Inputs: the interval 1, no options, no closure.
- What is known of the path: the subject hands its subscription over inside the call; the timeout
  subscriber then calls the repeating form of `schedule` before the downstream gets its
  subscription (T2, `timeout_first_period`); and `ImmediateScheduler` runs the action of the
  repeating form once inside that call (`docs/spec/Combine/Schedulers.md`, I4). So the timer's
  action runs before the downstream has received its subscription.
- Precondition: a run of the timer's action, while the stream is live, comes after the subscriber
  has handed its subscription to the downstream. The recorded case fails it, and no golden
  contradicts it: in every golden the timer's actions are run after the hand-over, and an action
  run at the earliest instant after it times out normally (`timeout_early_action_by_hand`, T9).
  Nashi traps when the precondition fails, and nowhere else.
- Bounded so far by: `timeout_first_period` (the same subscription over the clock scheduler, the
  timer stored and not run) and `timeout_early_action_by_hand` (the next state, the action run
  right after the hand-over). Neither uses `ImmediateScheduler`, and neither uses a scheduler that
  runs anything inside a call of `schedule`. The cases B1 to B4 below close that (sendback of
  cycle 33, R64); their goldens were recorded in cycle 48, and none of them ended the process.

### Cases that bound the recorded call

Each case is public, stays on the side of the precondition that holds, and is written so that the
statement that comes nearest the recorded call is the last one of its probe and nothing is
observed after it ("last step, alone"). Elements are sent only after `sink` or `subscribe`
returned; no case sends an element to a subscriber that has no subscription, requests `.none`, or
hands over a second subscription (the calls earlier memos record near an end of the process).

- B1. One step short, `ImmediateScheduler` itself: the publisher built and read, nothing
  subscribed. `let s = PassthroughSubject<Int, Never>()` and
  `let p = s.timeout(1, scheduler: ImmediateScheduler.shared)`, the recorded receiver exactly.
  Recorded: `p.upstream === s`; `p.interval.magnitude` (an `Int`; the stride of
  `ImmediateScheduler` has no other readable state, `docs/spec/Combine/Schedulers.md`);
  `p.options == nil`; `p.customError == nil`. `ImmediateScheduler` is a structure without
  identity, so `scheduler` is recorded by use: `p.scheduler.minimumTolerance.magnitude`, and a
  flag set by `p.scheduler.schedule { }` read directly after that call. Expected from T1: the
  values given, and building calls nothing. The same through
  `Publishers.Timeout(upstream: s, interval: 1, scheduler: ImmediateScheduler.shared, options:
  nil, customError: nil)`. The same with a closure, on a subject whose failure is the probe's
  error: the probe's counter is 0 after building, and the stored closure called by the probe
  returns `e` and raises the counter to 1. The boundary of this case is the interval: 0, and a
  literal `1.0` (the stride is expressible by a floating-point literal), read back the same way.
  Open answer: whether anything of T1 differs when the context is `ImmediateScheduler` (a
  closure called, a property that does not hold what was given).
- B2. One step short, `ImmediateScheduler` itself, subscribed, the upstream's subscription
  withheld. The manual upstream of "Means of observation", which keeps the subscriber and hands
  it nothing; `manual.timeout(1, scheduler: ImmediateScheduler.shared)` subscribed with the
  probe's downstream through `subscribe(_:)`. Recorded after `subscribe(_:)` returned: how many
  subscribers the manual upstream was given (1), and the downstream's log. By T2 and T3 the
  first call of the scheduler and the downstream's subscription both come with the upstream's
  subscription, so the expected log is empty; the open answer is whether the downstream has a
  subscription already, and whether a timeout was delivered (a completion in the log) although
  no subscription arrived. The probe ends there: it hands no subscription over, sends nothing,
  and calls nothing of the publisher's subscriber. Last step, alone.
- B3. The nearest other scheduler, the same call. "The half-immediate scheduler", a class of the
  probe with the time type, stride, options type, `now` (1000), and `minimumTolerance` (7) of
  the clock scheduler, and the same log. Its two one-shot forms (`schedule(options:_:)` and
  `schedule(after:tolerance:options:_:)`) append their record and then run the action inside the
  call, as `ImmediateScheduler` does. Its repeating form appends its record, stores the action
  without running it, and returns a cancellable of the probe that logs `cancel()`; a cancelled
  action stays in the store. This differs from `ImmediateScheduler` in one thing: the timer's
  action does not run inside the call that schedules it, so the precondition holds. Publisher:
  `subject.timeout(50, scheduler: half, options: Options(3))` into
  `sink(receiveCompletion:receiveValue:)`, the recorded call; the cancellable `sink` returns is
  kept to the end of the probe. Steps, each recorded with the scheduler's log (method, date,
  interval, tolerance, options), the cancellables' log, the number of stored actions, and what
  the sink has received:
  - after `sink` returned: by T2 and T3 two calls of the repeating form are expected (at the
    hand-over, and at the request `sink` makes), the first timer cancelled, and nothing
    received. Open: whether both calls are made, in which order with the cancel, and whether
    the sink has received anything;
  - after `subject.send(1)`: by T6 and T7 the element is expected to go through
    `schedule(options:_:)`, which here runs at once, so the open answer is whether the sink has
    the element when `send` returns, and whether the new timer is scheduled before or after the
    element reached the sink (the sink's closure records the length of the scheduler's log);
  - after `subject.send(completion: .finished)`: by T12 expected inside the call; whether the
    last timer is cancelled and the sink has exactly one completion.
  Boundary: the interval 0 (the date of the repeating call equals `now`, nothing delivered until
  a stored action is run). The same case with the manual upstream and the probe's downstream
  records in addition what `receive(_:)` returns to the upstream and the upstream subscription's
  log.
- B4. The nearest state, the timer's action run right after the hand-over, with the scheduler of
  B3 and the receiver of the recorded call. After `sink` returned, the probe runs one stored
  action by hand, `now` unchanged: in one case the action stored last (the live timer), in
  another the action stored first (scheduled at the hand-over, cancelled since). Recorded: what
  the sink received (`.finished` expected in both, by T8 and T9), the cancellables' log, and the
  scheduler's log after it. With the closure, on a subject whose failure is the probe's error:
  `.failure(e)` and the counter 1; here the failure itself goes through whichever path the
  publisher uses, and the open answer is whether it reaches the sink inside the action. After
  the timeout one more `subject.send(2)`: nothing more is received (T11). Last step, alone.

Not to be written as a probe, since each fails the precondition as the recorded case does: a
subscription of `timeout` over `ImmediateScheduler` whose upstream hands over a subscription
(a subject, `Just`, `Empty`, a sequence publisher, or the manual upstream once it hands one over),
whatever the interval, the options, the closure, or the subscriber; and a scheduler of the probe
whose repeating form runs its action inside the call. The first is the recorded case with other
inputs. The second is reached by analogy only and stands under "Not probed".

Probes of these cases, written by the probe author from B1 to B4; names relative to
`conformance/probes/Combine/Timing/`, holdout probes counted and not named (R56):

- B1: `timeout_immediate_properties_operator` (and a holdout probe),
  `timeout_immediate_properties_init`, `timeout_immediate_properties_closure`,
  `timeout_immediate_properties_boundary` (0 and `1.0`).
- B2: `timeout_immediate_withheld_subscription` (last step, alone).
- B3: `timeout_half_immediate_sink` (ends after `sink`), `timeout_half_immediate_send` (and a
  holdout probe; ends after `send(1)`), `timeout_half_immediate_finished` (and a holdout probe;
  ends after `.finished`), `timeout_half_immediate_zero_interval` (the interval 0),
  `timeout_half_immediate_manual` (the manual upstream and the probe's downstream).
- B4: `timeout_half_immediate_live_action`, `timeout_half_immediate_cancelled_action`,
  `timeout_half_immediate_live_action_closure` (and a holdout probe),
  `timeout_half_immediate_cancelled_action_closure`, `timeout_half_immediate_send_after_timeout`
  (`send(2)` after the timeout; last step, alone).

### Answers of B1 to B4

From the goldens of cycle 48; each answer is what the existing implementation already did, and
the precondition above stands as stated.

- B1: nothing of T1 differs over `ImmediateScheduler`: the properties hold what was given,
  building calls nothing, and the closure is called only when the probe calls it
  (`timeout_immediate_properties_closure`).
- B2: the upstream was given one subscriber, the downstream has no subscription, and no
  completion was delivered (`timeout_immediate_withheld_subscription`). So the process does not
  end while the upstream's subscription is withheld.
- B3: after `sink`, two calls of the repeating form, then the first timer cancelled, nothing
  received (`timeout_half_immediate_sink`). After `send(1)`: the timer is cancelled, a new one
  scheduled, then the element goes through `schedule(options:_:)` and reaches the sink inside
  `send` (`timeout_half_immediate_send`). After `.finished`: the live timer is cancelled, then the
  completion goes through `schedule(options:_:)` and the sink has exactly one completion
  (`timeout_half_immediate_finished`).
- B4: the live action and the first, cancelled action both time out: the live timer is cancelled
  and the completion reaches the sink inside the action, with no further scheduler call
  (`timeout_half_immediate_live_action`, `timeout_half_immediate_cancelled_action`); with the
  closure, the closure is called once, before the failure reaches the sink
  (`timeout_half_immediate_live_action_closure`). A `send(2)` after the timeout calls nothing and
  delivers nothing (`timeout_half_immediate_send_after_timeout`).

## Not probed

What a probe cannot ask, recorded so that the choice is on record as unobserved (R62).

- Whether the five publishers have conformances the pages do not list (`Equatable`, `Sendable`),
  and whether the four initializers shown without default values have any: a probe must build on
  both sides, so a use that the pages say does not exist cannot be asked. Nashi declares what
  the pages show.
- The operators over the schedulers of Foundation and Dispatch, with real time, and how far a
  delivery may lie from its date within a tolerance: out of this area, and not reproducible
  without a clock the probe owns. The tolerance is observed only as the value handed to the
  scheduler.
- Elements, requests, and cancellations that arrive from several threads at once: every probe
  runs on one thread.
- What `options` of `measureInterval` is used for when the answer to M2 is that the scheduler is
  never called: nothing a probe can observe then depends on it.
- Choices the implementation makes where no golden decides (R62), each with the inputs that would
  settle it:
  - `throttle`, a completion while an element is held but no emission is scheduled (demand
    `.none`): Nashi schedules the completion by itself and drops the element. Settled by a
    `PassthroughSubject` upstream, no request, one element, then `.finished`.
  - `timeout`, demand the downstream returns from `receive(_:)` when an element's action runs:
    Nashi requests it from the upstream without restarting the timer. Settled by the manual
    upstream, a downstream returning `.max(2)`, and advancing past the element's action.
  - `timeout`, an element's action that runs after the timeout: it delivers nothing. Settled by
    sending an element and running the timer action by hand before the element's action.
  - `delay`, demand the downstream returns after the upstream completed: it is not requested.
    Settled by an element and `.finished` before advancing, with a downstream returning `.max(1)`.
  - `timeout`, a request after the upstream completed and before the scheduled completion ran:
    it is swallowed and starts no timer; a timer action run in that window does nothing, so
    "live" in T8 means before the upstream's completion was received. Settled by `.finished`
    from the manual upstream, then `request(.max(1))` or the stored timer action run by hand,
    before the stored completion action.
  - `debounce`, a request after `cancel()` or the completion: the demand is still counted, and
    nothing can use it. Settled only by a request after the end, which earlier memos record near
    an end of the process.
  - `throttle`, a request after the upstream completed while an element is held without demand:
    the request reads `now` and schedules an emission besides the completion already scheduled;
    run before the completion's action, that emission delivers the element, run after it, nothing.
    Settled by `throttle(for: 50, scheduler: clock, latest: true)`, no request, one element,
    `.finished`, `request(.max(1))`, and the two stored actions run by hand in either order.
  - The description of each subscription the downstream receives ("Debounce", "Delay",
    "MeasureInterval", "Throttle", "Timeout", the operator's name, as in the other operators of
    Nashi) and its mirror. Settled by a downstream that records `String(describing:)` of its
    subscription and `Mirror(reflecting:).children.count`.
  - `timeout` over a scheduler other than `ImmediateScheduler` whose repeating form runs the
    action inside the call: Nashi applies the precondition of "Ended the process" and traps, as
    for `ImmediateScheduler`; the simulator was observed with `ImmediateScheduler` only. Settled
    only by `subject.timeout(50, scheduler:)` into `sink` over such a scheduler of the probe,
    which is expected to end the process and is not asked for.
  - A second subscription handed to any of the five subscribers is cancelled, as in the other
    operators of Nashi. Settled only by a call the earlier memos record as ending the process.

## Additional virtual-time collection observations

The fuzzer timing item adds public probes for the documented
[`Publisher.collect(_:options:)`](https://developer.apple.com/documentation/combine/publisher/collect(_:options:))
overload (also cited in the Reducing memo). Each uses the `.byTime(clock, 3)`
strategy, a manually advanced scheduler, one subscriber and finite positive
downstream requests. The oracle goldens record the following answers:

- `collect_by_time_deadline_demand`: the operator reads the clock and its minimum
  tolerance and schedules one repeating action before handing the downstream
  its subscription. The first action is due one interval after subscription.
  The initial request of one array requests one element upstream; after each
  element the operator requests one more, including when no array demand
  remains. Elements sent at the same tick as the deadline before the action
  runs belong to the pending array: the first action delivers [10, 20, 30].
  With no array demand the tick-6 action delivers nothing and retains [40].
  A second request of one array makes another upstream request of one element;
  the tick-9 action delivers [40]. Cancellation cancels the upstream and then
  the repeating action.
- `collect_by_time_completion_order`: a request of two arrays also requests
  one element upstream. The first repeating action delivers [11]. A normal
  completion with [22] pending cancels the repeating action and schedules two
  immediate actions, one for the pending array and one for completion. Neither
  runs inside the upstream completion call. The two actions deliver [22] and
  then the downstream completion.
- `collect_by_time_cancel_pending`: cancellation with two pending elements
  cancels the upstream before cancelling the repeating action; neither the
  pending elements nor a later send reaches the downstream.

These observations apply to the public overload with the by-time strategy.
The API list and Linux declarations still lack the overload, its publisher
and its strategy type. Implementation awaits the spec author's declarations
and API entries.

### Further oracle answers (time-based collect)

The four additional probes use the same three-tick scheduler. Their goldens
record the following behavior.

- `collect_by_time_empty_windows`: the repeating action runs at ticks 3 and 6
  under a demand of three arrays but delivers no empty arrays. After an
  element arrives at tick 7, the action at tick 9 delivers [71].
- `collect_by_time_failure_pending`: failure at tick 2 cancels the repeating
  action, discards the pending array, and schedules one immediate action.
  The action delivers failure at tick 2 when the clock is advanced to tick 6.
- `collect_by_time_completion_exhausted`: normal completion schedules delivery
  of the pending [92] and then completion even though delivery of [91] used
  the only requested array. Both actions run at tick 5. A later request at
  tick 9 does not request anything upstream.
- `collect_by_time_returned_demand`: returning one additional unit of demand
  from delivery of [101] allows delivery of [102] at the next deadline.
  Returning zero from that delivery leaves no demand for [103] at tick 9.
  No additional upstream request is attributable to the returned demand;
  each upstream element independently causes a request of one.

The probes record upstream requests and cancellation through `handleEvents`,
scheduler calls and their arguments, and downstream arrays and completion in
one ordered event log. No holdout coverage is added by these observations.

## Widened fuzzer timing observations

- `debounce` and `delay` deliver a queued normal completion even after cancellation
  (`conformance/regressions/Combine/s4746.json`, `s5822.json`). `delay` also delivers
  an earlier queued element in that state (`s8666.json`).
- `throttle` with `latest: false`, after two emissions exhaust demand, delivers the new
  element sent after a request instead of the element sent without demand in the intervening
  interval (`conformance/regressions/Combine/s18387.json`). H12 still records that an
  initially demandless subscription with `latest: true` can deliver its waiting element
  on request.

### Further oracle answers for widened timing cases

The new public goldens record these demand and failure states.

- `throttle_initial_zero_demand_{true,false}_{inside,outside}`: no initial
  downstream request. An element arrives at 1000 and two more arrive at
  either 1010 (within 50 ticks of the first arrival) or 1100 (outside that
  interval). Five ticks after the last arrivals, the downstream requests one
  element, and the clock advances past all deadlines without another send.
  The logs distinguish whether either setting of `latest` retains an
  element, which element it retains, and whether the request schedules
  delivery.
- `throttle_exhausted_zero_demand_{true,false}_{inside,outside}`: the same
  sequence, except the first element consumes the only requested unit at
  1000. The logs distinguish arrivals before and after the last emission's
  interval, whether they schedule or retain an element without demand, and
  whether a later request alone causes delivery. The manual upstream,
  scheduler and downstream record ordered requests, scheduling arguments,
  clock reads and delivered values with virtual times.
- `delay_failure_then_cancel_pending` and
  `debounce_failure_then_cancel_pending`: request unlimited demand, send
  one element at 1000, send failure at 1020 while delivery is pending, and
  cancel before running any scheduled completion. Advance to 2000. The
  ordered log distinguishes failure delivery, any pending value delivery,
  upstream cancellation and scheduler cancellation.

- For `latest: true`, all four initial and exhausted demand probes deliver the last
  arrival (3) on request. Before the first emission or after a quiet interval the
  request schedules immediately. Within an interval after the first emission it
  schedules at 1050, with minimum tolerance 7.
- For `latest: false`, the initial inside case delivers 1 at 1050, and the exhausted
  inside case delivers 2 at 1050. Both outside cases deliver 2 at 1150. No action is
  scheduled before the request in any of these four probes. The interval for the
  unscheduled first element starts with the first arrival when there is no live
  interval, and otherwise ends at the existing interval boundary.
- `delay_failure_then_cancel_pending` delivers the queued value at 1050 and failure
  at 1070. `debounce_failure_then_cancel_pending` cancels the waiting repeating
  action at 1020 and delivers only the failure at 1020. Neither cancellation after
  upstream failure cancels the upstream subscription or the scheduled completion.

### Oracle answers for throttle deadline observations

For the `latest: false` cases above, the request occurs before the retained
element's interval ends. The following public probes record requests at
the interval boundary and strictly after the boundary.
Each requests one element and advances to 2000 with no further sends.

- `throttle_initial_first_request_{at,after}_deadline`: the downstream
  requests nothing initially, upstream sends 1 at 1000, and the downstream
  requests at 1050 or 1051.
- `throttle_exhausted_inside_first_request_{at,after}_deadline`: delivery
  of 1 at 1000 exhausts demand; 2 arrives at 1010, within the interval
  ending at 1050. Request at 1050 or 1051.
- `throttle_exhausted_outside_first_request_{at,after}_deadline`: delivery
  of 1 at 1000 exhausts demand; 2 arrives at 1100 after the preceding
  interval, with the new interval ending at 1150. Request at 1150 or 1151.

The ordered logs record the scheduler's calls, arguments and execution
times, as well as downstream deliveries. In all six cases the request schedules
immediate delivery of the retained element without reading the scheduler’s minimum tolerance.
The additional `throttle_exhausted_inside_first_request_after_arrival_interval`
probe requests at 1070, after both the preceding emission's interval and
50 ticks from the retained element's arrival. It also schedules immediate delivery
of 2 at 1070. The retained element therefore survives the deadline until delivered
or superseded by a new arrival. The regression `s18387.json` records delivery of
the new arrival following the request at the deadline. Nashi keeps the deadline
until the scheduled action executes, so an arrival in a new interval can replace
the retained element before that action runs.
