<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Subjects

Spec memo for the protocol `Subject`, the classes `PassthroughSubject` and
`CurrentValueSubject`, the structure `AnyPublisher` with `eraseToAnyPublisher()`, and the two
members that take a subject: `subscribe(_:)` of `Publisher` and `AnySubscriber.init(_:)`
(PROMPT.md §7.6 step 2). Every statement under "Documented behavior" is an own-words summary
of the cited page, except the one bullet marked "Oracle:", which records where a golden
contradicts the page; nothing is quoted. "Unspecified" marks what the pages do not say; each such
item names the public probe that asks the oracle and states the answer its golden records.
Probe names are relative to `conformance/probes/Combine/Subjects/`; holdout probes are counted
but never named here (PROMPT.md §7.4).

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

The oracle has run the probes of the area, and every public probe has a golden in
`conformance/goldens/Combine/Subjects/`. Where a golden settles an item the documentation
leaves open, the item below names the public probe and states its answer, and that golden is
the source (PROMPT.md §2.1 item 4 and R63 of `.claude/agents/nashi-implementer.md`). Statements
about `Subscriptions.empty`, `CombineIdentifier`, `AnySubscriber`, and the other `subscribe(_:)`
rest on `docs/spec/Combine/Protocols.md`; statements about `Just`, `Empty`, `Fail`,
`AnyCancellable`, and the sink and assign methods rest on `docs/spec/Combine/Sink.md`.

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
- Oracle: the simulator contradicts the equivalence once the subject has completed. `send(_:)`
  after `.finished` or after a failure leaves `value` as it was
  (`current_value_value_after_send_after_finished` records 1 after `send(1)`, `.finished`,
  `send(2)`; `current_value_value_after_send_after_failure` records the initial 0), while
  setting `value` after `.finished` still changes it (`current_value_value_set_after_finished`
  records 1). Nashi does what the simulator does (PROMPT.md §3). Setting `value` after a failure
  is not probed; see "Not probed".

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
that "asks for nothing" makes no request at all. After each item comes the answer the golden of
the named public probe records ("the oracle:"); where the two subject classes answer alike,
one answer covers both. Unless an item says otherwise the subscriber asks for unlimited values
in `receive(subscription:)`, a `PassthroughSubject` is sent 1, 2, ... and a
`CurrentValueSubject` starts at 0.

`PassthroughSubject` and `CurrentValueSubject`, one probe for each
- What a subscriber of the subject has received when subscribe(_:) returns and nothing was sent:
  `passthrough_subscribe_is_synchronous`; `current_value_subscribe_is_synchronous` and a holdout
  probe. The oracle: the subscription arrives before subscribe(_:) returns; a
  `PassthroughSubject` delivers nothing else, a `CurrentValueSubject` also delivers its current
  value at once.
- How many values a subscriber of the subject that asked for a number of them receives:
  `passthrough_demand_limits_values` and a holdout probe; `current_value_demand_limits_values`.
  The oracle: exactly that many (two of four), and for a `CurrentValueSubject` the current
  value delivered on the request counts as one of them.
- What becomes of values sent to the subject while its subscriber has asked for nothing, once
  the subscriber asks: `passthrough_values_before_demand`; `current_value_values_before_demand`
  and a holdout probe. The oracle: a `PassthroughSubject` has dropped them, and the request
  delivers nothing until the next value; a `CurrentValueSubject` delivers its current value (2,
  the last one sent) on the request, and nothing of the values before it.
- Whether the demand the subscriber returns from receive(_:) is added to what it asked the
  subject for: `passthrough_receive_demand_adds` and a holdout probe;
  `current_value_receive_demand_adds`. The oracle: it is added; asking for one and returning one
  each time gets every value.
- Whether a subscriber of the subject that asked for one value and returns no demand receives a
  second value: `passthrough_receive_demand_none_stops`;
  `current_value_receive_demand_none_stops` and a holdout probe. The oracle: it does not.
- Whether two requests to the subscription of the subject add up:
  `passthrough_demand_accumulates` and a holdout probe; `current_value_demand_accumulates`.
  The oracle: they add up; two requests of one give two values.
- What a subscriber of the subject receives when it asks again after a value was sent past its
  demand: `passthrough_demand_exhausted_then_request`;
  `current_value_demand_exhausted_then_request` and a holdout probe. The oracle: a
  `PassthroughSubject` delivers nothing on the request and the next value sent afterwards; a
  `CurrentValueSubject` delivers its current value (the one sent past the demand) on the
  request, and nothing of the next value.
- Whether a request after an unlimited one changes what a subscriber of the subject receives:
  `passthrough_request_after_unlimited`; `current_value_request_after_unlimited`. The oracle:
  it does not; every value arrives.
- Whether a value sent to the subject after .finished reaches the subscriber:
  `passthrough_value_after_finished` and a holdout probe; `current_value_value_after_finished`.
  The oracle: it does not.
- Whether a value sent to the subject after a failure reaches the subscriber:
  `passthrough_value_after_failure`; `current_value_value_after_failure`. The oracle: it does
  not.
- Whether a failure sent to the subject after .finished reaches the subscriber:
  `passthrough_completion_twice` and a holdout probe; `current_value_completion_twice`. The
  oracle: it does not; only the first completion arrives.
- Whether .finished sent to the subject after a failure reaches the subscriber:
  `passthrough_finished_after_failure`; `current_value_finished_after_failure`. The oracle: it
  does not.
- What a subscriber that attaches to the subject after .finished receives without asking, and
  whether its subscription is Subscriptions.empty: `passthrough_subscribe_after_finished` and a
  holdout probe; `current_value_subscribe_after_finished`. The oracle: a subscription, which is
  `Subscriptions.empty`, then `.finished` at once.
- What a subscriber with unlimited demand that attaches to the subject after a failure receives:
  `passthrough_subscribe_after_failure`; `current_value_subscribe_after_failure` and a holdout
  probe. The oracle: a subscription and then the failure; a `CurrentValueSubject` delivers no
  value.
- Whether each of two subscribers that attach to the subject after .finished is finished:
  `passthrough_two_late_subscribers`; `current_value_two_late_subscribers`. The oracle: each
  gets a subscription and `.finished`.
- Whether .finished reaches a subscriber of the subject that has asked for nothing:
  `passthrough_finished_without_demand` and a holdout probe;
  `current_value_finished_without_demand`. The oracle: it does.
- Whether a failure reaches a subscriber of the subject that has asked for nothing:
  `passthrough_failure_without_demand`; `current_value_failure_without_demand`. The oracle: it
  does.
- What a request does after the subject finished its subscriber:
  `passthrough_request_after_finished`; `current_value_request_after_finished`. The oracle:
  nothing; a value sent afterwards does not arrive either.
- Whether a value or a completion sent to the subject reaches a subscriber that cancelled its
  subscription: `passthrough_cancel_stops_values`; `current_value_cancel_stops_values` and a
  holdout probe. The oracle: neither does.
- What a request does after the subscription of the subject was cancelled:
  `passthrough_request_after_cancel`; `current_value_request_after_cancel` and a holdout probe.
  The oracle: nothing; a `CurrentValueSubject` does not deliver its value either.
- Whether a second cancel() of the subscription of the subject changes anything for another
  subscriber: `passthrough_cancel_twice`; `current_value_cancel_twice`. The oracle: it does
  not; the other subscriber still gets the value.
- What a subscriber of the subject that cancels while it receives a value receives afterwards:
  `passthrough_cancel_in_value` and a holdout probe; `current_value_cancel_in_value`. The
  oracle: nothing, neither values nor the completion.
- What a subscriber of the subject that cancels inside receive(subscription:) and then requests
  receives: `passthrough_cancel_in_subscription`; `current_value_cancel_in_subscription` and a
  holdout probe. The oracle: nothing after the subscription; a `CurrentValueSubject` does not
  deliver its value.
- Whether the demand of one subscriber of the subject limits what another receives:
  `passthrough_independent_demands`; `current_value_independent_demands` and a holdout probe.
  The oracle: it does not; the subscriber that asked for one gets one, the unlimited one gets
  every value.
- What one subscriber object attached to the subject twice receives for one value:
  `passthrough_same_subscriber_twice` and a holdout probe;
  `current_value_same_subscriber_twice`. The oracle: two subscriptions, and the value twice; a
  `CurrentValueSubject` also delivers its current value on each subscription.
- Whether the subject gives each subscriber a subscription of its own, different from
  Subscriptions.empty and from the subject: `passthrough_subscription_identifier`;
  `current_value_subscription_identifier` and a holdout probe. The oracle: yes to all three.
- Whether the subscription of the subject has a text, a mirror, and a playground description of
  its own: `passthrough_subscription_is_describable`;
  `current_value_subscription_is_describable`. The oracle: it is `CustomStringConvertible`,
  `CustomReflectable`, and `CustomPlaygroundDisplayConvertible`.
- The text of the subscription of the subject: `passthrough_subscription_description`;
  `current_value_subscription_description`. The oracle: `PassthroughSubject` and
  `CurrentValueSubject`.
- The child labels and the display style of the mirror of the subscription of the subject:
  `passthrough_subscription_mirror`; `current_value_subscription_mirror`. The oracle: one child
  labelled `some`, display style `optional`, while the subscriber is attached.
- Whether the playground description of the subscription of the subject is a string, and its
  text: `passthrough_subscription_playground_description`;
  `current_value_subscription_playground_description`. The oracle: a string with the same text
  as the description.
- What the subject without subscribers asks of a subscription it is sent:
  `passthrough_send_subscription_without_subscribers` and a holdout probe;
  `current_value_send_subscription_without_subscribers`. The oracle: a `PassthroughSubject`
  asks nothing; a `CurrentValueSubject` asks for unlimited values at once.
- What the subject whose subscriber has unlimited demand asks of a subscription it is sent:
  `passthrough_send_subscription_with_demand`; `current_value_send_subscription_with_demand` and
  a holdout probe. The oracle: unlimited, once.
- When the subject asks a subscription it was sent before any subscriber for values: when a
  subscriber attaches, or when it requests: `passthrough_send_subscription_then_demand` and a
  holdout probe; `current_value_send_subscription_then_demand`. The oracle: a
  `PassthroughSubject` asks for unlimited values at the first request of a subscriber, which is
  a finite `.max(2)` (not when it attaches), and never again, also not at a second request of
  `.max(1)`; a `CurrentValueSubject` asked for unlimited when it was sent the
  subscription and never again.
- Whether the subject asks every subscription it was sent for values once a subscriber requests:
  `passthrough_two_upstream_subscriptions`; `current_value_two_upstream_subscriptions`. The
  oracle: each is asked for unlimited values, once.
- What the subject does with a subscription it is sent after .finished, its subscriber having
  asked for unlimited values before: `passthrough_send_subscription_after_finished`;
  `current_value_send_subscription_after_finished` and a holdout probe. The oracle: it asks it
  for unlimited values and does not cancel it.
- Whether the subject cancels a subscription it was sent when it is sent .finished:
  `passthrough_finished_leaves_upstream`; `current_value_finished_leaves_upstream`. The oracle:
  it does not.
- Whether the subject cancels a subscription it was sent when its only subscriber cancels:
  `passthrough_downstream_cancel_leaves_upstream`;
  `current_value_downstream_cancel_leaves_upstream`. The oracle: it does not.
- Whether the subject cancels a subscription it was sent when the subject is deallocated:
  `passthrough_release_cancels_upstream`; `current_value_release_cancels_upstream`. The oracle:
  it does, when it is deallocated and not before.
- Whether the subject keeps a subscriber alive that nothing else holds:
  `passthrough_keeps_subscriber_alive`; `current_value_keeps_subscriber_alive` and a holdout
  probe. The oracle: it does.
- Whether the subject and its subscription let go of a subscriber that cancels:
  `passthrough_releases_subscriber_on_cancel` and a holdout probe;
  `current_value_releases_subscriber_on_cancel`. The oracle: they do.
- Whether the subject and its subscription let go of a subscriber once it is finished:
  `passthrough_releases_subscriber_on_finished`;
  `current_value_releases_subscriber_on_finished`. The oracle: they do.
- Whether a subscriber that holds its subscription keeps the subject alive, and what it receives
  when nothing else holds the subject: `passthrough_release_while_subscribed`;
  `current_value_release_while_subscribed` and a holdout probe. The oracle: the subject stays
  alive, and the subscriber gets no completion (a `CurrentValueSubject` has delivered its
  value).

`CurrentValueSubject` only
- Whether setting value of a CurrentValueSubject to the value it has publishes again:
  `current_value_value_set_same_republishes`. The oracle: it does, every time.
- Whether sending a CurrentValueSubject the value it has publishes again:
  `current_value_send_same_republishes` and a holdout probe. The oracle: it does, every time.
- Whether send(_:) after .finished still changes value of a CurrentValueSubject:
  `current_value_value_after_send_after_finished` and a holdout probe. The oracle: it does not.
- Whether setting value after .finished changes value of a CurrentValueSubject:
  `current_value_value_set_after_finished`. The oracle: it does.
- Whether send(_:) after a failure changes value of a CurrentValueSubject:
  `current_value_value_after_send_after_failure`. The oracle: it does not.
- How often a CurrentValueSubject publishes when value is changed in place:
  `current_value_value_modify_in_place` and a holdout probe. The oracle: once, with the new
  value.
- How often a CurrentValueSubject of an array publishes when an element is appended to value:
  `current_value_value_array_append`. The oracle: once, with the appended array.
- What a subscriber that asks later receives of the values set while it had asked for nothing:
  `current_value_value_set_without_demand`. The oracle: only the current value, on the
  request.
- Whether a second request gives the subscriber the value of a CurrentValueSubject a second
  time: `current_value_request_again` and a holdout probe. The oracle: it does not; the extra
  demand is kept for the next value sent.

`subscribe(_:)` taking a `Subject`
- What a subject attached with subscribe(_:) is sent when the publisher delivers a subscription,
  two values, and .finished: `subscribe_subject_forwards_values` and a holdout probe. The
  oracle: one `send(subscription:)`, each value, and `.finished`, in that order.
- What a subject attached with subscribe(_:) is sent when the publisher fails:
  `subscribe_subject_forwards_failure`. The oracle: the failure.
- What subscribe(_:) with a subject hands the publisher: how many subscribers, whether an
  AnySubscriber, whether an object: `subscribe_subject_subscriber_type` and a holdout probe.
  The oracle: one subscriber, an object that is not an `AnySubscriber`; the subject is sent
  nothing before the publisher delivers a subscription.
- Whether the subject receives the publisher's own subscription, so that its request reaches the
  publisher unchanged: `subscribe_subject_passes_subscription` and a holdout probe. The oracle:
  the subject gets another subscription, and its request reaches the publisher's subscription
  unchanged.
- Whether subscribe(_:) with a subject requests values from the publisher when the subject
  requests none: `subscribe_subject_requests_nothing_itself`. The oracle: it requests nothing.
- The demand the publisher gets back for each value it delivers to an attached subject:
  `subscribe_subject_returned_demand` and a holdout probe. The oracle: none, each time.
- Whether cancel() on the result cancels the publisher's subscription and stops values and the
  completion from reaching the subject: `subscribe_subject_cancel` and a holdout probe. The
  oracle: it cancels it once, and nothing more reaches the subject.
- Whether a second cancel() on the result reaches the publisher's subscription again:
  `subscribe_subject_cancel_twice`. The oracle: it does not.
- What happens to a subscription the publisher delivers after cancel() on the result:
  `subscribe_subject_cancel_before_subscription`. The oracle: it is cancelled, and neither it
  nor a later value reaches the subject.
- Whether letting go of the result cancels the publisher's subscription and stops values from
  reaching the subject: `subscribe_subject_release_cancels` and a holdout probe. The oracle: it
  does both.
- Whether a value the publisher delivers before any subscription reaches the subject:
  `subscribe_subject_value_before_subscription`. The oracle: it does not.
- Whether a value the publisher delivers after .finished reaches the subject:
  `subscribe_subject_value_after_completion` and a holdout probe. The oracle: it does not.
- Whether a second completion from the publisher reaches the subject:
  `subscribe_subject_completion_twice`. The oracle: it does not.
- What happens to a second subscription the publisher delivers while the first is held:
  `subscribe_subject_second_subscription` and a holdout probe. The oracle: it is cancelled, and
  the subject is not sent it.
- Whether cancel() on the result after the publisher finished reaches the publisher's
  subscription: `subscribe_subject_cancel_after_completion`. The oracle: it does not.
- Whether the attachment keeps the subject alive, and whether cancel() lets go of it:
  `subscribe_subject_keeps_subject`. The oracle: it does not keep it alive.
- Whether the attachment lets go of the subject when the publisher finishes:
  `subscribe_subject_releases_subject_on_completion`. The oracle: the subject is gone after
  `.finished` (the attachment never held it).
- What the subscriber of a PassthroughSubject receives when Just is attached to the subject:
  `subscribe_subject_just_to_passthrough` and a holdout probe. The oracle: the value and
  `.finished`.
- Whether a subscriber that attaches to a PassthroughSubject after Just was attached to it
  receives the value of Just: `subscribe_subject_just_before_downstream`. The oracle: it does,
  and `.finished` after it, because the subject asks `Just` for values only once the subscriber
  requests.
- When the value of Just attached to a PassthroughSubject reaches a subscriber that asks only
  later: `subscribe_subject_just_downstream_without_demand`. The oracle: at its request,
  followed by `.finished`.
- Whether Just attached to a CurrentValueSubject without subscribers changes its value:
  `subscribe_subject_just_to_current_value` and a holdout probe. The oracle: it does.
- What the subscriber of a CurrentValueSubject receives, and the value, when Just is attached to
  the subject: `subscribe_subject_just_to_current_value_with_subscriber`. The oracle: the
  initial value, the value of `Just`, and `.finished`; `value` is then that of `Just`.
- When a PassthroughSubject attached to a publisher requests values from it: at once, when a
  subscriber attaches, or when the subscriber requests:
  `subscribe_subject_demand_from_passthrough`. The oracle: unlimited, at the subscriber's first
  request (`.max(2)`), and never again.
- When a CurrentValueSubject attached to a publisher requests values from it: at once, when a
  subscriber attaches, or when the subscriber requests:
  `subscribe_subject_demand_from_current_value` and a holdout probe. The oracle: unlimited, at
  once, and never again.

`AnySubscriber.init(_:)` taking a `Subject`
- Whether the subject receives the very subscription the AnySubscriber was given, so that its
  request reaches it unchanged: `any_subscriber_subject_forwards_subscription` and a holdout
  probe. The oracle: the subject gets another subscription, and its request reaches the given
  one unchanged.
- Whether an AnySubscriber made of a subject requests values when the subject requests none:
  `any_subscriber_subject_requests_nothing_itself`. The oracle: it requests nothing.
- The demand receive(_:) of an AnySubscriber made of a subject returns:
  `any_subscriber_subject_returned_demand` and a holdout probe. The oracle: none, each time.
- Whether a value given to an AnySubscriber made of a subject before any subscription reaches
  the subject: `any_subscriber_subject_value_before_subscription`. The oracle: it does not.
- Whether a value given to an AnySubscriber made of a subject after .finished reaches the
  subject: `any_subscriber_subject_value_after_completion` and a holdout probe. The oracle: it
  does not.
- Whether a second completion given to an AnySubscriber made of a subject reaches the subject:
  `any_subscriber_subject_completion_twice`. The oracle: it does not.
- What happens to a second subscription given to an AnySubscriber made of a subject:
  `any_subscriber_subject_second_subscription` and a holdout probe. The oracle: it is
  cancelled, and the subject is not sent it.
- Whether a completion given to an AnySubscriber made of a subject cancels the subscription it
  holds: `any_subscriber_subject_completion_leaves_subscription`. The oracle: it does not.
- The description of an AnySubscriber made of a subject: `any_subscriber_subject_description`.
  The oracle: `Subject`.
- Whether the description of an AnySubscriber made of a subject depends on the subject's type:
  `any_subscriber_subject_description_same_for_subjects`. The oracle: it does not, and string
  interpolation gives the same text.
- The child labels and the display style of the mirror of an AnySubscriber made of a subject:
  `any_subscriber_subject_mirror`. The oracle: `downstreamSubject`, `upstreamSubscription`,
  `subject`, in that order, and no display style.
- Whether the playground description of an AnySubscriber made of a subject is a string equal to
  its description: `any_subscriber_subject_playground_description`. The oracle: it is.
- Whether two AnySubscribers made of one subject share an identifier, and whether it is the one
  of the subject object: `any_subscriber_subject_identifier` and a holdout probe. The oracle:
  neither; each erasure has an identifier of its own, which also differs for another subject.
- Whether an AnySubscriber made of a subject keeps the subject alive, also after a completion:
  `any_subscriber_subject_keeps_subject`. The oracle: it does not, before or after.

`AnyPublisher`
- Whether the wrapped publisher is handed the very subscriber that was attached to the
  AnyPublisher: `any_publisher_subscriber_passthrough` and a holdout probe. The oracle: it is,
  one subscriber, the same object.
- Whether the subscriber of an AnyPublisher receives the wrapped publisher's own subscription,
  so that its requests and cancel() reach it unchanged: `any_publisher_subscription_passthrough`
  and a holdout probe. The oracle: it does.
- Whether the wrapped publisher gets back the demand the subscriber of the AnyPublisher returns:
  `any_publisher_returned_demand`. The oracle: it does.
- The description of an AnyPublisher: `any_publisher_description` and a holdout probe. The
  oracle: `AnyPublisher`.
- Whether the description of an AnyPublisher depends on the publisher it wraps or on its own
  types: `any_publisher_description_same_for_publishers`. The oracle: on neither, and string
  interpolation gives the same text.
- Whether the playground description of an AnyPublisher is a string equal to its description:
  `any_publisher_playground_description` and a holdout probe. The oracle: it is.
- Whether an AnyPublisher keeps the subject it wraps alive: `any_publisher_keeps_subject_alive`.
  The oracle: it does.
- Whether the result of eraseToAnyPublisher() keeps the subject alive:
  `erase_keeps_subject_alive`. The oracle: it does.
- Whether the subscriber still reaches the innermost publisher unchanged through two
  AnyPublishers: `any_publisher_wraps_any_publisher`. The oracle: it does.

`eraseToAnyPublisher()`
- Whether the publisher is handed the very subscriber that was attached to the result of
  eraseToAnyPublisher(): `erase_subscriber_passthrough`. The oracle: it is.

## Not probed

No golden decides the cases below. Where the implementation must still behave some way, the
case says what it does, which is the reading that assumes the least, and the inputs that would
settle it (R62 of `.claude/agents/nashi-implementer.md`).

- Thread safety of any member; every probe runs on one thread. The implementation takes no
  lock. A log of values sent from two threads has no fixed order, so it gives no stable golden
  (R19 and R20 of `.claude/agents/nashi-probe-author.md`); what can be recorded is a count: two
  threads each send 1000 values to one subject whose subscriber counts what it receives, and the
  probe records the count after both threads have joined (2000 if sends are serialized).
- The order in which several subscribers of one subject receive one value, and the order in
  which a subject asks several subscriptions it was sent: no page promises one, so probes with
  two subscribers give each its own log, and `*_two_upstream_subscriptions` records the sorted
  log. The implementation delivers in the order the subscribers attached and asks the
  subscriptions in the order they were sent. Settled by two subscribers writing to one shared
  log, and two subscriptions writing to one unsorted log.
- A request for no values (`request(.none)`) on the subscription of a subject.
  `docs/spec/Combine/Sink.md` records that such a request on the subscription of `Just` ended
  the oracle host's process; no probe of this area makes one. The implementation adds nothing
  to the demand: a `PassthroughSubject` does not ask its upstream subscriptions for values, and
  a `CurrentValueSubject` does not deliver its value. The `Just` observation points to a trap
  rather than to this; the implementation does not trap because no observation of a subject
  shows one, and this is open. A probe whose process ends gets no golden, so the case is
  settled as `Sink.md` settled it: by running a probe that makes `request(.none)` on the
  subscription of a `PassthroughSubject` after recording a marker, and noting whether the
  oracle reports the process ended (a trap) or the probe's later records (what the request did,
  read from a subscription sent to the subject beforehand).
- Calls back into a subject from inside the subscriber's `receive(_:)` or
  `receive(completion:)`: an implementation that locks may never return, and a probe that
  hangs gets no golden. Only `cancel()` from inside `receive(_:)` and from inside
  `receive(subscription:)` is probed. What the implementation does, each with the input that
  would settle it:
  - A new `subscribe` from inside `receive(_:)`: each value goes to the subscribers attached
    when `send` began; one that attaches during the delivery misses that value (a
    `CurrentValueSubject` still gives it its current value at its first request). Settled by
    a subscriber that attaches a second one from inside `receive(_:)` and logs what the second
    gets.
  - A nested `send` from inside `receive(_:)`: delivered at once, recursively, not queued. The
    nested value reaches every subscriber with demand before the outer `send` goes on, so a
    subscriber attached after the one that sends receives 2 before 1, and the one that sends
    receives 2 inside its `receive` of 1, with the demand that remains after 1 was counted.
    Settled by two subscribers with unlimited demand writing to one shared log, the first of
    which calls `send(2)` while it receives 1.
  - A `request` from inside `receive(_:)`: added to the demand at once, so the next value can
    be delivered; for a `CurrentValueSubject` it does not deliver the current value again. For
    a `PassthroughSubject`, if it is the first positive request of any subscriber, the subject
    asks its upstream subscriptions for unlimited values during the call. Settled by a
    subscriber that asks for one value and requests `.max(1)` inside `receive(_:)`, with a
    logging subscription sent to the subject, logging the values and the upstream requests.
  - Reading `value` of a `CurrentValueSubject` from inside `receive(_:)`: the value being
    delivered, since `value` is set before any subscriber is called (after a nested `send`, the
    newer value). Settled by a subscriber that records `value` inside `receive(_:)` for
    `send(1)` and for `value = 2`.
  - Anything from inside `receive(completion:)`: the subject has recorded its completion and
    let go of every subscriber before the first is called, so a `send` or `send(completion:)`
    does nothing, a `request` or `cancel()` on the finished subscription does nothing, a new
    `subscribe` gets `Subscriptions.empty` and the completion at once, and `value` reads the
    last value. Settled by a subscriber that, inside `receive(completion:)`, sends a value,
    attaches a second subscriber, and requests, with a second subscriber already attached and
    logging.
- `send(subscription:)` to a `PassthroughSubject` after `.finished` when no subscriber ever
  requested values: the probe of that item had a subscriber with unlimited demand. The
  implementation asks such a subscription for nothing. Settled by finishing a fresh subject
  and sending it a logging subscription.
- A subscription sent to a `PassthroughSubject` after every subscriber that had requested
  values has cancelled: the implementation asks it for unlimited values, since a subscriber
  had requested once. Settled by a subscriber that requests and cancels, then
  `send(subscription:)` with a logging subscription.
- Whether a subject that has completed still cancels the subscriptions it was sent when it is
  deallocated: the probes of deallocation release a subject that never completed. The
  implementation cancels them on deallocation in both cases. Settled by sending `.finished`
  before the subject is released.
- `cancel()` of the subscription of a subject after the subject finished its subscriber: the
  implementation does nothing; it does not cancel a subscription sent to the subject, and the
  subject and the subscriber stay released. A late subscriber cannot tell the readings apart,
  since after `.finished` it gets `Subscriptions.empty` and `.finished` whatever `cancel()`
  did. Settled by sending the subject a logging subscription, attaching a subscriber, sending
  `.finished`, calling `cancel()` on the subscriber's subscription, and recording the log of
  the logging subscription (whether it got a `cancel`) and, through a weak reference, whether
  the subject is still alive while only the subscription holds it.
- Setting `value` of a `CurrentValueSubject` after a failure: the implementation does what the
  golden of `current_value_value_set_after_finished` shows for `.finished`: `value` takes the
  new value and nothing is published, since no subscriber is attached any more. Settled by a
  subject whose subscriber logs: `send(completion: .failure(e))`, then `value = 1`, recording
  `value` and the subscriber's log, and a subscriber attached afterwards logging what it gets.
- The mirror of the subscription of a subject after its subscriber cancelled or was finished:
  the probes read it while the subscriber is attached. The implementation reflects an absent
  subject then, so the mirror has no child. Settled by recording the labels after `cancel()`.
- A subscription delivered through `subscribe(_:)` or an `AnySubscriber` made of a subject
  after the subject has been deallocated: the implementation cancels it. Settled by attaching a
  subject, releasing it, and delivering a logging subscription.
- A request that a subject makes through the subscription of the attachment after the publisher
  completed or after `cancel()` on the result: the implementation passes it on to nobody.
  Settled by a subject of the probe's own that keeps the subscription it is sent and requests
  after `.finished`.
- The `description` of the two subject classes and a mirror of `AnyPublisher`: none of them is
  listed as `CustomStringConvertible` or `CustomReflectable` there, so the result is the
  runtime's rendering of the type.
- The values (not the labels) of the children of the mirrors probed here. The implementation
  gives the subject for `downstreamSubject` and `subject` of an `AnySubscriber` made of a
  subject, the subscription it holds (or none) for `upstreamSubscription`, and the subject for
  the `some` child of the mirror of a subject's subscription. Settled by recording whether each
  child value is the subject or the subscription.
- The mirror of an `AnySubscriber` made of a subject once the subject is deallocated or the
  `AnySubscriber` has been given a completion. The `AnySubscriber` does not keep the subject
  alive (`any_subscriber_subject_keeps_subject`), and the implementation holds it weakly: once
  the subject is gone, `downstreamSubject` and `subject` are empty optionals; after a
  completion they are still the subject while it lives, and `upstreamSubscription` is empty
  (as before any subscription). The three labels stay in every case. Settled by making an
  `AnySubscriber` of a `PassthroughSubject` held in an optional variable, setting the variable
  to `nil`, and recording for each child whether its value is `nil`; and, for the completion,
  giving it a subscription and `.finished` and recording the same.
- What the pages do not let a source that must build show: that a structure cannot conform to
  `Subject`, and that `send()` does not exist where `Output` is not `Void`.

## Probes

284 probes: 227 public and 57 holdout (20.1%).

- 21 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or uses it from a local generic function with the documented
  constraints that is never called; it records one value because a probe that records nothing
  stops the run. The conformances of a type share one compile probe, and so do the members they
  require.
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

`make conform FILTER=Combine/Subjects` on 2026-11-26, against the implementation below,
reported `Combine/Subjects: public 227/227 PASS`; `make conform` with the filters
`Combine/Protocols` and `Combine/Sink`, the areas this one builds on, reported
`Combine/Protocols: public 356/356 PASS` and `Combine/Sink: public 255/255 PASS`.

## Implementation

`Sources/Combine/` implements every entry of the area: `Subject.swift` (the protocol, `send()`,
`subscribe(_:)` taking a subject, `AnySubscriber.init(_:)` taking a subject, and the internal
subscriber both of those use), `PassthroughSubject.swift`, `CurrentValueSubject.swift`, and
`AnyPublisher.swift` (the structure and `eraseToAnyPublisher()`). No entry of the area is left
as `nashiUnimplemented`.
