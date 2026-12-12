<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Connectable

Spec memo for the protocol `ConnectablePublisher` with `connect()` and `autoconnect()`, the
operators `makeConnectable()`, `multicast(_:)`, `multicast(subject:)`, and `share()` of
`Publisher`, and the publishers they return (`Publishers.MakeConnectable`,
`Publishers.Multicast`, `Publishers.Share`, `Publishers.Autoconnect`) (PROMPT.md §7.6 step 2).
Every statement is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks
what the pages do not say; each such item states the inputs that make the open answers differ and
the value that tells them apart.

The oracle ran for this area on 2026-11-28 (cycle 34). The items under "Unspecified" are worded
as they were before the run; what the goldens answered, and what the implementation follows, is
under "Answers of the oracle run".

## Sources

Fetched 2026-11-28, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [CP] | https://developer.apple.com/documentation/combine/connectablepublisher |
| [connect] | https://developer.apple.com/documentation/combine/connectablepublisher/connect() |
| [autoconnect] | https://developer.apple.com/documentation/combine/connectablepublisher/autoconnect() |
| [makeConnectable] | https://developer.apple.com/documentation/combine/publisher/makeconnectable() |
| [multicast] | https://developer.apple.com/documentation/combine/publisher/multicast(_:) |
| [multicastSubject] | https://developer.apple.com/documentation/combine/publisher/multicast(subject:) |
| [share] | https://developer.apple.com/documentation/combine/publisher/share() |
| [MakeConnectable] | https://developer.apple.com/documentation/combine/publishers/makeconnectable and its member pages `init(upstream:)`, `output`, `failure` |
| [Multicast] | https://developer.apple.com/documentation/combine/publishers/multicast and its member pages `init(upstream:createsubject:)`, `output`, `failure`, `upstream`, `createsubject` |
| [Share] | https://developer.apple.com/documentation/combine/publishers/share and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)` |
| [Autoconnect] | https://developer.apple.com/documentation/combine/publishers/autoconnect and its member pages `init(upstream:)`, `output`, `failure`, `upstream` |
| [Article] | https://developer.apple.com/documentation/combine/controlling-publishing-with-connectable-publishers |
| [Timers] | https://developer.apple.com/documentation/combine/replacing-foundation-timers-with-timer-publishers (only the one note on connecting a timer publisher) |
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (only the topics "Working with multiple subscribers" and "Adding explicit connectability", and the list of protocols that inherit from it) |

Requests that answered 404, so that no page exists for the name: `upstream`, `connect()`, and
`receive(subscriber:)` under `publishers/makeconnectable`; `connect()` and `receive(subscriber:)`
under `publishers/multicast`; `receive(subscriber:)` and `!=(_:_:)` under `publishers/share`;
`receive(subscriber:)` under `publishers/autoconnect`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Cancellable`, and
`Subscribers.Demand` rest on `docs/spec/Combine/Protocols.md`; about `sink`, `AnyCancellable`, and
`Just` on `docs/spec/Combine/Sink.md`; about `Subject`, `PassthroughSubject`,
`CurrentValueSubject`, and `subscribe(_:)` taking a subject on `docs/spec/Combine/Subjects.md`;
about sequence publishers on `docs/spec/Combine/Sequence.md`. What earlier oracle runs recorded of
calls that end the process (a request for no elements, an element before the subscription, a
second subscription, a demand below zero) is in the sections "Ended the process" and "Not probed"
of those memos; the items below that come near such a call say so.

## Scope

- In: the 41 entries `api-docs/Combine.json` lists under the area `Combine/Connectable`: 1
  protocol, 1 structure, 3 classes, 7 conformances, 8 type aliases, 4 properties, 4 initializers,
  12 methods (the two of `ConnectablePublisher`, the four operators of `Publisher`,
  `receive(subscriber:)` of each of the four publishers, and `connect()` of the two connectable
  ones), and 1 operator (`==` of `Publishers.Share`).
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: `Timer.TimerPublisher` and `Timer.publish(every:tolerance:on:in:options:)` (Foundation; the
  only other connectable publisher the pages name); `URLSession.DataTaskPublisher`; `print(_:to:)`
  and `delay(for:tolerance:scheduler:options:)` over `DispatchQueue`, which the examples use. The
  examples of the pages are used only as the pages' account of what subscribers receive; none of
  their inputs (random numbers, the network, the main queue, real time) is used here.

### The declarations

`ConnectablePublisher` [CP] is a protocol with the primary associated types `Output` and
`Failure` that inherits `Publisher`. It has one requirement, `connect()`, without parameters,
returning `any Cancellable` [connect], and one method that is not a requirement, `autoconnect()`,
without parameters, returning `Publishers.Autoconnect<Self>` [autoconnect]. It is not bound to
classes.

The four operators of `Publisher`, none with a default value:

| Page | Parameters | Exists when | Result type |
|---|---|---|---|
| [makeConnectable] | none | the publisher's `Failure` is `Never` | `Publishers.MakeConnectable<Self>` |
| [multicast] | unlabelled `createSubject: @escaping () -> S` | `S` is a `Subject` with the publisher's `Output` and `Failure` | `Publishers.Multicast<Self, S>` |
| [multicastSubject] | `subject: S` | the same | `Publishers.Multicast<Self, S>` |
| [share] | none | always | `Publishers.Share<Self>` |

The four publishers, all nested in `Publishers`. `Output` and `Failure` are the upstream's for
each.

| Type | Kind | Generic parameters | Conformances listed | Properties | Initializer |
|---|---|---|---|---|---|
| `Publishers.MakeConnectable` | structure | `Upstream`, a `Publisher` | `Publisher`, `ConnectablePublisher` | none has a page | `init(upstream:)` |
| `Publishers.Multicast` | final class | `Upstream`, a `Publisher`; `SubjectType`, a `Subject` with the upstream's `Output` and `Failure` | `Publisher`, `ConnectablePublisher` | `upstream`; `createSubject`, a closure without parameters that returns `SubjectType`; both `final let` | `init(upstream:createSubject:)`, the closure escaping |
| `Publishers.Share` | final class | `Upstream`, a `Publisher` | `Publisher`, `Equatable` | `upstream`, `final let` | `init(upstream:)` |
| `Publishers.Autoconnect` | class, not shown as final | `Upstream`, a `ConnectablePublisher` | `Publisher` | `upstream`, `final let` | `init(upstream:)` |

`Publishers.Share` has `static func == (lhs: Publishers.Share<Upstream>, rhs:
Publishers.Share<Upstream>) -> Bool` [Share].

What follows from the types alone, and a compile probe can show:
- For a publisher `p` whose failure is `Never`, `p.makeConnectable()` builds and has the type
  `Publishers.MakeConnectable<P>`; `connect()` on it returns `any Cancellable`; `autoconnect()` on
  it has the type `Publishers.Autoconnect<Publishers.MakeConnectable<P>>`.
- For any publisher `p`, `p.multicast { PassthroughSubject<P.Output, P.Failure>() }` and
  `p.multicast(subject: PassthroughSubject<P.Output, P.Failure>())` build and both have the type
  `Publishers.Multicast<P, PassthroughSubject<P.Output, P.Failure>>`; the same holds with
  `CurrentValueSubject` and with a `Subject` class of the probe. `connect()` and `autoconnect()`
  exist on the result.
- For any publisher `p`, `p.share()` builds and has the type `Publishers.Share<P>`. No page lists
  `ConnectablePublisher` for `Publishers.Share` or for `Publishers.Autoconnect`, so `connect()`
  and `autoconnect()` are not expected on them (see "Not probed").
- `Publishers.Share<P>` is `Equatable` whatever `P` is, so `==` and `!=` build for an upstream
  that is not itself `Equatable`.
- `Publishers.MakeConnectable(upstream: p)` is shown without a constraint on the failure of `p`;
  only the operator is limited to `Never` (item K1).
- The four type aliases `Output` and the four `Failure` are the upstream's, so a subscriber whose
  `Input` and `Failure` are the upstream's can be attached to each, and
  `eraseToAnyPublisher()` of each is an `AnyPublisher<P.Output, P.Failure>`.
- A type of the probe conforms to `ConnectablePublisher` by conforming to `Publisher` and adding
  `connect()`; it then has `autoconnect()`.
- `multicast(_:)` takes its closure without a label, so it can be written as a trailing closure.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `receive(subscriber:)` of the four publishers and `connect()` of `Publishers.MakeConnectable`
  and `Publishers.Multicast` have no page; their entries cite the requirement of `Publisher` and
  of `ConnectablePublisher`, with a `where` clause for `receive(subscriber:)` written from the two
  type aliases. In the two final classes they are entered as `final func`, as the property pages
  of those classes show `final let`; in `Publishers.Autoconnect` as `func`.
- `Publishers.MakeConnectable` gets no public `upstream` property: its page lists none and the
  request for one answered 404, unlike the three other publishers.
- `Publishers.Autoconnect` is declared `public class`, neither `final` nor `open`: the page shows
  `class` without `final`, and the oracle's build refused a subclass outside the module (K5).
- No conformance other than those the pages list is declared (no `Sendable`, no `Equatable` for
  `Publishers.Multicast` or `Publishers.Autoconnect`), and `Publishers.Share` gets `==` only; `!=`
  comes from `Equatable`.
- `makeConnectable()` is declared in an extension of `Publisher` where `Failure == Never`, as the
  page's availability note says; the conformance of `Publishers.MakeConnectable` to
  `ConnectablePublisher` is declared without a condition, as its page lists it without one.
- Each publisher is declared in a file of its own, `Sources/Combine/Publishers<Name>.swift`,
  together with its operator; the protocol in `Sources/Combine/ConnectablePublisher.swift`. Every
  method, initializer, and `==` has the body `nashiUnimplemented("<Type.member>")`; the stored
  properties, the type aliases, and the protocol requirement have no body.

## Documented behavior

### ConnectablePublisher, connect(), autoconnect()

- A connectable publisher gives its user an explicit way to start publishing and to cancel it. It
  is meant for the case where something must be set up before the first element is produced
  [CP].
- It produces no element until `connect()` is called on it [CP]. This holds even when it has
  elements ready and a subscriber has asked for them: nothing is delivered to any subscriber
  before the call [Article].
- The reason given: a subscriber such as the one `sink(receiveValue:)` makes asks for unlimited
  elements at once, so a publisher with two subscribers may deliver everything to the first
  before the second exists; a second subscriber that attaches after the upstream is done sees
  only the completion [Article]. Holding the publisher back until all subscribers are attached
  lets each receive the elements [Article].
- `connect()` connects to the publisher, which lets it produce elements, and returns a
  `Cancellable` that cancels publishing [connect]. The caller has to keep that instance; it
  cancels publishing through an explicit `cancel()` or when it is deinitialized
  [makeConnectable] [Article].
- The types of Combine that conform are `Publishers.MakeConnectable` and `Publishers.Multicast`
  [CP]; the timer publisher of Foundation conforms too and likewise produces nothing until it is
  connected, explicitly or through `autoconnect()` [Article] [Timers].
- `autoconnect()` takes over the connecting and disconnecting of the connectable publisher it is
  called on and returns a publisher that connects to its upstream by itself [autoconnect]. It is
  meant for a connectable publisher that needs no configuration and has one subscriber: the
  `connect()` call is made when the subscriber attaches [autoconnect], at once, when a
  `Subscriber` is attached with `subscribe(_:)` [Article]. Without it the caller would have to
  call `connect()` at some point to start the publisher [Article].

### Publishers.Autoconnect

- A class that is a `Publisher`, over an upstream that is a `ConnectablePublisher`, with the
  upstream's `Output` and `Failure` [Autoconnect].
- It calls `connect()` on its upstream when a subscriber attaches to it for the first time
  [Autoconnect].
- `init(upstream:)` takes the connectable publisher the new publisher receives its elements from;
  `upstream` is that publisher [Autoconnect].
- The pages say when it connects and name "disconnecting" in one summary line [autoconnect], and
  say nothing more of the disconnecting (items A5 to A8).

### makeConnectable() and Publishers.MakeConnectable

- `makeConnectable()` exists on a publisher that cannot fail and returns a connectable publisher
  that wraps it [makeConnectable] [CP].
- `Publishers.MakeConnectable` is a structure that is a `Publisher` and a `ConnectablePublisher`
  with the upstream's `Output` and `Failure`. Calling `connect()` on it is what attaches to the
  upstream and starts the elements; before that the caller can configure things
  [MakeConnectable].
- `init(upstream:)` takes the publisher to receive elements from [MakeConnectable].
- The page's example: a `Just` of one string, then `share()`, then `makeConnectable()`. A first
  sink is attached at once, a second one a second later, and `connect()` is called a second after
  that. Both sinks then receive the string. The page prints the second sink's line before the
  first's. It says that without `makeConnectable()` the first sink would have received everything
  and completed the publisher before the second attached [makeConnectable].
- The article's example is the same arrangement over a data task whose failure is replaced
  (so that the failure is `Never`), followed by `share()` and `makeConnectable()`: the task starts
  only at `connect()`, after both sinks are attached [Article].

### multicast(_:), multicast(subject:), and Publishers.Multicast

- A multicast publisher delivers the elements of its upstream to several subscribers through a
  subject, so that the upstream handles each event once however many subscribers there are; the
  pages name expensive upstream work, such as a network request, as the reason
  [multicast] [multicastSubject] [Multicast].
- It is a `ConnectablePublisher`: publishing begins only after `connect()`
  [multicast] [multicastSubject].
- `multicast(_:)` takes a closure that makes the subject. Its parameter is described as called
  to make a new subject each time a subscriber attaches, and the page contrasts it with
  `multicast(subject:)` by saying the publisher makes a separate subject for each subscriber
  [multicast]. The property `createSubject` and the parameter of the initializer are described the
  same way: the closure returns a subject each time a subscriber attaches [Multicast].
- `multicast(subject:)` takes the subject itself, which the publisher shares among all its
  subscribers [multicastSubject].
- `Publishers.Multicast` is a final class with the upstream's `Output` and `Failure`. `upstream`
  is the publisher it receives its elements from; `createSubject` is the closure;
  `init(upstream:createSubject:)` makes a multicast publisher that applies the closure to make
  the subject that delivers the elements [Multicast].
- The example of both operator pages: a sequence publisher of three strings, mapped to a pair of
  the string and a random number, then `print`, then the multicast operator with a
  `PassthroughSubject`; two sinks are attached, then `connect()` is called. For each of the three
  elements the upstream logs one value, and each of the two sinks receives that same pair; nothing
  is logged before `connect()`. In the printed output the second sink's line precedes the first's
  for every element [multicast] [multicastSubject]. In this example the closure form and the
  subject form print the same.

### share() and Publishers.Share

- `share()` returns a publisher that supports several subscribers, each of which receives the
  upstream's elements and its completion unchanged [share] [Share].
- The pages describe it as, in effect, a multicast publisher over a `PassthroughSubject` with an
  implicit `autoconnect()` [share] [Share].
- `Publishers.Share` is a final class, not a structure as most publishers are; the pages point
  this out and say it is the publisher to use where reference semantics are wanted
  [share] [Share].
- `init(upstream:)` takes the publisher to receive elements from; `upstream` is that publisher
  [Share].
- `==` is true when the two publishers are the same object (reference equality) and false
  otherwise [Share].
- The page's example: the integers 1 to 3 as a sequence publisher, delayed by a second on the main
  queue, mapped to random numbers, then `print`, then `share()`; two sinks. For each element the
  upstream logs one value and both sinks receive that same number, here the first sink's line
  before the second's. The page says the delay is there only so that the first subscriber does not
  use up the sequence publisher at once, which an asynchronous publisher would not need, and that
  without `share()` the first sink would receive three numbers and then the second three others
  [share].

## Means of observation

Nothing of Foundation's timers, Dispatch, or the network is used and no time passes. Everything
runs on the thread of the probe.

- "The manual upstream": a publisher of the probe, a class, that logs every
  `receive(subscriber:)` it gets (how many, and for each whether the subscriber is an
  `AnySubscriber`, and its `combineIdentifier` compared with those of the downstreams of the
  probe), keeps each subscriber, hands each a subscription of the probe that logs `request(_:)`
  and `cancel()`, and lets the probe call a kept subscriber's three methods directly and record
  what `receive(_:)` returns (as the description of the `Subscribers.Demand`). Its output is
  `Int`; its failure is `Never` where `makeConnectable()` is used and an error enumeration of the
  probe elsewhere. Each subscription it hands out has its own log, numbered in the order of the
  `receive(subscriber:)` calls.
- "The synchronous upstream": a sequence publisher (`[1, 2, 3].publisher`) or `Just(1)`, which
  deliver everything asked for inside `request(_:)`; where the number of subscriptions matters it
  is wrapped in a publisher of the probe that counts `receive(subscriber:)` and forwards.
- "The downstream": a subscriber of the probe, a class, that logs its three methods, keeps the
  subscription, requests only when the probe tells it to, and returns from `receive(_:)` the
  demand the probe set (`.none` unless an item says otherwise). Where more than one downstream is
  attached, each has its own log and is recorded under its own key, and nothing recorded depends
  on which of them was served first (R65): the pages themselves print the two sinks in one order
  for `multicast` and `makeConnectable()` and in the other for `share()`.
- "The logging subject": a class of the probe that conforms to `Subject`, logs every
  `receive(subscriber:)`, `send(_:)`, `send(completion:)`, and `send(subscription:)` it gets,
  keeps the subscriptions it is sent, requests from them only what the item says (nothing unless
  stated), and forwards subscribers, values, and completions to a `PassthroughSubject` it owns, so
  that downstreams attached to it still receive. Where the closure form of multicast is used, the
  closure counts its calls and returns a new logging subject numbered by the call.
- "The manual connectable": a class of the probe that conforms to `ConnectablePublisher`, logs
  every `receive(subscriber:)` and every `connect()` in one log (so that their order is recorded),
  forwards subscribers to a `PassthroughSubject` it owns, and returns from each `connect()` a new
  object of the probe that conforms to `Cancellable`, logs `cancel()`, and sets a flag of the probe
  when it is deinitialized.
- Lifetimes are observed with weak references and deinitialization flags of objects of the probe,
  read after the strong references the probe holds were dropped inside a nested scope.
- What is recorded of the `Cancellable` a `connect()` of Combine returns: whether it is an
  `AnyCancellable` (`is`), whether it is an object (`type(of:) is AnyClass`), and what calling
  `cancel()` on it, or dropping it, does to the logs.

Unless an item says otherwise: elements are the integers 1, 2, 3 in that order; a downstream
requests `.unlimited` when the item says "with demand" and nothing when it says "without demand";
the subject of a multicast is the logging subject with a request of `.unlimited` to each
subscription it is sent; the connection (the value `connect()` returned) is kept in a variable
until the end of the probe.

A call that came near an end of the process in another area (a second subscription to one
subscriber, an element before the subscription, a request of `.none`, an element after the
completion) is, where an item asks for it, the last statement of a probe that observes nothing
else after it; such items say "last step, alone" (R64). The same is asked for `connect()` called
from inside a subscriber's method and for `connect()` called while an earlier connection of the
same publisher is still held, since the pages do not exclude that such a call ends the process or
does not return.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `Publishers.MakeConnectable(upstream: p)` builds for a `p` whose failure is an error
  type of the probe, and whether `connect()` and a subscriber with that failure can then be used
  on it. The build decides; `api-docs` is corrected from a diagnostic (R28).
- K2. Whether the result of each operator can be assigned to a variable of the type the tables
  give, written out in full; whether `connect()` of `Publishers.MakeConnectable` and of
  `Publishers.Multicast` can be assigned to `any Cancellable` and to `Cancellable` written without
  `any`; whether `eraseToAnyPublisher()` of each of the four publishers has the upstream's
  `Output` and `Failure`. The build decides.
- K3. Whether `any ConnectablePublisher<Int, Never>` can be written as the type of a variable that
  holds a `Publishers.MakeConnectable` and a `Publishers.Multicast` in turn, and `connect()` be
  called through it. The build decides (the primary associated types are on the page; what the
  deployment target of the probe host allows is not).
- K4. Whether `Publishers.Share` over an upstream that is not `Equatable` supports `==` and `!=`,
  and whether it can be an element of an array searched with `firstIndex(of:)`. The build
  decides.
- K5. Whether a class of the probe can inherit from `Publishers.Autoconnect<U>` (a subclass that
  adds nothing). The build decides: a diagnostic that the class is not open leaves Nashi's
  `public class` as it is; a build that passes means the declaration becomes `open` and the
  entries of the class, its initializer, and `receive(subscriber:)` are corrected. Answered by
  the oracle's build of 2026-11-28 (cycle 34): the compiler refused the subclass because the
  class is not open outside the module that defines it, so the declaration stays `public class`.
  A probe that builds on neither side cannot be kept, so the item has no probe.
- K6. Whether `multicast(_:)` builds with a trailing closure whose subject type is inferred from
  the closure's body alone, and `multicast(subject:)` with a `CurrentValueSubject` and with the
  logging subject. The build decides.

### M: makeConnectable() and Publishers.MakeConnectable

Publisher under test: `upstream.makeConnectable()`, upstream the manual upstream with failure
`Never`, unless stated.

- M1. Building: whether the operator, and the initializer, subscribe to the upstream (the
  upstream's log directly after each returned: empty, or one subscriber).
- M2. Subscribing before `connect()`: after `subscribe(downstream)`, whether the upstream has
  received a subscriber (none; one), and whether the downstream has received
  `receive(subscription:)` (at once; not before `connect()`).
- M3. A request before `connect()`: a downstream that got its subscription in M2 requests
  `.max(2)`; the upstream's log afterwards (still empty; a subscriber; a request). If the
  downstream got no subscription in M2, this item records that and nothing else.
- M4. `connect()` with one downstream attached: how many subscribers the upstream receives (one),
  whether that subscriber is the downstream itself (same `combineIdentifier`) or another object,
  and whether it is an `AnySubscriber`; and, once the upstream has handed over its subscription,
  whether the downstream's log shows a subscription that arrived only now.
- M5. `connect()` with two downstreams attached: the upstream receives one subscriber, or two.
- M6. `connect()` with no downstream attached: whether the upstream receives a subscriber (one;
  none), and what its subscription is asked for.
- M7. What the upstream subscription is asked for, and when: its log directly after it was handed
  over, in three probes whose downstream has, before `connect()`, requested nothing, `.max(2)`,
  and `.unlimited` (nothing; the same amount; `.unlimited` in every case); and again after the
  downstream without demand requests `.max(1)` after `connect()` (unchanged; `request(.max(1))`;
  `request(.unlimited)`).
- M8. Elements with demand: the upstream delivers 1, 2, 3 after `connect()`; the downstream's log
  (the three values), and what `receive(_:)` returned to the upstream for each (`.none`; the
  demand the downstream returned; `.unlimited`). In a second probe the downstream returns
  `.max(1)` from `receive(_:)` after having requested `.max(1)`: whether it receives all three.
- M9. Elements past the demand: the downstream requested `.max(1)`; the upstream delivers 1, 2, 3
  regardless; the downstream's log (1 only; all three). Then the downstream requests `.max(1)`
  again and the upstream delivers 4: whether it receives 4, 2, or nothing (dropped; buffered).
- M10. Independent demands: two downstreams, one with `.max(1)` and one with `.unlimited`; the
  upstream delivers 1, 2, 3; each downstream's log under its own key.
- M11. Completion: the upstream sends `.finished` after one element; each of two downstreams, one
  with demand and one without, receives `.finished` or not.
- M12. A downstream attached after `connect()`: the upstream delivered 1 before it attached and
  delivers 2 afterwards; what the late downstream receives when it attaches (a subscription;
  nothing) and after its request (2 only; 1 and 2; nothing), and whether the upstream received
  another subscriber for it.
- M13. A downstream attached after the upstream finished (connected, one element, `.finished`,
  then `subscribe`): what it receives (a subscription and `.finished`; a subscription only;
  nothing), whether the subscription is `Subscriptions.empty` (by `combineIdentifier`), and
  whether the upstream received another subscriber.
- M14. `cancel()` on the connection: the log of the upstream subscription (`cancel` once; nothing);
  what each downstream receives (nothing; `.finished`); then the upstream delivers 2 to the
  subscriber it kept, ignoring the cancellation: whether a downstream with demand receives it.
- M15. `cancel()` twice on the connection: the upstream subscription's log shows one `cancel` or
  two.
- M16. Dropping the connection without `cancel()`: the probe holds the result of `connect()` in a
  nested scope only; the upstream subscription's log after the scope (a `cancel`; nothing), and
  whether the upstream then still reaches the downstream with an element. A second probe never
  binds the result (`_ = p.connect()`), with the same record.
- M17. The connection itself: whether the value `connect()` returns is an `AnyCancellable`, and
  whether it is an object.
- M18. `connect()` a second time while the first connection is held (last step, alone): how many
  subscribers the upstream has received (one; two); in a separate probe, where that call returned,
  one element delivered to each subscriber the upstream kept, and how often the downstream
  received it.
- M19. `connect()` after `cancel()` on the first connection: whether the upstream receives a
  second subscriber, and whether a downstream attached before the first `connect()` receives an
  element delivered through the second one.
- M20. A downstream cancels its own subscription: with one downstream, and with two of which one
  cancels and then the other, the upstream subscription's log after each (`cancel` when the last
  one left; never); the upstream delivers an element after each step; each downstream's log.
- M21. Copies of the structure: `let a = upstream.makeConnectable(); let b = a`; the downstream is
  attached to `a` and `connect()` is called on `b`; whether the upstream is subscribed and the
  downstream receives an element (copies share one connection; they do not). And two results of
  two calls of `makeConnectable()` on the same upstream object: the downstream attached to the
  first, `connect()` on the second, the same record.
- M22. The synchronous upstream, `[1, 2, 3].publisher.makeConnectable()`: a downstream with demand
  is attached; its log before `connect()` (empty but for a subscription, or empty); its log
  directly after `connect()` returned (1, 2, 3 and `.finished`; less). The same with `Just(1)`.
- M23. The synchronous upstream and a downstream attached after `connect()` returned: what it
  receives (a subscription and `.finished`; the three elements again; nothing), and the count of
  subscriptions to the wrapped sequence publisher (one; two).
- M24. The synchronous upstream and a downstream with a demand of `.max(1)`: its log after
  `connect()` (1 only, with or without `.finished`; all), and after a second request of `.max(1)`
  (2; nothing; `.finished`).
- M25. The subscription a downstream is handed: whether two downstreams get subscriptions with
  different `combineIdentifier`s, different from `Subscriptions.empty`'s; whether it is
  `CustomStringConvertible`, `CustomReflectable`, `CustomPlaygroundDisplayConvertible`; its
  `description`; the labels of its mirror's children and the display style; the text of its
  playground description.
- M26. Lifetimes: whether the publisher keeps a downstream alive that nothing else holds, before
  `connect()` and after it; whether the downstream is released after it cancels, after
  `.finished`, and after `cancel()` on the connection; whether the manual upstream's kept
  subscriber is the only thing that holds the chain once the probe dropped the publisher value
  (an element delivered then still reaches the downstream, or not).
- M27. `connect()` from inside the downstream's `receive(subscription:)` (last step, alone;
  applies only if M2 shows the subscription arrives before `connect()`): the upstream's log and
  the downstream's log where the call returned.

### U: multicast and Publishers.Multicast

Publisher under test: `upstream.multicast(subject: subject)` or `upstream.multicast { ... }`, the
upstream the manual upstream with an error enumeration as failure, unless stated. "Both forms"
means one probe for each form with otherwise the same steps.

- U1. The properties, both forms: `upstream` is the publisher given (by `===`); in the closure
  form `createSubject` is the closure given (calling `pub.createSubject()` from the probe raises
  the closure's counter and returns what the closure returned); in the subject form
  `pub.createSubject()` returns the subject given, by `===`, on each of two calls. The same for a
  publisher made with `Publishers.Multicast(upstream:createSubject:)`.
- U2. Building, both forms: whether the operator and the initializer call the closure (counter 0;
  1) or subscribe to the upstream (the upstream's log), read directly after each returned.
- U3. How often the closure is called and when, closure form: the counter after the first
  `subscribe`, after the second `subscribe`, after `connect()`, and after a third `subscribe`
  made after `connect()` (the pages say once per subscriber: 1, 2, 2, 3; once in all: 1, 1, 1, 1;
  other). In a second probe `connect()` comes first, with no downstream: the counter after it
  (0; 1) and after a following `subscribe`.
- U4. Which subject serves which subscriber, closure form with two downstreams: the log of each
  numbered subject (which received a `receive(subscriber:)`, how many), so that "one subject for
  all" and "one each" differ; and, after `connect()` and one element from the upstream, which
  subjects were sent the value, and each downstream's log under its own key (if each subscriber
  had a subject of its own, whether every subject, one, or none is sent the upstream's value).
- U5. Subscribing before `connect()`, both forms: whether the subject has received
  `receive(subscriber:)` when `subscribe(downstream)` returned, whether the subscriber it got is
  the downstream itself (same `combineIdentifier`) or another object, whether the downstream has
  its subscription, and that the upstream's log is still empty.
- U6. Values put into the shared subject by the probe before `connect()`, subject form with a
  `PassthroughSubject`: the probe calls `subject.send(7)` with a downstream with demand attached
  and no connection; whether the downstream receives 7 (the multicast publisher does not hold back
  what the subject itself publishes; it does).
- U7. A `CurrentValueSubject(0)` as the subject, subject form: what a downstream with demand has
  received before `connect()` (the current value 0; nothing), and after `connect()` and the
  upstream's element 1.
- U8. `connect()`, both forms, one downstream attached: how many subscribers the upstream receives
  (one); whether that subscriber is an `AnySubscriber`, and whether its `combineIdentifier` is the
  downstream's; once the upstream handed over its subscription, the subject's log (one
  `send(subscription:)`; none).
- U9. What the upstream subscription is asked for: with a logging subject that requests nothing
  from the subscription it is sent (the upstream's log stays empty; `.unlimited` anyway); with one
  that requests `.max(2)` (the upstream sees `request(.max(2))`; `.unlimited`; nothing); with one
  that requests `.unlimited`; and with a `PassthroughSubject` as the subject, before and after the
  downstream's first request (`docs/spec/Combine/Subjects.md` records when a `PassthroughSubject`
  asks a subscription it was sent).
- U10. Whether the subject is sent the upstream's own subscription: the logging subject cancels
  the subscription it was sent; the upstream subscription's log (`cancel`; nothing).
- U11. Elements, both forms, two downstreams with demand: the upstream delivers 1, 2, 3 after
  `connect()`; the subject's log (each value sent once, three sends in all, however many
  downstreams); each downstream's log under its own key; what `receive(_:)` returned to the
  upstream for each element.
- U12. Completion and failure, both forms: the upstream sends `.finished`, and in a second probe a
  failure; the subject's log (one `send(completion:)` with that completion) and each downstream's
  log.
- U13. A downstream attached after the upstream finished, both forms, subject a
  `PassthroughSubject`: what it receives (a subscription and `.finished`, as a completed
  `PassthroughSubject` gives; other); in the closure form the closure's counter afterwards.
- U14. `cancel()` on the connection, both forms: the upstream subscription's log (`cancel` once);
  the subject's log (nothing added; a completion); each downstream's log (nothing added); then
  the probe sends 9 into the subject directly: whether the downstream still receives it.
- U15. `cancel()` twice on the connection, and dropping the connection without `cancel()` (held in
  a nested scope only; never bound): the upstream subscription's log after each.
- U16. The connection itself: whether the value `connect()` returns is an `AnyCancellable`, and
  whether it is an object.
- U17. `connect()` a second time while the first connection is held (last step, alone), both
  forms: how many subscribers the upstream has received, how many `send(subscription:)` the
  subject, and the closure's counter. In a separate probe, where that call returned, one element
  delivered to each subscriber the upstream kept: how many `send(_:)` the subject logged.
- U18. `connect()` after `cancel()` on the first connection, both forms: whether the upstream
  receives a second subscriber, whether the subject is sent a second subscription, the closure's
  counter, and whether an element delivered through the second subscription reaches a downstream
  attached before the first `connect()`.
- U19. `connect()` after the upstream finished the first connection, subject form with a
  `PassthroughSubject`: whether the upstream receives a second subscriber; an element delivered
  through it does or does not reach a downstream attached after the completion.
- U20. A downstream cancels its own subscription, one downstream and then the last of two: the
  upstream subscription's log after each (nothing; `cancel`), and whether an element the upstream
  delivers afterwards is still sent to the subject.
- U21. Demand, subject a `PassthroughSubject`: two downstreams, `.max(1)` and `.unlimited`; the
  upstream delivers 1, 2, 3; each downstream's log under its own key.
- U22. Two multicast publishers over one subject: `a = upstream1.multicast(subject: s)` and
  `b = upstream2.multicast(subject: s)`, a downstream attached to `b` only, `connect()` on `a`
  only, one element from `upstream1`: whether the downstream of `b` receives it (the subject is
  shared as given; each publisher isolates it).
- U23. Two multicast publishers from one closure: `multicast(_:)` called twice on the same
  upstream with the same counting closure, a downstream attached to each, `connect()` on the
  first only: the closure's counter, which downstream receives the upstream's element.
- U24. One object, two references: `let b = a` for a multicast publisher `a`; the downstream is
  attached through `b`, `connect()` called through `a`; the downstream receives the element.
- U25. The synchronous upstream, as the pages' example without the random numbers:
  `["First", "Second", "Third"].publisher.multicast { PassthroughSubject<String, Never>() }` and
  the same with `multicast(subject:)`, two sinks; each sink's values under its own key before
  `connect()` (none) and after it (the three strings), and whether each sink received `.finished`.
- U26. The synchronous upstream and a sink attached after `connect()` returned, subject a
  `PassthroughSubject`: what it receives (`.finished` only; nothing; the strings again), and the
  count of subscriptions to the wrapped sequence publisher.
- U27. The subscription a downstream is handed, subject a `PassthroughSubject`: its `description`
  and whether its `combineIdentifier` differs between two downstreams (the subject's own
  subscription, described in `docs/spec/Combine/Subjects.md`, or one of the multicast publisher).
- U28. Lifetimes: whether the multicast publisher keeps the subject of the closure form alive
  between calls (a weak reference to the subject the closure returned, read while the probe holds
  only the publisher); whether, after the probe dropped the publisher and kept the connection and
  the downstream, an element from the upstream still reaches the downstream; whether the subject
  given to `multicast(subject:)` is released when the publisher and the connection are dropped.
- U29. `Publishers.Multicast(upstream:createSubject:)` used directly behaves as the closure form:
  the counter after two subscribers and `connect()`, and each downstream's log for one element,
  set beside U3 and U11.

### S: share() and Publishers.Share

Publisher under test: `upstream.share()`, the upstream the manual upstream with an error
enumeration as failure, unless stated.

- S1. Building: `upstream` of the result is the publisher given (by `===`), also through
  `Publishers.Share(upstream:)`; whether the operator or the initializer subscribes to the
  upstream (its log directly after each returned).
- S2. The first subscriber: after `subscribe(downstream)`, how many subscribers the upstream has
  received (one, at once: the implicit connection; none), whether that subscriber is the
  downstream itself or another object and whether it is an `AnySubscriber`; and, once the upstream
  handed over its subscription, whether the downstream has its subscription (it had it before; it
  gets it now).
- S3. What the upstream subscription is asked for, and when: its log directly after it was handed
  over, with a downstream that has requested nothing (nothing; `.unlimited`), and after that
  downstream requests `.max(2)` (`request(.max(2))`; `request(.unlimited)`; unchanged).
- S4. The second subscriber: the upstream's count of subscribers after a second downstream
  attached (still one; two).
- S5. Elements, two downstreams with demand: the upstream delivers 1, 2, 3 (three deliveries in
  all); each downstream's log under its own key; what `receive(_:)` returned to the upstream for
  each.
- S6. Demand: two downstreams, `.max(1)` and `.unlimited`; the upstream delivers 1, 2, 3; each
  log. Then the first requests `.max(1)` again and the upstream delivers 4: whether it receives 4,
  2, or nothing.
- S7. An element while no downstream has demand, then a request: whether the element arrives
  afterwards (dropped; kept).
- S8. A late subscriber: attached after the upstream delivered 1; the upstream then delivers 2;
  the late downstream's log (2 only; 1 and 2).
- S9. Completion and failure: the upstream sends `.finished`, and in a second probe a failure;
  each of two downstreams, one with demand and one without, receives it or not.
- S10. A subscriber attached after the upstream finished: what it receives (a subscription and
  `.finished`; nothing), whether its subscription is `Subscriptions.empty`, and whether the
  upstream receives a second subscriber for it (the publisher connects once only; it connects
  again). The same after a failure.
- S11. One of two downstreams cancels: the upstream subscription's log (nothing); the upstream
  delivers an element; the other still receives it and the cancelled one does not.
- S12. The last downstream cancels (one downstream; and the second of two): the upstream
  subscription's log (`cancel`; nothing).
- S13. A new subscriber after the last one cancelled: whether the upstream receives a second
  subscriber (the publisher connects again; it does not), and what the new downstream receives
  when the upstream delivers an element to each subscriber it kept.
- S14. The synchronous upstream, `[1, 2, 3].publisher.share()` wrapped to count subscriptions: the
  first sink's values and completion directly after it attached (the pages say it uses up the
  sequence: 1, 2, 3 and `.finished`); the second sink's, attached afterwards, under its own key
  (`.finished` only; nothing; 1, 2, 3 again); the count of subscriptions to the sequence publisher
  (one; two).
- S15. The synchronous upstream and a first downstream without demand: its log after it attached
  (a subscription only); what it receives after requesting `.unlimited` (1, 2, 3 and `.finished`;
  only `.finished`; nothing), which shows whether the sequence was already used up with no one
  listening.
- S16. Equality: `a == a` for one object; `a == b` and `a != b` for `let b = a`; for two results of
  two `share()` calls on the same upstream object; and for two results over two `Just(1)`, which
  are equal as values. The page says only identity counts.
- S17. One object, two references: a downstream attached through `b` (`let b = a`) and one through
  `a`; the upstream's count of subscribers (one) and each downstream's log for one element. And
  two results of two `share()` calls on one manual upstream, a downstream on each: the upstream's
  count (two).
- S18. A subscriber attached from inside another's `receive(_:)`: the first downstream, on
  receiving 1, attaches a second downstream with demand; whether the second receives 1; then the
  upstream delivers 2; the second's log.
- S19. The subscription a downstream is handed: `description`, the labels of the mirror's
  children and the display style, the text of the playground description, whether the three
  conformances are present, and whether two downstreams' subscriptions have different
  `combineIdentifier`s.
- S20. Lifetimes: whether the publisher keeps a downstream alive that nothing else holds; whether
  the downstream is released after it cancels and after `.finished`; whether, after the probe
  dropped every reference to the share publisher while a downstream it holds is attached, an
  element from the upstream still reaches the downstream, and whether the upstream subscription
  was cancelled by the drop.
- S21. The equivalence the pages state: the steps of S2, S4, S5, S9, S10, S12, and S13 run against
  `upstream.multicast { PassthroughSubject<Int, E>() }.autoconnect()`, each in a probe of its own
  with the same records, so that the goldens of the two forms can be set side by side. Nothing in
  the pages says the two agree in every step.

### A: autoconnect() and Publishers.Autoconnect

Publisher under test: `connectable.autoconnect()`, the upstream the manual connectable, unless
stated.

- A1. Building: `upstream` of the result is the connectable given (by `===`), also through
  `Publishers.Autoconnect(upstream:)`; the connectable's log directly after the operator and the
  initializer returned (empty; a `connect`).
- A2. The first subscriber: the connectable's log after `subscribe(downstream)` returned: whether
  it holds one `receive(subscriber:)` and one `connect()`, and in which order (the subscriber is
  handed on first and the connection made after; the connection first).
- A3. The same order observed through its effect, with a connectable of Combine:
  `[1, 2, 3].publisher.makeConnectable().autoconnect()` and a sink; the sink's values and
  completion directly after it attached (1, 2, 3 and `.finished`; nothing).
- A4. What the connectable is handed: whether the subscriber in its `receive(subscriber:)` is the
  downstream itself (same `combineIdentifier`) or another object, and whether it is an
  `AnySubscriber`.
- A5. The second subscriber: the count of `connect()` in the connectable's log after a second
  downstream attached while the first is attached (still one; two), and the count of
  `receive(subscriber:)` (two).
- A6. Disconnecting when the only downstream cancels: the log of the connection the manual
  connectable returned (`cancel` once; nothing) and its deinitialization flag.
- A7. Disconnecting with two downstreams: the connection's log after the first cancels (nothing;
  `cancel`) and after the second cancels (`cancel`; nothing).
- A8. Connecting again: after the state of A6, a new downstream attaches; the count of `connect()`
  (two; still one), and whether the new downstream receives an element sent through the
  connectable's subject.
- A9. Completion: the connectable's subject sends `.finished` to one downstream; the connection's
  log and its deinitialization flag afterwards (`cancel`; released without `cancel`; still held);
  then a new downstream attaches: the count of `connect()`. The same with a failure.
- A10. How long the connection is held: the deinitialization flag of the connection while a
  downstream is attached (not set); after the probe dropped the autoconnect publisher while the
  downstream it holds stays attached; and after the downstream was dropped too.
- A11. Passing through: the downstream's requests as the connectable's subject sees them (the
  demand of each value's delivery: a downstream with `.max(1)` receives one of two values), the
  values, `.finished`, and the demand returned; the subscription the downstream is handed
  (`description`; whether its `combineIdentifier` equals that of the subscription the subject
  gives a subscriber attached directly, which `docs/spec/Combine/Subjects.md` describes).
- A12. A downstream that cancels inside `receive(subscription:)`: the connectable's log (whether
  `connect()` was still called) and the connection's log.
- A13. Two autoconnect publishers over one connectable: `autoconnect()` called twice on the same
  manual connectable, a downstream on each; the count of `connect()` (two; one). And one
  autoconnect object reached through two references with a downstream on each (one).
- A14. `subscribe(_:)` and `receive(subscriber:)` called directly on the autoconnect publisher:
  the connectable's log is the same for both.
- A15. `autoconnect()` over a multicast publisher, subject a `PassthroughSubject`, upstream the
  manual upstream: after the first downstream attached, the upstream's count of subscribers
  (one); one element reaches the downstream; after the downstream cancelled, the upstream
  subscription's log.
- A16. A downstream attached while the connection is being made: the manual connectable, inside
  its `connect()`, lets the probe attach a second downstream to the autoconnect publisher (last
  step, alone): the count of `connect()` where that call returned. Answered by the oracle run of
  2026-11-28 (cycle 34): the call ended the process ("Ended the process"); the same arrangement
  with the second downstream attached to the connectable itself bounds it.

### X: together

- X1. The pages' own arrangement without the queue: `Just("Sent").share().makeConnectable()`, two
  sinks attached, then `connect()`; each sink's values and completion under its own key before
  `connect()` (nothing) and after it (the string; `.finished` or not).
- X2. The same without `makeConnectable()`: `Just("Sent").share()` and two sinks attached one
  after the other; the first's values and the second's under their own keys (the page says the
  first receives everything and completes the publisher before the second attaches).
- X3. `sink` and its `AnyCancellable` on each of the four publishers over the manual upstream or
  the manual connectable: releasing the sink's `AnyCancellable` has the effect on the upstream
  subscription, or on the connection, that M20, U20, S12, and A6 record for a downstream that
  cancels.
- X4. `eraseToAnyPublisher()` of each of the four publishers: a downstream attached through the
  erased publisher and one attached directly are served by the same connection (for
  `Publishers.MakeConnectable`, `connect()` on the value that was erased; one upstream
  subscriber in each case).
- X5. An operator after a connectable publisher: `upstream.makeConnectable().map { $0 * 2 }` with a
  downstream attached to the mapped publisher and `connect()` called on the connectable value kept
  beside it; the downstream receives the doubled element only after `connect()`.
- X6. A subject as the upstream: `PassthroughSubject<Int, Never>().makeConnectable()`; a value
  sent into the subject before `connect()` and one after it, with a downstream with demand
  attached throughout (the first is not received and is not delivered later; it is).
- X7. `multicast(subject:)` after `share()`, and `share()` after `share()`, over the manual
  upstream: the upstream's count of subscribers for two downstreams (one) and each downstream's
  log for one element.

## Answers of the oracle run

The public goldens of 2026-11-28 answer the items as follows; probe names are those of "Probes
per item". The implementation follows each answer.

The shape the answers share: a multicast publisher makes its one subject the first time a
subscriber attaches or `connect()` runs, attaches each subscriber to that subject through a
subscription of its own, and `connect()` is `upstream.subscribe(subject)`, so the upstream sees
the subject's subscriber and the connection is that call's `AnyCancellable`.
`Publishers.MakeConnectable` is a multicast publisher over a `PassthroughSubject` of its own, which
copies of the structure share. `Publishers.Share` is a multicast publisher over a
`PassthroughSubject` behind an autoconnect publisher.

- K1 to K4, K6: the five compile probes built on the Mac. K5: see the item.
- M1: neither the operator nor the initializer subscribes (`make_connectable_build`).
- M2, M3: the downstream gets its subscription at once and the upstream nothing; a request before
  `connect()` reaches no upstream (`make_connectable_subscribe_before_connect`,
  `make_connectable_request_before_connect`).
- M4 to M6: `connect()` subscribes the upstream once, with or without downstreams, with a
  subscriber that is not an `AnySubscriber` and not a downstream (`make_connectable_connect_one`,
  `make_connectable_connect_two`, `make_connectable_connect_without_downstream`).
- M7: the upstream subscription is asked for `.unlimited` once any downstream has asked for
  anything, before or after `connect()`, and for nothing until then
  (`make_connectable_upstream_demand_none`, `_max2`, `_unlimited`, `_late_request`).
- M8 to M10: what reaches each downstream is bounded by its own demand; elements past it are
  dropped, not kept; the upstream gets `.none` back for every element (`make_connectable_values`,
  `_values_returned_demand`, `_values_past_demand`, `_independent_demands`).
- M11: `.finished` reaches every downstream, with demand or without (`make_connectable_finished`).
- M12: a late downstream gets a subscription at once, no new upstream subscriber, and only what
  comes after its request (`make_connectable_late_downstream`).
- M13: after the completion a downstream gets a subscription of the publisher (not
  `Subscriptions.empty`) and then `.finished`; no new upstream subscriber
  (`make_connectable_after_finished`).
- M14, M15: `cancel()` on the connection cancels the upstream subscription once, tells no
  downstream, and later elements reach no one (`make_connectable_cancel_connection`,
  `_cancel_twice`).
- M16: dropping the connection cancels as `cancel()` does; a connection never bound cancels the
  upstream subscription as soon as it is handed over, without a request
  (`make_connectable_drop_connection`, `_connection_never_bound`).
- M17: the connection is an `AnyCancellable` (`make_connectable_connection_kind`).
- M18, M19: every `connect()` subscribes the upstream again, held or cancelled, and each
  subscription feeds the downstreams (`make_connectable_connect_twice`, `_connect_twice_deliver`,
  `_connect_after_cancel`).
- M20: a downstream's cancel never cancels the upstream subscription
  (`make_connectable_downstream_cancels`, `_two_downstreams_cancel`).
- M21: copies share one connection; two results of the operator do not
  (`make_connectable_copies`, `_two_results`).
- M22 to M24: a synchronous upstream delivers at `connect()` what the downstreams asked for, drops
  the rest, and completes; with no downstream at `connect()` it waits, and a late downstream's
  request gets all of it, from the one subscription (`make_connectable_sequence`, `_just`,
  `_sequence_late`, `_sequence_demand_one`).
- M25: each downstream's subscription has its own identifier, describes itself as `Multicast` in
  its description and playground description, and has a mirror without children or display
  style (`make_connectable_subscription_identity`, `_subscription_description`).
- M26: the downstream stays alive before and after `connect()`, after its cancel, after
  `.finished`, and after `cancel()` on the connection; the kept upstream subscriber reaches the
  downstream after the publisher value is dropped (`make_connectable_keeps_downstream`,
  `_releases_after_cancel`, `_releases_after_finished`, `_releases_after_connection_cancel`,
  `_chain_after_drop`).
- M27: `connect()` inside `receive(subscription:)` returns and subscribes the upstream
  (`make_connectable_connect_in_receive_subscription`).
- U1, U2: `upstream` and `createSubject` are the values given; neither the operators nor the
  initializer call the closure or subscribe (`multicast_properties_*`, `multicast_build_*`).
- U3, U4: the closure runs once in all, at the first subscribe or `connect()`, and that one
  subject serves every subscriber (`multicast_closure_calls`, `_closure_calls_connect_first`,
  `_subject_per_subscriber`).
- U5: a subscriber attaches to the subject at once through another object that is not an
  `AnySubscriber`, and has its subscription at once (`multicast_subscribe_before_connect_*`).
- U6, U7: what the subject itself publishes before `connect()` reaches the downstream, a
  `CurrentValueSubject`'s current value included (`multicast_subject_send_before_connect`,
  `multicast_current_value_subject`).
- U8 to U10: the subject is sent one subscription per `connect()`, and what it requests, or
  cancels, is what the upstream sees (`multicast_connect_one_*`, `multicast_upstream_demand_*`,
  `multicast_subject_cancels_subscription`).
- U11, U12: the subject is sent each element and the completion once
  (`multicast_values_two_*`, `multicast_finished_*`, `multicast_failure_*`).
- U13: as M13, and the closure is not called again (`multicast_after_finished_*`).
- U14 to U16: as M14 to M17; the subject keeps its downstreams after the cancel
  (`multicast_cancel_connection_*`, `_cancel_twice`, `_drop_connection`,
  `_connection_never_bound`, `_connection_kind`).
- U17 to U19: every `connect()` subscribes the upstream again and sends the same subject another
  subscription; after a completed `PassthroughSubject` nothing more reaches a downstream
  (`multicast_connect_twice_*`, `_connect_after_cancel_*`, `_connect_after_finished`).
- U20, U21: as M20 and M10 (`multicast_downstream_cancels`, `_two_downstreams_cancel`,
  `_independent_demands`).
- U22 to U24: a subject given to two publishers is shared as given; two publishers from one
  closure have a subject each; two references are one publisher
  (`multicast_two_publishers_one_subject`, `_two_publishers_one_closure`, `_two_references`).
- U25, U26: as M22 and M23 (`multicast_sequence_*`, `_sequence_late`).
- U27: as M25 (`multicast_subscription`).
- U28: the publisher keeps the subject the closure made; elements still flow after the publisher
  is dropped; a given subject is released with the publisher and the connection
  (`multicast_keeps_closure_subject`, `_after_publisher_dropped`, `_releases_given_subject`).
- U29: the initializer behaves as the closure form (`multicast_init_direct`).
- S1 to S4: no subscription at building; the first subscriber is attached and then the upstream
  subscribed, once for all subscribers; the upstream subscription is asked for `.unlimited` at
  the first request of any downstream (`share_build`, `share_first_subscriber`,
  `share_upstream_demand`, `share_second_subscriber`).
- S5 to S9: as M8 to M12 (`share_values_two`, `_independent_demands`, `_value_without_demand`,
  `_late_subscriber`, `_finished`, `_failure`).
- S10: after a completion a subscriber gets a subscription and the completion, and the upstream
  is not subscribed again (`share_after_finished`, `share_after_failure`).
- S11 to S13: the upstream subscription is cancelled when the last attached downstream cancels,
  and a subscriber after that subscribes the upstream again (`share_one_of_two_cancels`,
  `share_last_cancels_*`, `share_resubscribe_after_cancel`).
- S14, S15: the first sink takes the whole synchronous sequence, the second gets `.finished`
  only; one subscription in all (`share_sequence`, `share_sequence_without_demand`).
- S16, S17: equality is identity; two references are one publisher, two results two
  (`share_equality_*`, `share_two_references`, `share_two_results`).
- S18: a subscriber attached inside another's `receive(_:)` misses that element
  (`share_subscribe_inside_receive`).
- S19: description and playground description `Multicast`, not `CustomReflectable`, an
  identifier of its own (`share_subscription`).
- S20: as M26 (`share_keeps_downstream`, `_releases_after_cancel`, `_releases_after_finished`,
  `_after_publisher_dropped`).
- S21: every `share_equivalent_*` golden equals the one of its `share()` counterpart.
- A1 to A5: no connection at building; the subscriber is handed on first and `connect()` made
  after, once while any subscriber is attached, through an object that is not an `AnySubscriber`
  (`autoconnect_build`, `_first_subscriber`, `_make_connectable_sequence`,
  `_subscriber_identity`, `_second_subscriber`).
- A6 to A8: the connection is cancelled and released when the last attached downstream cancels,
  and the next subscriber connects again (`autoconnect_only_downstream_cancels`,
  `_two_downstreams_cancel`, `_reconnect`).
- A9, A10: a completion keeps the connection held and the next subscriber makes no new one; the
  connection stays held while the subscription lives, whatever the probe dropped
  (`autoconnect_finished`, `_failure`, `_connection_lifetime`).
- A11: requests, values, the returned demand, and the completion pass through; the subscription
  has the upstream subscription's description and playground description and is not
  `CustomReflectable` (`autoconnect_passes_through`, `autoconnect_subscription`).
- A12: a cancel inside `receive(subscription:)` comes before the connection, which is made and
  stays held (`autoconnect_cancel_in_receive_subscription`).
- A13, A14: two autoconnect publishers connect once each; two references, and
  `receive(subscriber:)` called directly, behave as one (`autoconnect_two_publishers`,
  `_two_references`, `_receive_subscriber_direct`).
- A15: as S12 (`autoconnect_multicast`). A16: see "Ended the process".
- X1 to X7: as the items they combine (`together_*`).

A documented statement the simulator contradicts elsewhere: `docs/spec/Combine/Subjects.md`
records the mirror of a `PassthroughSubject` subscription as one child `some` with the display
style `optional`. `autoconnect_subscription` reads that mirror from the subscription itself and
records the children `parent`, `downstream`, `demand`, `subject` and no display style, as
`Combine/Published/publisher_subscription_mirror` does for the subscription of `@Published`; the
Subjects probes read it through an optional, whose own mirror is the one child `some`. Nashi's
`PassthroughSubject` subscription now has the four children, and the Subjects probes pass as
before.

## Boundaries and interactions of each symbol

The items above are grouped by behavior; for each of the 41 symbols the normal case, the boundary,
and the interaction with another API are these.

- `ConnectablePublisher` and `connect()`. Normal: a subscriber attached, `connect()`, elements (M4,
  M8, U8, U11). Boundary: no subscriber at `connect()` (M6, U3), `connect()` twice and after
  `cancel()` (M18, M19, U17, U18), the connection cancelled twice or dropped (M15, M16, U15), a
  conforming type of the probe (A1, A2), the existential (K3). Interaction: with `sink`, with
  `Just` and sequence publishers, with `eraseToAnyPublisher()` and `map` (M22, U25, X1, X4, X5).
- `autoconnect()`, `Publishers.Autoconnect`, its conformance, type aliases, `upstream`,
  `init(upstream:)`, and `receive(subscriber:)`. Normal: the first subscriber connects (A1, A2,
  A4, A11, A14). Boundary: the second subscriber, the last cancellation, a completed upstream, a
  subscriber that cancels at once, a subclass (A5 to A10, A12, K5). Interaction: over
  `Publishers.MakeConnectable` and `Publishers.Multicast`, with `sink` (A3, A15, S21, X3).
- `makeConnectable()`, `Publishers.MakeConnectable`, its two conformances, type aliases,
  `init(upstream:)`, `receive(subscriber:)`, and `connect()`. Normal: M1 to M5, M8, M11.
  Boundary: no demand and partial demand (M7, M9, M10, M24), late subscribers (M12, M13, M23),
  copies (M21), a failing upstream through the initializer (K1), an upstream whose output is
  `Void` or an optional (the element passes unchanged). Interaction: `share()` before it, a
  subject or a synchronous publisher as the upstream, `autoconnect()` after it (X1, X6, M22, A3).
- `multicast(_:)`, `multicast(subject:)`, `Publishers.Multicast`, its two conformances, type
  aliases, `upstream`, `createSubject`, `init(upstream:createSubject:)`, `receive(subscriber:)`,
  and `connect()`. Normal: U1, U5, U8, U11, U12, U25. Boundary: how often the closure runs, no
  subscriber, a subject that requests nothing or little, late subscribers, a completed subject
  (U2 to U4, U9, U13, U19, U26). Interaction: `PassthroughSubject`, `CurrentValueSubject`, and a
  subject of the probe; values sent into the subject by hand; one subject under two publishers;
  `autoconnect()` (U6, U7, U22, A15, S21).
- `share()`, `Publishers.Share`, its two conformances, type aliases, `upstream`,
  `init(upstream:)`, `receive(subscriber:)`, and `==`. Normal: S1, S2, S4, S5, S9, S16. Boundary:
  no demand, a late subscriber, a subscriber after the completion, the last cancellation and a
  subscriber after it, a synchronous upstream, equal upstream values that are different objects
  (S3, S6 to S8, S10, S12 to S16). Interaction: `makeConnectable()` after it, `sink`, the stated
  equivalent built from `multicast` and `autoconnect()`, another `share()` (X1 to X3, X7, S21).

## Probes per item

Written by the probe author from the items above (PROMPT.md §4.4); no statement of a
behavior above was changed. Probe names are relative to `conformance/probes/Combine/Connectable/`.
Each Unspecified item names the public probes whose goldens are to settle it (R59 of
`.claude/agents/nashi-probe-author.md`); "and a holdout probe" marks an item one of whose named
public probes has a sibling in the holdout, as the holdout files name it. Holdout probes are counted
but never named here (PROMPT.md §7.4). The probes asked for as "last step, alone" record `before`,
make that one call, and then record only what the call left; each makes one such call. The separate
probes M18 and U17 ask for (`make_connectable_connect_twice_deliver`,
`multicast_connect_twice_deliver`) hand over the subscriptions and deliver one element after the
second `connect()`, as those items say.

How the probes realize "Means of observation": every probe that uses them carries in its own source
the manual upstream (`Source`, whose subscriptions `UpSub` are named `up subscription 0`, `1`, ...
in the order of `receive(subscriber:)`), the downstream (`Down`), the logging subject (`LSubject`,
which requests `.unlimited` from each subscription it is sent unless the probe sets otherwise), the
manual connectable (`Conn`, whose connections `Ticket` log `cancel()` and set a flag when
deinitialized), and a wrapper (`Counted`) that counts subscriptions to a synchronous upstream. Every
log line starts with the step of the probe in which it was written (`[connect]`, `[value]`, ...), so
that what arrived only after a step can be read from it. Whether a subscriber is an `AnySubscriber`
and whose `combineIdentifier` it has (a downstream's name, or `other`) is recorded under `upstream
saw`, `conn saw`, or in the subject's log line; no identifier itself is recorded. The description,
mirror, and playground description of a subscription are recorded only where it conforms to the
protocol concerned. Where two downstreams are attached, each has its own log under its own key, and
the shared log and the list of subscribers seen are recorded sorted (`events sorted`, `upstream saw
sorted`), so that no recorded value depends on which subscriber was served first (R65 of
`.claude/agents/nashi-probe-author.md`).

- K1: answered by the oracle's build; the probe records only `compiles`:
  `compile_make_connectable_init_failing`.
- K2: answered by the oracle's build; the probe records only `compiles`: `compile_result_types`.
- K3: answered by the oracle's build; the probe records only `compiles`:
  `compile_existential_connectable`.
- K4: answered by the oracle's build; the probe records only `compiles`:
  `compile_share_not_equatable_upstream`.
- K5: answered by the diagnostic of the oracle's build (K5); no probe remains.
- K6: answered by the oracle's build; the probe records only `compiles`: `compile_multicast_forms`.
- M1: `make_connectable_build`.
- M2: `make_connectable_subscribe_before_connect`.
- M3: `make_connectable_request_before_connect`.
- M4: `make_connectable_connect_one`.
- M5: `make_connectable_connect_two`.
- M6: `make_connectable_connect_without_downstream`.
- M7: `make_connectable_upstream_demand_none`, `make_connectable_upstream_demand_max2`,
  `make_connectable_upstream_demand_unlimited`, `make_connectable_upstream_demand_late_request`.
- M8: `make_connectable_values`, `make_connectable_values_returned_demand`, and a holdout probe.
- M9: `make_connectable_values_past_demand`, and a holdout probe.
- M10: `make_connectable_independent_demands`, and a holdout probe.
- M11: `make_connectable_finished`, and a holdout probe.
- M12: `make_connectable_late_downstream`.
- M13: `make_connectable_after_finished`, and a holdout probe.
- M14: `make_connectable_cancel_connection`, and a holdout probe.
- M15: `make_connectable_cancel_twice`.
- M16: `make_connectable_drop_connection`, `make_connectable_connection_never_bound`, and a holdout
  probe.
- M17: `make_connectable_connection_kind`.
- M18: `make_connectable_connect_twice`, `make_connectable_connect_twice_deliver`.
- M19: `make_connectable_connect_after_cancel`, and a holdout probe.
- M20: `make_connectable_downstream_cancels`, `make_connectable_two_downstreams_cancel`, and a
  holdout probe.
- M21: `make_connectable_copies`, `make_connectable_two_results`, and a holdout probe.
- M22: `make_connectable_sequence`, `make_connectable_just`, and a holdout probe.
- M23: `make_connectable_sequence_late`.
- M24: `make_connectable_sequence_demand_one`, and a holdout probe.
- M25: `make_connectable_subscription_identity`, `make_connectable_subscription_description`.
- M26: `make_connectable_keeps_downstream`, `make_connectable_releases_after_cancel`,
  `make_connectable_releases_after_finished`, `make_connectable_releases_after_connection_cancel`,
  `make_connectable_chain_after_drop`, and a holdout probe.
- M27: `make_connectable_connect_in_receive_subscription`.
- U1: `multicast_properties_closure`, `multicast_properties_subject`, `multicast_properties_init`.
- U2: `multicast_build_closure`, `multicast_build_subject`, `multicast_build_init`.
- U3: `multicast_closure_calls`, `multicast_closure_calls_connect_first`.
- U4: `multicast_subject_per_subscriber`, and a holdout probe.
- U5: `multicast_subscribe_before_connect_closure`, `multicast_subscribe_before_connect_subject`.
- U6: `multicast_subject_send_before_connect`, and a holdout probe.
- U7: `multicast_current_value_subject`, and a holdout probe.
- U8: `multicast_connect_one_closure`, `multicast_connect_one_subject`.
- U9: `multicast_upstream_demand_none`, `multicast_upstream_demand_max2`,
  `multicast_upstream_demand_unlimited`, `multicast_upstream_demand_passthrough`.
- U10: `multicast_subject_cancels_subscription`.
- U11: `multicast_values_two_closure`, `multicast_values_two_subject`, and a holdout probe.
- U12: `multicast_finished_closure`, `multicast_finished_subject`, `multicast_failure_closure`,
  `multicast_failure_subject`.
- U13: `multicast_after_finished_subject`, `multicast_after_finished_closure`.
- U14: `multicast_cancel_connection_closure`, `multicast_cancel_connection_subject`.
- U15: `multicast_cancel_twice`, `multicast_drop_connection`, `multicast_connection_never_bound`.
- U16: `multicast_connection_kind`.
- U17: `multicast_connect_twice_closure`, `multicast_connect_twice_subject`,
  `multicast_connect_twice_deliver`.
- U18: `multicast_connect_after_cancel_closure`, `multicast_connect_after_cancel_subject`, and a
  holdout probe.
- U19: `multicast_connect_after_finished`, and a holdout probe.
- U20: `multicast_downstream_cancels`, `multicast_two_downstreams_cancel`, and a holdout probe.
- U21: `multicast_independent_demands`, and a holdout probe.
- U22: `multicast_two_publishers_one_subject`, and a holdout probe.
- U23: `multicast_two_publishers_one_closure`.
- U24: `multicast_two_references`.
- U25: `multicast_sequence_closure`, `multicast_sequence_subject`, and a holdout probe.
- U26: `multicast_sequence_late`, and a holdout probe.
- U27: `multicast_subscription`.
- U28: `multicast_keeps_closure_subject`, `multicast_after_publisher_dropped`,
  `multicast_releases_given_subject`.
- U29: `multicast_init_direct`, and a holdout probe.
- S1: `share_build`.
- S2: `share_first_subscriber`.
- S3: `share_upstream_demand`.
- S4: `share_second_subscriber`.
- S5: `share_values_two`, and a holdout probe.
- S6: `share_independent_demands`, and a holdout probe.
- S7: `share_value_without_demand`.
- S8: `share_late_subscriber`, and a holdout probe.
- S9: `share_finished`, `share_failure`, and a holdout probe.
- S10: `share_after_finished`, `share_after_failure`.
- S11: `share_one_of_two_cancels`, and a holdout probe.
- S12: `share_last_cancels_one`, `share_last_cancels_two`.
- S13: `share_resubscribe_after_cancel`, and a holdout probe.
- S14: `share_sequence`, and a holdout probe.
- S15: `share_sequence_without_demand`, and a holdout probe.
- S16: `share_equality_same_object`, `share_equality_different_objects`, and a holdout probe.
- S17: `share_two_references`, `share_two_results`.
- S18: `share_subscribe_inside_receive`, and a holdout probe.
- S19: `share_subscription`.
- S20: `share_keeps_downstream`, `share_releases_after_cancel`, `share_releases_after_finished`,
  `share_after_publisher_dropped`.
- S21: `share_equivalent_first_subscriber`, `share_equivalent_second_subscriber`,
  `share_equivalent_values_two`, `share_equivalent_finished`, `share_equivalent_failure`,
  `share_equivalent_after_finished`, `share_equivalent_after_failure`,
  `share_equivalent_last_cancels_one`, `share_equivalent_last_cancels_two`,
  `share_equivalent_resubscribe_after_cancel`, and a holdout probe.
- A1: `autoconnect_build`.
- A2: `autoconnect_first_subscriber`.
- A3: `autoconnect_make_connectable_sequence`, and a holdout probe.
- A4: `autoconnect_subscriber_identity`.
- A5: `autoconnect_second_subscriber`.
- A6: `autoconnect_only_downstream_cancels`.
- A7: `autoconnect_two_downstreams_cancel`.
- A8: `autoconnect_reconnect`, and a holdout probe.
- A9: `autoconnect_finished`, `autoconnect_failure`.
- A10: `autoconnect_connection_lifetime`.
- A11: `autoconnect_passes_through`, `autoconnect_subscription`, and a holdout probe.
- A12: `autoconnect_cancel_in_receive_subscription`.
- A13: `autoconnect_two_publishers`, `autoconnect_two_references`.
- A14: `autoconnect_receive_subscriber_direct`.
- A15: `autoconnect_multicast`, and a holdout probe.
- A16: answered by the end of the process ("Ended the process"); bounded by
  `autoconnect_first_subscriber` and `autoconnect_connectable_subscribe_inside_connect`.
- X1: `together_just_share_make_connectable`, and a holdout probe.
- X2: `together_just_share`, and a holdout probe.
- X3: `together_sink_release_make_connectable`, `together_sink_release_multicast`,
  `together_sink_release_share`, `together_sink_release_autoconnect`, and a holdout probe.
- X4: `together_erased_make_connectable`, `together_erased_multicast`, `together_erased_share`,
  `together_erased_autoconnect`, and a holdout probe.
- X5: `together_map_after_make_connectable`, and a holdout probe.
- X6: `together_subject_make_connectable`, and a holdout probe.
- X7: `together_multicast_after_share`, `together_share_after_share`.

## Probes of each symbol

The items above give each symbol its normal case, a boundary, and an interaction, as "Boundaries and
interactions of each symbol" assigns them. These probes take the cases that section names and the
items do not:

- Output and Failure of Publishers.MakeConnectable: `make_connectable_optional_output`, and a
  holdout probe.
- receive(subscriber:) and init(upstream:) of Publishers.MakeConnectable:
  `make_connectable_receive_subscriber_direct`.
- Output and Failure of Publishers.Multicast: `multicast_optional_output`.
- receive(subscriber:) of Publishers.Multicast: `multicast_receive_subscriber_direct`, and a holdout
  probe.
- Output and Failure of Publishers.Share: `share_optional_output`.
- receive(subscriber:) and init(upstream:) of Publishers.Share: `share_receive_subscriber_direct`,
  and a holdout probe.
- Output and Failure of Publishers.Autoconnect: `autoconnect_optional_output`, and a holdout probe.

## Compile probes

One per entry of `api-docs` for the area, named there under `compileProbe`; the conformance to
`Publisher`, the two type aliases, and `receive(subscriber:)` of each publisher share
`compile_conformances_<Type>`, the conformance to `ConnectablePublisher` and `connect()` of the two
connectable publishers share `compile_<Type>_connect`, and the conformance to `Equatable` and `==`
of `Publishers.Share` share `compile_Share_equatable`. Each refers to the symbol with the documented
types (an operator called inside a generic function or assigned to a variable of its function type,
an initializer assigned to a variable of its function type, a property to a key path, a type passed
to a generic function that constrains it) and records `compiles`, so that a build on the Mac
confirms the signature and a build on Linux the declaration. K1 to K4 and K6 have compile probes of
their own ("Probes per item"); K5 was answered by a diagnostic of the build on the Mac and has none.

`compile_Autoconnect_init`, `compile_Autoconnect_upstream`,
`compile_ConnectablePublisher_autoconnect`, `compile_ConnectablePublisher_connect`,
`compile_MakeConnectable_connect`, `compile_MakeConnectable_init`, `compile_Multicast_connect`,
`compile_Multicast_createSubject`, `compile_Multicast_init`, `compile_Multicast_upstream`,
`compile_Publisher_makeConnectable`, `compile_Publisher_multicast_closure`,
`compile_Publisher_multicast_subject`, `compile_Publisher_share`, `compile_Share_equatable`,
`compile_Share_init`, `compile_Share_upstream`, `compile_conformances_Autoconnect`,
`compile_conformances_MakeConnectable`, `compile_conformances_Multicast`,
`compile_conformances_Share`, `compile_protocol_ConnectablePublisher`, `compile_type_Autoconnect`,
`compile_type_MakeConnectable`, `compile_type_Multicast`, `compile_type_Share`.

## Probes and holdout

204 public probes, 31 of them compile probes, and 51 holdout probes (20.0% of the 255). Every
Unspecified item has at least one public probe ("Probes per item"), except K5, which the
diagnostic of the oracle's build answered, and A16, whose call ended the process and which public
probes bound ("Ended the process").

Every holdout probe is the sibling of one public probe and names it in its header: the same calls in
the same order with other inputs (elements raised by 100, the other error case, other strings). The
51 siblings are of 51 different public probes, each named above under its item or its symbol, so no
behavior is observed by the holdout alone (R60 of `.claude/agents/nashi-probe-author.md`). No
holdout probe makes a call that the items ask for as "last step, alone".

## Ended the process

Source: the oracle run of 2026-11-28 (cycle 34) of this area. The public probe below ended the
oracle host's process; it was removed, and the probes named beside it bound the case (R64 of
`.claude/agents/nashi-probe-author.md`).

- `subscribe(_:)` of `Publishers.Autoconnect` called while that same autoconnect publisher's call
  of its upstream's `connect()` has not returned: the manual connectable, inside the `connect()`
  the autoconnect publisher made for its first downstream (one `receive(subscriber:)` already in
  the connectable's log, no connection returned yet), attaches a second downstream of the probe
  to the autoconnect publisher (probe `autoconnect_subscribe_inside_connect`, removed).
  Precondition: a subscriber is attached to a `Publishers.Autoconnect` while its own call of the
  upstream's `connect()` is in progress. Bounded by `autoconnect_first_subscriber` (the same
  state, `connect()` returns without the attach) and
  `autoconnect_connectable_subscribe_inside_connect` (the same state, the second downstream
  attached to the connectable itself instead of to the autoconnect publisher).

## Not probed

What a probe cannot ask, recorded so that the choice is on record as unobserved (R62).

- Whether `Publishers.Share` and `Publishers.Autoconnect` are connectable, whether
  `Publishers.MakeConnectable` has a public `upstream`, whether `makeConnectable()` exists for a
  publisher that can fail, and whether the publishers have conformances the pages do not list: a
  probe must build on both sides, so a use the pages say does not exist cannot be asked. Nashi
  declares what the pages show.
- `Timer.TimerPublisher`, the examples over `DispatchQueue` and the network, and anything that
  depends on real time: out of this area and not reproducible without a clock the probe owns.
- Subscribing, connecting, and cancelling from several threads at once: every probe runs on one
  thread.
- The order in which two subscribers of one publisher are served: the pages print it one way for
  `multicast` and `makeConnectable()` and the other way for `share()`, and no probe records it
  (R65). Where the code must choose, it serves subscribers in the order they attached; that
  choice is unobserved.
- What the text of a subscription's description, its mirror, and its playground description are
  for `Publishers.Autoconnect` when the subscription turns out to be the upstream's own (A11): it
  is then that of the upstream and belongs to the upstream's area.
- What the subscription of `Publishers.Autoconnect` describes itself as before the upstream has
  handed it a subscription: a downstream is handed that object only after then, so no public
  call reads it earlier. The implementation gives `Autoconnect` for both texts.
- What that subscription describes itself as after a cancel or a completion when the upstream's
  subscription would describe itself otherwise by then: the goldens (`share_after_finished`)
  show the upstream's text after a completion, and the implementation keeps the texts the
  upstream's subscription gave at that moment and lets the object go, because holding it would
  keep the subscription of a multicast publisher, which holds its subscriber, and so the whole
  chain, alive with no outside reference. Settled by an upstream subscription whose description
  changes after its cancel, read through `autoconnect()` after the downstream cancelled, and by
  a weak reference to an object the sink's closure captures, read after the sink of `s.share()`
  was cancelled and dropped.
- `Publishers.Autoconnect` after its only downstream cancelled inside `receive(subscription:)`
  (A12): the connection made then is held while no downstream is counted, and the
  implementation connects again for the next subscriber and drops the earlier connection
  without calling its `cancel()`; an `AnyCancellable` connection cancels itself as it is released.
  The same holds when the only downstream cancels later while `connect()` is still running. Settled by attaching a second downstream after the state of
  `autoconnect_cancel_in_receive_subscription` and recording `connects` and `released`.
- A downstream of `Publishers.Autoconnect` that cancels after it received a completion: the
  implementation counts it as leaving, so the last such cancel cancels the connection. Settled by
  the state of `autoconnect_finished` followed by `first.cancel()`, recording the connection's
  log.
- Two threads that reach a multicast publisher's subject for the first time at once: the
  implementation calls the closure outside its lock, so both may call it, and keeps the subject
  made first.
- The precondition under "Ended the process" is implemented as a trap of
  `Publishers.Autoconnect.receive(subscriber:)` on the thread whose call of the upstream's
  `connect()` from that same autoconnect publisher has not returned. A subscriber attached from
  another thread meanwhile is counted and attached without a trap and without a second
  `connect()`; unobserved, settled by attaching from a second thread while a manual connectable's
  `connect()` blocks the first, recording whether the process ends and the connectable's log.
