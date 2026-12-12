<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/ErrorHandling

Spec memo for the four operators of `Publisher` that act on a failure of the upstream
(`catch(_:)`, `tryCatch(_:)`, `retry(_:)`, `assertNoFailure(_:file:line:)`) and the four publishers
they return (`Publishers.Catch`, `Publishers.TryCatch`, `Publishers.Retry`,
`Publishers.AssertNoFailure`), and for the one member of these names that a concrete publisher has
a page of its own for in this module and no other area holds: `retry(_:)` of `Just`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of
the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
states the inputs that make the open answers differ and the value that tells them apart.

An earlier run of the area (cycle 30) was sent back and reverted together with its probes. The
goldens in the tree are those of the oracle run of cycle 31; what they answer of the Unspecified
items is under "Answered by the oracle run", and the calls that ended the process under "Ended the
process".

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
| [JustOps] | https://developer.apple.com/documentation/combine/just-publisher-operators (the list "Handling errors" of the operators `Just` declares for itself, which names `retry(_:)` alone) |
| [Just.retry] | https://developer.apple.com/documentation/combine/just/retry(_:) |
| [SeqOps] | https://developer.apple.com/documentation/combine/publishers-sequence-publisher-operators (the operators `Publishers.Sequence` declares for itself; none of the four names is among them) |

Which concrete publishers have a member of one of the four names with a page of its own was
looked up on the type pages of `Just`, `Fail`, `Empty`, `Record`, `Publishers.Sequence`,
`Deferred`, `Future`, `AnyPublisher`, `PassthroughSubject`, `CurrentValueSubject`,
`Optional.Publisher`, and `Result.Publisher`, and on the two operator lists above. Three have one,
and each is `retry(_:)`: `Just` ([Just.retry]), `Optional.Publisher`, and `Result.Publisher`. The
requests for `just/catch(_:)`, `just/trycatch(_:)`, `just/assertnofailure(_:file:line:)`, and
`publishers/sequence/retry(_:)` answered 404.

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

- In: the 41 entries `api-docs/Combine.json` lists under the area `Combine/ErrorHandling`:
  `Just.retry(_:)`; the 4 operators of `Publisher`; the 4 structures; their 4 conformances to
  `Publisher`; the 8 type aliases `Output` and `Failure`; 4 initializers; 9 properties (`upstream`
  of each, `handler` of `Catch` and of `TryCatch`, `retries` of `Retry`, and `prefix`, `file`,
  `line` of `AssertNoFailure`); the 4 `receive(subscriber:)` that `Publisher` requires (recorded
  with `requirementOf` and the protocol's page); and, for `Retry` alone, the conformance to
  `Equatable` and its operator `==`.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- `Publishers.Retry` is `Equatable` when its upstream is. `Catch`, `TryCatch`, and
  `AssertNoFailure` list no conformance other than `Publisher`; in particular none of the three is
  `Equatable`, whatever the upstream.
- Out: `replaceError(with:)` (`Combine/Filtering`) and `mapError(_:)` (`Combine/Mapping`), which
  [Publisher] lists elsewhere; `retry(_:)` of `Optional.Publisher` and of `Result.Publisher`
  (`Combine/Sequence`), which return those publishers and not `Publishers.Retry` and are entries
  and declarations of that area already; the other operators [JustOps] lists for `Just`, which are
  entries of the areas of those operators; the scheduler-based operators. No other concrete
  publisher has a member of one of the four names (see "Sources").

### The declarations

| Page | Declaration, in short | Result type |
|---|---|---|
| [catch] | `catch` (written with backticks in a declaration) with one unlabelled, escaping closure from the failure of the receiver to `P`; `P` is a publisher whose output is the output of the receiver | `Publishers.Catch<Self, P>` |
| [tryCatch] | `tryCatch` with the same closure, which may throw; the same constraints | `Publishers.TryCatch<Self, P>` |
| [retry] | `retry` with one unlabelled `Int`, named `retries` inside | `Publishers.Retry<Self>` |
| [assert] | `assertNoFailure` with an unlabelled `String` named `prefix` (default: the empty string), `file:` of type `StaticString` (default: `#file`), and `line:` of type `UInt` (default: `#line`) | `Publishers.AssertNoFailure<Self>` |
| [Just.retry] | `retry` of `Just`, with one unlabelled `Int`, named `times` inside; no constraint on `Output` | `Just<Output>` |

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
- Which `retry(_:)` a call names depends on the static type of the receiver. On a receiver of the
  type `Just<T>`, `Optional<T>.Publisher`, or `Result<T, E>.Publisher`, `retry(n)` is the member of
  that type and its result has the type of the receiver: a result annotated with that type
  builds, and no `Publishers.Retry` is made. A
  `Publishers.Retry` over one of the three is made by the initializer
  (`Publishers.Retry(upstream: Just(1), retries: 1)`), or by giving the call the result type
  (`let r: Publishers.Retry<Just<Int>> = Just(1).retry(1)`), which leaves only the operator of
  `Publisher` to choose. On every other receiver (a sequence publisher such as `[1, 2].publisher`,
  `Fail`, `Empty`, `Record`, a subject, a publisher of the probe, the result of another operator
  that is not one of the three types) `retry(n)` is the operator of `Publisher` and gives
  `Publishers.Retry<Receiver>`.
- For that reason, whatever is to observe `Publishers.Retry` (its properties, its `==`, its
  events) with an upstream that is `Equatable` takes as the receiver of the operator a sequence
  publisher, a `Fail`, or an `Empty`, never a `Just`, an `Optional.Publisher`, or a
  `Result.Publisher`; and it states the type of the result in a type annotation, so that a wrong
  overload does not build instead of being recorded.
- `catch`, `tryCatch`, and `assertNoFailure` have no such member on any concrete publisher: on a
  `Just` they are the operators of `Publisher` and give `Publishers.Catch<Just<T>, P>`,
  `Publishers.TryCatch<Just<T>, P>`, and `Publishers.AssertNoFailure<Just<T>>`.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `api-docs` records the name of the first operator as `Publisher.catch(_:)` and its declaration
  with the backticks the page shows.
- `Just.retry(_:)` is an entry and a declaration of this area: [JustOps] lists it under "Handling
  errors", the heading [Publisher] gives the four operators, and no other area holds it. Its page
  has a declaration and nothing else: no summary, no description of the parameter, no discussion.
  Nothing is therefore taken as documented of it beyond its types, and nothing said of
  `Publishers.Retry` is carried over to it; everything else is asked under "retry of Just".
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
- Precondition for the implementation (stated by the pages, so not a case of R64 of
  `.claude/agents/nashi-probe-author.md`): the upstream of a live subscription delivers `.failure`.
  No probe sends a failure through `assertNoFailure` while its subscription is live: the pages say
  the process stops, so such a probe could have no golden.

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
  `Optional(0)`; of `Publishers.Retry(upstream: p, retries: nil)` it is `nil` (`p` is not a
  `Just`, an `Optional.Publisher`, or a `Result.Publisher`; see "The declarations").
- `==` of `Retry`, compared between two values whose type is annotated as
  `Publishers.Retry<U>` with `U` `Equatable`. With the operator over a sequence publisher
  (`[1, 2].publisher.retry(n)`), a `Fail`, or an `Empty`, and with the initializer over any
  `Equatable` upstream, a `Just` included: equal upstreams and equal `retries` give `true`; equal
  upstreams with the two different non-nil counts 1 and 2 give `false` (also 0 and 1, and 3 and
  `Int.max`); different upstreams with equal `retries` give `false`; `nil` and `nil` over equal
  upstreams give `true`; `nil` and `Optional(0)` give `false`. `!=` gives the opposite in each
  case. `Just(1).retry(1) == Just(1).retry(2)` without an annotation compares two `Just<Int>` and
  says nothing of `Publishers.Retry`; it belongs to J3.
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
  from `#file` in the same file: equal by the reading of the declaration (record the comparison
  only; never the text, which may be an absolute path). The oracle run contradicts it: the
  comparison is false (`assert_no_failure_default_file`, "Answered by the oracle run").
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
- R65 of `.claude/agents/nashi-probe-author.md`: an item with two subscribers gives each its own log
  and key, and none uses two subscribers of one subject where the order between them could show.

A constraint on every probe of `retry`: an upstream that fails again as soon as it is subscribed
to (a `Fail`, a subject that has already failed, a sequence through a throwing `tryMap`) is used
only with a small, non-negative count (at most 3). With `retries` of `nil`, a negative count, or
a count whose meaning is the question (R12, R13), the upstream is a logging publisher that fails
only when the probe says so, and the probe sends a bounded number of failures; otherwise an
answer of "without limit" would never return.

The pages do not say that the process survives the following, and R64 of
`.claude/agents/nashi-probe-author.md` applies to any of them that ends the oracle host's process.
Earlier runs recorded that `request(.none)` ended the process on the subscriptions of `flatMap`,
`switchToLatest`, and `Just`, that an element beyond the demand and a completion before a
subscription ended it for `switchToLatest`, and that a limited request ended it for a `collect` with
a negative count; before the oracle run none of these was known of the four operators here (what the
run showed is under "Ended the process"). The calls: `request(.none)` through the subscription the
subscriber received (C19, T12, R19, A9); an element the subscriber has no outstanding demand for
(C8, R8, A5); an element or a completion from a publisher that has not handed over a subscription, a
second subscription, or an event after an end (C20, C21, R20, R21, A10, A11); a negative count of
`retry` (R13); a failure sent through `assertNoFailure` after `cancel()` or after `.finished` (A12);
a call back into the operator from inside the subscriber or the closure (C22, R22). Each such call
is the last step of whatever observes it, is made once, and is the only such call there; each item
names the nearest inputs the pages or other items cover, which bound it.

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
  precondition. Bounded by `retry(0)` (R1) and by `nil` (R12).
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
  the probe that logs subscriptions; the operator is not called on a `Just`, whose own
  `retry(_:)` would answer). And through the annotated call on a `Just`
  (`let a: Publishers.Retry<Just<Int>> = Just(1).retry(1)`, the same with 2, and
  `Publishers.Retry(upstream: Just(1), retries: 1)`): the first and the third are equal, the
  first and the second are not.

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

### retry of Just

[Just.retry] gives the declaration only. The receiver is a `Just<Int>` (a `Just<String>` where
an item says so), the result is annotated as `Just<Int>` in every item, so that the member of
`Just` is the one called, and the subscriber is a sink unless the item names a logging
subscriber. A `Just` cannot fail, so no item can make it fail; what is open is what the result
is and whether `times` has any effect.

- J1. What a subscriber of `Just(7).retry(n)` receives, for `n` of 0, 1, and 3: the one element 7
  and `.finished`, once, or anything else (the element more than once, no end). The record is the
  list of values and the completion for each `n`.
- J2. What the result holds: `output` of `Just(7).retry(3)` is 7 or not; and whether the result is
  equal to the receiver (`Just(7).retry(3) == Just(7)`).
- J3. Whether `times` is kept in the result in a way `==` shows: `Just(1).retry(1) ==
  Just(1).retry(2)`, both sides annotated as `Just<Int>`: `true` if the result is the receiver's
  value whatever the count, `false` if the count is part of it. With it `Just(1).retry(1) ==
  Just(2).retry(1)`, which is `false` if the element is compared. `==` of `Just` itself is in
  `docs/spec/Combine/Sink.md`.
- J4. The boundaries of `times`: 0, `Int.max`, and a negative count (`-1`, `Int.min`). Whether
  the call returns, and then `output` and what a sink receives. The page states no precondition
  and does not say the process survives a negative count; each negative count is the last step of
  what observes it and the only such call there, with the record of the count 0 taken before it.
  Bounded by 0 and 1 (J1). Whether the standard library or the publisher refuses a negative count
  is also listed, for the two `retry(_:)` of `Combine/Sequence`, in "Not probed" of
  `docs/spec/Combine/Sequence.md`.
- J5. The events of the result with a logging subscriber: whether it receives its subscription
  inside `receive(subscriber:)`, nothing before a request, the element and `.finished` inside
  `request(.max(1))`, and nothing after `cancel()` before a request: the same sequence as for
  the receiver itself (a second logging subscriber on `Just(7)`, with its own log), or a
  different one. The subscription's `description`, custom mirror, and playground description,
  compared with those of the receiver's subscription.
- J6. Interaction: `Just(7).retry(2)` followed by `map`, by `catch` with `Just(0)` after
  `setFailureType(to:)`, and by `assertNoFailure()`, each with a sink: the values and the
  completion. And the annotated operator of `Publisher` over the same receiver
  (`let r: Publishers.Retry<Just<Int>> = Just(7).retry(2)`) with a sink: the same values and
  completion as J1, through the other overload; `r.upstream == Just(7)` and `r.retries`.
- J7. `Just("a").retry(1)` annotated as `Just<String>`, and `Just(Optional<Int>.none).retry(1)`
  annotated as `Just<Int?>`: the element a sink receives (a string; `nil` recorded as null), so
  that the member is shown not to depend on the output type.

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

## Answered by the oracle run

Source: the public goldens of the oracle run of 2026-11-28 (cycle 31). Each line names the probe
whose golden shows the answer; the implementation follows these.

catch and tryCatch (C1 to C28, T1 to T16; every `catch_X` and `try_catch_X` golden with the same
`X` agrees, so one name stands for both)
- One object of the operator is the subscription the subscriber receives; what is subscribed to the
  upstream and to the replacement are not subscriptions, and both have its `combineIdentifier`
  (`catch_inner_subscribers`). All three have the text `Catch` (`TryCatch`), a custom mirror with
  the children `downstream` and `demand` and no display style, and the same playground text
  (`catch_subscription_description`, `try_catch_subscription_description`). The subscriber
  receives no new subscription at the switch (`catch_subscription_identity`).
- The subscriber receives its subscription when the upstream hands its own over, not before
  (`catch_first_calls_late_handover`); each request reaches the current publisher as it is
  (`catch_requests`); the demand the subscriber returns from `receive(_:)` is handed back to the
  sender (`catch_returned_demand`, `catch_replacement_elements`); elements are delivered inside the
  sender's `receive(_:)` (`catch_delivery_inside_receive`).
- At a failure of the upstream the closure is called inside its `receive(completion:)` and the
  replacement is subscribed to before that returns; the ended upstream receives no `cancel()`
  (`catch_failure_order`). When the replacement hands over its subscription it is asked, inside
  that call, for the demand still outstanding, and for nothing when none is
  (`catch_replacement_demand_max3`, `_unlimited`, `_used_up`, `_none`); a request made before the
  handover is added to it (`catch_request_before_replacement_subscription`). A replacement that
  delivers during its subscription does so inside the upstream's `receive(completion:)`
  (`catch_replacement_just`, `_empty`, `_fail`, `_sequence_partial_demand`).
- A closure that throws ends the subscriber with the thrown error inside the upstream's
  `receive(completion:)`, also with nothing requested, and the upstream receives no `cancel()`
  (`try_catch_throw_order`, `try_catch_throw_without_demand`).
- Elements are delivered in every state: after `cancel()` (`catch_cancel_then_value`), from the
  upstream after its failure (`catch_upstream_value_after_failure`, `try_catch_value_after_throw`),
  from the replacement beyond the demand (`catch_replacement_beyond_demand`) and before its
  handover (`catch_replacement_value_before_subscription`). A completion reaches the subscriber
  only from the publisher that is current and handed over: completions before a handover, after
  `cancel()`, of the upstream after its failure, and after the closure threw are ignored, and an
  upstream that fails before it handed over a subscription does not call the closure
  (`catch_upstream_failure_before_subscription`, `catch_replacement_finished_before_subscription`,
  `catch_cancel_then_failure`, `catch_cancel_after_replacement`,
  `catch_upstream_finished_after_failure`, `try_catch_second_failure_after_throw`).
- `cancel()` reaches the current subscription once; a second `cancel()` and later requests reach
  nothing (`catch_cancel_before_failure`, `catch_cancel_after_replacement`). Between the failure
  and the replacement's handover `cancel()` does nothing: the replacement is still asked for the
  outstanding demand and its elements arrive (`catch_cancel_before_replacement_subscription`). After
  the end nothing reaches either subscription (`catch_cancel_after_replacement_finished`).
- A second subscription of the upstream or the replacement is cancelled and not passed on
  (`catch_upstream_second_subscription`, `catch_replacement_second_subscription`).
- The subscriber stays referenced after `.finished`, a failure, and `cancel()`
  (`catch_release_after_finished`, `_after_cancel`, `_after_replacement_failure`).

retry (R1 to R30)
- `retry(n)` with `n` at least zero subscribes `n + 1` times to an upstream that fails every time,
  and the subscriber receives the last failure (`retry_count_0` to `retry_count_3`,
  `retry_count_init`, `retry_zero_init`); attempts that delivered elements use up a retry as well
  (`retry_elements_use_up_retry`). A negative count, through the operator or the initializer, never
  runs out: four failures give five subscriptions (`retry_negative_operator_failures`,
  `retry_negative_init_failures`); `retries` reads back the count given
  (`Retry_negative_retries_value`).
- One object of the operator is what every attempt is subscribed to and the subscription the
  subscriber receives, once over all attempts; it is a subscription, its text is `Retry`, its
  custom mirror has no children and no display style (`retry_inner_subscribers`,
  `retry_subscription_identity`, `retry_subscription_description`, `retry_subscription_once`).
- At a failure with retries left the upstream is subscribed to again inside the failed attempt's
  `receive(completion:)`, without a `cancel()` of that attempt; the next attempt is asked, inside
  its handover, for the demand still outstanding, and for nothing when none is
  (`retry_failure_order`, `retry_next_demand_max3`, `_unlimited`, `_used_up`, `_none`). A failure
  before a handover also subscribes again (`retry_failure_before_subscription`).
- Requests reach the current attempt as they are, `request(.none)` included (`retry_requests`,
  `retry_request_none`). The demand the subscriber returns from `receive(_:)` is sent as a request
  to the current attempt, and the sender is handed back `.max(0)` (`retry_returned_demand`).
- Any completion of any attempt, also of a failed one, counts while the stream is live: `.finished`
  of the old attempt ends the stream, a second failure of it uses up a retry
  (`retry_old_attempt_finished`, `retry_old_attempt_failure`); an element of the old attempt is
  delivered (`retry_old_attempt_value`). A `.finished` before any handover reaches the subscriber,
  which then has no subscription (`retry_finished_before_subscription`).
- After `cancel()` or the end, elements and completions are dropped, a subscription handed over is
  cancelled, and requests and a second `cancel()` reach nothing (`retry_cancel_then_value`,
  `retry_cancel_then_failure`, `retry_cancel_before_next_subscription`, `retry_cancel_first_attempt`,
  `retry_cancel_after_finished`). A second subscription during one attempt is cancelled
  (`retry_second_handover`). The subscriber is released after `.finished`, the last failure, and
  `cancel()` (`retry_release_after_finished`, `_after_last_failure`, `_after_cancel`).

retry of Just (J1 to J7)
- `Just.retry(_:)` returns the receiver unchanged for every count, negative ones included: the
  same element and end, `==` true whatever the counts, and the same events and subscription as the
  receiver (`just_retry_values`, `just_retry_equal_counts`, `just_retry_negative_one`,
  `just_retry_int_min`, `just_retry_events_logging`). The subscription of `Just` has a custom
  mirror with one unlabelled child (`just_retry_subscription_description`).

assertNoFailure (A1 to A16)
- The subscriber receives the upstream's own subscription, and every second subscription the
  upstream hands over (`assert_no_failure_subscription_description`,
  `assert_no_failure_second_subscription`); what is subscribed to the upstream is not a
  subscription, has the text `AssertNoFailure` and a custom mirror with the children `file`,
  `line`, `prefix` (`assert_no_failure_inner_subscriber`). Elements, `.finished`, requests,
  `cancel()`, and returned demand pass through unchanged in every state, `request(.none)` and
  elements beyond the demand included (`assert_no_failure_after_finished`,
  `assert_no_failure_events_after_cancel`, `assert_no_failure_beyond_demand`,
  `assert_no_failure_returned_demand`). The subscriber stays referenced
  (`assert_no_failure_release_after_cancel`, `_after_finished`).
- `file` of `assertNoFailure()` differs, as text, from `#file` of the probe's source file
  (`assert_no_failure_default_file`): the probe is Swift 6, where `#file` is the file's ID, and the
  default of the declaration is read as Swift 5 reads `#file`, the path of the file
  (`#filePath`). `line` is the line of the call, and with the call written over several lines the
  line of the method name (`assert_no_failure_default_line`, `assert_no_failure_line_multiline`).

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 31) of this area. Each public probe below ended the
oracle host's process; the oracle keeps no record of a probe that ends, so the call that ended it
is the one its prefix does not share with a probe that has a golden. The probes were removed, and
the probes named beside each case bound it (R64 of `.claude/agents/nashi-probe-author.md`).
"Outstanding demand" is as defined under "Unspecified" (requested plus returned from `receive(_:)`,
less delivered).

- catch and tryCatch, `request(.none)`: the subscriber of `up.catch(...)` or `up.tryCatch(...)`
  (a logging upstream that handed over its subscription), having requested `.max(1)`, calls
  `request(.none)` on the subscription it received, (a) after `up` sent 1 and before any failure
  and (b) after `up` failed with no element and the replacement handed over its subscription
  (probes `catch_request_none_before_failure`, `catch_request_none_after_replacement`,
  `try_catch_request_none_before_failure`, `try_catch_request_none_after_replacement`, removed).
  Precondition: the demand passed to `request(_:)` of the subscription of `Catch` or `TryCatch`
  is zero, in either state. Bounded by `catch_requests` and `try_catch_requests` (requests of
  `.max(2)`, `.max(1)`, `.unlimited` before any failure), `catch_returned_demand` and
  `try_catch_returned_demand` (a state like (a), requested `.max(1)` and `up` sends 1, without the request), and
  `catch_replacement_demand_used_up` and `try_catch_replacement_demand_used_up` (after the
  switch, `request(.max(1))` reaches the replacement). The same call survives on the
  subscriptions of `retry` and `assertNoFailure`: `retry_request_none` and
  `assert_no_failure_request_none` pass `.max(0)` on to the upstream.
- catch and tryCatch, an element of the upstream without demand: (a) the subscriber requested
  nothing and `up`, which handed over its subscription, sends 1 (probes
  `catch_upstream_beyond_demand` and `try_catch_upstream_beyond_demand`, removed; each sent
  `request(.max(1))` after the element, and that request without the element survives in
  `catch_requests` and `try_catch_requests`, so the element is taken as the call that ended it);
  (b) `up` has not handed over a subscription, so the subscriber has none and has requested
  nothing, and sends 1 (probes `catch_upstream_value_before_subscription` and
  `try_catch_upstream_value_before_subscription`, removed). Precondition: the upstream sends an
  element, before any failure of it and before `cancel()`, while the subscriber's outstanding
  demand is zero. Bounded by `catch_first_calls` and `try_catch_first_calls` (the state of (a)
  without the element), `catch_returned_demand` and `try_catch_returned_demand` (elements within
  the demand), `catch_upstream_finished_before_subscription`,
  `catch_upstream_failure_before_subscription`, `try_catch_upstream_finished_before_subscription`,
  `try_catch_upstream_failure_before_subscription_returning`, and
  `try_catch_upstream_failure_before_subscription_throwing` (a completion instead of the element
  in the state of (b): the subscriber sees nothing and the process goes on), and
  `catch_replacement_beyond_demand` and `try_catch_replacement_beyond_demand` (the replacement
  sends at zero outstanding demand: delivered, handed back `.max(0)`, the process goes on).
- catch and tryCatch, a second failure of the upstream: `up` failed with `.a` (or `.b`), the
  closure returned `new1`, which was subscribed to and handed over its subscription with unlimited
  demand outstanding, and `up` then sends a second failure (probes `catch_upstream_second_failure`
  and `try_catch_upstream_second_failure`, removed). The process ended for each
  operator. Precondition: the upstream of `Catch`, or of `TryCatch` whose closure
  returned a publisher, sends a failure after its first failure has called the closure.
  Bounded by `catch_upstream_finished_after_failure` and `try_catch_upstream_finished_after_failure`
  (`.finished` instead in the same state: ignored), `catch_upstream_value_after_failure` and
  `try_catch_upstream_value_after_failure` (an element instead: delivered),
  `try_catch_second_failure_after_throw` (a second failure after the closure threw: ignored), and
  `catch_returns_upstream_itself` (a failure of the replacement: delivered to the subscriber).
- retry, an element without demand: (a) the subscriber of `up.retry(1)` requested nothing and
  `up#1`, which handed over its subscription, sends 1 (probe `retry_beyond_demand_first`,
  removed; it sent `request(.max(1))` after the element, and that request without the element
  survives in `retry_requests`); (b) the subscriber requested `.max(1)`, `up#1` sent 1 and
  failed, `up#2` handed over its subscription, and `up#2` sends 101 (probe
  `retry_beyond_demand_second`, removed; the same state without the element and with
  `request(.max(1))` survives in `retry_next_demand_used_up`); (c) `up#1` has not handed over a
  subscription, so the subscriber has none and has requested nothing, and sends 1 (probe
  `retry_value_before_subscription`, removed). Precondition: an attempt sends an element while
  the stream is live (before `cancel()` and before the end reached the subscriber) and the
  subscriber's outstanding demand is zero, whichever attempt sends it: the current one before or
  after its handover, or one that already failed. The goldens show `retry` telling no attempt
  from another while the stream is live (the completions and the element of a failed attempt
  count like those of the current one: `retry_old_attempt_finished`, `retry_old_attempt_failure`,
  `retry_old_attempt_value`), so the precondition does not tell them apart either; the states it
  reaches only by that analogy are under "Not probed".
  Bounded by `retry_first_calls` (the state of (a) without the element),
  `retry_returned_demand` (elements within the demand), `retry_next_demand_used_up` (the state of
  (b) without the element), `retry_second_attempt_value_before_subscription` (an element of
  `up#2` before its subscription, with unlimited demand outstanding: delivered), and
  `retry_finished_before_subscription` and `retry_failure_before_subscription` (a completion
  instead of the element in the state of (c)).
- assertNoFailure, a failure after the end: the subscriber of `up.assertNoFailure()` requested
  `.unlimited`, `up` sent 1, and then (a) the subscriber called `cancel()` or (b) `up` sent
  `.finished`, after which `up` sends `.failure(.a)` (probes
  `assert_no_failure_failure_after_cancel` and `assert_no_failure_failure_after_finished`,
  removed). Precondition: the upstream sends a failure, also after `cancel()` and after
  `.finished`. Bounded by `assert_no_failure_events_after_cancel` and
  `assert_no_failure_after_finished`, which stop one step short (the element and `.finished` the
  upstream sends in those states still reach the subscriber).

The one end of the process the pages state is the fatal error of `assertNoFailure` when the
upstream of a live subscription fails ("Documented behavior"). It is a documented precondition
and not a record in the sense of R64 of `.claude/agents/nashi-probe-author.md`.

## Not probed

What the items above leave out, with the inputs that would settle each (R62 of
`.claude/agents/nashi-implementer.md`):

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
  can be recorded. The same for a negative count, which R13 showed never runs out.
- How deep the calls nest when a synchronous upstream is retried many times (`retry(10000)` over
  the chain of R23): a matter of the stack. Inputs: R23 with a count of ten thousand.
- An upstream or a replacement that delivers on a scheduler (`Combine/Schedulers`,
  `Combine/Timing`) or from `URLSession`, as the example of [retry] does; it depends on the
  network and on timing.
- The values of `description`, the mirror, and the playground description of the four
  structures themselves; no page lists such a conformance for them.
- The text of `file` of `assertNoFailure()` with the default argument: it may be an absolute
  path. Only its comparison with `#file` of the same source file is recorded, and it is false;
  that the default is `#filePath` is a reading, not an observation. Inputs: the text of `file`
  compared with a `StaticString` from `#filePath` in the same file.
- A closure of `catch` or `tryCatch` that calls back into the operator: one that subscribes a
  second subscriber to the same `Catch` publisher, or cancels the subscriber's subscription
  before it returns. Inputs: C6 with a closure that calls `cancel()` on the subscription the
  subscriber kept.
- `Just.retry(_:)` from more than one thread, and with a count between 4 and `Int.max - 1`; J1
  and J4 take the ends. Inputs: J1 with `n` of 1000.
- Whether `Just.retry(_:)` of an `Output` that is a class instance keeps the same instance.
  Inputs: J2 with a `Just` of an object of the probe and `===` on `output`.
- More than two replacements in a chain and more than three attempts of a retry with elements in
  each. Inputs: C24 with four `catch` in a row; R5 with `retry(5)`.
- The states next to the cases of "Ended the process" that no probe reaches and that the stated
  preconditions cover only by analogy (which leaves them not probed): an element of the upstream of
  `catch` or `tryCatch` at zero outstanding demand after some demand was used up, after `cancel()`,
  or after the failure (inputs: `request(.max(1))`, `up` sends 1, then 2; the same after `cancel()`
  with nothing requested; after the switch with the demand used up, `up` sends 9); an element of
  `retry` at zero outstanding demand after `cancel()` (taken: dropped, as with demand), and one
  from a failed attempt while the next one is live or between the failure and the next handover
  (taken: the process ends, as for the current attempt, since the goldens show no attempt told
  apart from another while the stream is live; inputs: `retry(2)`, `request(.max(1))`, `up#1`
  sends 1 and fails, `up#2` hands over, then `up#1` sends 9; the same before `up#2` hands over;
  and `retry_cancel_then_value` with `.max(0)` outstanding); a second failure of the upstream of `catch` before the replacement handed over
  its subscription (inputs: `catch_upstream_second_failure` with a replacement that does not hand
  one over); and a failure through `assertNoFailure` before the upstream handed over a
  subscription (listed above).
