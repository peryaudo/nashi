<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Subjects

Spec memo for the protocol `Subject`, the classes `PassthroughSubject` and
`CurrentValueSubject`, the structure `AnyPublisher` with `eraseToAnyPublisher()`, and the two
members that take a subject: `subscribe(_:)` of `Publisher` and `AnySubscriber.init(_:)`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item names the public probe
that asks the oracle. Probe names are relative to `conformance/probes/Combine/Subjects/`;
holdout probes are counted but never named here (RULEBOOK R56).

## Sources

Fetched 2026-11-26 from developer.apple.com, one page at a time, more than one second apart,
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Subj] | https://developer.apple.com/documentation/combine/subject and its member pages `send(_:)`, `send()`, `send(subscription:)`, `send(completion:)` |
| [Pass] | https://developer.apple.com/documentation/combine/passthroughsubject and its member page `init()` |
| [Curr] | https://developer.apple.com/documentation/combine/currentvaluesubject and its member pages `init(_:)`, `value` |
| [AnyP] | https://developer.apple.com/documentation/combine/anypublisher and its member page `init(_:)` |
| [Erase] | https://developer.apple.com/documentation/combine/publisher/erasetoanypublisher() |
| [PSub] | https://developer.apple.com/documentation/combine/publisher/subscribe(_:)-3fk20 |
| [ASub] | https://developer.apple.com/documentation/combine/anysubscriber/init(_:)-3t3eh |

The oracle has not run a probe of this area yet, so no statement below rests on an oracle
observation. Statements about `Subscriptions.empty`, `CombineIdentifier`, `AnySubscriber`, and
the other `subscribe(_:)` rest on `docs/spec/Combine/Protocols.md`; statements about `Just`,
`Empty`, `Fail`, `AnyCancellable`, and the sink and assign methods rest on
`docs/spec/Combine/Sink.md`.

## Scope

- In: the 33 entries `api-docs/Combine.json` lists under the area `Combine/Subjects`: 15
  symbols with a page of their own, 7 conformances, and 11 members that a conformance requires
  and that have no page under the type (recorded with `requirementOf` and the protocol's page:
  `send(_:)`, `send(subscription:)`, `send(completion:)`, and `receive(subscriber:)` of each of
  the two subject classes; `description`, `playgroundDescription`, and `receive(subscriber:)`
  of `AnyPublisher`).
- The pages of those 11 members do not exist under the types (the site answers 404 for them);
  their declarations are the protocol's requirement written for the type, and the `where`
  clause recorded for the three `receive(subscriber:)` entries is the one the requirement
  implies.
- `Publisher.subscribe(_:)` and `AnySubscriber.init(_:)` each share their `name` with an entry
  of `Combine/Protocols`; an entry is identified by `name`, `kind`, `declaration`, and `where`.
- That `Subject` inherits `Publisher` and is bound to classes is part of its declaration, and
  is not recorded as a conformance entry.
- Not in `api-docs`: `Copyable` and `Escapable`, which [AnyP] lists under "Conforms To". No
  page lists `Sendable`, `Equatable`, or `CustomReflectable` for any type of this area, and
  none is declared.
- Out, left to their own areas: `Published` and `ObservableObject`, the connectable publishers
  that the article linked from [PSub] describes (`multicast`, `makeConnectable`, `share`), and
  every operator.

## Documented behavior

`Subject` [Subj]
- A protocol with the primary associated types `Output` and `Failure`, bound to classes, that
  inherits `Publisher`. It is a publisher into which outside callers put values.
- It requires `send(_:)`, which sends a value to the subscriber, `send(completion:)`, which
  sends a completion (finished or failed), and `send(subscription:)`, which hands the subject
  a subscription through which elements can be requested; that call lets the subject establish
  demand for a new upstream subscription.
- `send()` exists where `Output` is `Void` and sends a void value; it is not a requirement.
- The conforming types the page lists are `CurrentValueSubject` and `PassthroughSubject`.

`PassthroughSubject` [Pass]
- A final class, generic over `Output` and a `Failure` that is an `Error`, that is a
  `Publisher` and a `Subject`. It broadcasts elements to its downstream subscribers.
- It has no initial value and keeps no most recent element. It drops a value when it has no
  subscriber, or when its current demand is zero.
- `init()` takes nothing; its page has no text.

`CurrentValueSubject` [Curr]
- A final class with the same parameters and conformances. It wraps one value and publishes a
  new element whenever the value changes; unlike `PassthroughSubject` it keeps the most
  recently published element.
- `init(_:)` takes the initial value to publish.
- `value` can be read and set. `send(_:)` also updates it, which the page calls equivalent to
  setting `value` directly; setting `value` publishes the new element.

`AnyPublisher` [AnyP]
- A frozen structure, generic over `Output` and a `Failure` that is an `Error`, that is a
  `Publisher` and is `CustomStringConvertible` and `CustomPlaygroundDisplayConvertible`.
- It wraps another publisher, has no significant properties of its own, and passes the
  elements and the completion of that publisher through.
- `init(_:)` takes the publisher to wrap, whose `Output` and `Failure` are those of the result.
- Wrapping a subject keeps callers from reaching its `send(_:)`.

`eraseToAnyPublisher()` [Erase]
- Exists on every `Publisher` and returns an `AnyPublisher` of its `Output` and `Failure` that
  wraps it.
- The result does not have the publisher's own type: a cast of an erased `PassthroughSubject`
  back to `PassthroughSubject` fails, while the same cast of the subject itself succeeds.

`subscribe(_:)` taking a `Subject` [PSub]
- Exists on every `Publisher` for a subject of the same `Output` and `Failure`, attaches the
  subject to the publisher, and returns an `AnyCancellable`. The page says nothing else.

`AnySubscriber.init(_:)` taking a `Subject` [ASub]
- Takes a subject whose `Output` is the subscriber's `Input` and whose `Failure` is its
  `Failure`, and makes a type-erased subscriber of it. The page says nothing else.

## Unspecified: confirm with a probe

Each probe drives the subject, the erased publisher, or the erased subscriber with a subscriber
that logs every call it gets, a subscription that logs every `request(_:)` and `cancel()`, a
publisher driven by hand, or a `Subject` class of the probe's own that logs every `send`, and
records the log; the open answers differ in that log or in the value named below. A subscriber
that "asks for nothing" makes no request at all.

`PassthroughSubject` and `CurrentValueSubject`, one probe for each
- What a subscriber of the subject has received when subscribe(_:) returns and nothing was sent:
  `passthrough_subscribe_is_synchronous`; `current_value_subscribe_is_synchronous` and a holdout
  probe.
- How many values a subscriber of the subject that asked for a number of them receives:
  `passthrough_demand_limits_values` and a holdout probe; `current_value_demand_limits_values`.
- What becomes of values sent to the subject while its subscriber has asked for nothing, once
  the subscriber asks: `passthrough_values_before_demand`; `current_value_values_before_demand`
  and a holdout probe.
- Whether the demand the subscriber returns from receive(_:) is added to what it asked the
  subject for: `passthrough_receive_demand_adds` and a holdout probe;
  `current_value_receive_demand_adds`.
- Whether a subscriber of the subject that asked for one value and returns no demand receives a
  second value: `passthrough_receive_demand_none_stops`;
  `current_value_receive_demand_none_stops` and a holdout probe.
- Whether two requests to the subscription of the subject add up:
  `passthrough_demand_accumulates` and a holdout probe; `current_value_demand_accumulates`.
- What a subscriber of the subject receives when it asks again after a value was sent past its
  demand: `passthrough_demand_exhausted_then_request`;
  `current_value_demand_exhausted_then_request` and a holdout probe.
- Whether a request after an unlimited one changes what a subscriber of the subject receives:
  `passthrough_request_after_unlimited`; `current_value_request_after_unlimited`.
- Whether a value sent to the subject after .finished reaches the subscriber:
  `passthrough_value_after_finished` and a holdout probe; `current_value_value_after_finished`.
- Whether a value sent to the subject after a failure reaches the subscriber:
  `passthrough_value_after_failure`; `current_value_value_after_failure`.
- Whether a failure sent to the subject after .finished reaches the subscriber:
  `passthrough_completion_twice` and a holdout probe; `current_value_completion_twice`.
- Whether .finished sent to the subject after a failure reaches the subscriber:
  `passthrough_finished_after_failure`; `current_value_finished_after_failure`.
- What a subscriber that attaches to the subject after .finished receives without asking, and
  whether its subscription is Subscriptions.empty: `passthrough_subscribe_after_finished` and a
  holdout probe; `current_value_subscribe_after_finished`.
- What a subscriber with unlimited demand that attaches to the subject after a failure receives:
  `passthrough_subscribe_after_failure`; `current_value_subscribe_after_failure` and a holdout
  probe.
- Whether each of two subscribers that attach to the subject after .finished is finished:
  `passthrough_two_late_subscribers`; `current_value_two_late_subscribers`.
- Whether .finished reaches a subscriber of the subject that has asked for nothing:
  `passthrough_finished_without_demand` and a holdout probe;
  `current_value_finished_without_demand`.
- Whether a failure reaches a subscriber of the subject that has asked for nothing:
  `passthrough_failure_without_demand`; `current_value_failure_without_demand`.
- What a request does after the subject finished its subscriber:
  `passthrough_request_after_finished`; `current_value_request_after_finished`.
- Whether a value or a completion sent to the subject reaches a subscriber that cancelled its
  subscription: `passthrough_cancel_stops_values`; `current_value_cancel_stops_values` and a
  holdout probe.
- What a request does after the subscription of the subject was cancelled:
  `passthrough_request_after_cancel`; `current_value_request_after_cancel` and a holdout probe.
- Whether a second cancel() of the subscription of the subject changes anything for another
  subscriber: `passthrough_cancel_twice`; `current_value_cancel_twice`.
- What a subscriber of the subject that cancels while it receives a value receives afterwards:
  `passthrough_cancel_in_value` and a holdout probe; `current_value_cancel_in_value`.
- What a subscriber of the subject that cancels inside receive(subscription:) and then requests
  receives: `passthrough_cancel_in_subscription`; `current_value_cancel_in_subscription` and a
  holdout probe.
- Whether the demand of one subscriber of the subject limits what another receives:
  `passthrough_independent_demands`; `current_value_independent_demands` and a holdout probe.
- What one subscriber object attached to the subject twice receives for one value:
  `passthrough_same_subscriber_twice` and a holdout probe;
  `current_value_same_subscriber_twice`.
- Whether the subject gives each subscriber a subscription of its own, different from
  Subscriptions.empty and from the subject: `passthrough_subscription_identifier`;
  `current_value_subscription_identifier` and a holdout probe.
- Whether the subscription of the subject has a text, a mirror, and a playground description of
  its own: `passthrough_subscription_is_describable`;
  `current_value_subscription_is_describable`.
- The text of the subscription of the subject: `passthrough_subscription_description`;
  `current_value_subscription_description`.
- The child labels and the display style of the mirror of the subscription of the subject:
  `passthrough_subscription_mirror`; `current_value_subscription_mirror`.
- Whether the playground description of the subscription of the subject is a string, and its
  text: `passthrough_subscription_playground_description`;
  `current_value_subscription_playground_description`.
- What the subject without subscribers asks of a subscription it is sent:
  `passthrough_send_subscription_without_subscribers` and a holdout probe;
  `current_value_send_subscription_without_subscribers`.
- What the subject whose subscriber has unlimited demand asks of a subscription it is sent:
  `passthrough_send_subscription_with_demand`; `current_value_send_subscription_with_demand` and
  a holdout probe.
- When the subject asks a subscription it was sent before any subscriber for values: when a
  subscriber attaches, or when it requests: `passthrough_send_subscription_then_demand` and a
  holdout probe; `current_value_send_subscription_then_demand`.
- Whether the subject asks every subscription it was sent for values once a subscriber requests:
  `passthrough_two_upstream_subscriptions`; `current_value_two_upstream_subscriptions`.
- What the subject does with a subscription it is sent after .finished:
  `passthrough_send_subscription_after_finished`;
  `current_value_send_subscription_after_finished` and a holdout probe.
- Whether the subject cancels a subscription it was sent when it is sent .finished:
  `passthrough_finished_leaves_upstream`; `current_value_finished_leaves_upstream`.
- Whether the subject cancels a subscription it was sent when its only subscriber cancels:
  `passthrough_downstream_cancel_leaves_upstream`;
  `current_value_downstream_cancel_leaves_upstream`.
- Whether the subject cancels a subscription it was sent when the subject is deallocated:
  `passthrough_release_cancels_upstream`; `current_value_release_cancels_upstream`.
- Whether the subject keeps a subscriber alive that nothing else holds:
  `passthrough_keeps_subscriber_alive`; `current_value_keeps_subscriber_alive` and a holdout
  probe.
- Whether the subject and its subscription let go of a subscriber that cancels:
  `passthrough_releases_subscriber_on_cancel` and a holdout probe;
  `current_value_releases_subscriber_on_cancel`.
- Whether the subject and its subscription let go of a subscriber once it is finished:
  `passthrough_releases_subscriber_on_finished`;
  `current_value_releases_subscriber_on_finished`.
- Whether a subscriber that holds its subscription keeps the subject alive, and what it receives
  when nothing else holds the subject: `passthrough_release_while_subscribed`;
  `current_value_release_while_subscribed` and a holdout probe.

`CurrentValueSubject` only
- Whether setting value of a CurrentValueSubject to the value it has publishes again:
  `current_value_value_set_same_republishes`.
- Whether sending a CurrentValueSubject the value it has publishes again:
  `current_value_send_same_republishes` and a holdout probe.
- Whether send(_:) after .finished still changes value of a CurrentValueSubject:
  `current_value_value_after_send_after_finished` and a holdout probe.
- Whether setting value after .finished changes value of a CurrentValueSubject:
  `current_value_value_set_after_finished`.
- Whether send(_:) after a failure changes value of a CurrentValueSubject:
  `current_value_value_after_send_after_failure`.
- How often a CurrentValueSubject publishes when value is changed in place:
  `current_value_value_modify_in_place` and a holdout probe.
- How often a CurrentValueSubject of an array publishes when an element is appended to value:
  `current_value_value_array_append`.
- What a subscriber that asks later receives of the values set while it had asked for nothing:
  `current_value_value_set_without_demand`.
- Whether a second request gives the subscriber the value of a CurrentValueSubject a second
  time: `current_value_request_again` and a holdout probe.

`subscribe(_:)` taking a `Subject`
- What a subject attached with subscribe(_:) is sent when the publisher delivers a subscription,
  two values, and .finished: `subscribe_subject_forwards_values` and a holdout probe.
- What a subject attached with subscribe(_:) is sent when the publisher fails:
  `subscribe_subject_forwards_failure`.
- What subscribe(_:) with a subject hands the publisher: how many subscribers, whether an
  AnySubscriber, whether an object: `subscribe_subject_subscriber_type` and a holdout probe.
- Whether the subject receives the publisher's own subscription, so that its request reaches the
  publisher unchanged: `subscribe_subject_passes_subscription` and a holdout probe.
- Whether subscribe(_:) with a subject requests values from the publisher when the subject
  requests none: `subscribe_subject_requests_nothing_itself`.
- The demand the publisher gets back for each value it delivers to an attached subject:
  `subscribe_subject_returned_demand` and a holdout probe.
- Whether cancel() on the result cancels the publisher's subscription and stops values and the
  completion from reaching the subject: `subscribe_subject_cancel` and a holdout probe.
- Whether a second cancel() on the result reaches the publisher's subscription again:
  `subscribe_subject_cancel_twice`.
- What happens to a subscription the publisher delivers after cancel() on the result:
  `subscribe_subject_cancel_before_subscription`.
- Whether letting go of the result cancels the publisher's subscription and stops values from
  reaching the subject: `subscribe_subject_release_cancels` and a holdout probe.
- Whether a value the publisher delivers before any subscription reaches the subject:
  `subscribe_subject_value_before_subscription`.
- Whether a value the publisher delivers after .finished reaches the subject:
  `subscribe_subject_value_after_completion` and a holdout probe.
- Whether a second completion from the publisher reaches the subject:
  `subscribe_subject_completion_twice`.
- What happens to a second subscription the publisher delivers while the first is held:
  `subscribe_subject_second_subscription` and a holdout probe.
- Whether cancel() on the result after the publisher finished reaches the publisher's
  subscription: `subscribe_subject_cancel_after_completion`.
- Whether the attachment keeps the subject alive, and whether cancel() lets go of it:
  `subscribe_subject_keeps_subject`.
- Whether the attachment lets go of the subject when the publisher finishes:
  `subscribe_subject_releases_subject_on_completion`.
- What the subscriber of a PassthroughSubject receives when Just is attached to the subject:
  `subscribe_subject_just_to_passthrough` and a holdout probe.
- Whether a subscriber that attaches to a PassthroughSubject after Just was attached to it
  receives the value of Just: `subscribe_subject_just_before_downstream`.
- When the value of Just attached to a PassthroughSubject reaches a subscriber that asks only
  later: `subscribe_subject_just_downstream_without_demand`.
- Whether Just attached to a CurrentValueSubject without subscribers changes its value:
  `subscribe_subject_just_to_current_value` and a holdout probe.
- What the subscriber of a CurrentValueSubject receives, and the value, when Just is attached to
  the subject: `subscribe_subject_just_to_current_value_with_subscriber`.
- When a PassthroughSubject attached to a publisher requests values from it: at once, when a
  subscriber attaches, or when the subscriber requests:
  `subscribe_subject_demand_from_passthrough`.
- When a CurrentValueSubject attached to a publisher requests values from it: at once, when a
  subscriber attaches, or when the subscriber requests:
  `subscribe_subject_demand_from_current_value` and a holdout probe.

`AnySubscriber.init(_:)` taking a `Subject`
- Whether the subject receives the very subscription the AnySubscriber was given, so that its
  request reaches it unchanged: `any_subscriber_subject_forwards_subscription` and a holdout
  probe.
- Whether an AnySubscriber made of a subject requests values when the subject requests none:
  `any_subscriber_subject_requests_nothing_itself`.
- The demand receive(_:) of an AnySubscriber made of a subject returns:
  `any_subscriber_subject_returned_demand` and a holdout probe.
- Whether a value given to an AnySubscriber made of a subject before any subscription reaches
  the subject: `any_subscriber_subject_value_before_subscription`.
- Whether a value given to an AnySubscriber made of a subject after .finished reaches the
  subject: `any_subscriber_subject_value_after_completion` and a holdout probe.
- Whether a second completion given to an AnySubscriber made of a subject reaches the subject:
  `any_subscriber_subject_completion_twice`.
- What happens to a second subscription given to an AnySubscriber made of a subject:
  `any_subscriber_subject_second_subscription` and a holdout probe.
- Whether a completion given to an AnySubscriber made of a subject cancels the subscription it
  holds: `any_subscriber_subject_completion_leaves_subscription`.
- The description of an AnySubscriber made of a subject: `any_subscriber_subject_description`.
- Whether the description of an AnySubscriber made of a subject depends on the subject's type:
  `any_subscriber_subject_description_same_for_subjects`.
- The child labels and the display style of the mirror of an AnySubscriber made of a subject:
  `any_subscriber_subject_mirror`.
- Whether the playground description of an AnySubscriber made of a subject is a string equal to
  its description: `any_subscriber_subject_playground_description`.
- Whether two AnySubscribers made of one subject share an identifier, and whether it is the one
  of the subject object: `any_subscriber_subject_identifier` and a holdout probe.
- Whether an AnySubscriber made of a subject keeps the subject alive, also after a completion:
  `any_subscriber_subject_keeps_subject`.

`AnyPublisher`
- Whether the wrapped publisher is handed the very subscriber that was attached to the
  AnyPublisher: `any_publisher_subscriber_passthrough` and a holdout probe.
- Whether the subscriber of an AnyPublisher receives the wrapped publisher's own subscription,
  so that its requests and cancel() reach it unchanged: `any_publisher_subscription_passthrough`
  and a holdout probe.
- Whether the wrapped publisher gets back the demand the subscriber of the AnyPublisher returns:
  `any_publisher_returned_demand`.
- The description of an AnyPublisher: `any_publisher_description` and a holdout probe.
- Whether the description of an AnyPublisher depends on the publisher it wraps or on its own
  types: `any_publisher_description_same_for_publishers`.
- Whether the playground description of an AnyPublisher is a string equal to its description:
  `any_publisher_playground_description` and a holdout probe.
- Whether an AnyPublisher keeps the subject it wraps alive: `any_publisher_keeps_subject_alive`.
- Whether the result of eraseToAnyPublisher() keeps the subject alive:
  `erase_keeps_subject_alive`.
- Whether the subscriber still reaches the innermost publisher unchanged through two
  AnyPublishers: `any_publisher_wraps_any_publisher`.

`eraseToAnyPublisher()`
- Whether the publisher is handed the very subscriber that was attached to the result of
  eraseToAnyPublisher(): `erase_subscriber_passthrough`.

## Not probed

- Thread safety of any member; every probe runs on one thread.
- The order in which several subscribers of one subject receive one value, and the order in
  which a subject asks several subscriptions it was sent: no page promises one, so probes with
  two subscribers give each its own log, and `*_two_upstream_subscriptions` records the sorted
  log.
- A request for no values (`request(.none)`) on the subscription of a subject.
  `docs/spec/Combine/Sink.md` records that such a request on the subscription of `Just` ended
  the oracle host's process; no probe of this area makes one.
- Calls back into a subject from inside the subscriber's `receive(_:)` or
  `receive(completion:)` (a `send`, a new `subscribe`, a `request`, reading `value`): an
  implementation that locks may never return, and a probe that hangs gets no golden. Only
  `cancel()` from inside `receive(_:)` and from inside `receive(subscription:)` is probed.
- The `description` of the two subject classes and a mirror of `AnyPublisher`: none of them is
  listed as `CustomStringConvertible` or `CustomReflectable` there, so the result is the
  runtime's rendering of the type.
- The values (not the labels) of the children of the mirrors probed here.
- What the pages do not let a source that must build show: that a structure cannot conform to
  `Subject`, and that `send()` does not exist where `Output` is not `Void`.
- A probe above that ends the process on the Mac gets no golden (PROMPT.md §7.2) and is
  discarded in step 5; its item then moves here.

## Probes

284 probes: 227 public and 57 holdout (20.1%).

- 21 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or uses it from a local generic function with the documented
  constraints that is never called, so it does not reach an unimplemented body; it records one
  value because a probe that records nothing stops the run. The conformances of a type share
  one compile probe, and so do the members they require.
- 206 public behavior probes. 141 of them settle the Unspecified items above; their header
  starts with "Unspecified in the documentation". Every symbol with a page has at least a
  probe of the plain case, one of a boundary (a value or completion out of order, no demand, an
  optional or `Void` output, a failure type, a repeated call), and one that uses it with
  another API (`Just`, `Empty`, `Fail`, the sink and assign methods, `AnySubscriber` made of
  closures, `Subscriptions.empty`, `CombineIdentifier`, a hand-written publisher or subject).
- 57 holdout probes. Every one is a sibling of one public probe: the same statements and the
  same record keys, with another output type and other values, and where the probe has them
  another demand count or other subscription names, and a header that names that public
  probe. No public probe is named by two holdout probes. No behavior is observed by the
  holdout alone; the holdout has a sibling for 50 of the 141 public probes that settle an
  Unspecified item, as the list above says item by item, and for 7 other public probes.
- Types a probe needs (a logging subscriber, a logging subscription, a publisher driven by
  hand, a logging `Subject` class, an error) are declared inside the probe function, because
  all probes are compiled into one module. A demand is recorded as its `max`, or `unlimited`.
  Identifiers and the texts of types the frameworks do not document are never recorded, only
  comparisons of them and, for a subscription, its `description` when it has one.
- Probes that observe deallocation hold the object under test in a variable they set to `nil`
  or in a scope that ends, and keep the other objects alive with `withExtendedLifetime` up to
  the line that records, so that the compiler's choice of the last use does not move the
  observation.
- No probe depends on the locale, the time zone, the clock, the run loop, or the file system.

The files show the pairing: each holdout header ends with the name of its public sibling, and
a line-by-line comparison of the 57 pairs found no difference other than types and literal
inputs.

`tools/conform --holdout --no-write --modules Combine` built and ran the probes on Linux
against the declarations on 2026-11-26: every source of the area compiles, and it reported
`Combine/Subjects: public 0/227 PASS (227 NO_GOLDEN); holdout 0/57 PASS (57 NO_GOLDEN)`, since
the oracle has not run yet, with `Combine/Protocols` at 356/356 and 96/96 and `Combine/Sink` at
255/255 and 60/60 as before.

## Declarations

`Sources/Combine/` declares every entry of the area in `Subject.swift` (the protocol, `send()`,
`subscribe(_:)` taking a subject, and `AnySubscriber.init(_:)` taking a subject),
`PassthroughSubject.swift`, `CurrentValueSubject.swift`, and `AnyPublisher.swift` (the
structure and `eraseToAnyPublisher()`). Every body is `nashiUnimplemented("<Type.member>")`;
`harness/build-request` built them with 0 errors and 0 warnings.
