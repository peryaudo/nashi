<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Sink

Spec memo for the subscribers `Subscribers.Sink` and `Subscribers.Assign`, the methods
`sink(receiveCompletion:receiveValue:)`, `sink(receiveValue:)`, and `assign(to:on:)` that
`Publisher` gets from them, `AnyCancellable` with the four `store(in:)` methods, and the
publishers `Just`, `Empty`, and `Fail` (PROMPT.md §7.6 step 2). Every statement is an own-words
summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say;
each such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Sink/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The area was merged in cycle 20 and is run again in cycle 43 for one thing (R64 of
`.claude/agents/nashi-probe-author.md`): the probe of a request for no elements on the subscription
of `Just` ended the oracle host's process and was deleted with nothing in its place. The record of
that case and its precondition are under "Ended the process", and the cases that bound it are the
items Z1 to Z8 under "Unspecified: a request for no elements", each with what the oracle answered in
cycle 43, except Z6, which no probe can reach. Beside those two sections, the run changed the
lines of "Not probed", "Probes", and "Declarations" that speak of these cases; the counts under
"Probes" are those of the run of cycle 20 with the probes of cycle 43 added.

## Sources

Fetched 2026-11-26 from developer.apple.com, one page at a time, more than one second apart,
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Sink] | https://developer.apple.com/documentation/combine/subscribers/sink and its member pages `init(receivecompletion:receivevalue:)`, `receivevalue`, `receivecompletion` |
| [Asg] | https://developer.apple.com/documentation/combine/subscribers/assign and its member pages `init(object:keypath:)`, `object`, `keypath`, `receive(_:)`, `receive(subscription:)`, `receive(completion:)`, `cancel()`, `description`, `custommirror`, `playgrounddescription` |
| [PSink] | https://developer.apple.com/documentation/combine/publisher/sink(receivecompletion:receivevalue:) and https://developer.apple.com/documentation/combine/publisher/sink(receivevalue:) |
| [PAsg] | https://developer.apple.com/documentation/combine/publisher/assign(to:on:) |
| [AnyC] | https://developer.apple.com/documentation/combine/anycancellable and its member pages `init(_:)-3icn3`, `init(_:)-48fh3`, `store(in:)-6cr9i`, `store(in:)-3hyxs`, `==(_:_:)` |
| [Can] | https://developer.apple.com/documentation/combine/cancellable and its member pages `store(in:)-35vnt`, `store(in:)-95sfl` |
| [Just] | https://developer.apple.com/documentation/combine/just and its member pages `init(_:)`, `output`, `==(_:_:)`, `equatable-implementations` |
| [Emp] | https://developer.apple.com/documentation/combine/empty and its member pages `init(completeimmediately:)`, `init(completeimmediately:outputtype:failuretype:)`, `completeimmediately`, `==(_:_:)` |
| [Fail] | https://developer.apple.com/documentation/combine/fail and its member pages `init(error:)`, `init(outputtype:failure:)`, `error`, `==(_:_:)`, `equatable-implementations` |
| [Req] | https://developer.apple.com/documentation/combine/subscription/request(_:) (fetched 2026-11-30) |
| [Dem] | https://developer.apple.com/documentation/combine/subscribers/demand and its member pages `none` and `max(_:)` (fetched 2026-11-30) |

The oracle has run every probe of the area except `just_request_none` and the five public
probes of cycle 43 that ended the process (see Ended the process); where
a golden settles an item the documentation leaves open, the item names the probe, and that
golden is the source. Statements about `Subscriptions.empty`, `CombineIdentifier`, and
`AnySubscriber` rest on `docs/spec/Combine/Protocols.md`.

## Scope

- In: the 75 entries `api-docs/Combine.json` lists under the area `Combine/Sink`: 40 symbols
  with a page of their own, 21 conformances, and 14 members that a conformance requires and
  that have no page under the type (recorded with `requirementOf` and the protocol's page: the
  three `receive` methods, `cancel()`, `description`, `customMirror`, and
  `playgroundDescription` of `Sink`; `Failure` of `Assign`; `cancel()` and `hash(into:)` of
  `AnyCancellable`; `Failure` and `receive(subscriber:)` of `Just`; `receive(subscriber:)` of
  `Empty` and of `Fail`).
- Overloads share a `name` (`AnyCancellable.init(_:)`, `AnyCancellable.store(in:)`,
  `Cancellable.store(in:)`); an entry is identified by `name`, `kind`, and `declaration`.
- The pages of `receive(subscriber:)` and of `cancel()` do not exist under `Sink`,
  `AnyCancellable`, `Just`, `Empty`, and `Fail`; the `where` clause recorded for the three
  `receive(subscriber:)` entries is the one the protocol's requirement implies for the type.
- Out, left to the operator areas: the operators [Just] lists under "Applying operators", which
  are overloads of the `Publisher` operators that return `Just`, `Result.Publisher`, or
  `Optional.Publisher`.
- Out: `Cancellable.storeWhileEntityActive(_:)`, which [Can] lists but which belongs to
  RealityKit; `assign(to:)` taking a `Published.Publisher`, which belongs to the area of
  `Published`.
- Not in `api-docs`: `Copyable`, `Escapable`, and the like, which the pages list under
  "Conforms To" for no type of this area. No page lists `Sendable` for any of the types, and
  none is declared.

## Documented behavior

`Subscribers.Sink` [Sink]
- A final class, generic over `Input` and a `Failure` that is an `Error`. It is a `Subscriber`,
  a `Cancellable`, and is `CustomStringConvertible`, `CustomReflectable`, and
  `CustomPlaygroundDisplayConvertible`.
- It asks its subscription for an unlimited number of values when it receives it.
- `init(receiveCompletion:receiveValue:)` takes the closure to run on completion and the
  closure to run for each value. The properties `receiveCompletion` and `receiveValue` are
  read-only and give those closures.

`sink(receiveCompletion:receiveValue:)` and `sink(receiveValue:)` [PSink]
- Both attach a subscriber made of the closures and return an `AnyCancellable`. The second
  exists only where the publisher's `Failure` is `Never` and takes no completion closure.
- The subscriber is created and the unlimited request is made before the method returns.
- The result has to be kept: when it is deallocated the stream is torn down.

`Subscribers.Assign` [Asg]
- A final class, generic over `Root` and `Input`, with the same conformances as `Sink`; its
  completion type shows that its `Failure` is `Never`.
- `init(object:keyPath:)` takes the object that holds the property and a
  `ReferenceWritableKeyPath` from `Root` to `Input`. Every value received is assigned to that
  property.
- `object` is an optional `Root`: the subscriber holds the object strongly until the upstream
  publisher calls `receive(completion:)`, and sets the property to `nil` then. `keyPath` is a
  constant.
- `receive(subscription:)`, `receive(_:)`, `receive(completion:)`, `cancel()`, `description`,
  `customMirror`, and `playgroundDescription` have pages that restate the protocol
  requirements and say nothing specific to `Assign`.

`assign(to:on:)` [PAsg]
- Exists where the publisher's `Failure` is `Never`; assigns each element to the property the
  key path names on the object and returns an `AnyCancellable`.
- `cancel()` on the result ends the assignment, and so does deinitializing the result.
- The `Assign` it creates holds the object strongly and lets go of it when the upstream
  publisher completes.

`AnyCancellable` [AnyC] [Can]
- A final class that is a `Cancellable` and is `Equatable` and `Hashable`.
- `init(_:)` with a closure: `cancel()` runs the closure. `init(_:)` with a `Cancellable` has no
  text on its page.
- An instance calls `cancel()` when it is deinitialized.
- `==` is true exactly when both sides are the same instance.
- `store(in:)` of `AnyCancellable` stores the instance in a set of `AnyCancellable`, or in a
  `RangeReplaceableCollection` whose elements are `AnyCancellable`.
- `store(in:)` of `Cancellable` stores "this cancellable instance" in the same two kinds of
  container, whose element type is `AnyCancellable`.

`Just` [Just]
- A structure, generic over `Output`, that is a `Publisher`; it gives each subscriber its
  output exactly once and then finishes. It cannot fail.
- `init(_:)` takes the output and `output` is that value, a constant.
- It is `Equatable` when `Output` is; `==` compares the `output` values.

`Empty` [Emp]
- A structure, generic over `Output` and a `Failure` that is an `Error`, that is a `Publisher`
  and never publishes a value.
- `completeImmediately` is a constant: when true the publisher finishes immediately after it
  sent the subscription to the subscriber; when false it never completes.
- `init(completeImmediately:)` and `init(completeImmediately:outputType:failureType:)` both
  default `completeImmediately` to true; the second names the two types by metatype values.
- It is `Equatable` without a condition on its types; `==` compares `completeImmediately`.

`Fail` [Fail]
- A structure, generic over `Output` and a `Failure` that is an `Error`, that is a `Publisher`
  and terminates immediately with its error.
- `init(error:)` and `init(outputType:failure:)` take the failure; `error` is that value, a
  constant.
- It is `Equatable` when `Failure` is; `==` compares the `error` values.

A request for no elements [Req] [Dem]
- `request(_:)` of a subscription tells the publisher that it may send more values. Its page
  names no demand that may not be passed and says nothing of a demand of zero.
- `Subscribers.Demand.none` is a request for no elements and is the same value as `.max(0)`.
  `max(_:)` is a fatal error for a negative count only, and the publisher may send fewer
  elements than the demand allows.
- So no page states that `request(.none)` is an error, for any subscription, and none says
  what a subscription does with it.

## Unspecified: confirm with a probe

Each probe drives the subscriber with a subscription that logs every `request(_:)` and
`cancel()` it gets, or the publisher with a subscriber that logs every call, and records the
log; the open answers differ in that log or in the value named below.

`Subscribers.Sink` as a subscriber
- The demand `receive(_:)` returns (none, unlimited, or a count): `sink_receive_returns_demand`
  and a holdout probe.
- Whether the value closure runs for a value after a completion, and the demand returned then:
  `sink_value_after_completion` and a holdout probe.
- Whether the completion closure runs for a second completion: `sink_completion_twice`.
- A value before any subscription: `sink_value_before_subscription`.
- A completion before any subscription, and a subscription and a value after it:
  `sink_completion_before_subscription`.
- A second subscription while the first is held (requested, cancelled, or ignored; the first
  kept or cancelled): `sink_second_subscription` and a holdout probe.
- A new subscription after the first one's stream completed
  `sink_subscription_after_completion`; after the first one was cancelled
  `sink_subscription_after_cancel`.
- Whether the closure the `receiveCompletion` property gives, run by hand, ends the sink:
  `sink_property_call_does_not_complete`.
- Whether the closure `receiveValue` gives after a completion still runs the original
  closure: `sink_receive_value_property_after_completion`.
- Whether a live sink lets go of its closures after a completion
  `sink_releases_closures_after_completion` and a holdout probe; after `cancel()`
  `sink_releases_closures_after_cancel`. Each records whether an object only the closures hold
  is still alive.

`Subscribers.Sink` as a cancellable
- Whether a second `cancel()` reaches the subscription again: `sink_cancel_twice` and a
  holdout probe.
- `cancel()` before any subscription, then a subscription and a value:
  `sink_cancel_before_subscription`.
- Whether the value closure runs after `cancel()`, and the demand returned then:
  `sink_value_after_cancel` and a holdout probe. Whether the completion closure runs after
  `cancel()`: `sink_completion_after_cancel`.
- Whether `cancel()` after a completion reaches the subscription:
  `sink_cancel_after_completion`.
- What happens to later values and the completion when the value closure cancels the sink:
  `sink_cancel_in_value_closure` and a holdout probe.

`Subscribers.Sink` text and mirror
- `description`: `sink_description` and a holdout probe; after a completion
  `sink_description_after_completion`.
- `customMirror` (subject type, child labels, display style): `sink_mirror`; after a
  completion `sink_mirror_after_completion`; whether `Mirror(reflecting:)` shows the same
  children `sink_mirror_reflecting`.
- `playgroundDescription`: `sink_playground_description`; after a completion
  `sink_playground_description_after_completion`.

`sink(receiveCompletion:receiveValue:)` and `sink(receiveValue:)`
- Which subscriber the publisher is handed (a `Subscribers.Sink` of the publisher's types or
  something else): `sink_method_subscriber_type` and a holdout probe, and
  `sink_value_method_subscriber_type`; each records the name of the generic argument of
  `receive(subscriber:)`.
- Whether letting go of the result after `cancel()` cancels upstream a second time:
  `sink_method_cancel_then_release` and a holdout probe.
- Whether letting go of the result after the stream completed cancels upstream:
  `sink_method_release_after_completion`.
- Whether the closure of `sink(receiveValue:)` runs for a value sent after the completion:
  `sink_value_method_ignores_completion`.

`Subscribers.Assign` as a subscriber
- The demand it requests on subscription (no page states one): `assign_subscription_requests`
  and a holdout probe. The demand `receive(_:)` returns: `assign_receive_returns_demand` and a
  holdout probe.
- Whether a value after the completion is assigned: `assign_value_after_completion` and a
  holdout probe. A value before any subscription: `assign_value_before_subscription`.
- A completion before any subscription (is `object` cleared; what a later subscription and
  value do): `assign_completion_before_subscription`. A second completion:
  `assign_completion_twice`.
- A second subscription while the first is held: `assign_second_subscription` and a holdout
  probe.

`Subscribers.Assign` as a cancellable
- Whether `cancel()` clears `object`: `assign_object_after_cancel` and a holdout probe; whether
  it lets go of the object, by a weak reference: `assign_releases_object_on_cancel`.
- Whether a value after `cancel()` is assigned: `assign_value_after_cancel`.
- Whether a second `cancel()` reaches the subscription again: `assign_cancel_twice` and a
  holdout probe.
- `cancel()` before any subscription, then a subscription and a value:
  `assign_cancel_before_subscription`.
- Whether `cancel()` after the completion reaches the subscription:
  `assign_cancel_after_completion`.

`Subscribers.Assign` text and mirror
- `description`. Its relation to the names of the root type, the input type, and the property
  `assign_description_local_type` and a holdout probe, which record comparisons because the
  root is local to the probe; the text itself, with a root that is a Foundation class written
  in Swift on both platforms, `assign_description_foundation_type`; whether it changes with
  the completion `assign_description_after_completion`.
- `customMirror`: `assign_mirror`; after the completion `assign_mirror_after_completion`;
  whether `Mirror(reflecting:)` shows the same children `assign_mirror_reflecting`.
- `playgroundDescription`: whether it is a string equal to `description`
  `assign_playground_description`; its text `assign_playground_description_foundation_type`.

`assign(to:on:)`
- The demand requested before it returns: `assign_method_requests` and a holdout probe.
- Which subscriber the publisher is handed: `assign_method_subscriber_type`.
- Whether `cancel()` on the result lets go of the object while the publisher still holds the
  subscriber: `assign_method_releases_object_on_cancel`.
- Whether letting go of the result cancels upstream and ends the assignment (the page says so
  of assignment; the upstream `cancel()` is not mentioned): `assign_method_release_cancels`
  and a holdout probe.
- Whether letting go of the result after `cancel()` cancels upstream again
  `assign_method_cancel_then_release`; after the stream completed
  `assign_method_release_after_completion`.

`AnyCancellable`
- Whether the closure runs again for a second `cancel()`: `any_cancellable_cancel_twice` and a
  holdout probe. Whether deinitialization after `cancel()` runs it again:
  `any_cancellable_deinit_after_cancel` and a holdout probe.
- Whether a live instance lets go of its closure after `cancel()`:
  `any_cancellable_releases_closure_after_cancel`; of the wrapped `Cancellable`:
  `any_cancellable_wraps_releases_after_cancel`.
- Whether a second `cancel()` reaches a wrapped `Cancellable` again:
  `any_cancellable_wraps_cancel_twice` and a holdout probe.
- Whether `init(_:)` given an `AnyCancellable` returns a wrapper, and how often the closure
  runs when both are cancelled: `any_cancellable_wraps_any_cancellable`.
- Whether the hash is the one of the object's `ObjectIdentifier` (the page only fixes `==`):
  `any_cancellable_hash_matches_object_identifier`.

`store(in:)`
- Whether `store(in:)` reached through the `Cancellable` protocol on an `AnyCancellable`
  stores the instance itself or a wrapper around it: through an existential
  `any_cancellable_store_through_existential`, from generic code
  `any_cancellable_store_through_generic` and a holdout probe.
- Whether storing one `Cancellable` in a set twice gives one entry or two, and how often it
  is cancelled when the set is emptied: `cancellable_store_set_twice` and a holdout probe.

`Just`
- What a subscriber that requests nothing gets: `just_no_demand` and a holdout probe.
- Whether the value and the completion come with a demand made after `subscribe(_:)`
  returned: `just_later_request` and a holdout probe, `just_later_request_unlimited`.
- A second request after the value was delivered: `just_request_twice`; a request and a
  `cancel()` after it finished: `just_request_after_finish`.
- A request after `cancel()`: `just_cancel_before_request` and a holdout probe; a subscriber
  that cancels and then requests inside `receive(subscription:)`:
  `just_cancel_in_subscription`.
- Whether a subscriber that cancels while it receives the value is still finished:
  `just_cancel_in_value` and a holdout probe.
- The subscription `Just` hands over: whether it has a text, a mirror, and a playground
  description of its own `just_subscription_is_describable`; its text
  `just_subscription_description`; whether each subscriber gets its own, different from
  `Subscriptions.empty`, `just_subscription_identifier` and a holdout probe.

`Empty`
- Whether it finishes a subscriber that requests nothing: `empty_finishes_without_demand` and
  a holdout probe.
- Whether the subscription it hands over has the identifier of `Subscriptions.empty`:
  `empty_subscription_is_empty` and a holdout probe; with `completeImmediately` false
  `empty_never_completes_subscription_is_empty`.
- Whether it still finishes a subscriber that cancels and then requests inside
  `receive(subscription:)`: `empty_cancel_in_subscription` and a holdout probe.

`Fail`
- Whether the failure reaches a subscriber that requests nothing: `fail_without_demand` and a
  holdout probe.
- Whether the subscription it hands over has the identifier of `Subscriptions.empty`:
  `fail_subscription_is_empty` and a holdout probe.
- Whether the failure still reaches a subscriber that cancels and then requests inside
  `receive(subscription:)`: `fail_cancel_in_subscription` and a holdout probe.

## Unspecified: a request for no elements

Added in cycle 43; each item says what the oracle run of cycle 43 answered. They are the cases around
the one under "Ended the process": the same call in the states next to the recorded one, on
the subscriptions of the two other publishers of the area, and the recorded call by itself.

Means of observation, the same for every item:
- The subscriber is a class of the probe that conforms to `Subscriber`, keeps the subscription
  it is handed, and appends one line to a log for each call it gets: `subscription`,
  `value <element>`, `finished`, or `failure <error>`. Its `receive(_:)` returns `.none`. In
  `receive(subscription:)` it requests the demand the item names, or nothing where the item
  says "no demand".
- The call under test is made on the kept subscription. It is the last call the probe makes to
  Combine: after it the probe appends the line `after` to the log and records the log, and
  nothing else. A log without `after` cannot be recorded, since the process has ended; a log
  that ends with `after` shows that the call returned and what the subscriber got from it.
- Each item is one probe function with one such call, so that a call that ends the process
  takes no other observation with it. An item that needs a second call for the answer says so
  and gives it its own item.
- `.none` and `.max(0)` are one value [Dem]; an item that says `request(.none)` is met by
  either spelling.
- The element of `Just` is an `Int`; the failure of `Fail` is a value of an error type
  declared in the probe.

The open answers of every item are the same three, and the log tells them apart: the call
returns and the subscriber gets nothing more (nothing between the last line before the call
and `after`); the call returns and delivers something (a `value`, `finished`, or `failure`
line before `after`); the process ends (no golden; R64 of `.claude/agents/nashi-probe-author.md`
then asks for the record under "Ended the process").

`Just`, the states next to the recorded one
- Z1. After the value and the end: `Just(5)` subscribed with a subscriber that requests
  `.unlimited` in `receive(subscription:)`, so that `subscription`, `value 5`, `finished` are
  logged before `subscribe(_:)` returns; then `request(.none)`. With a nonzero demand this
  state delivers nothing and the process goes on (goldens `just_request_after_finish` and
  `just_request_twice`). Answer: the process ended (probe `just_request_none_after_finish`,
  deleted; see "Ended the process").
- Z2. After `cancel()`: `Just(5)` subscribed with no demand, then `cancel()` on the kept
  subscription, then `request(.none)`. With `.max(1)` this state delivers nothing and the
  process goes on (golden `just_cancel_before_request`). Answer: the process ended (probe
  `just_request_none_after_cancel`, deleted).
- Z3. After `cancel()` inside `receive(subscription:)`: the subscriber calls `cancel()` and
  then `request(.none)` on the subscription before `receive(subscription:)` returns, and makes
  no other request; `after` is appended once `subscribe(_:)` has returned. With `.unlimited`
  in place of `.none` the subscriber gets nothing (golden `just_cancel_in_subscription`).
  Answer: the process ended (probe `just_request_none_cancel_in_subscription`, deleted).
- Z4. While the value is being delivered: the subscriber requests `.max(1)` in
  `receive(subscription:)` and calls `request(.none)` on the subscription from inside
  `receive(_:)`, after it logged the value and before it returns; `after` is appended inside
  `receive(_:)` right after that call, so the log shows whether `finished` comes before or
  after it. This asks whether the subscription counts as live while its one value is being
  handed over. Answer: the process ended (probe `just_request_none_in_value`, deleted). The
  same call with `.max(1)` in place of `.none` is asked by the public probe
  `just_request_in_value`, so that a golden bounds this state with the nearest other input:
  that call returns before `.finished` is delivered and delivers nothing (`subscription`,
  `value 5`, `after`, `finished`).

`Just`, the recorded state itself
- Z5. `Just(5)` subscribed with no demand, then `request(.none)`, then `after`. This is the
  first of the two calls the deleted probe made after `subscribe(_:)`, without the second. The
  expected answer is that the process ends, which would show that the first call and not the
  second ended it; a golden would show instead that `request(.none)` returns in this state,
  and what it delivered. Answer: the process ended (probe `just_request_none_without_demand`,
  deleted), so the first of the two calls of the deleted probe is the one that ended it.
- Z6. Only if Z5 gets a golden: the same, then `request(.max(1))` as the call under test,
  which is the whole of the deleted probe. Not written, since Z5 got no golden.

The subscriptions of `Empty` and `Fail`
- Z7. `Empty<Int, Never>(completeImmediately: false)` subscribed with no demand, so that
  nothing has ended; then `request(.none)`. The state of the recorded case, on another
  publisher of the area. Answer: the call returns and nothing is delivered (golden
  `empty_never_completes_request_none`: `subscription`, `after`).
- Z8. After the end: (a) `Empty<Int, Never>()` and (b) a `Fail` with an `Int` output, each
  subscribed with a subscriber that requests `.unlimited` in `receive(subscription:)`, so that
  `subscription` and the completion are logged; then `request(.none)`. Two probe functions.
  With `.max(2)` in place of `.none` these are the goldens `empty_request_after_finish` and
  `fail_request_after_failure`, where nothing more arrives. Answer for both: the call
  returns and nothing more is delivered (goldens (a) `empty_request_none_after_finish` and
  (b) `fail_request_none_after_failure`, which end with the completion and then `after`).

Every item of this section but Z6 was asked of the oracle by a public probe. Z7 and Z8 have
goldens; the probes of Z1 to Z5 ended the process on the Mac and were deleted, and their
record is under "Ended the process" (R64 of `.claude/agents/nashi-probe-author.md`).

## Ended the process

Sources: the oracle runs of 2026-11-26 (cycle 20) and 2026-11-30 (cycle 43) of this area. The
public probes below ended the oracle host's process and got no golden; the oracle keeps no
record of a probe that ends. The probe of cycle 20 was deleted in that cycle without a record
of this form, which this section supplies (R64 of `.claude/agents/nashi-probe-author.md`).

- `Just`, `request(.none)` on a live subscription. Receiver: the subscription that
  `Just<Int>(5)` handed to a subscriber of the probe; no page gives it a public type.
  State: the subscriber requested nothing in `receive(subscription:)`, `subscribe(_:)` had
  returned, no value and no completion had been delivered, and `cancel()` had not been called.
  Calls: `request(.none)` on that subscription, then a line appended to the log, then
  `request(.max(1))` on it, then the record of the log (probe `just_request_none`, removed).
  The probe shares everything up to `request(.none)` with `just_no_demand`, and everything but
  that call with `just_later_request`, both of which have goldens; so the call that ended the
  process is `request(.none)`, or the `request(.max(1))` that followed it. The oracle run of
  cycle 43 settled it: `request(.none)` alone in the same state (Z5) ended the process too.
- Cycle 43, the oracle run of 2026-11-30 of this area: five public probes, each a subscriber
  of the probe on `Just<Int>(5)` whose last Combine call is `request(.none)` on the
  subscription it kept, ended the process and were deleted. The states, by item: Z1, the
  subscriber had requested `.unlimited` and logged the value and `.finished`
  (`just_request_none_after_finish`); Z2, the subscriber had requested nothing and `cancel()`
  had been called after `subscribe(_:)` returned (`just_request_none_after_cancel`); Z3,
  `cancel()` and then the call inside `receive(subscription:)`, with no request before
  (`just_request_none_cancel_in_subscription`); Z4, the subscriber had requested `.max(1)` and
  made the call from inside `receive(_:)` while the value was being handed over
  (`just_request_none_in_value`); Z5, the recorded state above, with that call alone
  (`just_request_none_without_demand`).
- Precondition: the demand passed to `request(_:)` of the subscription that `Just` hands over
  is zero, in whatever state the subscription is: before its value, while the value is being
  delivered, after the value and the end, and after `cancel()`, inside
  `receive(subscription:)` or after `subscribe(_:)` returned. No page states it ([Req] and
  [Dem] name no demand that may not be requested); the recorded cases meet it, and no golden
  contradicts it: no golden of the area passes a demand of zero to the subscription of `Just`.
  It is a property of that subscription alone: the subscriptions of `Empty` and `Fail` take a
  demand of zero in the states Z7 and Z8 show and deliver nothing for it; their other states
  are under "Not probed".
- What bounds it today, by goldens: `just_no_demand` (the same state one step short, without
  the call: the subscriber has only the subscription), `just_later_request` (the same state,
  `request(.max(1))` instead: the value and `.finished`), and `just_later_request_unlimited`
  (the same with `.unlimited`). In the other states, the same state one step short or the
  same call with a nonzero demand: after the end, `just_delivers_value_and_finishes` and
  `just_request_after_finish` (Z1); after `cancel()`, `just_cancel_before_request` (Z2);
  after `cancel()` inside `receive(subscription:)`, `just_cancel_in_subscription` (Z3); during
  delivery, `just_demand_max_one` and `just_request_in_value` (Z4). On the side of the other
  publishers: `empty_never_completes_request_none`, `empty_request_none_after_finish`, and
  `fail_request_none_after_failure` (Z7, Z8), where the same call returns.

## Not probed

- Thread safety of any member; every probe runs on one thread.
- `cancel()` of an `AnyCancellable` from inside its own closure, and `store(in:)` into a
  container while the container is being emptied: an implementation that locks may never
  return, and a probe that hangs gets no golden.
- The `description` of `AnyCancellable`, `Just`, `Empty`, and `Fail`: none of them is listed as
  `CustomStringConvertible`, so the text is the runtime's rendering of the type.
- What the pages do not let a source that must build show: that `Just` is not `Equatable`
  when `Output` is not, and `Fail` when `Failure` is not.
- A probe that ends the process on the Mac gets no golden (PROMPT.md §7.2); the call, the
  state, the inputs, and a precondition are then recorded under "Ended the process", and
  probes one step short and with the nearest other inputs and states take its place
  (R64 of `.claude/agents/nashi-probe-author.md`).
- A request after `request(.none)` on a live subscription of `Just` (Z6), which no probe can
  reach while the first call ends the process.
- `request(.none)` on the subscriptions of `Empty` and `Fail` in the states no golden shows:
  inside `receive(subscription:)` before any other call (the only state in which the
  subscription of `Fail` is live), and after `cancel()`. The goldens of Z7 and Z8 show only a
  live `Empty` after `subscribe(_:)` returned and both after their completion; for `Just`
  the states inside `receive(subscription:)` and after `cancel()` were probed apart (Z2, Z3),
  so analogy settles nothing. The implementation takes what assumes the least (R62 of
  `.claude/agents/nashi-implementer.md`): the call returns and delivers nothing, as in Z7 and Z8.
  Inputs that would settle it: a subscriber of `Fail<Int, E>(error:)` or `Empty<Int, Never>()` that
  calls `request(.none)` first in `receive(subscription:)`; `Empty<Int, Never>(completeImmediately:
  false)` subscribed, then `cancel()`, then `request(.none)`.
- `request(.none)` on the subscription of `Just` from a second thread while the first
  delivers the value.

## Probes

321 probes: 259 public and 62 holdout (19.3%). Of them, 4 public and 2 holdout were added in
cycle 43 for Z4, Z7, and Z8 and are kept; the 5 public probes of Z1 to Z5 ended the process
on the Mac and were deleted (see "Ended the process").

- 47 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or uses it from a local generic function with the documented
  constraints that is never called, so it does not reach an unimplemented body; it records
  one value because a probe that records nothing stops the run. The conformances of a type
  and the members they require share one compile probe.
- 212 public behavior probes, 4 of them those of cycle 43: `just_request_in_value` (Z4, a
  nonzero request in place of the one that ended the process), and the probes of Z7, Z8 (a),
  and Z8 (b). 85 of the others settle the Unspecified items above; their header
  starts with "Unspecified in the documentation". Every symbol with a page has at least a
  probe of the plain case, one of a boundary (a value or completion out of order, a repeated
  call, an optional or nested property, a failure type that is an existential), and one that
  uses it with another API (`AnySubscriber`, `Subscriber.receive()`, `Subscriptions.empty`,
  `CombineIdentifier`, a `Set`, an array, a dictionary, `Mirror`, a hand-written publisher).
- 62 holdout probes. Every one is a sibling of one public probe: the same statements with
  other inputs of the same kind (another input or failure type, other values, another number
  of calls, another container type), the same record keys, and a header that names that
  public probe as its sibling. No public probe is the sibling of two holdout probes. No behavior is observed by
  the holdout alone; the holdout has a sibling for 35 of the 85 public probes that settle an
  Unspecified item, as the list above says item by item, and for 25 other public probes. Of
  the 4 public probes of cycle 43 the holdout has a sibling for 2, `just_request_in_value`
  and the probe of Z8 (b), with another value, initial demand, and demand requested inside
  `receive(_:)`, or another output type, error value, and initial demand.
- Types a probe needs (a logging subscription, a logging subscriber, a publisher driven by
  hand, a target object, a counting cancellable, an error) are declared inside the probe
  function, because all probes are compiled into one module. A demand is recorded as its
  `max`, or `unlimited`. Hash values and the texts of local types are never recorded, only
  comparisons of them.
- Probes that observe deallocation hold the object under test in a variable they set to
  `nil`, or keep it alive with `withExtendedLifetime` up to the line that records, so that
  the compiler's choice of the last use does not move the observation.
- No probe depends on the locale, the time zone, the clock, the run loop, or the file system.

The files show the pairing: each holdout header names its public sibling in the line that
says the public set observes the same behavior with other inputs in it; that line, not the
last line of the header, gives the pair.

`tools/conform --filter Combine/Sink --holdout --no-write` built and ran the probes on Linux
against the declarations on 2026-11-26: every source compiles, and it reported 256 public and
60 holdout probes, all `NO_GOLDEN`, since the oracle had not run yet. The oracle then wrote a
golden for each of them except `just_request_none`, which was discarded (see Ended the
process). The probes added in cycle 43 are not in these counts. The oracle run of cycle 43
wrote goldens for those of Z7 and Z8; the five of Z1 to Z5 ended the process and were
deleted, and `just_request_in_value`, added in their place, has a golden.

## Declarations

`Sources/Combine/` declares every entry of the area in `SubscribersSink.swift`,
`SubscribersAssign.swift`, `AnyCancellable.swift`, `Just.swift`, `Empty.swift`, and
`Fail.swift`. Commit 2e97c3cd implemented them: the stored constants the pages show
(`Assign.keyPath`, `Just.output`, `Empty.completeImmediately`, `Fail.error`) are stored `let`
properties, and the behavior follows the pages and, where they are silent, the goldens named
above.

Oracle answers that narrow the pages:
- `Assign` does not clear `object` on a completion that arrives before any subscription:
  `assign_completion_before_subscription` records `object is nil` as false.

Not observed, so the implementation's choice has no source yet: the labels and values of the
mirror of the `Just` subscription and its `playgroundDescription`; the values (not the labels)
of the children of `Assign.customMirror`; whether that subscription releases its output after delivery; and calls from more than one
thread at once.

What the run of cycle 43 asks of the declarations: nothing new is declared and `api-docs`
does not change, since the subscription of `Just` has no public type. The one requirement is
on behavior: the process ends on `request(_:)` of the subscription of `Just` exactly under the
precondition of "Ended the process" (a demand of zero, in every state of that subscription),
and not on a demand of zero passed to the subscriptions of `Empty` and `Fail`, which return
and deliver nothing (Z7, Z8, and the states under "Not probed"). `Just.swift` meets it: the
first statement of `request(_:)` of that subscription is the precondition that the demand is
above zero, before any check of the state, so a demand of zero ends the process before the
value, during its delivery, after the end, and after `cancel()` alike; a nonzero demand goes
on to the state, as before. `Subscriptions.empty`, which `Empty` and `Fail` hand over,
ignores every request. No unit test covers the trap: the module has no test target, and no
probe can, since a probe that ends the process gets no golden.
