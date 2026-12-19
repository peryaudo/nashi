<!-- SPDX-License-Identifier: Apache-2.0 -->
# The Combine fuzzer

Operator chains plus event sequences (values, completion, failure, demand, cancel), compared by
the log of what the subscriber received (PROMPT.md §7.7). `fuzz/minimize/README.md` states the
batch, the records, the commands, and the regression cases; this file states the operations of a
Combine case, which `Generator.swift` makes and `Interpreter.swift` runs, and what `check.py`
holds the two to.

```
fuzz/Combine/run --seeds <first> <last>           the fuzz run (start it with harness/long-run)
fuzz/minimize/minimize --module Combine <diff file>...
tools/conform --fuzz Combine --check              the self-check, part of `make check`
```

## A case

The interpreter builds one pipeline, attaches one or more subscribers, and plays the events in order.
The event format and chain boundaries use `Int` and a coded error. Variant operations also
construct publishers of `String`, optional integers, and `Data`, and publishers with a distinct
coded error type or `Never`. They project their results back to the chain format. Arithmetic wraps.

Setup operations, each read once (the first of its kind for each subscriber), wherever they stand:

| `op` | Members | Meaning |
|---|---|---|
| `source` | `kind`: `passthrough`, `current`; `value` | a `PassthroughSubject` or a `CurrentValueSubject` with that value. Without it: `passthrough` |
| `source` | `kind`: `text` | a `PassthroughSubject<String, CombineFuzzOtherFailure>`; maps text to its character count and adapts the failure to the common coded error |
| `source` | `kind`: `published`, `assignPublished`; `value` | an observable object's `@Published` property, initialized with that value; `send` sets it directly or through a subject bound with `assign(to:)` respectively |
| `source` | `kind`: `future`; `value`, `code` | a `Future` resolved immediately with the value or failure code, or pending if both are absent; `send` and `fail` resolve its promise |
| `source` | `kind`: `deferred`, `sequence`; `values` | a sequence publisher, constructed in a `Deferred` factory for `deferred` |
| `source` | `kind`: `just`; `value` | a `Just` of that value |
| `source` | `kind`: `empty`; `completeImmediately` (absent: true) | an `Empty` |
| `source` | `kind`: `fail`; `code` | a `Fail` with the failure code |
| `source` | `kind`: `record`; `values`, `code` | a `Record` with those outputs and a failure if a code is present, otherwise finished |
| `subscriber` | `kind`: `recording`, `sink`, `assign` | the demand-controlled subscriber (default), a completion-and-value `sink`, or `assign(to:on:)` to a recording writable property after replacing errors with 0 |
| `subscriber` | `subscriber` (positive ID), `kind`: `recording` | an additional recording subscriber; subscriber 0 is the original subscriber |
| `demand` | `initial`, `each`, optional `subscriber` (absent: 0) | what the subscriber requests when it gets its subscription (absent: unlimited; 0: nothing) and what it returns from each element (absent: 0) |

Operators, applied in the order they stand in, each `{"op": "operator", "name": ...}`:

| `name` | Members | The operator |
|---|---|---|
| `map`, `scale` | `k` | `map`: adds `k`, or multiplies by it |
| `filter`, `dropWhile`, `prefixWhile`, `firstWhere`, `lastWhere`, `allSatisfy` | predicate | the operator with the predicate; `allSatisfy` gives 1 or 0 |
| `compactMap` | predicate | keeps the elements the predicate holds for |
| `tryMap` | predicate, `code` | throws the failure `code` for an element the predicate holds for |
| `stringMap` | | maps to decimal `String`, then its character count |
| `mapError`, `setFailureType` | `k` | maps to a distinct error type increasing the code by `k`; or replaces failure with `k` and sets the failure type from `Never` to that distinct type; then adapts back |
| `tryCatch` | `k`, `throwOn`, `code` | recovers like `catch` unless the incoming error code equals `throwOn`, when it throws `code` |
| `replaceNil` | predicate, `k` | maps matching elements to nil, then replaces nil with `k` |
| `ignoreOutput` | | forwards completion only |
| `removeDuplicatesBy`, `tryRemoveDuplicates` | predicate, optional `throwOn`, `code` | compares successive elements by equality of their predicate results |
| `tryFilter`, `tryCompactMap`, `tryDropWhile`, `tryPrefixWhile`, `tryFirstWhere`, `tryLastWhere`, `tryAllSatisfy`, `tryContains` | predicate, `throwOn`, `code` | throwing predicate variants; Boolean outputs become 1 or 0 |
| `tryMin`, `tryMax`, `tryReduce`, `tryScan` | `k`, `throwOn`, `code` | throwing comparison or summation variants |
| `outputIn` | `lower`, `count` | `output(in:)` over the half-open range from `lower` to `count` |
| `encode`, `decode` | `throwOn`, `code` for encode; predicate for decode | encodes a decimal string as JSON and projects byte count, throwing `code` if the input equals `throwOn`; decodes JSON integers, passing invalid JSON for matching inputs |
| `handleEvents`, `print` | | records all five callbacks or the completed lines written to a text stream |
| `removeDuplicates`, `first`, `last`, `count`, `min`, `max` | | as named |
| `dropFirst`, `prefix`, `retry` | `count` | as named |
| `outputAt` | `count` | `output(at:)` with that index |
| `reduce`, `scan` | `k` | sums, starting from `k` |
| `replaceEmpty`, `replaceError`, `contains` | `k` | as named; `contains` gives 1 or 0 |
| `catch` | `k` | replaces a failure by `Just` of its code plus `k` |
| `append`, `prepend` | `values` | the sequence overloads |
| `collect` | `count` (absent: all) | `collect`, then the sum of each array |
| `collectByTime`, `collectByTimeOrCount` | `ticks` (default 1), `count` for time or count (default 1) | `collect(.byTime(...))` or `collect(.byTimeOrCount(...))` on the case clock, then the wrapping sum of each array |
| `delay`, `debounce`, `timeout` | `ticks` (default 1), optional timeout `code` | schedule using the case clock; timeout uses the coded custom error when present |
| `throttle` | `ticks` (default 1), `latest` (default true) | throttle using the case clock |
| `receiveOn`, `subscribeOn` | | `receive(on:)` and `subscribe(on:)` using the case clock |
| `measureInterval` | | measure with the case clock and project the signed stride to its tick count |
| `flatMap` | `values`, `count` | each element becomes the publisher of `values` plus the element; `count` is `maxPublishers` (absent: unlimited) |
| `buffer` | `count`, `prefetch`: `keepFull` or `byRequest` (absent: `byRequest`), `whenFull`: `dropNewest` or `dropOldest` (absent: `dropNewest`) | `buffer(size:prefetch:whenFull:)` |
| `merge`, `zip`, `combineLatest` | `side` or `sides` | combine with one or more distinct numbered passthrough subjects; zip and combineLatest sum the tuple. Three and four inputs select the corresponding fixed-arity overload; merge supports fixed arities through eight inputs and uses MergeMany beyond that |
| `share` | | shares the upstream |
| `multicast`, `makeConnectable` | `connection` (absent: 1) | retain a connectable publisher for explicit connection; makeConnectable replaces failure with 0 before making the publisher connectable and adapts its failure type back |
| `autoconnect` | | autoconnects a multicast publisher |
| `switchToLatest` | `sides` | each upstream element selects the inner subject of that number; unknown numbers select an empty publisher |
| `appendPublisher`, `prependPublisher` | `side` | concatenate with a numbered subject using the publisher overload |
| `dropUntilOutput`, `prefixUntilOutput` | `side` | gate the upstream using a numbered subject |

For the new throwing variants, an absent `throwOn` never throws. A matching input throws the
second coded error type, which is adapted back to the common error; coding errors use code -1.
`handleEvents` logs with the prefix `handle` and `print` with the prefix `print` before forwarding
callbacks. Debug observations are appended to subscriber 0's log.

A predicate is `pred`: `lt` (the element is below `k`), `even`, `always`, or `never`.

Events, played in order:

| `op` | Members | What the interpreter does |
|---|---|---|
| `subscribe` | optional `subscriber` (absent: 0) | attaches that subscriber. Without a matching event it attaches before the first event; a second one does nothing |
| `connect`, `disconnect` | `connection` (absent: 1) | each connect calls the publisher and retains the returned connection; disconnect cancels all retained connections for that number. Unknown connections do nothing |
| `send` | `value`, `to`, `text` | sends the element into the upstream, or into the side subject `to`; the text source takes `text` or the decimal representation of `value` |
| `finish`, `fail` | `code`, `to` | completes the upstream, or the side subject `to`, normally or with the failure `code` |
| `request` | `count` (absent: unlimited), optional `subscriber` (absent: 0) | calls `request(_:)` on the subscription the subscriber got, if it got one |
| `advance` | `ticks` (default 0) | advances the clock by that many milliseconds, running due actions including newly scheduled actions in deadline order |
| `cancel` | optional `subscriber` (absent: 0) | calls `cancel()` on it, if it got one |

The interpreter refuses, as `fuzz/minimize/README.md` ("Input") says of an operation it does not
know, an `op`, an operator `name`, a `pred`, a source or subscriber `kind`, a `prefetch`, and a `whenFull` that
is none of those above. One thing is no such refusal: an event whose `to` names a side subject
that no operator of the chain has is logged and does nothing else. Likewise, a subscriber event
for a number with no setup has no effect. The minimizer leaves operations
out one by one, the operator that made a side subject among them, and what is left must still be
a case the interpreter runs.

With additional numbered subscribers, the record concatenates their individual logs in ascending
ID order, each headed by `subscriber <id>`. Every log carries the same event markers, with
` subscriber <id>` appended for explicitly targeted subscriber events. This preserves the order
of callbacks within each subscriber and their relation to events. Cross-subscriber callback order
is unobserved by the public probes (Connectable.md, "Not probed").

The record of a case is its log, an array of strings: `> <op>` before each event, and between
those lines what the subscriber received: `subscription`, `value <element>`, `finished`,
`failure <code>`. Sink and assign have no subscription callback in the log; assign logs
`assigned <element>`. Explicit demand and requests have no effect on sink or assign, and cancel
cancels the retained cancellable. For published sources, `willChange <old value>` records the
object's notification and `property <new value>` records the stored value after a send, allowing
comparison of notification order with the property publisher's delivery. The object observer
remains attached across the main subscriber's cancellation. Deferred logs `factory` when its closure runs and `factory calls <count>`
at the end. Main-source sends and completions have no effect on synchronous standalone sources;
`finish` completes the binding subject for `assignPublished` and has no effect on a pending Future
or a directly set published property. The minimizer may remove setup fields, so absent values
mean 0 and absent arrays mean empty.

## API coverage

The inventory below follows `api-docs/Combine.json` (by area). Type names in the operator rows
are in the `Publishers` namespace unless qualified otherwise. Coverage means the interpreter
constructs or uses that API in a generated case; it does not imply every overload, initializer,
property, or conformance is tested. Operator boundaries use `AnyPublisher<Int, CombineFuzzFailure>`;
the subscriber and source observations in the case log are compared. The table includes incidental publisher construction
inside an operation as well as the operations selectable by the generator.

| Area | Publisher, subject, subscriber or operator | Operations or missing coverage |
|---|---|---|
| Protocols | `Publisher`, `Subscriber` | Every case subscribes and receives through the protocols; `demand`, `request`, `cancel`, `subscribe`, `send`, `finish`, `fail` exercise the subscription and callbacks. |
| Protocols | `AnySubscriber` | The interpreter uses its own recording subscriber without subscriber erasure. |
| Sink | `Subscribers.Sink`, `sink(receiveCompletion:receiveValue:)`, `sink(receiveValue:)` | `subscriber: sink` uses the completion-and-value overload; the value-only overload observes `objectWillChange`. |
| Sink | `Subscribers.Assign`, `assign(to:on:)` | `subscriber: assign` assigns to a writable property and records each assignment. |
| Sink | `Just` | `source: just` and `catch` create single values. Its specialized `retry` is not called. |
| Sink | `Empty`, `Fail` | `source: empty` (both completion modes) and `source: fail`. |
| Subjects | `Subject`, `PassthroughSubject`, `CurrentValueSubject` | `source` (default passthrough, explicit current, or text), `send`, `finish`, `fail`; the combining operators create passthrough side subjects. `send(subscription:)` and the Void `send()` overload are outside the Int event format. |
| Subjects | `AnyPublisher`, `eraseToAnyPublisher()` | Every source and operator result is erased. `Publisher.subscribe(_:)` with a subscriber is used; its subject overload is not. |
| Published | `Published.Publisher`, `ObservableObjectPublisher`, `assign(to:)` | `source: published`, `source: assignPublished`; logs notification and property delivery order. |
| Sequence | `Publishers.Sequence`, `Sequence.publisher` | `append`, `prepend` use sequences, `flatMap` constructs a shifted array publisher. `source: sequence`; no specialized sequence operator overloads, except `setFailureType(to:)` in `flatMap`. |
| Sequence | `Optional.Publisher`, `Optional.publisher`, `Result.Publisher`, `Result.publisher` | No optional or result source, so their specialized operators are also absent. |
| Sequence | `Record` | `source: record` with finished or failed recording. |
| Mapping | `Map`, `map(_:)` (closure) | `map`, `scale`, `stringMap`; also array, Boolean and tuple projection in `collect`, `allSatisfy`, `contains`, `zip`, `combineLatest`. |
| Mapping | `TryMap`, `MapError`, `tryMap(_:)`, `mapError(_:)` | `tryMap` throws a coded error; `mapError` changes the coded error type and adapts it back. |
| Mapping | `Scan`, `scan(_:_:)` | `scan`. |
| Mapping | `SetFailureType`, `setFailureType(to:)` | `setFailureType`, `replaceError` and `catch` adapt a Never failure type to the common failure type. `flatMap` uses the specialized sequence `setFailureType(to:)`, which returns `Publishers.Sequence`. |
| Mapping | `MapKeyPath`, `MapKeyPath2`, `MapKeyPath3`, key-path `map` overloads | No key-path operands. |
| Mapping | `replaceNil(with:)`, `TryScan`, `tryScan(_:_:)` | `replaceNil`, `tryScan`. |
| Filtering | `Filter`, `CompactMap`, `RemoveDuplicates`, `ReplaceEmpty`, `ReplaceError` | `filter`, `compactMap`, `removeDuplicates`, `replaceEmpty`, `replaceError`; `removeDuplicatesBy` selects the `by:` overload. |
| Filtering | `TryFilter`, `TryCompactMap`, `TryRemoveDuplicates` | `tryFilter`, `tryCompactMap`, `tryRemoveDuplicates`. |
| Reducing | `Collect`, `CollectByCount`, `Reduce`, `Count`, `Comparison`, `Contains`, `AllSatisfy` | `collect` with and without count, `reduce`, `count`, `min`, `max`, `contains`, `allSatisfy`. `min`/`max` use natural ordering; comparator overloads are absent. |
| Reducing | `IgnoreOutput`, `ContainsWhere` | `ignoreOutput`; nonthrowing `contains(where:)` remains absent. |
| Reducing | `TryReduce`, `TryComparison`, `TryContainsWhere`, `TryAllSatisfy` | `tryReduce`, `tryMin`, `tryMax`, `tryContains`, `tryAllSatisfy`. |
| SequenceOperators | `First`, `FirstWhere`, `Last`, `LastWhere`, `Drop`, `DropWhile`, `Output`, `PrefixWhile`, `Concatenate` | `first`, `firstWhere`, `last`, `lastWhere`, `dropFirst`, `dropWhile`, `prefix`, `outputAt`, `prefixWhile`, `append`, `prepend`. `outputIn` selects `output(in:)`; variadic overloads are absent; appendPublisher and prependPublisher select publisher overloads. |
| SequenceOperators | `TryFirstWhere`, `TryLastWhere`, `TryDropWhile`, `TryPrefixWhile` | `tryFirstWhere`, `tryLastWhere`, `tryDropWhile`, `tryPrefixWhile`. |
| SequenceOperators | `DropUntilOutput`, `PrefixUntilOutput` | `dropUntilOutput`, `prefixUntilOutput` use numbered trigger subjects. |
| Combining | `CombineLatest`, `Merge`, `Zip` | `combineLatest`, `merge`, `zip` each combine with one side subject; tuple results are summed with a subsequent `map`, not a combining transform overload. |
| Combining | `CombineLatest3`, `CombineLatest4`, `Merge3`, `Merge4`, `Merge5`, `Merge6`, `Merge7`, `Merge8`, `MergeMany`, `Zip3`, `Zip4` | The `sides` array selects three or four inputs for zip and combineLatest, three through eight for fixed-arity merge, and nine for MergeMany. |
| Flattening | `FlatMap` | `flatMap` uses an inner sequence adapted to the common failure type, with finite or unlimited `maxPublishers`; Never-failure overloads are absent. |
| Flattening | `SwitchToLatest` | `switchToLatest` maps upstream integers to numbered inner subjects before switching. |
| ErrorHandling | `Catch`, `Retry` | `catch`, `retry` (finite count). |
| ErrorHandling | `TryCatch`, `AssertNoFailure` | `tryCatch` can throw or recover; intentional process-ending assertions are excluded. |
| Schedulers | `ReceiveOn`, `SubscribeOn` | `receiveOn`, `subscribeOn` use the case clock. |
| Timing | `Debounce`, `Throttle`, `Delay`, `Timeout`, `MeasureInterval` | `debounce`, `throttle`, `delay`, `timeout`, `measureInterval` use the case clock. |
| CollectByTime | `CollectByTime`, `TimeGroupingStrategy` | `collectByTime`, `collectByTimeOrCount` use both strategies on the case clock. |
| Connectable | `ConnectablePublisher`, `MakeConnectable`, `Multicast`, `Share`, `Autoconnect` | `makeConnectable`, `multicast`, `share`, `autoconnect`, numbered subscribers, and explicit `connect` and `disconnect` events. |
| Future | `Future`, `Deferred` | `source: future` (pending or resolved, success or failure), `source: deferred` (factory calls logged). |
| Debugging | `HandleEvents`, `Print`, `Breakpoint` | `handleEvents` and `print` record callbacks and diagnostic lines; breakpoint operators are absent. |
| Buffering | `Buffer`, `buffer(size:prefetch:whenFull:)` | `buffer` with both prefetch strategies and both drop strategies; no `customError` overflow strategy. |
| Buffering | `Encode`, `Decode` | `encode` and `decode` use JSON coders through custom top-level coder conformances. |
| AsyncValues | `AsyncPublisher`, `AsyncThrowingPublisher`, `Publisher.values` | No async iteration or task events. |

All API facts in this table about the available declarations are from the official documentation
URLs in `api-docs/Combine.json`; the coverage descriptions come from `Interpreter.swift` and
`Generator.swift`. The specialized operators on `Optional.Publisher`, `Result.Publisher` and
`Publishers.Sequence` are not selected on those concrete types because the chain is erased before
applying an operator. The same limitation applies to direct construction of the operator types and
inspection of their stored properties.

## Valid and boundary cases

One seed in five (seed mod 5 = 4) gives a boundary case, the other four a valid one; the case
says which in `class`.

A valid case has: no unnumbered `subscribe`; an initial demand that is absent or 1 to 4 and a returned
demand of 0 to 2; counts of 1 to 3 (`outputAt` 0 to 3, `flatMap` 1 to 2, `retry` 0 to 2, or
absent where that is allowed); arrays of 1 to 3 values; requests that are unlimited or 1 to 3; no
number beyond 20 in magnitude; at most one `finish` or `fail` of the upstream; and at most one
`cancel` per subscriber. The end of the upstream and the cancel stand anywhere among the events, each of them
last of the events made before it half of the time, so sends, requests, a cancel, and an end of
the upstream follow them: about a third of the valid cases hold an event after the end of the
upstream and about a tenth one after a cancel.

A portion of cases whose original chain has no operators instead build an independently driven
subject chain with two or three subscribers. Their numbered subscriptions may attach late in
valid cases, and each has independent demand and cancellation. The explicit connectable publishers
first connect before or after a send, after a downstream cancellation, or after the upstream ends.
They can connect twice while the first connection is held, disconnect, and connect again. Boundary
connectable cases connect before any subscriber attaches, then attach subscribers while connected.
Boundary cases give subscriber 1 no initial demand, and delay every attachment for autoconnect
until after an upstream send. Requests are positive (Flattening.md S23). Inner subjects cannot send
beyond demand or complete before handing over their subscription (X16). All callbacks complete
before the next event, so no subscriber attaches from within an autoconnect's connect call (X17).

The remaining cases whose original chain has no operators select among the standalone sources and subscriber
kinds, with an optional map projection. They use the original event sequence, and only the
recording subscriber gets a demand setup. Their boundary cases use an empty source array or an
explicit subscribe. These cases generate no requests of zero: `Just` and `Future` terminate on
that demand (Sink.md and Future.md, "Ended the process"). Other source/chain combinations are
left to later expansion.

A random 65% share of valid cases and 25% share of boundary cases whose chain contains exactly
one operator both before and after any boundary mutation select a variant operator over a
passthrough subject, either integer-valued or text-valued with the second failure type. The
remaining share is eligible for timing cases described below; otherwise it keeps its original
operator, source, demand, events and boundary mutations.
Variant cases retain the original demand setup and main-source events. Their boundary cases
explicitly attach the subscriber. They generate positive requests only, and `outputIn`
uses ordered nonnegative bounds (SequenceOperators.md, "Ended the process").

For other chains, a boundary case is a valid one with one or two of these put in: a count of zero; a huge value
(the greatest and the least `Int`, 2^62, 2^53) sent or as an operand; a huge count; an empty
array; no initial demand; a second end of the upstream or a second cancel after the first; one
`subscribe` or two, so that events come before the subscriber is attached and an attachment is
asked for twice; a request of zero. The seed chooses which of them; when that one would break an
exclusion rule, the next of the list is taken.

A random 45% share of the remaining single-operator cases instead selects a timing operator alone over a passthrough
subject with the original demand and main-source events. Boundary cases explicitly attach.
The generator intersperses advances of 0...6 ticks and ends with an advance. Time-or-count collects
use counts of 1...3, or zero in boundary cases without finite positive demand (X20). Timed intervals
are 1...5 ticks. The clock starts at zero for every case and queues work at its scheduled
deadline (or the current time for immediate work). Equal deadlines run in insertion order.
Repeating work runs at each interval until cancelled. No work runs during scheduling itself,
including timeout's initial timer (Timing.md, "Ended the process", X19) or a collection timer
(CollectByTime.md, "Ended the process"). Advance zero drains
work due now; no implicit drain occurs at the end of a case. The interpreter bounds interval
and advance inputs to 1...1000 and 0...1000 respectively, to keep repeated work bounded.
The self-check holds every timing operator, both throttle choices and both timeout outcomes,
and time-only and time-or-count collection, including count-triggered groups, final delivery,
failure, cancellation and the safe zero count boundary. It also checks
cancellation of a pending timeout and measurement at each separate deadline during
a single advance. The expectations follow `timeout_silence_finished`, `timeout_cancel` and
`delay_then_measure` in the Timing area's oracle records.

## Exclusion rules

An input that ends the simulator's process is not generated (§7.7). The rules are listed at the
head of `Generator.swift`, each with the place that records the precondition; `check.py` holds
every generated case to them. A fuzz run reports further such inputs as `simulator_crashes`, and
each becomes a rule there. So does an input it reports as `unstable`, whose three runs in the
simulator did not record the same: no record of it can be compared (X14).

## Time-based collection exclusions

X6 excludes an explicit zero request to either time-based collection subscription. The oracle
crashed on this live request for both strategies (CollectByTime.md, "Ended the process"). X19
requires a positive interval and a scheduler that queues actions, avoiding the immediate scheduler
subscription that ended the process in the same memo.

X20 keeps the time-or-count count nonnegative (a negative count with a finite request crashed).
With count zero, `request_finite_zero_count` records that a finite request forwards zero to the
upstream, which ends a subject's subscription under X6. The generator conservatively keeps out
zero counts with positive finite initial, returned, or explicit request demand, even if an event
would occur after cancellation. With unlimited demand and no such requests, `count_zero` records
single-element groups. The self-check verifies the safe zero-count case and the exclusions.

## A demand of zero

The rules X6 to X10 come from the fuzz run of the seeds 0 to 999 (2026-11-29, the
interpreter `bab20bde…`, the oracle environment `549b1811…`). Fifteen of its cases ended the
simulator's host, and each held exactly one of three inputs:

| Input | Cases that ended the host | Cases with the input that ran to their end |
|---|---|---|
| a `request` with `count` 0 | s54, s134, s154, s159, s539, s569, s589, s799, s919, s924, s949 | s114, s549, s959 |
| `collect` with `count` 0 | s359, s544, s744 | s149, s264, s519, s789, s859, s874, s954 |
| `flatMap` with `count` 0 | s454 | none |

The three are one: a request of `.max(0)` that reaches a subscription which does not take one.
`collect` with a count of zero passes every request for a number of arrays on as a request of
zero (`docs/spec/Combine/Reducing.md`, `collect_by_count_count_zero`), and `flatMap` with
`maxPublishers` of zero asks its upstream for zero when it gets its subscription
(`docs/spec/Combine/Flattening.md` F8). To find which subscriptions take such a request, 176
further cases were run in the simulator that day: for each operator the four cases
`[operator, send, request 0, send]`, `[operator, send, cancel, request 0]`,
`[operator, send, finish, request 0]`, and the first with a `buffer` before the operator; 26
others; and 8 of a `buffer` with a count of zero, which the changed generator makes more often
and which ended the host on Linux. `check.py` holds all of them and the 25 above, each with what
the simulator did (`TRIAL`, `ZERO_BY_OPERATOR`, `OBSERVED`). What they show:

- The subscription of a subject ends the host on a request of zero in every state: with demand
  outstanding or none, after a `cancel`, and after the subject finished or failed.
- `buffer` and `merge` take the request in every state, and with them every chain whose last
  operator they are.
- `map`, `scale`, `filter`, `compactMap`, and `scan` end the host over a subject in every state
  and not over a `buffer`: the request reaches the operator before them.
- `tryMap`, `prefix`, `outputAt`, `retry`, `append`, and `prepend` do the same until the
  subscriber cancels or gets its completion, and take the request afterwards.
- Every other operator ends the host in all four cases, the one over a `buffer` too.
- `collect` with a count of zero passes nothing on after the subscriber cancelled or got its
  completion, and an unlimited request stays unlimited.
- A `buffer` with a count of zero over a subject ends the host under `keepFull`, where it asks
  the upstream for its size (`docs/spec/Combine/Buffering.md`), and under `byRequest` with
  `dropOldest` once elements are sent (Buffering.md B38); under `byRequest` with `dropNewest` the
  case runs to its end.

So the rules walk the chain from the subscriber towards the subject. A request of zero is taken
at `buffer` or `merge`; after the subscriber's `cancel` also at `tryMap`, `prefix`, `outputAt`,
`retry`, `append`, or `prepend`; it goes on through those six and through `map`, `scale`,
`filter`, `compactMap`, and `scan`; and at any other operator, or at the subject, it ends the
host.

- X6. No `request` with `count` 0 that, by this walk from the last operator, ends the host. One
  that comes before the subscriber is attached calls nothing and is generated.
- X7. No `collect` with `count` 0, when a request of zero made of the operators before it ends
  the host by this walk, unless nothing asks it for a number of arrays: the initial demand is
  absent or 0, every `request` that has a count comes before the subscriber is attached or after
  its `cancel`, and only `map`, `scale`, `filter`, `compactMap`, and `scan` stand after it.
- X8. No `flatMap` with `count` 0, when a request of zero made of the operators before it ends
  the host by this walk.
- X9. No `buffer` with `count` 0 and `dropOldest`.
- X10. No `buffer` with `count` 0 and `keepFull`, when a request of zero made of the operators
  before it ends the host by this walk.

A boundary case that sets such a count puts a `buffer` with a valid count before the operator
where X7, X8, or X10 asks for one, and one that makes a request of zero in a chain that does not
take it appends a `buffer` or cancels first.

The rules keep out more than what ends the host in two respects, because the generator does not
run the case: it cannot tell that the subscriber has got its completion (s114 and s959, where
`prefix` with a count of zero had finished; s874; a request of zero after the upstream's `finish`
through the six operators above; one of a subject that had finished before the subscriber was
attached), and it does not know what an operator other than the five after a `collect` with a
count of zero asks it for (s149). `check.py` names these cases in `KEPT_OUT`. X4 stays as it
was: it also keeps out a request of zero that a `buffer` after `flatMap` or `catch` would take.

Not observed, and generated: a request of zero through `append` or `prepend` while the sequence
is still being delivered (under a limited demand); a chain in which several of the operators
above stand between the subscriber and the `buffer` or `merge` that takes the request (each was
observed alone); and a `buffer` with a count of zero under `keepFull` over a `buffer` or a
`merge`. X9 keeps out a `buffer` with a count of zero and `dropOldest` that is sent no element,
which was not observed either.

## An element without demand

A run of the seeds 0 to 5999 as the generator made them with the rules up to X8 (2026-11-29, the
interpreter `f37a2645…`) had no case that differed and ten that ended the simulator's host:
eight held a `buffer` with a count of zero (X9, X10), and two, s1084 and s4234, held
`replaceEmpty` directly before `replaceError` or `catch` under a limited demand; `check.py` holds
the two (`OBSERVED`). `replaceError` and `catch` end the process on an element they have no
demand for (`docs/spec/Combine/Filtering.md`, `docs/spec/Combine/ErrorHandling.md`), and
`replaceEmpty` handed them one: the value of a `CurrentValueSubject` before anything was
requested, and a second element after a demand of one.

- X11. No `replaceEmpty` before a `replaceError` or a `catch` in a case that has a `demand`
  operation. A valid case whose operators are such is given no `demand`.

The rule keeps out the chains where another operator stands between the two, which were not
observed, and the cases whose demand is never used up. Whether another operator hands on
elements that were not asked for is not known; a fuzz run reports it.

X11 looks only at a case that has a `demand` operation. The run of the seeds 70000 to 99999
(cycle 44, the generator with the rules up to X14, the same interpreter and oracle environment as
the runs before it) had one case that ended the simulator's host, and it has none:

| Case | Demand | Operators | What was sent |
|---|---|---|---|
| s94038 | no `demand` operation | a `CurrentValueSubject`; `replaceEmpty`, `replaceError`, `zip` with a second subject | an element, a finish of the second subject, an element, a second finish of it, an element, a request of 1, elements to both, a request of 1 |

So the demand that let it through is the default one: the subscriber asks for everything when it
is attached, and the two requests of 1 come after that. All that is recorded of the case is that
the simulator's host ended while it ran: where in the case is not known. On Linux the process
ends while `zip` subscribes the operators before it, before the subscriber of the case has got
its subscription. That fits a demand of the `zip`, not of the subscriber: `zip` asks its
publishers for nothing until its own subscriber requests, which it can only once both are
subscribed (`docs/spec/Combine/Combining.md`, `zip_demand_in_steps`), and by then `replaceEmpty`
has handed the value of the subject to a `replaceError` that nothing was asked of, as in s1084.

- X15. No `zip` after a `replaceError` that stands after a `replaceEmpty`, in a case whose source
  is `current`. A valid case whose operators are such is given no `source`, as under X12.

Three cases of that run bound the rule, ran to their end, and are generated: s78172 (a
`CurrentValueSubject`, the two operators without a `zip`, no `demand` operation, a request of 1
among the sends), s81174 (the same with `min` and `combineLatest` after the two), and s76174
(`replaceEmpty`, `replaceError`, and `zip` in that order over a `PassthroughSubject`, after an
`allSatisfy`). Operators between the three were not observed and are kept out, as they are under
X11. Not observed, and generated: a `catch` in the place of the `replaceError`, a `zip` before the
two, and a `merge` or a `combineLatest` directly after them. `check.py` holds the four cases
(`FUZZ_RUNS`).

`retry` is a third operator that ends the process on such an element. Three cases of the runs of
the seeds 0 to 39999 (below) ended the simulator's host, and the trap of `retry` on Linux names
the element as one the subscriber had not requested (`docs/spec/Combine/ErrorHandling.md`):

| Case | Demand | Operators | What was sent |
|---|---|---|---|
| s36602 | 1, returning 0 | `replaceEmpty`, `retry`, `scan` | two elements, then a failure |
| s36728 | 4, returning 0 | `replaceEmpty`, `retry`, `retry`, `tryMap` | five elements, then a request |
| s33950 | 3, returning 0 | `replaceEmpty`, `prepend` of three values, `retry`, `dropWhile` | the three values used the demand up; then an element |

The run of the seeds 40000 to 69999 (cycle 43, the generator with the rules up to X14, the same
interpreter and oracle environment as the runs before it) had one more, in which two operators
stand between the two:

| Case | Demand | Operators | What was sent |
|---|---|---|---|
| s49849 | 0, returning 0 | a `CurrentValueSubject`; `replaceEmpty`, `prepend` of two values, `tryMap`, `retry`, `dropFirst` with a count of zero | a request of 3, two elements, a finish |

All that is recorded of it is that the simulator's host ended while the case ran: where in the
case is not known. On Linux the case ends in the same trap of `retry` as the three above. No other case of that run held a `retry`
anywhere after a `replaceEmpty` under a demand that runs out.

- X13. No `retry` after a `replaceEmpty` under a demand that runs out (a `demand` whose `initial`
  is 0, or whose `initial` is there and whose `each` is 0 or absent), when the two stand
  together, or one operator of any kind stands between them, or every operator between them,
  however many, hands an element on as it arrives: `map`, `scale`, `filter`, `compactMap`,
  `tryMap`, `removeDuplicates`, `dropFirst`, `dropWhile`, `prefix`, `prefixWhile`, `scan`,
  `replaceEmpty`, `replaceError`, `catch`, `append`, `prepend`, `retry`, `merge`. A valid case
  whose operators are such is given no `demand`, as under X11 and X14.

Of the operators of that list only `prepend` and `tryMap` were observed between the two; the
others are kept out because each gives the operator after it an element for an element it gets,
without holding it for a request. An operator that makes one value of several or of two
upstreams (`first`, `last`, `count`, `min`, `max`, `reduce`, `collect`, `allSatisfy`, `contains`,
`outputAt`, `firstWhere`, `lastWhere`, `zip`, `combineLatest`), a `flatMap`, or a `buffer` ends
the list: with one of them and a second operator between the two a case is generated. One such
case was observed and ran to its end (s25540: `allSatisfy`, `map`); the rest were not observed,
and a fuzz run reports them.

Nineteen cases of the runs of the seeds 0 to 39999 with a `retry` at most one operator after a
`replaceEmpty` and a demand that does not run out (an `initial` of 1 or more with an `each` of 1
or more) ran to their end, as did those without an `initial` (s32352, s35718) and s23780 (a
`collect` and a `prepend` between the two, a returned demand of 2); all are generated. No case
of any run had two operators or more of the list between the two under a demand that does not
run out. The rule keeps out more than what ends the host: the generator does not
follow the events of a case (s11714, where a request comes first; s30554, which cancels first),
and it does not know that an operator before `replaceEmpty` keeps the elements back (s15234) or
that one after `retry` asks for all of them (s20517).
`check.py` names the four in `KEPT_OUT`, and holds s49849 with the cases of the earlier runs
(`FUZZ_RUNS`).

## A failure before the subscription

The runs of the seeds 0 to 9999 and 10000 to 39999 (cycle 42, the generator with the rules up to
X11; the second with the interpreter `f37a2645…` and the oracle environment `549b1811…`) had
four cases that ended the simulator's host and one that was unstable; `check.py` holds them and
38 cases around them that ran to their end (`FUZZ_RUNS`). Three of the four are X13 above.

The fourth, s14256: a `CurrentValueSubject` with the value 6, `tryMap` that throws for an even
element, `buffer` of 2 with `byRequest` and `dropOldest`, `removeDuplicates`, `filter`. The host
ended as the subscriber was attached. What the runs show of it:

- A `buffer` with `byRequest` asks its upstream for everything while it is being subscribed, the
  subject answers with its value, `tryMap` throws, and the buffer hands the failure on before it
  has handed on a subscription: in s8200 (`tryMap` that throws for the subject's value, `prefix`,
  such a `buffer` with `dropNewest`, as the last operator) the subscriber of the case logged
  `failure 3` and then `subscription`, in the simulator and on Linux alike.
- A `buffer` with `keepFull` hands the subscription on first (s949, s37339: `subscription`, then
  the failure).
- Which of the operators after the buffer ended the process is not known: s14256 is the only
  such case, and nothing a public API returned tells its two operators apart.

- X12. No `tryMap` before a `buffer` with `byRequest` (or no `prefetch`) that has an operator
  after it, in a case whose source is `current`. A valid case whose operators are such is given
  no `source`.

The rule keeps out more than what ends the host: the generator does not know whether `tryMap`
throws for the value of the subject (s17734, where `lastWhere` stands before it) nor whether the
failure reaches the buffer (s19909, where `replaceError` stands between); `check.py` names the
two in `KEPT_OUT`. It keeps out every operator after the buffer and both strategies of the
buffer, of which `removeDuplicates` and `dropOldest` were observed. Not observed, and generated:
a failure that reaches such a buffer during the subscription by another way (a subject that had
failed before the subscriber was attached).

On Linux s14256 logged nothing at all, not the subscription either, and did not trap; that is a
difference of the operators after the buffer from the simulator which the rule now hides from
the fuzzer.

## Runs that did not record the same

s25786 of those runs was `unstable`: a demand of 1 returning 0, `replaceEmpty`, `flatMap` without
a count over three values, `scale`; three elements sent, an unlimited request, a failure, two
more elements. The three records were not kept. When the request was made, the `flatMap` held
values of three publishers that the demand had not covered.

s83169 of the run of the seeds 70000 to 99999 (cycle 44) was `unstable` as well, and has no
`replaceEmpty`: a demand of 0 returning 0, `flatMap` without a count over three values, `append`
of two values; three elements sent, an unlimited request, three more elements, a finish, a
cancel. The three records were not kept. Here too the `flatMap` held values of three publishers
that no demand had covered when the request asked for everything.

- X14. No `flatMap` without a `count` and with two values or more
  - directly after a `replaceEmpty`, under a demand that runs out (as X13); or
  - as the first operator, under an initial demand of 0, when two elements or more are sent to
    the upstream before the subscriber's first request and that request is unlimited. The sends
    and the request that count are those made while the subscriber is attached and has not
    cancelled.

What of the two cases makes their runs differ is not known. A `flatMap` that holds values of
several publishers without a `replaceEmpty` before it recorded the same three times when the
initial demand was not 0 (s21290, s30826), as did one after `replaceEmpty` with a `count` (s3633,
s11740) or under a demand that does not run out (s15838); all are generated, as is a `flatMap`
with a huge `count`. Under an initial demand of 0, s77644 (`flatMap` over three values as the
first operator, four elements and a finish, then a first request of 2) recorded the same three
times, as did s78489 (`removeDuplicates` before the `flatMap`, `firstWhere` after it, three
elements, an unlimited request); both are generated, and `check.py` holds them with s83169
(`FUZZ_RUNS`). Not observed, and kept out: exactly two elements before the request, and an
operator other than `append` after the `flatMap`. Not observed, and generated: an operator
before the `flatMap` that hands every element on, with the rest as in s83169.

## The self-check

`check.py` has the generator make the seeds 0 to 999 twice and a range that overlaps them, and
requires: the same cases both times, a case that depends on its seed alone, exactly one boundary
case in five, every valid case within the bounds above and every boundary case beyond them, no
case that breaks an exclusion rule, and every setup operation, source and subscriber kind, operator name and event of the
case-format tables in some case of seeds 0 to 999. Seven supplementary ranges of 1000 seeds each
also check classification, exclusions, interpreter outcomes, independent subscriber demand and
cancellation, delayed attachment, each connection ordering for both explicit connectable publishers,
and each new combining arity. They also require text sends and failures from the text source,
empty and nonempty output ranges, and presence and absence of `throwOn` for each new throwing
operator and encoder. Across the eight ranges, each original operator must also occur alone in a
valid case over an integer subject with a recording subscriber. Both subject kinds must have
single-operator cases with limited initial demand, and each boundary mutation must occur in a
single-operator case. The seven standalone source variants remain required in seeds 0 to 999.
It requires what the bounds leave open to be there: a least share of the valid cases with
an event after a cancel, with one after the end of the upstream (and a send, a request, and the
other of the two among them), with either as the last event, and with neither; and some case
of the boundary class for each mutation kind: an operator count of zero, a huge operand or send value,
a huge operator count, an empty array, zero initial demand, a repeated upstream end or cancel,
an explicit subscription and a request of zero. It also requires two `subscribe` events, an event
before a `subscribe`, each of `collect`, `flatMap` and `buffer` with count zero, and both a repeated
upstream end and a repeated cancel. It requires its
own statement of the rules X4 and X6 to X15 to keep out every case of the sections above that
ended the simulator's host or was unstable and none of the others but those of `KEPT_OUT`. It has
the generator make each seed of `FUZZ_RUNS` again and requires that a case a rule keeps out is no
longer what the seed gives, and that a case which ran to its end and which no rule keeps out
still is. It has the interpreter
run the generated cases and a set of fixed cases whose logs are written out, and requires those
logs; and it requires the interpreter to refuse unknown operations and out-of-range clock inputs.

## Not here yet

- Upstream requests and cancellation are observed at the `handleEvents` or `print` stage when present.
