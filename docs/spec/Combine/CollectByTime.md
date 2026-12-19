<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/CollectByTime

Spec memo for `collect(_:options:)` of `Publisher`, its strategy type
`Publishers.TimeGroupingStrategy`, and the publisher it returns, `Publishers.CollectByTime`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item states the inputs that make
the open answers differ and the value that tells them apart. Goldens of the area are recorded in
`conformance/goldens/Combine/CollectByTime/`, and the recorded answers are summarized below under "Oracle answers".

## Sources

Fetched 2026-12-18, one page at a time, 1.5 seconds apart, as the page data the documentation site
renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [collect] | https://developer.apple.com/documentation/combine/publisher/collect(_:options:) |
| [Strategy] | https://developer.apple.com/documentation/combine/publishers/timegroupingstrategy and its case pages `bytime(_:_:)`, `bytimeorcount(_:_:_:)` |
| [CollectByTime] | https://developer.apple.com/documentation/combine/publishers/collectbytime and its member pages `init(upstream:strategy:options:)`, `output`, `failure`, `upstream`, `strategy`, `options` |
| [Processing] | https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers (demand, and the list of buffering and timing operators) |

`publishers/collectbytime/receive(subscriber:)` answered 404: no page exists for it.

Statements about `Publisher`, `Subscriber`, `Subscription`, and `Subscribers.Demand` rest on
`docs/spec/Combine/Protocols.md`; about `PassthroughSubject` on `docs/spec/Combine/Subjects.md`;
about `Scheduler` and `ImmediateScheduler` on `docs/spec/Combine/Schedulers.md`; about `collect(_:)`
by count on `docs/spec/Combine/Reducing.md`.

## Scope

- In: the 13 entries `api-docs/Combine.json` lists under the area `Combine/CollectByTime`: the
  operator; the enumeration and its two cases; the structure, its conformance to `Publisher`, its
  two type aliases, `receive(subscriber:)`, its initializer, and its three properties.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: `collect()` and `collect(_:)` by count (`Combine/Reducing`); the schedulers of Foundation and
  Dispatch and `Timer`, which the example of [collect] uses.

### The declarations

- The operator is an instance method of `Publisher`, generic over `S`, a `Scheduler`. It takes an
  unlabelled `strategy: Publishers.TimeGroupingStrategy<S>` and `options: S.SchedulerOptions?` with
  the default `nil`, and returns `Publishers.CollectByTime<Self, S>`. [collect]
- `Publishers.TimeGroupingStrategy<Context>` is an enumeration generic over a `Scheduler`. Its
  page lists two cases and no conformance. The values of both cases have no labels: `byTime` holds
  the scheduler and a stride of its time type; `byTimeOrCount` holds these two and an `Int`.
  [Strategy]
- `Publishers.CollectByTime<Upstream, Context>` is a structure generic over a publisher and a
  scheduler; `Publisher` is the only conformance listed. `Output` is an array of the upstream's
  output and `Failure` is the upstream's. The stored properties `upstream`, `strategy`, and
  `options` (optional) are all `let`. The initializer takes the three, with no default value for
  `options`. [CollectByTime]

### Decisions taken from the pages

- `receive(subscriber:)` has no page; its entry cites the requirement of `Publisher`, with a
  `where` clause written from the two type aliases.
- No conformance is declared that no page lists: the enumeration is neither `Equatable` nor
  `Hashable`, and nothing is `Sendable`.
- The scheduler and the length of time are reached only through `strategy`: the structure has no
  property of its own for them.
- The operator, initializer, and `receive(subscriber:)` are in
  `Sources/Combine/PublishersCollectByTime.swift`.

## Documented behavior

- The operator gathers the upstream's elements and emits them as arrays on a schedule, given by a
  scheduler and a length of time. At the end of each interval it sends one array holding what it
  gathered. [collect]
- With `byTime` an array is published periodically; with `byTimeOrCount` it is published
  periodically or when the buffer has reached the greatest size given. [Strategy]
- When the upstream finishes before the buffer is full, the elements received so far are sent as
  an array, which may be shorter. [collect]
- When the upstream fails, the error is passed to the downstream in place of the output. [collect]
- For a request of n arrays the page says the upstream is asked for the count times n elements. It
  does not say what the count is for `byTime`, which has none. [collect]
- `options` are the scheduler options used for the strategy. [collect], [CollectByTime]
- The example groups the dates of a one-second timer by five seconds and shows one array of five
  consecutive dates. [collect]
- The operator bundles elements until a count or a length of time is exceeded; it is listed among
  those after which a subscriber may ask for an unlimited number. [Processing]

## Means of observation

No wall clock is read, nothing sleeps, and no scheduler of Foundation or Dispatch is used: the
probe owns the clock (R20, R21). The scheduler, the manual upstream, the downstream, and what a
probe records of a step are those of "Means of observation" in `docs/spec/Combine/Timing.md`: a
clock scheduler of the probe that logs each call of its three `schedule` methods and stores the
action without running it; "advance to t" runs the due actions in the order of their dates; "by
hand" runs one stored action without changing `now`.

Unless an item says otherwise: `now` is 1000 at the start; `minimumTolerance` is 7; the length of
time is 50 ticks; the count of `byTimeOrCount` is 3; the options are `Options(3)`; the upstream is
the manual one; the downstream has requested `.unlimited` before the first element and returns
`.none` from `receive(_:)`; elements are 1, 2, 3, ... in order; the failure is a value of an error
enumeration of the probe. "Both strategies" means one probe, or one key, for each case.

An item marked "last step, alone" comes near a call that ended the process in another area, or
gives an input the pages do not cover: its call is the last statement of a probe that observes
nothing else after it (R64).

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `p.collect(.byTime(s, 50))`, `p.collect(.byTimeOrCount(s, 50, 3))`, the same with
  `options:`, and the stride written as `.seconds(1)` and `.milliseconds(500)` build, and whether
  the result can be assigned to `Publishers.CollectByTime<P, S>` written out in full. The build
  decides; `api-docs` is corrected from a diagnostic (R28).
- K2. Whether a `switch` over the two cases builds without a default, binding two and three
  values.

### P: properties and subscribing

- P1. What the properties hold: `upstream` (by identity); `strategy`, matched with a `switch`: the
  case, the scheduler (`===`), the stride, the count; `options` (3, and `nil` when left out).
  Through the operator and through the initializer, for both strategies. Whether building the
  publisher calls the scheduler or reads `now` or `minimumTolerance` (log and counters before any
  subscriber).
- P2. Strategy values at a boundary: a stride of 0 and of -50 and a count of 0 and of -1, stored
  and read back with nothing subscribed: unchanged, or corrected.
- P3. On subscribing, both strategies: after the upstream handed over its subscription, whether the
  downstream has its subscription at once or only after an action ran; and where the scheduler was
  called, before or after the downstream got it (one log shared by scheduler, upstream, and
  downstream).
- P4. What the upstream is asked for and when, with a downstream that has requested nothing, for
  both strategies: nothing, `.unlimited`, or a number; and whether that happens before or after
  the downstream got its subscription.
- P5. What subscribes to the upstream and what the downstream receives: whether the subscription is
  the upstream's own object, and `String(describing:)` and the number of mirror children of both.

### G: grouping by time

- G1. Which method of the scheduler makes the period: the repeating form once, or a one-shot form
  again for each period. The log after subscribing and after each of three advances by 50: the
  method, the options (3; `nil` when left out), the date, the interval, the tolerance (7, zero, or
  another), and the reads of `now` and `minimumTolerance`.
- G2. When the first period begins: at the subscription, at the first request, or at the first
  element. Subscribe at 1000, request at 1010, send 1 at 1030, advance in steps to 1050, 1060, and
  1080; the advance in which `[1]` arrives tells the three apart.
- G3. Groups over several periods: 1 and 2 at 1010 and 1020, 3 at 1060, 4 at 1140, advance to
  1200: the arrays, the `now` at each, and whether later periods keep the first one's grid (1050,
  1100, 1150) or start anew at an element.
- G4. A period without elements: advance to 1050 and 1100 with nothing sent: no event, or an empty
  array at each; and the same for an empty period between two filled ones.
- G5. The boundary: an element sent when `now` is 1050 before the stored action is run, and one
  sent directly after it ran: which array holds each.
- G6. Whether an array is delivered inside the timer's action or through a further call of the
  scheduler: the scheduler's log and the downstream's after running the timer's action alone by
  hand.
- G7. The timer's action run by hand before its date with one element held: delivered at once, or
  a date is checked first.
- G8. An element sent from inside the downstream's `receive(_:)` while an array is delivered: in
  the next array, in one of its own, or lost (advance by two more periods).
- G9. A length of zero, then a negative one (-50), clock scheduler, "last step, alone": the
  scheduler's log after subscribing, the interval being passed unchanged or corrected.

### C: grouping by time or count

- C1. Three elements at 1010 with the count 3: whether `[1, 2, 3]` arrives inside the third
  `receive(_:)` of the operator, or through a call of the scheduler (which method, options, and
  tolerance); and the `now` at which it arrives.
- C2. What an array sent for the count does to the period: after C1 send 4 at 1020 and advance to
  1050, 1060, and 1070: `[4]` at 1050 means the grid is kept, at 1060 that the period starts anew
  at the full buffer, at 1070 at the next element. The scheduler's log shows whether the running
  timer was cancelled and another made.
- C3. The period passing first: 1 and 2 at 1010, advance to 1050, then 3, 4, 5 at 1060: `[1, 2]`
  at 1050 and `[3, 4, 5]` at the third of them, so the count starts anew after a timed array.
- C4. Seven elements at one instant, then an advance to 1050: `[1, 2, 3]`, `[4, 5, 6]`, and `[7]`
  at the boundary. Where C1 found a call of the scheduler, also the arrays when all seven arrive
  before any stored action is run.
- C5. A period that ends directly after an array was sent for the count: no event or an empty
  array.
- C6. A count of 1: an array per element, and whether the timer is made at all.
- C7. A count of 0 with an unlimited request, two elements, and an advance to 1050: an array per
  element, one at the boundary, or none. Separately, a count of -1, "last step, alone", with no
  request before the one element. A negative count with a limited request is addressed in
  "Additional questions from implementation review" below.

### D: demand

- D1. What the upstream is asked for when the downstream requests `.max(2)`: for `byTimeOrCount`
  with the count 3, 6 as [collect] says, `.unlimited`, or another amount; for `byTime`, which has
  no count, the same question; for both, a request of `.unlimited`.
- D2. Two requests, `.max(1)` then `.max(2)`, before any element: the upstream's log after each.
- D3. A boundary reached without demand: no request, 1 and 2 sent, advance to 1050. Whether an
  array is sent nevertheless; if not, whether after `request(.max(1))` at 1060 the elements come at
  once, at the next boundary, or never, and whether 3 sent at 1070 is in the same array.
- D4. The count reached without demand, `byTimeOrCount`: no request, four elements, then
  `request(.max(1))`, then an advance by two periods: whether one array of 3, one of 4, or none
  arrives, and when.
- D5. Demand used up: `.max(1)`, an element in each of three periods: how many arrays arrive, and
  what becomes of the elements of the later periods after a further `.max(1)`.
- D6. The demand the downstream returns from `receive(_:)`: initial `.max(1)`, returning `.max(1)`
  for the first array and `.none` for the second, an element in each of three periods: the number
  of arrays, and whether the upstream is asked again and for how much. For `byTimeOrCount` once
  with a timed array and once with one sent for the count.
- D7. What the operator's `receive(_:)` returns to the manual upstream for each element: for the
  elements before a full buffer, for the one that fills it, with limited and unlimited demand.
- D8. Elements beyond what was requested: the manual upstream sends 5 elements after a request of
  `.max(1)` with the count 3: kept, sent, or dropped.
- D9. `request(.none)` on the subscription, "last step, alone", live stream.
- D10. A request made inside `receive(subscription:)` of the downstream against one made after it:
  the same log of scheduler and upstream, or another order.

### E: the end of the upstream

- E1. `.finished` with 1 and 2 held at 1020, both strategies: whether `[1, 2]` and the completion
  arrive inside the operator's `receive(completion:)`, or through a call of the scheduler (which
  method and options), in which order, and at which `now`.
- E2. `.finished` with nothing held, before any element and after a timed array: the completion
  alone, or an empty array before it.
- E3. `.finished` with elements held and no demand: whether the array is sent in excess of the
  demand, dropped with the completion sent, or both held until a request; then `request(.max(1))`.
  If the completion was already delivered, that request is "last step, alone" in a second probe.
- E4. `.failure` with 1 and 2 held: the failure alone, as [collect] says, or the array before it;
  inside the call or through the scheduler.
- E5. What becomes of the timer at the end: whether its `cancel()` was called after `.finished`
  and after `.failure`, and whether its stored action, run by hand afterwards, adds an event. Where
  E1 found a call of the scheduler, also the timer's action run by hand before the completion's.
- E6. Whether `cancel()` is called on the upstream subscription after `.finished`.
- E7. An element, and a second completion, from the manual upstream after `.finished`: each "last
  step, alone".
- E8. An upstream that ends inside the subscription: `Just(1)`, `Empty()`, and a sequence of 1 to 5
  with the count 3, unlimited demand: the arrays and the completion, and what is in the
  scheduler's log.

### X: cancellation

- X1. `cancel()` with 1 and 2 held at 1020, then an advance to 1100: no array and no completion, or
  one of them; the upstream's `cancel()` count; the timer's `cancel()` count.
- X2. The timer's stored action run by hand after `cancel()`: an event or none.
- X3. A second `cancel()`: the upstream's count again.
- X4. An element, `.finished`, and `.failure` from the manual upstream after `cancel()`, each in its
  own probe as its last step: no event, or one.
- X5. `cancel()` from inside `receive(_:)` while a timed array, an array sent for the count, and
  the array sent at `.finished` is delivered: whether anything follows, for the last whether the
  completion does.
- X6. `request(.max(1))` after `cancel()`: whether the upstream or the scheduler is called.
- X7. Where the end is delivered through the scheduler (E1): `cancel()` between the upstream's
  `.finished` and the running of that action: whether the array or the completion still arrives.

### I: interactions

- I1. One publisher value subscribed twice, the second at 1020: each subscriber its own timer and
  buffer; each has its own log and key (R65).
- I2. A second subscription handed to the operator's subscriber while the first is live, "last
  step, alone".
- I3. `ImmediateScheduler.shared` as the scheduler. Its repeating form runs the action once inside
  the call (`docs/spec/Combine/Schedulers.md`, I4), and subscribing `timeout` over it ended the
  process (`docs/spec/Combine/Timing.md`). So subscribing `subject.collect(.byTime(
  ImmediateScheduler.shared, 1))` is "last step, alone"; only when a golden exists for it are
  elements, a full buffer, and `.finished` asked of it. The nearest case that does not use it: the
  timer's action run by hand directly after subscribing, with nothing held.
- I4. The initializer given the operator's `upstream`, `strategy`, and `options`, and
  `eraseToAnyPublisher()`, behave as the operator's result: the logs of one timed array and one end.
- I5. `sink` as the downstream over a `PassthroughSubject`, and `flatMap` back to single elements:
  the values in order over two periods and the end.
- I6. What keeps the parts alive: whether the downstream and the upstream's subscription are
  released after `cancel()` and after the end while the probe still holds the operator's
  subscription and the stored actions (weak references read afterwards).

## Oracle answers

The following names refer to the public goldens in this area.

- K1–K2: the compile probes establish the declarations and the property probes switch over
  the cases exhaustively. `properties_operator_time`, `properties_operator_count`,
  `properties_initializer_time`, `properties_initializer_count`, and `properties_default_time`
  and `properties_default_count` establish P1: properties preserve their inputs and construction
  does no scheduling or clock reads. `properties_zero` and `properties_negative` establish P2:
  the boundary values are stored unchanged.
- P3–P5: `subscription_time`, `subscription_count` and both `subscription_identity` probes
  show one repeating schedule before the downstream subscription, no initial request, a distinct
  subscription described as CollectByTime, and six reflected children.
- G1–G9: `schedule_period`, `schedule_nil_options`, `period_origin`, `groups_over_periods`,
  `empty_periods`, `boundary_tie`, `early_timer_action`, `reentrant_element`, `interval_zero`,
  and `interval_negative` show a repeating schedule starting at subscription time plus interval,
  with the given options and minimum tolerance, one read each of now and tolerance. The timer
  emits nonempty groups directly, including when run early; values arriving after a tick (including
  reentrant values) belong to the next group. Zero and negative intervals pass through unchanged.
- C1–C7: `count_full`, `count_period_origin`, `count_after_timer`, `count_burst`,
  `count_empty_after_full`, `count_one`, `count_zero`, and `count_negative` show that reaching
  the count with demand reserves a group and schedules it with the immediate scheduling method.
  The repeating grid continues unchanged. Empty ticks emit nothing. Count one and zero emit
  single-element groups with unlimited demand. The negative-count observation has no demand and
  schedules no group for its one element.
- D1–D8 and D10: `request_amount_time`, `request_twice_time`, `request_amount_count`,
  `request_twice_count`, and `request_inside_subscription_time` and `request_inside_subscription_count`
  show finite time requests ask for one element, count requests multiply by the count, and
  unlimited requests remain unlimited. Time inputs return max(1), count inputs return none.
  `no_demand_boundary_time`, `no_demand_boundary_count`, `no_demand_count`, `exhausted_demand_time`,
  `exhausted_demand_count`, `excess_elements`, `returned_demand_time`, `returned_demand_count`,
  and `returned_demand_full` show that a buffer persists across ticks without demand, and that
  returned demand from timed groups increases group demand without another upstream request.
  Count groups reserve demand when scheduled. Positive demand returned by a full group
  requests more upstream elements but leaves group demand unchanged (`returned_demand_delivered_full`).
  These time-only requests refine the documented count-times-demand rule.
- E1–E8: `finish_buffered_time`, `finish_buffered_count`, `finish_empty_time`, `finish_empty_count`,
  `finish_after_group_time`, `finish_after_group_count`, `finish_without_demand_time`,
  `finish_without_demand_count`, `failure_buffered_time`, `failure_buffered_count`,
  `timer_after_finish_time`, `timer_after_finish_count`, `timer_after_failure_time`,
  `timer_after_failure_count`, `element_after_finish_time`, `element_after_finish_count`,
  `second_completion_time`, `second_completion_count`, and the synchronous Just, Empty and
  Sequence probes show that completion cancels the timer and schedules a nonempty final group
  even without demand, then schedules completion separately. Failure discards the remaining
  buffer and schedules the error. An already scheduled count group survives failure
  (`failure_pending_full_group`), refining the documented failure behavior.
  No upstream cancel is logged on completion; subsequent elements, completions, and old timer
  actions have no effect.
- X1–X7: the buffered, twice, inside timed/full/final group, and after-finish cancellation probes,
  the timer-after-cancel, element/finish/failure-after-cancel and request-after-cancel probes
  show cancellation cancels upstream then timer once; subsequent upstream events and timer actions
  are ignored. Already scheduled count groups still arrive (`cancel_pending_full_group`). Cancellation
  after upstream completion has no effect on already scheduled final delivery.
- I1–I6: the two-subscription and shared-strategy probes show independent timers and buffers.
  `duplicate_subscription_time` and `duplicate_subscription_count` show the duplicate subscription
  is cancelled. `immediate_properties` establishes property construction; subscription is only
  observed as a process-ending call below. `empty_action_early` emits nothing. The initializer,
  erased delivery, sink-flatmap, and optional output probes show equivalent delivery through
  those paths. The lifetime probes show downstream is retained after cancel and finish, while
  upstream subscription is released.

## Boundaries and interactions of each symbol

- `collect(_:options:)`. Normal: G3, C3. Boundary: no elements, no demand, the lengths and counts of
  G9 and C7. Interaction: I3, I5, E8.
- `Publishers.TimeGroupingStrategy` and its cases. Normal: P1. Boundary: P2, C6. Interaction: one
  strategy value given to two publishers, each with a timer of its own in the same scheduler's
  log.
- `Publishers.CollectByTime` and `receive(subscriber:)`. Normal: subscribing through either method
  gives the same logs. Boundary: I1. Interaction: I4.
- `Output` and `Failure`. Normal: an upstream of `Int`. Boundary: an upstream whose output is
  optional (a `nil` is an element of the array) and one that cannot fail. Interaction: E4.
- The initializer. Normal: P1. Boundary: `options: nil`. Interaction: I4.
- The three properties. Normal: P1. Boundary: P2. Interaction: the result's `upstream` subscribed by
  itself delivers single elements; the scheduler taken from `strategy` schedules for the probe.

## Not probed

- Whether the types have conformances the pages do not list: a use the pages say does not exist
  cannot be asked, since a probe must build on both sides.
- The operator over the schedulers of Foundation and Dispatch in real time: not reproducible
  without a clock the probe owns.
- Elements, requests, and cancellations from several threads at once: every probe runs on one
  thread.

## Answers to additional questions from implementation review

The public goldens from request `001797644954530-96cd8ee6` establish the following.

- `request_finite_zero_count` asks for two arrays with count 0 and forwards `.none` to
  upstream. The equivalent finite request with count -1 ended the process (below).
- `request_product_overflow` asks for `Int.max` arrays with count 2 and forwards unlimited
  demand. `request_product_near_limit` asks for `Int.max / 2` and forwards `.max(Int.max - 1)`.
- `cancel_pending_full_group` and `failure_pending_full_group` fill a count-three group and
  end the subscription before running its scheduled action. The group is still delivered in
  both cases, preceding the failure when the stored immediate actions run in scheduling order.
- `returned_demand_delivered_full` executes the first count-triggered action while the
  downstream returns `.max(2)`. It requests six more upstream elements, but sends no further
  groups when seven more elements arrive and two timed boundaries pass. The existing
  `returned_demand_full` changes the downstream answer before the first scheduled action runs,
  so that probe does not establish the effect of positive demand returned by the action.

## Probe coverage

The public probes in `conformance/probes/Combine/CollectByTime/` cover compile
declarations, stored properties and initialization, scheduler calls and clock
boundaries, count-triggered groups, finite and unlimited demand, completion and
failure, cancellation, and interactions with other publishers and subscribers.
For each strategy, two distinct publishers constructed from a single strategy value
are subscribed at different ticks, with separate upstream and downstream logs
and scheduler options.
The manual scheduler records each scheduling operation, advances only by
explicit ticks, and bounds the number of actions run per advance. Its stored
actions can also be invoked directly to observe early or cancelled work.

The holdout set samples the public behaviors for recurring groups, empty
periods, boundary ordering, early actions, count grouping and timer phase,
upstream demand and exhausted demand, completion, failure, and cancellation,
with different scheduler intervals, values or counts. The two public probes
that called `request(.none)` on live subscriptions were discarded after
the oracle recorded crashes. The adjacent safe observations remain (next section).

## Ended the process

The simulator oracle reported a crash for these public calls in request
`001797643142737-9b476620`:

- Subscribing a downstream that has requested nothing to a
  `Publishers.CollectByTime<PassthroughSubject<Int, Oops>, ImmediateScheduler>`
  constructed with `byTime(ImmediateScheduler.shared, 1)` and nil options.
  No production precondition for subscribing can be derived from this one
  observation. `immediate_properties` stops before subscription.
  `empty_action_early` observes an empty action with a manual scheduler.
- Calling `request(.none)` on the live downstream subscription of either
  strategy, with no prior demand, at tick 1000, interval 50, options 3, and
  count 3 for the count strategy. These are observations of zero initial
  demand requests. The crash was also recorded in request
  `001797644153130-5f164448`, after which both crashing probes were discarded.
  The tested live subscriptions require positive demand
  when a request is made. The existing `subscription_time` and
  `subscription_count` stop before the request, and `request_twice_time`
  and `request_twice_count` start with the nearest positive demand.

- In request `001797644954530-96cd8ee6`, calling `request(.max(2))` on the live downstream
  subscription of `Publishers.CollectByTime` with `byTimeOrCount`, count -1, interval 50,
  options 3 and no prior demand or elements at tick 1000 ended the process. A finite request
  on a count-based collection subscription requires a nonnegative count. The crashing probe
  `request_finite_negative_count` was discarded. `count_negative` stops with no request,
  `request_finite_zero_count` observes the nearest nonnegative count, and `request_amount_count`
  observes a positive count.
