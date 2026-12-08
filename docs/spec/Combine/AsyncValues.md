<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/AsyncValues

Spec memo for the two properties the `Publisher` page groups under "Accessing elements
asynchronously" (both named `values`) and for the two structures they return, `AsyncPublisher`
and `AsyncThrowingPublisher`, each with its initializer, its `makeAsyncIterator()`, its `Element`,
and its nested `Iterator` with `next()` (PROMPT.md §7.6 step 2). Every statement under "Documented
behavior" is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks what
the pages do not say; each such item states the inputs that make the open answers differ and the
value that tells them apart. The sections "Answers of the oracle run" and "Ended the process" rest
on the oracle run of 2026-11-29 (cycle 38); the items under "Unspecified" are the questions as they
were put before that run, and their answers are in "Answers of the oracle run".

Revised in cycle 39 after the review of cycle 38: the paragraph "When an iterator goes away" under
"Means of observation", and the steps it adds to D2, D3, D11 to D13, E4, C1, C2, C8 to C10, I4,
and X9, say when a `cancel` of the upstream may be recorded. No documented behavior and no
declaration changed. The oracle ran the revised probes again in cycle 39, and their goldens give
the same answers as the run of cycle 38 for every item, including those that speak of a `cancel`
after the task ended (D1 to D3, D11 to D13, I4, C1, C2, X9).

Revised on 2026-12-08 (ADR-0093): item X8 now names the cause of the two `make check` runs in
which the record `requests` of `replace_error` took a fourth entry, and holds the task at the gate
before its third `next()` until the probe's `send(completion:)` has returned. "The gate" under
"Means of observation" now also covers one call of the probe that delivers an element and then a
completion. The answer of X8 under "Answers of the oracle run" is the golden of the source before
this revision; the revised source has no golden until the oracle runs it. No documented behavior,
no entry of `api-docs/Combine.json`, and no declaration changed.

The pages say very little: that the elements of the publisher arrive through `for await`, that
the sequence ends when the publisher finishes, and that a failure is thrown. When the upstream is
subscribed, what is requested of it and when, what becomes of an element nobody is waiting for,
what a cancelled task gets, and when the upstream is cancelled are all under "Unspecified".

## Sources

Fetched 2026-11-29, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Combine] | https://developer.apple.com/documentation/combine (the topic group "Asynchronous Publishers", which lists the two structures) |
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the topic group "Accessing elements asynchronously", which lists the two properties) |
| [values] | https://developer.apple.com/documentation/combine/publisher/values-1dm9r (the property for a publisher that cannot fail) |
| [valuesT] | https://developer.apple.com/documentation/combine/publisher/values-v7nz (the property for any publisher) |
| [AP] | https://developer.apple.com/documentation/combine/asyncpublisher |
| [APinit] | https://developer.apple.com/documentation/combine/asyncpublisher/init(_:) |
| [APmake] | https://developer.apple.com/documentation/combine/asyncpublisher/makeasynciterator() |
| [APelement] | https://developer.apple.com/documentation/combine/asyncpublisher/element |
| [APiter] | https://developer.apple.com/documentation/combine/asyncpublisher/iterator |
| [APnext] | https://developer.apple.com/documentation/combine/asyncpublisher/iterator/next() |
| [ATP] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher |
| [ATPinit] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher/init(_:) |
| [ATPmake] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher/makeasynciterator() |
| [ATPelement] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher/element |
| [ATPiter] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher/iterator |
| [ATPnext] | https://developer.apple.com/documentation/combine/asyncthrowingpublisher/iterator/next() |
| [AS] | https://developer.apple.com/documentation/swift/asyncsequence (the protocol of the standard library both structures conform to) |
| [AIP] | https://developer.apple.com/documentation/swift/asynciteratorprotocol (the protocol both iterators conform to; its paragraphs on the end of a sequence and on cancellation) |
| [Article] | https://developer.apple.com/documentation/combine/using-combine-for-your-app-s-asynchronous-code (read for mentions of `values`; it has none, and names `AsyncStream` only as a replacement of a subject) |

Requests that answered 404, so that no page exists for the name: `iterator/element`,
`iterator/next(isolation:)`, `asynciterator`, and `failure` under each of `combine/asyncpublisher`
and `combine/asyncthrowingpublisher`; `asyncsequence-implementations` under
`combine/asyncpublisher`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Subscribers.Demand` (its
`description`), `Subscribers.Completion`, and `CombineIdentifier` rest on
`docs/spec/Combine/Protocols.md`; about `Just`, `Empty`, `Fail`, and `sink` on
`docs/spec/Combine/Sink.md`; about subjects and `eraseToAnyPublisher()` on
`docs/spec/Combine/Subjects.md`; about sequence publishers on `docs/spec/Combine/Sequence.md`;
about `filter`, `tryFilter`, and `replaceError` on `docs/spec/Combine/Filtering.md`; about
`handleEvents` on `docs/spec/Combine/Debugging.md`; about `setFailureType` and `map` on
`docs/spec/Combine/Mapping.md`; about `Future` and `Deferred` on `docs/spec/Combine/Future.md`;
about `Published` on `docs/spec/Combine/Published.md`; about `buffer` on
`docs/spec/Combine/Buffering.md`. What earlier oracle runs recorded of calls that end the process
(an element before the subscription or beyond the demand, a second subscription to one
subscriber) is in the sections "Ended the process" and "Not probed" of those memos; the items
below that come near such a call say so.

`AsyncSequence`, `AsyncIteratorProtocol`, `Task`, and `CancellationError` belong to the Swift
standard library and its concurrency library, which the official toolchain supplies. Nothing of
them is declared by this area, and the operators of `AsyncSequence` (`map`, `prefix`, `contains`,
`reduce`, and the rest) are used below only as callers of `next()`.

## Scope

- In: the 18 entries `api-docs/Combine.json` lists under the area `Combine/AsyncValues`: 2
  properties of `Publisher`; 2 structures with their 2 conformances to `AsyncSequence`, 2 type
  aliases, 2 initializers, and 2 methods (`makeAsyncIterator()`); 2 nested structures with their
  2 conformances to `AsyncIteratorProtocol` and 2 methods (`next()`).
- Availability: everything from iOS 15 (iPadOS 15, Mac Catalyst 15, macOS 12, tvOS 15, watchOS 8,
  visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: `Future.value` (`Combine/Future`); the members `AsyncSequence` and `AsyncIteratorProtocol`
  give every conforming type; calls of `next()` on one iterator from two tasks at once; the thread
  on which anything runs; elapsed time.

### The declarations

`AsyncPublisher` [AP] is a structure with one generic parameter, `P`, which is a `Publisher`
whose `Failure` is `Never`. `AsyncThrowingPublisher` [ATP] is a structure with one generic
parameter, `P`, which is a `Publisher`, with no condition on its failure. The only protocol either
page lists under "Conforms To" is `AsyncSequence`. Neither page lists a property.

| Member (of each structure) | Declaration as the page shows it | Source |
|---|---|---|
| `Element` | type alias for `P.Output` | [APelement] [ATPelement] |
| `init(_:)` | one unlabeled parameter with the inner name `publisher`, of type `P` | [APinit] [ATPinit] |
| `makeAsyncIterator()` | no parameters; not mutating; returns the structure's own `Iterator` | [APmake] [ATPmake] |
| `Iterator` | a nested structure without generic parameters of its own; the only protocol under "Conforms To" is `AsyncIteratorProtocol`; its only listed member is `next()` | [APiter] [ATPiter] |
| `AsyncPublisher.Iterator.next()` | `mutating`, `async`, not throwing; returns `P.Output?` | [APnext] |
| `AsyncThrowingPublisher.Iterator.next()` | `mutating`, `async throws`; returns `P.Output?` | [ATPnext] |

The two properties of `Publisher`:

| Property | Declaration as the page shows it | Source |
|---|---|---|
| `values` | read-only, of type `AsyncPublisher<Self>`; the page marks it as available when `Failure` is `Never` | [values] |
| `values` | read-only, of type `AsyncThrowingPublisher<Self>`; the page gives no condition | [valuesT] |

Neither property is `async`; `await` appears only at the loop or at `next()`.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The two properties share the name `Publisher.values` in `api-docs`; the entries differ in
  `declaration`, `url`, and the `where` clause of the first (`Failure == Never`), as the two
  entries of `Future.value` do. The first is declared in an extension of `Publisher` constrained
  to a failure of `Never`, the second in an unconstrained one, so that the compiler prefers the
  first where both apply (K1 asks the Mac whether that is so).
- `makeAsyncIterator()` and `next()` have pages of their own under the structures, so their
  entries carry those URLs and no `requirementOf`.
- The associated type `AsyncIterator` of `AsyncSequence` has no page under either structure
  (404): it is not written and gets no entry; the compiler infers it from `makeAsyncIterator()`
  as the nested `Iterator`. The same holds for `Element` of each `Iterator` (404; inferred from
  `next()`), for the associated type `Failure` of both protocols (404; inferred from whether
  `next()` throws), and for `next(isolation:)` (404; the default of the protocol, where the
  toolchain has one).
- Neither structure and neither iterator is given a conformance its page does not list (no
  `Sendable`), and none has a public stored property: the upstream publisher and whatever the
  iterator holds are kept in storage that is not public.
- [APnext] and [ATPnext] call the sequence a "prefix sequence" in their summaries, and [valuesT]
  names `AsyncPublisher` in two places where the property returns an `AsyncThrowingPublisher`.
  Both are taken for slips of wording; no behavior is read from them.
- Declared in `Sources/Combine/AsyncPublisher.swift` and
  `Sources/Combine/AsyncThrowingPublisher.swift`, each with its structure, the nested iterator,
  and the property of `Publisher` that returns it; both iterators share the internal subscriber of
  `Sources/Combine/AsyncValuesSubscriber.swift`. The availability is recorded in `api-docs` only,
  as for the rest of the module.

## Documented behavior

### values

- `values` of a publisher that cannot fail gives an `AsyncPublisher` over that publisher. The
  caller iterates it with a `for`-`await`-`in` loop and receives the publisher's elements in the
  body of the loop, in place of attaching a subscriber [values].
- The example of [values] filters the sequence publisher of the numbers 1 to 5 down to the even
  ones and loops over `values` of the result without `try`; the body runs once per element the
  filter lets through. The page shows no printed output.
- `values` of any publisher gives an `AsyncThrowingPublisher` over it, iterated with `for try
  await`. If the publisher ends with an error, the code that is awaiting receives that error as a
  thrown error; what a sink would have handled in its completion closure is handled in a `catch`
  block instead [valuesT].
- The example of [valuesT] runs the numbers 1, 2, 3, 4, 0, 5 through a `tryFilter` that throws an
  error of the example on 0 and otherwise keeps even numbers, and loops over `values` inside
  `do`/`catch`; the body runs for the even numbers that precede the 0 and the `catch` block
  receives the error. The page shows no printed output.

### AsyncPublisher, AsyncThrowingPublisher, init(_:), Element

- Each structure presents the elements of a publisher as an asynchronous sequence, so that they
  can be received with `for`-`await`-`in` in place of a subscriber; the throwing one passes an
  error the upstream ends with to the awaiting caller as a thrown error [AP] [ATP].
- The usual way to get one is the `values` property of the publisher [AP] [ATP]. The initializer
  takes the upstream publisher, whose elements the structure turns into the asynchronous sequence
  [APinit] [ATPinit].
- `Element`, the type of the elements of the sequence, is the output of the publisher [APelement]
  [ATPelement].

### makeAsyncIterator(), Iterator, next()

- `makeAsyncIterator()` returns the iterator that produces the elements of the sequence [APmake]
  [ATPmake] [APiter] [ATPiter].
- `next()` gives the next element the publisher publishes, or `nil` when the publisher finishes
  normally [APnext] [ATPnext]. The throwing one throws at the place of the call when the
  publisher ends with an error [ATPnext].
- From the protocol: an iterator signals the end of its sequence by returning `nil`; after it
  returned `nil` or threw, it is in a final state and every later call of `next()` is required to
  return `nil` [AIP].
- From the protocol: how an iterator answers the cancellation of the task that calls it is the
  iterator's own choice. The page names three possibilities (return `nil` after reading the
  task's cancelled flag, throw a `CancellationError`, or react at once through a cancellation
  handler) and does not say which a given iterator takes [AIP]. The pages of this area do not
  mention cancellation.
- From the protocol: a sequence does not hold or produce its values; it defines how they are
  reached, through the iterator `makeAsyncIterator()` returns [AS].

## Means of observation

Nothing of Dispatch, Foundation's timers, or the network is used, and no elapsed time is recorded.
The probe function itself is synchronous. Every `await` happens inside an unstructured `Task` the
probe starts ("the task"), which runs on a thread other than the probe's; every object of the
probe that both touch is guarded by a lock.

- "The outcome log": a lock-guarded list of texts the task appends to: for each `next()` the
  element as text (`7`), `nil` for a returned `nil`, `throw first` or `throw second` for a thrown
  case of the error, `cancelled` for a thrown `CancellationError`, `throw other` for anything
  else; for a loop, each element the body receives; and `done` as the last statement of the
  task. For an optional output a returned element that is itself `nil` is written `some(nil)`.
- "Waiting": the probe never sleeps. It drives `ProbeRunLoop.run(until:timeout:)` with a timeout
  of 0.3 seconds until a log has the number of entries the step names. A wait that times out
  appends `pending` to what the probe records for that step; the probe then makes no further
  wait: it cancels the task, opens the gate, records the logs as they stand, and ends. A probe is
  arranged so that, whatever the open answers are, at most two waits can run to their timeout.
- "The gate": an object of the probe with an `async` method the task awaits and a method the
  probe calls to let it through, built on a continuation and a lock. It takes no notice of the
  cancellation of the task. Where the probe makes two calls in a row that the task could answer
  in between, the task is held at the gate ("held"), so that no recorded value depends on which
  thread ran first. The same holds for one call of the probe that makes the chain deliver an
  element and then a completion, as `send(completion: .failure(...))` does through
  `replaceError(with:)`: the element resumes the task while the probe's thread has still to
  deliver the completion, so a `next()` that follows that element is taken only after the probe's
  call has returned and the probe has opened the gate (X8).
- "The manual upstream": a publisher of the probe, a class, with output `Int` and failure `Never`
  ("the failing manual upstream": failure the error). It appends `subscribe` to its log for every
  `receive(subscriber:)`, keeps each subscriber, and hands each a subscription of the probe that
  appends `request <description of the demand>` and `cancel` to the same log. It hands the
  subscription inside `receive(subscriber:)` unless an item says "late subscription", where the
  probe hands it at the step named. The probe calls a kept subscriber's `receive(_:)` ("sends"),
  `receive(completion: .finished)` ("finishes"), and `receive(completion: .failure(...))`
  ("fails") directly and records what `receive(_:)` returns as the description of the
  `Subscribers.Demand`. "Answering" means instead that the subscription itself sends the next
  number of a list inside `request(_:)`, one element per requested element, and finishes after
  the last.
- "The request log" of a publisher that is not the manual upstream: the publisher is followed by
  `handleEvents(receiveSubscription:receiveRequest:receiveCancel:)`, whose closures append
  `subscription`, `request <description>`, and `cancel` to a lock-guarded log. This is how the
  probe learns that the task has reached its `next()` before it sends through a subject.
- "The error": an enumeration of the probe that conforms to `Error`, with the cases `first` and
  `second`.
- What is recorded of a subscriber the manual upstream receives: whether the generic argument of
  `receive(subscriber:)` is `AnySubscriber<Int, Never>` (for the failing one, over the error);
  whether the value is an object (`type(of:) is AnyClass`); whether it is `Cancellable`,
  `CustomStringConvertible`, `CustomReflectable`, and `CustomPlaygroundDisplayConvertible` (`is`);
  its `combineIdentifier` compared with others of the probe. Never the name of its type.
- Lifetimes are observed with weak references and deinitialization flags of objects of the probe,
  read after the strong references were dropped inside a nested scope.
- "When an iterator goes away": the last statement of the task appends `done`, but what the
  task holds (its iterator among them) is released only after that statement, on the thread of
  the task. A `cancel` the upstream gets because an iterator went away is therefore not ordered
  against `done`: a probe that waits for `done` and then records an upstream log or a request
  log may read it before or after that `cancel`, and its golden cannot be matched in every run.
  Every item that records such a log after the task has finished with its iterator does both of
  the following. (a) The task holds the iterator, every copy of it, and every loop or operator
  of `AsyncSequence` that makes one, inside a nested `do { }` scope that closes before the
  statement that appends `done`; an iterator handed out of the task (I4) is taken out of its box
  and dropped inside such a scope of the task that used it last. (b) After the wait for `done`
  the probe waits for the log to end with `cancel` before it records the log; where "no
  `cancel`" is one of the open answers this wait may run to its timeout, records `pending` for
  the step as every timed-out wait does, and counts among the two a probe may spend. An item
  that asks for the log while the iterator still lives says so ("while held"), and records it
  with the task at the gate.
- A `cancel` that follows `cancel()` of the task (C, X9) reaches the upstream from the thread of
  the task, like the answer of the pending `next()`: the outcome log and the upstream log are two
  logs, and the probe waits for each entry it records, the outcome and the `cancel`, with a wait
  of its own; it never takes one for a sign of the other.
- Never recorded: on which thread a method of the upstream was called, the order of an entry of
  the outcome log against an entry of an upstream log unless a wait separates them, an entry of
  an upstream log or a request log that no wait of the probe was for (unless the probe's own
  thread produced it, or the task is held), and how long anything took.

Unless an item says otherwise: the sequence is `values` of the manual upstream (an
`AsyncPublisher`), or of the failing manual upstream (an `AsyncThrowingPublisher`) where the item
says "throwing"; the task makes one iterator with `makeAsyncIterator()` and calls `next()` on it
directly; elements sent are 7, then 8, then 9; the upstream and the task are held in variables
until the end of the probe. Items under S make and drop iterators on the thread of the probe,
with no task, since `makeAsyncIterator()` is not `async`.

A call that came near an end of the process in another area (an element beyond the demand, a
second subscription to one subscriber) is, where an item asks for it, the last statement of a
probe that observes nothing else after it; such items say "last step, alone" (R64).

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `Just(7).values`, with no type written, builds and can be assigned to a variable of
  the type `AsyncPublisher<Just<Int>>` (the constrained property is preferred, not ambiguous);
  whether `PassthroughSubject<Int, TheError>().values` can be assigned to a variable of the type
  `AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>`. The build decides; `api-docs` is
  corrected from a diagnostic (R28).
- K2. Whether `Just(7).values` can also be assigned to a variable declared as
  `AsyncThrowingPublisher<Just<Int>>` (the unconstrained property chosen by the type asked for).
  The build decides.
- K3. Whether, inside the task, `for await x in Just(7).values { }` builds without `try`, and
  `for try await x in subject.values { }` builds for a subject that can fail. The build decides.
- K4. Whether `AsyncPublisher(Just(7))`, `AsyncThrowingPublisher(Just(7))`, and
  `AsyncThrowingPublisher(PassthroughSubject<Int, TheError>())` build with one unlabeled argument
  and have the types `AsyncPublisher<Just<Int>>`, `AsyncThrowingPublisher<Just<Int>>`, and
  `AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>`.
- K5. Whether `AsyncPublisher<Just<Int>>.Element` and
  `AsyncThrowingPublisher<Just<Int>>.Element` name `Int` (a value assigned to a variable of the
  alias); whether `AsyncPublisher<Just<Int>>.Iterator` can be written as the type of a variable
  that holds the result of `makeAsyncIterator()`, and whether
  `AsyncPublisher<Just<Int>>.AsyncIterator` names the same type (a value of one assigned to a
  variable of the other); the same for the throwing structure.
- K6. Whether `makeAsyncIterator()` can be called on a `let` constant of each structure; whether,
  for an iterator in a `var`, `await it.next()` builds without `try` and gives an `Int?` for the
  non-throwing one, and `try await it.next()` builds and gives an `Int?` for the throwing one.
- K7. Whether a generic function of the probe `func count<S: AsyncSequence>(_ s: S) async throws
  -> Int`, which loops with `for try await`, accepts a value of each structure; whether a generic
  function over `I: AsyncIteratorProtocol` accepts each iterator. The build decides; the counts
  for `[1, 2, 3].publisher.values` are recorded.
- K8. Whether the operators of `AsyncSequence` apply: `await Just(7).values.contains(7)` without
  `try`; `Just(7).values.map { $0 * 2 }` and `.prefix(1)` as values looped over with `for await`
  without `try`; `try await subject.values.first(where: { $0 > 0 })` for a subject that can fail.
  The build decides.
- K9. Whether `values` stays non-throwing through operators that keep or restore a failure of
  `Never`, and turns throwing through one that sets a failure: the type of
  `Just(7).map { $0 }.values`, of `Just(7).setFailureType(to: TheError.self).values`, of
  `subject.replaceError(with: 0).values` for a subject that can fail, and of
  `Just(7).eraseToAnyPublisher().values`, each assigned to a variable of the expected structure
  over the operator's type.

### S: when the upstream is subscribed

All on the thread of the probe, without a task. The log of the manual upstream is recorded after
each step.

- S1. Reading `values` and keeping the result: the log (empty; `subscribe`). The same for the
  throwing property.
- S2. Calling `AsyncPublisher.init(_:)` and `AsyncThrowingPublisher.init(_:)` with the manual
  upstream and keeping the result: the log (empty; `subscribe`).
- S3. Calling `makeAsyncIterator()` once and keeping the iterator, with no `next()`: the log
  (empty: the upstream is subscribed at the first `next()`; `subscribe`: at the making of the
  iterator; `subscribe`, `request max(1)` or another request: demand before anyone waits).
- S4. What the manual upstream receives as subscriber, once it is subscribed (after
  `makeAsyncIterator()`, or after the first `next()` if S3 shows that): the values listed under
  "Means of observation" for a subscriber. The same for the throwing structure.
- S5. The description of that subscriber, where S4 shows it to be `CustomStringConvertible`: the
  text of `description`; and the labels of the children of `Mirror(reflecting:)`. An item of its
  own, because the text may not be the same in every run.
- S6. `makeAsyncIterator()` called twice on one kept sequence value: the number of `subscribe`
  entries (2: each iterator has a subscription of its own; 1), and whether the two subscribers
  have different `combineIdentifier`s.
- S7. An iterator made in a nested scope and dropped there without `next()`: the log after the
  scope (ends with `cancel`: dropping the iterator cancels the upstream; no `cancel`).
- S8. An iterator copied into a second variable (`var b = a`): the log after the copy (no second
  `subscribe`; a second one); then the first variable's scope ends while the copy lives: the log
  (no `cancel`; `cancel`); then the copy is dropped: the log.
- S9. Late subscription: `makeAsyncIterator()` with an upstream that keeps the subscriber and
  hands nothing; then the probe hands the subscription: the log right after the handing (no
  request; a request). Then the probe finishes the upstream and drops the iterator: the log.
- S10. Whether the sequence value keeps the upstream alive: the manual upstream made in a nested
  scope, only its `values` kept: the weak reference after the scope (alive; `nil`). The same
  with only an iterator kept, and after the upstream finished with the iterator still kept.
- S11. A second subscription handed to the subscriber the manual upstream kept, after the first
  (last step, alone): the log of the second subscription (`cancel`: it is refused; nothing) and
  that the call returned.

### D: demand and elements

- D1. The task calls `next()` once. The probe waits for the upstream log to hold a request: the
  log (`subscribe`, `request max(1)`; another demand, such as `unlimited`). The probe sends 7 and
  records the returned demand (`none`; another), waits for one outcome: the outcome log (`7`).
- D2. As D1, then the task, held at the gate after the first outcome: the upstream log while it
  is held (still one request: nothing is asked ahead; two). The gate opens, the task calls
  `next()` again, the probe waits for the second request, sends 8, waits: the upstream log (one
  `request max(1)` per call of `next()`) and the outcome log (`7`, `8`). Then the iterator's
  scope closes, the task appends `done`, and the probe waits for `done` and for a `cancel`: the
  whole upstream log (ends with `cancel`; `pending`), as "When an iterator goes away" says.
- D3. Three calls of `next()`, each answered by the probe as in D2 with 7, 8, 9: the outcome log
  and the whole upstream log, to show the order request, element, request, element, and, after
  the iterator's scope closed and `done`, the awaited `cancel` (or `pending`).
- D4. An element when nobody waits: after D1's first outcome, with the task held, the probe sends
  8 (an element beyond the demand). The call ended the process: see "Ended the process"; D2
  bounds it.
- D5. As D4, and then the held task calls `next()`: not reached, since D4 ended the process.
- D6. Two elements for one request: with one `next()` pending the probe sends 7 and 8 one after
  the other. The second call ended the process: see "Ended the process"; D1 and D2 bound it.
- D7. An element before any `next()`: with an iterator made and the task held before its first
  `next()`, the probe sends 7. The call ended the process: see "Ended the process". The probe
  `held_before_first_next` stops one step short: the upstream log while the task is held, then
  the gate opens and the task calls `next()`; the probe waits for a request and records the
  upstream log, sends 7 and records the returned demand, and records the outcome log.
- D8. The answering manual upstream with the list 1, 2, 3, read by three calls of `next()` and a
  fourth: the outcome log (`1`, `2`, `3`, `nil`) and the upstream log (how many requests: three
  or four, and of what demand). Elements arrive inside `request(_:)` here, not later.
- D9. `[1, 2, 3].publisher.values` looped over with `for await`: the outcome log (`1`, `2`, `3`,
  `done`). The same sequence publisher with the request log attached: the requests the loop
  made.
- D10. `Just(7).values`: `next()` twice: the outcome log (`7`, `nil`).
- D11. `CurrentValueSubject<Int, Never>(5)` with the request log: the task calls `next()`: the
  outcome (`5`, without anything sent). The task, not held, calls `next()` again; the probe waits
  for the second request, calls `send(6)`, waits: the outcome log (`5`, `6`). The request log is
  recorded after the iterator's scope closed, `done`, and the wait for `cancel`.
- D12. `PassthroughSubject<Int, Never>` with the request log: the probe calls `send(1)` after the
  iterator was made on the thread of the probe and before the task starts: then the task calls
  `next()`, the probe waits for a request, calls `send(2)`, waits: the outcome log (`2`: the
  first was not kept, the subject having no demand; `1`). The iterator, made on the thread of
  the probe, is moved into the task and dropped there in a scope that closes before `done`; the
  request log is recorded after `done` and the wait for `cancel`.
- D13. The same subject, the task held after its first outcome: the probe calls `send(1)`,
  `send(2)`, `send(3)` in a row with one `next()` pending, then opens the gate; the task calls
  `next()`; the probe waits for a new request, calls `send(4)`, waits: the outcome log (`1`,
  `4`: what was sent without demand is gone; `1`, `2`). The request log is recorded after the
  iterator's scope closed, `done`, and the wait for `cancel`.
- D14. An optional output: `([1, nil, 3] as [Int?]).publisher.values` looped over with `for
  await`: the outcome log (three entries, the second `some(nil)`, then `done`: an element that is
  `nil` does not end the loop; fewer). The same read with `next()` four times.
- D15. A `Void` output: `Just(()).values` looped over: how many times the body ran (1), then
  `done`.

### E: the end and a failure

- E1. With one `next()` pending the probe finishes the manual upstream: the outcome log (`nil`).
- E2. The upstream finishes when nobody waits: an iterator is made, the task held before its
  first `next()` (if S3 shows the upstream is subscribed only by `next()`: held after one element
  was received); the probe finishes; the gate opens; the task calls `next()`: the outcome
  (`nil`: the end was kept; `pending`), and the upstream log (whether that `next()` still made a
  request).
- E3. After a returned `nil` the task calls `next()` twice more: the outcome log (`nil`, `nil`,
  `nil`, as [AIP] requires; `pending`) and the upstream log (no request after the end; more).
- E4. Whether the upstream is cancelled after it finished: as E1, then the iterator's scope
  closes and the task appends `done`; the probe waits for `done` and then for a `cancel`: the
  upstream log (the wait times out, `pending`: no `cancel`; `cancel`).
- E5. Throwing; with one `next()` pending the probe fails the upstream with `first`: the outcome
  log (`throw first`), and whether the caught error cast to the error equals `.first`.
- E6. Throwing; the upstream fails when nobody waits, arranged as E2: the outcome of the next
  call (`throw first`: the failure was kept; `nil`: only the end was kept; `pending`).
- E7. Throwing; after the thrown error the task calls `next()` twice more: the outcome log
  (`throw first`, `nil`, `nil`, as [AIP] requires; the error thrown again; `pending`).
- E8. `Empty<Int, Never>().values`: `next()`: (`nil`); looped over: the body never runs, `done`.
  `Empty<Int, Never>(completeImmediately: false).values`: `next()`: (`pending`).
- E9. `Fail<Int, TheError>(error: .first).values`: `next()` twice: (`throw first`, `nil`; other).
  Looped over inside `do`/`catch`: the body never runs and the `catch` block runs once.
- E10. The pattern of the example of [valuesT]: `[1, 2, 3, 4, 0, 5].publisher.tryFilter`, which
  throws `first` on 0 and keeps even numbers, looped over inside `do`/`catch`: the outcome log
  (`2`, `4`, `throw first`, `done`), the caught value being an `any Error` that casts to the
  error.
- E11. Throwing over an upstream that cannot fail: `AsyncThrowingPublisher([1, 2].publisher)`
  read with `try await next()` three times: (`1`, `2`, `nil`).
- E12. An element after the end: after E1 the probe sends 8 to the kept subscriber: the returned
  demand; the task calls `next()`: the outcome (`nil`). A second `finished` after the first, and,
  throwing, a failure after `finished`: the outcome of a later `next()` (`nil`).
- E13. Throwing; a failure and the element before it, sent in a row with one `next()` pending
  and the task held after its first outcome: the probe sends 7 and fails with `first`; the gate
  opens; the task calls `next()`: the outcome log (`7`, `throw first`; `7`, `nil`).

### C: cancellation of the task, and iterators that go away

- C1. With one `next()` pending on the manual upstream the probe calls `cancel()` on the task and
  waits for an outcome, and then, with a wait of its own, for a `cancel` in the upstream log:
  the outcome log (`nil`: the call returns; `pending`: the cancellation is not noticed until an
  element comes) and the upstream log (ends with `cancel`; `pending`). The task is held at the
  gate after the outcome, so that the `cancel` recorded is the one of the task's cancellation
  and not of the iterator going away.
  Where it is `pending`, a variant sends 7 after the cancellation and records the outcome (`7`;
  `nil`).
- C2. Throwing; the same, with the same two waits and the task held after the outcome: the
  outcome log (`nil`; `cancelled`, a `CancellationError`; `pending`) and the upstream log.
- C3. After C1's outcome the cancelled task calls `next()` again: the outcome (`nil`; `pending`)
  and the upstream log (nothing new; a new `request`). Then the probe sends 7 to the kept
  subscriber: the returned demand.
- C4. A task cancelled before its first `next()`: the task is held, the probe cancels it and
  opens the gate, the task makes its iterator and calls `next()`: the outcome (`nil` at once;
  `pending`) and the upstream log (whether the upstream was subscribed, asked for an element,
  and cancelled). A variant makes the iterator before the cancellation.
- C5. A task cancelled between two calls: after the first outcome the task is held; the probe
  calls `cancel()` and records the upstream log as soon as the call returns (no `cancel` yet;
  `cancel`); the gate opens and the task calls `next()`: the outcome and the upstream log.
- C6. A loop in a cancelled task: the task is held, cancelled, let through, and then loops with
  `for await` over `[1, 2, 3].publisher.values`: the outcome log (`done` alone: the loop sees
  nothing; `1`, `2`, `3`, `done`).
- C7. Leaving a loop: the task loops over `values` of the manual upstream and leaves the loop with
  `break` on the first element, then writes `done` with the sequence value still held by the
  probe: the probe waits for `cancel` in the upstream log: (`cancel`: the iterator going away
  cancels the upstream; `pending`).
- C8. The same through an operator of `AsyncSequence`: the task awaits
  `values.first(where: { _ in true })` on the manual upstream; the probe sends 7: the outcome
  (`7`) and, after `done` and the wait for `cancel`, the upstream log (ends with `cancel`;
  `pending`).
- C9. `values.prefix(2)` over the answering manual upstream with the list 1, 2, 3, looped over:
  the outcome log (`1`, `2`, `done`) and, after the wait for `cancel`, the upstream log (two
  requests or three; `cancel` or `pending`).
- C10. The task itself finishing with a `next()` never called again: an iterator read once and
  kept by the task beyond the statement that appends `done` (the one item whose iterator is not
  in a scope that closes before it): the probe waits for `done` and then for a `cancel`: the
  upstream log (`cancel`; `pending`), against C7.
- C11. Cancelling a task whose iterator already saw the end: as E1, the task held after `nil`,
  cancelled, let through, `next()`: the outcome (`nil`) and the upstream log (no `cancel`; one).

### I: several iterators and copies

- I1. Two iterators of one sequence value, used one after the other in one task:
  `CurrentValueSubject<Int, Never>(5).values`, `a.next()` then `b.next()`: the outcome log (`5`,
  `5`: each iterator is a subscriber of its own).
- I2. Two loops, one after the other, over one kept `[1, 2].publisher.values`: the outcome log
  (`1`, `2`, `1`, `2`, `done`: every loop subscribes anew; the second loop sees nothing).
- I3. A copy of an iterator: over the answering manual upstream with the list 1, 2, 3,
  `var b = a` after `a.next()` gave 1; then `b.next()`, `a.next()`, `b.next()`: the outcome log
  (`1`, `2`, `3`, `nil`: the copies share one subscription; `1`, `2`, `2`, ...) and the number of
  `subscribe` entries.
- I4. An iterator made by one task and read by another, one after the other: the first task
  makes the iterator, reads one element, and hands the iterator to the probe through a
  lock-guarded box before `done`; a second task reads the next: the outcome log (`7`, `8`) and
  the upstream log (one `subscribe`, no `cancel` between), recorded once while the second task
  is held after its outcome, the iterator alive, and once after that task dropped the iterator
  in a scope that closes before its `done` and the probe waited for `cancel`. Where the compiler
  refuses to send the iterator across tasks, the item is closed by that diagnostic and not
  rewritten around it.
- I5. A sequence value kept while its upstream is used by a sink: `subject.values` read by the
  task and `subject.sink` beside it, the request log on the branch of `values` only; the probe
  calls `send(1)` after the task's request: the outcome log (`1`) and the sink's own log (`1`),
  each under its own key (R65).

### X: together

- X1. The pattern of the example of [values]: `[1, 2, 3, 4, 5].publisher.filter { $0 % 2 == 0
  }.values` looped over: the outcome log (`2`, `4`, `done`).
- X2. `Future<Int, Never>` fulfilled with 7 inside its closure, `.values` read twice: (`7`,
  `nil`). `Future<Int, TheError>` fulfilled with `.failure(.first)`, `.values` read twice:
  (`throw first`, `nil`).
- X3. `Deferred { Just(7) }.values` with a counting closure: the count after reading `values`,
  after `makeAsyncIterator()`, and after the first `next()` returned (0, 1, 1 if S3 shows the
  iterator subscribes; 0, 0, 1), and the outcome (`7`).
- X4. A `@Published var count = 0` of a class of the probe, `model.$count` with the request log,
  `.values`: the task calls `next()`: the outcome (`0`, the current value); the task calls
  `next()` again, the probe waits for the second request and sets `count = 1`, waits: (`0`,
  `1`).
- X5. `buffer` in front: `subject.buffer(size: 10, prefetch: .keepFull, whenFull:
  .dropNewest).values`, the task held after its first outcome; the probe calls `send(1)`,
  `send(2)`, `send(3)` in a row with one `next()` pending, opens the gate; the task calls
  `next()` twice: the outcome log (`1`, `2`, `3`: nothing lost, against D13).
- X6. Operators of `AsyncSequence` over a finished upstream: `await [1, 2, 3].publisher.values
  .reduce(0, +)` (6); `.map { $0 * 2 }` collected by a loop (`2`, `4`, `6`); `.contains(2)`
  (`true`).
- X7. `eraseToAnyPublisher()` in front: `[1, 2].publisher.eraseToAnyPublisher().values` looped
  over (`1`, `2`, `done`); the same with `setFailureType(to: TheError.self)` and `for try await`.
- X8. A failure turned into an element: a `PassthroughSubject<Int, TheError>`,
  `.replaceError(with: -1)` and the request log, `.values` (non-throwing), the iterator made in
  the task; the probe waits for the first request and sends 7, waits for the second request and
  the first outcome, and calls `send(completion: .failure(.first))`. The task, held at the gate
  after its second outcome, takes its third `next()` only once that call has returned and the
  probe has opened the gate; the probe then waits for `done`. Recorded: the outcome log of the
  three calls and `done` (`7`, `-1`, `nil`, `done`; `7`, `-1`, `pending`) under the key
  `outcomes`, and the request log under the key `requests` (`subscription`, `request max(1)`,
  `request max(1)`: the third call, made after the end, asks for nothing, as E3 shows for the
  manual upstream; a third `request max(1)`).
  Cause of the revision: [replaceError] (summarized in `docs/spec/Combine/Filtering.md`) makes
  the operator answer an upstream failure with the element it was given and then a normal end,
  so the one call `send(completion:)` on the probe's thread delivers two events to the iterator's
  subscriber, one after the other. The element resumes the pending second `next()`, and the
  source before this revision let the task call `next()` a third time at once. That third call
  runs on the task's thread while the probe's thread is between the element and the end: if it
  comes after the end it returns `nil` without a request (three entries in `requests`, as the
  golden records); if it comes before, the subscriber is still subscribed and the call asks the
  upstream for `max(1)`, which the request log records as a fourth entry. `outcomes` is the same
  either way, since the end answers that call with `nil`. Which thread runs first is decided by
  the host's scheduling, so under machine load one tree gives both records (ADR-0093); no code
  can close the window, because the element must resume the waiter before the end is delivered.
  Unspecified: confirm with a probe (the revised source): whether a `next()` made after the end
  that `replaceError` delivered requests anything (three entries in `requests`; four).
- X9. `handleEvents(receiveCancel:)` on a subject in front of `values`, the task cancelled with a
  `next()` pending: whether the closure ran (as C1, through a public publisher, the probe
  waiting for the `cancel` entry itself and the task held after the outcome) and the outcome.

## Answers of the oracle run

Source: the goldens of the oracle run of 2026-11-29 (cycle 38), and for the probes revised in
cycle 39 the goldens of their run in that cycle; the public probe whose golden shows each answer
is named in parentheses. The implementation follows every answer below.

- K1 to K9: every use listed builds as written, with the types the items name (the `compile_k*`
  probes; K7 also `generic_functions`, which counts 3 for each of the four generic calls). The
  constrained `values` is chosen where both apply, and the unconstrained one where the variable's
  type asks for `AsyncThrowingPublisher`.
- S1, S2: neither `values` nor `init(_:)` subscribes the upstream (`subscribe_on_values`,
  `subscribe_on_values_throwing`, `subscribe_on_init`, `subscribe_on_init_throwing`).
- S3: `makeAsyncIterator()` subscribes the upstream and requests nothing
  (`subscribe_on_make_iterator`, `subscribe_on_make_iterator_throwing`).
- S4, S5: the subscriber is an object, `Cancellable`, not an `AnySubscriber`, and none of
  `CustomStringConvertible`, `CustomReflectable`, `CustomPlaygroundDisplayConvertible`
  (`subscriber_kind`, `subscriber_kind_throwing`); its mirror has the children `lock`, `pending`,
  `state`, `pendingDemand`, in that order (`subscriber_description`).
- S6: each iterator subscribes on its own, with its own `combineIdentifier`
  (`two_iterators_subscribe`).
- S7, S8: an iterator dropped without `next()` cancels the upstream; copies share one
  subscription, and the upstream is cancelled only when the last copy goes away
  (`iterator_dropped`, `iterator_dropped_unkept`, `iterator_copied`).
- S9: a subscription handed late is asked for nothing unless a `next()` is pending, and then for
  `max(1)`; an iterator dropped after the upstream finished cancels nothing (`late_subscription`,
  `late_subscription_pending`).
- S10: the sequence value keeps the upstream alive; the iterator does not
  (`values_keeps_upstream`, `iterator_keeps_upstream`).
- S11: a second subscription is cancelled at once and the call returns (`second_subscription`).
- D1 to D3, D8: every call of `next()` requests `max(1)` and nothing is asked ahead; `receive(_:)`
  returns `max(0)`; when the task ends with the iterator, the upstream is cancelled unless it had
  ended (`demand_first_next`, `demand_not_ahead`, `demand_three_calls`, `answering_upstream`).
  `held_before_first_next` shows no request before the first `next()`.
- D9 to D15: `sequence_loop`, `sequence_requests` (one `max(1)` per element, no `cancel` after the
  end), `just_twice`, `current_value_subject`, `passthrough_before_next` (what a subject sends
  before any request is lost), `passthrough_burst` (what it sends with no request outstanding is
  lost), `optional_loop` and `optional_next` (an element that is `nil` is delivered as one),
  `void_output`.
- E1 to E4: the end answers a pending `next()` with `nil`, is kept when nobody waits, and makes
  every later call return `nil` without a request; the upstream is not cancelled after it ended
  (`finish_pending`, `finish_without_waiter`, `after_end`).
- E5 to E7: a failure is thrown to the pending call, or kept and thrown to the next call when
  nobody waits; every call after it returns `nil` (`fail_pending`, `fail_without_waiter`,
  `after_failure`).
- E8 to E13: `empty_next`, `empty_loop`, `empty_never_completing` (`pending`), `fail_twice`,
  `fail_loop`, `try_filter_example`, `throwing_over_never`, `element_after_end` (an element after
  the end returns `max(0)` and is not delivered), `second_finish`, `failure_after_finish` (a
  completion after the end changes nothing), `element_then_failure`.
- C1 to C5, C11: cancelling the task answers a pending `next()` with `nil`, for both iterators (no
  `CancellationError`), and cancels the upstream; a call in a task that is already cancelled
  returns `nil` at once and cancels the upstream without a request; the cancellation of a task
  between two calls is noticed only by the next call; after the end it cancels nothing; an element
  sent after the cancellation returns `max(0)` (`cancel_pending`, `cancel_pending_throwing`,
  `next_after_cancel`, `cancel_then_element`, `cancel_before_first_next`, `cancel_after_make`,
  `cancel_between_calls`, `cancel_after_finish`, `cancel_after_end`).
- C6 to C10: `cancelled_loop` (`done` alone), `break_from_loop`, `first_where`, `prefix_loop`
  (two requests, then `cancel`), `task_ends_with_iterator`: leaving the iterator behind cancels
  the upstream.
- I1 to I5: `two_iterators_in_turn`, `two_loops` (each loop subscribes anew), `copied_iterator`
  (copies share one subscription), `iterator_between_tasks`, `beside_sink`.
- X1 to X9: `filter_example`, `future_success`, `future_failure`, `deferred_count` (0, 1, 1),
  `published_property`, `buffer_in_front`, `reduce`, `map_loop`, `contains`, `erased`,
  `erased_throwing`, `replace_error`, `handle_events_cancel`. The golden of `replace_error` is of
  the source before the revision of 2026-12-08 (third `next()` not held): `outcomes` `7`, `-1`,
  `nil`, `done`; `requests` `subscription`, `request max(1)`, `request max(1)`. The revised
  source of X8 is under "Not probed" until the oracle gives it a golden.

## Boundaries and interactions of each symbol

For each public symbol: the items that are its ordinary use, its boundaries, and its interaction
with other APIs. A structure and its conformance share the items of the property that returns
it; an iterator and its conformance share the items of `next()`.

| Symbol | Ordinary use | Boundary | Interaction |
|---|---|---|---|
| `Publisher.values` (failure `Never`), `AsyncPublisher`, its conformance to `AsyncSequence` | K1, K3, D9, D10, X1 | S1, S10, E8, D14, D15, C6, I2 | K7, K8, K9, D11 to D13, X2 to X9 |
| `Publisher.values` (any failure), `AsyncThrowingPublisher`, its conformance to `AsyncSequence` | K1, K3, E5, E10 | K2, S1, E6, E9, E11, E13 | K7, K8, K9, X2, X7 |
| `AsyncPublisher.init(_:)` | K4, S2 | S2 with the result never iterated; S10 from the initializer | D9 and X5 with the initializer in place of the property |
| `AsyncThrowingPublisher.init(_:)` | K4, S2 | E11 (an upstream that cannot fail) | E10 and X7 with the initializer in place of the property |
| `AsyncPublisher.Element`, `AsyncThrowingPublisher.Element` | K5 | D14 (an optional output), D15 (`Void`) | K7 (through a generic function) |
| `AsyncPublisher.makeAsyncIterator()` | K6, S3, D1 | S6, S7, S8, S9, S11, I1, I2 | S4, X3, C4 |
| `AsyncThrowingPublisher.makeAsyncIterator()` | K6, S3, E5 | S4, S6, S7 for the throwing structure | E9, X2 |
| `AsyncPublisher.Iterator`, its conformance to `AsyncIteratorProtocol`, `next()` | K6, D1, D2, D3, D8 | D4, D6, D7 (ended the process), D7's bounding probe, E1 to E4, E12, C1, C3 to C5, C11, I3, I4 | K7, C7 to C10, D11 to D13, I5, X4, X5, X8, X9 |
| `AsyncThrowingPublisher.Iterator`, its conformance to `AsyncIteratorProtocol`, `next()` | K6, E5, E10 | E6, E7, E12, E13, C2, and C3 to C5 for the throwing iterator | K7, K8, E9, X2, X7 |

## Ended the process

Source: the oracle run of 2026-11-29 (cycle 38) of this area. Each public probe below ended the
oracle host's process; the oracle keeps no record of a probe that ends, so the call that ended
it is the one its prefix does not share with a probe that has a golden. The probes were removed,
and the probes named beside each case bound it (RULEBOOK R64).

Precondition, for every case: the manual upstream calls `receive(_:)` on the subscriber of an
`AsyncPublisher` iterator while that subscriber's outstanding demand (what it requested, plus
what its `receive(_:)` calls returned, less the elements already delivered) is zero. The
precondition is taken from the three recorded cases, which all meet it; no golden of this area
contradicts it, since every golden that delivers an element to the iterator's subscriber does so
with a demand outstanding.

- An element when nobody waits (D4): the iterator made inside the task, one `next()` answered
  with 7 (returned demand `max(0)`), the task held before its second `next()`; the upstream log
  holds one `request max(1)`; the probe sends 8 (probe `element_without_waiter`, removed; D5's
  probe `element_without_waiter_then_next`, which makes the same call first, removed with it).
  Bounded by `demand_not_ahead` (the same state, recorded while held, then the second `next()`
  and its request before 8 is sent).
- Two elements for one request (D6): one `next()` pending and its `request max(1)` logged, the
  probe sends 7 (returned demand `max(0)`) and at once 8 (probe `two_elements_one_request`,
  removed). Bounded by `demand_first_next` (the same state and the one element) and
  `demand_not_ahead` (8 sent after a second request).
- An element before any `next()` (D7): the iterator made inside the task, the task held before
  its first `next()`, the upstream log as `held_before_first_next` records it while held; the
  probe sends 7 (probe `element_before_next`, removed). Bounded by `held_before_first_next` (the same state, recorded
  while held, then the first `next()` and its request before 7 is sent) and
  `subscribe_on_make_iterator` (no request after `makeAsyncIterator()` alone).

## Not probed

Each of these cannot be compared between two runs, cannot be shown by a build that succeeds, or
never ends. Where code must do something for them, it takes the behavior the pages state, or the
one they permit that assumes the least, as written beside each (R62); the inputs that would
settle the case are named.

- `next()` called on copies of one iterator from two tasks at the same time: which task gets
  which element varies between runs (R65). Taken: every pending call is answered, each element
  goes to exactly one of them, and the end or a failure answers all that are pending. Inputs
  that would settle the order: two tasks each calling `next()` on a copy before one element is
  sent; no golden can hold it.
- On which thread or executor a pending `next()` is resumed, and on which thread the upstream's
  `request(_:)` and `cancel()` are called. Taken: `request(_:)` is called from the task that
  calls `next()`, and the task is resumed by the standard library's continuation, wherever the
  upstream delivered.
- `next()` over an upstream that never sends and never ends, awaited to the end: the task never
  finishes. E8 records only `pending`.
- What does not build: `AsyncPublisher` over a publisher that can fail, `for await` without `try`
  over an `AsyncThrowingPublisher`, `next()` on an iterator held in a `let`, a public property
  for the upstream publisher, and a conformance to `Sendable`. A compile probe shows only that a
  use builds. Taken: the declarations are as the pages show them, with nothing the pages do not
  list.
- The primary associated types of the two protocols and `next(isolation:)`
  (`any AsyncSequence<Int, Never>`, a typed `Failure`): they belong to the standard library, have
  no page under this area, and are available only from a later release than the area's own.
  Taken: whatever the toolchain infers from the two `next()` methods as declared.
- The texts `String(describing:)` gives for the two structures and their iterators: no page lists
  them, and they hold the upstream and storage that is not public.
- The examples of [values] and [valuesT] as printed text: the pages show no output; X1 and E10
  record the elements instead.
- An element beyond the demand sent to the subscriber of an `AsyncThrowingPublisher` iterator: the
  three recorded cases are of `AsyncPublisher` only. Taken: the same precondition as under "Ended
  the process", since both iterators are documented alike apart from the failure. Inputs that
  would settle it: the probe `demand_not_ahead` with the failing manual upstream, 8 sent while
  the task is held (last step, alone).
- A failure kept while nobody waits, and then the task cancelled before its next call: taken, the
  next call still throws the failure (a cancellation after the upstream ended changes nothing, as
  `cancel_after_finish` shows for the end). Inputs that would settle it: `fail_without_waiter`
  with `cancel()` before the gate opens.
- An element or a completion sent to the subscriber before it received a subscription, with a
  `next()` pending: taken, delivered to the pending call as after a subscription. Inputs that
  would settle it: `late_subscription_pending` with 7 sent before the handing (last step, alone).
- Elements delivered by the upstream from a thread other than the probe's while the task is
  between two calls of `next()`, not held: the answer depends on which ran first. Every item
  that sends without a pending `next()` holds the task.
- A `next()` taken while the sending thread is between an element and the completion that
  follows it (X8 before its revision): whether it requests depends on which thread ran first, so
  no golden can hold it (R65). Every item in which one call of the probe delivers an element and
  then a completion holds the task after that element. Until the oracle runs the revised X8,
  its record `requests` is not probed either; the inputs that settle it are the revised source
  of X8: three agreeing oracle runs of it.
