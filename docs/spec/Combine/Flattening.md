<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Flattening

Spec memo for the operators of `Publisher` that republish the elements of publishers made from, or
sent by, another publisher (the four `flatMap(maxPublishers:_:)` and the four `switchToLatest()`)
and the two publishers they return (`Publishers.FlatMap`, `Publishers.SwitchToLatest`)
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item states the inputs that make
the open answers differ and the value that tells them apart.

The oracle ran the public probes of this area on 2026-11-28 (cycle 29), and every public probe
has a golden. The answers the implementation uses are under "Answers of the oracle run", each
with the public probe whose golden shows it (R63 of `.claude/agents/nashi-implementer.md`); the
items below keep the questions as they were asked. The area ran once before (cycle 28) and was sent
back and reverted; what that run reported is under "Reported by the run of cycle 28", and the run of
cycle 29 bore it out.

## Sources

Fetched 2026-11-28 (and read again the same day for this second run of the area: every
declaration, constraint, availability, and statement below was compared with the pages again and
none had changed), one page at a time, more than one second apart. The developer.apple.com pages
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
- The events are sent one at a time, each by a call of the probe, and the record is taken between
  them. A probe that needs the state after several events sends them and records after each, so
  that a process that ends shows by the last record which call ended it.
- R65 applies to two cases that look harmless: a closure of flatMap that returns the same
  subject for two elements, and a subject sent twice to switchToLatest without the first
  subscription having ended, make two subscribers of one subject, and the simulator serves them in
  an order that varies between runs. An item that needs one publisher object in two places uses a
  logging publisher that sends to its subscribers one at a time on the probe's command, never a
  subject, or records only what does not depend on the order (the number of elements, the set of
  them sorted).

The pages do not say that the process survives the following, and R64 of
`.claude/agents/nashi-probe-author.md` applies to any of them that ends the oracle host's process:
`maxPublishers` of `.none` (F8); `request(.none)` through the subscription the subscriber received
(F27, S23); an inner publisher that sends an element the subscriber has no demand for (F13, S10); a
publisher that sends an element or an end before it handed over a subscription, hands over a second
subscription, or sends after it ended (F28, F29, S24, S25); a call back into the operator from
inside the subscriber or the closure (F31, S27). Each of these items names the nearest inputs that
the pages do cover, which bound it.

### Reported by the run of cycle 28

Source: the oracle runs of 2026-11-28 for this area, as `PROGRESS.md` (cycle 28) and the memo of
that run in the history of this file record them. Their goldens were removed with the revert, so
nothing here is an answer; the reports only fix how the items are to be asked, so that the same
probes are not lost a second time.

Orders that differed between runs of one probe
- The order in which flatMap cancels two or more inner publishers that are active at once, by one
  `cancel()` of the subscriber and by one failure of the upstream, did not agree between three
  runs of the same probe. Whatever one event does to several inner publishers of flatMap (cancels
  them, asks them for more) is therefore recorded as R65 of `.claude/agents/nashi-probe-author.md`
  asks for several subscribers: each inner publisher has a log of its own, recorded under its own
  key, the upstream and the subscriber have theirs, and no value recorded depends on which inner
  publisher was served first. This holds for F14 (what each is asked for), F22 with three inner
  publishers, F23, F24, F26, and F31 wherever two or more are active.
- What a single log may still show: the same event with exactly one inner publisher active. The
  order of that one inner publisher's cancellation, the upstream's cancellation, and the
  subscriber's `receive(completion:)` is asked with one inner publisher in one log, and with two
  or more only as facts per publisher that do not depend on the order between them (for each
  inner publisher: cancelled or not, how often, and whether its log had the line before the
  subscriber's log had the completion, taken from a counter of the subscriber's lines that the
  inner publisher's log notes beside each of its own lines).
- switchToLatest has at most one inner subscription that is not cancelled, and no order of this
  kind was reported for it.

Calls after which the process was reported to end
- `request(.none)` through the subscription the subscriber received, of flatMap (F27) and of
  switchToLatest (S23).
- switchToLatest: the inner publisher the upstream sent last sends an element while the
  subscriber's outstanding demand (everything it requested and returned from `receive(_:)`, less
  the elements delivered) is zero (S10). flatMap was reported to survive the same (F13).
- switchToLatest: the inner publisher the upstream sent last sends `.finished` before it handed
  over a subscription (S25). flatMap was reported to survive the same (F29).

What follows for the items, whether or not the reports hold again:
- Each of these calls is the last step of whatever observes it, is made once, and is the only
  such call there. S23 before any inner publisher arrived and S23 with an inner publisher active
  are observed apart, since the earlier run could not tell which of the two ended the process.
- Every other item of switchToLatest keeps each element of the latest inner publisher within the
  subscriber's outstanding demand, and lets no inner publisher end before it handed over its
  subscription. The inputs of S9, S11, S14, S27, and S28 below are stated that way. An item of
  flatMap that sends without demand (F13 to F16, F19, F24) says so itself.
- For a call that ends the process again, R64 of `.claude/agents/nashi-probe-author.md` asks for the
  record under "Ended the process" and for the bounding observations; the items name them ("Bounded
  by").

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
  active, the second finishes first. And with `.max(2)`: the upstream sends 1, 2 and finishes,
  `in1` finishes (record: whether the finished upstream is asked for anything), `in2` finishes.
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
  demand: delivered anyway, dropped, or held (the pages do not say the process survives it; see
  the reports above). Bounded by: the same element sent after `request(.max(1))`. Inputs: the subscriber requests nothing; `in1`
  sends 11; record; the subscriber requests `.max(1)`; record. If it is held: whether a second
  element of the same inner publisher (12, sent before the request) is held too, replaces the
  first, or is dropped (the record after `request(.max(1))` twice, or after `request(.max(2))`
  shows which elements arrive and in which order).
- F14. Held elements of two inner publishers: the order in which they are delivered when demand
  arrives (the order of arrival, or the order in which the inner publishers were subscribed to).
  Inputs: no demand; `in2` sends 21, then `in1` sends 11; `request(.max(1))`, record;
  `request(.max(1))`, record. And what each inner publisher is asked for after its held element
  was delivered (each in its own log; the order of the elements is read from the subscriber's
  log, which one request at a time makes independent of the order between the publishers).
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
- F40. The upstream finishes while an inner publisher has been subscribed to and has not handed
  over a subscription yet: whether the subscriber is finished at once (that inner publisher not
  counted), or only when it has finished. Inputs: unlimited demand; the upstream sends 1 (`in1`
  hands over nothing) and finishes, record; `in1` hands over its subscription, record (asked for
  anything, or cancelled); `in1` sends 11, record; `in1` finishes, record. The same with a second
  inner publisher `in2` that did hand over its subscription and finishes after the upstream.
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
  sends a further element or a further end, and the subscriber requests again or calls
  `cancel()`. Whether anything reaches the subscriber or a subscription (the upstream's, or one
  of an inner publisher that the probe still holds), and what the sender is handed back. Inputs:
  F17 to its end, then, each from that state: the upstream sends 3; `in1` sends 12;
  `request(.max(1))`; `cancel()`. The same after a failure (F22 to its end).

Failure
- F22. An inner publisher fails while another is active and the upstream has not ended: whether
  the failure reaches the subscriber at once, whether the upstream and the other inner publisher
  are cancelled and in which order relative to each other and to the subscriber's
  `receive(completion:)`, and whether the failing inner publisher's own subscription is
  cancelled. Then: an element of the surviving inner publisher and of the upstream (delivered or
  not, the closure called or not, what is handed back). With two inner publishers (one fails, one
  other) the order is asked in one log; with three (one fails, two others) per publisher, as the
  reports above require. Also an inner publisher that fails while it is the only one.
- F23. The upstream fails while inner publishers are active: whether the subscriber fails at once
  or after the inner publishers end, and whether the inner publishers are cancelled. With one
  inner publisher active: the order of its cancellation and the subscriber's failure, in one
  log. With two active: per publisher, as the reports above require. Then an element of an inner
  publisher that was active (delivered or not, what it is handed back). Also an upstream that
  fails with no inner publisher active, and one that fails before it sent an element.
- F24. A failure while an element is held for want of demand (of an inner publisher, and of the
  upstream): whether the failure is passed on at once and the element dropped. Inputs: as F19
  with a failure in place of the last completion, and a request afterwards.
- F25. A second failure: after an inner publisher failed, another inner publisher or the upstream
  fails with the other error case. Whether the subscriber receives only the first.

Cancellation
- F26. `cancel()` through the subscription the subscriber received. With one inner publisher
  active, in one log: whether the upstream and the inner publisher are cancelled and in which
  order; a second `cancel()` (whether anything is cancelled twice); a `request(_:)` after it;
  then, each from the state after the first `cancel()`: the upstream sends an element (the
  closure called or not, what is handed back), the inner publisher sends an element (delivered
  or not, what is handed back), the inner publisher finishes, the upstream finishes (whether the
  subscriber receives a completion). With two inner publishers active: the same, per publisher,
  as the reports above require. With an element held for want of demand: whether a request after
  the `cancel()` delivers it. Also `cancel()` before the upstream sent anything, and `cancel()`
  before the upstream handed over its subscription, followed by the handing over (whether that
  subscription is cancelled).
- F41. `cancel()` while an inner publisher has been subscribed to and has not handed over a
  subscription: whether the subscription it hands over afterwards is cancelled, requested, or
  left alone, and whether an element it sends then is delivered.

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
  which the subscriber sees the elements. The `cancel()` from inside `receive(_:)` is asked with
  one inner publisher active in one log, and with two per publisher (see the reports above).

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
  `in2`; record of what `in2`'s subscription is asked for; `in2` sends 21, 22 (the two elements
  the demand still covers); record of what arrives and of what `in2` is handed back for each.
- S10. The latest inner publisher sends an element when the subscriber's outstanding demand is
  zero: delivered, dropped, or held; what it is handed back (the pages do not say the process
  survives it; see the reports above). Two cases, observed apart, each with the element beyond
  the demand as the last event unless the process survives it, in which case a
  `request(.max(1))` and a record follow: (a) no demand at all; the upstream sends `in1`; `in1`
  sends 11. (b) `request(.max(1))`; `in1` sends 11, record; `in1` sends 12. Whether the bound is
  the subscriber's demand or what the inner publisher was asked for is told apart by S25 (a),
  where an element arrives that the inner publisher was not asked for and the subscriber's
  demand covers. Bounded by: `request(.max(1))`, then `in1` sends 11 and nothing more; and
  `request(.max(2))`, `in1` sends 11, 12 and nothing more, with the record of what `in1` is
  handed back for each.
- S11. The demand the subscriber returns from `receive(_:)`: whether it is handed back to the
  inner publisher, added to the outstanding demand, and carried over a switch. Inputs:
  `request(.max(1))`, a subscriber that returns `.max(1)` for its first element; `in1` sends 11
  (record of what `in1` is handed back); the upstream sends `in2` (record of what `in2` is asked
  for); `in2` sends 21 (within the demand if the returned demand was added; this is the last
  event, since it is beyond the demand if it was not).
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
  publisher (read from what the next one is asked for), and whether the next inner publisher the
  upstream sends is subscribed to and its elements, sent within the demand requested, delivered. Then the upstream finishes with no inner publisher active: whether the
  subscriber is finished inside the upstream's completion.
- S15. An upstream that finishes without ever having sent an inner publisher (also `Empty` as
  the upstream, with a sink), and one whose completion reaches a subscriber that never requested
  anything.
- S16. A completion of an inner publisher that was replaced: `in1` finishes after the upstream
  sent `in2`. Whether it is ignored (the subscriber stays unfinished after the upstream has
  finished too, until `in2` finishes).
- S17. What follows an end: after the subscriber was finished (under unlimited demand, so that
  no element is beyond it), the upstream sends a further inner publisher (subscribed to or not),
  the last inner publisher sends a further element, and the subscriber requests again or calls
  `cancel()` (whether either reaches the upstream's subscription or the last inner publisher's).
  Each from the state after the end. The same after a failure (S18 to its end).
- S35. The upstream finishes while the latest inner publisher has been subscribed to and has not
  handed over a subscription: whether the subscriber is finished at once or only when that inner
  publisher finishes. Inputs: unlimited demand; the upstream sends `in1` (which hands over
  nothing) and finishes, record; `in1` hands over its subscription, record; `in1` sends 11,
  record; `in1` finishes, record.

Failure
- S18. The active inner publisher fails: whether the failure reaches the subscriber at once,
  whether the upstream is cancelled, in which order relative to the subscriber's
  `receive(completion:)`, and whether the inner publisher's own subscription is cancelled. Then
  the upstream sends a further inner publisher (subscribed to or not).
- S19. The upstream fails while an inner publisher is active: whether the subscriber fails at
  once or when the inner publisher ends, whether the inner publisher is cancelled, in which order
  relative to the subscriber's failure, and whether an element it sends afterwards (unlimited
  demand) is delivered. Also an upstream that fails with no inner publisher active.
- S20. A failure of an inner publisher that was replaced: `in1` fails after the upstream sent
  `in2`. Whether the subscriber receives it. And a second failure with the other error case
  after the first reached the subscriber.
- S21. A failure when the subscriber has requested nothing: whether it is delivered.

Cancellation
- S22. `cancel()` through the subscription the subscriber received, with an inner publisher
  active: whether the upstream and the inner publisher are cancelled and in which order; a
  second `cancel()`; a `request(.max(1))` after it (passed on or not); an inner publisher the
  upstream sends afterwards (subscribed to or not, cancelled or not) and an element of the old
  one, sent under unlimited demand (delivered or not). Also `cancel()` before
  any inner publisher arrived, and before the upstream handed over its subscription, followed by
  the handing over.

Calls the pages set no rule for
- S23. `request(.none)` through the subscription the subscriber received: (a) before any inner
  publisher arrived, (b) while an inner publisher is active. The two are observed apart, the
  call being the last event of each (see the reports above). Bounded by: `request(.max(1))` in
  the same two places (S7).
- S24. An upstream that sends an inner publisher, a completion, or a failure before it handed
  over a subscription; one that hands over a second subscription; one that sends after it
  finished (S17).
- S25. The latest inner publisher, before it handed over a subscription: (a) sends an element
  under unlimited demand, and under `request(.max(2))` (delivered or not; what it is asked for
  when it hands over its subscription afterwards); (b) sends `.finished`, the upstream not
  finished, as the last event (see the reports above); (c) sends a failure, as the last event.
  And one that hands over a second subscription (which of the two is cancelled, which is asked
  for the demand). Bounded by, for (b) and (c): S35, S12, and the same end sent after the
  subscription was handed over (S14, S18).
- S27. A call back into the operator. Inputs: a subscriber whose `receive(_:)` makes the upstream
  send the next inner publisher, calls `request(.max(1))`, or calls `cancel()` before it returns;
  an inner publisher that sends an element from inside the `request(_:)` it receives. The record
  shows whether the nested event is handled inside the outer call or after it, and whether the
  element that was being delivered when the switch happened is followed by further elements of
  the old inner publisher. Demand: unlimited, or finite with every element sent counted against
  what was requested before it is sent (a request of `.max(1)` made inside `receive(_:)` covers
  exactly one further element; an inner publisher that sends from inside `request(.max(1))`
  sends one element for it and no more).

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
  when the completion arrives. These publishers send only what they are asked for, so the inputs
  stay within the demand whatever the inner publisher is asked for.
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

## Answers of the oracle run

What the goldens of the public probes of 2026-11-28 show, per item, as the implementation uses
it. "Handed back" is what `receive(_:)` returns to the sender.

The documented statement that `maxPublishers` is the greatest number of inner subscriptions at
one time holds only for an upstream that sends no more than it was asked for: an element beyond
the request is still turned into an inner publisher and subscribed to at once
(`flat_map_upstream_beyond_max`).

flatMap
- F1: `upstream` is the receiver, `maxPublishers` the argument, `transform` the closure; making
  the publisher calls nothing (`flat_map_properties_operator`, `flat_map_properties_init`,
  `flat_map_made_not_subscribed`).
- F2: the subscriber receives its subscription first, before the upstream is subscribed to, and
  receives it even when the upstream has not handed one over (`flat_map_first_calls`,
  `flat_map_late_upstream_subscription`).
- F3, F4: the upstream is asked for `maxPublishers` once, when it hands over its subscription;
  requests of the subscriber never reach it (`flat_map_upstream_demand_default`,
  `flat_map_upstream_demand_max1`, `flat_map_upstream_demand_max3`).
- F5: the upstream is handed back `.max(0)` whatever the demand (`flat_map_upstream_got_back`,
  `flat_map_upstream_got_back_max2`).
- F6: under a finite limit each inner completion asks the upstream for `.max(1)`, inside the
  inner publisher's completion and before the subscriber's completion would be sent; nothing is
  asked once the upstream has finished (`flat_map_inner_finish_max1`, `flat_map_inner_finish_max2`,
  `flat_map_inner_finish_after_upstream_end_max2`).
- F7: an element beyond the request is turned into an inner publisher at once and handed back
  `.max(0)`; the later inner completion asks for `.max(1)` (`flat_map_upstream_beyond_max`).
- F8: with `.none` the upstream is asked for `.max(0)`, and an element it sends anyway is
  turned into an inner publisher as with any other limit (`flat_map_max_none`).
- F9: the closure runs once per element inside the upstream's `receive(_:)`, and the inner
  publisher is subscribed to before it returns (`flat_map_transform_inside_receive`).
- F10: an inner publisher is asked, from inside its handing over, for `.unlimited` when the
  subscriber's demand is unlimited and for `.max(1)` otherwise, even with no demand
  (`flat_map_inner_demand_unlimited`, `flat_map_inner_demand_max3`, `flat_map_inner_demand_none`).
- F11: under unlimited demand an inner publisher is handed back `.max(0)`; under finite demand
  `.max(1)` for an element delivered and `.max(0)` for one held; a request of the subscriber that
  delivers a held element asks its inner publisher for `.max(1)` (`flat_map_inner_got_back`).
- F12: each element is delivered inside the inner publisher's `receive(_:)`, in the order of
  arrival (`flat_map_interleaved`).
- F13: an element without demand is held, not dropped; further ones queue behind it and arrive
  one per unit of demand (`flat_map_value_without_demand`, `flat_map_two_held_values`).
- F14: held elements are delivered in the order of arrival, not of subscribing
  (`flat_map_held_order`).
- F42 (asked by the fuzzer, not by a probe: the regression case
  `conformance/regressions/Combine/s234.json` and batches of `fuzz/Combine/Interpreter.swift` run through the oracle on 2026-11-29; each inner
  publisher is the sequence of `values` plus the element, the subscriber requests nothing at
  first and returns `.max(0)`): a request that delivers held elements serves them in the order
  of arrival, and an element that an inner publisher sends in answer to that request waits behind
  those still held. Under finite demand each inner publisher is asked for its next element as
  soon as its held one was delivered, so the publishers take turns: with `values` 1, 2, 3 and the
  elements 10 and 20, `request(.max(6))` gives 11, 21, 12, 22, 13, 23, and `request(.max(1))`
  followed by `request(.max(4))` gives 11 and then 21, 12, 22, 13. Under `request(.unlimited)`
  every held element is delivered first and each of their publishers then delivers all it has
  left: 11, 21, and then 12, 13 and 22, 23. Which publisher goes first after the held elements
  differed between runs of the simulator, with two publishers as with three (the same batch gave
  11, 21, 12, 13, 22, 23 in one job and 11, 21, 22, 23, 12, 13 in another, and cases of three
  publishers were reported unstable), as "Reported by the run of cycle 28" says of every event
  that reaches several inner publishers; the implementation takes them in the order they were
  made, which is the order `s234` records. One inner publisher of three elements held at its
  first delivers all three on `request(.unlimited)`.
- F15: elements beyond finite demand are held and delivered by the next request
  (`flat_map_finite_demand`).
- F16: the demand the subscriber returns is added to its outstanding demand
  (`flat_map_returned_demand_max1`, `flat_map_returned_demand_unlimited`).
- F17, F40: the subscriber is finished when the upstream has finished and every inner publisher
  that was subscribed to has ended, one that has not handed over its subscription included
  (`flat_map_upstream_finishes_first`, `flat_map_upstream_end_pending_inner`).
- F18: when no inner publisher is left, the subscriber is finished inside the upstream's
  completion (`flat_map_upstream_finishes_last`, `flat_map_upstream_finishes_without_elements`,
  `flat_map_empty_upstream_sink`).
- F19: the completion waits until held elements are delivered (`flat_map_finish_while_holding`).
- F20: the completion reaches a subscriber that requested nothing
  (`flat_map_finish_without_demand`).
- F21: after the completion an element of the upstream calls no closure and is handed back
  `.max(0)`; an element of an inner publisher is still delivered; further ends, requests, and
  `cancel()` reach nothing (`flat_map_after_completion`, `flat_map_after_failure`).
- F22: an inner failure cancels the other inner publishers that handed over a subscription, then
  reaches the subscriber; neither the upstream nor the failing inner publisher is cancelled;
  later elements of the upstream call no closure, elements of the surviving inner publisher are
  still delivered (`flat_map_inner_failure_cancels`, `flat_map_inner_failure_two_others`,
  `flat_map_inner_failure_only`).
- F23: an upstream failure cancels the inner publishers, then reaches the subscriber at once;
  an element of a cancelled inner publisher is still delivered (`flat_map_upstream_failure`,
  `flat_map_upstream_failure_two_active`, `flat_map_upstream_failure_no_inner`).
- F24: a failure is passed on at once and held elements are dropped
  (`flat_map_inner_failure_while_holding`, `flat_map_upstream_failure_while_holding`).
- F25: only the first failure reaches the subscriber (`flat_map_second_failure`).
- F26: `cancel()` cancels the inner publishers that handed over a subscription and then the
  upstream, once; later requests and ends reach nothing, a held element is not delivered, but an
  element of an inner publisher is still delivered; an upstream subscription handed over after
  `cancel()` is cancelled (`flat_map_cancel`, `flat_map_cancel_two_active`,
  `flat_map_cancel_while_holding`, `flat_map_cancel_before_elements`,
  `flat_map_cancel_before_upstream_subscription`).
- F41: an inner publisher that hands over its subscription after `cancel()` is asked for
  elements as if nothing had been cancelled, and its element is delivered
  (`flat_map_cancel_pending_inner`).
- F27: `request(.none)` ends the process (see "Ended the process").
- F28: elements and ends of the upstream before its subscription are handled as after it, and a
  subscription handed over after the upstream's end is cancelled; a second upstream subscription
  is cancelled and the first kept (`flat_map_upstream_*` probes named under F28).
- F29: an element of an inner publisher before its subscription is delivered; an end before it
  counts as that inner publisher's end (and asks the upstream for one more under a finite limit),
  and a subscription it hands over afterwards makes it count again until it ends; a second inner
  subscription is asked for elements as the first was (`flat_map_inner_value_before_subscription`,
  `flat_map_inner_finish_before_subscription`, `flat_map_inner_never_subscribes_max1`,
  `flat_map_inner_second_subscription`); elements beyond what an inner publisher was asked for are
  held like any element without demand (`flat_map_inner_beyond_demand`).
- F31: a nested event is handled inside the outer call (`flat_map_reentrant_*`).
- F30: the other overloads give the events of [fm] through `SetFailureType`
  (`flat_map_events_reference` and the probes named under F30).
- F32 to F35: as the answers above, with standard publishers and a second subscriber that
  subscribes to the upstream again (the probes named under those items).
- F36 to F38: the subscription the subscriber receives is the subscriber of the upstream (the
  same `combineIdentifier`; it is a `Subscription` and a `Cancellable`); its description and
  playground description are `FlatMap` and its mirror has no children and no display style. An
  inner publisher receives another object, neither `Subscription` nor `Cancellable`, one per inner
  publisher, with the same texts and one mirror child `parentSubscription`
  (`flat_map_subscription_describable`, `flat_map_subscription_identity`,
  `flat_map_upstream_subscriber`, `flat_map_inner_subscriber`).
- F39: the subscriber and what the closure captures stay alive after a completion, a failure, and
  a `cancel()` while the publishers hold their subscribers (`flat_map_release_*`).

switchToLatest
- S1: `upstream` is the receiver; making the publisher subscribes to nothing
  (`switch_to_latest_upstream_property`, `switch_to_latest_upstream_init`,
  `switch_to_latest_made_not_subscribed`).
- S2: as F2 (`switch_to_latest_first_calls`, `switch_to_latest_late_upstream_subscription`).
- S3, S4: the upstream is asked for `.unlimited` when it hands over its subscription and is
  handed back `.max(0)`; requests of the subscriber never reach it
  (`switch_to_latest_upstream_demand`, `switch_to_latest_upstream_got_back`).
- S5: an inner publisher is subscribed to inside the upstream's `receive(_:)`, with or without
  demand (`switch_to_latest_subscribe_inside_receive`).
- S6, S7: the latest inner publisher is asked, when it hands over its subscription, for the
  subscriber's outstanding demand (nothing when that is zero), and later requests reach it
  unchanged (`switch_to_latest_inner_demand_*`, `switch_to_latest_request_before_inner`).
- S8: the previous inner publisher is cancelled before the next is subscribed to; an element it
  sends afterwards is not delivered and is handed back `.max(0)` (`switch_to_latest_switch`).
- S9: the next inner publisher is asked for what is left of the demand
  (`switch_to_latest_demand_after_switch`).
- S10: an element of the current inner subscription beyond the demand ends the process (see
  "Ended the process").
- S11: the demand the subscriber returns is handed back to the inner publisher and added to the
  outstanding demand, which the next inner publisher is asked for
  (`switch_to_latest_returned_demand`).
- S12: a replaced inner publisher that hands over its subscription late is cancelled, and its
  element is not delivered (`switch_to_latest_late_inner_subscription`).
- S13, S35: the subscriber is finished when both the upstream and the latest inner publisher have
  finished, one that had not yet handed over included; elements in between are delivered
  (`switch_to_latest_upstream_finishes_first`, `switch_to_latest_pending_inner_upstream_end`).
- S14: an inner completion leaves the subscriber unfinished, the demand is kept for the next
  inner publisher, and an upstream completion with no inner publisher active finishes the
  subscriber inside it (`switch_to_latest_inner_finishes_first`).
- S15: an upstream that finishes without inner publishers finishes the subscriber, demand or not
  (`switch_to_latest_empty_upstream`, `switch_to_latest_finish_without_demand`,
  `switch_to_latest_Empty_sink`).
- S16, S20: an end of a replaced inner publisher is ignored, and so is a second failure
  (`switch_to_latest_replaced_finishes`, `switch_to_latest_replaced_failure`,
  `switch_to_latest_second_failure`).
- S17: after the completion a further inner publisher is not subscribed to; an element of the
  last inner publisher after its own `.finished` is still delivered, after its own failure it is
  not; requests and `cancel()` reach nothing (`switch_to_latest_after_completion`,
  `switch_to_latest_after_failure`).
- S18: an inner failure cancels the upstream, then reaches the subscriber; the inner
  subscription is not cancelled (`switch_to_latest_inner_failure`).
- S19: an upstream failure cancels the inner publisher, then reaches the subscriber at once; an
  element the inner publisher sends afterwards is still delivered
  (`switch_to_latest_upstream_failure`, `switch_to_latest_upstream_failure_no_inner`).
- S21: a failure reaches a subscriber that requested nothing
  (`switch_to_latest_failure_without_demand`).
- S22: `cancel()` cancels the inner publisher and then the upstream, once; later requests and
  inner publishers reach nothing, an element of the old one is not delivered; an upstream
  subscription handed over after `cancel()` is cancelled (`switch_to_latest_cancel`,
  `switch_to_latest_cancel_before_inner`, `switch_to_latest_cancel_before_upstream_subscription`).
- S23: `request(.none)` ends the process (see "Ended the process").
- S24: an inner publisher the upstream sends before its subscription is handled as after it; a
  second upstream subscription is cancelled (`switch_to_latest_upstream_*` probes named under S24).
- S25: an element of the latest inner publisher before its subscription is delivered within the
  subscriber's demand, which the later subscription is then asked for less that element; a second
  inner subscription is cancelled; an end before the subscription ends the process (see "Ended
  the process") (`switch_to_latest_inner_value_before_subscription`,
  `switch_to_latest_inner_value_before_subscription_finite`,
  `switch_to_latest_inner_second_subscription`).
- S27: a nested event is handled inside the outer call; after a switch from inside `receive(_:)`
  further elements of the old inner publisher are not delivered (`switch_to_latest_reentrant_*`).
- S26, S28 to S30: the other overloads give the events of [stl] through `SetFailureType` and
  `Map`; standard publishers and a second subscriber behave as the answers above; one inner
  publisher sent twice is cancelled and subscribed to again (the probes named under those items).
- S31 to S33: as F36 to F38, with the text `SwitchToLatest`, and each inner publisher after a
  switch receives a new object (`switch_to_latest_subscription_describable`,
  `switch_to_latest_subscription_identity`, `switch_to_latest_upstream_subscriber`,
  `switch_to_latest_inner_subscriber`).
- S34: as F39; the operator does not keep an inner publisher alive, before or after the switch
  (`switch_to_latest_release_*`).

## Probes per item

Written by the probe author from the items above (PROMPT.md §4.4); no statement of a
behavior above was changed. Probe names are relative to `conformance/probes/Combine/Flattening/`.
Each Unspecified item names the public probes whose goldens are to settle it (R59 of
`.claude/agents/nashi-probe-author.md`); "and a holdout probe" marks an item one of whose named
public probes has a sibling in the holdout, as the holdout files name it. Holdout probes are counted
but never named here (PROMPT.md §7.4).

- F1: `flat_map_properties_operator`, `flat_map_properties_init`, `flat_map_made_not_subscribed`.
- F2: `flat_map_first_calls`, `flat_map_late_upstream_subscription`.
- F3: `flat_map_upstream_demand_default`.
- F4: `FlatMap_init_boundary`, `flat_map_upstream_demand_max1`, `flat_map_upstream_demand_max3`, and
  a holdout probe.
- F5: `flat_map_upstream_got_back`, `flat_map_upstream_got_back_max2`.
- F6: `FlatMap_init_boundary`, `flat_map_inner_finish_max1`, `flat_map_inner_finish_max2`,
  `flat_map_inner_finish_after_upstream_end`, `flat_map_inner_finish_after_upstream_end_max2`, and a
  holdout probe.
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
- F40: `flat_map_upstream_end_pending_inner`, and a holdout probe.
- F18: `flat_map_upstream_finishes_last`, `flat_map_upstream_finishes_without_elements`,
  `flat_map_empty_upstream_sink`, and a holdout probe.
- F19: `flat_map_finish_while_holding`, and a holdout probe.
- F20: `flat_map_finish_without_demand`.
- F21: `flat_map_after_completion`, `flat_map_after_failure`, and a holdout probe.
- F22: `flat_map_inner_failure_cancels`, `flat_map_inner_failure_two_others`,
  `flat_map_inner_failure_only`, and a holdout probe.
- F23: `flat_map_upstream_failure`, `flat_map_upstream_failure_two_active`,
  `flat_map_upstream_failure_no_inner`, and a holdout probe.
- F24: `flat_map_inner_failure_while_holding`, `flat_map_upstream_failure_while_holding`, and a
  holdout probe.
- F25: `flat_map_second_failure`, and a holdout probe.
- F26: `flat_map_cancel`, `flat_map_cancel_two_active`, `flat_map_cancel_while_holding`,
  `flat_map_cancel_before_elements`, `flat_map_cancel_before_upstream_subscription`, and a holdout
  probe.
- F41: `flat_map_cancel_pending_inner`.
- F27: ended the process (see "Ended the process"); bounded by `flat_map_first_calls` and
  `flat_map_value_without_demand`.
- F28: `flat_map_upstream_value_before_subscription`,
  `flat_map_upstream_finish_before_subscription`, `flat_map_upstream_failure_before_subscription`,
  `flat_map_upstream_second_subscription`, `flat_map_upstream_send_after_finish`.
- F29: `flat_map_inner_value_before_subscription`, `flat_map_inner_finish_before_subscription`,
  `flat_map_inner_second_subscription`, `flat_map_inner_beyond_demand`,
  `flat_map_inner_never_subscribes_max1`, and a holdout probe.
- F31: `flat_map_reentrant_upstream_send`, `flat_map_reentrant_inner_send`,
  `flat_map_reentrant_request`, `flat_map_reentrant_cancel`, `flat_map_reentrant_cancel_two_active`,
  `flat_map_reentrant_transform`, and a holdout probe.
- F30: `flat_map_events_reference`, `flat_map_inner_never_events`, `flat_map_up_never_events`,
  `flat_map_both_never_events`, `flat_map_inner_never_upstream_failure`,
  `flat_map_up_never_inner_failure`, `flat_map_inner_never_transform`, `flat_map_up_never_upstream`,
  and a holdout probe.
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
- S10: ended the process (see "Ended the process"); bounded by
  `switch_to_latest_value_after_request`, `switch_to_latest_demand_used_up`,
  `switch_to_latest_demand_max2`, `switch_to_latest_replaced_value_without_demand`.
- S11: `switch_to_latest_returned_demand`, and a holdout probe.
- S12: `switch_to_latest_late_inner_subscription`, and a holdout probe.
- S13: `switch_to_latest_upstream_finishes_first`, and a holdout probe.
- S14: `switch_to_latest_inner_finishes_first`, and a holdout probe.
- S15: `switch_to_latest_empty_upstream`, `switch_to_latest_finish_without_demand`,
  `switch_to_latest_Empty_sink`.
- S16: `switch_to_latest_replaced_finishes`.
- S17: `switch_to_latest_after_completion`, `switch_to_latest_after_failure`, and a holdout probe.
- S35: `switch_to_latest_pending_inner_upstream_end`.
- S18: `switch_to_latest_inner_failure`, and a holdout probe.
- S19: `switch_to_latest_upstream_failure`, `switch_to_latest_upstream_failure_no_inner`, and a
  holdout probe.
- S20: `switch_to_latest_replaced_failure`, `switch_to_latest_second_failure`, and a holdout probe.
- S21: `switch_to_latest_failure_without_demand`.
- S22: `switch_to_latest_cancel`, `switch_to_latest_cancel_before_inner`,
  `switch_to_latest_cancel_before_upstream_subscription`, and a holdout probe.
- S23: ended the process (see "Ended the process"); bounded by `switch_to_latest_first_calls`
  and `switch_to_latest_request_before_inner`.
- S24: `switch_to_latest_upstream_value_before_subscription`,
  `switch_to_latest_upstream_finish_before_subscription`,
  `switch_to_latest_upstream_failure_before_subscription`,
  `switch_to_latest_upstream_second_subscription`, `switch_to_latest_upstream_send_after_finish`,
  and a holdout probe.
- S25: `switch_to_latest_inner_value_before_subscription`,
  `switch_to_latest_inner_value_before_subscription_finite`,
  `switch_to_latest_inner_second_subscription`; (b) and (c) ended the process (see "Ended the
  process"), bounded by `switch_to_latest_replaced_finish_before_subscription`,
  `switch_to_latest_replaced_failure_before_subscription`, and the probes named there.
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
  `switch_to_latest_just_just_demand`, `switch_to_latest_subject_upstream_sequences`,
  `switch_to_latest_subject_upstream_sequences_demand`.
- S29: `switch_to_latest_current_value_inner`,
  `switch_to_latest_subject_upstream_finish_active_inner`, `switch_to_latest_same_inner_twice`.
- S30: `switch_to_latest_second_subscriber`.
- S31: `switch_to_latest_subscription_describable`, `switch_to_latest_subscription_identity`.
- S32: `switch_to_latest_upstream_subscriber`.
- S33: `switch_to_latest_inner_subscriber`.
- S34: `switch_to_latest_release_after_finish`, `switch_to_latest_release_after_failure`,
  `switch_to_latest_release_after_cancel`, `switch_to_latest_release_replaced_inner`.

The calls the memo names under R64 of `.claude/agents/nashi-probe-author.md` that ended the process
in the oracle run (F27, S23 (a) and (b), S10 (a) and (b), S25 (b) and (c)) have no probe of their
own any more; they are recorded under "Ended the process". The public probes that bound them and the
other R64 items with the nearest inputs the pages cover: F8 by
`prop_FlatMap_maxPublishers_boundary`, `flat_map_upstream_demand_max1`, and
`flat_map_upstream_beyond_max`; F13 by `flat_map_returned_demand_max1` (`.max(1)` requested, then
one element); F27 by `flat_map_value_without_demand` and `flat_map_first_calls` (no request, then
`request(.max(1))`); S23 by `switch_to_latest_first_calls` and
`switch_to_latest_request_before_inner` (`request(_:)` of one or two before any inner publisher and
while one is active); S10 by `switch_to_latest_value_after_request` (`request(.max(1))`, then one
element) and `switch_to_latest_demand_max2` (`request(.max(2))`, then two elements), with
`switch_to_latest_demand_used_up` and `switch_to_latest_replaced_value_without_demand`; S25 (b)
and (c) by `switch_to_latest_replaced_finish_before_subscription`,
`switch_to_latest_replaced_failure_before_subscription`, `switch_to_latest_pending_inner_upstream_end`
(S35), `switch_to_latest_late_inner_subscription` (S12), `switch_to_latest_inner_finishes_first`
(S14), and `switch_to_latest_inner_failure` (S18); F28, F29, S24, and S25 by the probes of the same
calls made in the order the protocol asks (F2, F10, F21, S2, S6, S17); F31 and S27 by the same
scripts without the nested call (F12, F13, S8, S10).

As the reports of cycle 28 require, every probe of flatMap in which one event can reach two or more
inner publishers (F14, F15, F21 after the end, F22 with three, F23 with two, F26 with two, F31 with
two) gives each publisher a log of its own, recorded under its own key (`up`, `in1`, `in2`, ...),
and the subscriber's log under `subscriber`; each line of a publisher's log ends with `@n`, the
number of lines the subscriber's log had at that moment, so that whether a cancellation or a request
came before or after the subscriber's completion shows without an order between the publishers:
`flat_map_held_order`, `flat_map_finite_demand`, `flat_map_after_completion`,
`flat_map_inner_failure_two_others`, `flat_map_upstream_failure_two_active`,
`flat_map_cancel_two_active`, `flat_map_reentrant_cancel_two_active`. The same events with exactly
one inner publisher active are asked in one log: `flat_map_cancel`, `flat_map_upstream_failure`,
`flat_map_reentrant_cancel`, `flat_map_inner_never_upstream_failure`, `flat_map_inner_failure_only`;
and with two inner publishers of which one fails, as F22 allows, `flat_map_inner_failure_cancels`,
`flat_map_after_failure`, `flat_map_second_failure`.

## Probes of the documented statements and of each symbol

- The statements under "What the pages state and a probe can record directly": `flat_map_values`,
  `flat_map_inner_failure`, `flat_map_inner_finish_not_end`, `prop_FlatMap_maxPublishers`,
  `prop_FlatMap_transform`, `switch_to_latest_values`, `switch_to_latest_switch_cancels`,
  `switch_to_latest_finished_before_next` with the probes of the properties below.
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
  `FlatMap_init_values`, `FlatMap_init_boundary`, `FlatMap_init_same_as_operator`.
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
  `SwitchToLatest_receive_subscriber`, `SwitchToLatest_init_values`, `SwitchToLatest_init_boundary`,
  `SwitchToLatest_init_same_as_operator`.
- `Publishers.SwitchToLatest.receive(subscriber:)`: `SwitchToLatest_receive_subscriber`,
  `SwitchToLatest_receive_subscriber_no_demand`,
  `SwitchToLatest_receive_subscriber_same_as_subscribe`.

## Compile probes

One per entry of `api-docs` for the area, named there under `compileProbe`; the conformance, the two
aliases, and `receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to
the symbol with the documented types and records one value, so that a build on the Mac confirms the
signature and a build on Linux the declaration. The probe of each mixed-failure overload uses
failures that leave only that overload and states the result type, also in a function generic over
the publishers; the probes of [fmBothNever] and [stlBothNever] state the result type they share with
[fm] and [stl] ("The overloads"): `compile_Publisher_flat_map`,
`compile_Publisher_flat_map_inner_never`, `compile_Publisher_flat_map_upstream_never`,
`compile_Publisher_flat_map_both_never`, `compile_Publisher_switch_to_latest`,
`compile_Publisher_switch_to_latest_upstream_never`,
`compile_Publisher_switch_to_latest_inner_never`, `compile_Publisher_switch_to_latest_both_never`,
`compile_type_FlatMap`, `compile_conformances_FlatMap`, `compile_FlatMap_init`,
`compile_FlatMap_upstream`, `compile_FlatMap_maxPublishers`, `compile_FlatMap_transform`,
`compile_type_SwitchToLatest`, `compile_conformances_SwitchToLatest`, `compile_SwitchToLatest_init`,
`compile_SwitchToLatest_upstream`.

## Probes and holdout

242 public probes, 18 of them compile probes, and 61 holdout probes (20.1% of the 303). Every
Unspecified item has at least one public probe ("Probes per item"); every overload, the
initializers, the properties, the aliases, the conformances, and `receive(subscriber:)` have at
least three public probes besides their compile probe. The probes use the logging publisher and
subscriber of the vocabulary above, written into each probe; where one publisher is needed in two
places they use a logging publisher that serves one subscriber at a time, never a subject, and a
second subscriber logs to a log of its own (R65 of `.claude/agents/nashi-probe-author.md`).

Every holdout probe is the sibling of one public probe and names it in its header: the same calls in
the same order with other inputs (each element raised by 100, each element a closure of the probe
compares with raised by 100, and the other error case); some also take another limit or demand, and
two of those send one further element that the larger demand covers. The 61 siblings are of 61
different public probes, each named above under its item, its documented statement, or its symbol,
so no behavior is observed by the holdout alone (R60 of `.claude/agents/nashi-probe-author.md`).

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 29) of this area. Each public probe below ended the
oracle host's process in every run; the oracle keeps no record of a probe that ends, so the call
that ended it is the one its prefix does not share with a probe that has a golden. The probes were
removed, and the probes named beside each case bound it (R64 of
`.claude/agents/nashi-probe-author.md`). The reports of cycle 28 above are borne out.

- flatMap, `request(.none)`: the subscriber of `up.flatMap(...)` (a logging upstream that has
  handed over its subscription, no element yet), having requested nothing, calls
  `request(.none)` on the subscription it received (probe `flat_map_request_none`, removed).
  Precondition: the demand passed to `request(_:)` of the subscription is zero. Bounded by
  `flat_map_first_calls` (the same state, then `request(.max(1))`) and
  `flat_map_value_without_demand`.
- switchToLatest, `request(.none)`: the subscriber of `up.switchToLatest()`, having requested
  nothing, calls `request(.none)` on the subscription it received, (a) before the upstream sent
  any inner publisher and (b) after the upstream sent one that handed over its subscription
  (probes `switch_to_latest_request_none_before_inner` and `switch_to_latest_request_none_active`,
  removed). Precondition: the demand passed to `request(_:)` of the subscription is zero, in
  either state. Bounded by `switch_to_latest_first_calls` and
  `switch_to_latest_request_before_inner` (the same states, then `request(.max(1))` or
  `request(.max(2))`).
- switchToLatest, an element beyond the demand: the latest inner publisher, whose subscription was
  handed over and not cancelled, sends an element while the subscriber's outstanding demand
  (requested plus returned from `receive(_:)`, less delivered) is zero: (a) nothing requested,
  `in1` sends 11; (b) `request(.max(1))`, `in1` sends 11 and then 12 (probes
  `switch_to_latest_value_without_demand` and `switch_to_latest_beyond_demand`, removed; each sent
  `request(.max(1))` after the element, and the same state without the element and with that
  request survives in `switch_to_latest_value_after_request` and
  `switch_to_latest_demand_used_up`, so the element is taken as the call that ended it).
  Precondition: an element arrives from the inner publisher whose subscription is the current one
  (handed over, and not since replaced, cancelled, or ended by its own completion) while the
  subscriber's outstanding demand is zero. Bounded by
  `switch_to_latest_value_after_request`, `switch_to_latest_demand_used_up`, and
  `switch_to_latest_demand_max2` (elements within the demand), by
  `switch_to_latest_inner_value_before_subscription_finite` (an element before the subscription,
  within the subscriber's demand, delivered), and by
  `switch_to_latest_replaced_value_without_demand` (a replaced, cancelled inner publisher sends
  at zero demand: not delivered, handed back `.max(0)`, the process goes on).
- switchToLatest, an end before the subscription: the latest inner publisher, subscribed to but
  not yet having handed over a subscription, the upstream not finished, sends (b) `.finished` or
  (c) a failure (probes `switch_to_latest_inner_finish_before_subscription` and
  `switch_to_latest_inner_failure_before_subscription`, removed). Precondition: the inner
  publisher the upstream sent last sends a completion before it handed over a subscription.
  Bounded by `switch_to_latest_pending_inner_upstream_end` (the same state, the upstream finishes
  instead), `switch_to_latest_inner_value_before_subscription` (an element instead),
  `switch_to_latest_inner_finishes_first` and `switch_to_latest_inner_failure` (the end after
  the subscription), and `switch_to_latest_replaced_finish_before_subscription` and
  `switch_to_latest_replaced_failure_before_subscription` (the same end from an inner publisher
  that was replaced first: ignored, and the latest one's element is still delivered).

## Not probed

What the items above leave out, with the inputs that would settle each (R62 of
`.claude/agents/nashi-implementer.md`):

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
- F31 and S27 beyond the inputs they name: a nested call two levels deep, and a closure of
  flatMap that cancels the subscription.
- switchToLatest: an element of the latest inner publisher at zero demand while its subscription
  is not current (not yet handed over, cancelled by the upstream's failure or by `cancel()`, or
  after it sent `.finished` itself, whether or not that finished the subscriber). The
  implementation drops it and hands back `.max(0)`, as for a replaced inner publisher. Inputs:
  S25 (a) with no request; S19 with `request(.max(1))` and two elements after the failure;
  `request(.max(1))`, `in1` sends 11 and `.finished`, then 12, with the upstream unfinished and
  finished.
- switchToLatest: the latest inner publisher hands over its subscription after the stream ended.
  The implementation cancels it after `cancel()`, and after the upstream's failure stores it, asks
  it for the outstanding demand, and delivers its elements. Inputs: S12 with an inner publisher
  that has not handed over, then `cancel()` or an upstream failure, then the hand-over and 11.
- switchToLatest: a failure of the latest inner publisher after the upstream finished; the
  implementation cancels the finished upstream's subscription. Inputs: S18 with the upstream
  finished first. flatMap: `cancel()` after the upstream finished with inner publishers live; the
  implementation cancels the finished upstream's subscription too. Inputs: F21 with the upstream
  finished first.
- `request(.none)` after `cancel()`, after a completion, or after a failure, for both operators.
  The implementation traps on the stated precondition in these states too, reached only by
  analogy. Inputs: F21, F26, S17, and S22, then `request(.none)`.
- flatMap: a finite demand made unlimited by `request(.unlimited)` while an inner publisher that
  was asked for `.max(1)` holds nothing. The implementation does not ask it again and hands back
  `.max(0)` for each later element. Inputs: `request(.max(1))`, one inner publisher asked for
  `.max(1)`, then `request(.unlimited)` and three elements. What the request asks the publishers
  of the held elements it delivers (F42) is not seen directly either: sequence publishers go on
  to their end, which `.max(1)` with `.max(0)` handed back would not allow, so the implementation
  asks for `.unlimited`. Inputs: no request, `in1` sends 11, then `request(.unlimited)`, with a
  log per inner publisher.
- flatMap: `request(_:)` re-entered from the subscriber's `receive(_:)` while held elements are
  delivered, and an element that an inner publisher sends on its own during that delivery under
  unlimited demand. The implementation adds the demand of the nested request and lets the
  request that is delivering serve it, and keeps the element behind those still held, as F42
  shows for an element sent in answer to the request under finite demand. Inputs: no demand,
  `in1` sends 11 and 12, then `request(.max(3))` with `in1` sending 13 from its request; no
  demand, `in1` sends 11, then `request(.unlimited)` with a subscriber that makes `in2` send 21
  from `receive(_:)`.
- flatMap: the subscriber returns `.unlimited` for a held element that a finite request
  delivers. The implementation asks that element's publisher for `.max(1)` as under finite demand
  and the publishers of the elements delivered after it for `.unlimited` at the end. Inputs: F42
  with `request(.max(1))` and a subscriber that returns `.unlimited`.
- switchToLatest: the latest inner publisher completes before handing over its subscription
  after `cancel()` or after the upstream failed. The implementation traps on the stated
  precondition in these states too, reached only by analogy. Inputs: S22 and S19 with an inner
  publisher that has not handed over, then sends `.finished`.
- flatMap: an inner publisher that hands over its subscription after a failure. The
  implementation asks it for elements as after `cancel()` (F41). Inputs: F22 with a third inner
  publisher that has not handed over, which then hands over and sends.
