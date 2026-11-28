<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Flattening

Spec memo for the operators of `Publisher` that republish the elements of publishers made from, or
sent by, another publisher (the four `flatMap(maxPublishers:_:)` and the four `switchToLatest()`)
and the two publishers they return (`Publishers.FlatMap`, `Publishers.SwitchToLatest`)
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item states the inputs that make
the open answers differ and the value that tells them apart.

The oracle ran for this area on 2026-11-28. The items below are stated as they were asked; the
answers the goldens give, and that the implementation uses, are under "Answers from the oracle
run" (RULEBOOK R63).

## Sources

Fetched 2026-11-28, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the list that names the eight operators of the area: republishing elements by subscribing to new publishers) |
| [fm] | https://developer.apple.com/documentation/combine/publisher/flatmap(maxpublishers:_:)-3k7z5 |
| [fmInnerNever] | https://developer.apple.com/documentation/combine/publisher/flatmap(maxpublishers:_:)-4of8w |
| [fmUpNever] | https://developer.apple.com/documentation/combine/publisher/flatmap(maxpublishers:_:)-qxf |
| [fmBothNever] | https://developer.apple.com/documentation/combine/publisher/flatmap(maxpublishers:_:)-hyb0 |
| [stl] | https://developer.apple.com/documentation/combine/publisher/switchtolatest()-453ht |
| [stlUpNever] | https://developer.apple.com/documentation/combine/publisher/switchtolatest()-1c51y |
| [stlInnerNever] | https://developer.apple.com/documentation/combine/publisher/switchtolatest()-20v3t |
| [stlBothNever] | https://developer.apple.com/documentation/combine/publisher/switchtolatest()-9eb3r |
| [FlatMap] | https://developer.apple.com/documentation/combine/publishers/flatmap and its member pages `init(upstream:maxpublishers:transform:)`, `output`, `failure`, `upstream`, `maxpublishers`, `transform` |
| [SwitchToLatest] | https://developer.apple.com/documentation/combine/publishers/switchtolatest and its member pages `init(upstream:)`, `output`, `failure`, `upstream` |

Neither type page lists `receive(subscriber:)` among its members, and the requests for
`publishers/flatmap/receive(subscriber:)` and `publishers/switchtolatest/receive(subscriber:)`
answered 404; the entries for it cite the page of the requirement of `Publisher`. Statements about
`Publisher`, `Subscriber`, `Subscription`, and `Subscribers.Demand` rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` and `CurrentValueSubject` on `docs/spec/Combine/Subjects.md`; about
`Publishers.Sequence` on `docs/spec/Combine/Sequence.md`; about `Publishers.Map` and
`Publishers.SetFailureType` on `docs/spec/Combine/Mapping.md`.

## Scope

- In: the 24 entries `api-docs/Combine.json` lists under the area `Combine/Flattening`: the 8
  operators of `Publisher` (two names; the overloads share a name and differ in declaration,
  `where`, and `url`), the 2 structures, their 2 conformances to `Publisher`, the 4 type aliases
  `Output` and `Failure`, 2 initializers, 4 properties, and the 2 `receive(subscriber:)` that
  `Publisher` requires (recorded with `requirementOf` and the protocol's page).
- Availability: [fm], [stl], and both structures with all their members from iOS 13 (iPadOS 13,
  Mac Catalyst 13, macOS 10.15, tvOS 13, watchOS 6, visionOS 1). The six other operators
  ([fmInnerNever], [fmUpNever], [fmBothNever], [stlUpNever], [stlInnerNever], [stlBothNever]) from
  iOS 14 (iPadOS 14, Mac Catalyst 14, macOS 11, tvOS 14, watchOS 7, visionOS 1). Nothing is
  deprecated and nothing is marked beta.
- Neither structure lists a conformance other than `Publisher`; in particular neither is
  `Equatable`.
- Out: `Publishers.Map` and `Publishers.SetFailureType` themselves (`Combine/Mapping`), which three
  of the operators use in their result types; `merge` (`Combine/Combining`); `append` and `prepend`
  (`Combine/SequenceOperators`); `catch` and the other operators that replace a publisher after a
  failure (`Combine/ErrorHandling`); the scheduler-based operators.

### The overloads

The four `flatMap` differ in which of the two failures is `Never`; the closure's result type is `P`.

| Page | Constraints | Result type |
|---|---|---|
| [fm] | `P.Failure` is the failure of the receiver (and a second generic parameter `T`, which is `P.Output`) | `Publishers.FlatMap<P, Self>` |
| [fmInnerNever] | `P.Failure` is `Never` | `Publishers.FlatMap<Publishers.SetFailureType<P, Self.Failure>, Self>` |
| [fmUpNever] | the failure of the receiver is `Never` | `Publishers.FlatMap<P, Publishers.SetFailureType<Self, P.Failure>>` |
| [fmBothNever] | both are `Never` | `Publishers.FlatMap<P, Self>` |

The four `switchToLatest` are all without parameters and require the output of the receiver to be
a publisher.

| Page | Constraints | Result type |
|---|---|---|
| [stl] | the failure of the receiver is the failure of its output | `Publishers.SwitchToLatest<Self.Output, Self>` |
| [stlUpNever] | the failure of the receiver is `Never` | `Publishers.SwitchToLatest<Self.Output, Publishers.SetFailureType<Self, Self.Output.Failure>>` |
| [stlInnerNever] | the failure of the output is `Never` | `Publishers.SwitchToLatest<Publishers.SetFailureType<Self.Output, Self.Failure>, Publishers.Map<Self, Publishers.SetFailureType<Self.Output, Self.Failure>>>` |
| [stlBothNever] | both are `Never` | `Publishers.SwitchToLatest<Self.Output, Self>` |

When exactly one failure is `Never` and the other is not, one overload applies. When both failures
are the same error type that is not `Never`, only [fm] and [stl] apply. When both are `Never`,
all four apply, and which one a call selects is a rule of the compiler, not a statement of a page;
[fm] and [fmBothNever] have the same result type, and so have [stl] and [stlBothNever], so a call
with both failures `Never` whose result is assigned to that type builds whichever is selected. A
compile probe of [fmInnerNever], [fmUpNever], [stlUpNever], or [stlInnerNever] must use failures
that leave only that overload, and must state the type of the result.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The overloads are one page each. `api-docs` has an entry per page. The pages of [fmUpNever],
  [fmBothNever], and the four `switchToLatest` give constraints on the receiver in a line of
  their own, outside the declaration (available when the failure is `Never`, and so on); `api-docs`
  records them in `where`, before the constraints of the declaration, as `Self.Failure == Never`
  is recorded for `Publisher.sink(receiveValue:)`. [stl] and [stlBothNever] have the same
  declaration and differ in `where` and `url` only.
- [fmInnerNever], [fmUpNever], and [fmBothNever] have the summary, the parameters, and the return
  value of [fm] and no discussion; [stlUpNever], [stlInnerNever], and [stlBothNever] have the
  discussion of [stl] without its example. The statements of [fm] and [stl] are taken for all
  overloads, since the result types say that the other overloads only bring the two failures to
  one type before they make the same publisher. Whether the events agree is asked below (F30,
  S26).
- The summary and the return value of [fm] speak of transforming the elements into "a publisher";
  the discussion says that the closure makes a publisher for each element received and that the
  subscriber gets the events of those publishers. The discussion is taken as the statement.
- The parameter `maxPublishers` is described, on [fm] and on the page of the property, as the
  greatest number of publisher subscriptions that exist at the same time, and nothing else is said
  of it: not what counts as the end of one, not what happens to an element of the upstream that
  arrives while that many exist, and not what `.none` means. All of that is Unspecified below.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for
  that type's output and failure; the `where` clause in `api-docs` is written from those, since no
  page states it.
- The six iOS 14 operators are declared without an availability attribute, as
  `Publisher.assign(to:)` is; `api-docs` records the availability of the page.
- The example of [stl] and the first example of [SwitchToLatest] use `URLSession` and a dispatch
  queue and state that their output depends on timing. Nothing of them is taken as a fixed
  sequence of events.

## Documented behavior

`flatMap(maxPublishers:_:)` [fm] [fmInnerNever] [fmUpNever] [fmBothNever], `Publishers.FlatMap`
[FlatMap]
- For each element the upstream publishes, the closure is called with that element and returns a
  publisher (an inner publisher). The subscriber of the operator receives the elements the inner
  publishers publish.
- An inner publisher may publish more than one element.
- An inner publisher that finishes does not finish the stream the subscriber sees.
- An inner publisher that fails makes the stream fail.
- `maxPublishers` is the greatest number of subscriptions to inner publishers that exist at one
  time. The operator's parameter has the default `.unlimited`; the initializer of the structure
  has no default.
- `Output` is the output of the inner publisher; `Failure` is the failure of the upstream (which
  the structure requires to be the failure of the inner publisher).
- `upstream` is the publisher the elements come from, `maxPublishers` the limit, and `transform`
  the closure; the parameters of the initializer have the same names and descriptions.
- Result types of the overloads: see the table above. [fmInnerNever] wraps the inner publisher in
  `Publishers.SetFailureType` with the failure of the receiver; [fmUpNever] wraps the receiver in
  `Publishers.SetFailureType` with the failure of the inner publisher.

`switchToLatest()` [stl] [stlUpNever] [stlInnerNever] [stlBothNever], `Publishers.SwitchToLatest`
[SwitchToLatest]
- The upstream publishes publishers (inner publishers). The subscriber of the operator receives
  the elements of the inner publisher the upstream sent most recently, as one stream of elements;
  it does not see the publishers.
- When the upstream sends a new inner publisher, the operator cancels its subscription to the
  previous one.
- An inner publisher that had finished before the next one arrived has delivered its elements;
  the pages say so of the timing example (earlier requests that complete before they can be
  cancelled show in the output).
- `Output` is the output of the inner publisher and `Failure` its failure (which the structure
  requires to be the failure of the upstream).
- `upstream` is the publisher the inner publishers come from; the initializer takes it.
- Result types of the overloads: see the table above. [stlUpNever] wraps the receiver in
  `Publishers.SetFailureType` with the failure of the inner publisher; [stlInnerNever] maps the
  receiver with `Publishers.Map` to inner publishers wrapped in `Publishers.SetFailureType` with
  the failure of the receiver.

What the pages state and a probe can record directly:
- flatMap over an upstream of three elements whose inner publishers each publish two elements
  and finish, with unlimited demand: the subscriber receives the six elements and no failure
  (their order and the end are F12 and F17).
- flatMap whose second inner publisher fails: the subscriber receives that failure.
- flatMap whose first inner publisher finishes while the upstream has not ended: the subscriber
  has not received a completion at that point.
- `maxPublishers` of a publisher made by the operator without the argument is `.unlimited`; with
  `.max(2)` it is `.max(2)`; of one made by the initializer it is the argument.
- `upstream` of the result of [fm], [fmInnerNever], [fmBothNever], [stl], and [stlBothNever] has
  the type of the receiver; of [fmUpNever] and [stlUpNever] the type
  `Publishers.SetFailureType` over the receiver; of [stlInnerNever] the type `Publishers.Map` over
  the receiver. With an `Equatable` receiver (a `Just`, a sequence publisher) a probe can record
  whether `upstream`, or the `upstream` of that wrapper, is equal to the receiver; the pages say
  what the property is, and that the operator stores the receiver itself there is the reading
  taken (F1, S1).
- `transform` of a `FlatMap` made by the initializer, called by the probe with an element,
  returns what the closure given returns.
- switchToLatest over a subject of subjects: after the upstream sent a first and then a second
  inner subject, an element sent to the second reaches the subscriber, and the first has been
  cancelled (when, and what an element sent to the first does, are S8 to S10).

## Unspecified: confirm with a probe

The pages give no sequence of calls for either operator: nothing about when the upstream or an
inner publisher is subscribed to, what it is asked for, what it is handed back for an element,
what happens without demand, the order of ends, cancellation, or what the subscriptions are.

How the items below are meant to be observed (the probe author decides the helpers; this fixes
only the vocabulary of the items):
- A **logging publisher** is a publisher written in the probe that logs when it is subscribed to,
  hands its subscriber a subscription that logs every `request(_:)` with its demand and every
  `cancel()`, and sends an element, a completion, or a subscription only when the probe tells it
  to, whatever was requested, and logs the demand each `receive(_:)` hands back. An item that
  says "the upstream" or "an inner publisher" without naming a type means one of these, each with
  a label of its own (`up`, `in1`, `in2`, ... in the order in which the closure returned them, or
  in which the upstream sent them).
- A **logging subscriber** is a subscriber written in the probe that logs every call it receives,
  keeps its subscription, requests only what the probe tells it to, and returns from
  `receive(_:)` the demand the probe chose (`.none` unless the item says otherwise).
- All of them write to one log on one thread, so the order of the lines is the order of the
  calls; "the record" is that log, taken at the points the item names.
- Elements are chosen so that their origin shows: the upstream sends 1, 2, 3; inner publisher
  `in<k>` sends 10k+1, 10k+2, ... (11, 12 for the first; 21, 22 for the second). The failure type
  is an error enumeration of the probe with two cases, so that which failure arrived shows.
- R65 applies to two cases that look harmless: a closure of flatMap that returns the same
  subject for two elements, and a subject sent twice to switchToLatest without the first
  subscription having ended, make two subscribers of one subject, and the simulator serves them in
  an order that varies between runs. An item that needs one publisher object in two places uses a
  logging publisher that sends to its subscribers one at a time on the probe's command, never a
  subject, or records only what does not depend on the order (the number of elements, the set of
  them sorted).

The pages do not say that the process survives the following, and RULEBOOK R64 applies to any of
them that ends the oracle host's process: `maxPublishers` of `.none` (F8); `request(.none)`
through the subscription the subscriber received (F27, S23); a publisher that sends an element or
an end before it handed over a subscription, hands over a second subscription, or sends after it
ended (F28, F29, S24, S25); a call back into the operator from inside the subscriber or the
closure (F31, S27). Each of these items names the nearest inputs that the pages do cover, which
bound it.

### flatMap

Unless an item says otherwise, the operator is [fm] over a logging upstream with a closure that
returns the next logging inner publisher and logs its argument, `maxPublishers` is left out, and
the subscriber is a logging subscriber. The same sequence of events is asked of the publisher
made with `Publishers.FlatMap.init(upstream:maxPublishers:transform:)` wherever an item says "also
through the initializer".

Subscription and what the upstream is asked for
- F1. What `upstream`, `maxPublishers`, and `transform` of the result of the operator hold:
  whether `upstream` is the receiver itself (an `Equatable` receiver compares equal), and whether
  `transform` is the closure given (calling it with an element logs that element once and returns
  the inner publisher the closure returns). Also for the publisher made through the initializer
  with `.max(3)`. Whether the initializer or the operator calls the closure or subscribes to
  anything (the record after the publisher was made and nothing was subscribed).
- F2. The order of the first calls when the subscriber is attached: whether the upstream is
  subscribed to at once; whether the subscriber receives its subscription before the upstream is
  subscribed to, when the upstream hands over its subscription, or only later; whether the
  subscriber receives it at all when the upstream never hands one over. Inputs: an upstream that
  hands over its subscription inside `receive(subscriber:)`, and one that hands it over when the
  probe says so, with the record taken before and after.
- F3. What the upstream is asked for with `maxPublishers` left out, and when: at the handing over
  of the upstream's subscription or at the first request of the subscriber, and whether as
  `.unlimited`. Inputs: a subscriber that requests nothing, record; then `request(.max(1))`,
  record.
- F4. The same with `.max(1)`, `.max(2)`, and `.max(3)`: whether the upstream is asked for
  exactly that number, once. Whether a request of the subscriber ever reaches the upstream (the
  record after `request(.max(5))` and after `request(.unlimited)` must show the lines of the
  upstream's subscription, or none).
- F5. What the upstream is handed back from `receive(_:)` for an element, with `maxPublishers`
  left out and with `.max(2)`; whether the answer depends on the demand of the subscriber
  (subscriber with no request, with `.max(1)`, with `.unlimited`).
- F6. With `.max(1)` and with `.max(2)`: what the upstream is asked for when an inner publisher
  finishes (nothing, one more, the limit again), whether the request is made before or after
  other effects of that completion, and whether it is made when the upstream has already
  finished. Inputs: `.max(1)`, the upstream sends 1, `in1` sends 11 and finishes, record; the
  upstream sends 2, `in2` sends 21 and finishes, record. With `.max(2)`: two inner publishers
  active, the second finishes first.
- F7. An upstream that sends more elements than it was asked for. Inputs: `.max(1)`, the upstream
  sends 1 and then 2 while `in1` has not ended. Whether the closure is called for 2, whether
  `in2` is subscribed to at once, held until `in1` ends, or never, and what the upstream is handed
  back; then `in1` finishes, record.
- F8. `maxPublishers` of `.none`. The pages state no precondition. Whether the upstream is
  subscribed to and asked for anything, whether the closure is called for an element the upstream
  sends anyway, and whether the subscriber receives anything; then the upstream finishes.
  Bounded by: making the publisher with `.none` and reading `maxPublishers` without subscribing
  (which the pages cover), and the same sequence with `.max(1)` (F4, F7).
- F9. Whether the closure is called exactly once per element of the upstream, inside the
  upstream's `receive(_:)` (the line of the closure lies between the upstream's send and the
  demand handed back), and whether the inner publisher is subscribed to before that
  `receive(_:)` returns.

What an inner publisher is asked for, and elements without demand
- F10. What an inner publisher is asked for when it hands over its subscription, when the
  subscriber has requested `.unlimited`, `.max(3)`, and nothing: `.unlimited`, the subscriber's
  outstanding demand, `.max(1)`, or nothing. Inputs: one upstream element, the three subscribers,
  record after `in1` handed over its subscription. Whether the subscription of `in1` is requested
  from inside `in1`'s `receive(subscription:)`.
- F11. What an inner publisher is handed back from `receive(_:)` for an element, and whether a
  further `request(_:)` reaches its subscription after an element was delivered, for the three
  subscribers of F10.
- F12. With unlimited demand and two inner publishers active: whether each element is delivered to
  the subscriber inside the inner publisher's `receive(_:)`, in the order of arrival. Inputs:
  `in1` sends 11, `in2` sends 21, `in1` sends 12, `in2` sends 22; the record shows each delivery
  between the send and the demand handed back, or later.
- F13. An element of an inner publisher that arrives when the subscriber has no outstanding
  demand: delivered anyway, dropped, or held. Inputs: the subscriber requests nothing; `in1`
  sends 11; record; the subscriber requests `.max(1)`; record. If it is held: whether a second
  element of the same inner publisher (12, sent before the request) is held too, replaces the
  first, or is dropped (the record after `request(.max(1))` twice, or after `request(.max(2))`
  shows which elements arrive and in which order).
- F14. Held elements of two inner publishers: the order in which they are delivered when demand
  arrives (the order of arrival, or the order in which the inner publishers were subscribed to).
  Inputs: no demand; `in2` sends 21, then `in1` sends 11; `request(.max(1))`, record;
  `request(.max(1))`, record. And what each inner publisher is asked for after its held element
  was delivered.
- F15. Finite demand across inner publishers. Inputs: the subscriber requests `.max(2)`; `in1`
  sends 11, `in2` sends 21, `in1` sends 12, record; then `request(.max(1))`, record. Whether the
  third element is held and then delivered, and what `in1` and `in2` were asked for and handed
  back at each step.
- F16. The demand the subscriber returns from `receive(_:)`: whether it is added to the
  outstanding demand. Inputs: `request(.max(1))`, a subscriber that returns `.max(1)` for its
  first element and `.none` afterwards; `in1` sends 11, 12, 13; the record shows two elements
  delivered and one held, or one and two. The same with a returned `.unlimited`.

Completion order
- F17. The upstream finishes while inner publishers are active: whether the subscriber is
  finished only when the last inner publisher has finished, and whether elements of the inner
  publishers sent after the upstream's end are delivered. Inputs: unlimited demand; the upstream
  sends 1, 2 and finishes, record; `in1` sends 11 and finishes, record; `in2` sends 21 and
  finishes, record.
- F18. All inner publishers have finished and then the upstream finishes: whether the subscriber
  is finished inside the upstream's completion. And an upstream that finishes without ever having
  sent an element (also `Empty` as the upstream, with a sink).
- F19. The upstream and every inner publisher have finished while an element is held for want of
  demand: whether the completion reaches the subscriber at once (and the element is lost), or
  only after the element was delivered. Inputs: no demand; the upstream sends 1 and finishes;
  `in1` sends 11 and finishes; record; `request(.max(1))`; record.
- F20. Whether the completion reaches a subscriber that never requested anything, when nothing is
  held. Inputs: no demand; the upstream sends 1 and finishes; `in1` finishes without an element;
  record.
- F21. What follows an end: after the subscriber was finished, the upstream or an inner publisher
  sends a further element or a further end, and the subscriber requests again. Whether anything
  reaches the subscriber or a subscription, and what the sender is handed back.

Failure
- F22. An inner publisher fails while another is active and the upstream has not ended: whether
  the failure reaches the subscriber at once, whether the upstream and the other inner publisher
  are cancelled and in which order relative to each other and to the subscriber's
  `receive(completion:)`, and whether the failing inner publisher's own subscription is
  cancelled. Then: an element of the surviving inner publisher and of the upstream (delivered or
  not, the closure called or not, what is handed back).
- F23. The upstream fails while inner publishers are active: whether the subscriber fails at once
  or after the inner publishers end, and whether the inner publishers are cancelled, in which
  order.
- F24. A failure while an element is held for want of demand (of an inner publisher, and of the
  upstream): whether the failure is passed on at once and the element dropped. Inputs: as F19
  with a failure in place of the last completion, and a request afterwards.
- F25. A second failure: after an inner publisher failed, another inner publisher or the upstream
  fails with the other error case. Whether the subscriber receives only the first.

Cancellation
- F26. `cancel()` through the subscription the subscriber received, with two inner publishers
  active: whether the upstream and both inner publishers are cancelled and in which order; a
  second `cancel()`; a `request(_:)` after it; elements and ends sent by the upstream and the
  inner publishers afterwards (delivered or not, the closure called or not). Also `cancel()`
  before the upstream sent anything, and `cancel()` before the upstream handed over its
  subscription, followed by the handing over (whether that subscription is cancelled).

Calls the pages set no rule for
- F27. `request(.none)` through the subscription the subscriber received. Bounded by:
  `request(.max(1))` as the first request (F13).
- F28. An upstream that sends an element, a completion, or a failure before it handed over a
  subscription; one that hands over a second subscription (whether the second is cancelled and
  the first kept); one that sends after it finished (F21).
- F29. An inner publisher that sends an element or an end before it handed over a subscription;
  one that hands over a second subscription; one that sends more than it was asked for, for each
  answer F10 can have (covered by F13 when the inner publisher is asked for nothing or one); one
  that never hands over a subscription while `maxPublishers` is `.max(1)` and then finishes
  (whether that counts as the end of one of the limited subscriptions).
- F31. A call back into the operator. Inputs: a subscriber whose `receive(_:)` makes the upstream
  send the next element, makes an inner publisher send, calls `request(.max(1))`, or calls
  `cancel()` before it returns; a closure that makes the upstream send while it runs. The record
  shows whether the nested event is handled inside the outer call or after it, and the order in
  which the subscriber sees the elements.

The other overloads and other publishers
- F30. [fmInnerNever], [fmUpNever], [fmBothNever]: whether the sequence of events of F3, F5, F10,
  F12, F17, and F22 (where a failure is possible: [fmInnerNever] only through the upstream,
  [fmUpNever] only through an inner publisher, [fmBothNever] never) is the one of [fm]; what the
  logging upstream of [fmUpNever] and the logging inner publisher of [fmInnerNever] see is seen
  through `Publishers.SetFailureType`. For [fmInnerNever]: whether `transform` of the result,
  called with an element, returns a `SetFailureType` whose `upstream` is the publisher the
  closure returns (an `Equatable` inner publisher such as `Just`). For [fmUpNever]: whether the
  `upstream` of the result's `upstream` is the receiver.
- F32. Inner publishers that deliver everything while they are being subscribed to. Inputs, each
  with a sink (unlimited demand) and with a logging subscriber of `.max(2)` followed by further
  requests of `.max(1)`: `[1, 2, 3].publisher.flatMap { Just($0 * 10) }`;
  `[1, 2, 3].publisher.flatMap { [$0 * 10 + 1, $0 * 10 + 2].publisher }`; the same with
  `maxPublishers: .max(1)`; an upstream `PassthroughSubject` with sequence publishers as inner
  publishers. The order of the elements, when the completion arrives, and which elements wait for
  demand.
- F33. `Empty` and `Fail` as inner publishers, and `Fail` as the upstream: an inner `Empty` that
  completes at once between two inner publishers that publish, with `.max(1)`; an inner `Fail`
  for the second of three upstream elements of a sequence publisher (whether the closure is
  called for the third, and which elements arrive before the failure).
- F34. Subjects as inner publishers, one subject per upstream element (never one subject twice,
  see above): an inner `CurrentValueSubject` delivers its value when it is subscribed to (the
  order relative to the upstream's next element), and `send(completion:)` on the upstream
  subject while an inner subject is active.
- F35. A second subscriber of the same `FlatMap` value: whether the upstream is subscribed to
  again, the closure is called for each subscriber's elements, and the two streams are
  independent. Each subscriber has a log of its own (R65); the upstream is a logging publisher
  that sends to one subscriber at a time on command.

What the subscriptions are
- F36. The subscription the subscriber receives: whether it has a `description`, a custom mirror,
  and a playground description, and their values (the text, the labels of the mirror's children
  and its display style, the playground description); its `combineIdentifier` compared with the
  one of a second subscription of the same publisher (different or equal).
- F37. What the operator subscribes to the upstream (the subscriber the logging upstream
  receives): the same questions as F36, whether it is also a `Subscription` or a `Cancellable`
  (a cast), and whether it is the same object as, or has the `combineIdentifier` of, the
  subscription the subscriber received.
- F38. What the operator subscribes to an inner publisher: the same questions as F37, and whether
  two inner publishers receive subscribers with different `combineIdentifier`s.
- F39. What is released, and when: whether the subscriber (a class instance held weakly by the
  probe) is released after a completion, a failure, and a `cancel()` while the probe still holds
  the subscription it received and the logging publishers still hold what was subscribed to
  them; and whether an object the closure captures is released then.

### switchToLatest

Unless an item says otherwise, the operator is [stl] over a logging upstream whose output type is
the logging inner publisher, with a logging subscriber. The same sequence of events is asked of
the publisher made with `Publishers.SwitchToLatest.init(upstream:)` wherever an item says "also
through the initializer".

Subscription and what the upstream is asked for
- S1. What `upstream` of the result holds: whether it is the receiver itself (an `Equatable`
  receiver, such as a `Just` of a `Just`, compares equal), also through the initializer. Whether
  making the publisher subscribes to anything.
- S2. The order of the first calls when the subscriber is attached: whether the upstream is
  subscribed to at once; whether the subscriber receives its subscription before the upstream is
  subscribed to, when the upstream hands over its subscription, or only later; whether it
  receives one at all when the upstream never hands one over. Inputs as F2.
- S3. What the upstream is asked for, and when: at the handing over of its subscription or at
  the first request of the subscriber; `.unlimited`, the subscriber's demand, or `.max(1)`.
  Whether later requests of the subscriber reach the upstream. Inputs: a subscriber that requests
  nothing, record; `request(.max(1))`, record; `request(.unlimited)`, record.
- S4. What the upstream is handed back from `receive(_:)` for an inner publisher, with a
  subscriber of no demand, of `.max(1)`, and of `.unlimited`.
- S5. Whether an inner publisher is subscribed to inside the upstream's `receive(_:)`, before it
  returns, and whether it is subscribed to when the subscriber has requested nothing yet.

What an inner publisher is asked for
- S6. What the first inner publisher is asked for when it hands over its subscription, when the
  subscriber has requested `.unlimited`, `.max(3)`, and nothing; and whether, in the last case, a
  later `request(.max(2))` of the subscriber reaches the inner publisher's subscription, with
  which demand.
- S7. A request of the subscriber made before any inner publisher arrived: whether the first
  inner publisher is then asked for it. A request made while an inner publisher is active:
  whether it reaches that inner publisher's subscription unchanged. Inputs: `request(.max(2))`,
  the upstream sends `in1`, record; `request(.max(1))`, record.
- S8. The switch. Inputs: unlimited demand; the upstream sends `in1`; `in1` sends 11; the
  upstream sends `in2`; record; `in1` sends 12; `in2` sends 21; record. The order of the
  cancellation of `in1` and the subscribing to `in2` (the documented statement is that `in1` is
  cancelled; whether before `in2` is subscribed to, or after), what `in1` is handed back for 12,
  and whether 12 reaches the subscriber.
- S9. What the new inner publisher is asked for after a switch with finite demand: what is left
  of the subscriber's demand after the elements already delivered, the demand as first
  requested, or `.unlimited`. Inputs: `request(.max(3))`; `in1` sends 11; the upstream sends
  `in2`; record of what `in2`'s subscription is asked for; `in2` sends 21, 22; record of what
  arrives. A third element of `in2`, beyond the demand, ends the process (S10, "Ended the
  process").
- S10. An inner publisher that sends more than it was asked for, and one that sends when the
  subscriber has no demand: delivered, dropped, or held; what it is handed back. Inputs: no
  demand; the upstream sends `in1`; `in1` sends 11; record; `request(.max(1))`; record. And
  `request(.max(1))`; `in1` sends 11, 12; record; `request(.max(1))`; record. Both inputs end the
  process ("Ended the process"); in their place the same scripts send the element only after the
  request that makes room for it.
- S11. The demand the subscriber returns from `receive(_:)`: whether it is handed back to the
  inner publisher, added to the outstanding demand, and carried over a switch. Inputs:
  `request(.max(1))`, a subscriber that returns `.max(1)` for its first element; `in1` sends 11
  (record of what `in1` is handed back); the upstream sends `in2` (record of what `in2` is asked
  for).
- S12. An inner publisher that hands over its subscription late: the upstream sends `in1`, which
  does not hand over a subscription, then `in2`. Whether `in1` is cancelled when it hands one over
  afterwards, and whether an element it sends then reaches the subscriber.

Completion order
- S13. The upstream finishes while an inner publisher is active: whether the subscriber is
  finished only when that inner publisher finishes, and whether its elements sent in between are
  delivered. Inputs: unlimited demand; the upstream sends `in1` and finishes, record; `in1`
  sends 11, record; `in1` finishes, record.
- S14. An inner publisher finishes while the upstream has not ended: whether the subscriber is
  left unfinished, whether a request of the subscriber made then is kept for the next inner
  publisher, and whether the next inner publisher the upstream sends is subscribed to and its
  elements delivered. Then the upstream finishes with no inner publisher active: whether the
  subscriber is finished inside the upstream's completion.
- S15. An upstream that finishes without ever having sent an inner publisher (also `Empty` as
  the upstream, with a sink), and one whose completion reaches a subscriber that never requested
  anything.
- S16. A completion of an inner publisher that was replaced: `in1` finishes after the upstream
  sent `in2`. Whether it is ignored (the subscriber stays unfinished after the upstream has
  finished too, until `in2` finishes).
- S17. What follows an end: after the subscriber was finished, the upstream sends a further
  inner publisher (subscribed to or not), an inner publisher sends a further element, and the
  subscriber requests again.

Failure
- S18. The active inner publisher fails: whether the failure reaches the subscriber at once,
  whether the upstream is cancelled, in which order relative to the subscriber's
  `receive(completion:)`, and whether the inner publisher's own subscription is cancelled. Then
  the upstream sends a further inner publisher (subscribed to or not).
- S19. The upstream fails while an inner publisher is active: whether the subscriber fails at
  once or when the inner publisher ends, and whether the inner publisher is cancelled.
- S20. A failure of an inner publisher that was replaced: `in1` fails after the upstream sent
  `in2`. Whether the subscriber receives it. And a second failure with the other error case
  after the first reached the subscriber.
- S21. A failure when the subscriber has requested nothing: whether it is delivered.

Cancellation
- S22. `cancel()` through the subscription the subscriber received, with an inner publisher
  active: whether the upstream and the inner publisher are cancelled and in which order; a
  second `cancel()`; a `request(_:)` after it; an inner publisher the upstream sends afterwards
  (subscribed to or not, cancelled or not) and an element of the old one. Also `cancel()` before
  any inner publisher arrived, and before the upstream handed over its subscription, followed by
  the handing over.

Calls the pages set no rule for
- S23. `request(.none)` through the subscription the subscriber received, before and while an
  inner publisher is active. Bounded by: `request(.max(1))` in the same places (S7).
- S24. An upstream that sends an inner publisher, a completion, or a failure before it handed
  over a subscription; one that hands over a second subscription; one that sends after it
  finished (S17).
- S25. An inner publisher that sends an element or an end before it handed over a subscription,
  and one that hands over a second subscription. The end (`.finished`) sent before the handing
  over ends the process ("Ended the process"); in its place an inner publisher that hands over
  its subscription only after the upstream finished, and then sends an element and its end.
- S27. A call back into the operator. Inputs: a subscriber whose `receive(_:)` makes the upstream
  send the next inner publisher, calls `request(.max(1))`, or calls `cancel()` before it returns;
  an inner publisher that sends an element from inside the `request(_:)` it receives. The record
  shows whether the nested event is handled inside the outer call or after it, and whether the
  element that was being delivered when the switch happened is followed by further elements of
  the old inner publisher.

The other overloads and other publishers
- S26. [stlUpNever], [stlInnerNever], [stlBothNever]: whether the sequence of events of S3, S6,
  S8, S13, and S18 or S19 (where a failure is possible: [stlUpNever] only through an inner
  publisher, [stlInnerNever] only through the upstream, [stlBothNever] never) is the one of
  [stl]; what the logging upstream of [stlUpNever] sees is seen through
  `Publishers.SetFailureType`, and what the logging upstream and the logging inner publishers of
  [stlInnerNever] see through `Publishers.Map` and `Publishers.SetFailureType`. For [stlUpNever]:
  whether the `upstream` of the result's `upstream` is the receiver. For [stlInnerNever]: whether
  the `upstream` of the result's `upstream` is the receiver, and whether its `transform`, called
  with an inner publisher, returns a `SetFailureType` whose `upstream` is that publisher
  (`Equatable` publishers such as `Just`).
- S28. Inner publishers that deliver everything while they are being subscribed to. Inputs, each
  with a sink and with a logging subscriber of `.max(2)` followed by further requests of
  `.max(1)`: a sequence publisher of three sequence publishers of two elements each; a sequence
  publisher of three `Just`; `Just(Just(1))`; an upstream `PassthroughSubject` of sequence
  publishers. Which elements arrive, in which order, which are lost when demand is short, and
  when the completion arrives.
- S29. Subjects as inner publishers, each sent once: a `CurrentValueSubject` delivers its value
  when it is subscribed to; elements sent to a replaced subject; `send(completion:)` on the
  upstream subject while an inner subject is active. One inner publisher sent twice in a row
  (the previous subscription cancelled and a new one made, or nothing done): with a logging
  publisher, not a subject (see above).
- S30. A second subscriber of the same `SwitchToLatest` value: whether the upstream is subscribed
  to again and the two streams are independent. Each subscriber has a log of its own (R65).

What the subscriptions are
- S31. The subscription the subscriber receives: whether it has a `description`, a custom mirror,
  and a playground description, and their values; its `combineIdentifier` compared with the one
  of a second subscription of the same publisher.
- S32. What the operator subscribes to the upstream: the same questions, whether it is also a
  `Subscription` or a `Cancellable`, and whether it is the same object as, or has the
  `combineIdentifier` of, the subscription the subscriber received.
- S33. What the operator subscribes to an inner publisher: the same questions, and whether the
  inner publisher after a switch receives a subscriber with a different `combineIdentifier`.
- S34. What is released, and when: whether the subscriber (a class instance held weakly by the
  probe) is released after a completion, a failure, and a `cancel()` while the probe still holds
  the subscription it received and the logging publishers still hold what was subscribed to them;
  and whether a replaced inner publisher (a class instance held weakly) is released after the
  switch.

## Probes per item

Probe names are relative to `conformance/probes/Combine/Flattening/`. Each Unspecified item names
the public probes whose goldens are to settle it (RULEBOOK R59); "and a holdout probe" marks the
items one of whose public probes has a sibling in the holdout. Holdout probes are counted but never
named here (RULEBOOK R56).

- F1: `flat_map_properties_operator`, `flat_map_properties_init`, `flat_map_made_not_subscribed`.
- F2: `flat_map_first_calls`, `flat_map_late_upstream_subscription`.
- F3: `flat_map_upstream_demand_default`.
- F4: `FlatMap_init_boundary`, `flat_map_upstream_demand_max1`, `flat_map_upstream_demand_max3`,
  and a holdout probe.
- F5: `flat_map_upstream_got_back`, `flat_map_upstream_got_back_max2`.
- F6: `FlatMap_init_boundary`, `flat_map_inner_finish_max1`, `flat_map_inner_finish_max2`,
  `flat_map_inner_finish_after_upstream_end`, and a holdout probe.
- F7: `flat_map_upstream_beyond_max`, and a holdout probe.
- F8: `flat_map_max_none`.
- F9: `flat_map_transform_inside_receive`, and a holdout probe.
- F10: `flat_map_inner_demand_unlimited`, `flat_map_inner_demand_max3`,
  `flat_map_inner_demand_none`, and a holdout probe.
- F11: `flat_map_inner_got_back`.
- F12: `flat_map_interleaved`, and a holdout probe.
- F13: `flat_map_value_without_demand`, `flat_map_two_held_values`, and a holdout probe.
- F14: `flat_map_held_order`, and a holdout probe.
- F15: `flat_map_finite_demand`, and a holdout probe.
- F16: `flat_map_returned_demand_max1`, `flat_map_returned_demand_unlimited`, and a holdout probe.
- F17: `flat_map_upstream_finishes_first`, and a holdout probe.
- F18: `flat_map_upstream_finishes_last`, `flat_map_upstream_finishes_without_elements`,
  `flat_map_empty_upstream_sink`, and a holdout probe.
- F19: `flat_map_finish_while_holding`, and a holdout probe.
- F20: `flat_map_finish_without_demand`.
- F21: `flat_map_after_completion`, and a holdout probe.
- F22: `flat_map_inner_failure_cancels`, and a holdout probe.
- F23: `flat_map_upstream_failure`, and a holdout probe.
- F24: `flat_map_inner_failure_while_holding`, `flat_map_upstream_failure_while_holding`, and a
  holdout probe.
- F25: `flat_map_second_failure`, and a holdout probe.
- F26: `flat_map_cancel`, `flat_map_cancel_before_elements`,
  `flat_map_cancel_before_upstream_subscription`, and a holdout probe.
- F27: none; the call ends the process ("Ended the process"), bounded by
  `flat_map_value_without_demand`.
- F28: `flat_map_upstream_value_before_subscription`,
  `flat_map_upstream_finish_before_subscription`, `flat_map_upstream_failure_before_subscription`,
  `flat_map_upstream_second_subscription`, `flat_map_upstream_send_after_finish`.
- F29: `flat_map_inner_value_before_subscription`, `flat_map_inner_finish_before_subscription`,
  `flat_map_inner_second_subscription`, `flat_map_inner_beyond_demand`,
  `flat_map_inner_never_subscribes_max1`, and a holdout probe.
- F31: `flat_map_reentrant_upstream_send`, `flat_map_reentrant_inner_send`,
  `flat_map_reentrant_request`, `flat_map_reentrant_cancel`, `flat_map_reentrant_transform`, and a
  holdout probe.
- F30: `flat_map_events_reference`, `flat_map_inner_never_events`, `flat_map_up_never_events`,
  `flat_map_both_never_events`, `flat_map_inner_never_upstream_failure`,
  `flat_map_up_never_inner_failure`, `flat_map_inner_never_transform`,
  `flat_map_up_never_upstream`, and a holdout probe.
- F32: `flat_map_just_sink`, `flat_map_just_demand`, `flat_map_sequences_sink`,
  `flat_map_sequences_demand`, `flat_map_sequences_max1_sink`, `flat_map_sequences_max1_demand`,
  `flat_map_subject_upstream_sequences`, `flat_map_subject_upstream_sequences_demand`.
- F33: `flat_map_empty_inner_max1`, `flat_map_fail_inner`, `flat_map_fail_upstream`.
- F34: `flat_map_current_value_inner`, `flat_map_subject_upstream_finish_active_inner`.
- F35: `flat_map_second_subscriber`.
- F36: `flat_map_subscription_describable`, `flat_map_subscription_identity`.
- F37: `flat_map_upstream_subscriber`.
- F38: `flat_map_inner_subscriber`.
- F39: `flat_map_release_after_finish`, `flat_map_release_after_failure`,
  `flat_map_release_after_cancel`, `flat_map_release_captured`.
- S1: `switch_to_latest_upstream_property`, `switch_to_latest_upstream_init`,
  `switch_to_latest_made_not_subscribed`, `prop_SwitchToLatest_upstream_boundary`.
- S2: `switch_to_latest_first_calls`, `switch_to_latest_late_upstream_subscription`.
- S3: `SwitchToLatest_init_boundary`, `switch_to_latest_upstream_demand`.
- S4: `switch_to_latest_upstream_got_back`.
- S5: `switch_to_latest_subscribe_inside_receive`.
- S6: `switch_to_latest_inner_demand_unlimited`, `switch_to_latest_inner_demand_max3`,
  `switch_to_latest_inner_demand_none`, and a holdout probe.
- S7: `switch_to_latest_request_before_inner`.
- S8: `switch_to_latest_switch`, and a holdout probe.
- S9: `switch_to_latest_demand_after_switch`, and a holdout probe.
- S10: `switch_to_latest_value_after_request`, `switch_to_latest_demand_used_up`, and a holdout
  probe; the inputs the item names end the process ("Ended the process").
- S11: `switch_to_latest_returned_demand`, and a holdout probe.
- S12: `switch_to_latest_late_inner_subscription`, and a holdout probe.
- S13: `switch_to_latest_upstream_finishes_first`, and a holdout probe.
- S14: `switch_to_latest_inner_finishes_first`, and a holdout probe.
- S15: `switch_to_latest_empty_upstream`, `switch_to_latest_finish_without_demand`,
  `switch_to_latest_Empty_sink`.
- S16: `switch_to_latest_replaced_finishes`.
- S17: `switch_to_latest_after_completion`, and a holdout probe.
- S18: `switch_to_latest_inner_failure`, and a holdout probe.
- S19: `switch_to_latest_upstream_failure`, and a holdout probe.
- S20: `switch_to_latest_replaced_failure`, `switch_to_latest_second_failure`, and a holdout probe.
- S21: `switch_to_latest_failure_without_demand`.
- S22: `switch_to_latest_cancel`, `switch_to_latest_cancel_before_inner`,
  `switch_to_latest_cancel_before_upstream_subscription`, and a holdout probe.
- S23: none; the call ends the process ("Ended the process"), bounded by
  `switch_to_latest_request_before_inner`.
- S24: `switch_to_latest_upstream_value_before_subscription`,
  `switch_to_latest_upstream_finish_before_subscription`,
  `switch_to_latest_upstream_failure_before_subscription`,
  `switch_to_latest_upstream_second_subscription`, `switch_to_latest_upstream_send_after_finish`,
  and a holdout probe.
- S25: `switch_to_latest_inner_value_before_subscription`,
  `switch_to_latest_pending_inner_upstream_end`, `switch_to_latest_inner_second_subscription`;
  an end sent before the handing over ends the process ("Ended the process").
- S27: `switch_to_latest_reentrant_upstream_send`, `switch_to_latest_reentrant_request`,
  `switch_to_latest_reentrant_cancel`, `switch_to_latest_reentrant_inner_request`, and a holdout
  probe.
- S26: `switch_to_latest_events_reference`, `switch_to_latest_up_never_events`,
  `switch_to_latest_inner_never_events`, `switch_to_latest_both_never_events`,
  `switch_to_latest_up_never_inner_failure`, `switch_to_latest_inner_never_upstream_failure`,
  `switch_to_latest_up_never_upstream`, `switch_to_latest_inner_never_upstream`, and a holdout
  probe.
- S28: `switch_to_latest_sequences_sink`, `switch_to_latest_sequences_demand`,
  `switch_to_latest_justs_sink`, `switch_to_latest_justs_demand`, `switch_to_latest_just_just`,
  `switch_to_latest_subject_upstream_sequences`,
  `switch_to_latest_subject_upstream_sequences_demand`, `switch_to_latest_just_just_demand`.
- S29: `switch_to_latest_current_value_inner`,
  `switch_to_latest_subject_upstream_finish_active_inner`, `switch_to_latest_same_inner_twice`.
- S30: `switch_to_latest_second_subscriber`.
- S31: `switch_to_latest_subscription_describable`, `switch_to_latest_subscription_identity`.
- S32: `switch_to_latest_upstream_subscriber`.
- S33: `switch_to_latest_inner_subscriber`.
- S34: `switch_to_latest_release_after_finish`, `switch_to_latest_release_after_failure`,
  `switch_to_latest_release_after_cancel`, `switch_to_latest_release_replaced_inner`.

The items of RULEBOOK R64 are bounded by public probes that give the nearest inputs the pages
cover: F8 by `prop_FlatMap_maxPublishers_boundary` (the limit `.none` read without subscribing),
`flat_map_upstream_demand_max1`, and `flat_map_upstream_beyond_max`; F27 by
`flat_map_value_without_demand`; S23 by `switch_to_latest_request_before_inner`; S10 by
`switch_to_latest_value_after_request`, `switch_to_latest_demand_used_up`,
`switch_to_latest_inner_demand_none`, and `switch_to_latest_returned_demand`; the end of S25 sent
before the handing over by `switch_to_latest_pending_inner_upstream_end`,
`switch_to_latest_late_inner_subscription`, and `switch_to_latest_inner_value_before_subscription`;
F28, F29, S24, and S25 by the probes of the same calls made in the order the protocol asks (F2, F10, F21, S2, S6,
S17); F31 and S27 by the same scripts without the nested call (F12, F13, S8, S10).

## Probes of the documented statements and of each symbol

- The statements under "What the pages state and a probe can record directly": `flat_map_values`,
  `flat_map_inner_failure`, `flat_map_inner_finish_not_end`, `prop_FlatMap_maxPublishers`,
  `prop_FlatMap_transform`, `switch_to_latest_values`, `switch_to_latest_switch_cancels`,
  `switch_to_latest_finished_before_next`, with the probes of the properties below.
- `Publisher.flatMap(maxPublishers:_:)` [fm]: `flat_map_values`, `flat_map_empty_upstream_sink`,
  `flat_map_subject_upstream_sequences`.
- `Publisher.flatMap(maxPublishers:_:)` [fmInnerNever]: `flat_map_inner_never_events`,
  `flat_map_inner_never_upstream_failure`, `flat_map_inner_never_transform`,
  `typealias_FlatMap_Output_set_failure`.
- `Publisher.flatMap(maxPublishers:_:)` [fmUpNever]: `flat_map_up_never_events`,
  `flat_map_up_never_inner_failure`, `flat_map_up_never_upstream`,
  `typealias_FlatMap_Failure_up_never`.
- `Publisher.flatMap(maxPublishers:_:)` [fmBothNever]: `flat_map_both_never_events`,
  `flat_map_just_sink`, `flat_map_sequences_sink`, `prop_FlatMap_upstream_both_never`.
- `Publisher.switchToLatest()` [stl]: `switch_to_latest_values`, `switch_to_latest_empty_upstream`,
  `switch_to_latest_subject_upstream_sequences`.
- `Publisher.switchToLatest()` [stlUpNever]: `switch_to_latest_up_never_events`,
  `switch_to_latest_up_never_inner_failure`, `switch_to_latest_up_never_upstream`,
  `typealias_SwitchToLatest_Failure_up_never`.
- `Publisher.switchToLatest()` [stlInnerNever]: `switch_to_latest_inner_never_events`,
  `switch_to_latest_inner_never_upstream_failure`, `switch_to_latest_inner_never_upstream`,
  `typealias_SwitchToLatest_Output_inner_never`.
- `Publisher.switchToLatest()` [stlBothNever]: `switch_to_latest_both_never_events`,
  `switch_to_latest_sequences_sink`, `switch_to_latest_justs_sink`, `switch_to_latest_just_just`.
- `Publishers.FlatMap.init(upstream:maxPublishers:transform:)`: `flat_map_properties_init`,
  `prop_FlatMap_maxPublishers_init`, `prop_FlatMap_upstream_init`, `prop_FlatMap_transform_init`,
  `FlatMap_init_values`, `FlatMap_init_boundary`, `FlatMap_init_same_as_operator`.
- `Publishers.FlatMap.upstream`: `flat_map_properties_operator`, `prop_FlatMap_upstream`,
  `prop_FlatMap_upstream_init`, `prop_FlatMap_upstream_subscribed_directly`,
  `prop_FlatMap_upstream_both_never`.
- `Publishers.FlatMap.maxPublishers`: `prop_FlatMap_maxPublishers`,
  `prop_FlatMap_maxPublishers_init`, `prop_FlatMap_maxPublishers_boundary`.
- `Publishers.FlatMap.transform`: `prop_FlatMap_transform`, `prop_FlatMap_transform_init`,
  `prop_FlatMap_transform_subscribed`.
- `Publishers.FlatMap.Output`: `typealias_FlatMap_Output`, `typealias_FlatMap_Output_set_failure`,
  `typealias_FlatMap_Output_sink`.
- `Publishers.FlatMap.Failure`: `typealias_FlatMap_Failure`, `typealias_FlatMap_Failure_up_never`,
  `typealias_FlatMap_Failure_completion`.
- the structure `Publishers.FlatMap` and its conformance to `Publisher`:
  `flat_map_second_subscriber`, `FlatMap_erased`, `FlatMap_generic`, `FlatMap_receive_subscriber`,
  `FlatMap_receive_subscriber_no_demand`, `FlatMap_receive_subscriber_same_as_subscribe`,
  `flat_map_properties_init`, `prop_FlatMap_maxPublishers_init`, `prop_FlatMap_upstream_init`,
  `prop_FlatMap_transform_init`, `FlatMap_init_values`, `FlatMap_init_boundary`,
  `FlatMap_init_same_as_operator`.
- `Publishers.FlatMap.receive(subscriber:)`: `FlatMap_receive_subscriber`,
  `FlatMap_receive_subscriber_no_demand`, `FlatMap_receive_subscriber_same_as_subscribe`.
- `Publishers.SwitchToLatest.init(upstream:)`: `switch_to_latest_upstream_init`,
  `SwitchToLatest_init_values`, `SwitchToLatest_init_boundary`,
  `SwitchToLatest_init_same_as_operator`.
- `Publishers.SwitchToLatest.upstream`: `switch_to_latest_upstream_property`,
  `switch_to_latest_upstream_init`, `prop_SwitchToLatest_upstream_boundary`,
  `prop_SwitchToLatest_upstream_subscribed_directly`.
- `Publishers.SwitchToLatest.Output`: `typealias_SwitchToLatest_Output`,
  `typealias_SwitchToLatest_Output_inner_never`, `typealias_SwitchToLatest_Output_sink`.
- `Publishers.SwitchToLatest.Failure`: `typealias_SwitchToLatest_Failure`,
  `typealias_SwitchToLatest_Failure_up_never`, `typealias_SwitchToLatest_Failure_completion`.
- the structure `Publishers.SwitchToLatest` and its conformance to `Publisher`:
  `switch_to_latest_second_subscriber`, `SwitchToLatest_erased`, `SwitchToLatest_generic`,
  `SwitchToLatest_receive_subscriber`, `SwitchToLatest_receive_subscriber_no_demand`,
  `SwitchToLatest_receive_subscriber_same_as_subscribe`, `switch_to_latest_upstream_init`,
  `SwitchToLatest_init_values`, `SwitchToLatest_init_boundary`,
  `SwitchToLatest_init_same_as_operator`.
- `Publishers.SwitchToLatest.receive(subscriber:)`: `SwitchToLatest_receive_subscriber`,
  `SwitchToLatest_receive_subscriber_no_demand`,
  `SwitchToLatest_receive_subscriber_same_as_subscribe`.

## Compile probes

One per entry of `api-docs` for the area, named there under `compileProbe`; the conformance, the
two aliases, and `receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers
to the symbol with the documented types and records one value, so that a build on the Mac confirms
the signature and a build on Linux the declaration. The probe of each mixed-failure overload uses
failures that leave only that overload and states the result type, also in a function generic over
the publishers; the probes of [fmBothNever] and [stlBothNever] state the result type they share
with [fm] and [stl] ("The overloads"): `compile_Publisher_flat_map`,
`compile_Publisher_flat_map_inner_never`, `compile_Publisher_flat_map_upstream_never`,
`compile_Publisher_flat_map_both_never`, `compile_Publisher_switch_to_latest`,
`compile_Publisher_switch_to_latest_upstream_never`,
`compile_Publisher_switch_to_latest_inner_never`, `compile_Publisher_switch_to_latest_both_never`,
`compile_type_FlatMap`, `compile_conformances_FlatMap`, `compile_FlatMap_init`,
`compile_FlatMap_upstream`, `compile_FlatMap_maxPublishers`, `compile_FlatMap_transform`,
`compile_type_SwitchToLatest`, `compile_conformances_SwitchToLatest`,
`compile_SwitchToLatest_init`, `compile_SwitchToLatest_upstream`.

## Probes and holdout

224 public probes, 18 of them compile probes, and 56 holdout probes (20.0% of the 280). Every
Unspecified item has at least one public probe ("Probes per item") or a record under "Ended the
process" with the public probes that bound it; every overload, the
initializers, the properties, the aliases, the conformances, and `receive(subscriber:)` have at
least three public probes besides their compile probe. The probes use the logging publisher and
subscriber of the vocabulary above, written into each probe; where one publisher is needed in two
places they use a logging publisher that serves one subscriber at a time, never a subject, and a
second subscriber logs to a log of its own (RULEBOOK R65).

Every holdout probe is the sibling of one public probe and names it in its header: the same calls
in the same order with other elements (each element, and each element a closure compares with,
raised by 100) and the other error case; six of them also take another limit or demand (once the
limit `.max(2)` for `.max(1)` with a request of `.max(4)` for `.max(5)`; twice a demand of
`.max(3)` for `.max(2)`; twice `.max(4)` for `.max(3)`; once `.max(5)` for `.max(3)`), two of those
with one further element where the demand grows. The 56 siblings are of 56 different public probes,
each named above under its item, its documented statement, or its symbol, so no behavior is
observed by the holdout alone (RULEBOOK R60).

## Answers from the oracle run

Each answer names the public probes whose goldens show it. "Delivered" means the logging
subscriber logged the element.

flatMap
- F1: `upstream` is the receiver, `maxPublishers` the limit given, `transform` the closure;
  making the publisher calls nothing (`flat_map_properties_operator`, `flat_map_properties_init`,
  `flat_map_made_not_subscribed`).
- F2: the subscriber receives its subscription first, and only then is the upstream subscribed
  to, whether or not the upstream ever hands one over (`flat_map_first_calls`,
  `flat_map_late_upstream_subscription`).
- F3, F4, F8: the upstream is asked for `maxPublishers` (`.unlimited` when left out, `.max(0)` for
  `.none`) once, when it hands over its subscription; no request of the subscriber reaches it
  (`flat_map_upstream_demand_default`, `flat_map_upstream_demand_max1`,
  `flat_map_upstream_demand_max3`, `flat_map_max_none`). With `.none` the process survives and an
  element sent anyway is turned into an inner publisher.
- F5: the upstream is handed back `.none` for every element (`flat_map_upstream_got_back`,
  `flat_map_upstream_got_back_max2`).
- F6: unless the limit is `.unlimited`, each `.finished` of an inner publisher asks the upstream
  for `.max(1)` inside that completion, also when the inner publisher never handed over a
  subscription, but not when that completion finishes the subscriber
  (`flat_map_inner_finish_max1`, `flat_map_inner_finish_max2`,
  `flat_map_inner_finish_after_upstream_end`, `flat_map_inner_never_subscribes_max1`,
  `FlatMap_init_boundary`, `flat_map_empty_inner_max1`).
- F7: the limit is not enforced: an element beyond it is turned into an inner publisher at once
  (`flat_map_upstream_beyond_max`).
- F9: the closure is called once per element inside the upstream's `receive(_:)`, and its
  publisher is subscribed to before that returns (`flat_map_transform_inside_receive`,
  `flat_map_reentrant_transform`).
- F10, F11: an inner publisher is asked, inside its `receive(subscription:)`, for `.unlimited`
  when the subscriber's demand is unlimited and for `.max(1)` otherwise; it is handed back `.max(1)`
  for an element delivered under finite demand and `.none` otherwise; a held element, once
  delivered, asks its publisher for `.max(1)` (`flat_map_inner_demand_unlimited`,
  `flat_map_inner_demand_max3`, `flat_map_inner_demand_none`, `flat_map_inner_got_back`).
- F12: each element is delivered inside the inner publisher's `receive(_:)`, in the order of
  arrival (`flat_map_interleaved`).
- F13, F14, F15: an element without demand is held; held elements of all inner publishers wait in
  one queue in the order of arrival and are delivered by later requests
  (`flat_map_value_without_demand`, `flat_map_two_held_values`, `flat_map_held_order`,
  `flat_map_finite_demand`, `flat_map_inner_beyond_demand`).
- F16: the demand the subscriber returns is added to its outstanding demand; a returned
  `.unlimited` makes it unlimited, without a new request to the inner publishers already active
  (`flat_map_returned_demand_max1`, `flat_map_returned_demand_unlimited`).
- F17, F18, F20: the subscriber is finished inside the last of the completions once the upstream
  has finished and no inner publisher that handed over a subscription is still active, also with
  no demand (`flat_map_upstream_finishes_first`, `flat_map_upstream_finishes_last`,
  `flat_map_upstream_finishes_without_elements`, `flat_map_empty_upstream_sink`,
  `flat_map_finish_without_demand`). An inner publisher that finished before it handed over its
  subscription is counted as active again once it hands one over
  (`flat_map_inner_finish_before_subscription`).
- F19: the completion waits for the held elements and follows the last of them
  (`flat_map_finish_while_holding`).
- F21: after the subscriber was finished, elements of inner publishers are still delivered under
  unlimited demand, the upstream's elements are dropped, and ends and requests reach nothing
  (`flat_map_after_completion`).
- F22, F25: an inner failure cancels the other inner publishers, in that order before the
  subscriber's failure, and neither the upstream nor the failing publisher; afterwards elements of
  the surviving inner publisher are still delivered, those of the upstream are dropped, and a
  second failure is not passed on (`flat_map_inner_failure_cancels`, `flat_map_inner_failure`,
  `flat_map_second_failure`).
- F23, F24: an upstream failure cancels the inner publishers before the subscriber fails; a failure
  drops the held elements and a later request delivers nothing
  (`flat_map_upstream_failure_while_holding`, `flat_map_inner_failure_while_holding`).
- F26: `cancel()` cancels the upstream, and the upstream's later elements are dropped; a
  subscription the upstream hands over after it is cancelled (`flat_map_cancel_before_elements`,
  `flat_map_cancel_before_upstream_subscription`).
- F28: an element of the upstream before its subscription is handled as usual; a completion before
  it reaches the subscriber, and the subscription handed over afterwards is cancelled; a second
  subscription is cancelled; an element after the upstream finished, with an inner publisher still
  active, is still turned into an inner publisher (`flat_map_upstream_value_before_subscription`,
  `flat_map_upstream_finish_before_subscription`, `flat_map_upstream_failure_before_subscription`,
  `flat_map_upstream_second_subscription`, `flat_map_upstream_send_after_finish`).
- F29: an inner element before the subscription is delivered; a second inner subscription is
  requested like the first and not cancelled (`flat_map_inner_value_before_subscription`,
  `flat_map_inner_second_subscription`, `flat_map_inner_beyond_demand`).
- F30: the three other overloads give the events of [fm] (`flat_map_events_reference`,
  `flat_map_inner_never_events`, `flat_map_up_never_events`, `flat_map_both_never_events`,
  `flat_map_up_never_inner_failure`, `flat_map_inner_never_transform`,
  `flat_map_up_never_upstream`).
- F31: nested events are handled inside the outer call, with no queueing
  (`flat_map_reentrant_upstream_send`, `flat_map_reentrant_inner_send`,
  `flat_map_reentrant_request`, `flat_map_reentrant_transform`).
- F32 to F35: as the rules above give (`flat_map_just_demand`, `flat_map_sequences_demand`,
  `flat_map_sequences_max1_demand`, `flat_map_current_value_inner`, `flat_map_second_subscriber`,
  and the other probes named for them).
- F36 to F38: the subscriber's subscription is the object subscribed to the upstream; both it and
  what is subscribed to an inner publisher describe themselves as `FlatMap`; the first has a mirror
  without children, the second one with the child `parentSubscription`; each inner publisher gets
  an object of its own, which is neither a `Subscription` nor a `Cancellable`
  (`flat_map_subscription_describable`, `flat_map_subscription_identity`,
  `flat_map_upstream_subscriber`, `flat_map_inner_subscriber`).
- F39: nothing is released after a completion, a failure, or a `cancel()`
  (`flat_map_release_after_finish`, `flat_map_release_after_failure`,
  `flat_map_release_after_cancel`, `flat_map_release_captured`).

switchToLatest
- S1: `upstream` is the receiver; making the publisher subscribes to nothing
  (`switch_to_latest_upstream_property`, `switch_to_latest_upstream_init`,
  `switch_to_latest_made_not_subscribed`).
- S2: as F2 (`switch_to_latest_first_calls`, `switch_to_latest_late_upstream_subscription`).
- S3, S4, S5: the upstream is asked for `.unlimited` when it hands over its subscription and
  handed back `.none`; requests of the subscriber never reach it; each inner publisher is
  subscribed to inside the upstream's `receive(_:)`, whatever the demand
  (`switch_to_latest_upstream_demand`, `switch_to_latest_upstream_got_back`,
  `switch_to_latest_subscribe_inside_receive`).
- S6, S7, S9: the inner publisher is asked, when it hands over its subscription, for the
  subscriber's outstanding demand (nothing when that is zero); later requests of the subscriber
  are passed on to it unchanged; after a switch the new one is asked for what is left
  (`switch_to_latest_inner_demand_unlimited`, `switch_to_latest_inner_demand_max3`,
  `switch_to_latest_inner_demand_none`, `switch_to_latest_request_before_inner`,
  `switch_to_latest_demand_after_switch`).
- S8: the previous inner subscription is cancelled before the next publisher is subscribed to;
  elements of the replaced publisher are dropped and it is handed back `.none`
  (`switch_to_latest_switch`, `switch_to_latest_switch_cancels`).
- S10: an element of the latest inner publisher without demand ends the process ("Ended the
  process"); within demand it is delivered (`switch_to_latest_value_after_request`,
  `switch_to_latest_demand_used_up`).
- S11: the demand the subscriber returns is handed back to the inner publisher and added to the
  outstanding demand (`switch_to_latest_returned_demand`).
- S12: a replaced inner publisher that hands over its subscription late is cancelled at once and
  its elements are dropped (`switch_to_latest_late_inner_subscription`).
- S13 to S16: the subscriber is finished once the upstream has finished and the latest inner
  publisher, counted as active from the moment it is subscribed to, has finished; completions of
  replaced publishers are ignored (`switch_to_latest_upstream_finishes_first`,
  `switch_to_latest_inner_finishes_first`, `switch_to_latest_empty_upstream`,
  `switch_to_latest_finish_without_demand`, `switch_to_latest_replaced_finishes`,
  `switch_to_latest_pending_inner_upstream_end`).
- S17: after the end the upstream's inner publishers are not subscribed to, elements of the last
  inner publisher are still delivered under unlimited demand, and requests reach nothing
  (`switch_to_latest_after_completion`).
- S18, S20, S21: a failure of the latest inner publisher cancels the upstream before the
  subscriber fails, also without demand; failures of replaced publishers and second failures are
  ignored (`switch_to_latest_inner_failure`, `switch_to_latest_replaced_failure`,
  `switch_to_latest_second_failure`, `switch_to_latest_failure_without_demand`).
- S19: an upstream failure cancels the latest inner publisher before the subscriber fails; that
  publisher's later elements are still delivered (`switch_to_latest_upstream_failure`).
- S22: `cancel()` cancels the inner publisher, then the upstream; afterwards nothing is
  delivered or passed on, and a subscription handed over later is cancelled
  (`switch_to_latest_cancel`, `switch_to_latest_cancel_before_inner`,
  `switch_to_latest_cancel_before_upstream_subscription`).
- S24: a subscription the upstream hands over after a completion is requested `.unlimited`, a
  second one is cancelled, and inner publishers sent after the upstream finished are dropped
  (`switch_to_latest_upstream_finish_before_subscription`,
  `switch_to_latest_upstream_failure_before_subscription`,
  `switch_to_latest_upstream_second_subscription`, `switch_to_latest_upstream_send_after_finish`,
  `switch_to_latest_upstream_value_before_subscription`).
- S25: an element of the latest inner publisher before its subscription is delivered; a second
  inner subscription is cancelled (`switch_to_latest_inner_value_before_subscription`,
  `switch_to_latest_inner_second_subscription`).
- S26: the three other overloads give the events of [stl] (`switch_to_latest_events_reference`
  and the probes named for S26).
- S27: nested events are handled inside the outer call (`switch_to_latest_reentrant_upstream_send`,
  `switch_to_latest_reentrant_request`, `switch_to_latest_reentrant_cancel`,
  `switch_to_latest_reentrant_inner_request`).
- S28 to S30: as the rules above give (`switch_to_latest_sequences_demand`,
  `switch_to_latest_justs_demand`, `switch_to_latest_same_inner_twice`,
  `switch_to_latest_second_subscriber`, and the other probes named for them).
- S31 to S34: as F36 to F39 with the text `SwitchToLatest`; a replaced inner publisher is not
  kept alive (`switch_to_latest_subscription_describable`, `switch_to_latest_upstream_subscriber`,
  `switch_to_latest_inner_subscriber`, `switch_to_latest_release_replaced_inner`, and the other
  release probes).

## Ended the process

Public probes that ended the oracle host's process (oracle runs of 2026-11-28; the crash log names
no cause), each with the precondition stated for it (RULEBOOK R64) and the public probes that took
its place. Each receiver is a `Publishers.FlatMap` or `Publishers.SwitchToLatest` over the logging
publishers of the vocabulary above (failure type the probe's error enumeration), subscribed to by a
logging subscriber; neither crash is in the probe's own code.

- F27, `flatMap`: `request(.none)` through the subscription the subscriber received, as its first
  request, with `maxPublishers` left out, the upstream subscribed to and its subscription handed
  over, and nothing sent yet (`flat_map_request_none`, deleted). Precondition: a request for no
  elements through that subscription; the recorded case meets it and no golden contradicts it.
  Bounded by `flat_map_value_without_demand` (the same state with no request, then
  `request(.max(1))`).
- S23, `switchToLatest`: `request(.none)` through the subscription the subscriber received, first
  before any inner publisher arrived and then with `in1` active (`switch_to_latest_request_none`,
  deleted; which of the two calls ended the process is not known). Precondition: a request for no
  elements through that subscription; the recorded case meets it and no golden contradicts it.
  Bounded by `switch_to_latest_request_before_inner`.
- S10, `switchToLatest`: the inner publisher the operator is subscribed to at the time (the one the
  upstream sent last) sends an element while the subscriber's outstanding demand is zero, that is
  when the elements already delivered use up every demand the subscriber requested or returned
  from `receive(_:)`. Recorded with: no demand and one element (`switch_to_latest_value_without_demand`,
  deleted); `.max(1)` and two elements (`switch_to_latest_beyond_demand`, deleted); and, before
  their repair, a third element of `in2` after a switch under `.max(3)` (S9), a third element of
  `in2` after `.max(1)` used by `in1` and a request of `.max(2)` (S14), a third element under
  `.max(1)` with one further `.max(1)` requested inside `receive(_:)` (S27), a second element sent
  from inside `in1`'s `request(.max(1))` (S27), and the same through `receive(subscriber:)` and the
  initializer. Precondition: as stated; the recorded cases meet it, and no golden contradicts it:
  under `.unlimited` an element sent before the inner publisher handed over its subscription is
  delivered (`switch_to_latest_inner_value_before_subscription`), so the bound is the subscriber's
  demand, not what the inner publisher was asked for. Bounded by
  `switch_to_latest_value_after_request`, `switch_to_latest_demand_used_up`, and the repaired
  probes, which send each element only within the demand.
- S25, `switchToLatest`: the inner publisher the upstream sent last sends `.finished` before it
  handed over a subscription, with `.unlimited` demand and the upstream not finished
  (`switch_to_latest_inner_finish_before_subscription` and two variants that continued with the
  handing over or with the upstream's end, all deleted; each ended the process, so the end itself
  did). Precondition: that inner publisher sends `.finished` before it handed over a subscription;
  the recorded case meets it and no golden contradicts it (flatMap survives the same call,
  `flat_map_inner_finish_before_subscription`, but that is another type). Bounded by
  `switch_to_latest_pending_inner_upstream_end`, `switch_to_latest_inner_value_before_subscription`,
  and `switch_to_latest_late_inner_subscription`.

## Not probed

What the items above leave out, with the inputs that would settle each (RULEBOOK R62):

- Elements, ends, requests, and cancellations from more than one thread at a time. Every item is
  stated for one thread. Inputs: F12 and S8 with the inner publishers sending from two queues.
- Demands near `Int.max` and their sums. Inputs: F15 and S9 with `request(.max(Int.max - 1))`
  twice.
- `maxPublishers` above three, and `.max(Int.max)`. Inputs: F4 and F6 with `.max(4)` and four
  inner publishers.
- More than two inner publishers active at once under `.unlimited`, beyond the three of F32.
  Inputs: F12 and F22 with five inner publishers.
- Inner publishers or upstreams that deliver on a scheduler (`Combine/Schedulers`,
  `Combine/Timing`) or from `URLSession`, as the examples of [fm] and [stl] do; those examples
  depend on the network and on timing.
- The values of `description`, the mirror, and the playground description of the two structures
  themselves; no page lists such a conformance for them.
- Which overload a call selects when both failures are `Never` (a rule of the compiler; the result
  types agree, see "The overloads").
- The unused generic parameter `T` of [fm]: nothing can be said of it but that the declaration
  builds with `T` inferred.
- An element at zero demand from an inner publisher of switchToLatest that was replaced, and a
  failure (not `.finished`) sent by an inner publisher before it handed over a subscription; both
  are reached from the records of S10 and S25 only by analogy. Inputs: S8 under `.max(1)` with
  `in1` sending 12 after the switch and 11 already delivered; S25 with `in1` failing before the
  handing over.
- F31 and S27 beyond the inputs they name: a nested call two levels deep, and a closure of
  flatMap that cancels the subscription.
- The order in which `cancel()` and an upstream failure cancel two or more active inner
  publishers of flatMap (the probes that showed it were quarantined: three runs did not agree).
  The implementation cancels the upstream first, then the inner publishers in the order they were
  subscribed to. Inputs: F26 and F23 with two inner publishers, recorded per publisher.
- Elements of a flatMap inner publisher after `cancel()`; the implementation passes them on under
  demand, as it does after a completion. Inputs: F26 with `in1` sending after the `cancel()`.
- A flatMap inner publisher subscribed to but without a subscription yet when the upstream
  finishes: the implementation finishes the subscriber when no inner publisher holds a
  subscription. Inputs: F17 with `in1` handing over its subscription only after the upstream's end.
- Whether flatMap asks the upstream for `.max(1)` when an inner publisher finishes after the
  upstream finished and another inner publisher is still active; the implementation asks.
  Inputs: F6 with `.max(2)` and the upstream finishing between the two inner ends.
- Requests and `cancel()` after the subscriber was finished or failed, for both operators; the
  implementation passes neither on. Inputs: F21 and S17 with `request(.max(1))` and `cancel()`
  while an inner subscription is still held.
