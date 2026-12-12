<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Future

Spec memo for the class `Future` with its type alias `Future.Promise`, its initializer, and its
two asynchronous `value` properties, and for the structure `Deferred` with its initializer, its
type aliases, and its property `createPublisher` (PROMPT.md §7.6 step 2). Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. "Unspecified"
marks what the pages do not say; each such item states the inputs that make the open answers
differ and the value that tells them apart. The oracle run of 2026-11-28 answered them: the
section "Answered by the oracle run" gives each answer with the public probe whose golden shows
it, and "Ended the process" holds the calls that ended the host's process (item F29).

## Sources

Fetched 2026-11-28, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Future] | https://developer.apple.com/documentation/combine/future |
| [init] | https://developer.apple.com/documentation/combine/future/init(_:) |
| [Promise] | https://developer.apple.com/documentation/combine/future/promise |
| [valueNever] | https://developer.apple.com/documentation/combine/future/value-9iwjz |
| [valueThrows] | https://developer.apple.com/documentation/combine/future/value-5iprp |
| [Deferred] | https://developer.apple.com/documentation/combine/deferred |
| [Dinit] | https://developer.apple.com/documentation/combine/deferred/init(createpublisher:) |
| [Dcreate] | https://developer.apple.com/documentation/combine/deferred/createpublisher |
| [Dout] | https://developer.apple.com/documentation/combine/deferred/output |
| [Dfail] | https://developer.apple.com/documentation/combine/deferred/failure |
| [Article] | https://developer.apple.com/documentation/combine/using-combine-for-your-app-s-asynchronous-code (the sections on futures; the section on subjects belongs to `docs/spec/Combine/Subjects.md`) |

Requests that answered 404, so that no page exists for the name: `output`, `failure`, and
`receive(subscriber:)` under `future`; `receive(subscriber:)` and `deferredpublisher` under
`deferred`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Cancellable`, and
`Subscribers.Demand` rest on `docs/spec/Combine/Protocols.md`; about `sink`, `assign`,
`AnyCancellable`, `Just`, `Empty`, and `Fail` on `docs/spec/Combine/Sink.md`; about subjects and
`eraseToAnyPublisher()` on `docs/spec/Combine/Subjects.md`; about `retry` and `catch` on
`docs/spec/Combine/ErrorHandling.md`; about `flatMap` on `docs/spec/Combine/Flattening.md`; about
`share()` and `multicast` on `docs/spec/Combine/Connectable.md`; about `ImmediateScheduler` and
`receive(on:)` on `docs/spec/Combine/Schedulers.md`. What earlier oracle runs recorded of calls
that end the process (a request for no elements, an element before the subscription or beyond the
demand, a second subscription to one subscriber) is in the sections "Ended the process" and "Not
probed" of those memos; the items below that come near such a call say so.

## Scope

- In: the 14 entries `api-docs/Combine.json` lists under the area `Combine/Future`: 1 class, 1
  structure, 2 conformances, 3 type aliases, 3 properties (the two `value` of `Future` and
  `createPublisher` of `Deferred`), 2 initializers, and 2 methods (`receive(subscriber:)` of each
  publisher).
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1), except the two `value` properties, which are from iOS 15 (iPadOS 15,
  Mac Catalyst 15, macOS 12, tvOS 15, watchOS 8, visionOS 1). Nothing is deprecated and nothing
  is marked beta.
- Out: `withCheckedContinuation` and `withCheckedThrowingContinuation` of the Swift standard
  library, which [Future] names as a replacement of a future; `AsyncPublisher` and the `values`
  property of `Publisher`; `Result.Publisher`; `DispatchQueue`, which every example of the pages
  uses to fulfil the promise later. The examples are used only as the pages' account of what a
  subscriber receives; none of their inputs (random numbers, the main queue, a delay of two
  seconds) is used here.

### The declarations

`Future` [Future] is a final class with the generic parameters `Output` and `Failure`, where
`Failure` is an `Error`. The only protocol its page lists under "Conforms To" is `Publisher`. Its
`Output` and `Failure` as a publisher are the generic parameters; there is no page for a type
alias of either name.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Future.Promise` | a type alias for the function type that takes a `Result<Output, Failure>` and returns nothing | [Promise] |
| `init(_:)` | one unlabeled parameter, named `attemptToFulfill` inside, an escaping closure that takes one escaping `Future<Output, Failure>.Promise` and returns nothing | [init] |
| `value` | read-only, `async`, not throwing, of type `Output`; exists where `Failure` is `Never`; shown as `final var` | [valueNever] |
| `value` | read-only, `async throws`, of type `Output`; the page gives as its condition only that `Failure` is an `Error`, which every `Future` meets; shown as `final var` | [valueThrows] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `Output` and whose `Failure` is `Failure` | [Future] ("Conforms To") |

`Deferred` [Deferred] is a structure with one generic parameter, `DeferredPublisher`, which is a
`Publisher`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Deferred.Output` | a type alias for `DeferredPublisher.Output` | [Dout] |
| `Deferred.Failure` | a type alias for `DeferredPublisher.Failure` | [Dfail] |
| `init(createPublisher:)` | one parameter labeled `createPublisher`, an escaping closure without parameters that returns a `DeferredPublisher` | [Dinit] |
| `createPublisher` | a `let` of the function type `() -> DeferredPublisher` | [Dcreate] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `DeferredPublisher.Output` and whose `Failure` is `DeferredPublisher.Failure` | [Deferred] ("Conforms To") |

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `receive(subscriber:)` of the two publishers has no page; the entries cite the requirement of
  `Publisher`, with a `where` clause written from the generic parameters (`Future`) and from the
  two type aliases (`Deferred`). In the final class `Future` it is entered as `final func`, as the
  `value` pages of that class show `final var`; in `Deferred` as `func`.
- The two `value` properties share the name and the kind; their entries differ in `declaration`
  (`{ get async }` against `{ get async throws }`) and the first has the `where` clause
  `Failure == Never`. The second has no `where` clause: the condition its page shows is the one
  the class itself already has. Nashi declares the first in an extension of `Future` where
  `Failure == Never` and the second in an unconstrained extension, so that for a `Future` that
  cannot fail the compiler picks the more constrained, non-throwing one (the oracle's build
  of `compile_Future_value_never` and `compile_Future_value_throws` bears that reading out, K2).
- No availability attribute is written on the two `value` declarations: Nashi's Combine has one
  deployment and the availability is recorded in `api-docs` only.
- No conformance other than `Publisher` is declared for either type (no `Sendable`, no
  `Equatable`), and no member the pages do not list (no `retry`, `catch`, or other operator of
  its own on `Future` or `Deferred`; the type pages list none).
- `Future` is declared and implemented in `Sources/Combine/Future.swift` and `Deferred` in
  `Sources/Combine/Deferred.swift`.

## Documented behavior

### Future, Future.Promise, init(_:)

- A future is a publisher that at some later point produces exactly one value and then finishes,
  or fails [Future]. It is meant for doing some work and then publishing a single element
  asynchronously [Future]; it stands in for a completion handler that is called once [Article].
- It is made with a closure that receives a promise [Future] [init]. The promise is itself a
  closure, to be called later, when an element or an error is available [Promise]; it takes one
  argument, a `Result` that holds either the single element the future publishes or an error
  [Promise].
- The closure given to the initializer calls the promise with a `Result` that says success or
  failure [Future]. The examples call it from a block queued for later, after the closure given
  to the initializer has returned [Future] [Article], so the promise may be called after that
  closure returned (it is escaping [init]).
- On success the downstream subscriber receives the element and after it the normal end of the
  stream; when the result is an error, publishing ends with that error [Future]. The caller
  receives the result asynchronously [Article].
- Any subscriber of Combine can be used to receive the value; the examples use
  `sink(receiveValue:)`, also after an optional chain of operators [Future] [Article].
- A future never publishes more than one element, unlike other publishers [Future].
- A value passed to the completion handler becomes the `Output` of the future; a handler without
  a parameter becomes a future whose `Output` is `Void`, fulfilled with a success that holds the
  empty tuple [Article].
- [init] summarizes the initializer as making a publisher that calls a promise closure when the
  publisher emits an element, and describes its parameter as the promise the publisher calls when
  it emits an element or ends with an error. Read literally this has the publisher calling the
  promise; [Future], [Promise], and [Article] have the closure of the caller calling it, and that
  reading is the one followed. Which of them the simulator bears out is what the items under F
  record.

### value

- Both properties subscribe to the future and deliver its value asynchronously when the future
  publishes it [valueNever] [valueThrows]. They exist so that a future can be used with `await`,
  which fits because a future publishes one element only or fails [Future].
- Where `Failure` is `Never` the property does not throw and the caller writes `await` alone
  [valueNever] [Future].
- Where the future can fail the property throws: if the future ends with an error, the awaiting
  caller receives that error instead of a value [valueThrows].

### Deferred, init(createPublisher:), createPublisher, Output, Failure

- A deferred publisher waits for a subscription before it runs the closure it was given, and the
  closure makes the publisher for the new subscriber [Deferred].
- The closure given to the initializer is run when `subscribe(_:)` is called [Dinit].
- `createPublisher` is that closure, the one run when the deferred publisher receives a
  subscription; the publisher the closure returns receives the incoming subscription immediately
  [Dcreate].
- `Output` and `Failure` are those of the publisher the closure returns [Dout] [Dfail].
- The type page has no overview and no example.

## Means of observation

Nothing of Dispatch, Foundation's timers, or the network is used. Everything except the items
under V runs on the thread of the probe, and there no time passes.

- "The kept promise": the closure given to `Future.init` counts its calls in a counter of the
  probe and stores the promise it receives in a variable of the probe, without calling it; the
  probe calls the stored promise later, at the step the item names. "Fulfilled inside the
  closure" means instead that the closure calls the promise before it returns.
- "The downstream": a subscriber of the probe, a class, that logs its three methods, keeps the
  subscription, requests only when the probe tells it to, and returns from `receive(_:)` the
  demand the probe set (`.none` unless an item says otherwise). "With demand" means that it
  requests `.unlimited` inside `receive(subscription:)`; "without demand" that it requests
  nothing until the item says so. Where more than one downstream is attached, each has its own
  log and is recorded under its own key, and nothing recorded depends on which of them was served
  first (R65).
- "The error": an enumeration of the probe that conforms to `Error`, with two cases, recorded by
  the name of the case.
- "The manual inner": a publisher of the probe, a class, that logs every `receive(subscriber:)`
  it gets (how many, whether the subscriber is an `AnySubscriber`, and its `combineIdentifier`
  compared with that of the downstream), keeps each subscriber, hands each a subscription of the
  probe that logs `request(_:)` and `cancel()` only when the probe tells it to, and lets the
  probe call a kept subscriber's three methods directly and record what `receive(_:)` returns (as
  the description of the `Subscribers.Demand`). Its output is `Int` and its failure the error.
- "The counting closure": the closure given to `Deferred.init` adds one to a counter of the probe
  and appends the text `create` to the same log the manual inner writes to, so that the order of
  the closure and of `receive(subscriber:)` is recorded; it returns the publisher the item names
  (a new manual inner numbered by the call, unless stated).
- Lifetimes are observed with weak references and deinitialization flags of objects of the probe,
  read after the strong references the probe holds were dropped inside a nested scope.
- What is recorded of a subscription a downstream receives: whether it is an object
  (`type(of:) is AnyClass`), its `combineIdentifier` compared with others of the probe, and,
  where an item asks, `String(describing:)` of it, whether it is `CustomStringConvertible`,
  `CustomReflectable`, and `CustomPlaygroundDisplayConvertible` (`is`), and the labels of the
  children of `Mirror(reflecting:)`.
- For the items under V: the probe starts an unstructured `Task` that awaits `value` and writes
  the outcome (the value, or the name of the case of the thrown error, or the text `cancelled`
  for a `CancellationError`) into a box of the probe guarded by a lock, then drives
  `ProbeRunLoop.run(until:timeout:)` until the box is filled or the timeout (at most 0.5 seconds)
  passes, and records the box (or the text `pending` when it is still empty). Only the outcome is
  recorded, never how long it took, on which thread the task ran, or the order of steps of the
  task against steps of the probe that are not separated by such a wait.

Unless an item says otherwise: the future is a `Future<Int, TheError>` with the kept promise; a
success holds 7 and a second success 8; the future, the kept promise, and every downstream are
held in variables until the end of the probe.

A call that came near an end of the process in another area (a request of `.none`, a second
subscription to one subscriber, an element before the subscription or beyond the demand) is,
where an item asks for it, the last statement of a probe that observes nothing else after it;
such items say "last step, alone" (R64).

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `Future<Int, Never> { promise in promise(.success(1)) }` builds with a trailing
  closure; whether the promise can be stored, from inside the closure, in a variable outside it
  of the type `Future<Int, Never>.Promise` and in one of the type
  `(Result<Int, Never>) -> Void`, and called through either after the initializer returned;
  whether the initializer can be assigned to a variable of the function type
  `(@escaping (@escaping (Result<Int, Never>) -> Void) -> Void) -> Future<Int, Never>`. The build
  decides; `api-docs` is corrected from a diagnostic (R28).
- K2. Whether, inside an asynchronous context, `await f.value` without `try` builds for a
  `Future<Int, Never>` and gives an `Int`; whether `try await g.value` builds for a
  `Future<Int, TheError>` and the same expression without `try` does not (the second half cannot
  be kept as a probe; the first two decide the entries); whether both build at the deployment
  target of the probe host or need an availability check for iOS 15 around them. The build
  decides.
- K3. Whether `Deferred { Just(1) }` builds with the generic parameter inferred and can be
  assigned to a variable of the type `Deferred<Just<Int>>`; whether `Deferred<Just<Int>>.Output`
  is `Int` and `.Failure` is `Never` (a value of each assigned to a variable of the alias);
  whether `createPublisher` of it can be assigned to a variable of the type `() -> Just<Int>`,
  and the initializer to one of the type `(@escaping () -> Just<Int>) -> Deferred<Just<Int>>`.
  The build decides.
- K4. Whether `eraseToAnyPublisher()` of a `Future<Int, TheError>` is an
  `AnyPublisher<Int, TheError>` and that of a `Deferred<Future<Int, TheError>>` likewise; whether
  a `Future` can be the value of a variable of the type `any Publisher<Int, TheError>`. The build
  decides.
- K5. Whether a `Deferred` whose closure has more than one statement builds without a written
  generic parameter when the closure's return type is written
  (`Deferred { () -> Future<Int, Never> in ... }`). The build decides.

### F: Future

Publisher under test: one `Future<Int, TheError>` with the kept promise, unless stated.

When the closure runs
- F1. Whether the closure given to the initializer runs inside the initializer, with no
  subscriber: the counter read directly after `Future.init` returned (0: it runs later, at a
  subscription; 1: it ran before the initializer returned).
- F2. How often the closure runs over the life of one future: the counter after no subscriber,
  after one, and after three subscribers attached one after another, some before and some after
  the fulfilment (once for the future; once for each subscriber; never without a subscriber).
- F3. Whether the future keeps the closure after it ran: the closure captures an object of the
  probe that nothing else holds; the weak reference to that object read after the initializer
  returned, with the future alive and the promise not stored anywhere (the closure drops the
  promise it is given), and read again after the future was dropped.
- F4. Whether a promise that is dropped without ever being called does anything to a downstream
  attached with demand: the closure does not store the promise; the downstream's log after
  `subscribe(_:)` returned (a subscription only; a completion as well).

A future fulfilled before the subscription
- F5. Fulfilled inside the closure with a success, then one downstream with demand: the
  downstream's log after `subscribe(_:)` returned (the subscription, the value 7, `.finished`, in
  that order and all before the return; or less than that until something else happens).
- F6. The same without demand: the log after `subscribe(_:)` returned (a subscription only; the
  value regardless of demand; the completion). Then `request(.max(1))`: the log after the request
  returned (the value and `.finished` inside the request; or the value only).
- F7. Fulfilled inside the closure with a failure, one downstream without demand: the log after
  `subscribe(_:)` returned (the subscription and the failure at once, without demand; or the
  subscription only, the failure arriving with the first request). Then `request(.max(1))` and
  the log again.
- F8. The same as F5 and F7 with the kept promise called after the initializer returned and
  before the subscription, to show whether a fulfilment inside the closure and one after it
  differ for a later subscriber.

A future fulfilled after the subscription
- F9. One downstream with demand, then the promise called with a success: the downstream's log
  directly after `subscribe(_:)` returned (the subscription only) and directly after the promise
  call returned (the value and `.finished` delivered inside the call; or not yet).
- F10. One downstream without demand, then the promise called with a success: the log after the
  call (nothing new; the value regardless of demand; the completion alone). Then
  `request(.max(1))`: the log after it (the value and `.finished`). Then a second
  `request(.max(1))`: nothing more.
- F11. One downstream without demand, then the promise called with a failure: the log after the
  call (the failure at once; nothing until a request). Then `request(.max(1))` and the log again.
- F12. What the future does with the demand the downstream returns from `receive(_:)`: the
  downstream requests `.max(1)` and returns `.max(5)` from `receive(_:)`; the log after the
  fulfilment (one value and `.finished`; anything more).
- F13. Whether the completion follows the value without a further request when exactly one
  element was requested: `request(.max(1))` before the fulfilment, then a success; the log (the
  value and `.finished`; the value only, `.finished` after another request).

A second fulfilment
- F14. The promise called twice with successes holding 7 and 8 before any subscriber, then one
  downstream with demand: the values in its log (7 only; 8 only; both).
- F15. A success and then a failure, and a failure and then a success, each before any
  subscriber: the log of a downstream with demand attached afterwards (the first result alone;
  the second alone; both).
- F16. One downstream with demand, a success holding 7, then a second call with 8 and a third
  with a failure: the log after each call (nothing after the first; a second value; a second
  completion).
- F17. A second fulfilment from inside the delivery of the first: the downstream calls the kept
  promise with 8 inside its `receive(_:)` for 7; its log afterwards. A downstream attached after
  that: its log (7 or 8).
- F18. The fulfilment of one future through two copies of the promise: the promise is stored in
  two variables; the first is called with 7 and the second with 8; the log of a downstream with
  demand (as F14).

Several subscribers
- F19. Two downstreams with demand attached before a success: each one's log after the promise
  call (each receives 7 and `.finished`; only one does).
- F20. One downstream with demand attached before a success and one after it: the second one's
  log after its `subscribe(_:)` returned (the same value and `.finished`, replayed; a completion
  only; nothing), and the counter of the closure (F2).
- F21. Three downstreams attached one after another to a future that failed: each one's log (the
  same failure each time).
- F22. Whether the subscriptions the future hands to two downstreams are different objects: their
  `combineIdentifier` compared, and each compared with the `combineIdentifier` of nothing else
  (recorded as equal or not equal only).

Cancelling
- F23. One downstream with demand, `cancel()` on its subscription, then a success: its log after
  the call (nothing new; the value; the completion).
- F24. `cancel()` and then `request(.unlimited)` on a subscription of a future that is already
  fulfilled, the downstream attached without demand: the log (nothing after the subscription).
- F25. `cancel()` called twice, and `cancel()` after the completion was delivered: the log is
  unchanged and the probe goes on (records a marker after the calls).
- F26. `cancel()` from inside `receive(_:)` of the value: whether `.finished` still arrives.
- F27. One of two downstreams cancels before the success: the other one's log (the value and
  `.finished`), the cancelled one's (nothing).
- F28. `request(.unlimited)` twice, and `request(.max(1))` after the value and the completion
  were delivered: the log is unchanged.
- F29. `request(.none)` on the subscription of a pending future, and on one of a fulfilled
  future whose downstream has no demand: last step, alone, one probe for each state, each
  recording a marker before the call and one after it (R64). Answered: the process ends in both
  states; see "Ended the process".

The subscription and lifetimes
- F30. What the subscription a future hands over is: whether it is an object;
  `String(describing:)` of it; whether it is `CustomStringConvertible`, `CustomReflectable`, and
  `CustomPlaygroundDisplayConvertible`; the labels of the children of its mirror. Asked for a
  pending future and for one fulfilled before the subscription (the two may differ in kind).
- F31. Whether the subscription arrives before `subscribe(_:)` returns for a pending future, and
  whether the downstream's `receive(subscription:)` is called exactly once (the log directly
  after the return).
- F32. Whether a pending future keeps its downstream alive: a downstream that nothing of the
  probe holds after `subscribe(_:)`; its weak reference while the future and the kept promise
  are held (alive; gone), and after a success was delivered to it (gone; alive).
- F33. Whether a cancelled downstream is released while the future lives: the weak reference
  after `cancel()` through a subscription the probe kept apart from the downstream.
- F34. Whether the kept promise keeps the future alive: the probe drops its reference to the
  future and keeps the promise; the weak reference to the future (alive; gone); then the promise
  is called with a success and a marker recorded after it (the call returns in either case, or
  the item becomes an "Ended the process" record).
- F35. Whether a downstream keeps the future alive: the probe drops the future and the promise
  and keeps the downstream and its subscription; the weak reference to the future; the
  downstream's log (unchanged; a completion on deallocation).

Outputs and failures
- F36. `Future<Void, Never>` fulfilled with a success that holds the empty tuple: the number of
  `receive(_:)` calls of a downstream with demand (1) and the completion.
- F37. `Future<Int?, Never>` fulfilled with a success that holds `nil`: whether the downstream
  receives one element that is `nil` (and not no element).
- F38. `Future<Int, Never>` through `sink(receiveValue:)`: the values the closure received
  before `sink` returned when the future was fulfilled inside the closure, and after the promise
  call when it was fulfilled later.
- F39. A failure that carries the second case of the error: the case the downstream receives is
  the one passed to the promise.

### V: value

The future is fulfilled, or left pending, as the item says; the outcome is observed as "Means of
observation" describes.

- V1. `value` of a `Future<Int, Never>` fulfilled with 7 inside the closure: the outcome (7).
- V2. `value` of a `Future<Int, Never>` with the kept promise, the promise called with 7 from
  the thread of the probe after the task was started and the run loop was driven for a number of
  passes: the outcome (7; `pending`). Either order of the await and the fulfilment is allowed to
  happen; the item asks only that the value arrives.
- V3. `value` of a `Future<Int, TheError>` fulfilled with a success: the outcome (7).
- V4. `value` of a `Future<Int, TheError>` fulfilled with a failure: the outcome (the name of the
  case passed to the promise; another error).
- V5. `value` read twice, one after the other in one task, on a future fulfilled once: both
  outcomes (7 and 7) and the counter of the closure afterwards (1; 2).
- V6. `value` awaited by a task while a downstream with demand is attached to the same future:
  after the fulfilment the outcome of the task and the downstream's log (both have the value).
- V7. `value` of a future fulfilled twice (7, then 8) before the task starts: the outcome (7;
  8).
- V8. `value` of a pending `Future<Int, TheError>` whose task is cancelled before the
  fulfilment: the box after `cancel()` and a wait (`pending`; `cancelled`; another error); then
  the promise is called with 7 and the box after a second wait (7; unchanged). Last step, alone,
  from the `cancel()` on, with a marker recorded before it (R64).
- V9. The same for a `Future<Int, Never>`, whose `value` cannot throw: the box after `cancel()`
  and a wait (`pending`), then after the fulfilment (7). Last step, alone, from the `cancel()`
  on.
- V10. `value` of `Future<Void, Never>` and of `Future<Int?, Never>` fulfilled with `nil`: the
  outcome (recorded as a marker that the await returned, and as the text `nil`).
- V11. `value` of a future made inside the task, in one expression
  (`await Future<Int, Never> { $0(.success(7)) }.value`), with nothing else holding the future:
  the outcome (7).

### D: Deferred

Publisher under test: `Deferred` with the counting closure that returns a new manual inner per
call, unless stated.

- D1. Whether the initializer runs the closure: the counter directly after `Deferred.init`
  returned (0, as [Deferred] says; 1).
- D2. When and how often the closure runs: the counter and the joint log after `subscribe(_:)`
  of a first downstream returned, and after that of a second (one `create` per subscriber, each
  before `subscribe(_:)` returned, as [Dinit] says; once for all subscribers).
- D3. The order of the closure and the subscription of the inner publisher, and what the inner
  publisher is given: the joint log after one `subscribe(_:)` (`create`, then one
  `receive(subscriber:)` of the publisher that call returned); whether the subscriber the inner
  received is an `AnySubscriber`, and whether its `combineIdentifier` equals the downstream's
  (the downstream itself is passed on; a subscriber of `Deferred`'s own stands between).
- D4. What the downstream receives before the inner publisher handed over a subscription: its
  log after `subscribe(_:)` returned with the manual inner holding its subscription back
  (nothing; a subscription of `Deferred`'s own).
- D5. What the downstream receives as its subscription once the inner hands one over: whether
  its `combineIdentifier` equals that of the subscription the manual inner made (the inner's own;
  a wrapper), whether it is an object, and `String(describing:)` of it.
- D6. How requests travel: the downstream requests `.max(2)`, then `.max(1)`, then `.unlimited`;
  the log of the manual inner's subscription (the same three demands, in order).
- D7. How elements, the returned demand, and completions travel: the manual inner, after a
  request of `.unlimited`, sends 1 and 2 and `.finished`; the downstream's log, and what each
  `receive(_:)` handed back to the inner when the downstream returns `.max(3)` (the same demand;
  `.none`). The same with a failure in place of `.finished`.
- D8. How `cancel()` travels: the downstream cancels; the log of the manual inner's subscription
  (one `cancel()`); a second `cancel()` (a second one reaches it; nothing more); then the inner
  sends 1 to the subscriber it kept, within the demand requested before: the downstream's log
  (delivered; not delivered).
- D9. An inner publisher that completes without handing over a subscription: the manual inner
  sends `.finished` to the subscriber it was given; the downstream's log (nothing; the
  completion; a subscription and the completion). Last step, alone. One more probe with a
  failure.
- D10. An inner publisher that hands over a second subscription: the log of the first and the
  second subscription and of the downstream. Last step, alone (R64).
- D11. Each subscriber gets a publisher of its own: two downstreams, the manual inner of the
  first sends 1, that of the second sends 2 and fails; each downstream's log, under its own key.
- D12. A closure that returns the same publisher each time (one `PassthroughSubject` the probe
  holds): the counter after two subscribers (2) and each downstream's log after the subject sent
  1 (both receive it).
- D13. `createPublisher` read from the value and called by the probe: the counter before and
  after (the call runs the counting closure once and attaches nothing: the joint log has
  `create` and no `receive(subscriber:)`); whether the publisher it returned is the one the
  closure made (object identity of the manual inner).
- D14. A copy of the `Deferred` value: a subscription through the original and one through the
  copy; the counter (2) and the joint log.
- D15. Lifetimes: whether the publisher the closure returned is kept after `subscribe(_:)`
  returned, the manual inner holding nothing itself (it is told not to keep the subscriber): its
  weak reference with the `Deferred` value still held (gone; alive). Whether `Deferred` keeps an
  object the closure captures: the weak reference while the value is held (alive) and after it
  was dropped (gone).
- D16. Whether a second `subscribe(_:)` of the same downstream object to one `Deferred` runs the
  closure again and what the inner receives: last step, alone (a second subscription to one
  subscriber ended the process in other areas when a subscription was handed over twice; here
  the manual inner holds its subscriptions back, so only the counter and the joint log are
  recorded).
- D17. A closure that subscribes another downstream to the same `Deferred` value while it runs,
  once (a flag of the probe stops the recursion): the counter and the joint log (two `create`,
  the inner one finished first). Last step, alone.
- D18. `Deferred` over the synchronous publishers: `Deferred { Just(1) }`,
  `Deferred { [1, 2, 3].publisher }`, `Deferred { Empty<Int, Never>() }`, and
  `Deferred { Fail<Int, TheError>(error: ...) }`, each with one downstream with demand and one
  without: the log after `subscribe(_:)` returned and, without demand, after `request(.max(1))`
  (what those publishers deliver when subscribed directly, per `docs/spec/Combine/Sink.md` and
  `docs/spec/Combine/Sequence.md`).

### X: together

- X1. `Deferred { Future { ... } }` with a closure of the future that counts its calls and
  fulfils inside itself: the future's counter after `Deferred.init` (0), after one subscriber
  (1), after two (2); each downstream's log. Beside it the bare future with the same closure:
  its counter after the initializer and after two subscribers (F1, F2).
- X2. `retry(2)` over a future that failed: the counter of the future's closure (unchanged by
  the retries; one more per retry) and the downstream's log (the failure). The same over
  `Deferred { Future { ... } }` whose future fails on the first two calls of the counting
  closure and succeeds on the third: the counter (3) and the log (the value and `.finished`).
- X3. `map` and `eraseToAnyPublisher()` after a future with the kept promise: the downstream's
  log after the fulfilment (the mapped value and `.finished`), with and without demand.
- X4. `flatMap` from a sequence publisher of 1, 2, 3 into a future per element, each future
  fulfilled inside its closure with ten times the element: the values a `sink` collects
  (recorded sorted and as a count, so that nothing depends on an order the pages do not give)
  and the completion.
- X5. `catch` after a future that fails, replacing it with `Just(0)`: the log (0 and
  `.finished`); `replaceError(with:)` likewise.
- X6. `zip` of two futures with kept promises, fulfilled in the order second, first: the
  downstream's log after each fulfilment (nothing after the first call; the pair and `.finished`
  after the second).
- X7. `share()` after a future with two sinks attached before the fulfilment, and `multicast`
  with a `PassthroughSubject` connected before the fulfilment: each sink's values under its own
  key, and the counter of the closure (1).
- X8. `collect()`, `count()`, `first()`, and `last()` after a fulfilled future: the single value
  each delivers (`[7]`, 1, 7, 7) and the completion.
- X9. `sink(receiveCompletion:receiveValue:)` whose `AnyCancellable` is dropped before the
  fulfilment: what the two closures received after the promise call (nothing). The same with
  the cancellable kept (the value, then `.finished`).
- X10. `assign(to:on:)` of a `Future<Int, Never>` to a property of an object of the probe: the
  property after the fulfilment (7).
- X11. A promise called from inside the `receiveValue` closure of a `sink` on a
  `PassthroughSubject` (the subject sends 7, the closure fulfils the future with it): the log of
  a downstream of the future directly after `send(7)` returned (the value and `.finished`).
- X12. `receive(on: ImmediateScheduler.shared)` after a future: the downstream's log after the
  fulfilment (as without the operator).
- X13. `setFailureType(to:)` after a `Future<Int, Never>` and `mapError` after a
  `Future<Int, TheError>` that fails: the log (the value; the mapped error).
- X14. `Deferred` inside operators: `Deferred { Just(1) }.map { $0 + 1 }` through `sink` (2);
  `[1, 2].publisher.flatMap { n in Deferred { Just(n * 10) } }` (10 and 20, recorded sorted);
  `Deferred` with the counting closure after `share()` with two sinks (the counter is 1).
- X15. `value` of a future obtained through a `Deferred` is not available (`Deferred` has no
  `value`); instead the task awaits `value` of a future the counting closure of a `Deferred`
  would return, called through `createPublisher()`: the outcome (7) and the counter (1).

## Boundaries and interactions of each symbol

The items above are grouped by behavior; for each of the 14 symbols the normal case, the boundary,
and the interaction with another API are these.

- `Future`, its conformance to `Publisher`, and `receive(subscriber:)`. Normal: a subscriber, a
  fulfilment, the value and the end (F5, F9, F38). Boundary: no demand, a failure, several and
  late subscribers, cancellation, a promise never called, an output of `Void` or an optional
  (F4, F6, F7, F10, F11, F19 to F29, F36, F37). Interaction: `sink`, `assign`, `map`, `flatMap`,
  `catch`, `retry`, `zip`, `share`, `multicast`, the reducing operators, `receive(on:)` (X2 to
  X13, K4).
- `Future.init(_:)`. Normal: the closure and when it runs (F1, F2, K1). Boundary: fulfilment
  inside the closure against after it, a closure that drops the promise, what the future keeps
  of the closure (F3, F4, F5, F8). Interaction: inside `Deferred`, under `retry` (X1, X2).
- `Future.Promise`. Normal: called once with a success or a failure (F9, F11, F39, K1).
  Boundary: called twice, with mixed results, through two copies, from inside the delivery,
  never, after a cancellation, after the future was dropped (F14 to F18, F4, F23, F34).
  Interaction: called from a `sink` of another publisher (X11), with `value` (V2, V7).
- `Future.value` where `Failure` is `Never`. Normal: V1, V2. Boundary: read twice, fulfilled
  twice, `Void` and `nil` outputs, a cancelled task, a future nothing else holds (V5, V7, V9,
  V10, V11, K2). Interaction: together with a subscriber, with `Deferred` (V6, X15).
- `Future.value` where the future can fail. Normal: V3. Boundary: a failure is thrown, a
  cancelled task (V4, V8, K2). Interaction: the compiler's choice between the two properties
  (K2).
- `Deferred`, its conformance to `Publisher`, and `receive(subscriber:)`. Normal: D2, D3, D6,
  D7. Boundary: an inner that hands over nothing, completes early, or hands over twice; the same
  subscriber twice; reentry; lifetimes (D4, D9, D10, D15 to D17). Interaction: `Future`, `Just`,
  sequence publishers, `Empty`, `Fail`, a subject, `map`, `flatMap`, `share`, `retry` (D12, D18,
  X1, X2, X14).
- `Deferred.init(createPublisher:)`. Normal: the closure does not run at once (D1, K3).
  Boundary: a closure that returns the same publisher each time, a copy of the value (D12, D14,
  K5). Interaction: a future made inside it (X1).
- `Deferred.createPublisher`. Normal: reading and calling it (D13, K3). Boundary: calling it
  attaches nothing and counts as a run of the closure (D13). Interaction: awaiting `value` of
  the future it returns (X15).
- `Deferred.Output` and `Deferred.Failure`. Normal: the aliases name the inner publisher's types
  (K3). Boundary: an inner whose failure is `Never` and one whose failure is the error (K3,
  D18). Interaction: `eraseToAnyPublisher()` and `setFailureType(to:)` over a `Deferred` (K4,
  X13 with a `Deferred { Just(1) }` in place of the future).

## Answered by the oracle run

Source: the goldens of the public probes of this area (oracle run of 2026-11-28). Every probe
named here passes on Linux; the implementation follows these answers. No documented statement
was contradicted; the reading of [init] that has the publisher call the promise is not borne out
(F1).

K: every compile probe built on the oracle, so the declarations of the table above stand (K1 to
K5: `compile_future_trailing_closure`, `compile_future_promise_stored`,
`compile_Future_value_never`, `compile_Future_value_throws`, `compile_deferred_inferred`,
`compile_deferred_multi_statement`, `compile_erase_types`, `compile_existential`).

F: Future
- F1. The closure runs inside the initializer, once (`future_closure_runs_in_init`: 1).
- F2. Once for the life of the future, whatever the number of subscribers
  (`future_closure_run_count`: 1 throughout; `future_late_downstream`: 1).
- F3. The closure is not kept: an object only it captured is gone while the future is still held
  (`future_keeps_closure`).
- F4. A promise dropped uncalled does nothing: the downstream has its subscription only
  (`future_promise_dropped`).
- F5, F8. A settled future hands a later subscriber with demand the subscription, the value, and
  `.finished` before `subscribe(_:)` returns, whether it was fulfilled inside the closure or
  after it (`future_fulfilled_inside_then_demand`, `future_fulfilled_after_init_then_demand`).
- F6. Without demand only the subscription arrives; the value and `.finished` come inside the
  first request (`future_fulfilled_inside_without_demand`).
- F7, F8, F11. A failure is delivered at once, without demand, both to a later subscriber and to
  one that was waiting (`future_failed_inside_without_demand`,
  `future_failed_after_init_without_demand`, `future_pending_without_demand_then_failure`).
- F9. A waiting subscriber with demand receives the value and `.finished` inside the promise call
  (`future_pending_demand_then_success`).
- F10. Without demand a success waits for the first request, which delivers the value and
  `.finished`; a later request delivers nothing (`future_pending_without_demand_then_success`).
- F12, F13. The demand returned from `receive(_:)` changes nothing, and `.finished` follows the
  value without a further request (`future_returned_demand`, `future_demand_one_completion`).
- F14 to F18. The first call of the promise settles the future and every later call is ignored,
  through any copy of the promise and from inside the delivery
  (`future_two_successes_before_subscriber`, `future_success_then_failure`,
  `future_failure_then_success`, `future_extra_calls_after_delivery`,
  `future_promise_in_receive`, `future_two_promise_copies`).
- F19 to F21. Every subscriber receives the one result, attached before or after the settlement
  (`future_two_downstreams_before`, `future_late_downstream`, `future_three_after_failure`).
- F22. Each subscriber gets a subscription of its own, whose identifier is neither the
  downstream's nor another's (`future_subscriptions_distinct`).
- F23 to F25, F27, F28. After `cancel()` nothing more arrives; further cancels and requests, and
  requests after the delivery, do nothing (`future_cancel_before_fulfil`,
  `future_cancel_then_request`, `future_cancel_twice_and_after_completion`,
  `future_one_of_two_cancels`, `future_extra_requests`).
- F26. `cancel()` inside `receive(_:)` of the value does not stop `.finished`
  (`future_cancel_in_receive`).
- F30. The subscription is an object described as `Future`, conforms to the three protocols, and
  its mirror has the labels `parent`, `downstream`, `hasAnyDemand`, `subject`, pending or settled
  (`future_subscription_pending`, `future_subscription_fulfilled`).
- F31. `receive(subscription:)` is called once, before `subscribe(_:)` returns
  (`future_subscription_once`).
- F32, F33. A waiting subscriber is kept until the result is delivered to it or it cancels, and
  let go then (`future_keeps_downstream`, `future_releases_cancelled`).
- F34. The promise keeps the future alive, and calling it after the probe dropped the future
  returns (`future_promise_keeps_future`).
- F35. A subscriber holding its subscription keeps the future alive, and nothing is delivered on
  that account (`future_downstream_keeps_future`).
- F36 to F39. `Void` and `nil` outputs are one element each; `sink` sees the value; the failure is
  the case passed (`future_void`, `future_optional_nil`, `future_sink`, `future_second_case`).

V: value
- V1 to V4, V10, V11. The awaited value is the first result, thrown where it is a failure
  (`value_fulfilled_inside`, `value_fulfilled_later`, `value_throwing_success`,
  `value_throwing_failure`, `value_void`, `value_optional_nil`, `value_temporary_future`).
- V5. Reading twice gives the same value and does not run the closure again (`value_read_twice`,
  `value_read_twice_throwing`).
- V6, V7. A subscriber beside the task gets the value too; a second fulfilment is ignored
  (`value_with_downstream`, `value_fulfilled_twice`).
- V8, V9. Cancelling the awaiting task does nothing: it stays pending and gets the value when the
  promise is called, throwing or not (`value_cancelled_throwing`, `value_cancelled_never`).

D: Deferred
- D1, D2, D14. The initializer does not run the closure; each subscription runs it once, also
  through a copy (`deferred_init_does_not_run`, `deferred_runs_per_subscriber`,
  `deferred_copy`).
- D3, D4. The closure runs, then the publisher it returned receives the downstream itself (not an
  `AnySubscriber`, the same identifier); the downstream receives nothing until that publisher
  hands it something (`deferred_inner_subscriber`, `deferred_before_inner_subscription`).
- D5 to D10. `Deferred` stands nowhere between them: the downstream gets the inner's own
  subscription, requests, returned demands, cancels, completions, and a second subscription
  travel unchanged, and a value sent after a cancel still arrives
  (`deferred_subscription_handed_over`, `deferred_requests`, `deferred_values_finished`,
  `deferred_values_failure`, `deferred_cancel`, `deferred_inner_finishes_early`,
  `deferred_inner_fails_early`, `deferred_inner_second_subscription`).
- D11, D12, D16, D17. One run of the closure per subscription, also for the same publisher, the
  same downstream twice, and a subscription made inside the closure (`deferred_two_subscribers`,
  `deferred_same_publisher`, `deferred_same_downstream_twice`, `deferred_reentrant`).
- D13. Calling `createPublisher` runs the closure and attaches nothing
  (`deferred_create_publisher_call`).
- D15. Neither the returned publisher nor the closure's captures outlive what holds them
  (`deferred_inner_lifetime`, `deferred_captured_lifetime`).
- D18. Over `Just`, a sequence, `Empty`, and `Fail` the downstream sees what those publishers
  deliver directly (`deferred_just`, `deferred_sequence`, `deferred_empty`, `deferred_fail`).

X: the `together_*` probes show each operator over a future or a `Deferred` as the operators'
own memos describe; X2 runs a bare future's closure once under `retry`
(`together_retry_future`) and a `Deferred`'s once per attempt (`together_retry_deferred_future`).

## Not probed

What a probe cannot ask, recorded so that the choice is on record as unobserved (R62).

- Whether `Future` or `Deferred` has conformances or members the pages do not list (`Sendable`,
  `Equatable`, a type alias `Output` or `Failure` on `Future`, operators of their own): a probe
  must build on both sides, so a use the pages say does not exist cannot be asked. Nashi declares
  what the pages show.
- That `Future` is final: a subclass builds on neither side.
- A promise called from another thread, two promises called at the same moment, and a
  subscription made while a fulfilment is in progress on another thread: the outcome would
  depend on timing the probe does not own. The implementation must still be safe for such calls;
  the least assumption is that one fulfilment wins as a whole and every subscriber sees that
  one.
- On which thread or executor the task that awaits `value` is resumed, and whether the await
  suspends at all for a future that is already fulfilled.
- `value` of a future that is never fulfilled, awaited to the end: the task never finishes, and
  a probe has one second.
- The examples of the pages over `DispatchQueue.main.asyncAfter`: real time, and out of this
  area.
- `request(.none)` on the subscription of a future in a state no probe reaches: after the value
  and the completion were delivered, after `cancel()`, or with demand already outstanding
  (inputs: `request(.max(1))`, the promise called with 7, then `request(.none)`; the same after
  `cancel()`). Taken by analogy with the two cases under "Ended the process": the process ends,
  on the same precondition (R64 of `.claude/agents/nashi-implementer.md`).
- The values of the four mirror children of a future's subscription: only the labels are
  recorded (F30). Nashi gives the future (or nothing once let go) for `parent` and `subject`, the
  downstream (or nothing), and a Boolean for `hasAnyDemand`. Inputs that would settle it: the
  description of each child's value, pending, after a request, and after the delivery.
- Whether a settled future delivers to a subscriber that requests inside `receive(subscription:)`
  before or after that method returns: the probes' labels cannot tell (F5). Nashi delivers after
  it returns. Inputs: a downstream that requests `.unlimited` and then logs a marker inside
  `receive(subscription:)`, on a future fulfilled inside its closure.

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 35) of this area. Each public probe below ended the
oracle host's process; the oracle keeps no record of a probe that ends, so the call that ended it
is the one its prefix does not share with a probe that has a golden (both probes recorded their
first marker before the call, and nothing of them came back). The probes were removed, and the
probes named beside each case bound it (R64 of `.claude/agents/nashi-probe-author.md`). This answers
item F29.

- `request(.none)` on the subscription of a pending future: the downstream of a
  `Future<Int, TheError>` whose promise has not been called, having requested nothing, calls
  `request(.none)` on the subscription it received (probe `future_request_none_pending`,
  removed). Precondition: the demand passed to `request(_:)` of the subscription a future hands
  over is zero. Bounded by `future_subscription_pending` (the same state, one step short),
  `future_extra_requests` (the same state, then `request(.unlimited)`), and
  `future_pending_without_demand_then_success`.
- `request(.none)` on the subscription of a fulfilled future: the downstream of a future
  fulfilled inside the closure with a success of 7, having requested nothing, calls
  `request(.none)` on the subscription it received (probe `future_request_none_fulfilled`,
  removed). Precondition: as above. Bounded by `future_subscription_fulfilled` (the same state,
  one step short) and `future_fulfilled_inside_without_demand` (the same state, then
  `request(.max(1))`).
