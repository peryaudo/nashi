<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Mapping

Spec memo for the mapping operators of `Publisher` (`map` with a closure and with one, two, and
three key paths, `tryMap`, `mapError`, `replaceNil`, `scan`, `tryScan`, `setFailureType(to:)`), the
nine publishers they return (`Publishers.Map`, `TryMap`, `MapError`, `MapKeyPath`, `MapKeyPath2`,
`MapKeyPath3`, `Scan`, `TryScan`, `SetFailureType`), and the overloads those publishers declare
for themselves (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited
page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item names the
public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Mapping/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The oracle has run: 418 of the 420 public probes have a golden. `scan_state_per_subscriber`
and `try_scan_state_per_subscriber` were quarantined (their runs did not agree) and settle
nothing. The answer to each Unspecified item is stated under "Answers from the oracle run",
with the public probe whose golden shows it; the implementation under `Sources/Combine/`
follows those answers.

## Sources

Fetched 2026-11-26, one page at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Pub] | https://developer.apple.com/documentation/combine/publisher (the lists "Mapping elements" and "Identifying properties with key paths") |
| [map] | https://developer.apple.com/documentation/combine/publisher/map(_:)-99evh |
| [mapK] | https://developer.apple.com/documentation/combine/publisher/map(_:)-6sm0a, https://developer.apple.com/documentation/combine/publisher/map(_:_:), https://developer.apple.com/documentation/combine/publisher/map(_:_:_:) |
| [tryMap] | https://developer.apple.com/documentation/combine/publisher/trymap(_:) |
| [mapError] | https://developer.apple.com/documentation/combine/publisher/maperror(_:) |
| [replaceNil] | https://developer.apple.com/documentation/combine/publisher/replacenil(with:) |
| [scan] | https://developer.apple.com/documentation/combine/publisher/scan(_:_:) |
| [tryScan] | https://developer.apple.com/documentation/combine/publisher/tryscan(_:_:) |
| [setFT] | https://developer.apple.com/documentation/combine/publisher/setfailuretype(to:) |
| [Map] | https://developer.apple.com/documentation/combine/publishers/map and its member pages `init(upstream:transform:)`, `map(_:)`, `trymap(_:)`, `failure`, `upstream`, `transform` |
| [TryMap] | https://developer.apple.com/documentation/combine/publishers/trymap and its member pages `init(upstream:transform:)`, `map(_:)`, `trymap(_:)`, `failure`, `upstream`, `transform` |
| [MapError] | https://developer.apple.com/documentation/combine/publishers/maperror and its member pages `init(upstream:_:)`, `init(upstream:transform:)`, `output`, `upstream`, `transform` |
| [MapKP] | https://developer.apple.com/documentation/combine/publishers/mapkeypath (`failure`, `upstream`, `keypath`), https://developer.apple.com/documentation/combine/publishers/mapkeypath2 (`output`, `failure`, `upstream`, `keypath0`, `keypath1`), https://developer.apple.com/documentation/combine/publishers/mapkeypath3 (`output`, `failure`, `upstream`, `keypath0`, `keypath1`, `keypath2`) |
| [Scan] | https://developer.apple.com/documentation/combine/publishers/scan and its member pages `init(upstream:initialresult:nextpartialresult:)`, `failure`, `upstream`, `initialresult`, `nextpartialresult` |
| [TryScan] | https://developer.apple.com/documentation/combine/publishers/tryscan and the member pages of the same names |
| [SetFT] | https://developer.apple.com/documentation/combine/publishers/setfailuretype and its member pages `init(upstream:)`, `setfailuretype(to:)`, `output`, `upstream`, `==(_:_:)`, `equatable-implementations` |

Pages that do not exist (HTTP 404 on 2026-11-26): `receive(subscriber:)` under each of the nine
types; `output` under `map`, `trymap`, `mapkeypath`, `scan`, and `tryscan`, where the output is
a generic parameter; `failure` under `maperror` and `setfailuretype`, where the failure is one.
Statements about `Publisher`, `Subscriber`, `Subscription`, and demand rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about `Publishers.Sequence` and its own
overloads of these operators on `docs/spec/Combine/Sequence.md`.

## Scope

- In: the 84 entries `api-docs/Combine.json` lists under the area `Combine/Mapping`: the
  10 operators of `Publisher`, the 9 structures, their 10 conformances (`Publisher` for each,
  `Equatable` for `SetFailureType`), 11 type aliases with a page, 7 initializers, 22 properties,
  5 overloads the structures declare for themselves (`map(_:)` and `tryMap(_:)` of `Map` and of
  `TryMap`, `setFailureType(to:)` of `SetFailureType`), the operator `==` of `SetFailureType`,
  and the 9 `receive(subscriber:)` that `Publisher` requires, which have no page under the type
  (recorded with `requirementOf` and the protocol's page).
- Everything is available from iOS 13. Nothing is deprecated.
- `Publisher.map(_:)` is two entries, one with a closure and one with a key path; an entry is
  identified by its name, kind, declaration, and `where` clause.
- Out: the overloads of these operators that `Publishers.Sequence`, `Optional.Publisher`, and
  `Result.Publisher` declare (`Combine/Sequence`), and those of `Just`. Out as well: `flatMap`,
  `compactMap`, `tryCompactMap` (`Combine/Flattening`, `Combine/Filtering`), and
  `Publishers.Output`, the page the lists of [Map], [TryMap], [MapKP], [Scan], and [TryScan] link
  under "Output" although the output of those types is their generic parameter.
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `MapKeyPath`, `MapKeyPath2`, and `MapKeyPath3` get no public initializer: [MapKP] lists none.
  They can be made only with the three key-path forms of `map`.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for
  that type's output and failure; the `where` clause in `api-docs` is written from those, since
  no page states it.
- [TryMap] and [TryScan] give the alias as `typealias Failure = Error`; `api-docs` keeps that
  text and the declaration writes the same type as `any Error`.
- Where the output or the failure of a type is its generic parameter there is no alias to
  record; the compile probe of the conformance checks both types all the same.
- [setFT] states `E : Error` in the declaration and "the failure is `Never`" as the condition of
  the extension; the entry carries both in `where`.
- The page of `Publishers.Scan.nextPartialResult` calls the closure error-throwing, and its
  declaration does not throw. The declaration is followed; `compile_Scan_nextPartialResult`
  built on the Mac with the non-throwing type, so the declaration is right.

## Documented behavior

`map(_:)` with a closure [map], `Publishers.Map` [Map]
- Hands each element of the upstream to the closure and publishes what the closure returns, as
  `map` of the standard library does for a sequence. In the page's example a sequence publisher
  of six integers mapped through a dictionary lookup with a default delivers six strings in
  order. A closure that can throw belongs to `tryMap`.
- The closure is escaping. The result is `Publishers.Map<Self, T>`; its failure type is the
  upstream's. `init(upstream:transform:)` takes the upstream and the closure, and `upstream` and
  `transform` hold them.
- `Map` declares `map(_:)`, which returns a `Map` over the same upstream with the new output
  type, and `tryMap(_:)`, which returns a `TryMap` over the same upstream. Their pages have no
  text.

`map` with key paths [mapK], `Publishers.MapKeyPath`, `MapKeyPath2`, `MapKeyPath3` [MapKP]
- With one key path of the output, publishes the value at that key path of each element; with
  two or three, publishes the values as a tuple in the order of the key paths. In the examples
  a `Just` of a structure mapped with one, two, and three key paths delivers the one property,
  a pair, and a triple.
- The failure type is the upstream's. `upstream` and `keyPath` (or `keyPath0`, `keyPath1`,
  `keyPath2`) hold what was given. No initializer is documented.

`tryMap(_:)` [tryMap], `Publishers.TryMap` [TryMap]
- As `map`, with a closure that can throw; when it throws, the publisher fails with the error
  thrown. In the example a sequence publisher of six integers delivers five strings and then a
  failure that wraps the error thrown for the sixth.
- The failure type is `Error`. `init(upstream:transform:)`, `upstream`, and `transform` as for
  `Map`. `TryMap` declares `map(_:)` and `tryMap(_:)`, both returning a `TryMap` over the same
  upstream; their pages have no text.

`mapError(_:)` [mapError], `Publishers.MapError` [MapError]
- Converts a failure of the upstream into another error with the closure and fails with the
  closure's result; meant for replacing one error type with another, or for making error types
  match. In the example a `tryMap` that throws at the sixth element is followed by a `mapError`
  that wraps the error, and the sink receives five values and a failure with the wrapper.
- The output type is the upstream's. Two initializers take the upstream and the closure, one
  with the label `transform:` and one without a label (its page has no text); `upstream` and
  `transform` hold them.

`replaceNil(with:)` [replaceNil]
- Exists where the output is an optional of `T`; takes a `T` and returns
  `Publishers.Map<Self, T>`: each `nil` element is replaced with the element given. The page's
  example prints the delivered elements as optionals, which a `Map` to `T` cannot deliver; see
  the Unspecified item.

`scan(_:_:)` [scan], `Publishers.Scan` [Scan]
- Calls the closure for each element with the closure's previous result and the element, and
  publishes each result; the first call receives the initial result. In the example the range
  0 through 5 scanned from 0 with addition delivers 0, 1, 3, 6, 10, 15.
- The failure type is the upstream's. `init(upstream:initialResult:nextPartialResult:)` takes,
  and the three properties of those names hold, the upstream, the initial result, and the
  closure.

`tryScan(_:_:)` [tryScan], `Publishers.TryScan` [TryScan]
- As `scan`, with a closure that can throw; when it throws, the publisher fails with that
  error. In the example integers are scanned from 10 with a division that throws for a zero;
  the results before the zero are delivered, and then the failure with the error thrown.
- The failure type is `Error`. Initializer and properties as for `Scan`.

`setFailureType(to:)` [setFT], `Publishers.SetFailureType` [SetFT]
- Exists where the upstream cannot fail. Returns a publisher that declares the failure type
  given and never fails with it: it finishes normally. Meant for matching the failure types of
  two publishers; an upstream that can fail is converted with `mapError` instead.
- The output type is the upstream's. `init(upstream:)` takes the upstream and `upstream` holds
  it. `SetFailureType` declares `setFailureType(to:)` itself, which returns a `SetFailureType`
  over the same upstream with the new failure type.
- It is `Equatable` where the upstream is: `==` is true exactly when the two `upstream`
  properties are equal.

Probes of documented statements (their headers start with "Documented"): `<operator>_values`
for each of the ten operators, `try_map_no_throw` and `try_scan_no_throw`,
`prop_<Type>_upstream` with its `_boundary` and `_subscribed_directly` for each of the nine
types, `set_failure_type_equal_same`, and `set_failure_type_equal_different`. The `_values`
probes also record what the pages leave open, listed below.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs when it is
subscribed to, what its subscription is asked for, and what demand each element it sends hands
back, and from a subscriber written in the probe, which logs every call. The inputs are chosen
so that the open answers differ in the log: a request that is passed on, replaced, or dropped
shows as a line of the upstream's subscription or its absence; an order of closure and delivery
shows as the order of two lines; an order of arguments shows in a concatenation or a
subtraction. Each item names the public probe whose golden settles it; "and a holdout
probe" marks the items whose probe has a sibling in the holdout. The answers are under "Answers
from the oracle run" below.

The pages say what values come out, and that the `try` forms fail with the error thrown.
Everything about demand, cancellation, what is subscribed to the upstream, the subscriptions,
what happens after a completion, and what keeps a subscriber alive is open, and so is the whole
behavior of the overloads whose pages have no text.

`Publisher.map(_:)` with a closure
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `map_values` and a holdout probe.
- What a subscriber of map with a closure receives when the upstream finishes without an element,
  and whether the closure runs: `map_empty`.
- What a subscriber of map with a closure receives when the upstream fails after one element, and
  what it does with an element sent after the failure: `map_upstream_failure` and a holdout probe.
- What map with a closure asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `map_demand_in_steps` and a holdout probe.
- What map with a closure does with the demand its subscriber returns from receive(_:): whether it
  hands it back to the upstream, requests it, or drops it: `map_returned_demand` and a holdout
  probe.
- Whether map with a closure delivers elements the upstream sends although the subscriber requested
  nothing: `map_value_without_demand` and a holdout probe.
- Whether map with a closure passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `map_cancel` and a holdout probe.
- What map with a closure passes upstream for a second cancel() and for a request after cancel():
  `map_cancel_twice`.
- What map with a closure does with an element and a second completion the upstream sends after it
  finished: `map_after_completion`.
- Whether the subscription a subscriber of map with a closure receives is the one the upstream
  handed over, and its text: `map_subscription_identity`.
- Whether the subscription a subscriber of map with a closure receives has a text, a mirror, and a
  playground description of its own: `map_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  map with a closure receives: `map_subscription_mirror`.
- The playground description of the subscription a subscriber of map with a closure receives:
  `map_subscription_playground`.
- Whether map with a closure subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `map_inner_identity`.
- Whether what map with a closure subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `map_inner_describable`.
- The labels of the children and the display style of the mirror of what map with a closure
  subscribes to the upstream: `map_inner_mirror`.
- The playground description of what map with a closure subscribes to the upstream:
  `map_inner_playground`.
- Whether a subscriber of map with a closure receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does: `map_late_subscription`.
- What map with a closure does with a second subscription the upstream hands over: whether it passes
  it on, cancels it, or ignores it: `map_second_subscription`.
- What the publisher map with a closure returns holds, and that neither the closure runs nor the
  upstream is subscribed to before a subscriber arrives: `map_stored` and a holdout probe.
- What two sinks on one publisher made by map with a closure over a PassthroughSubject receive, and
  how often the closure runs for each element: `map_subject_two_sinks` and a holdout probe.
- What a subscriber of map with a closure over a sequence publisher receives for a demand of two and
  then an unlimited one: `map_sequence_demand`.
- Whether map with a closure lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `map_releases_on_finish`.
- Whether map with a closure lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `map_releases_on_cancel`.

`Publisher.map(_:)` with a key path
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `map_key_path_values` and a holdout probe.
- What a subscriber of map with a key path receives when the upstream finishes without an element,
  and whether the closure runs: `map_key_path_empty`.
- What a subscriber of map with a key path receives when the upstream fails after one element, and
  what it does with an element sent after the failure: `map_key_path_upstream_failure` and a holdout
  probe.
- What map with a key path asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `map_key_path_demand_in_steps` and a holdout probe.
- What map with a key path does with the demand its subscriber returns from receive(_:): whether it
  hands it back to the upstream, requests it, or drops it: `map_key_path_returned_demand` and a
  holdout probe.
- Whether map with a key path delivers elements the upstream sends although the subscriber requested
  nothing: `map_key_path_value_without_demand` and a holdout probe.
- Whether map with a key path passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `map_key_path_cancel` and a holdout probe.
- What map with a key path passes upstream for a second cancel() and for a request after cancel():
  `map_key_path_cancel_twice`.
- What map with a key path does with an element and a second completion the upstream sends after it
  finished: `map_key_path_after_completion`.
- Whether the subscription a subscriber of map with a key path receives is the one the upstream
  handed over, and its text: `map_key_path_subscription_identity`.
- Whether the subscription a subscriber of map with a key path receives has a text, a mirror, and a
  playground description of its own: `map_key_path_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  map with a key path receives: `map_key_path_subscription_mirror`.
- The playground description of the subscription a subscriber of map with a key path receives:
  `map_key_path_subscription_playground`.
- Whether map with a key path subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `map_key_path_inner_identity`.
- Whether what map with a key path subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `map_key_path_inner_describable`.
- The labels of the children and the display style of the mirror of what map with a key path
  subscribes to the upstream: `map_key_path_inner_mirror`.
- The playground description of what map with a key path subscribes to the upstream:
  `map_key_path_inner_playground`.
- Whether a subscriber of map with a key path receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does:
  `map_key_path_late_subscription`.
- What map with a key path does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `map_key_path_second_subscription`.
- What the publisher map with a key path returns holds, and that neither the closure runs nor the
  upstream is subscribed to before a subscriber arrives: `map_key_path_stored` and a holdout probe.
- What two sinks on one publisher made by map with a key path over a PassthroughSubject receive, and
  how often the closure runs for each element: `map_key_path_subject_two_sinks` and a holdout probe.
- What a subscriber of map with a key path over a sequence publisher receives for a demand of two
  and then an unlimited one: `map_key_path_sequence_demand`.
- Whether map with a key path lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `map_key_path_releases_on_finish`.
- Whether map with a key path lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `map_key_path_releases_on_cancel`.

`Publisher.map(_:_:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `map_key_path2_values` and a holdout probe.
- What a subscriber of map with two key paths receives when the upstream finishes without an
  element, and whether the closure runs: `map_key_path2_empty`.
- What a subscriber of map with two key paths receives when the upstream fails after one element,
  and what it does with an element sent after the failure: `map_key_path2_upstream_failure` and a
  holdout probe.
- What map with two key paths asks the upstream for when its subscriber requests a number, then
  another number, then an unlimited number: `map_key_path2_demand_in_steps` and a holdout probe.
- What map with two key paths does with the demand its subscriber returns from receive(_:): whether
  it hands it back to the upstream, requests it, or drops it: `map_key_path2_returned_demand` and a
  holdout probe.
- Whether map with two key paths delivers elements the upstream sends although the subscriber
  requested nothing: `map_key_path2_value_without_demand` and a holdout probe.
- Whether map with two key paths passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `map_key_path2_cancel` and a holdout probe.
- What map with two key paths passes upstream for a second cancel() and for a request after
  cancel(): `map_key_path2_cancel_twice`.
- What map with two key paths does with an element and a second completion the upstream sends after
  it finished: `map_key_path2_after_completion`.
- Whether the subscription a subscriber of map with two key paths receives is the one the upstream
  handed over, and its text: `map_key_path2_subscription_identity`.
- Whether the subscription a subscriber of map with two key paths receives has a text, a mirror, and
  a playground description of its own: `map_key_path2_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  map with two key paths receives: `map_key_path2_subscription_mirror`.
- The playground description of the subscription a subscriber of map with two key paths receives:
  `map_key_path2_subscription_playground`.
- Whether map with two key paths subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `map_key_path2_inner_identity`.
- Whether what map with two key paths subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `map_key_path2_inner_describable`.
- The labels of the children and the display style of the mirror of what map with two key paths
  subscribes to the upstream: `map_key_path2_inner_mirror`.
- The playground description of what map with two key paths subscribes to the upstream:
  `map_key_path2_inner_playground`.
- Whether a subscriber of map with two key paths receives a subscription before the upstream hands
  one over, and what happens to an element the upstream sends before it does:
  `map_key_path2_late_subscription`.
- What map with two key paths does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `map_key_path2_second_subscription`.
- What the publisher map with two key paths returns holds, and that neither the closure runs nor the
  upstream is subscribed to before a subscriber arrives: `map_key_path2_stored`.
- What two sinks on one publisher made by map with two key paths over a PassthroughSubject receive,
  and how often the closure runs for each element: `map_key_path2_subject_two_sinks` and a holdout
  probe.
- What a subscriber of map with two key paths over a sequence publisher receives for a demand of two
  and then an unlimited one: `map_key_path2_sequence_demand`.
- Whether map with two key paths lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `map_key_path2_releases_on_finish`.
- Whether map with two key paths lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `map_key_path2_releases_on_cancel`.
- In which order map with two and with three key paths reads the key paths of one element:
  `map_key_paths_read_order`.

`Publisher.map(_:_:_:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `map_key_path3_values` and a holdout probe.
- What a subscriber of map with three key paths receives when the upstream finishes without an
  element, and whether the closure runs: `map_key_path3_empty`.
- What a subscriber of map with three key paths receives when the upstream fails after one element,
  and what it does with an element sent after the failure: `map_key_path3_upstream_failure` and a
  holdout probe.
- What map with three key paths asks the upstream for when its subscriber requests a number, then
  another number, then an unlimited number: `map_key_path3_demand_in_steps` and a holdout probe.
- What map with three key paths does with the demand its subscriber returns from receive(_:):
  whether it hands it back to the upstream, requests it, or drops it:
  `map_key_path3_returned_demand` and a holdout probe.
- Whether map with three key paths delivers elements the upstream sends although the subscriber
  requested nothing: `map_key_path3_value_without_demand` and a holdout probe.
- Whether map with three key paths passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `map_key_path3_cancel` and a holdout probe.
- What map with three key paths passes upstream for a second cancel() and for a request after
  cancel(): `map_key_path3_cancel_twice`.
- What map with three key paths does with an element and a second completion the upstream sends
  after it finished: `map_key_path3_after_completion`.
- Whether the subscription a subscriber of map with three key paths receives is the one the upstream
  handed over, and its text: `map_key_path3_subscription_identity`.
- Whether the subscription a subscriber of map with three key paths receives has a text, a mirror,
  and a playground description of its own: `map_key_path3_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  map with three key paths receives: `map_key_path3_subscription_mirror`.
- The playground description of the subscription a subscriber of map with three key paths receives:
  `map_key_path3_subscription_playground`.
- Whether map with three key paths subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `map_key_path3_inner_identity`.
- Whether what map with three key paths subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `map_key_path3_inner_describable`.
- The labels of the children and the display style of the mirror of what map with three key paths
  subscribes to the upstream: `map_key_path3_inner_mirror`.
- The playground description of what map with three key paths subscribes to the upstream:
  `map_key_path3_inner_playground`.
- Whether a subscriber of map with three key paths receives a subscription before the upstream hands
  one over, and what happens to an element the upstream sends before it does:
  `map_key_path3_late_subscription`.
- What map with three key paths does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `map_key_path3_second_subscription`.
- What the publisher map with three key paths returns holds, and that neither the closure runs nor
  the upstream is subscribed to before a subscriber arrives: `map_key_path3_stored`.
- What two sinks on one publisher made by map with three key paths over a PassthroughSubject
  receive, and how often the closure runs for each element: `map_key_path3_subject_two_sinks` and a
  holdout probe.
- What a subscriber of map with three key paths over a sequence publisher receives for a demand of
  two and then an unlimited one: `map_key_path3_sequence_demand`.
- Whether map with three key paths lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `map_key_path3_releases_on_finish`.
- Whether map with three key paths lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `map_key_path3_releases_on_cancel`.

`Publisher.tryMap(_:)`
- Whether it cancels the upstream, and what it does with the elements and the completion the
  upstream sends afterwards: `try_map_values` and a holdout probe.
- What the upstream is asked for and handed back: `try_map_no_throw`.
- Whether tryMap passes a request and a cancel() upstream after its closure threw:
  `try_map_throws_then_request` and a holdout probe.
- What a subscriber of tryMap receives when the upstream finishes without an element, and whether
  the closure runs: `try_map_empty`.
- What a subscriber of tryMap receives when the upstream fails after one element, and what it does
  with an element sent after the failure: `try_map_upstream_failure` and a holdout probe.
- What tryMap asks the upstream for when its subscriber requests a number, then another number, then
  an unlimited number: `try_map_demand_in_steps` and a holdout probe.
- What tryMap does with the demand its subscriber returns from receive(_:): whether it hands it back
  to the upstream, requests it, or drops it: `try_map_returned_demand` and a holdout probe.
- Whether tryMap delivers elements the upstream sends although the subscriber requested nothing:
  `try_map_value_without_demand` and a holdout probe.
- Whether tryMap passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `try_map_cancel` and a holdout probe.
- What tryMap passes upstream for a second cancel() and for a request after cancel():
  `try_map_cancel_twice`.
- What tryMap does with an element and a second completion the upstream sends after it finished:
  `try_map_after_completion`.
- Whether the subscription a subscriber of tryMap receives is the one the upstream handed over, and
  its text: `try_map_subscription_identity`.
- Whether the subscription a subscriber of tryMap receives has a text, a mirror, and a playground
  description of its own: `try_map_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMap receives: `try_map_subscription_mirror`.
- The playground description of the subscription a subscriber of tryMap receives:
  `try_map_subscription_playground`.
- Whether tryMap subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `try_map_inner_identity`.
- Whether what tryMap subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `try_map_inner_describable`.
- The labels of the children and the display style of the mirror of what tryMap subscribes to the
  upstream: `try_map_inner_mirror`.
- The playground description of what tryMap subscribes to the upstream: `try_map_inner_playground`.
- Whether a subscriber of tryMap receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `try_map_late_subscription`.
- What tryMap does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `try_map_second_subscription`.
- What the publisher tryMap returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `try_map_stored` and a holdout probe.
- What two sinks on one publisher made by tryMap over a PassthroughSubject receive, and how often
  the closure runs for each element: `try_map_subject_two_sinks` and a holdout probe.
- What a subscriber of tryMap over a sequence publisher receives for a demand of two and then an
  unlimited one: `try_map_sequence_demand`.
- Whether tryMap lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_map_releases_on_finish`.
- Whether tryMap lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `try_map_releases_on_cancel`.
- Whether tryMap passes a failure of the upstream on unchanged as an error of the same type and
  value: `try_map_upstream_error_identity` and a holdout probe.

`Publisher.mapError(_:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `map_error_values` and a holdout probe.
- What a subscriber of mapError receives when the upstream finishes without an element, and whether
  the closure runs: `map_error_empty`.
- What a subscriber of mapError receives when the upstream fails after one element, and what it does
  with an element sent after the failure: `map_error_upstream_failure` and a holdout probe.
- What mapError asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: `map_error_demand_in_steps` and a holdout probe.
- What mapError does with the demand its subscriber returns from receive(_:): whether it hands it
  back to the upstream, requests it, or drops it: `map_error_returned_demand` and a holdout probe.
- Whether mapError delivers elements the upstream sends although the subscriber requested nothing:
  `map_error_value_without_demand` and a holdout probe.
- Whether mapError passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `map_error_cancel` and a holdout probe.
- What mapError passes upstream for a second cancel() and for a request after cancel():
  `map_error_cancel_twice`.
- What mapError does with an element and a second completion the upstream sends after it finished:
  `map_error_after_completion`.
- Whether the subscription a subscriber of mapError receives is the one the upstream handed over,
  and its text: `map_error_subscription_identity`.
- Whether the subscription a subscriber of mapError receives has a text, a mirror, and a playground
  description of its own: `map_error_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  mapError receives: `map_error_subscription_mirror`.
- The playground description of the subscription a subscriber of mapError receives:
  `map_error_subscription_playground`.
- Whether mapError subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `map_error_inner_identity`.
- Whether what mapError subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `map_error_inner_describable`.
- The labels of the children and the display style of the mirror of what mapError subscribes to the
  upstream: `map_error_inner_mirror`.
- The playground description of what mapError subscribes to the upstream:
  `map_error_inner_playground`.
- Whether a subscriber of mapError receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `map_error_late_subscription`.
- What mapError does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `map_error_second_subscription`.
- What the publisher mapError returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `map_error_stored` and a holdout probe.
- What two sinks on one publisher made by mapError over a PassthroughSubject receive, and how often
  the closure runs for each element: `map_error_subject_two_sinks` and a holdout probe.
- What a subscriber of mapError over a sequence publisher receives for a demand of two and then an
  unlimited one: `map_error_sequence_demand`.
- Whether mapError lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `map_error_releases_on_finish`.
- Whether mapError lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `map_error_releases_on_cancel`.
- Whether mapError runs its closure when the upstream finishes normally, and how often for one
  failure with two subscribers: `map_error_closure_only_on_failure`.

`Publisher.replaceNil(with:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `replace_nil_values` and a holdout probe.
- What a subscriber of replaceNil receives when the upstream finishes without an element, and
  whether the closure runs: `replace_nil_empty`.
- What a subscriber of replaceNil receives when the upstream fails after one element, and what it
  does with an element sent after the failure: `replace_nil_upstream_failure` and a holdout probe.
- What replaceNil asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: `replace_nil_demand_in_steps` and a holdout probe.
- What replaceNil does with the demand its subscriber returns from receive(_:): whether it hands it
  back to the upstream, requests it, or drops it: `replace_nil_returned_demand` and a holdout probe.
- Whether replaceNil delivers elements the upstream sends although the subscriber requested nothing:
  `replace_nil_value_without_demand` and a holdout probe.
- Whether replaceNil passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `replace_nil_cancel` and a holdout probe.
- What replaceNil passes upstream for a second cancel() and for a request after cancel():
  `replace_nil_cancel_twice`.
- What replaceNil does with an element and a second completion the upstream sends after it finished:
  `replace_nil_after_completion`.
- Whether the subscription a subscriber of replaceNil receives is the one the upstream handed over,
  and its text: `replace_nil_subscription_identity`.
- Whether the subscription a subscriber of replaceNil receives has a text, a mirror, and a
  playground description of its own: `replace_nil_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  replaceNil receives: `replace_nil_subscription_mirror`.
- The playground description of the subscription a subscriber of replaceNil receives:
  `replace_nil_subscription_playground`.
- Whether replaceNil subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `replace_nil_inner_identity`.
- Whether what replaceNil subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `replace_nil_inner_describable`.
- The labels of the children and the display style of the mirror of what replaceNil subscribes to
  the upstream: `replace_nil_inner_mirror`.
- The playground description of what replaceNil subscribes to the upstream:
  `replace_nil_inner_playground`.
- Whether a subscriber of replaceNil receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `replace_nil_late_subscription`.
- What replaceNil does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `replace_nil_second_subscription`.
- What the publisher replaceNil returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `replace_nil_stored` and a holdout probe.
- What two sinks on one publisher made by replaceNil over a PassthroughSubject receive, and how
  often the closure runs for each element: `replace_nil_subject_two_sinks` and a holdout probe.
- What a subscriber of replaceNil over a sequence publisher receives for a demand of two and then an
  unlimited one: `replace_nil_sequence_demand`.
- Whether replaceNil lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `replace_nil_releases_on_finish`.
- Whether replaceNil lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `replace_nil_releases_on_cancel`.
- Which elements replaceNil replaces when the element type is an optional of an optional: only the
  outer nil, or the inner one as well: `replace_nil_nested_optional`.
- Whether the elements replaceNil publishes are of the wrapped type, as its signature says, or
  optionals, as the example on its page prints: `replace_nil_output_type`.

`Publisher.scan(_:_:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `scan_values` and a holdout probe.
- What a subscriber of scan receives when the upstream finishes without an element, and whether the
  closure runs: `scan_empty`.
- What a subscriber of scan receives when the upstream fails after one element, and what it does
  with an element sent after the failure: `scan_upstream_failure` and a holdout probe.
- What scan asks the upstream for when its subscriber requests a number, then another number, then
  an unlimited number: `scan_demand_in_steps` and a holdout probe.
- What scan does with the demand its subscriber returns from receive(_:): whether it hands it back
  to the upstream, requests it, or drops it: `scan_returned_demand` and a holdout probe.
- Whether scan delivers elements the upstream sends although the subscriber requested nothing:
  `scan_value_without_demand` and a holdout probe.
- Whether scan passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `scan_cancel` and a holdout probe.
- What scan passes upstream for a second cancel() and for a request after cancel():
  `scan_cancel_twice`.
- What scan does with an element and a second completion the upstream sends after it finished:
  `scan_after_completion`.
- Whether the subscription a subscriber of scan receives is the one the upstream handed over, and
  its text: `scan_subscription_identity`.
- Whether the subscription a subscriber of scan receives has a text, a mirror, and a playground
  description of its own: `scan_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  scan receives: `scan_subscription_mirror`.
- The playground description of the subscription a subscriber of scan receives:
  `scan_subscription_playground`.
- Whether scan subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `scan_inner_identity`.
- Whether what scan subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `scan_inner_describable`.
- The labels of the children and the display style of the mirror of what scan subscribes to the
  upstream: `scan_inner_mirror`.
- The playground description of what scan subscribes to the upstream: `scan_inner_playground`.
- Whether a subscriber of scan receives a subscription before the upstream hands one over, and what
  happens to an element the upstream sends before it does: `scan_late_subscription`.
- What scan does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `scan_second_subscription`.
- What the publisher scan returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `scan_stored` and a holdout probe.
- What two sinks on one publisher made by scan over a PassthroughSubject receive, and how often the
  closure runs for each element: `scan_subject_two_sinks` and a holdout probe.
- What a subscriber of scan over a sequence publisher receives for a demand of two and then an
  unlimited one: `scan_sequence_demand`.
- Whether scan lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `scan_releases_on_finish`.
- Whether scan lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `scan_releases_on_cancel`.
- Whether scan publishes its initial result before the first element, which the example on its page
  cannot show because its first element is zero: `scan_initial_result_not_first` and a holdout
  probe.
- Whether each subscriber of scan starts from the initial result, or the second continues where the
  first stopped: `scan_subject_two_sinks`, whose closure log shows which accumulator each sink's
  first element met. `scan_state_per_subscriber` asks the same with a second subscriber that
  arrives later, but the oracle quarantined it (its three runs did not agree), so it settles
  nothing.

`Publisher.tryScan(_:_:)`
- Whether it cancels the upstream, and what it does with the elements and the completion the
  upstream sends afterwards: `try_scan_values` and a holdout probe.
- What the upstream is asked for and handed back: `try_scan_no_throw`.
- Whether tryScan passes a request and a cancel() upstream after its closure threw:
  `try_scan_throws_then_request` and a holdout probe.
- What a subscriber of tryScan receives when the upstream finishes without an element, and whether
  the closure runs: `try_scan_empty`.
- What a subscriber of tryScan receives when the upstream fails after one element, and what it does
  with an element sent after the failure: `try_scan_upstream_failure` and a holdout probe.
- What tryScan asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: `try_scan_demand_in_steps` and a holdout probe.
- What tryScan does with the demand its subscriber returns from receive(_:): whether it hands it
  back to the upstream, requests it, or drops it: `try_scan_returned_demand` and a holdout probe.
- Whether tryScan delivers elements the upstream sends although the subscriber requested nothing:
  `try_scan_value_without_demand` and a holdout probe.
- Whether tryScan passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `try_scan_cancel` and a holdout probe.
- What tryScan passes upstream for a second cancel() and for a request after cancel():
  `try_scan_cancel_twice`.
- What tryScan does with an element and a second completion the upstream sends after it finished:
  `try_scan_after_completion`.
- Whether the subscription a subscriber of tryScan receives is the one the upstream handed over, and
  its text: `try_scan_subscription_identity`.
- Whether the subscription a subscriber of tryScan receives has a text, a mirror, and a playground
  description of its own: `try_scan_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryScan receives: `try_scan_subscription_mirror`.
- The playground description of the subscription a subscriber of tryScan receives:
  `try_scan_subscription_playground`.
- Whether tryScan subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `try_scan_inner_identity`.
- Whether what tryScan subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_scan_inner_describable`.
- The labels of the children and the display style of the mirror of what tryScan subscribes to the
  upstream: `try_scan_inner_mirror`.
- The playground description of what tryScan subscribes to the upstream:
  `try_scan_inner_playground`.
- Whether a subscriber of tryScan receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `try_scan_late_subscription`.
- What tryScan does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `try_scan_second_subscription`.
- What the publisher tryScan returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `try_scan_stored` and a holdout probe.
- What two sinks on one publisher made by tryScan over a PassthroughSubject receive, and how often
  the closure runs for each element: `try_scan_subject_two_sinks` and a holdout probe.
- What a subscriber of tryScan over a sequence publisher receives for a demand of two and then an
  unlimited one: `try_scan_sequence_demand`.
- Whether tryScan lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_scan_releases_on_finish`.
- Whether tryScan lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `try_scan_releases_on_cancel`.
- Whether each subscriber of tryScan starts from the initial result, or the second continues where
  the first stopped: `try_scan_subject_two_sinks`, whose closure log shows which accumulator each
  sink's first element met. `try_scan_state_per_subscriber` asks the same with a second subscriber
  that arrives later, but the oracle quarantined it (its three runs did not agree), so it settles
  nothing.
- Whether tryScan keeps the result from before a throw: what a second subscriber receives after the
  closure threw for the first: `try_scan_after_throw_new_subscriber`.

`Publisher.setFailureType(to:)`
- In which order the closure and the subscriber run, and what the upstream is asked for and handed
  back: `set_failure_type_values` and a holdout probe.
- What a subscriber of setFailureType receives when the upstream finishes without an element, and
  whether the closure runs: `set_failure_type_empty`.
- What setFailureType asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `set_failure_type_demand_in_steps` and a holdout probe.
- What setFailureType does with the demand its subscriber returns from receive(_:): whether it hands
  it back to the upstream, requests it, or drops it: `set_failure_type_returned_demand` and a
  holdout probe.
- Whether setFailureType delivers elements the upstream sends although the subscriber requested
  nothing: `set_failure_type_value_without_demand` and a holdout probe.
- Whether setFailureType passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: `set_failure_type_cancel` and a holdout probe.
- What setFailureType passes upstream for a second cancel() and for a request after cancel():
  `set_failure_type_cancel_twice`.
- What setFailureType does with an element and a second completion the upstream sends after it
  finished: `set_failure_type_after_completion`.
- Whether the subscription a subscriber of setFailureType receives is the one the upstream handed
  over, and its text: `set_failure_type_subscription_identity`.
- Whether the subscription a subscriber of setFailureType receives has a text, a mirror, and a
  playground description of its own: `set_failure_type_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  setFailureType receives: `set_failure_type_subscription_mirror`.
- The playground description of the subscription a subscriber of setFailureType receives:
  `set_failure_type_subscription_playground`.
- Whether setFailureType subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `set_failure_type_inner_identity`.
- Whether what setFailureType subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `set_failure_type_inner_describable`.
- The labels of the children and the display style of the mirror of what setFailureType subscribes
  to the upstream: `set_failure_type_inner_mirror`.
- The playground description of what setFailureType subscribes to the upstream:
  `set_failure_type_inner_playground`.
- Whether a subscriber of setFailureType receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does:
  `set_failure_type_late_subscription`.
- What setFailureType does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, or ignores it: `set_failure_type_second_subscription`.
- What the publisher setFailureType returns holds, and that neither the closure runs nor the
  upstream is subscribed to before a subscriber arrives: `set_failure_type_stored`.
- What two sinks on one publisher made by setFailureType over a PassthroughSubject receive, and how
  often the closure runs for each element: `set_failure_type_subject_two_sinks` and a holdout probe.
- What a subscriber of setFailureType over a sequence publisher receives for a demand of two and
  then an unlimited one: `set_failure_type_sequence_demand`.
- Whether setFailureType lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `set_failure_type_releases_on_finish`.
- Whether setFailureType lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `set_failure_type_releases_on_cancel`.

`Publishers.Map.map(_:)`
- What a subscriber of the publisher Publishers.Map.map(_:) returns receives, in which order the two
  closures run for an element, and how many objects subscribe to the upstream:
  `fusion_map_map_values` and a holdout probe.
- What a subscriber of the publisher Publishers.Map.map(_:) returns receives when the upstream
  fails, and whether a closure runs for the failure: `fusion_map_map_boundary`.
- What the publisher Publishers.Map.map(_:) returns holds: whether its upstream is the upstream of
  the first publisher, and what its transform does when called: `fusion_map_map_stored`.

`Publishers.Map.tryMap(_:)`
- What a subscriber of the publisher Publishers.Map.tryMap(_:) returns receives, in which order the
  two closures run for an element, and how many objects subscribe to the upstream:
  `fusion_map_try_map_values` and a holdout probe.
- What a subscriber of the publisher Publishers.Map.tryMap(_:) returns receives when a closure
  throws: whether the other closure still runs, and whether the upstream is cancelled:
  `fusion_map_try_map_boundary`.
- What the publisher Publishers.Map.tryMap(_:) returns holds: whether its upstream is the upstream
  of the first publisher, and what its transform does when called: `fusion_map_try_map_stored`.

`Publishers.TryMap.map(_:)`
- What a subscriber of the publisher Publishers.TryMap.map(_:) returns receives, in which order the
  two closures run for an element, and how many objects subscribe to the upstream:
  `fusion_try_map_map_values` and a holdout probe.
- What a subscriber of the publisher Publishers.TryMap.map(_:) returns receives when a closure
  throws: whether the other closure still runs, and whether the upstream is cancelled:
  `fusion_try_map_map_boundary`.
- What the publisher Publishers.TryMap.map(_:) returns holds: whether its upstream is the upstream
  of the first publisher, and what its transform does when called: `fusion_try_map_map_stored`.

`Publishers.TryMap.tryMap(_:)`
- What a subscriber of the publisher Publishers.TryMap.tryMap(_:) returns receives, in which order
  the two closures run for an element, and how many objects subscribe to the upstream:
  `fusion_try_map_try_map_values` and a holdout probe.
- What a subscriber of the publisher Publishers.TryMap.tryMap(_:) returns receives when a closure
  throws: whether the other closure still runs, and whether the upstream is cancelled:
  `fusion_try_map_try_map_boundary`.
- What the publisher Publishers.TryMap.tryMap(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and what its transform does when called:
  `fusion_try_map_try_map_stored`.

`Publishers.SetFailureType.setFailureType(to:)`
- What a subscriber of the publisher Publishers.SetFailureType.setFailureType(to:) returns receives,
  and how many objects subscribe to the upstream: `fusion_set_failure_type_values` and a holdout
  probe.
- What a subscriber of the publisher Publishers.SetFailureType.setFailureType(to:) returns receives
  when the upstream finishes without an element: `fusion_set_failure_type_boundary`.
- What the publisher Publishers.SetFailureType.setFailureType(to:) returns holds: whether its
  upstream is the upstream of the first publisher: `fusion_set_failure_type_stored`.

`Publishers.Map.init(upstream:transform:)`
- What a subscriber of a publisher made with Publishers.Map.init(upstream:transform:) receives:
  `Map_init_values` and a holdout probe.
- What Publishers.Map.init(upstream:transform:) does at the call: whether it subscribes to the
  upstream or runs a closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Map_init_boundary`.
- Whether a publisher made with Publishers.Map.init(upstream:transform:) behaves as the one the
  operator returns: the events of both for the same elements: `Map_init_same_as_operator`.

`Publishers.TryMap.init(upstream:transform:)`
- What a subscriber of a publisher made with Publishers.TryMap.init(upstream:transform:) receives:
  `TryMap_init_values` and a holdout probe.
- What Publishers.TryMap.init(upstream:transform:) does at the call: whether it subscribes to the
  upstream or runs a closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `TryMap_init_boundary`.
- Whether a publisher made with Publishers.TryMap.init(upstream:transform:) behaves as the one the
  operator returns: the events of both for the same elements: `TryMap_init_same_as_operator`.

`Publishers.MapError.init(upstream:transform:)`
- What a subscriber of a publisher made with Publishers.MapError.init(upstream:transform:) receives:
  `MapError_init_transform_values` and a holdout probe.
- What Publishers.MapError.init(upstream:transform:) does at the call: whether it subscribes to the
  upstream or runs a closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `MapError_init_transform_boundary`.
- Whether a publisher made with Publishers.MapError.init(upstream:transform:) behaves as the one the
  operator returns: the events of both for the same elements:
  `MapError_init_transform_same_as_operator`.

`Publishers.MapError.init(upstream:_:)`
- What a subscriber of a publisher made with Publishers.MapError.init(upstream:_:) receives:
  `MapError_init_map_values` and a holdout probe.
- What Publishers.MapError.init(upstream:_:) does at the call: whether it subscribes to the upstream
  or runs a closure before a subscriber arrives, and what a subscriber receives when the upstream
  then finishes without an element: `MapError_init_map_boundary`.
- Whether a publisher made with Publishers.MapError.init(upstream:_:) behaves as the one the
  operator returns: the events of both for the same elements: `MapError_init_map_same_as_operator`.

`Publishers.Scan.init(upstream:initialResult:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.Scan.init(upstream:initialResult:nextPartialResult:) receives: `Scan_init_values` and a
  holdout probe.
- What Publishers.Scan.init(upstream:initialResult:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs a closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Scan_init_boundary`.
- Whether a publisher made with Publishers.Scan.init(upstream:initialResult:nextPartialResult:)
  behaves as the one the operator returns: the events of both for the same elements:
  `Scan_init_same_as_operator`.

`Publishers.TryScan.init(upstream:initialResult:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.TryScan.init(upstream:initialResult:nextPartialResult:) receives: `TryScan_init_values`
  and a holdout probe.
- What Publishers.TryScan.init(upstream:initialResult:nextPartialResult:) does at the call: whether
  it subscribes to the upstream or runs a closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryScan_init_boundary`.
- Whether a publisher made with Publishers.TryScan.init(upstream:initialResult:nextPartialResult:)
  behaves as the one the operator returns: the events of both for the same elements:
  `TryScan_init_same_as_operator`.

`Publishers.SetFailureType.init(upstream:)`
- What a subscriber of a publisher made with Publishers.SetFailureType.init(upstream:) receives:
  `SetFailureType_init_values` and a holdout probe.
- What Publishers.SetFailureType.init(upstream:) does at the call: whether it subscribes to the
  upstream or runs a closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `SetFailureType_init_boundary`.
- Whether a publisher made with Publishers.SetFailureType.init(upstream:) behaves as the one the
  operator returns: the events of both for the same elements:
  `SetFailureType_init_same_as_operator`.

`Publishers.Map.transform`
- What Publishers.Map.transform of a publisher the operator returned gives when it is called: the
  result of the closure given, and whether the closure given runs: `prop_Map_transform` and a
  holdout probe.
- What Publishers.Map.transform gives when it is called twice with the same argument: whether the
  closure given runs each time: `prop_Map_transform_boundary`.
- What Publishers.Map.transform of a publisher made with the initializer gives when it is called:
  `prop_Map_transform_from_init`.

`Publishers.TryMap.transform`
- What Publishers.TryMap.transform of a publisher the operator returned gives when it is called: the
  result of the closure given, and whether the closure given runs: `prop_TryMap_transform` and a
  holdout probe.
- What Publishers.TryMap.transform does for an argument the closure given throws for: whether the
  error comes out unchanged: `prop_TryMap_transform_boundary`.
- What Publishers.TryMap.transform of a publisher made with the initializer gives when it is called:
  `prop_TryMap_transform_from_init`.

`Publishers.MapError.transform`
- What Publishers.MapError.transform of a publisher the operator returned gives when it is called:
  the result of the closure given, and whether the closure given runs: `prop_MapError_transform` and
  a holdout probe.
- What Publishers.MapError.transform gives when it is called twice with the same error: whether the
  closure given runs each time: `prop_MapError_transform_boundary`.
- What Publishers.MapError.transform of publishers made with each of the two initializers gives when
  it is called: `prop_MapError_transform_from_inits`.

`Publishers.MapKeyPath.keyPath`
- What Publishers.MapKeyPath.keyPath of a publisher the operator returned holds: whether it equals
  the key path given, and what it reads: `prop_MapKeyPath_keyPath` and a holdout probe.
- What Publishers.MapKeyPath.keyPath holds for the identity key path:
  `prop_MapKeyPath_keyPath_boundary`.
- What Publishers.MapKeyPath.keyPath holds over Just, read with the output of the upstream:
  `prop_MapKeyPath_keyPath_with_just`.

`Publishers.MapKeyPath2.keyPath0`
- What Publishers.MapKeyPath2.keyPath0 of a publisher the operator returned holds: whether it equals
  the key path given at its place, and what it reads: `prop_MapKeyPath2_keyPath0` and a holdout
  probe.
- What Publishers.MapKeyPath2.keyPath0 holds when the same key path is given at every place:
  `prop_MapKeyPath2_keyPath0_boundary`.
- What Publishers.MapKeyPath2.keyPath0 holds over Just, read with the output of the upstream:
  `prop_MapKeyPath2_keyPath0_with_just`.

`Publishers.MapKeyPath2.keyPath1`
- What Publishers.MapKeyPath2.keyPath1 of a publisher the operator returned holds: whether it equals
  the key path given at its place, and what it reads: `prop_MapKeyPath2_keyPath1` and a holdout
  probe.
- What Publishers.MapKeyPath2.keyPath1 holds when the same key path is given at every place:
  `prop_MapKeyPath2_keyPath1_boundary`.
- What Publishers.MapKeyPath2.keyPath1 holds over Just, read with the output of the upstream:
  `prop_MapKeyPath2_keyPath1_with_just`.

`Publishers.MapKeyPath3.keyPath0`
- What Publishers.MapKeyPath3.keyPath0 of a publisher the operator returned holds: whether it equals
  the key path given at its place, and what it reads: `prop_MapKeyPath3_keyPath0` and a holdout
  probe.
- What Publishers.MapKeyPath3.keyPath0 holds when the same key path is given at every place:
  `prop_MapKeyPath3_keyPath0_boundary`.
- What Publishers.MapKeyPath3.keyPath0 holds over Just, read with the output of the upstream:
  `prop_MapKeyPath3_keyPath0_with_just`.

`Publishers.MapKeyPath3.keyPath1`
- What Publishers.MapKeyPath3.keyPath1 of a publisher the operator returned holds: whether it equals
  the key path given at its place, and what it reads: `prop_MapKeyPath3_keyPath1` and a holdout
  probe.
- What Publishers.MapKeyPath3.keyPath1 holds when the same key path is given at every place:
  `prop_MapKeyPath3_keyPath1_boundary`.
- What Publishers.MapKeyPath3.keyPath1 holds over Just, read with the output of the upstream:
  `prop_MapKeyPath3_keyPath1_with_just`.

`Publishers.MapKeyPath3.keyPath2`
- What Publishers.MapKeyPath3.keyPath2 of a publisher the operator returned holds: whether it equals
  the key path given at its place, and what it reads: `prop_MapKeyPath3_keyPath2` and a holdout
  probe.
- What Publishers.MapKeyPath3.keyPath2 holds when the same key path is given at every place:
  `prop_MapKeyPath3_keyPath2_boundary`.
- What Publishers.MapKeyPath3.keyPath2 holds over Just, read with the output of the upstream:
  `prop_MapKeyPath3_keyPath2_with_just`.

`Publishers.Scan.initialResult`
- What Publishers.Scan.initialResult of a publisher the operator returned holds: the initial result
  given: `prop_Scan_initialResult` and a holdout probe.
- What Publishers.Scan.initialResult holds for an empty string as the initial result:
  `prop_Scan_initialResult_boundary`.
- What Publishers.Scan.initialResult of a publisher made with the initializer holds after a
  subscriber received an element: whether it still is the initial result given:
  `prop_Scan_initialResult_after_element`.

`Publishers.Scan.nextPartialResult`
- What Publishers.Scan.nextPartialResult of a publisher the operator returned gives when it is
  called: the result of the closure given with the arguments in the order given:
  `prop_Scan_nextPartialResult` and a holdout probe.
- What Publishers.Scan.nextPartialResult gives for an empty string and zero:
  `prop_Scan_nextPartialResult_boundary`.
- What Publishers.Scan.nextPartialResult of a publisher made with the initializer gives when it is
  called, and whether the call changes initialResult: `prop_Scan_nextPartialResult_from_init`.

`Publishers.TryScan.initialResult`
- What Publishers.TryScan.initialResult of a publisher the operator returned holds: the initial
  result given: `prop_TryScan_initialResult` and a holdout probe.
- What Publishers.TryScan.initialResult holds for an empty string as the initial result:
  `prop_TryScan_initialResult_boundary`.
- What Publishers.TryScan.initialResult of a publisher made with the initializer holds after a
  subscriber received an element: whether it still is the initial result given:
  `prop_TryScan_initialResult_after_element`.

`Publishers.TryScan.nextPartialResult`
- What Publishers.TryScan.nextPartialResult of a publisher the operator returned gives when it is
  called: the result of the closure given with the arguments in the order given:
  `prop_TryScan_nextPartialResult` and a holdout probe.
- What Publishers.TryScan.nextPartialResult does for an element the closure given throws for:
  whether the error comes out unchanged: `prop_TryScan_nextPartialResult_boundary`.
- What Publishers.TryScan.nextPartialResult of a publisher made with the initializer gives when it
  is called, and whether the call changes initialResult: `prop_TryScan_nextPartialResult_from_init`.

`Publishers.SetFailureType.==(_:_:)`
- Whether a SetFailureType publisher the operator returned equals one made with the initializer over
  an equal upstream, also after two uses of the operator:
  `set_failure_type_equal_operator_and_init`.

Documented statements the probes also test, because the simulator decides where the two differ
(PROMPT.md §3): the example of [replaceNil] prints optionals (`replace_nil_output_type` and
`replace_nil_values` record what is delivered); the example of [scan] cannot show whether the
initial result is published (`scan_initial_result_not_first`, `scan_values`).

## Answers from the oracle run

Each answer names the public probe whose golden shows it. `<op>` stands for the probe prefix of
an operator: `map`, `map_key_path`, `map_key_path2`, `map_key_path3`, `map_error`, `replace_nil`,
`scan`, `set_failure_type` (the forwarding operators), and `try_map`, `try_scan` (the throwing
ones).

The forwarding operators (`map` with a closure or with key paths, `mapError`, `replaceNil`,
`scan`, `setFailureType`)
- Subscribe an object of their own to the upstream (`<op>_inner_identity`: not the downstream
  subscriber). Its text and playground description are `Map` (also for `replaceNil`),
  `ValueForKey` (one key path), `ValueForKeys` (two and three), `MapError`, `Scan`, and
  `SetFailureType` (`<op>_inner_identity`, `<op>_inner_playground`); it is
  `CustomStringConvertible`, `CustomReflectable`, and `CustomPlaygroundDisplayConvertible`, and
  not a `Subscription` (`<op>_inner_describable`). Its mirror has no display style and the
  children `keyPath`; `keyPath0`, `keyPath1`; `keyPath0`, `keyPath1`, `keyPath2`;
  `downstream`, `result` for `scan`; none for the others (`<op>_inner_mirror`).
- Hand the upstream's subscription to the downstream unchanged (`<op>_subscription_identity`:
  the probe's own `Link`, with no mirror or playground description of its own,
  `<op>_subscription_describable`, `<op>_subscription_mirror`, `<op>_subscription_playground`).
  So every request goes upstream as made (`<op>_demand_in_steps`), both cancels and a request
  after them reach the upstream (`<op>_cancel_twice`), and a second subscription is passed on
  to the subscriber, which requests from it (`<op>_second_subscription`).
- Hand the subscriber nothing before the upstream hands over a subscription, and deliver an
  element sent before that all the same (`<op>_late_subscription`).
- Run the closure for an element, then deliver its result, and hand the subscriber's returned
  demand back to the upstream unchanged (`<op>_values`, `<op>_returned_demand`); deliver
  elements sent without demand (`<op>_value_without_demand`) and over a sequence publisher only
  what was requested (`<op>_sequence_demand`).
- Pass on every completion and every element, also after a completion, a failure, or a cancel
  (`<op>_after_completion`, `<op>_upstream_failure`, `<op>_cancel`); a completion without
  elements runs no closure (`<op>_empty`).
- Keep the subscriber after a cancel and after a completion while the upstream holds what was
  subscribed (`<op>_releases_on_cancel`, `<op>_releases_on_finish`).
- Run no closure and subscribe to nothing before a subscriber arrives, and hold the upstream and
  the closure or key paths given (`<op>_stored`); run the closure once per subscriber for each
  element of a subject (`<op>_subject_two_sinks`).
- `mapError` runs its closure only for a failure, once per subscriber
  (`map_error_closure_only_on_failure`), and the closure never runs for elements
  (`map_error_subject_two_sinks`).
- The key paths are read in the order given (`map_key_paths_read_order`).
- `replaceNil` of an optional of an optional replaces only the outer `nil`
  (`replace_nil_nested_optional`), and publishes the wrapped type (`replace_nil_output_type`,
  against the page's example).
- `scan` does not publish its initial result (`scan_initial_result_not_first`), keeps one result
  per subscriber, and goes on from it after a cancel or completion (`scan_subject_two_sinks`,
  `scan_cancel`, `scan_after_completion`); `initialResult` stays what was given
  (`prop_Scan_initialResult_after_element`).

The throwing operators (`tryMap`, `tryScan`)
- Subscribe an object of their own that is also the subscription the subscriber receives
  (`<op>_inner_identity`, `<op>_subscription_identity`, `<op>_inner_describable`); its text and
  playground description are `TryMap` and `TryScan`; its mirror has no display style, no
  children for `tryMap`, and the children `downstream`, `status`, `result` for `tryScan`
  (`<op>_inner_mirror`, `<op>_subscription_mirror`, `<op>_inner_playground`,
  `<op>_subscription_playground`, `<op>_subscription_describable`).
- Pass requests upstream as made (`<op>_demand_in_steps`) and the returned demand back
  (`<op>_returned_demand`). The first cancel reaches the upstream; a second cancel and a request
  after it do not (`<op>_cancel_twice`).
- Cancel a second subscription the upstream hands over (`<op>_second_subscription`).
- When the closure throws: cancel the upstream, then fail the subscriber with the error thrown,
  and hand back no demand (`<op>_values`); a request and a cancel afterwards reach nothing
  (`<op>_throws_then_request`); over a sequence publisher the failure ends the delivery
  (`<op>_sequence_demand`).
- After a throw or a cancel, pass on no further completion, but still run the closure for an
  element sent and deliver its result (`<op>_values`, `<op>_cancel`, `<op>_upstream_failure`);
  a second throw fails the subscriber again without a second cancel
  (`fusion_try_map_try_map_boundary`). After a completion of the upstream, `tryMap` passes on no
  second completion (`try_map_after_completion`), while `tryScan` passes on a second finish
  (`try_scan_after_completion`).
- A failure of the upstream arrives unchanged (`try_map_upstream_error_identity`).
- The remaining answers are those of the forwarding operators: `<op>_late_subscription`,
  `<op>_value_without_demand`, `<op>_empty`, `<op>_releases_on_cancel`,
  `<op>_releases_on_finish`, `<op>_stored`, `<op>_subject_two_sinks`, `<op>_no_throw`.
- `tryScan` keeps the result from before a throw for the elements after it
  (`try_scan_values`), and a subscriber that arrives later starts from the initial result
  (`try_scan_after_throw_new_subscriber`).

Fused overloads, initializers, and properties
- `Map.map`, `Map.tryMap`, `TryMap.map`, and `TryMap.tryMap` return one publisher over the same
  upstream whose transform runs the first closure and then the second; one object is
  subscribed to the upstream (`fusion_*_values`, `fusion_*_stored`, `fusion_*_boundary`).
  `SetFailureType.setFailureType(to:)` returns a `SetFailureType` over the same upstream
  (`fusion_set_failure_type_*`).
- A publisher made with an initializer behaves as the one the operator returns and does nothing
  at the call (`*_init_same_as_operator`, `*_init_boundary`, `*_init_values`); both
  initializers of `MapError` store the closure as `transform` (`prop_MapError_transform_from_inits`).
- The properties hold what was given; calling `transform` or `nextPartialResult` runs the closure
  given each time and changes nothing stored (`prop_*`).
- `==` of `SetFailureType` compares the upstreams only, also between the operator, the
  initializer, and two uses of the operator (`set_failure_type_equal_operator_and_init`).

## Not probed

No golden will decide the cases below. Each names the inputs that would settle it (R62 of
`.claude/agents/nashi-implementer.md`).

- Thread safety of any member; every probe runs on one thread. The implementation takes the
  least: the subscriber of `tryMap` and `tryScan`, which is also the subscription the downstream
  receives, guards its status and last result with a lock, so a `cancel()` or a request on one
  thread may meet a delivery on another; the subscriber of `scan` guards its result the same way.
  No lock is held while the closure, the upstream, or the downstream runs, so two elements sent
  at once from two threads (which the subscriber contract does not allow) are each transformed
  but one result may overwrite the other. `map`, `mapError`, the key-path operators, and
  `setFailureType` keep no state. Settled by two threads that each send 1000 elements through one
  `map` while the subscriber counts, and by one thread that sends through `tryMap` while another
  calls `cancel()`, with the count of upstream cancels.
- A request for no values (`request(.none)`) through any of the operators.
  `docs/spec/Combine/Sink.md` records that such a request on the subscription of `Just` ended
  the oracle host's process; no probe of this area makes one. Settled by
  `subscription.request(.none)` in a subscriber of each operator over the logging publisher, if
  the process survives.
- A call back into the subscription from inside `receive(_:)` or `receive(completion:)` of the
  subscriber, and a closure of `map`, `tryMap`, `scan`, `tryScan`, or `mapError` that cancels or
  requests while it runs. Settled by a subscriber that requests one more element through its
  subscription while it receives one, and by a closure that calls `cancel()` on the
  subscription the subscriber stored, each with the log of the upstream.
- A closure of `tryMap` or `tryScan` that throws for an element sent although nothing was
  requested, and one that throws for the first element sent before the upstream handed over a
  subscription. The implementation fails the subscriber, although it never received a
  subscription, and cancels the subscription that arrives later. Settled by the logging
  publisher made not to hand over its subscription, one element the closure throws for, and the
  log.
- A closure of `tryMap` or `tryScan` that throws for an element sent after the upstream
  completed. The implementation passes on the failure in both: for `tryMap` the subscriber
  receives `.failure` after `.finished`, and for `tryScan` the completed upstream subscription
  is cancelled first. Settled by `source.send(completion: .finished)` and then an element the
  closure throws for, with the log of the upstream and of the subscriber.
- An upstream that hands over its subscription only after it finished, or never, combined with
  `cancel()` from the subscriber. `<operator>_late_subscription` covers an element sent before
  the subscription and nothing more.
- A third subscription, or a second one after `cancel()`; `<operator>_second_subscription`
  covers one second subscription while the first is live.
- The values (not the labels) of the children of the mirrors, and the type names of the objects
  the operators subscribe to the upstream, which are not public types.
- The texts `String(describing:)` gives for the nine publisher structures: no page lists them
  as `CustomStringConvertible`, so the text is the runtime's rendering of the type.
- Which overload the compiler picks where the result type is not written and the receiver
  declares an overload of its own (`Publishers.Sequence`, `Optional.Publisher`,
  `Result.Publisher`, `Just`, and the five overloads of this area). Every probe annotates the
  result with the type of the overload's page, so the goldens are about that overload.
- That an overload does not exist outside its constraints (`setFailureType(to:)` of a publisher
  that can fail, `replaceNil(with:)` of one whose output is not an optional), and that the
  key-path publishers have no public initializer: a probe must build.
- What a fused publisher (`Map.map`, `Map.tryMap`, `TryMap.map`, `TryMap.tryMap`) does with
  demand, cancellation, and late or second subscriptions beyond what its `_values` and
  `_boundary` probes log; the battery of the ten operators is not repeated for them. Settled by
  the probes `map_demand_in_steps`, `map_cancel`, and `try_map_throws_then_request` with the
  fused publisher in place of the plain one.
- Whether `==` of `SetFailureType` calls `==` of the upstream once or more. Settled by an
  upstream whose `==` counts its calls.
- What `tryMap` and `tryScan` do with a completion, a cancel, or a request before the upstream
  hands over a subscription, and with a subscription handed over after a throw, a completion,
  or a cancel; and what `tryScan` passes upstream for a request or a cancel after a completion.
  The implementation takes the least: a cancel ends it as after a subscription, a completion as
  `_after_completion` shows, a request before a subscription is dropped, and a subscription
  after the end is cancelled. Settled by
  the logging publisher made not to hand over its subscription, each of those calls, and then
  `source.subscription?(source.link)` with the log.
- Whether a second subscriber of `scan` or `tryScan` that arrives after elements were sent starts
  from the initial result: `scan_state_per_subscriber` and `try_scan_state_per_subscriber` were
  quarantined, because both subscribers' closure calls go into one log whose order depends on
  the order in which the subject delivers. No golden shows it: `scan_subject_two_sinks` has
  both subscribers from the start, and `try_scan_after_throw_new_subscriber` is for `tryScan`
  after the first subscriber's closure threw. The implementation makes a new result from the
  initial one for each subscriber, which is unobserved. Settled by the same inputs with one log
  per subscriber.
- Whether `publisher.upstream.output[keyPath: publisher.keyPath]` builds for a `MapKeyPath`
  over `Just`. Xcode refused it (the six `prop_MapKeyPath*_with_just` probes were rewritten
  with typed locals before any golden existed), while it builds against Nashi's declarations;
  the compiler's diagnostic was not kept. Settled by a compile probe with that expression and
  its recorded diagnostic.

## Probes

526 probes: 420 public and 106 holdout (20.2%).

- 63 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or calls it inside a local function that is never called, with the
  result annotated with the documented type. So no compile probe reaches an unimplemented
  body. Each records one value because a probe that records nothing stops the run. A
  conformance, the aliases of the type, and the `receive(subscriber:)` it requires share one
  compile probe; every other symbol has its own.
- 357 public behavior probes. 328 were written to settle the Unspecified items above; 326
  have a golden, and `scan_state_per_subscriber` and `try_scan_state_per_subscriber` are
  quarantined and settle nothing (the ten
  `_values` probes of the operators among them, whose headers start with "Documented" and name
  the open part after "and, unspecified"). Each of the ten operators has the same battery:
  values (normal), an upstream that finishes at once and one that fails (boundary), and the
  probes of demand, cancellation, subscriptions, identity, and lifetime, two of which use the
  operator with another API (`PassthroughSubject` and `sink`; `Publishers.Sequence`). Every
  initializer, every property, and every overload a structure declares has three: the plain
  case, a boundary (an upstream without elements, a failure, a closure that throws, an empty
  string, the identity key path, the same key path twice), and one with another API or member
  (the operator against the initializer, `Just`, `sink`, a key-path subscript of the standard
  library). `==` has an equal pair, an unequal pair, and the operator against the initializer.
- 106 holdout probes. Every one is a sibling of one public probe: the same statements with
  other inputs of the same kind (other elements, another initial result, another replacement,
  other demands, the other error case), chosen so that the same branch is taken (the element
  the closure throws for is again the second of three, a failure is a failure), the same record
  keys, and a header that names that public probe. No public probe is named by two holdout
  probes. No behavior is observed by the holdout alone: the holdout has a sibling for 105 of
  the 328 public probes written to settle an Unspecified item, as the lists above say item by
  item, and for 1 other public probes.
- Types a probe needs (the logging publisher and its subscription, the logging subscriber, a
  subscriber that does not own its subscription, two error types, a structure with three
  properties) are declared inside the probe function, because all probes are compiled into one
  module. The logging subscription and subscriber have a text of their own (`Link`, `Sub`), so
  that a probe that records the text of "the subscription the subscriber received" or of "what
  was subscribed to the upstream" records a fixed string when the operator passes the probe's
  own object through. A demand is logged as `max <n>` or `unlimited`.
- Probes that observe deallocation subscribe inside a function that returns a closure with a
  weak reference, and keep the upstream and the holder of the subscription alive with
  `withExtendedLifetime` up to the line that records.
- No probe depends on the locale, the time zone, the clock, the run loop, the file system, or
  Foundation.

The files show the pairing: each holdout header ends with the name of its public sibling.

`make conform FILTER=Combine/Mapping` compares the public probes on Linux with their goldens.

## Declarations

`Sources/Combine/PublishersMap.swift` declares `Map`, `TryMap`, their four overloads, and the
operators `map(_:)` with a closure, `tryMap(_:)`, and `replaceNil(with:)`, and the two internal
subscribers the operators of this area subscribe to their upstream (one that forwards, one for a
closure that throws); `Sources/Combine/PublishersMapError.swift` `MapError` and `mapError(_:)`;
`Sources/Combine/PublishersMapKeyPath.swift` the three key-path publishers and the three
key-path forms of `map`; `Sources/Combine/PublishersScan.swift` `Scan`, `TryScan`, `scan(_:_:)`,
`tryScan(_:_:)`, and the subscriber of `scan`; `Sources/Combine/PublishersSetFailureType.swift`
`SetFailureType`, its overload and `==`, and `setFailureType(to:)`. Every member is implemented.
