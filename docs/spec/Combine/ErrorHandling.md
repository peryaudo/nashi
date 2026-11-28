<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/ErrorHandling

Spec memo for the four operators of `Publisher` that act on a failure of the upstream
(`catch(_:)`, `tryCatch(_:)`, `retry(_:)`, `assertNoFailure(_:file:line:)`) and the four publishers
they return (`Publishers.Catch`, `Publishers.TryCatch`, `Publishers.Retry`,
`Publishers.AssertNoFailure`) (PROMPT.md §7.6 step 2). Every statement is an own-words summary of
the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
states the inputs that make the open answers differ and the value that tells them apart.

The oracle run of 2026-11-28 wrote the goldens of this area. The answers its goldens give to the
Unspecified items, which the implementation follows, are under "Answers of the oracle run"; the
calls that ended the process are under "Ended the process".

## Sources

Fetched 2026-11-28, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the list "Handling errors", which names the four operators of the area) |
| [catch] | https://developer.apple.com/documentation/combine/publisher/catch(_:) |
| [tryCatch] | https://developer.apple.com/documentation/combine/publisher/trycatch(_:) |
| [retry] | https://developer.apple.com/documentation/combine/publisher/retry(_:) |
| [assert] | https://developer.apple.com/documentation/combine/publisher/assertnofailure(_:file:line:) |
| [Catch] | https://developer.apple.com/documentation/combine/publishers/catch and its member pages `init(upstream:handler:)`, `output`, `failure`, `upstream`, `handler` |
| [TryCatch] | https://developer.apple.com/documentation/combine/publishers/trycatch and its member pages `init(upstream:handler:)`, `output`, `failure`, `upstream`, `handler` |
| [Retry] | https://developer.apple.com/documentation/combine/publishers/retry and its member pages `init(upstream:retries:)`, `output`, `failure`, `upstream`, `retries`, `==(_:_:)`, `equatable-implementations` |
| [AssertNoFailure] | https://developer.apple.com/documentation/combine/publishers/assertnofailure and its member pages `init(upstream:prefix:file:line:)`, `output`, `failure`, `upstream`, `prefix`, `file`, `line` |

None of the four type pages lists `receive(subscriber:)` among its members, and the requests for
`publishers/catch/receive(subscriber:)`, `publishers/trycatch/receive(subscriber:)`,
`publishers/retry/receive(subscriber:)`, and `publishers/assertnofailure/receive(subscriber:)`
answered 404; the entries for it cite the page of the requirement of `Publisher`. Statements about
`Publisher`, `Subscriber`, `Subscription`, and `Subscribers.Demand` rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` and `CurrentValueSubject` on `docs/spec/Combine/Subjects.md`; about
`Publishers.Sequence`, `Fail`, and `Empty` on `docs/spec/Combine/Sequence.md`; about `tryMap` and
`mapError` on `docs/spec/Combine/Mapping.md`; about `replaceError(with:)` on
`docs/spec/Combine/Filtering.md`; about `tryLast(where:)` on
`docs/spec/Combine/SequenceOperators.md`. What earlier oracle runs recorded of calls that end the
process is in the sections "Ended the process" of `docs/spec/Combine/Flattening.md`,
`docs/spec/Combine/Reducing.md`, and `docs/spec/Combine/SequenceOperators.md`, and in "Not probed"
of `docs/spec/Combine/Sink.md`.

## Scope

- In: the 40 entries `api-docs/Combine.json` lists under the area `Combine/ErrorHandling`: the 4
  operators of `Publisher`; the 4 structures; their 4 conformances to `Publisher`; the 8 type
  aliases `Output` and `Failure`; 4 initializers; 9 properties (`upstream` of each, `handler` of
  `Catch` and of `TryCatch`, `retries` of `Retry`, and `prefix`, `file`, `line` of
  `AssertNoFailure`); the 4 `receive(subscriber:)` that `Publisher` requires (recorded with
  `requirementOf` and the protocol's page); and, for `Retry` alone, the conformance to `Equatable`
  and its operator `==`.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- `Publishers.Retry` is `Equatable` when its upstream is. `Catch`, `TryCatch`, and
  `AssertNoFailure` list no conformance other than `Publisher`; in particular none of the three is
  `Equatable`, whatever the upstream.
- Out: `replaceError(with:)` (`Combine/Filtering`) and `mapError(_:)` (`Combine/Mapping`), which
  [Publisher] lists elsewhere; `retry(_:)` of `Optional.Publisher` and of `Result.Publisher`
  (`Combine/Sequence`), which return those publishers and not `Publishers.Retry`; members of the
  same names on other concrete publishers (`Just`, `Fail`, `Empty`, `Record`), which are entries
  of the areas of those types; the scheduler-based operators.

### The declarations

| Page | Declaration, in short | Result type |
|---|---|---|
| [catch] | `catch` (written with backticks in a declaration) with one unlabelled, escaping closure from the failure of the receiver to `P`; `P` is a publisher whose output is the output of the receiver | `Publishers.Catch<Self, P>` |
| [tryCatch] | `tryCatch` with the same closure, which may throw; the same constraints | `Publishers.TryCatch<Self, P>` |
| [retry] | `retry` with one unlabelled `Int`, named `retries` inside | `Publishers.Retry<Self>` |
| [assert] | `assertNoFailure` with an unlabelled `String` named `prefix` (default: the empty string), `file:` of type `StaticString` (default: `#file`), and `line:` of type `UInt` (default: `#line`) | `Publishers.AssertNoFailure<Self>` |

| Type | Generic parameters and constraints | `Output` | `Failure` |
|---|---|---|---|
| `Publishers.Catch` | `Upstream`, `NewPublisher`, both publishers, with the same output | the upstream's output | the failure of `NewPublisher` |
| `Publishers.TryCatch` | the same | the upstream's output | `Error` |
| `Publishers.Retry` | `Upstream`, a publisher | the upstream's output | the upstream's failure |
| `Publishers.AssertNoFailure` | `Upstream`, a publisher | the upstream's output | `Never` |

Neither `Catch` nor `TryCatch` relates the failure of `Upstream` to the failure of `NewPublisher`:
the two may be different types, and either may be `Never`.

What follows from the types alone, and a compile probe can show:
- `catch` whose closure returns a publisher that never fails (a `Just`) gives a publisher whose
  failure is `Never`, whatever the failure of the receiver: `sink(receiveValue:)`, which requires
  a failure of `Never`, builds on it.
- `catch` whose closure returns a publisher with a failure type other than the receiver's gives a
  publisher with that other failure type.
- `tryCatch` gives a publisher whose failure is `any Error` whatever the two failures are, also
  when both are `Never`.
- `assertNoFailure` gives a publisher whose failure is `Never` over a receiver of any failure.
- `retry` keeps the output and the failure of the receiver.
- The operator `retry(_:)` takes an `Int`; the initializer of `Publishers.Retry` and the property
  `retries` are `Int?`. `nil` can be given through the initializer only.
- The initializer of `AssertNoFailure` has no default values; only the operator has them.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `api-docs` records the name of the first operator as `Publisher.catch(_:)` and its declaration
  with the backticks the page shows.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for
  that type's output and failure; the `where` clause in `api-docs` is written from those, since no
  page states it.
- The page of `==` of `Retry` says it is available when the upstream is a `Publisher` and
  `Equatable`; `api-docs` records `Upstream : Equatable` for the operator and the conformance, as
  for the other conditional conformances of the module (the structure already requires a
  publisher).
- [catch] ends with a paragraph on demand and cancellation (see "Documented behavior"). [tryCatch]
  and [TryCatch] have no such paragraph. Nothing of that paragraph is taken for `tryCatch` as a
  statement; whether `tryCatch` does the same is asked below (T6).
- The summaries and return values of [catch] and [tryCatch] speak of replacing the upstream
  "with another publisher"; the parameter descriptions say that the closure is given the failure
  of the upstream and returns the publisher that takes the upstream's place. The parameter
  descriptions are taken as the statement.
- The parameter of [retry] is described as the number of times to try to make the subscription
  again, and the last sentence of the discussion says the failure is handed on once that number is
  exceeded. The reading taken: with `retry(n)`, `n` at least zero, an upstream that fails every
  time is subscribed to `n + 1` times for one subscriber (once, and `n` more times), and the
  subscriber receives the failure of the last of them. The prose of the example on [retry] says
  "after three attempts" for `retry(3)`, which could also be read as three subscriptions in all;
  R1 asks which count the simulator shows.
- The example of [retry] uses `URLSession` and the network. Nothing of it is taken as a sequence
  of events; it only shows `retry` followed by `catch`.
- The overview of [AssertNoFailure] speaks of checks that are active in testing and cost nothing
  in shipping code; the discussion of [assert] says the opposite in so many words: the fatal
  error is raised in development, in testing, and in shipping builds, as `fatalError(_:)` does. The
  operator's page is the more specific and is taken: the failure of the upstream is a fatal error
  in every build.
- The initializer of `AssertNoFailure` orders its parameters `upstream`, `prefix`, `file`, `line`;
  the page of the type lists the properties in another order. The declarations follow the
  initializer.
- The default of `file` is `#file` by the declaration on [assert]. What string that is (a path, or
  a module and a file name) is a matter of the compiler and its settings and may be an absolute
  path, which a probe must not record (PROMPT.md §7.1).

## Documented behavior

`catch(_:)` [catch], `Publishers.Catch` [Catch]
- The elements of the upstream reach the subscriber. When the upstream fails, the closure is
  called with that failure and returns a publisher; that publisher takes the place of the
  upstream, and the subscriber goes on receiving from it. The subscriber does not receive the
  failure of the upstream.
- The example: a publisher that fails (an array of ten integers through `tryLast(where:)`, whose
  closure throws at the element 0) followed by `catch` with a closure returning `Just(-1)`; a sink
  receives the one value -1 and the stream ends normally.
- Demand and cancellation, from the last paragraph of [catch]: the operator hands `request` and
  `cancel` on to the upstream; after it received the failure, it sends the demand that has not yet
  been met to the new publisher.
- `Output` is the upstream's output; `Failure` is the failure of the replacement publisher.
- `upstream` is the publisher the elements come from; `handler` is the closure; the initializer
  takes both under those names.

`tryCatch(_:)` [tryCatch], `Publishers.TryCatch` [TryCatch]
- As `catch`, except that the closure may throw: it either returns a publisher that takes the
  place of the upstream, or throws, and then the publisher ends with the thrown error as its
  failure (the description of the initializer's `handler`).
- Because the closure can throw, `Failure` is `Error`; the page of the type sets this against
  `Catch`, whose failure is that of the replacement.
- The example: an array publisher of ten integers through `tryMap`, whose closure returns the
  element when it is above zero and throws otherwise (the sixth element is -1), followed by
  `tryCatch` with a closure returning `Just(0)`; a sink receives 5, 4, 3, 2, 1, then 0, then a
  normal end.
- `Output`, `upstream`, `handler`, and the initializer as for `Catch`.

`retry(_:)` [retry], `Publishers.Retry` [Retry]
- When the upstream fails, the operator subscribes to it again, up to the given number of times.
  Once that number is used up, the next failure is passed to the subscriber.
- An upstream that succeeds delivers its elements to the subscriber and ends normally (the prose
  of the example).
- `retries` of the structure is the greatest number of retries; `nil` means the publisher
  subscribes again without limit.
- `Output` and `Failure` are the upstream's.
- `upstream` is the publisher the elements come from; the initializer takes `upstream` and
  `retries`.
- `==`: two `Retry` publishers are equal exactly when their `upstream` properties are equal and
  their `retries` properties are equal.

`assertNoFailure(_:file:line:)` [assert], `Publishers.AssertNoFailure` [AssertNoFailure]
- The elements and, by the summary ("otherwise republishes all received input"), everything else
  the upstream sends reach the subscriber, except a failure: a failure of the upstream raises a
  fatal error, which stops the process, in every build (see the decisions).
- The message of the fatal error begins with `prefix`, and `file` and `line` are the file name and
  line number used in it; the operator's defaults are the empty string and the place of the call.
- The example: a `CurrentValueSubject` with an initial value and the failure type `Error`,
  through `assertNoFailure()`, into a sink. The sink receives the initial value and a second
  value sent to the subject; when the subject is then sent a failure, the process stops.
- `Output` is the upstream's output; `Failure` is `Never`.
- `upstream`, `prefix`, `file`, and `line` hold what the initializer was given under those names.
- Precondition for the implementation (stated by the pages, so not a case of RULEBOOK R64): the
  upstream of a live subscription delivers `.failure`. No probe sends a failure through
  `assertNoFailure` while its subscription is live: the pages say the process stops, so such a
  probe could have no golden.

What the pages state and a probe can record directly:
- The example of [catch] as written: the sink receives exactly -1 and `.finished`.
- The example of [tryCatch] as written: 5, 4, 3, 2, 1, 0 and `.finished`.
- `catch` over an upstream that sends elements and finishes without failing: the subscriber
  receives those elements and `.finished`, and the closure is not called (the closure logs).
- `catch` over an upstream that sends 1, 2 and then fails, with a closure returning a publisher of
  21, 22 that finishes: the subscriber receives 1, 2, 21, 22 and `.finished`; the closure was
  called once, with the failure the upstream sent (an error enumeration with two cases, so that
  the case shows).
- `tryCatch` whose closure throws: the subscriber receives a failure, and it is the error thrown
  (cast back to the probe's error type: the case thrown, not the case the upstream failed with).
- `tryCatch` whose closure returns a publisher: as `catch`.
- `retry(_:)`: over an upstream that never fails, the elements and `.finished` arrive and the
  upstream is subscribed to once. Over an upstream that fails every time, the subscriber receives a
  failure in the end. `retries` of `p.retry(3)` is `Optional(3)`, of `p.retry(0)` is
  `Optional(0)`; of `Publishers.Retry(upstream: p, retries: nil)` it is `nil`.
- `==` of `Retry` over an `Equatable` upstream (a `Just`, a sequence publisher): equal upstreams
  and equal `retries` give `true`; equal upstreams with `retries` 1 and 2 give `false`; different
  upstreams with equal `retries` give `false`; `nil` and `nil` over equal upstreams give `true`;
  `nil` and `Optional(0)` give `false`. `!=` gives the opposite in each case.
- `assertNoFailure` over an upstream that sends elements and finishes: the subscriber receives the
  same elements and `.finished`. The first half of the example of [assert]: the sink has received
  the initial value and the second value, and no completion, before any failure is sent (the probe
  stops there and sends none).
- `prefix`, `file`, `line` of the result of `assertNoFailure("P", file: "F.swift", line: 7)` and of
  `Publishers.AssertNoFailure(upstream:prefix:file:line:)` with the same arguments: `"P"`, a
  `StaticString` whose text is `F.swift`, and 7. `prefix` of the result of `assertNoFailure()` is
  the empty string.
- `line` of the result of `assertNoFailure()` is the line of the call: with the call and a
  `#line` on one source line, the two are equal (record the comparison, a boolean). `file` of the
  result of `assertNoFailure()` compared, as text, with a `StaticString` that the probe initializes
  from `#file` in the same file: equal (record the comparison only; never the text, which may be
  an absolute path). The simulator contradicts this reading: the two are not equal, and `file`
  is not empty (`assert_file_default`).
- `upstream` of each of the four results has the type of the receiver; with an `Equatable`
  receiver a probe can record whether it is equal to the receiver. The pages say what the
  property is, and that the operator stores the receiver itself there is the reading taken (C1,
  T1, R2, A1).
- `handler` of a `Catch` or `TryCatch`, called by the probe with a failure, returns what the
  closure given returns (or throws what it throws), and the closure's log shows one call.

## Unspecified: confirm with a probe

Apart from the paragraph of [catch] on demand and cancellation, the pages give no sequence of
calls for any of the four: nothing about when the upstream or a replacement is subscribed to, what
it is asked for, what it is handed back for an element, what happens without demand, the order of
the calls around a failure, cancellation, or what the subscriptions are.

How the items below are meant to be observed (the probe author decides the helpers; this fixes
only the vocabulary of the items):
- A **logging publisher** is a publisher written in the probe that logs when it is subscribed to
  (with a running number of the subscription: `up#1`, `up#2`, ...), hands each subscriber a
  subscription that logs every `request(_:)` with its demand and every `cancel()` under that
  number, and sends an element, a completion, or a subscription only when the probe tells it to,
  to the subscriber of the number the probe names, whatever was requested; it logs the demand each
  `receive(_:)` hands back. An item that says "the upstream" or "the replacement" without naming
  a type means one of these, each with a label of its own (`up`; `new` for the publisher the
  closure returns; `new1`, `new2` where a closure is called more than once).
- A **logging subscriber** is a subscriber written in the probe that logs every call it receives,
  keeps its subscription, requests only what the probe tells it to, and returns from
  `receive(_:)` the demand the probe chose (`.none` unless the item says otherwise).
- The closure of `catch` or `tryCatch` logs its argument and the fact of the call before it
  returns or throws.
- All of them write to one log on one thread, so the order of the lines is the order of the
  calls; "the record" is that log, taken at the points the item names.
- Elements are chosen so that their origin shows: the upstream sends 1, 2, 3 (in its second
  subscription 101, 102, ...; in its third 201, ...; so that the attempt of a retry shows); the
  replacement sends 21, 22, 23. The failure type is an error enumeration of the probe with at
  least three cases (`a`, `b`, `c`), so that which failure arrived shows; a replacement has a
  second enumeration as its failure type where the item is about types.
- The events are sent one at a time, each by a call of the probe, and the record is taken between
  them. A probe that needs the state after several events sends them and records after each, so
  that a process that ends shows by the last record which call ended it.
- **Outstanding demand** of a subscriber: everything it requested and returned from
  `receive(_:)`, less the elements delivered to it.
- RULEBOOK R65: an item with two subscribers gives each its own log and key, and none uses two
  subscribers of one subject where the order between them could show.

A constraint on every probe of `retry`: an upstream that fails again as soon as it is subscribed
to (a `Fail`, a subject that has already failed, a sequence through a throwing `tryMap`) is used
only with a small, non-negative count (at most 3). With `retries` of `nil`, a negative count, or
a count whose meaning is the question (R12, R13), the upstream is a logging publisher that fails
only when the probe says so, and the probe sends a bounded number of failures; otherwise an
answer of "without limit" would never return.

The pages do not say that the process survives the following, and RULEBOOK R64 applies to any of
them that ends the oracle host's process. Earlier runs recorded that `request(.none)` ended the
process on the subscriptions of `flatMap`, `switchToLatest`, and `Just`, that an element beyond
the demand and a completion before a subscription ended it for `switchToLatest`, and that a
limited request ended it for a `collect` with a negative count; none of these is known of the
four operators here. The calls: `request(.none)` through the subscription the subscriber received
(C19, T12, R19, A9); an element the subscriber has no outstanding demand for (C8, R8, A5); an
element or a completion from a publisher that has not handed over a subscription, a second
subscription, or an event after an end (C20, C21, R20, R21, A10, A11); a negative count of
`retry` (R13); a failure sent through `assertNoFailure` after `cancel()` or after `.finished`
(A12); a call back into the operator from inside the subscriber or the closure (C22, R22). Each
such call is the last step of whatever observes it, is made once, and is the only such call
there; each item names the nearest inputs the pages or other items cover, which bound it. What the
run of 2026-11-28 recorded of these calls is under "Ended the process".

### catch

Unless an item says otherwise, the operator is `up.catch { ... }` over a logging upstream whose
failure type is the probe's enumeration, the closure returns the logging publisher `new` (failure
type: the same enumeration), and the subscriber is a logging subscriber. "Also through the
initializer" means the same sequence of events with
`Publishers.Catch(upstream:handler:)`.

Making the publisher, and the first calls
- C1. What `upstream` and `handler` of the result of the operator hold: whether `upstream` is the
  receiver itself (an `Equatable` receiver compares equal) and whether `handler` is the closure
  given (calling it logs one call and returns the publisher the closure returns). Also through
  the initializer. Whether the operator or the initializer calls the closure or subscribes to
  anything (the record after the publisher was made and nothing was subscribed: empty or not).
- C2. The order of the first calls when the subscriber is attached: whether the upstream is
  subscribed to at once; whether the subscriber receives its subscription before the upstream is
  subscribed to, at the moment the upstream hands over its subscription, or only later; whether
  the subscriber receives one at all when the upstream never hands one over. Inputs: an upstream
  that hands over its subscription inside `receive(subscriber:)`, and one that hands it over when
  the probe says so, with the record taken before and after.
- C3. What the upstream is asked for, and when. [catch] says requests are passed on; open are
  whether each request of the subscriber reaches the upstream as one request of the same demand
  or in another form (summed, capped, `.unlimited`), whether a request made before the upstream
  handed over its subscription is held and sent then, and whether anything is asked of the
  upstream without a request of the subscriber. Inputs: a subscriber that requests nothing,
  record; `request(.max(2))`, record; `request(.max(1))`, record; `request(.unlimited)`, record.
  And: `request(.max(2))` from inside the subscriber's `receive(subscription:)` when that call
  comes before the upstream's subscription exists (if C2 shows such an order), record after the
  upstream handed its subscription over.
- C4. What the upstream is handed back from `receive(_:)` for an element: `.none`, or the demand
  the subscriber returned. Inputs: the subscriber requested `.max(1)` and returns `.max(2)` from
  `receive(_:)` for the element 1; the record shows the demand handed back to `up` and whether a
  separate `request(_:)` reached the upstream's subscription. Then the upstream sends 2 and 3
  (within the demand the subscriber now has), record.
- C5. Whether each element is delivered to the subscriber inside the upstream's `receive(_:)`
  (the delivery lies between the send and the demand handed back).

The failure and the replacement
- C6. The order of the calls when the upstream fails: whether the closure is called inside the
  upstream's `receive(completion:)`, exactly once, with the failure sent; whether the replacement
  is subscribed to before that call returns; whether the upstream's subscription receives
  `cancel()` then (it has ended; either answer is possible) and, if so, before or after the
  closure is called. Inputs: the subscriber requested `.max(3)`, the upstream sent 1, then
  `.failure(.b)`; record before `new` hands over a subscription.
- C7. What the replacement is asked for when it hands over its subscription, for each state of
  the outstanding demand: (a) requested `.max(3)`, one element delivered: `.max(2)` by the reading
  of [catch], or something else; (b) requested `.unlimited`: `.unlimited`, or something else; (c)
  requested `.max(1)`, one element delivered, so nothing is outstanding: no request at all, or a
  request of `.max(0)`; (d) nothing was ever requested: the same question. Whether the request is
  made from inside the replacement's `receive(subscription:)`. In (c) and (d) the probe then
  calls `request(.max(1))` and records whether it reaches the replacement's subscription and not
  the upstream's.
- C8. An element the subscriber has no outstanding demand for, (a) from the upstream before any
  failure and (b) from the replacement: delivered anyway, dropped, or held; and what the sender is
  handed back. The pages do not say the process survives it. Inputs: (a) nothing requested, `up`
  sends 1, record; then `request(.max(1))`, record. (b) requested `.max(1)`, `up` sends 1 and
  fails, `new` hands over its subscription and sends 21, record; then `request(.max(1))`, record.
  Bounded by: the same elements sent after the request (C4, C9).
- C9. The elements and the end of the replacement: 21 and 22 within the demand are delivered
  inside the replacement's `receive(_:)`; what the replacement is handed back; `.finished` of the
  replacement reaches the subscriber as `.finished`. Whether the demand the subscriber returns
  from `receive(_:)` for an element of the replacement is handed back to the replacement or sent
  as a request (the subscriber returns `.max(1)` for 21).
- C10. A failure of the replacement: the subscriber receives it as the failure; the closure is not
  called a second time (the closure's log has one line). Inputs: `up` fails with `.a`, `new`
  fails with `.b`; the subscriber's record names `.b`. With a replacement whose failure type is a
  second enumeration: the subscriber, whose failure type is that second enumeration, receives its
  case.
- C11. The replacement that delivers during its subscription: a closure returning `Just(21)`, a
  sequence publisher of 21, 22, 23, an `Empty`, and a `Fail`. Whether the elements and the end
  reach the subscriber inside the upstream's `receive(completion:)` (the record shows them
  before that call returns), and with a subscriber whose outstanding demand at the failure is
  `.max(2)` over the sequence of three: 21 and 22 arrive, no end, and after `request(.max(1))` the
  element 23 and `.finished`.
- C12. A request made between the failure and the replacement's subscription. Inputs: requested
  `.max(1)`, `up` sent 1 and failed, `new` has been subscribed to and has not handed over a
  subscription; `request(.max(2))`, record (whether anything reaches the ended upstream's
  subscription); `new` hands over its subscription, record what it is asked for.
- C13. An upstream that fails before any element, and one that fails with nothing requested:
  whether the closure is called at once in both (the pages tie the closure to the failure, not to
  demand) or only when demand arrives.
- C14. Events of the upstream after its failure: an element, `.finished`, and a second failure
  sent by `up` after the replacement took over. Whether the element reaches the subscriber,
  whether `.finished` ends the stream while the replacement is live, and whether the second
  failure calls the closure again (and subscribes to a second replacement `new2`). The
  replacement then sends 21: delivered or not.

Cancellation
- C15. `cancel()` before any failure: [catch] says it is passed to the upstream. Open: whether the
  upstream's subscription receives exactly one `cancel()`; what a second `cancel()` and a
  `request(.max(1))` after it pass on; whether an element, `.finished`, and a failure sent by the
  upstream after the cancellation reach the subscriber; and whether that failure still calls the
  closure.
- C16. `cancel()` after the replacement took over: whether the replacement's subscription
  receives `cancel()`, whether the upstream's subscription (already ended) receives one as well,
  and what the replacement's later element and end do.
- C17. `cancel()` between the failure and the replacement's subscription (the state of C12):
  whether the replacement's subscription is cancelled when it is handed over later, is asked for
  anything, and whether its elements reach the subscriber.
- C18. `cancel()` and `request(.max(1))` after the stream ended (after `.finished` of the
  upstream, after `.finished` of the replacement, after a failure of the replacement): what
  reaches the upstream's and the replacement's subscriptions.

Edges
- C19. `request(.none)` through the subscription the subscriber received, (a) before any failure
  and (b) after the replacement took over. The pages state no precondition. Bounded by: the same
  states with `request(.max(1))` (C3, C7).
- C20. An upstream that sends before it handed over a subscription: (a) an element, (b)
  `.finished`, (c) a failure (whether the closure is called and the replacement subscribed to,
  and whether the subscriber, which has no subscription yet if C2 says so, then receives one).
  The same of the replacement: an element, `.finished`, a failure before its subscription. Bounded
  by: the same events after the subscription (C5, C6, C9, C10).
- C21. A second subscription: the upstream hands over a second subscription while the first is
  live (whether the second receives `cancel()`, the first stays in use, and the subscriber sees a
  second `receive(subscription:)`); the replacement hands over a second one, the same questions.
- C22. Calls from inside: a subscriber that calls `request(.max(1))` on its subscription from
  inside `receive(_:)` (returning `.none`), before and after the failure: where the request
  arrives and whether it arrives before the sender's `receive(_:)` returns. A subscriber that
  calls `cancel()` from inside `receive(_:)` for the last element before the failure, and the
  upstream then fails: whether the closure is called. A closure that sends an element to the
  subscriber's stream by other means is not asked.
- C23. Two subscribers of one `Catch` publisher over a logging upstream, each with its own log:
  the upstream is subscribed to twice; a failure sent to the first subscription only calls the
  closure once and switches only the first subscriber; the second still receives the upstream's
  elements; a failure sent to the second calls the closure a second time (the closure returns
  `new1`, then `new2`).
- C24. Chains: `up.catch { new1 }.catch { new2 }` where `new1` fails: the second closure is called
  with that failure and the subscriber receives the elements of `new2`. And `catch` whose closure
  returns the upstream publisher itself (a logging publisher): the upstream is subscribed to a
  second time, and a second failure, now from the replacement, reaches the subscriber without a
  further call of the closure (C10).
- C25. Interaction with other operators, each with a sink: `Fail` of `.a` through `catch` with
  `Just(7)`: the values and the completion. A `PassthroughSubject` through `catch` with a second
  subject: send 1, fail the first, send 21 to the second, finish the second. An array publisher
  through a `tryMap` that throws at the third of five elements, through `mapError` to the probe's
  enumeration, through `catch` with a sequence of two: the values in order and the completion.
  `catch` followed by `replaceError(with:)` where the replacement fails.

What the subscriptions are
- C26. The subscription the subscriber receives: whether it is the upstream's own subscription or
  an object of the operator (compare `combineIdentifier` with the one the upstream handed over);
  whether it has a `description`, a custom mirror (the labels of the children and the display
  style), and a playground description, and their values, before the failure and after the
  replacement took over; whether the subscriber receives a new subscription at the switch.
- C27. What the operator subscribes to the upstream and to the replacement: the same questions
  for each; whether the two have the same `combineIdentifier` as each other or as the subscription
  of C26; whether either is also a `Subscription` or a `Cancellable`.
- C28. What is released, and when: whether the subscriber (a class instance the probe holds
  weakly) is released after `.finished`, after a failure of the replacement, and after `cancel()`,
  while the probe still holds the subscription it received and the logging publishers hold what
  was subscribed to them.

### tryCatch

Unless an item says otherwise, the operator is `up.tryCatch { ... }` over a logging upstream, the
closure returns the logging publisher `new` or throws a case of the probe's enumeration, and the
subscriber is a logging subscriber whose failure type is `any Error` (it records a failure by
casting it back to the probe's enumerations and naming the case, or as "other"). "Also through
the initializer" means `Publishers.TryCatch(upstream:handler:)`.

- T1. `upstream` and `handler` of the result, and that making the publisher calls and subscribes
  to nothing: the questions of C1. `handler` called by the probe with a failure for which the
  closure throws: it throws that error.
- T2. The first calls, the requests, the demand handed back, and the delivery of elements before
  any failure: the questions of C2 to C5, asked of `tryCatch` with the same inputs. Nothing on
  [tryCatch] says that requests and `cancel()` are passed on.
- T3. The closure returns a publisher: the questions of C6 (the order of the calls at the
  failure, and whether the ended upstream's subscription receives `cancel()`).
- T4. The closure throws: whether the subscriber receives `.failure` with the thrown error inside
  the upstream's `receive(completion:)`; whether the upstream's subscription receives `cancel()`
  then, and before or after the subscriber's `receive(completion:)`; whether the failure is
  delivered when the subscriber has requested nothing. Inputs: `up` sends 1 and fails with `.a`,
  the closure throws `.c`; the record names `.c`. And with nothing requested and no element.
- T5. The closure throws the very failure it was given (`throw error`): the subscriber receives
  that case; and a closure that throws an error of another type (a second enumeration): the cast
  to the first fails and the cast to the second names the case.
- T6. What the replacement is asked for when it hands over its subscription: the four states of
  C7, with the same inputs. [catch] states the unmet demand goes to the new publisher; [tryCatch]
  says nothing, so every answer is open here, including one that differs from `catch`.
- T7. The elements and the end of the replacement, and the demand its `receive(_:)` is handed
  back: the questions of C9. A failure of the replacement, whose failure type is a second
  enumeration: the subscriber receives an `any Error` that casts to that enumeration with the
  case sent; the closure is not called again.
- T8. Elements without outstanding demand, from the upstream and from the replacement: the
  questions and inputs of C8; the same caution and bounds.
- T9. The replacement that delivers during its subscription (`Just`, a sequence of three with an
  outstanding demand of two, `Empty`, `Fail`): the questions of C11. A request between the
  failure and the replacement's subscription: C12.
- T10. Events of the upstream after its failure, (a) when the closure returned a publisher and
  (b) when it threw: an element, `.finished`, and a second failure. Whether the closure is called
  again, and in (b) whether the subscriber receives anything after its failure.
- T11. Cancellation: the questions of C15 to C18, and in addition `cancel()` and
  `request(.max(1))` after the closure threw: what reaches the upstream's subscription.
- T12. `request(.none)` through the subscription the subscriber received, before any failure and
  after the replacement took over. Bounded by the same states with `request(.max(1))`.
- T13. Events before a subscription, a second subscription, and calls from inside: the questions
  of C20 to C22. In C20 (c) the closure is asked in both forms: returning and throwing.
- T14. Two subscribers of one `TryCatch` publisher, each with its own log: the closure throws for
  the failure of the first subscription and returns `new` for the failure of the second (it
  decides by the case it is given: `.a` throws, `.b` returns); each subscriber's record shows its
  own outcome.
- T15. Interaction, each with a sink: the example of [tryCatch] with the closure throwing instead
  (the values 5, 4, 3, 2, 1 and a failure that is the thrown case); `tryCatch` followed by
  `catch` whose closure returns `Just(9)` when the first closure threw; `tryCatch` followed by
  `mapError` to the probe's enumeration; `Fail` through `tryCatch` returning `Empty`; an upstream
  whose failure is `Never` (a `Just` or a sequence publisher) through `tryCatch`: the values, a
  normal end, no call of the closure.
- T16. The subscription the subscriber receives, what is subscribed to the upstream and to the
  replacement, and what is released: the questions of C26 to C28, and whether the values
  (`description`, mirror, playground description) differ from those of `catch`.

### retry

Unless an item says otherwise, the operator is `up.retry(n)` over a logging upstream and the
subscriber is a logging subscriber. The subscriptions of the upstream are `up#1`, `up#2`, ... in
the order in which it was subscribed to. "Also through the initializer" means
`Publishers.Retry(upstream:retries:)` with `Optional(n)`.

Counting
- R1. How often an upstream that fails every time is subscribed to, and what the subscriber
  receives, for `retry(0)`, `retry(1)`, `retry(2)`, `retry(3)`: `n + 1` subscriptions by the
  reading taken, or `n`. Inputs: the probe fails each subscription in turn with a different case
  (`.a`, `.b`, `.c`, then `.a` again) until the upstream is no longer subscribed to; the record
  shows the number of subscriptions and which case the subscriber received (that of the last
  subscription, by the reading). Also through the initializer.
- R2. `upstream` and `retries` of the result; that the operator stores the receiver and
  `Optional(n)`; that making the publisher subscribes to nothing.
- R3. Whether an attempt that delivered elements before it failed uses up a retry like one that
  delivered none, and whether elements in between restore the count. Inputs: `retry(1)`; `up#1`
  sends 1 and fails; `up#2` sends 101, 102 and fails; the record shows whether there is an
  `up#3`.
- R4. A normal end: `.finished` of `up#1` reaches the subscriber and nothing is subscribed to
  again; `.finished` of `up#2` after one failure, the same. A failure the upstream sends after it
  finished: whether it subscribes again.
- R5. The elements of all attempts reach the subscriber in the order sent, none is held back
  until the attempt succeeds, and none is replayed. Inputs: `retry(2)`, unlimited demand; `up#1`
  sends 1, 2 and fails; `up#2` sends 101 and fails; `up#3` sends 201 and finishes: the
  subscriber's record is 1, 2, 101, 201, `.finished`, or something else.

The calls
- R6. The first calls when the subscriber is attached: the questions of C2 (the order of the
  upstream's subscription and the subscriber's `receive(subscription:)`, and an upstream that
  never hands a subscription over). Whether the subscriber receives a subscription exactly once
  over several attempts.
- R7. What `up#1` is asked for and handed back: whether each request of the subscriber reaches
  the upstream as it is, summed, or as `.unlimited`; what `receive(_:)` hands back to the
  upstream when the subscriber returns `.max(1)`. Inputs: those of C3 and C4.
- R8. An element the subscriber has no outstanding demand for, from `up#1` and from `up#2`:
  delivered anyway, dropped, or held. The pages do not say the process survives it. Inputs:
  nothing requested, `up#1` sends 1, record, then `request(.max(1))`, record; and requested
  `.max(1)`, `up#1` sends 1 and fails, `up#2` hands over its subscription and sends 101, record.
  Bounded by the same elements within the demand (R5, R10).
- R9. The order of the calls at a failure with retries left: whether the upstream is subscribed
  to again inside the `receive(completion:)` of the failed attempt; whether the subscription of
  the failed attempt receives `cancel()`, and before or after the new subscription to the
  upstream; whether the subscriber sees anything at that moment.
- R10. What the next attempt is asked for when it hands over its subscription, for each state of
  the outstanding demand: (a) requested `.max(3)`, one element delivered: `.max(2)`, `.max(3)`,
  or `.unlimited`; (b) requested `.unlimited`; (c) requested `.max(1)`, one delivered, nothing
  outstanding: no request, or `.max(0)`; (d) nothing ever requested. In (c) and (d) the probe
  then calls `request(.max(1))` and records which subscription of the upstream it reaches.
- R11. A request between the failure and the next attempt's subscription. Inputs: requested
  `.max(1)`, `up#1` sent 1 and failed, the upstream has been subscribed to again and has not
  handed over `up#2`; `request(.max(2))`, record (whether `up#1` receives it); `up#2` is handed
  over, record what it is asked for.
- R12. `retries` of `nil` (through the initializer): whether the upstream is subscribed to again
  after each of five failures the probe sends, one at a time, and the subscriber has received no
  completion; then the sixth subscription finishes and the subscriber receives `.finished`.
- R13. A negative count: `retry(-1)` and `Publishers.Retry(upstream:retries: -1)`. Whether making
  the publisher survives; `retries` read back; and, with a logging upstream, whether a failure
  of `up#1` is passed on at once (as for 0), subscribes again once, or subscribes again each time
  (the probe sends at most four failures and records after each). The pages state no
  precondition. Bounded by `retry(0)` (R1) and by `nil` (R12). The upstream of the probes of
  the operator is a logging publisher: `Just` has a `retry(_:)` of its own that returns a `Just`
  (the oracle's build error of `retry_negative_operator_make`), outside this area.
- R14. Large counts: `retries` of `p.retry(Int.max)` read back; with a logging upstream, three
  failures each subscribe again. `Optional(0)` through the initializer behaves as `retry(0)`.
- R15. The last failure: whether it is delivered to the subscriber inside the
  `receive(completion:)` of the last attempt, whether that attempt's subscription receives
  `cancel()`, and whether the failure is delivered when the subscriber has requested nothing.

Cancellation and edges
- R16. `cancel()` during the first attempt and during the second: which subscription of the
  upstream receives `cancel()` (the current one, exactly once); what a second `cancel()` and a
  `request(.max(1))` after it pass on; whether a failure the current attempt sends after the
  cancellation subscribes to the upstream again, and whether an element sent after it reaches the
  subscriber.
- R17. `cancel()` between a failure and the next attempt's subscription (the state of R11):
  whether `up#2`, handed over later, receives `cancel()`, is asked for anything, and whether its
  elements reach the subscriber.
- R18. `cancel()` and `request(.max(1))` after the stream ended (after `.finished`, and after the
  last failure): what reaches the subscriptions of the upstream.
- R19. `request(.none)` through the subscription the subscriber received, during the first
  attempt. Bounded by the same state with `request(.max(1))` (R7).
- R20. An attempt that sends before it handed over a subscription: (a) an element, (b)
  `.finished`, (c) a failure with retries left (whether the upstream is subscribed to again and
  how often in the end), each for `up#1` and for `up#2`. Bounded by the same events after the
  subscription (R4, R5, R9).
- R21. A second subscription handed over by the upstream during one attempt, and events of a
  failed attempt after the next one started: `up#1` sends an element, `.finished`, and a second
  failure while `up#2` is live. Whether the element is delivered, whether `.finished` ends the
  stream, and whether the second failure uses up another retry (there is an `up#3`).
- R22. Calls from inside: a subscriber that calls `request(.max(1))` from inside `receive(_:)`
  (returning `.none`): which subscription it reaches and when. A subscriber that calls
  `cancel()` from inside `receive(_:)` for an element of `up#1`, and `up#1` then fails: whether
  there is an `up#2`.
- R23. An upstream that fails during the subscription itself, with a small count. Inputs, each
  with a sink and a count of subscriptions kept by the probe: `Fail` of `.a` through `retry(2)`
  (the number of subscriptions is taken from a publisher of the probe that counts each
  subscriber it is given and hands it on to the `Fail`); an array publisher of 1, 2, 3 through a
  `tryMap` that counts its calls and throws
  at 3, through `retry(2)`: the values the sink receives (1, 2 three times over by the reading),
  the number of calls of the closure, and the completion. The same array chain with a logging
  subscriber that requests `.max(3)` once: which elements arrive and whether the stream has ended.
- R24. A subject as the upstream: a `PassthroughSubject` through `retry(1)`; send 1; send the
  failure `.a`. What the subscriber receives, given that the subject is subscribed to again after
  it has already failed (what a failed subject does with a new subscriber is in
  `docs/spec/Combine/Subjects.md`). The count is 1 so that the probe returns whatever the answer.
- R25. Two subscribers of one `Retry` publisher (`retry(1)` over a logging upstream), each with
  its own log: whether each has its own count. Inputs: the first subscriber's attempt fails twice
  (it receives the failure); the second subscriber's attempt then fails once: whether the
  upstream is subscribed to again for it.
- R26. Interaction, each with a sink: `retry(1)` followed by `catch` with `Just(0)` over a
  logging upstream that fails every time: the closure of `catch` is called once, after the second
  failure, with that failure. `catch` followed by `retry(1)` where the replacement fails: the
  upstream is subscribed to again and the closure is called once per attempt. `retry(1)` followed
  by `replaceError(with:)`. `retry(2)` over `tryCatch` whose closure throws.

`==`
- R27. Beyond the documented cases: `Retry` publishers made by the operator and by the
  initializer with the same upstream and count compare equal; `Optional(Int.max)` and `nil` are
  not equal; the comparison subscribes to nothing (the upstream is an `Equatable` publisher of
  the probe that logs subscriptions, or a `Just`).

What the subscriptions are
- R28. The subscription the subscriber receives: whether it is the upstream's own or an object of
  the operator (compare `combineIdentifier`); whether it is the same object over all attempts;
  its `description`, custom mirror (labels of the children, display style), and playground
  description, during the first attempt, during the second, and after the end.
- R29. What the operator subscribes to the upstream: the same questions; whether `up#1` and
  `up#2` are given subscribers with the same `combineIdentifier`; whether it is also a
  `Subscription` or a `Cancellable`.
- R30. What is released, and when: the questions of C28, after `.finished`, after the last
  failure, and after `cancel()`.

### assertNoFailure

Unless an item says otherwise, the operator is `up.assertNoFailure()` over a logging upstream
whose failure type is the probe's enumeration, and the subscriber is a logging subscriber whose
failure type is `Never`. No item sends a failure through a live subscription (see "Documented
behavior"). "Also through the initializer" means
`Publishers.AssertNoFailure(upstream:prefix:file:line:)`.

- A1. `upstream`, `prefix`, `file`, and `line` of the result of the operator with all arguments
  given and with none, and of the initializer: whether `upstream` is the receiver itself; that
  making the publisher subscribes to nothing. `prefix` given as a string with a non-ASCII
  character and as a long string is read back unchanged. `line` given as 0 and as `UInt.max` is
  read back unchanged. `file` given as an empty literal is read back with the text "".
- A2. Whether `line` of `up.assertNoFailure()` written over several source lines (the receiver on
  one line, `.assertNoFailure()` on the next) is the line of the method name, of the start of the
  expression, or of the closing parenthesis. A rule of the compiler for `#line` as a default
  argument and not of the framework: the same source builds to the same answer on both sides, so
  it is recorded only as a comparison with `#line` offsets inside the probe, never as a number
  that depends on the layout of the file.
- A3. The first calls when the subscriber is attached: the questions of C2.
- A4. Requests and the demand handed back: whether each request reaches the upstream as it is;
  what the upstream's `receive(_:)` is handed back when the subscriber returns `.max(1)`; whether
  elements are delivered inside the upstream's `receive(_:)`. Inputs: those of C3 to C5.
- A5. An element the subscriber has no outstanding demand for: delivered anyway, dropped, or
  held. The pages do not say the process survives it. Inputs: nothing requested, `up` sends 1,
  record; `request(.max(1))`, record. Bounded by the element sent after the request (A4).
- A6. `.finished` reaches the subscriber as `.finished`, also with nothing requested and before
  any element; whether the upstream's subscription receives `cancel()` then.
- A7. `cancel()`: whether the upstream's subscription receives exactly one; what a second
  `cancel()` and a `request(.max(1))` after it pass on; whether an element and `.finished` sent
  by the upstream after the cancellation reach the subscriber.
- A8. `cancel()` and `request(.max(1))` after `.finished`; an element and a second `.finished`
  the upstream sends after `.finished`.
- A9. `request(.none)` through the subscription the subscriber received. Bounded by
  `request(.max(1))` in the same state (A4).
- A10. An upstream that sends an element, or `.finished`, before it handed over a subscription.
  Bounded by the same events after the subscription (A4, A6).
- A11. A second subscription handed over by the upstream: whether it receives `cancel()` and
  whether the subscriber sees a second `receive(subscription:)`.
- A12. A failure that arrives when the subscription is no longer live: (a) after `cancel()`, (b)
  after `.finished`. The pages speak of the upstream failing and say nothing of these states, so
  whether the fatal error is raised is open; each is the last step of what observes it, and the
  record before it (the state of A7 or A8) is what remains if the process ends. Bounded by A7
  and A8, which stop one step short. A failure before the upstream handed over a subscription
  is the same question with fewer bounds and is left under "Not probed".
- A13. An upstream that cannot fail (`Just`, a sequence publisher, a `PassthroughSubject` with
  the failure `Never`) through `assertNoFailure`, with a sink: the values and the completion; and
  a subject with the failure type `Error` that is only sent values and `.finished`.
- A14. Interaction, each with a sink: `catch` with `Just(0)` followed by `assertNoFailure()` over
  an upstream that fails (the failure never reaches the assertion: the values and the normal
  end); `retry(1)` followed by `assertNoFailure()` over a logging upstream whose first attempt
  fails and whose second finishes; `replaceError(with:)` followed by `assertNoFailure()`;
  `assertNoFailure()` followed by `setFailureType(to:)` and by `map`. Two subscribers of one
  `AssertNoFailure` publisher, each with its own log: the upstream is subscribed to twice and
  each receives its own elements.
- A15. The subscription the subscriber receives: whether it is the upstream's own (compare
  `combineIdentifier`) or an object of the operator; its `description`, custom mirror, and
  playground description. What the operator subscribes to the upstream: the same questions, and
  whether its `description` or mirror shows `prefix`, `file`, or `line` (if a text shows `file`,
  it is recorded only for a `file` the probe gave as a literal).
- A16. What is released, and when: the questions of C28, after `.finished` and after `cancel()`.

## Answers of the oracle run

Source: the goldens of the oracle run of 2026-11-28. Each line gives the answer and, in
parentheses, a public probe whose golden shows it; "Public probes of each item" lists the rest.

`catch` and `tryCatch` (the two agree wherever both were probed, T2 and T6 included):
- C1, T1: `upstream` is the receiver and `handler` the closure given; making the publisher calls
  and subscribes to nothing (`Catch_upstream_operator`, `catch_make_subscribes_nothing`).
- C2, T2: the operator subscribes to the upstream at once; the subscriber gets its subscription
  inside the upstream's handover, and nothing is requested of its own accord
  (`catch_first_calls`, `catch_first_calls_late`).
- C3, C19, T2, T12: every request reaches the current publisher's subscription as it is, inside
  the call (`catch_requests`, `catch_request_after_switch`); `request(.none)` ended the process
  ("Ended the process" 1).
- C4, T2: the demand the subscriber hands back for an element is handed back to the publisher
  that sent it, and counted (`catch_returned_demand`, `catch_replacement_values`).
- C5: each element is delivered inside the sender's `receive(_:)` (`catch_element_delivery`).
- C6, T3: at the failure the closure is called inside the upstream's `receive(completion:)`, and
  the replacement is subscribed to before that call returns; the upstream's subscription gets no
  `cancel()`, and the subscriber receives no new subscription (`catch_failure_order`,
  `catch_subscription_at_switch`).
- C7, T6: when the replacement hands over its subscription, it is asked for the demand not yet
  met: none when nothing is left, `.max(2)` after one of three, `.unlimited` after unlimited
  (`catch_replacement_demand_partial`, `catch_replacement_demand_used_up`).
- C8, T8: an element of the replacement at zero demand is delivered, and the count stays at zero
  (`catch_replacement_beyond_demand`); one of the upstream ended the process ("Ended the
  process" 2).
- C9, C10, T7: the replacement's elements, `.finished`, and failure (of either failure type)
  reach the subscriber as sent (`catch_replacement_values`, `catch_replacement_failure_other_type`).
- C11, T9: `Just`, a sequence, `Empty`, and `Fail` as replacements deliver inside their
  subscription, within the demand left (`catch_replacement_just`,
  `catch_replacement_sequence_partial`).
- C12: a request between the failure and the replacement's subscription is added to the demand
  and asked of the replacement at its handover (`catch_request_before_replacement_subscription`).
- C13: a failure before any element, or with nothing requested, still switches; nothing is asked
  of the replacement when nothing is left (`catch_failure_without_demand`).
- C14, T10: after the switch (or after the closure threw) an element of the upstream is still
  delivered, and its `.finished` (or a failure after a throw) is ignored
  (`catch_upstream_value_after_failure`, `try_catch_upstream_second_failure_after_throw`); a
  second failure after a replacement ended the process ("Ended the process" 4).
- C15, C16, T11: `cancel()` reaches the current subscription once; afterwards requests and a
  second `cancel()` reach nothing and completions are ignored, but elements are still delivered
  (`catch_cancel`, `catch_value_after_cancel`, `catch_replacement_value_after_cancel`).
- C17: `cancel()` between the failure and the replacement's handover does nothing: the
  replacement's subscription is then taken and asked for the demand left, and its elements are
  delivered (`catch_cancel_before_replacement_subscription`).
- C18: after the end, `cancel()` and requests reach nothing (`catch_cancel_after_replacement_finished`).
- C20, T13: a completion of the upstream or of the replacement before its subscription is
  ignored; an element of the replacement before its subscription is delivered
  (`catch_failure_before_subscription`, `catch_replacement_value_before_subscription`).
- C21, T13: a second subscription from the upstream or the replacement is cancelled inside its
  handover (`catch_second_upstream_subscription`, `catch_second_replacement_subscription`).
- C22: calls from inside `receive(_:)` are passed on at once; a `cancel()` from inside makes the
  later failure ignored (`catch_request_inside_receive`, `catch_cancel_inside_receive_then_failure`).
- C23, T14: each subscriber has its own state and closure call (`catch_two_subscribers`).
- C24: a closure may return the upstream itself, which is subscribed to again; chains act per
  operator (`catch_replacement_returns_upstream`, `catch_chain`).
- C26, T16: the subscriber receives one object of the operator, not the upstream's, and keeps it
  across the switch; its description and playground description are `Catch` (`TryCatch`), and
  its mirror has the children `downstream` and `demand` (`catch_subscription_description`).
- C27: what the upstream and the replacement are subscribed with is not a `Subscription`, has the
  identifier of the subscription the subscriber received, and shows the same texts and mirror
  (`catch_upstream_subscriber`, `catch_replacement_subscriber`).
- C28: the subscriber stays alive after the end and after `cancel()` (`catch_release_after_cancel`).
- T4, T5: a throw delivers the thrown error as the failure inside the upstream's
  `receive(completion:)`, also with nothing requested; nothing is subscribed to
  (`try_catch_throw_order`, `try_catch_rethrow`).

`retry`:
- R1, R14: `retry(n)` subscribes `n + 1` times for an upstream that always fails, and the failure
  of the last attempt reaches the subscriber (`retry_count_3`, `retry_count_init_zero`).
- R2: `upstream` is the receiver (`Retry_upstream`).
- R3, R5: an attempt that delivered elements uses up a retry like any other; the elements of all
  attempts are delivered as sent (`retry_attempt_with_elements`, `retry_elements_of_attempts`).
- R4: `.finished` ends it and nothing is subscribed again (`retry_finished`).
- R6, R28: the subscriber receives one object of the operator at the first handover and keeps it
  over the attempts; its texts are `Retry` and its mirror has no children
  (`retry_subscription_over_attempts`, `retry_subscription_description`).
- R7, R19: requests, `request(.none)` included, reach the current attempt as they are; the demand
  the subscriber hands back for an element is requested of the current attempt, and the attempt
  is handed back `.none` (`retry_returned_demand`, `retry_request_none`).
- R8: an element beyond the demand ended the process ("Ended the process" 2).
- R9: at a failure with retries left the upstream is subscribed to again inside the failed
  attempt's `receive(completion:)`, with no `cancel()` of that attempt (`retry_failure_order`).
- R10, R11: the next attempt is asked at its handover for the demand not yet met, requests made
  before it included (`retry_next_demand_partial`, `retry_request_before_next_subscription`).
- R12, R13: `nil` and a negative count both subscribe again after every failure; `retries` of
  `retry(-1)` reads back as `Optional(-1)` (`retry_unlimited_nil`, `retry_negative_behavior`).
- R15: the last failure is delivered inside the last attempt's `receive(completion:)`, also with
  nothing requested, and that attempt gets no `cancel()` (`retry_last_failure_without_demand`).
- R16, R17, R18: `cancel()` reaches the current attempt once; after it, and after the end,
  requests, elements, and completions reach nothing, and a subscription handed over later is
  cancelled (`retry_cancel_second_attempt`, `retry_cancel_before_next_subscription`).
- R20: before an attempt hands over, its `.finished` reaches the subscriber (even one that has no
  subscription yet), its failure subscribes again, and an element of a later attempt is
  delivered (`retry_finish_before_subscription`, `retry_second_attempt_value_before_subscription`).
- R21: a second subscription is cancelled; an earlier attempt that sends after a later one began
  is treated as the current one: its element is delivered, its `.finished` ends the stream, and
  its failure subscribes again (`retry_failed_attempt_finish`, `retry_failed_attempt_second_failure`).
- R22: calls from inside are passed on at once (`retry_request_inside_receive`).
- R23 to R26: the interactions behave as the rules above give (`retry_try_map_limited`,
  `retry_subject`, `retry_two_subscribers`, `retry_over_catch`).
- R27: `retry(n)` equals `Publishers.Retry(upstream:retries: n)`, and `Int.max` is not `nil`
  (`retry_equal_extra`).
- R29: every attempt is subscribed with that same object, which is a `Subscription`
  (`retry_upstream_subscribers_per_attempt`).
- R30: the subscriber is let go after `.finished`, after the last failure, and after `cancel()`
  (`retry_release_after_cancel`).

`assertNoFailure`:
- A1: the four properties hold what was given, unchanged (`AssertNoFailure_init_values`,
  `AssertNoFailure_prefix_unusual`).
- A2: the default `line` is the line of the method name (`assert_line_multiline`).
- A3 to A11: the subscriber receives the upstream's own subscription, and every request,
  `cancel()`, element, demand handed back, and `.finished` passes through unchanged in every
  state, before a subscription, after `cancel()`, after `.finished`, and for a second
  subscription included (`assert_subscription_identity`, `assert_second_upstream_subscription`,
  `assert_second_finish`).
- A12: a failure after `cancel()` or `.finished` ended the process ("Ended the process" 5).
- A13, A14: upstreams that cannot fail and the chains pass everything through (`assert_just_sink`,
  `assert_after_retry`).
- A15: what the upstream is subscribed with is not a `Subscription`, has its own identifier, has
  the texts `AssertNoFailure`, and its mirror has the children `file`, `line`, `prefix`
  (`assert_upstream_subscriber`).
- A16: the subscriber stays alive after `.finished` and after `cancel()` (`assert_release_after_cancel`).
- The default `file` of `assertNoFailure()` is not equal to `#file` of the calling file while
  not empty (`assert_file_default`): the simulator's default is not the probe's `#file` text.

A golden that rests on a type of another area: `Just(1).retry(1) == Just(1).retry(2)` is `true`
(`Retry_equal_documented`), because `Just` has a `retry(_:)` of its own that returns a `Just`
(R13), so that comparison is of two `Just` values. Nashi declares no `Just.retry(_:)` yet (it has
no entry in `api-docs`), so on Linux the call resolves to `Publisher.retry(_:)` and this record
fails until the area of `Just` adds it. `==` of `Publishers.Retry` itself does compare `retries`:
`nil` and `0` made with the initializer are not equal (`Retry_equal_documented`), nor are
`Int.max` and `nil` (`retry_equal_extra`).

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 30) of this area. Each public probe named below ended
the oracle host's process in every run, and the oracle keeps no record of a probe that ends, so the
call that ended it is the one its statements do not share with a probe that has a golden. The
probes were removed (PROMPT.md §7.6 step 5, RULEBOOK R64), and the probes named beside each case
have goldens and bound it. Where the log of the run carried no fatal-error line, none is described.
In every case the subscriber is the logging subscriber and the upstream and the replacement are
logging publishers (the vocabulary of "Unspecified").

1. `request(.none)` on the subscription of `catch` and of `tryCatch`.
   - Call: `request(.none)` on the subscription the subscriber received, made once. The log has no
     fatal-error line.
   - Receiver and state: the subscription of `Publishers.Catch` (closure returning `new`) and of
     `Publishers.TryCatch` (closure returning `new`, never throwing), the subscriber having
     requested `.max(1)` in `receive(subscription:)`; (a) the upstream has handed over its
     subscription, sent nothing, and not ended; (b) the upstream has failed with `.a` and the
     replacement has been subscribed to and handed over its subscription, which was asked for
     `.max(1)`.
   - Precondition: the demand passed to `request(_:)` of the subscription of a `Catch` or a
     `TryCatch` is zero, before the failure and after the replacement took over. The pages state
     none; the four recorded cases meet it and no golden contradicts it. The same call on the
     subscription of `retry` and of `assertNoFailure` has a golden (`retry_request_none`,
     `assert_request_none`), so it holds for these two operators only.
   - Bounded by: `catch_requests`, `try_catch_requests` (state (a), then limited and unlimited
     requests), `catch_request_after_switch`, `try_catch_request_after_switch` (state (b), then
     `request(.max(1))`, which reaches the replacement).
   - Removed: `catch_request_none`, `catch_request_none_after_switch`, `try_catch_request_none`,
     `try_catch_request_none_after_switch`.
2. An element of the upstream beyond the demand, for `catch`, `tryCatch`, and `retry`.
   - Call: `receive(_:)` with the element 1 (101 in the second attempt of `retry`) on the
     subscriber the operator gave the upstream. Each probe went on with `request(.max(1))`; the
     same state without the element and with that request has a golden (below), so the element is
     taken as the call that ended it. The log has no fatal-error line.
   - Receiver and state: for `up.catch { new }` and `up.tryCatch { new }`, and for `up.retry(1)`
     in its first attempt, the upstream has handed over its subscription and the subscriber has
     requested nothing; for `up.retry(1)` in its second attempt, the subscriber requested
     `.max(1)`, `up#1` sent 1 (delivered) and failed with `.a`, and `up#2` has handed over its
     subscription, which was asked for nothing.
   - Precondition: before any failure (for `retry`: in the current attempt, whose subscription was
     handed over and has not ended), the upstream sends an element while the subscriber's
     outstanding demand is zero. The pages state none; the four recorded cases meet it and no
     golden contradicts it. An element of the replacement of `catch` and `tryCatch` at zero
     demand (`catch_replacement_beyond_demand`, `try_catch_replacement_beyond_demand`) and of the
     upstream of `assertNoFailure` (`assert_upstream_beyond_demand`) is delivered and the process
     goes on, so the precondition is not one of those.
   - Bounded by: `catch_requests`, `try_catch_requests`, `retry_requests` (the same state, then
     requests and no element), `catch_returned_demand`, `try_catch_returned_demand`,
     `retry_returned_demand`, `catch_element_delivery`, `retry_element_delivery` (elements within
     the demand), and `retry_next_demand_used_up`, `retry_next_demand_never_requested` (the second
     attempt in the same state, then `request(.max(1))`, which reaches `up#2`).
   - Removed: `catch_upstream_beyond_demand`, `try_catch_upstream_beyond_demand`,
     `retry_upstream_beyond_demand`, `retry_second_attempt_beyond_demand`.
3. An element of the upstream before it handed over a subscription, for `catch`, `tryCatch`, and
   `retry`.
   - Call: `receive(_:)` with the element 1 on the subscriber the operator gave the upstream. The
     log has no fatal-error line.
   - Receiver and state: `up.catch { new }`, `up.tryCatch { new }`, and `up.retry(1)`, subscribed
     to by a subscriber that requests `.max(1)` when it gets a subscription; the upstream has been
     subscribed to once and has handed over nothing, so the subscriber has received nothing
     (`catch_first_calls_late`, `try_catch_first_calls_late`, `retry_first_calls_late`).
   - Precondition: the first upstream of the operator (for `retry`, the first attempt) sends an
     element before it handed over a subscription. The pages state none; the three recorded cases
     meet it and no golden contradicts it. The same element from the second attempt of `retry`
     (`retry_second_attempt_value_before_subscription`), from the replacement of `catch` and
     `tryCatch` (`catch_replacement_value_before_subscription`,
     `try_catch_replacement_value_before_subscription`), and from the upstream of
     `assertNoFailure` (`assert_value_before_subscription`) has a golden.
   - Bounded by: `catch_first_calls_late`, `try_catch_first_calls_late`, `retry_first_calls_late`
     (one step short, then the subscription), `catch_finish_before_subscription`,
     `catch_failure_before_subscription`, `try_catch_finish_before_subscription`,
     `try_catch_failure_before_subscription`, `try_catch_throw_before_subscription`,
     `retry_finish_before_subscription`, `retry_failure_before_subscription` (a completion instead
     of the element, in the same state).
   - Removed: `catch_value_before_subscription`, `try_catch_value_before_subscription`,
     `retry_value_before_subscription`.
4. A second failure of the upstream after the replacement took over, for `catch` and `tryCatch`.
   - Call: `receive(completion: .failure(.b))` on the subscriber the operator gave the upstream.
     The log has a fatal-error line that reports an unexpected state: a completion received
     without a subscription.
   - Receiver and state: `up.catch { new }` and `up.tryCatch { new }` (never throwing), the
     subscriber having requested `.unlimited`; the upstream failed with `.a`, the closure was
     called once, and `new` was subscribed to and handed over its subscription.
   - Precondition: the upstream sends a failure after its first failure made the closure return a
     replacement. The pages state none; the two recorded cases meet it and no golden contradicts
     it. `.finished` in the same state (`catch_upstream_finish_after_failure`,
     `try_catch_upstream_finish_after_failure`) and a second failure after the closure threw
     (`try_catch_upstream_second_failure_after_throw`) have goldens, so the precondition is of a
     failure, while a replacement is in place.
   - Bounded by: those three, and `catch_upstream_value_after_failure`,
     `try_catch_upstream_value_after_failure` (an element in the same state).
   - Removed: `catch_upstream_second_failure`, `try_catch_upstream_second_failure`.
5. A failure through `assertNoFailure` when the subscription is no longer live (A12).
   - Call: `receive(completion: .failure(.a))` on the subscriber the operator gave the upstream.
     The log has no fatal-error line.
   - Receiver and state: `up.assertNoFailure("P", file: "F.swift", line: 7)`; (a) the subscriber
     requested `.max(2)`, `up` sent 1, and the subscriber called `cancel()`; (b) the subscriber
     requested `.unlimited`, `up` sent 1 and `.finished`.
   - Precondition: the upstream sends a failure to `assertNoFailure`, whatever the state of the
     subscription (live, cancelled, or after `.finished`). The pages state it for the live
     subscription ("Documented behavior"); the two recorded cases meet it and no golden
     contradicts it.
   - Bounded by: `assert_cancel`, `assert_value_after_cancel`, `assert_finish_after_cancel` (state
     (a), then other events), `assert_cancel_after_finished`, `assert_value_after_finished`,
     `assert_second_finish` (state (b), then other events).
   - Removed: `assert_failure_after_cancel`, `assert_failure_after_finished`.

The documented end of the process, a failure of the upstream through a live subscription of
`assertNoFailure`, is not probed ("Documented behavior").

## Not probed

What the items above leave out, with the inputs that would settle each (RULEBOOK R62):

- The calls of "Ended the process" in states no probe reached: `request(.none)` on the
  subscription of `catch` or `tryCatch` after `cancel()` or after the end; an element of the
  upstream of `catch` or `tryCatch` beyond a demand that was requested and used up (requested
  `.max(1)`, `up` sends 1 and then 2); a second failure of the upstream of `catch` while the
  replacement has not yet handed over its subscription. Inputs: the probes of C19, C8, and C14
  with those states.

- The fatal error of `assertNoFailure` itself: that a failure through a live subscription stops
  the process, and the text of the message (the place of `prefix`, `file`, and `line` in it, the
  separators, how the error is rendered). The process ends, so there is no record; the pages say
  only that the message begins with `prefix` and uses `file` and `line`. Inputs: `up` sends
  `.failure(.a)` through `assertNoFailure("P", file: "F.swift", line: 7)` with the host capturing
  the standard error of the process, which the oracle does not record.
- Whether the fatal error depends on the build configuration; the two pages disagree and the
  operator's page is taken ("Decisions taken from the pages"). Inputs: the same failure in a
  release build of the probe host.
- A failure through `assertNoFailure` before the upstream handed over a subscription, and a
  failure sent from inside the subscriber's `receive(_:)`. Inputs: A10 with `.failure(.a)`.
- Elements, ends, requests, and cancellations from more than one thread at a time. Every item is
  stated for one thread. Inputs: C6 and R9 with the failure and a `request(_:)` sent from two
  queues.
- Demands near `Int.max` and their sums. Inputs: C7 and R10 with `request(.max(Int.max - 1))`
  twice before the failure.
- `retry` without limit over an upstream that fails as soon as it is subscribed to
  (`Publishers.Retry(upstream: Fail(...), retries: nil)`): by [Retry] it never ends, so nothing
  can be recorded. The same for a negative count until R13 has shown what it means.
- How deep the calls nest when a synchronous upstream is retried many times (`retry(10000)` over
  the chain of R23): a matter of the stack. Inputs: R23 with a count of ten thousand.
- An upstream or a replacement that delivers on a scheduler (`Combine/Schedulers`,
  `Combine/Timing`) or from `URLSession`, as the example of [retry] does; it depends on the
  network and on timing.
- The values of `description`, the mirror, and the playground description of the four
  structures themselves; no page lists such a conformance for them.
- The text of `file` of `assertNoFailure()` with the default argument: it may be an absolute
  path. Only its equality with `#file` of the same source file is asked ("Documented behavior").
- A closure of `catch` or `tryCatch` that calls back into the operator: one that subscribes a
  second subscriber to the same `Catch` publisher, or cancels the subscriber's subscription
  before it returns. Inputs: C6 with a closure that calls `cancel()` on the subscription the
  subscriber kept.
- More than two replacements in a chain and more than three attempts of a retry with elements in
  each. Inputs: C24 with four `catch` in a row; R5 with `retry(5)`.

Choices the implementation makes where no golden decides (RULEBOOK R62), each with the inputs
that would settle it:
- The default `file` of `assertNoFailure()` is declared as `#filePath`, the full path of the
  calling file, since the simulator's default is not the `#file` text of a Swift 6 probe
  (`assert_file_default`). Inputs: compare the default with `#filePath` and with `#fileID` of the
  same file, recording only the booleans.
- The trap of "Ended the process" 4 is taken for every failure of the upstream after the closure
  returned a replacement, also after `cancel()` or after the replacement ended. Inputs: the probe
  of C14 with a second failure after `cancel()`, and after the replacement's `.finished`.
- `retry` has one subscriber for all attempts and cannot tell which attempt sent an element, so
  the trap of "Ended the process" 2 is taken for an element at zero demand while any attempt's
  subscription is held, also one from an earlier attempt (R21). Inputs: R21 with `up#1` sending
  an element after `up#2` handed over a subscription that was asked for nothing.
- A negative count never runs out and is not decremented, so no count wraps; `nil` likewise.
- The message of the fatal error of `assertNoFailure` is `prefix` followed by the failure as
  `String(describing:)` gives it, raised with `file` and `line`.

## Public probes of each item

Written by the probe author from the items above; the ids are under `Combine/ErrorHandling/`
in `conformance/probes/`. Each line names the public probes whose records settle the item.

- C1: `catch_make_subscribes_nothing`, `Catch_upstream_operator`, `Catch_upstream_init`, `Catch_upstream_chain`, `Catch_handler_operator`, `Catch_handler_init`, `Catch_handler_each_call`
- C2: `catch_first_calls`, `catch_first_calls_late`
- C3: `catch_requests`, `catch_request_before_upstream_subscription`
- C4: `catch_returned_demand`
- C5: `catch_element_delivery`
- C6: `catch_failure_order`
- C7: `catch_replacement_demand_partial`, `catch_replacement_demand_unlimited`, `catch_replacement_demand_used_up`, `catch_replacement_demand_never_requested`
- C8: `catch_replacement_beyond_demand`; (a) under "Ended the process" 2
- C9: `catch_replacement_values`
- C10: `catch_replacement_failure`, `catch_replacement_failure_other_type`
- C11: `catch_replacement_just`, `catch_replacement_sequence_partial`, `catch_replacement_empty`, `catch_replacement_fail`
- C12: `catch_request_before_replacement_subscription`
- C13: `catch_failure_before_elements`, `catch_failure_without_demand`
- C14: `catch_upstream_value_after_failure`, `catch_upstream_finish_after_failure`; the second failure under "Ended the process" 4
- C15: `catch_cancel`, `catch_value_after_cancel`, `catch_finish_after_cancel`, `catch_failure_after_cancel`
- C16: `catch_cancel_after_switch`, `catch_replacement_value_after_cancel`, `catch_replacement_finish_after_cancel`
- C17: `catch_cancel_before_replacement_subscription`, `catch_replacement_value_cancelled_before_subscription`
- C18: `catch_cancel_after_upstream_finished`, `catch_cancel_after_replacement_finished`, `catch_cancel_after_replacement_failure`
- C19: `catch_request_after_switch`, `catch_requests`; `request(.none)` under "Ended the process" 1
- C20: `catch_finish_before_subscription`, `catch_failure_before_subscription`, `catch_replacement_value_before_subscription`, `catch_replacement_finish_before_subscription`, `catch_replacement_failure_before_subscription`; (a) under "Ended the process" 3
- C21: `catch_second_upstream_subscription`, `catch_second_replacement_subscription`
- C22: `catch_request_inside_receive`, `catch_request_inside_receive_after_switch`, `catch_cancel_inside_receive_then_failure`
- C23: `catch_two_subscribers`
- C24: `catch_replacement_returns_upstream`, `catch_chain`
- C25: `catch_fail_just`, `catch_subjects`, `catch_try_map_map_error`, `catch_replace_error`
- C26: `catch_subscription_identity`, `catch_subscription_description`, `catch_subscription_at_switch`, `catch_subscription_description_after_switch`
- C27: `catch_upstream_subscriber`, `catch_replacement_subscriber`
- C28: `catch_release_after_finished`, `catch_release_after_cancel`, `catch_release_after_replacement_failure`, `catch_release_after_replacement_finished`
- T1: `try_catch_make_subscribes_nothing`, `TryCatch_upstream_operator`, `TryCatch_upstream_init`, `TryCatch_upstream_chain`, `TryCatch_handler_returns`, `TryCatch_handler_throws`, `TryCatch_handler_init`
- T2: `try_catch_first_calls`, `try_catch_first_calls_late`, `try_catch_requests`, `try_catch_request_before_upstream_subscription`, `try_catch_returned_demand`, `try_catch_element_delivery`
- T3: `try_catch_failure_order`, `try_catch_failure_before_elements`, `try_catch_failure_without_demand`
- T4: `try_catch_throw_order`, `try_catch_throw_without_demand`
- T5: `try_catch_rethrow`, `try_catch_throw_other_type`
- T6: `try_catch_replacement_demand_partial`, `try_catch_replacement_demand_unlimited`, `try_catch_replacement_demand_used_up`, `try_catch_replacement_demand_never_requested`
- T7: `try_catch_replacement_values`, `try_catch_replacement_failure`, `try_catch_replacement_failure_other_type`
- T8: `try_catch_replacement_beyond_demand`; the upstream's element under "Ended the process" 2
- T9: `try_catch_replacement_just`, `try_catch_replacement_sequence_partial`, `try_catch_replacement_empty`, `try_catch_replacement_fail`, `try_catch_request_before_replacement_subscription`
- T10: `try_catch_upstream_value_after_failure`, `try_catch_upstream_finish_after_failure`, `try_catch_upstream_value_after_throw`, `try_catch_upstream_finish_after_throw`, `try_catch_upstream_second_failure_after_throw`; (a) the second failure under "Ended the process" 4
- T11: `try_catch_cancel`, `try_catch_value_after_cancel`, `try_catch_finish_after_cancel`, `try_catch_failure_after_cancel`, `try_catch_cancel_after_switch`, `try_catch_replacement_value_after_cancel`, `try_catch_replacement_finish_after_cancel`, `try_catch_cancel_before_replacement_subscription`, `try_catch_replacement_value_cancelled_before_subscription`, `try_catch_cancel_after_upstream_finished`, `try_catch_cancel_after_replacement_finished`, `try_catch_cancel_after_replacement_failure`, `try_catch_cancel_after_throw`
- T12: `try_catch_request_after_switch`, `try_catch_requests`; `request(.none)` under "Ended the process" 1
- T13: `try_catch_finish_before_subscription`, `try_catch_second_upstream_subscription`, `try_catch_request_inside_receive`, `try_catch_failure_before_subscription`, `try_catch_replacement_value_before_subscription`, `try_catch_replacement_finish_before_subscription`, `try_catch_replacement_failure_before_subscription`, `try_catch_second_replacement_subscription`, `try_catch_request_inside_receive_after_switch`, `try_catch_cancel_inside_receive_then_failure`, `try_catch_throw_before_subscription`; the element before the subscription under "Ended the process" 3
- T14: `try_catch_two_subscribers`
- T15: `try_catch_doc_example_throwing`, `try_catch_then_catch`, `try_catch_map_error`, `try_catch_fail_empty`, `try_catch_never_failing_upstream`
- T16: `try_catch_release_after_finished`, `try_catch_release_after_cancel`, `try_catch_subscription_identity`, `try_catch_subscription_description`, `try_catch_upstream_subscriber`, `try_catch_release_after_replacement_failure`, `try_catch_release_after_replacement_finished`, `try_catch_subscription_at_switch`, `try_catch_subscription_description_after_switch`, `try_catch_replacement_subscriber`, `try_catch_release_after_throw`
- R1: `retry_count_0`, `retry_count_1`, `retry_count_2`, `retry_count_3`, `retry_count_init`
- R2: `Retry_upstream`
- R3: `retry_attempt_with_elements`
- R4: `retry_finished`, `retry_finish_second_attempt`, `retry_failure_after_finished`
- R5: `retry_elements_of_attempts`
- R6: `retry_first_calls`, `retry_first_calls_late`, `retry_subscription_over_attempts`
- R7: `retry_requests`, `retry_request_before_upstream_subscription`, `retry_returned_demand`, `retry_element_delivery`
- R8: `retry_requests`, `retry_next_demand_used_up`; the elements under "Ended the process" 2
- R9: `retry_failure_order`
- R10: `retry_next_demand_partial`, `retry_next_demand_unlimited`, `retry_next_demand_used_up`, `retry_next_demand_never_requested`
- R11: `retry_request_before_next_subscription`
- R12: `retry_unlimited_nil`
- R13: `retry_negative_operator_make`, `retry_negative_init_make`, `retry_negative_behavior`
- R14: `retry_count_init_zero`, `retry_large_count`
- R15: `retry_last_failure_order`, `retry_last_failure_without_demand`
- R16: `retry_cancel`, `retry_value_after_cancel`, `retry_finish_after_cancel`, `retry_cancel_second_attempt`, `retry_failure_after_cancel`
- R17: `retry_cancel_before_next_subscription`, `retry_value_cancelled_before_next_subscription`
- R18: `retry_cancel_after_finished`, `retry_cancel_after_last_failure`
- R19: `retry_request_none`
- R20: `retry_finish_before_subscription`, `retry_failure_before_subscription`, `retry_second_attempt_value_before_subscription`, `retry_second_attempt_finish_before_subscription`, `retry_second_attempt_failure_before_subscription`; (a) for `up#1` under "Ended the process" 3
- R21: `retry_second_upstream_subscription`, `retry_failed_attempt_value`, `retry_failed_attempt_finish`, `retry_failed_attempt_second_failure`
- R22: `retry_request_inside_receive`, `retry_cancel_inside_receive_then_failure`, `retry_request_inside_receive_second_attempt`
- R23: `retry_fail_count`, `retry_try_map_sink`, `retry_try_map_limited`
- R24: `retry_subject`
- R25: `retry_two_subscribers`
- R26: `retry_then_catch`, `retry_over_catch`, `retry_replace_error`, `retry_over_throwing_try_catch`
- R27: `retry_equal_extra`
- R28: `retry_subscription_identity`, `retry_subscription_description`, `retry_subscription_over_attempts`, `retry_subscription_description_second_attempt`, `retry_subscription_description_after_end`
- R29: `retry_upstream_subscriber`, `retry_upstream_subscribers_per_attempt`
- R30: `retry_release_after_finished`, `retry_release_after_cancel`, `retry_release_after_last_failure`
- A1: `AssertNoFailure_init_values`, `assert_make_subscribes_nothing`, `AssertNoFailure_prefix_unusual`, `AssertNoFailure_line_bounds`, `AssertNoFailure_file_empty`, `AssertNoFailure_upstream_operator`
- A2: `assert_line_multiline`
- A3: `assert_first_calls`, `assert_first_calls_late`
- A4: `assert_requests`, `assert_request_before_upstream_subscription`, `assert_returned_demand`, `assert_element_delivery`
- A5: `assert_upstream_beyond_demand`
- A6: `assert_finished`, `assert_finish_without_demand`
- A7: `assert_cancel`, `assert_value_after_cancel`, `assert_finish_after_cancel`
- A8: `assert_cancel_after_finished`, `assert_value_after_finished`, `assert_second_finish`
- A9: `assert_request_none`
- A10: `assert_value_before_subscription`, `assert_finish_before_subscription`
- A11: `assert_second_upstream_subscription`
- A12: under "Ended the process" 5, bounded by `assert_cancel`, `assert_cancel_after_finished`
- A13: `assert_just_sink`, `assert_sequence_sink`, `assert_never_subject`, `assert_error_subject_finished`
- A14: `assert_two_subscribers`, `assert_after_catch`, `assert_after_retry`, `assert_after_replace_error`, `assert_set_failure_type`, `assert_map`
- A15: `assert_subscription_identity`, `assert_subscription_description`, `assert_upstream_subscriber`
- A16: `assert_release_after_finished`, `assert_release_after_cancel`
- Documented behavior: `catch_doc_example`, `catch_no_failure`, `catch_values_then_replacement`, `catch_never_type`, `try_catch_doc_example`, `try_catch_values_then_replacement`, `try_catch_throws`, `Retry_equal_documented`, `Retry_equal_sequence`, `Retry_retries_values`, `assert_doc_example`, `assert_passes_elements`, `assert_operator_values`, `assert_prefix_default`, `assert_line_default`, `assert_file_default`
