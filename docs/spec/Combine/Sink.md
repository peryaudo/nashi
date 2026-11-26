<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Sink

Spec memo for the subscribers `Subscribers.Sink` and `Subscribers.Assign`, the methods
`sink(receiveCompletion:receiveValue:)`, `sink(receiveValue:)`, and `assign(to:on:)` that
`Publisher` gets from them, `AnyCancellable` with the four `store(in:)` methods, and the
publishers `Just`, `Empty`, and `Fail` (PROMPT.md §7.6 step 2). Every statement is an own-words
summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say;
each such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Sink/`; holdout probes are counted but never named here
(RULEBOOK R56).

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

The oracle has run every probe of the area except `just_request_none` (see Not probed); where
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

## Not probed

- Thread safety of any member; every probe runs on one thread.
- `cancel()` of an `AnyCancellable` from inside its own closure, and `store(in:)` into a
  container while the container is being emptied: an implementation that locks may never
  return, and a probe that hangs gets no golden.
- The `description` of `AnyCancellable`, `Just`, `Empty`, and `Fail`: none of them is listed as
  `CustomStringConvertible`, so the text is the runtime's rendering of the type.
- What the pages do not let a source that must build show: that `Just` is not `Equatable`
  when `Output` is not, and `Fail` when `Failure` is not.
- A probe above that ends the process on the Mac gets no golden (PROMPT.md §7.2) and is
  discarded in step 5; its item then moves here.
- What the subscription of `Just` does with a request for nothing. Oracle observation: the
  probe `just_request_none`, which subscribed without a demand and then called
  `request(.none)` on the subscription `Just` handed over, ended the oracle host's process
  on the Mac and got no golden; the oracle returned no message that says why. The probe was
  discarded, since a probe cannot record the end of its own process, and no golden settles
  this item.

## Probes

315 probes: 255 public and 60 holdout (19.0%).

- 47 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or uses it from a local generic function with the documented
  constraints that is never called, so it does not reach an unimplemented body; it records
  one value because a probe that records nothing stops the run. The conformances of a type
  and the members they require share one compile probe.
- 208 public behavior probes. 85 of them settle the Unspecified items above; their header
  starts with "Unspecified in the documentation". Every symbol with a page has at least a
  probe of the plain case, one of a boundary (a value or completion out of order, a repeated
  call, an optional or nested property, a failure type that is an existential), and one that
  uses it with another API (`AnySubscriber`, `Subscriber.receive()`, `Subscriptions.empty`,
  `CombineIdentifier`, a `Set`, an array, a dictionary, `Mirror`, a hand-written publisher).
- 60 holdout probes. Every one is a sibling of one public probe: the same statements with
  other inputs of the same kind (another input or failure type, other values, another number
  of calls, another container type), the same record keys, and a header that names that
  public probe. No public probe is named by two holdout probes. No behavior is observed by
  the holdout alone; the holdout has a sibling for 35 of the 85 public probes that settle an
  Unspecified item, as the list above says item by item, and for 25 other public probes.
- Types a probe needs (a logging subscription, a logging subscriber, a publisher driven by
  hand, a target object, a counting cancellable, an error) are declared inside the probe
  function, because all probes are compiled into one module. A demand is recorded as its
  `max`, or `unlimited`. Hash values and the texts of local types are never recorded, only
  comparisons of them.
- Probes that observe deallocation hold the object under test in a variable they set to
  `nil`, or keep it alive with `withExtendedLifetime` up to the line that records, so that
  the compiler's choice of the last use does not move the observation.
- No probe depends on the locale, the time zone, the clock, the run loop, or the file system.

The files show the pairing: each holdout header ends with the name of its public sibling.

`tools/conform --filter Combine/Sink --holdout --no-write` built and ran the probes on Linux
against the declarations on 2026-11-26: every source compiles, and it reported 256 public and
60 holdout probes, all `NO_GOLDEN`, since the oracle had not run yet. The oracle then wrote a
golden for each of them except `just_request_none`, which was discarded (see Not probed).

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
of the children of `Assign.customMirror`; `request(.none)` on a `Just` subscription that has
delivered or been cancelled; whether that subscription releases its output after delivery;
and calls from more than one thread at once.
