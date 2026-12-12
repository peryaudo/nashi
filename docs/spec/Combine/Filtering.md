<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Filtering

Spec memo for the filtering operators of `Publisher` (`filter`, `tryFilter`, `compactMap`,
`tryCompactMap`, `removeDuplicates()`, `removeDuplicates(by:)`, `tryRemoveDuplicates(by:)`,
`replaceEmpty(with:)`, `replaceError(with:)`), the eight publishers they return
(`Publishers.Filter`, `TryFilter`, `CompactMap`, `TryCompactMap`, `RemoveDuplicates`,
`TryRemoveDuplicates`, `ReplaceEmpty`, `ReplaceError`), and the overloads those publishers declare
for themselves (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page;
nothing is quoted. "Unspecified" marks what the pages do not say; each such item names the public
probe that asks the oracle. Probe names are relative to `conformance/probes/Combine/Filtering/`;
holdout probes are counted but never named here (PROMPT.md §7.4).

The oracle has run: every probe of the area has a golden. Two kinds of call ended the
simulator's process and so have no golden; they are under "Ended the process", each with every call of that
kind the oracle reached, its precondition, and the public probes whose goldens bound it
(R64 of `.claude/agents/nashi-probe-author.md`). The answer to each
Unspecified item above them is stated under "Answers from the oracle run", with the public probe
whose golden shows it; the implementation under `Sources/Combine/` follows those answers.

## Sources

Fetched 2026-11-26, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [filter] | https://developer.apple.com/documentation/combine/publisher/filter(_:) |
| [tryFilter] | https://developer.apple.com/documentation/combine/publisher/tryfilter(_:) |
| [compactMap] | https://developer.apple.com/documentation/combine/publisher/compactmap(_:) |
| [tryCompactMap] | https://developer.apple.com/documentation/combine/publisher/trycompactmap(_:) |
| [rd] | https://developer.apple.com/documentation/combine/publisher/removeduplicates() |
| [rdBy] | https://developer.apple.com/documentation/combine/publisher/removeduplicates(by:) |
| [tryRd] | https://developer.apple.com/documentation/combine/publisher/tryremoveduplicates(by:) |
| [replaceEmpty] | https://developer.apple.com/documentation/combine/publisher/replaceempty(with:) |
| [replaceError] | https://developer.apple.com/documentation/combine/publisher/replaceerror(with:) |
| [Filter] | https://developer.apple.com/documentation/combine/publishers/filter and its member pages `init(upstream:isincluded:)`, `filter(_:)`, `tryfilter(_:)`, `output`, `failure`, `upstream`, `isincluded` |
| [TryFilter] | https://developer.apple.com/documentation/combine/publishers/tryfilter and the member pages of the same names |
| [CompactMap] | https://developer.apple.com/documentation/combine/publishers/compactmap and its member pages `init(upstream:transform:)`, `map(_:)`, `compactmap(_:)`, `failure`, `upstream`, `transform` |
| [TryCompactMap] | https://developer.apple.com/documentation/combine/publishers/trycompactmap and its member pages `init(upstream:transform:)`, `compactmap(_:)`, `failure`, `upstream`, `transform` |
| [RD] | https://developer.apple.com/documentation/combine/publishers/removeduplicates and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [TryRD] | https://developer.apple.com/documentation/combine/publishers/tryremoveduplicates and its member pages `init(upstream:predicate:)`, `upstream`, `predicate` |
| [ReplaceEmpty] | https://developer.apple.com/documentation/combine/publishers/replaceempty and its member pages `init(upstream:output:)`, `output-swift.typealias`, `failure`, `upstream`, `output-swift.property`, `==(_:_:)`, `equatable-implementations` |
| [ReplaceError] | https://developer.apple.com/documentation/combine/publishers/replaceerror and the member pages of the same names |

Pages that do not exist (HTTP 404 on 2026-11-26): `receive(subscriber:)` under each of the eight
types; `output` under `compactmap` and `trycompactmap`, where the output is a generic parameter;
`output` and `failure` under `tryremoveduplicates`. Statements about `Publisher`, `Subscriber`,
`Subscription`, and demand rest on `docs/spec/Combine/Protocols.md`; about `sink`, `Just`, and
`Fail` on `docs/spec/Combine/Sink.md`; about `PassthroughSubject` on
`docs/spec/Combine/Subjects.md`; about `Publishers.Sequence` and its own overloads of these
operators on `docs/spec/Combine/Sequence.md`.

## Scope

- In: the 80 entries `api-docs/Combine.json` lists under the area `Combine/Filtering`: the 9
  operators of `Publisher`, the 8 structures, their 10 conformances (`Publisher` for each,
  `Equatable` for `ReplaceEmpty` and `ReplaceError`), 10 type aliases with a page, 8 initializers,
  16 properties, 7 overloads the structures declare for themselves (`filter(_:)` and `tryFilter(_:)`
  of `Filter` and of `TryFilter`, `compactMap(_:)` and `map(_:)` of `CompactMap`, `compactMap(_:)`
  of `TryCompactMap`), the operator `==` of `ReplaceEmpty` and of `ReplaceError`, and the 8
  `receive(subscriber:)` that `Publisher` requires, which have no page under the type (recorded with
  `requirementOf` and the protocol's page).
- Everything is available from iOS 13. Nothing is deprecated.
- `Publisher.removeDuplicates()` exists only where the output is `Equatable`; the entry carries that
  in `where`.
- Out: the overloads of these operators that `Publishers.Sequence`, `Optional.Publisher`, and
  `Result.Publisher` declare (`Combine/Sequence`), and those of `Just`. Out as well:
  `Publishers.Output`, the page the lists of [CompactMap], [TryCompactMap], and [TryRD] link under
  "Output" although it is another publisher (`Combine/SequenceOperators`), and `catch`, which
  [replaceError] names as the operator for continuing with another publisher
  (`Combine/ErrorHandling`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `Publishers.TryRemoveDuplicates` has no page for `Output` or `Failure` (404), yet its initializer
  and its property are declared in terms of `Publishers.TryRemoveDuplicates<Upstream>.Output`, and
  [tryRd] says the publisher ends with the error thrown. The declaration therefore has `Output =
  Upstream.Output` and `Failure = any Error`, as `TryFilter` documents for itself; `api-docs` has no
  entry for the two aliases, and `compile_conformances_TryRemoveDuplicates` checks both types on the
  Mac.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for that
  type's output and failure; the `where` clause in `api-docs` is written from those, since no page
  states it.
- [TryFilter] and [TryCompactMap] give the alias as `typealias Failure = Error`; `api-docs` keeps
  that text and the declaration writes the same type as `any Error`.
- `Publishers.TryCompactMap.compactMap(_:)` is declared with a closure that can throw, as its page
  declares it, although the method of the same name on `CompactMap` takes one that cannot.
  `compile_TryCompactMap_compact_map` passes a throwing closure, so the Mac build settles whether
  the page is right (R28 of `.claude/agents/nashi-probe-author.md`).
- `ReplaceEmpty` and `ReplaceError` are `Equatable` where the upstream and the upstream's output
  both are: the page of `==` states the two conditions; the type pages list the conformance without
  them.
- The parameter descriptions of `init(upstream:output:)` on [ReplaceEmpty] and [ReplaceError] are
  exchanged (the upstream is described as the element and the element as the publisher). The
  declaration, whose types allow one reading only, is followed.

## Documented behavior

`filter(_:)` [filter], `Publishers.Filter` [Filter]
- Tests each element of the upstream with the closure and publishes again those for which it returns
  true, as `filter` of the standard library does for a sequence. In the page's example a sequence
  publisher of the integers 1 to 5 filtered for even numbers delivers 2 and 4.
- The closure is escaping. The result is `Publishers.Filter<Self>`; output and failure are the
  upstream's. `init(upstream:isIncluded:)` takes the upstream and the closure, and `upstream` and
  `isIncluded` hold them.
- `Filter` declares `filter(_:)`, which returns a `Filter` over the same upstream, and
  `tryFilter(_:)`, which returns a `TryFilter` over the same upstream. Their pages have no text.

`tryFilter(_:)` [tryFilter], `Publishers.TryFilter` [TryFilter]
- As `filter`, with a closure that can throw; when it throws, the publisher fails with that error.
  In the example a sequence publisher of 1, 2, 3, 4, 0, 5 keeps the even numbers and throws for
  zero: 2 and 4 are delivered and then a failure. (The comment of the example names another error
  type than the one the code throws.)
- The output is the upstream's and the failure type is `Error`. Initializer and properties as for
  `Filter`. `TryFilter` declares `filter(_:)` and `tryFilter(_:)`, both returning a `TryFilter` over
  the same upstream; their pages have no text.

`compactMap(_:)` [compactMap], `Publishers.CompactMap` [CompactMap]
- Calls the closure with each element and publishes the result when it is not nil; a nil result is
  dropped. In the example the range 0 through 5 looked up in a dictionary that lacks 0 and 4
  delivers the four strings found, in order.
- The output is the type the closure's optional wraps; the failure is the upstream's.
  `init(upstream:transform:)`, `upstream`, and `transform` take and hold the upstream and the
  closure.
- `CompactMap` declares `compactMap(_:)` and `map(_:)`, both returning a `CompactMap` over the same
  upstream with the new output type. Their pages have no text.

`tryCompactMap(_:)` [tryCompactMap], `Publishers.TryCompactMap` [TryCompactMap]
- As `compactMap`, with a closure that can throw; when it throws, the publisher cancels the upstream
  and fails with the error thrown. In the example the integers 6 down to 0 are looked up in a
  dictionary of 1 to 5 by a function that throws for zero: the page's comment shows a placeholder
  text for 6, the five numerals, and a failure. (The code of the example returns nil for 6, which by
  the rule above is dropped; the placeholder appears in the text and the comment only.)
- The failure type is `Error`. Initializer and properties as for `CompactMap`; the page of
  `transform` adds that the publisher fails when the closure throws. `TryCompactMap` declares
  `compactMap(_:)`, declared with a closure that can throw and returning a `TryCompactMap` over the
  same upstream; its page has no text.

`removeDuplicates()` [rd], `removeDuplicates(by:)` [rdBy], `Publishers.RemoveDuplicates` [RD]
- Publishes an element only when it does not match the one before it. The page of
  `removeDuplicates()` speaks of a memory of two elements, the current one and the one published
  before it: in its example 0, 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 0 delivers 0, 1, 2, 3, 4, 0, the last 0
  because its predecessor is 4.
- `removeDuplicates()` exists where the output is `Equatable`. `removeDuplicates(by:)` takes an
  escaping closure of two elements that returns true when the second is a duplicate of the first,
  for types that are not `Equatable` or are to be compared otherwise; in its example four points
  compared by one coordinate, the first two alike in it, deliver the first, the third, and the
  fourth, and the closure names its parameters as the previous and the current element.
- Both return `Publishers.RemoveDuplicates<Self>`; output and failure are the upstream's.
  `init(upstream:predicate:)`, `upstream`, and `predicate` take and hold the upstream and the
  closure.

`tryRemoveDuplicates(by:)` [tryRd], `Publishers.TryRemoveDuplicates` [TryRD]
- As `removeDuplicates(by:)`, with a closure that can throw; when it throws, the publisher ends with
  that error. In the example runs of 0 to 4 are compared for equality by a closure that throws when
  both elements are 4: 0, 1, 2, 3, 4 are delivered and then a failure.
- `init(upstream:predicate:)`, `upstream`, and `predicate` as for `RemoveDuplicates`. Neither
  `Output` nor `Failure` has a page; see the decisions above.

`replaceEmpty(with:)` [replaceEmpty], `Publishers.ReplaceEmpty` [ReplaceEmpty]
- When the upstream finishes without having sent an element, publishes the element given and
  finishes normally; an upstream that sends elements has all of them published and then the normal
  end, without the replacement. The two examples are an empty and a three-element array publisher.
- Output and failure are the upstream's. `init(upstream:output:)`, `upstream`, and `output` take and
  hold the upstream and the element.
- `==` is true exactly when the two upstream publishers are equal and the two elements are equal; it
  exists where the upstream and its output are `Equatable`.

`replaceError(with:)` [replaceError], `Publishers.ReplaceError` [ReplaceError]
- When the upstream fails, publishes the element given and then finishes normally. In the example a
  `Fail` publisher with `replaceError` delivers the replacement and a normal end to a sink. Meant
  for ending a stream with one substitute element; `catch` is the operator for continuing with
  another publisher.
- The output is the upstream's and the failure type is `Never`. Initializer, properties, and `==` as
  for `ReplaceEmpty`.

Probes of documented statements (their headers start with "Documented"): `filter_values`,
`try_filter_values`, `try_filter_no_throw`, `compact_map_values`, `try_compact_map_values`,
`try_compact_map_no_throw`, `remove_duplicates_values`,
`remove_duplicates_compares_with_last_published`, `remove_duplicates_returning_element`,
`remove_duplicates_by_values`, `remove_duplicates_by_compares_with_last_published`,
`remove_duplicates_by_returning_element`, `try_remove_duplicates_values`,
`try_remove_duplicates_no_throw`, `try_remove_duplicates_returning_element`, `replace_empty_values`,
`replace_empty_empty`, `replace_empty_empty_sequence`, `replace_empty_equal_same`,
`replace_empty_equal_different_output`, `replace_empty_equal_different_upstream`,
`replace_error_upstream_failure`, `replace_error_failure_without_elements`,
`replace_error_fail_publisher`, `replace_error_equal_same`, `replace_error_equal_different_output`,
`replace_error_equal_different_upstream`, `prop_Filter_upstream`, `prop_Filter_upstream_boundary`,
`prop_Filter_upstream_subscribed_directly`, `prop_TryFilter_upstream`,
`prop_TryFilter_upstream_boundary`, `prop_TryFilter_upstream_subscribed_directly`,
`prop_CompactMap_upstream`, `prop_CompactMap_upstream_boundary`,
`prop_CompactMap_upstream_subscribed_directly`, `prop_TryCompactMap_upstream`,
`prop_TryCompactMap_upstream_boundary`, `prop_TryCompactMap_upstream_subscribed_directly`,
`prop_RemoveDuplicates_upstream`, `prop_RemoveDuplicates_upstream_boundary`,
`prop_RemoveDuplicates_upstream_subscribed_directly`, `prop_TryRemoveDuplicates_upstream`,
`prop_TryRemoveDuplicates_upstream_boundary`,
`prop_TryRemoveDuplicates_upstream_subscribed_directly`, `prop_ReplaceEmpty_upstream`,
`prop_ReplaceEmpty_upstream_boundary`, `prop_ReplaceEmpty_upstream_subscribed_directly`,
`prop_ReplaceEmpty_output`, `prop_ReplaceEmpty_output_from_init`, `prop_ReplaceError_upstream`,
`prop_ReplaceError_upstream_boundary`, `prop_ReplaceError_upstream_subscribed_directly`,
`prop_ReplaceError_output`, `prop_ReplaceError_output_from_init`. Those whose header goes on with
"and, unspecified" also record what the pages leave open and are listed again below.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs when it is
subscribed to, what its subscription is asked for, and what demand each element it sends hands back,
and from a subscriber written in the probe, which logs every call. The inputs are chosen so that the
open answers differ in the log: a request that is passed on, replaced, or dropped shows as a line of
the upstream's subscription or its absence; the demand handed back for an element shows as the line
after it, which differs for an element passed on and for one dropped; an order of closure and
delivery shows as the order of two lines; the operands of a comparison show in the line the
comparison logs. `removeDuplicates()` is driven with an element type of the probe whose `==` logs
its operands. Each item names the public probe whose golden settles it; "and a holdout probe" marks
the items whose probe has a sibling in the holdout.

The pages say which elements come out, that the `try` forms fail with the error thrown, and when the
two replacing operators publish their element. Everything about demand (above all what the upstream
is asked for in place of an element that was dropped), cancellation, what is subscribed to the
upstream, the subscriptions, what happens after a completion, and what keeps a subscriber alive is
open, and so is the whole behavior of the overloads whose pages have no text.

`Publisher.filter(_:)`
- In which order the closure and the subscriber of filter run, whether the closure runs for the
  first element, and what the upstream is asked for and handed back for an element that is passed on
  and for one that is dropped: `filter_values` and a holdout probe.
- What a subscriber of filter receives when the upstream finishes without an element, and whether
  the closure runs: `filter_empty`.
- What a subscriber of filter receives when the upstream fails after one element, and what filter
  does with an element sent after the failure: `filter_upstream_failure` and a holdout probe.
- What filter asks the upstream for when its subscriber requests a number, then another number, then
  an unlimited number: `filter_demand_in_steps` and a holdout probe.
- What filter does with the demand its subscriber returns from receive(_:) for an element it passed
  on: whether it hands it back to the upstream, requests it, or drops it: `filter_returned_demand`
  and a holdout probe.
- What filter asks the upstream for in place of an element it drops, while its subscriber returns a
  demand of its own for the elements passed on: a demand of one handed back, a request to the
  subscription, the demand the subscriber returned last, or nothing: `filter_dropped_demand` and a
  holdout probe.
- What a subscriber of filter that requested one element receives when every element is dropped and
  the upstream then finishes, and what the upstream is handed back each time: `filter_all_dropped`.
- Whether filter runs the closure for an element that arrives although the subscriber requested
  nothing, and what it hands back to the upstream when it drops that element:
  `filter_dropped_without_demand`.
- Whether filter delivers elements the upstream sends although the subscriber requested nothing:
  `filter_value_without_demand`.
- Whether filter passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `filter_cancel` and a holdout probe.
- What filter passes upstream for a second cancel() and for a request after cancel():
  `filter_cancel_twice`.
- What filter does with an element and a second completion the upstream sends after it finished:
  `filter_after_completion`.
- Whether the subscription a subscriber of filter receives is the one the upstream handed over, and
  its text: `filter_subscription_identity`.
- Whether the subscription a subscriber of filter receives has a text, a mirror, and a playground
  description of its own: `filter_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  filter receives: `filter_subscription_mirror`.
- The playground description of the subscription a subscriber of filter receives:
  `filter_subscription_playground`.
- Whether filter subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `filter_inner_identity`.
- Whether what filter subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `filter_inner_describable`.
- The labels of the children and the display style of the mirror of what filter subscribes to the
  upstream: `filter_inner_mirror`.
- The playground description of what filter subscribes to the upstream: `filter_inner_playground`.
- Whether a subscriber of filter receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `filter_late_subscription`.
- What filter does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `filter_second_subscription`.
- What the publisher filter returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `filter_stored`.
- What two sinks on one publisher made by filter over a PassthroughSubject receive, and how often
  the closure runs for each element: `filter_subject_two_sinks` and a holdout probe.
- What a subscriber of filter over a sequence publisher receives for a demand of two and then an
  unlimited one, and for how many elements the closure has run after the demand of two:
  `filter_sequence_demand`.
- Whether filter lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `filter_releases_on_finish`.
- Whether filter lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `filter_releases_on_cancel`.

`Publisher.tryFilter(_:)`
- Whether tryFilter cancels the upstream when its closure throws, and what it does with the elements
  and the completion the upstream sends afterwards: `try_filter_values` and a holdout probe.
- In which order the closure and the subscriber of tryFilter run, whether the closure runs for the
  first element, and what the upstream is asked for and handed back for an element that is passed on
  and for one that is dropped: `try_filter_no_throw`.
- Whether tryFilter passes a request and a cancel() upstream after its closure threw:
  `try_filter_throws_then_request` and a holdout probe.
- Whether tryFilter passes a failure of the upstream on unchanged, as an error of the same type and
  value: `try_filter_upstream_error_identity` and a holdout probe.
- What a subscriber of tryFilter receives when the upstream finishes without an element, and whether
  the closure runs: `try_filter_empty`.
- What a subscriber of tryFilter receives when the upstream fails after one element, and what
  tryFilter does with an element sent after the failure: `try_filter_upstream_failure` and a holdout
  probe.
- What tryFilter asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: `try_filter_demand_in_steps` and a holdout probe.
- What tryFilter does with the demand its subscriber returns from receive(_:) for an element it
  passed on: whether it hands it back to the upstream, requests it, or drops it:
  `try_filter_returned_demand` and a holdout probe.
- What tryFilter asks the upstream for in place of an element it drops, while its subscriber returns
  a demand of its own for the elements passed on: a demand of one handed back, a request to the
  subscription, the demand the subscriber returned last, or nothing: `try_filter_dropped_demand` and
  a holdout probe.
- What a subscriber of tryFilter that requested one element receives when every element is dropped
  and the upstream then finishes, and what the upstream is handed back each time:
  `try_filter_all_dropped`.
- Whether tryFilter runs the closure for an element that arrives although the subscriber requested
  nothing, and what it hands back to the upstream when it drops that element:
  `try_filter_dropped_without_demand`.
- Whether tryFilter delivers elements the upstream sends although the subscriber requested nothing:
  `try_filter_value_without_demand`.
- Whether tryFilter passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `try_filter_cancel` and a holdout probe.
- What tryFilter passes upstream for a second cancel() and for a request after cancel():
  `try_filter_cancel_twice`.
- What tryFilter does with an element and a second completion the upstream sends after it finished:
  `try_filter_after_completion`.
- Whether the subscription a subscriber of tryFilter receives is the one the upstream handed over,
  and its text: `try_filter_subscription_identity`.
- Whether the subscription a subscriber of tryFilter receives has a text, a mirror, and a playground
  description of its own: `try_filter_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryFilter receives: `try_filter_subscription_mirror`.
- The playground description of the subscription a subscriber of tryFilter receives:
  `try_filter_subscription_playground`.
- Whether tryFilter subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `try_filter_inner_identity`.
- Whether what tryFilter subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_filter_inner_describable`.
- The labels of the children and the display style of the mirror of what tryFilter subscribes to the
  upstream: `try_filter_inner_mirror`.
- The playground description of what tryFilter subscribes to the upstream:
  `try_filter_inner_playground`.
- Whether a subscriber of tryFilter receives a subscription before the upstream hands one over, and
  what it requests and delivers once the upstream does: `try_filter_late_subscription`. An element
  or a completion sent before the subscription is under "Ended the process".
- What tryFilter does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `try_filter_second_subscription`.
- What the publisher tryFilter returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `try_filter_stored`.
- What two sinks on one publisher made by tryFilter over a PassthroughSubject receive, and how often
  the closure runs for each element: `try_filter_subject_two_sinks` and a holdout probe.
- What a subscriber of tryFilter over a sequence publisher receives for a demand of two and then an
  unlimited one, and for how many elements the closure has run after the demand of two:
  `try_filter_sequence_demand`.
- Whether tryFilter lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_filter_releases_on_finish`.
- Whether tryFilter lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_filter_releases_on_cancel`.

`Publisher.compactMap(_:)`
- In which order the closure and the subscriber of compactMap run, whether the closure runs for the
  first element, and what the upstream is asked for and handed back for an element that is passed on
  and for one that is dropped: `compact_map_values` and a holdout probe.
- What a subscriber of compactMap receives when the upstream finishes without an element, and
  whether the closure runs: `compact_map_empty`.
- What a subscriber of compactMap receives when the upstream fails after one element, and what
  compactMap does with an element sent after the failure: `compact_map_upstream_failure` and a
  holdout probe.
- What compactMap asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: `compact_map_demand_in_steps` and a holdout probe.
- What compactMap does with the demand its subscriber returns from receive(_:) for an element it
  passed on: whether it hands it back to the upstream, requests it, or drops it:
  `compact_map_returned_demand` and a holdout probe.
- What compactMap asks the upstream for in place of an element it drops, while its subscriber
  returns a demand of its own for the elements passed on: a demand of one handed back, a request to
  the subscription, the demand the subscriber returned last, or nothing:
  `compact_map_dropped_demand` and a holdout probe.
- What a subscriber of compactMap that requested one element receives when every element is dropped
  and the upstream then finishes, and what the upstream is handed back each time:
  `compact_map_all_dropped`.
- Whether compactMap runs the closure for an element that arrives although the subscriber requested
  nothing, and what it hands back to the upstream when it drops that element:
  `compact_map_dropped_without_demand`.
- Whether compactMap delivers elements the upstream sends although the subscriber requested nothing:
  `compact_map_value_without_demand`.
- Whether compactMap passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: `compact_map_cancel` and a holdout probe.
- What compactMap passes upstream for a second cancel() and for a request after cancel():
  `compact_map_cancel_twice`.
- What compactMap does with an element and a second completion the upstream sends after it finished:
  `compact_map_after_completion`.
- Whether the subscription a subscriber of compactMap receives is the one the upstream handed over,
  and its text: `compact_map_subscription_identity`.
- Whether the subscription a subscriber of compactMap receives has a text, a mirror, and a
  playground description of its own: `compact_map_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  compactMap receives: `compact_map_subscription_mirror`.
- The playground description of the subscription a subscriber of compactMap receives:
  `compact_map_subscription_playground`.
- Whether compactMap subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `compact_map_inner_identity`.
- Whether what compactMap subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `compact_map_inner_describable`.
- The labels of the children and the display style of the mirror of what compactMap subscribes to
  the upstream: `compact_map_inner_mirror`.
- The playground description of what compactMap subscribes to the upstream:
  `compact_map_inner_playground`.
- Whether a subscriber of compactMap receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: `compact_map_late_subscription`.
- What compactMap does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, or ignores it: `compact_map_second_subscription`.
- What the publisher compactMap returns holds, and that neither the closure runs nor the upstream is
  subscribed to before a subscriber arrives: `compact_map_stored`.
- What two sinks on one publisher made by compactMap over a PassthroughSubject receive, and how
  often the closure runs for each element: `compact_map_subject_two_sinks` and a holdout probe.
- What a subscriber of compactMap over a sequence publisher receives for a demand of two and then an
  unlimited one, and for how many elements the closure has run after the demand of two:
  `compact_map_sequence_demand`.
- Whether compactMap lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `compact_map_releases_on_finish`.
- Whether compactMap lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `compact_map_releases_on_cancel`.
- What a subscriber of compactMap whose output is itself an optional receives when the closure
  returns a value, no value, and a value that holds nil: whether the last is delivered as an
  element: `compact_map_optional_of_optional` and a holdout probe.

`Publisher.tryCompactMap(_:)`
- What tryCompactMap does with the elements and the completion the upstream sends after its closure
  threw: `try_compact_map_values` and a holdout probe.
- In which order the closure and the subscriber of tryCompactMap run, whether the closure runs for
  the first element, and what the upstream is asked for and handed back for an element that is
  passed on and for one that is dropped: `try_compact_map_no_throw`.
- Whether tryCompactMap passes a request and a cancel() upstream after its closure threw:
  `try_compact_map_throws_then_request` and a holdout probe.
- Whether tryCompactMap passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_compact_map_upstream_error_identity` and a holdout probe.
- What a subscriber of tryCompactMap receives when the upstream finishes without an element, and
  whether the closure runs: `try_compact_map_empty`.
- What a subscriber of tryCompactMap receives when the upstream fails after one element, and what
  tryCompactMap does with an element sent after the failure: `try_compact_map_upstream_failure` and
  a holdout probe.
- What tryCompactMap asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `try_compact_map_demand_in_steps` and a holdout probe.
- What tryCompactMap does with the demand its subscriber returns from receive(_:) for an element it
  passed on: whether it hands it back to the upstream, requests it, or drops it:
  `try_compact_map_returned_demand` and a holdout probe.
- What tryCompactMap asks the upstream for in place of an element it drops, while its subscriber
  returns a demand of its own for the elements passed on: a demand of one handed back, a request to
  the subscription, the demand the subscriber returned last, or nothing:
  `try_compact_map_dropped_demand` and a holdout probe.
- What a subscriber of tryCompactMap that requested one element receives when every element is
  dropped and the upstream then finishes, and what the upstream is handed back each time:
  `try_compact_map_all_dropped`.
- Whether tryCompactMap runs the closure for an element that arrives although the subscriber
  requested nothing, and what it hands back to the upstream when it drops that element:
  `try_compact_map_dropped_without_demand`.
- Whether tryCompactMap delivers elements the upstream sends although the subscriber requested
  nothing: `try_compact_map_value_without_demand`.
- Whether tryCompactMap passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: `try_compact_map_cancel` and a holdout probe.
- What tryCompactMap passes upstream for a second cancel() and for a request after cancel():
  `try_compact_map_cancel_twice`.
- What tryCompactMap does with an element and a second completion the upstream sends after it
  finished: `try_compact_map_after_completion`.
- Whether the subscription a subscriber of tryCompactMap receives is the one the upstream handed
  over, and its text: `try_compact_map_subscription_identity`.
- Whether the subscription a subscriber of tryCompactMap receives has a text, a mirror, and a
  playground description of its own: `try_compact_map_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryCompactMap receives: `try_compact_map_subscription_mirror`.
- The playground description of the subscription a subscriber of tryCompactMap receives:
  `try_compact_map_subscription_playground`.
- Whether tryCompactMap subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_compact_map_inner_identity`.
- Whether what tryCompactMap subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_compact_map_inner_describable`.
- The labels of the children and the display style of the mirror of what tryCompactMap subscribes to
  the upstream: `try_compact_map_inner_mirror`.
- The playground description of what tryCompactMap subscribes to the upstream:
  `try_compact_map_inner_playground`.
- Whether a subscriber of tryCompactMap receives a subscription before the upstream hands one over,
  and what it requests and delivers once the upstream does: `try_compact_map_late_subscription`. An
  element or a completion sent before the subscription is under "Ended the process".
- What tryCompactMap does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, or ignores it: `try_compact_map_second_subscription`.
- What the publisher tryCompactMap returns holds, and that neither the closure runs nor the upstream
  is subscribed to before a subscriber arrives: `try_compact_map_stored`.
- What two sinks on one publisher made by tryCompactMap over a PassthroughSubject receive, and how
  often the closure runs for each element: `try_compact_map_subject_two_sinks` and a holdout probe.
- What a subscriber of tryCompactMap over a sequence publisher receives for a demand of two and then
  an unlimited one, and for how many elements the closure has run after the demand of two:
  `try_compact_map_sequence_demand`.
- Whether tryCompactMap lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_compact_map_releases_on_finish`.
- Whether tryCompactMap lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_compact_map_releases_on_cancel`.
- What a subscriber of tryCompactMap whose output is itself an optional receives when the closure
  returns a value, no value, and a value that holds nil: whether the last is delivered as an
  element: `try_compact_map_optional_of_optional` and a holdout probe.

`Publisher.removeDuplicates()`
- In which order the comparison and the subscriber of removeDuplicates() run, whether the comparison
  runs for the first element, and what the upstream is asked for and handed back for an element that
  is passed on and for one that is dropped: `remove_duplicates_values` and a holdout probe.
- What a subscriber of removeDuplicates() receives when the upstream finishes without an element,
  and whether the comparison runs: `remove_duplicates_empty`.
- What a subscriber of removeDuplicates() receives when the upstream fails after one element, and
  what removeDuplicates() does with an element sent after the failure:
  `remove_duplicates_upstream_failure` and a holdout probe.
- What removeDuplicates() asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `remove_duplicates_demand_in_steps` and a holdout probe.
- What removeDuplicates() does with the demand its subscriber returns from receive(_:) for an
  element it passed on: whether it hands it back to the upstream, requests it, or drops it:
  `remove_duplicates_returned_demand` and a holdout probe.
- What removeDuplicates() asks the upstream for in place of an element it drops, while its
  subscriber returns a demand of its own for the elements passed on: a demand of one handed back, a
  request to the subscription, the demand the subscriber returned last, or nothing:
  `remove_duplicates_dropped_demand` and a holdout probe.
- What a subscriber of removeDuplicates() that requested one element receives when every element
  after the first is dropped and the upstream then finishes, and what the upstream is handed back
  each time: `remove_duplicates_all_dropped`.
- Whether removeDuplicates() runs the comparison for an element that arrives although the subscriber
  requested nothing, and what it hands back to the upstream when it drops that element:
  `remove_duplicates_dropped_without_demand`.
- Whether removeDuplicates() delivers elements the upstream sends although the subscriber requested
  nothing: `remove_duplicates_value_without_demand`.
- Whether removeDuplicates() passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `remove_duplicates_cancel` and a holdout probe.
- What removeDuplicates() passes upstream for a second cancel() and for a request after cancel():
  `remove_duplicates_cancel_twice`.
- What removeDuplicates() does with an element and a second completion the upstream sends after it
  finished: `remove_duplicates_after_completion`.
- Whether the subscription a subscriber of removeDuplicates() receives is the one the upstream
  handed over, and its text: `remove_duplicates_subscription_identity`.
- Whether the subscription a subscriber of removeDuplicates() receives has a text, a mirror, and a
  playground description of its own: `remove_duplicates_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  removeDuplicates() receives: `remove_duplicates_subscription_mirror`.
- The playground description of the subscription a subscriber of removeDuplicates() receives:
  `remove_duplicates_subscription_playground`.
- Whether removeDuplicates() subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `remove_duplicates_inner_identity`.
- Whether what removeDuplicates() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `remove_duplicates_inner_describable`.
- The labels of the children and the display style of the mirror of what removeDuplicates()
  subscribes to the upstream: `remove_duplicates_inner_mirror`.
- The playground description of what removeDuplicates() subscribes to the upstream:
  `remove_duplicates_inner_playground`.
- Whether a subscriber of removeDuplicates() receives a subscription before the upstream hands one
  over, and what it requests and delivers once the upstream does:
  `remove_duplicates_late_subscription`. An element or a completion sent before the subscription
  is under "Ended the process".
- What removeDuplicates() does with a second subscription the upstream hands over: whether it passes
  it on, cancels it, or ignores it: `remove_duplicates_second_subscription`.
- What the publisher removeDuplicates() returns holds, and that neither the comparison runs nor the
  upstream is subscribed to before a subscriber arrives: `remove_duplicates_stored`.
- What two sinks on one publisher made by removeDuplicates() over a PassthroughSubject receive, and
  how often the comparison runs for each element: `remove_duplicates_subject_two_sinks` and a
  holdout probe.
- What a subscriber of removeDuplicates() over a sequence publisher receives for a demand of two and
  then an unlimited one, and for how many elements the comparison has run after the demand of two:
  `remove_duplicates_sequence_demand`.
- Whether removeDuplicates() lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `remove_duplicates_releases_on_finish`.
- Whether removeDuplicates() lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `remove_duplicates_releases_on_cancel`.
- Whether each subscriber of one publisher made by removeDuplicates() has a previous element of its
  own: a second subscriber that arrives after an element receives or does not receive the same
  element sent again: `remove_duplicates_memory_per_subscriber` and a holdout probe.
- Which of the two elements removeDuplicates() hands to == as the left operand:
  `remove_duplicates_returning_element`.

`Publisher.removeDuplicates(by:)`
- In which order the closure and the subscriber of removeDuplicates(by:) run, whether the closure
  runs for the first element, and what the upstream is asked for and handed back for an element that
  is passed on and for one that is dropped: `remove_duplicates_by_values` and a holdout probe.
- What a subscriber of removeDuplicates(by:) receives when the upstream finishes without an element,
  and whether the closure runs: `remove_duplicates_by_empty`.
- What a subscriber of removeDuplicates(by:) receives when the upstream fails after one element, and
  what removeDuplicates(by:) does with an element sent after the failure:
  `remove_duplicates_by_upstream_failure` and a holdout probe.
- What removeDuplicates(by:) asks the upstream for when its subscriber requests a number, then
  another number, then an unlimited number: `remove_duplicates_by_demand_in_steps` and a holdout
  probe.
- What removeDuplicates(by:) does with the demand its subscriber returns from receive(_:) for an
  element it passed on: whether it hands it back to the upstream, requests it, or drops it:
  `remove_duplicates_by_returned_demand` and a holdout probe.
- What removeDuplicates(by:) asks the upstream for in place of an element it drops, while its
  subscriber returns a demand of its own for the elements passed on: a demand of one handed back, a
  request to the subscription, the demand the subscriber returned last, or nothing:
  `remove_duplicates_by_dropped_demand` and a holdout probe.
- What a subscriber of removeDuplicates(by:) that requested one element receives when every element
  after the first is dropped and the upstream then finishes, and what the upstream is handed back
  each time: `remove_duplicates_by_all_dropped`.
- Whether removeDuplicates(by:) runs the closure for an element that arrives although the subscriber
  requested nothing, and what it hands back to the upstream when it drops that element:
  `remove_duplicates_by_dropped_without_demand`.
- Whether removeDuplicates(by:) delivers elements the upstream sends although the subscriber
  requested nothing: `remove_duplicates_by_value_without_demand`.
- Whether removeDuplicates(by:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `remove_duplicates_by_cancel` and a holdout probe.
- What removeDuplicates(by:) passes upstream for a second cancel() and for a request after cancel():
  `remove_duplicates_by_cancel_twice`.
- What removeDuplicates(by:) does with an element and a second completion the upstream sends after
  it finished: `remove_duplicates_by_after_completion`.
- Whether the subscription a subscriber of removeDuplicates(by:) receives is the one the upstream
  handed over, and its text: `remove_duplicates_by_subscription_identity`.
- Whether the subscription a subscriber of removeDuplicates(by:) receives has a text, a mirror, and
  a playground description of its own: `remove_duplicates_by_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  removeDuplicates(by:) receives: `remove_duplicates_by_subscription_mirror`.
- The playground description of the subscription a subscriber of removeDuplicates(by:) receives:
  `remove_duplicates_by_subscription_playground`.
- Whether removeDuplicates(by:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `remove_duplicates_by_inner_identity`.
- Whether what removeDuplicates(by:) subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `remove_duplicates_by_inner_describable`.
- The labels of the children and the display style of the mirror of what removeDuplicates(by:)
  subscribes to the upstream: `remove_duplicates_by_inner_mirror`.
- The playground description of what removeDuplicates(by:) subscribes to the upstream:
  `remove_duplicates_by_inner_playground`.
- Whether a subscriber of removeDuplicates(by:) receives a subscription before the upstream hands
  one over, and what it requests and delivers once the upstream does:
  `remove_duplicates_by_late_subscription`. An element or a completion sent before the subscription
  is under "Ended the process".
- What removeDuplicates(by:) does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `remove_duplicates_by_second_subscription`.
- What the publisher removeDuplicates(by:) returns holds, and that neither the closure runs nor the
  upstream is subscribed to before a subscriber arrives: `remove_duplicates_by_stored`.
- What two sinks on one publisher made by removeDuplicates(by:) over a PassthroughSubject receive,
  and how often the closure runs for each element: `remove_duplicates_by_subject_two_sinks` and a
  holdout probe.
- What a subscriber of removeDuplicates(by:) over a sequence publisher receives for a demand of two
  and then an unlimited one, and for how many elements the closure has run after the demand of two:
  `remove_duplicates_by_sequence_demand`.
- Whether removeDuplicates(by:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `remove_duplicates_by_releases_on_finish`.
- Whether removeDuplicates(by:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `remove_duplicates_by_releases_on_cancel`.
- Whether each subscriber of one publisher made by removeDuplicates(by:) has a previous element of
  its own: a second subscriber that arrives after an element receives or does not receive the same
  element sent again: `remove_duplicates_by_memory_per_subscriber` and a holdout probe.

`Publisher.tryRemoveDuplicates(by:)`
- Whether tryRemoveDuplicates(by:) cancels the upstream when its closure throws, and what it does
  with the elements and the completion the upstream sends afterwards: `try_remove_duplicates_values`
  and a holdout probe.
- In which order the closure and the subscriber of tryRemoveDuplicates(by:) run, whether the closure
  runs for the first element, and what the upstream is asked for and handed back for an element that
  is passed on and for one that is dropped: `try_remove_duplicates_no_throw`.
- Whether tryRemoveDuplicates(by:) passes a request and a cancel() upstream after its closure threw:
  `try_remove_duplicates_throws_then_request` and a holdout probe.
- Whether tryRemoveDuplicates(by:) passes a failure of the upstream on unchanged, as an error of the
  same type and value: `try_remove_duplicates_upstream_error_identity` and a holdout probe.
- What a subscriber of tryRemoveDuplicates(by:) receives when the upstream finishes without an
  element, and whether the closure runs: `try_remove_duplicates_empty`.
- What a subscriber of tryRemoveDuplicates(by:) receives when the upstream fails after one element,
  and what tryRemoveDuplicates(by:) does with an element sent after the failure:
  `try_remove_duplicates_upstream_failure` and a holdout probe.
- What tryRemoveDuplicates(by:) asks the upstream for when its subscriber requests a number, then
  another number, then an unlimited number: `try_remove_duplicates_demand_in_steps` and a holdout
  probe.
- What tryRemoveDuplicates(by:) does with the demand its subscriber returns from receive(_:) for an
  element it passed on: whether it hands it back to the upstream, requests it, or drops it:
  `try_remove_duplicates_returned_demand` and a holdout probe.
- What tryRemoveDuplicates(by:) asks the upstream for in place of an element it drops, while its
  subscriber returns a demand of its own for the elements passed on: a demand of one handed back, a
  request to the subscription, the demand the subscriber returned last, or nothing:
  `try_remove_duplicates_dropped_demand` and a holdout probe.
- What a subscriber of tryRemoveDuplicates(by:) that requested one element receives when every
  element after the first is dropped and the upstream then finishes, and what the upstream is handed
  back each time: `try_remove_duplicates_all_dropped`.
- Whether tryRemoveDuplicates(by:) runs the closure for an element that arrives although the
  subscriber requested nothing, and what it hands back to the upstream when it drops that element:
  `try_remove_duplicates_dropped_without_demand`.
- Whether tryRemoveDuplicates(by:) delivers elements the upstream sends although the subscriber
  requested nothing: `try_remove_duplicates_value_without_demand`.
- Whether tryRemoveDuplicates(by:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `try_remove_duplicates_cancel` and a holdout probe.
- What tryRemoveDuplicates(by:) passes upstream for a second cancel() and for a request after
  cancel(): `try_remove_duplicates_cancel_twice`.
- What tryRemoveDuplicates(by:) does with an element and a second completion the upstream sends
  after it finished: `try_remove_duplicates_after_completion`.
- Whether the subscription a subscriber of tryRemoveDuplicates(by:) receives is the one the upstream
  handed over, and its text: `try_remove_duplicates_subscription_identity`.
- Whether the subscription a subscriber of tryRemoveDuplicates(by:) receives has a text, a mirror,
  and a playground description of its own: `try_remove_duplicates_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryRemoveDuplicates(by:) receives: `try_remove_duplicates_subscription_mirror`.
- The playground description of the subscription a subscriber of tryRemoveDuplicates(by:) receives:
  `try_remove_duplicates_subscription_playground`.
- Whether tryRemoveDuplicates(by:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `try_remove_duplicates_inner_identity`.
- Whether what tryRemoveDuplicates(by:) subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `try_remove_duplicates_inner_describable`.
- The labels of the children and the display style of the mirror of what tryRemoveDuplicates(by:)
  subscribes to the upstream: `try_remove_duplicates_inner_mirror`.
- The playground description of what tryRemoveDuplicates(by:) subscribes to the upstream:
  `try_remove_duplicates_inner_playground`.
- Whether a subscriber of tryRemoveDuplicates(by:) receives a subscription before the upstream hands
  one over, and what it requests and delivers once the upstream does:
  `try_remove_duplicates_late_subscription`. An element or a completion sent before the subscription
  is under "Ended the process".
- What tryRemoveDuplicates(by:) does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `try_remove_duplicates_second_subscription`.
- What the publisher tryRemoveDuplicates(by:) returns holds, and that neither the closure runs nor
  the upstream is subscribed to before a subscriber arrives: `try_remove_duplicates_stored`.
- What two sinks on one publisher made by tryRemoveDuplicates(by:) over a PassthroughSubject
  receive, and how often the closure runs for each element:
  `try_remove_duplicates_subject_two_sinks` and a holdout probe.
- What a subscriber of tryRemoveDuplicates(by:) over a sequence publisher receives for a demand of
  two and then an unlimited one, and for how many elements the closure has run after the demand of
  two: `try_remove_duplicates_sequence_demand`.
- Whether tryRemoveDuplicates(by:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `try_remove_duplicates_releases_on_finish`.
- Whether tryRemoveDuplicates(by:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_remove_duplicates_releases_on_cancel`.
- Whether tryRemoveDuplicates(by:) compares an element with the last element it published or with
  the last element it received: three rising neighbours and a comparison that holds for neighbours
  only, so that the third is published in the one case and dropped in the other:
  `try_remove_duplicates_compares_with_last_published` and a holdout probe.
- Whether each subscriber of one publisher made by tryRemoveDuplicates(by:) has a previous element
  of its own: a second subscriber that arrives after an element receives or does not receive the
  same element sent again: `try_remove_duplicates_memory_per_subscriber` and a holdout probe.

`Publisher.replaceEmpty(with:)`
- What replaceEmpty(with:) asks the upstream for and hands back to it for each element:
  `replace_empty_values` and a holdout probe.
- Whether replaceEmpty(with:) asks the upstream for anything more before or after it delivers the
  replacement: `replace_empty_empty` and a holdout probe.
- What a subscriber of replaceEmpty(with:) receives when the upstream fails after one element, and
  what replaceEmpty(with:) does with an element sent after the failure:
  `replace_empty_upstream_failure` and a holdout probe.
- Whether replaceEmpty(with:) delivers the replacement when the upstream fails without an element,
  or only the failure: `replace_empty_failure_without_elements`.
- What replaceEmpty(with:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `replace_empty_demand_in_steps` and a holdout probe.
- What replaceEmpty(with:) does with the demand its subscriber returns from receive(_:) for an
  element it passed on: whether it hands it back to the upstream, requests it, or drops it:
  `replace_empty_returned_demand` and a holdout probe.
- Whether replaceEmpty(with:) delivers elements the upstream sends although the subscriber requested
  nothing: `replace_empty_value_without_demand`.
- Whether replaceEmpty(with:) delivers the replacement and the end at once, holds them until its
  subscriber requests an element, or never delivers them, when the upstream finishes without an
  element before the subscriber requested anything: `replace_empty_end_without_demand` and a holdout
  probe.
- Whether replaceEmpty(with:) still delivers the replacement when the upstream finishes without an
  element after cancel(): `replace_empty_cancel_then_end` and a holdout probe.
- Whether replaceEmpty(with:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `replace_empty_cancel` and a holdout probe.
- What replaceEmpty(with:) passes upstream for a second cancel() and for a request after cancel():
  `replace_empty_cancel_twice`.
- What replaceEmpty(with:) does with an element and a second completion the upstream sends after it
  finished: whether the replacement is delivered again: `replace_empty_after_completion`.
- Whether the subscription a subscriber of replaceEmpty(with:) receives is the one the upstream
  handed over, and its text: `replace_empty_subscription_identity`.
- Whether the subscription a subscriber of replaceEmpty(with:) receives has a text, a mirror, and a
  playground description of its own: `replace_empty_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  replaceEmpty(with:) receives: `replace_empty_subscription_mirror`.
- The playground description of the subscription a subscriber of replaceEmpty(with:) receives:
  `replace_empty_subscription_playground`.
- Whether replaceEmpty(with:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `replace_empty_inner_identity`.
- Whether what replaceEmpty(with:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `replace_empty_inner_describable`.
- The labels of the children and the display style of the mirror of what replaceEmpty(with:)
  subscribes to the upstream: `replace_empty_inner_mirror`.
- The playground description of what replaceEmpty(with:) subscribes to the upstream:
  `replace_empty_inner_playground`.
- Whether a subscriber of replaceEmpty(with:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does:
  `replace_empty_late_subscription`.
- What replaceEmpty(with:) does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `replace_empty_second_subscription`.
- What the publisher replaceEmpty(with:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `replace_empty_stored`.
- What two sinks on one publisher made by replaceEmpty(with:) over a PassthroughSubject receive:
  whether each receives the replacement: `replace_empty_subject_two_sinks` and a holdout probe.
- What a subscriber of replaceEmpty(with:) over a sequence publisher receives for a demand of two
  and then an unlimited one: `replace_empty_sequence_demand`.
- Whether replaceEmpty(with:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `replace_empty_releases_on_finish`.
- Whether replaceEmpty(with:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `replace_empty_releases_on_cancel`.
- How often replaceEmpty(with:) delivers the replacement when its subscriber requests twice after an
  upstream that finished without an element: `replace_empty_empty_then_demand_in_steps` and a
  holdout probe.
- Whether a publisher replaceEmpty(with:) returns equals one made with the initializer from an equal
  upstream and an equal element: `replace_empty_equal_operator_and_init`.

`Publisher.replaceError(with:)`
- What a subscriber of replaceError(with:) receives for the elements and the normal end of an
  upstream that does not fail, whether the replacement appears, and what the upstream is asked for
  and handed back: `replace_error_values` and a holdout probe.
- What a subscriber of replaceError(with:) receives when the upstream finishes without an element,
  and whether the replacement appears: `replace_error_empty`.
- What replaceError(with:) does with an element the upstream sends after the failure:
  `replace_error_upstream_failure` and a holdout probe.
- Whether replaceError(with:) cancels the upstream or asks it for more when it fails:
  `replace_error_failure_without_elements`.
- What replaceError(with:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: `replace_error_demand_in_steps` and a holdout probe.
- What replaceError(with:) does with the demand its subscriber returns from receive(_:) for an
  element it passed on: whether it hands it back to the upstream, requests it, or drops it:
  `replace_error_returned_demand` and a holdout probe.
- Whether replaceError(with:) delivers the replacement and the end at once, holds them until its
  subscriber requests an element, or never delivers them, when the upstream fails before the
  subscriber requested anything: `replace_error_end_without_demand` and a holdout probe.
- What replaceError(with:) does with an element the upstream sends after a failure it holds because
  its subscriber has requested nothing, with no request after the element: whether the element
  alone ends the process, is dropped, or is delivered. The element alone ended the process, so no
  golden can show it; the call, its precondition, and the public probes that bound it are under
  "Ended the process", E2.
- What replaceError(with:) does with an element the upstream sends after a finish it passed on
  while its subscriber had requested nothing: `replace_error_value_after_finish_without_demand`.
- What replaceError(with:) does with an element the upstream sends after a failure whose replacement
  used up the one element its subscriber requested:
  `replace_error_value_after_replacement_used_demand`.
- Whether replaceError(with:) still delivers the replacement when the upstream fails after cancel():
  `replace_error_cancel_then_end` and a holdout probe.
- Whether replaceError(with:) delivers the replacement at once or holds it until the next request,
  when the upstream fails after the one element its subscriber requested was delivered:
  `replace_error_failure_demand_used_up` and a holdout probe.
- Whether replaceError(with:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: `replace_error_cancel` and a holdout probe.
- What replaceError(with:) passes upstream for a second cancel() and for a request after cancel():
  `replace_error_cancel_twice`.
- What replaceError(with:) does with an element and a second failure the upstream sends after it
  failed: whether the replacement is delivered again: `replace_error_after_completion`.
- Whether the subscription a subscriber of replaceError(with:) receives is the one the upstream
  handed over, and its text: `replace_error_subscription_identity`.
- Whether the subscription a subscriber of replaceError(with:) receives has a text, a mirror, and a
  playground description of its own: `replace_error_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  replaceError(with:) receives: `replace_error_subscription_mirror`.
- The playground description of the subscription a subscriber of replaceError(with:) receives:
  `replace_error_subscription_playground`.
- Whether replaceError(with:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `replace_error_inner_identity`.
- Whether what replaceError(with:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `replace_error_inner_describable`.
- The labels of the children and the display style of the mirror of what replaceError(with:)
  subscribes to the upstream: `replace_error_inner_mirror`.
- The playground description of what replaceError(with:) subscribes to the upstream:
  `replace_error_inner_playground`.
- Whether a subscriber of replaceError(with:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does:
  `replace_error_late_subscription`.
- What replaceError(with:) does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, or ignores it: `replace_error_second_subscription`.
- What the publisher replaceError(with:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `replace_error_stored`.
- What two sinks on one publisher made by replaceError(with:) over a PassthroughSubject receive:
  whether each receives the replacement: `replace_error_subject_two_sinks` and a holdout probe.
- What a subscriber of replaceError(with:) over a sequence publisher receives for a demand of two
  and then an unlimited one: `replace_error_sequence_demand`.
- Whether replaceError(with:) lets go of its subscriber when the upstream fails, while the upstream
  and the subscription are still referred to: `replace_error_releases_on_finish`.
- Whether replaceError(with:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `replace_error_releases_on_cancel`.
- Whether a publisher replaceError(with:) returns equals one made with the initializer from an equal
  upstream and an equal element: `replace_error_equal_operator_and_init`.

`Publishers.Filter.init(upstream:isIncluded:)`
- What a subscriber of a publisher made with Publishers.Filter.init(upstream:isIncluded:) receives:
  `Filter_init_values` and a holdout probe.
- What Publishers.Filter.init(upstream:isIncluded:) does at the call: whether it subscribes to the
  upstream or runs the closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Filter_init_boundary`.
- Whether a publisher made with Publishers.Filter.init(upstream:isIncluded:) behaves as the one
  filter returns: the events of both for the same elements: `Filter_init_same_as_operator`.

`Publishers.Filter.isIncluded`
- What Publishers.Filter.isIncluded of a publisher filter returned gives when it is called: the
  result of the closure given, with the arguments in the order given, and whether the closure given
  runs: `prop_Filter_isIncluded` and a holdout probe.
- What Publishers.Filter.isIncluded gives for an element the operator drops:
  `prop_Filter_isIncluded_boundary`.
- What Publishers.Filter.isIncluded of a publisher made with the initializer gives when it is
  called: `prop_Filter_isIncluded_from_init`.

`Publishers.TryFilter.init(upstream:isIncluded:)`
- What a subscriber of a publisher made with Publishers.TryFilter.init(upstream:isIncluded:)
  receives: `TryFilter_init_values` and a holdout probe.
- What Publishers.TryFilter.init(upstream:isIncluded:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryFilter_init_boundary`.
- Whether a publisher made with Publishers.TryFilter.init(upstream:isIncluded:) behaves as the one
  tryFilter returns: the events of both for the same elements: `TryFilter_init_same_as_operator`.

`Publishers.TryFilter.isIncluded`
- What Publishers.TryFilter.isIncluded of a publisher tryFilter returned gives when it is called:
  the result of the closure given, with the arguments in the order given, and whether the closure
  given runs: `prop_TryFilter_isIncluded` and a holdout probe.
- What Publishers.TryFilter.isIncluded gives for an argument the closure given throws for: whether
  the error comes out unchanged: `prop_TryFilter_isIncluded_boundary`.
- What Publishers.TryFilter.isIncluded of a publisher made with the initializer gives when it is
  called: `prop_TryFilter_isIncluded_from_init`.

`Publishers.CompactMap.init(upstream:transform:)`
- What a subscriber of a publisher made with Publishers.CompactMap.init(upstream:transform:)
  receives: `CompactMap_init_values` and a holdout probe.
- What Publishers.CompactMap.init(upstream:transform:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `CompactMap_init_boundary`.
- Whether a publisher made with Publishers.CompactMap.init(upstream:transform:) behaves as the one
  compactMap returns: the events of both for the same elements: `CompactMap_init_same_as_operator`.

`Publishers.CompactMap.transform`
- What Publishers.CompactMap.transform of a publisher compactMap returned gives when it is called:
  the result of the closure given, with the arguments in the order given, and whether the closure
  given runs: `prop_CompactMap_transform` and a holdout probe.
- What Publishers.CompactMap.transform gives for an element the operator drops:
  `prop_CompactMap_transform_boundary`.
- What Publishers.CompactMap.transform of a publisher made with the initializer gives when it is
  called: `prop_CompactMap_transform_from_init`.

`Publishers.TryCompactMap.init(upstream:transform:)`
- What a subscriber of a publisher made with Publishers.TryCompactMap.init(upstream:transform:)
  receives: `TryCompactMap_init_values` and a holdout probe.
- What Publishers.TryCompactMap.init(upstream:transform:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryCompactMap_init_boundary`.
- Whether a publisher made with Publishers.TryCompactMap.init(upstream:transform:) behaves as the
  one tryCompactMap returns: the events of both for the same elements:
  `TryCompactMap_init_same_as_operator`.

`Publishers.TryCompactMap.transform`
- What Publishers.TryCompactMap.transform of a publisher tryCompactMap returned gives when it is
  called: the result of the closure given, with the arguments in the order given, and whether the
  closure given runs: `prop_TryCompactMap_transform` and a holdout probe.
- What Publishers.TryCompactMap.transform gives for an argument the closure given throws for:
  whether the error comes out unchanged: `prop_TryCompactMap_transform_boundary`.
- What Publishers.TryCompactMap.transform of a publisher made with the initializer gives when it is
  called: `prop_TryCompactMap_transform_from_init`.

`Publishers.RemoveDuplicates.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.RemoveDuplicates.init(upstream:predicate:)
  receives: `RemoveDuplicates_init_values` and a holdout probe.
- What Publishers.RemoveDuplicates.init(upstream:predicate:) does at the call: whether it subscribes
  to the upstream or runs the closure before a subscriber arrives, and what a subscriber receives
  when the upstream then finishes without an element: `RemoveDuplicates_init_boundary`.
- Whether a publisher made with Publishers.RemoveDuplicates.init(upstream:predicate:) behaves as the
  one removeDuplicates(by:) returns: the events of both for the same elements:
  `RemoveDuplicates_init_same_as_operator`.

`Publishers.RemoveDuplicates.predicate`
- What Publishers.RemoveDuplicates.predicate of a publisher removeDuplicates(by:) returned gives
  when it is called: the result of the closure given, with the arguments in the order given, and
  whether the closure given runs: `prop_RemoveDuplicates_predicate` and a holdout probe.
- What Publishers.RemoveDuplicates.predicate gives for two equal elements:
  `prop_RemoveDuplicates_predicate_boundary`.
- What Publishers.RemoveDuplicates.predicate of a publisher made with the initializer gives when it
  is called: `prop_RemoveDuplicates_predicate_from_init`.
- What Publishers.RemoveDuplicates.predicate of a publisher removeDuplicates() returned is: whether
  calling it runs == of the element type, and with the arguments in which order:
  `prop_RemoveDuplicates_predicate_equatable` and a holdout probe.

`Publishers.TryRemoveDuplicates.init(upstream:predicate:)`
- What a subscriber of a publisher made with
  Publishers.TryRemoveDuplicates.init(upstream:predicate:) receives:
  `TryRemoveDuplicates_init_values` and a holdout probe.
- What Publishers.TryRemoveDuplicates.init(upstream:predicate:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryRemoveDuplicates_init_boundary`.
- Whether a publisher made with Publishers.TryRemoveDuplicates.init(upstream:predicate:) behaves as
  the one tryRemoveDuplicates(by:) returns: the events of both for the same elements:
  `TryRemoveDuplicates_init_same_as_operator`.

`Publishers.TryRemoveDuplicates.predicate`
- What Publishers.TryRemoveDuplicates.predicate of a publisher tryRemoveDuplicates(by:) returned
  gives when it is called: the result of the closure given, with the arguments in the order given,
  and whether the closure given runs: `prop_TryRemoveDuplicates_predicate` and a holdout probe.
- What Publishers.TryRemoveDuplicates.predicate gives for a pair the closure given throws for:
  whether the error comes out unchanged: `prop_TryRemoveDuplicates_predicate_boundary`.
- What Publishers.TryRemoveDuplicates.predicate of a publisher made with the initializer gives when
  it is called: `prop_TryRemoveDuplicates_predicate_from_init`.

`Publishers.ReplaceEmpty.init(upstream:output:)`
- What a subscriber of a publisher made with Publishers.ReplaceEmpty.init(upstream:output:)
  receives: `ReplaceEmpty_init_values` and a holdout probe.
- What Publishers.ReplaceEmpty.init(upstream:output:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `ReplaceEmpty_init_boundary`.
- Whether a publisher made with Publishers.ReplaceEmpty.init(upstream:output:) behaves as the one
  replaceEmpty(with:) returns: the events of both for the same elements:
  `ReplaceEmpty_init_same_as_operator`.

`Publishers.ReplaceEmpty.output`
- What Publishers.ReplaceEmpty.output holds, and what a subscriber receives as the replacement, when
  the output of the upstream is an optional and the element given is nil:
  `prop_ReplaceEmpty_output_boundary`.

`Publishers.ReplaceError.init(upstream:output:)`
- What a subscriber of a publisher made with Publishers.ReplaceError.init(upstream:output:)
  receives: `ReplaceError_init_values` and a holdout probe.
- What Publishers.ReplaceError.init(upstream:output:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `ReplaceError_init_boundary`.
- Whether a publisher made with Publishers.ReplaceError.init(upstream:output:) behaves as the one
  replaceError(with:) returns: the events of both for the same elements:
  `ReplaceError_init_same_as_operator`.

`Publishers.ReplaceError.output`
- What Publishers.ReplaceError.output holds, and what a subscriber receives as the replacement, when
  the output of the upstream is an optional and the element given is nil:
  `prop_ReplaceError_output_boundary`.

`Publishers.Filter.filter(_:)`
- What a subscriber of the publisher Publishers.Filter.filter(_:) returns receives for an element
  the second closure drops, one the first drops, and one both keep; in which order the two closures
  run; and whether the second runs for an element the first dropped: `fusion_filter_filter_values`
  and a holdout probe.
- What the publisher Publishers.Filter.filter(_:) returns hands back to the upstream for an element
  the first closure drops, for one the second drops, and for one both keep:
  `fusion_filter_filter_boundary`.
- What the publisher Publishers.Filter.filter(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_filter_filter_stored`.

`Publishers.Filter.tryFilter(_:)`
- What a subscriber of the publisher Publishers.Filter.tryFilter(_:) returns receives for an element
  the second closure drops, one the first drops, and one both keep; in which order the two closures
  run; and whether the second runs for an element the first dropped:
  `fusion_filter_try_filter_values` and a holdout probe.
- What a subscriber of the publisher Publishers.Filter.tryFilter(_:) returns receives when a closure
  throws: whether the upstream is cancelled, and whether a closure still runs for a later element:
  `fusion_filter_try_filter_boundary`.
- What the publisher Publishers.Filter.tryFilter(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_filter_try_filter_stored`.

`Publishers.TryFilter.filter(_:)`
- What a subscriber of the publisher Publishers.TryFilter.filter(_:) returns receives for an element
  the second closure drops, one the first drops, and one both keep; in which order the two closures
  run; and whether the second runs for an element the first dropped:
  `fusion_try_filter_filter_values` and a holdout probe.
- What a subscriber of the publisher Publishers.TryFilter.filter(_:) returns receives when a closure
  throws: whether the upstream is cancelled, and whether a closure still runs for a later element:
  `fusion_try_filter_filter_boundary`.
- What the publisher Publishers.TryFilter.filter(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_try_filter_filter_stored`.

`Publishers.TryFilter.tryFilter(_:)`
- What a subscriber of the publisher Publishers.TryFilter.tryFilter(_:) returns receives for an
  element the second closure drops, one the first drops, and one both keep; in which order the two
  closures run; and whether the second runs for an element the first dropped:
  `fusion_try_filter_try_filter_values` and a holdout probe.
- What a subscriber of the publisher Publishers.TryFilter.tryFilter(_:) returns receives when a
  closure throws: whether the upstream is cancelled, and whether a closure still runs for a later
  element: `fusion_try_filter_try_filter_boundary`.
- What the publisher Publishers.TryFilter.tryFilter(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_try_filter_try_filter_stored`.

`Publishers.CompactMap.compactMap(_:)`
- What a subscriber of the publisher Publishers.CompactMap.compactMap(_:) returns receives for an
  element the second closure drops, one the first drops, and one both keep; in which order the two
  closures run; and whether the second runs for an element the first dropped:
  `fusion_compact_map_compact_map_values` and a holdout probe.
- What the publisher Publishers.CompactMap.compactMap(_:) returns hands back to the upstream for an
  element the first closure drops, for one the second drops, and for one both keep:
  `fusion_compact_map_compact_map_boundary`.
- What the publisher Publishers.CompactMap.compactMap(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_compact_map_compact_map_stored`.

`Publishers.CompactMap.map(_:)`
- What a subscriber of the publisher Publishers.CompactMap.map(_:) returns receives for an element
  the first closure drops and two it keeps; in which order the two closures run; and whether the
  second runs for an element the first dropped: `fusion_compact_map_map_values` and a holdout probe.
- What the publisher Publishers.CompactMap.map(_:) returns hands back to the upstream for an element
  the first closure drops and for two it keeps: `fusion_compact_map_map_boundary`.
- What the publisher Publishers.CompactMap.map(_:) returns holds: whether its upstream is the
  upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for two elements the first closure keeps and one it drops:
  `fusion_compact_map_map_stored`.

`Publishers.TryCompactMap.compactMap(_:)`
- What a subscriber of the publisher Publishers.TryCompactMap.compactMap(_:) returns receives for an
  element the second closure drops, one the first drops, and one both keep; in which order the two
  closures run; and whether the second runs for an element the first dropped:
  `fusion_try_compact_map_compact_map_values` and a holdout probe.
- What a subscriber of the publisher Publishers.TryCompactMap.compactMap(_:) returns receives when a
  closure throws: whether the upstream is cancelled, and whether a closure still runs for a later
  element: `fusion_try_compact_map_compact_map_boundary`.
- What the publisher Publishers.TryCompactMap.compactMap(_:) returns holds: whether its upstream is
  the upstream of the first publisher, and which of the two closures its closure runs, and what it
  gives, when it is called for an element both keep, one the second drops, and one the first drops:
  `fusion_try_compact_map_compact_map_stored`.

## Answers from the oracle run

Each answer names the public probe whose golden shows it. `<op>` stands for the probe prefix of
an operator: `filter`, `compact_map` (the stateless pair); `try_filter`, `try_compact_map`,
`remove_duplicates`, `remove_duplicates_by`, `try_remove_duplicates` (the stateful ones);
`replace_empty`, `replace_error`.

`filter` and `compactMap`
- Subscribe an object of their own to the upstream, not a `Subscription`, whose text and
  playground description are `Filter` and `CompactMap`, with a mirror without children or display
  style (`<op>_inner_identity`, `<op>_inner_describable`, `<op>_inner_mirror`,
  `<op>_inner_playground`).
- Hand the upstream's subscription to the downstream unchanged (`<op>_subscription_identity`,
  `<op>_subscription_describable`, `<op>_subscription_mirror`, `<op>_subscription_playground`),
  so every request and both cancels and a request after them reach the upstream
  (`<op>_demand_in_steps`, `<op>_cancel_twice`), and a second subscription is passed on to the
  subscriber (`<op>_second_subscription`).
- Run the closure for each element, the first one included, then deliver what it keeps and hand
  the subscriber's returned demand back unchanged (`<op>_values`, `<op>_returned_demand`); for an
  element dropped hand back a demand of one, whatever the subscriber returned before or requested
  (`<op>_dropped_demand`, `<op>_all_dropped`, `<op>_dropped_without_demand`).
- Deliver elements sent without demand (`<op>_value_without_demand`), elements sent before the
  upstream handed over a subscription (`<op>_late_subscription`), and every element and
  completion after a completion, a failure, or a cancel (`<op>_after_completion`,
  `<op>_upstream_failure`, `<op>_cancel`).
- A `compactMap` closure whose result type is itself optional delivers a value holding nil as an
  element (`compact_map_optional_of_optional`).

`tryFilter`, `tryCompactMap`, `removeDuplicates()`, `removeDuplicates(by:)`, `tryRemoveDuplicates(by:)`
- Subscribe an object of their own to the upstream that is also the subscription the downstream
  receives; its text and playground description are `TryFilter`, `TryCompactMap`,
  `RemoveDuplicates` (both forms), and `TryRemoveDuplicates`; its mirror has no display style and
  the children `downstream` (the `try` forms of filter and compactMap) or `downstream`, `last`
  (the three removeDuplicates forms) (`<op>_inner_*`, `<op>_subscription_*`).
- Pass every request on as made (`<op>_demand_in_steps`) and the first cancel only; a second
  cancel and a request after a cancel reach nothing (`<op>_cancel_twice`). Cancel a second
  subscription the upstream hands over (`<op>_second_subscription`).
- Hand the subscriber nothing before the upstream hands over a subscription
  (`<op>_late_subscription`).
- Run the closure for each element (for removeDuplicates from the second one on, with the element
  published last as the first argument and the new one as the second), then deliver what passes
  and hand the subscriber's returned demand back unchanged; for an element dropped hand back a
  demand of one (`<op>_values`, `<op>_no_throw`, `<op>_returned_demand`, `<op>_dropped_demand`,
  `<op>_all_dropped`, `<op>_dropped_without_demand`); deliver elements sent without demand
  (`<op>_value_without_demand`). `removeDuplicates()` hands `==` the element published last as
  the left operand (`remove_duplicates_returning_element`,
  `prop_RemoveDuplicates_predicate_equatable`). All three removeDuplicates forms compare with the
  element published last, not the one received last
  (`remove_duplicates_compares_with_last_published`,
  `remove_duplicates_by_compares_with_last_published`,
  `try_remove_duplicates_compares_with_last_published`).
- When the closure throws: cancel the upstream, then fail the subscriber with the error, and hand
  back a demand of zero (`<op>_values` of the `try` forms, `<op>_throws_then_request`); pass an
  upstream failure on as the same error (`<op>_upstream_error_identity`).
- After a completion, a throw, or a cancel, pass nothing on: an element is dropped with a demand of
  zero handed back, and a completion is dropped (`<op>_after_completion`, `<op>_upstream_failure`,
  `<op>_cancel`).
- Each subscriber has its own element published last (`<op>_memory_per_subscriber`).

`replaceEmpty(with:)`
- Is the subscription its subscriber receives, with the text and playground description
  `ReplaceEmpty` and a mirror without children (`replace_empty_inner_*`,
  `replace_empty_subscription_*`).
- After its subscriber received the subscription, asks the upstream for an unlimited demand of its
  own, and passes every request of the subscriber on as well (`replace_empty_values`,
  `replace_empty_demand_in_steps`, `replace_empty_value_without_demand`); so over a sequence
  publisher every element arrives whatever the subscriber requested
  (`replace_empty_sequence_demand`). Hands back the subscriber's returned demand
  (`replace_empty_returned_demand`).
- Drops an element sent before the upstream handed over a subscription, handing back zero
  (`replace_empty_late_subscription`).
- When the upstream finishes without an element: delivers the replacement and the end at once if
  the subscriber has requested anything (`replace_empty_empty`), otherwise at each later request,
  again for every request, without passing the request upstream
  (`replace_empty_end_without_demand`, `replace_empty_empty_then_demand_in_steps`). A failure
  without elements is passed on without the replacement (`replace_empty_failure_without_elements`).
- After a completion or a cancel passes nothing on, the replacement included; cancels once and
  passes no request after a cancel (`replace_empty_after_completion`,
  `replace_empty_cancel_then_end`, `replace_empty_cancel`, `replace_empty_cancel_twice`); cancels a
  second subscription (`replace_empty_second_subscription`).

`replaceError(with:)`
- Is the subscription its subscriber receives, with the text and playground description
  `ReplaceError` and a mirror without children (`replace_error_inner_*`,
  `replace_error_subscription_*`).
- Passes requests on as made (`replace_error_demand_in_steps`) and hands back the subscriber's
  returned demand (`replace_error_returned_demand`); drops an element sent before the upstream
  handed over a subscription (`replace_error_late_subscription`).
- When the upstream fails: delivers the replacement and a normal end at once while the subscriber
  has demand outstanding (`replace_error_failure_without_elements`, `replace_error_upstream_failure`),
  otherwise at its next request, which is not passed upstream (`replace_error_end_without_demand`,
  `replace_error_failure_demand_used_up`). After a failure that found no demand ever requested,
  each later request delivers the replacement and the end again (oracle observation of the fuzz
  case `conformance/regressions/Combine/s12049.json`: no initial demand, a failure, then two
  requests of `.max(1)`, each followed by the value and the end; no public probe records the
  second request yet). Cancels nothing upstream on a failure. A `cancel()` between a failure that
  found no demand ever requested and that request does not withdraw the replacement: the request
  still delivers it and the end (oracle observation of the fuzz case `s12049` as commit 2eafdcdd
  added it, before it was minimized again: no initial demand, a failure, one `cancel()`, then
  `request(.max(1))`; no case in the tree records it now). The other sequences with a cancel
  between the failure and the request are under "Not probed".
- After a completion, or a cancel made before the upstream failed, passes nothing on, the
  replacement included, where the outstanding demand is above zero or a cancel came first; an
  element after a failure held for want of demand is under "Ended the process", E2; an element
  after a completion it passed on with no demand outstanding is dropped with `.max(0)` handed back,
  after a finish with nothing requested (`replace_error_value_after_finish_without_demand`) and
  after a failure whose replacement used up a demand of `.max(1)`
  (`replace_error_value_after_replacement_used_demand`); cancels once
  (`replace_error_after_completion`, `replace_error_cancel_then_end`, `replace_error_cancel`,
  `replace_error_cancel_twice`); cancels a second subscription
  (`replace_error_second_subscription`).

All operators
- Run no closure and subscribe to nothing before a subscriber arrives, and hold the upstream and
  the closure or element given (`<op>_stored`, `*_init_boundary`); run the closure once per
  subscriber for each element of a subject (`<op>_subject_two_sinks`); keep the subscriber after a
  completion and after a cancel (`<op>_releases_on_finish`, `<op>_releases_on_cancel`).
- The overloads of `Filter`, `TryFilter`, `CompactMap`, and `TryCompactMap` return one publisher
  over the same upstream whose closure runs the first closure and then, only for what it kept, the
  second (`fusion_*`).

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformance, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types and records one value, so that a build on the Mac confirms the signature and a
build on Linux confirms the declaration: `compile_Publisher_filter`, `compile_Publisher_try_filter`,
`compile_Publisher_compact_map`, `compile_Publisher_try_compact_map`,
`compile_Publisher_remove_duplicates`, `compile_Publisher_remove_duplicates_by`,
`compile_Publisher_try_remove_duplicates`, `compile_Publisher_replace_empty`,
`compile_Publisher_replace_error`, `compile_type_Filter`, `compile_conformances_Filter`,
`compile_Filter_init`, `compile_Filter_upstream`, `compile_Filter_isIncluded`,
`compile_type_TryFilter`, `compile_conformances_TryFilter`, `compile_TryFilter_init`,
`compile_TryFilter_upstream`, `compile_TryFilter_isIncluded`, `compile_type_CompactMap`,
`compile_conformances_CompactMap`, `compile_CompactMap_init`, `compile_CompactMap_upstream`,
`compile_CompactMap_transform`, `compile_type_TryCompactMap`, `compile_conformances_TryCompactMap`,
`compile_TryCompactMap_init`, `compile_TryCompactMap_upstream`, `compile_TryCompactMap_transform`,
`compile_type_RemoveDuplicates`, `compile_conformances_RemoveDuplicates`,
`compile_RemoveDuplicates_init`, `compile_RemoveDuplicates_upstream`,
`compile_RemoveDuplicates_predicate`, `compile_type_TryRemoveDuplicates`,
`compile_conformances_TryRemoveDuplicates`, `compile_TryRemoveDuplicates_init`,
`compile_TryRemoveDuplicates_upstream`, `compile_TryRemoveDuplicates_predicate`,
`compile_type_ReplaceEmpty`, `compile_conformances_ReplaceEmpty`, `compile_ReplaceEmpty_init`,
`compile_ReplaceEmpty_upstream`, `compile_ReplaceEmpty_output`, `compile_type_ReplaceError`,
`compile_conformances_ReplaceError`, `compile_ReplaceError_init`, `compile_ReplaceError_upstream`,
`compile_ReplaceError_output`, `compile_ReplaceEmpty_equal`, `compile_ReplaceError_equal`,
`compile_Filter_filter`, `compile_Filter_try_filter`, `compile_TryFilter_filter`,
`compile_TryFilter_try_filter`, `compile_CompactMap_compact_map`, `compile_CompactMap_map`,
`compile_TryCompactMap_compact_map`.

## Probes and holdout

431 public probes, 58 of them compile probes, and 110 holdout probes (20.3% of the 541). Every
initializer, property, and overload has a plain case, a boundary, and a use with another API
(`<Type>_init_values`, `_init_boundary`, `_init_same_as_operator`; `prop_<Type>_<property>`,
`_boundary`, and `_from_init` or `_subscribed_directly`; `fusion_<first>_<second>_values`,
`_boundary`, `_stored`), and every operator the battery listed above.

Every holdout probe is the sibling of one public probe: the same statements with other elements,
other demands, the other error, or another replacement element, and its header names that public
probe. The 110 public probes that have a sibling are the ones marked "and a holdout probe" above,
and these:
`remove_duplicates_compares_with_last_published`,
`remove_duplicates_by_compares_with_last_published`, `replace_empty_equal_same`,
`replace_error_fail_publisher`, `replace_error_equal_same`, `prop_ReplaceEmpty_output`,
`prop_ReplaceError_output`, and `replace_error_value_after_late_request`. One holdout probe bounds
a case under "Ended the process"; its public sibling is `replace_error_value_after_late_request`.
No behavior is observed by the holdout alone.

## Ended the process

Sources: the first oracle run of this area, as the commit that repaired the rejected probes
(7c39b061, 2026-11-27) records it, the second run (2026-12-04), which rejected the probes
written to bound those cases where they reached a call of the same kind, and the third run
(2026-12-04), which rejected the probes that made the completion of E1 alone, and the fourth run
(2026-12-04), which rejected the probe that sent the element of the fourth state of E2 alone.
Each call below
ended the oracle host's process, so the oracle kept no golden of it, and the probe that reached
it was rewritten to stop short of the call or removed. Nothing here is taken from the host's log
(R66 of `.claude/agents/nashi-spec-author.md`). The preconditions are written as properties of the
operator's state and of the call, never as the recorded values, and an implementation stops the
process on exactly that precondition (R64 of `.claude/agents/nashi-implementer.md`).

The logging publisher and logging subscriber are those of the probe battery described under
"Unspecified": the publisher, of output `Int` (or the probe's `Tag` for `removeDuplicates()`) and
failure the probe's error enumeration, records its subscription and every request and cancel it
receives, and can be told not to hand over its subscription when it is subscribed to and to hand it
over later; the subscriber records every call and requests a demand given to it, or nothing, when
it receives its subscription.

E1. An element or a completion before the subscription, for `tryFilter`, `tryCompactMap`,
`removeDuplicates()`, `removeDuplicates(by:)`, and `tryRemoveDuplicates(by:)`.
- Recorded calls, for each of the five operators: the operator is subscribed to the logging
  publisher, which does not hand over its subscription; the downstream subscriber, which would
  request `.unlimited` on receiving a subscription, has received none; the publisher then sends to
  what the operator subscribed to it
  - one element (`1`, or a `Tag` of 1 for `removeDuplicates()`), and nothing more, in the first
    run;
  - `.finished`, or a failure of the probe's error enumeration, and then the subscription it had
    held back, in the second run;
  - `.finished` and then one element, still without a subscription, in the second run;
  - `.finished`, or a failure of the probe's error enumeration, and nothing after it, in the
    third run.
  The third run shows that the completion ends the process by itself, so the second call of each
  sequence of the second run was never reached. The closures were those of the `_late_subscription`
  probes of each operator: a `tryFilter` closure keeping odd numbers and throwing for 4, a
  `tryCompactMap` closure mapping odd numbers to text and throwing for 4, an equality predicate
  (throwing when the second element is 4 for `tryRemoveDuplicates(by:)`), and `==` of `Tag` for
  `removeDuplicates()`.
- Precondition: the operator, before it has received any subscription from its upstream, receives
  an element or a completion, finished or failed, from that upstream. Neither documentation nor
  golden states this; every recorded call meets it at its first call, and no golden contradicts
  it: the goldens of the five `_late_subscription` probes show that the same operators, given the
  subscription first, take the element normally, the goldens of `<op>_upstream_failure`,
  `<op>_after_completion`, and `<op>_releases_on_finish` (below) show them taking a failure or a
  finish after the subscription, and those of `filter`, `compactMap`, `replaceEmpty(with:)`, and
  `replaceError(with:)`, which are other types, show that those four do not end the process on an
  element in the same state (they deliver the element or drop it, as "Answers from the oracle run"
  says).
- Bounding public probes, `<op>` being `try_filter`, `try_compact_map`, `remove_duplicates`,
  `remove_duplicates_by`, and `try_remove_duplicates`: one step short of the element or the
  completion (the same state, nothing sent, the events recorded, then the subscription handed over
  and elements sent), `<op>_late_subscription`; the nearest other state (a completion after the
  subscription), `<op>_upstream_failure`, `<op>_after_completion`, and `<op>_releases_on_finish`.
  No golden shows one of the five operators receiving anything before its subscription, so the
  bound on that side is one-sided: the probes of the nearest other state bound the completion, not
  the state before the subscription.

E2. An element without demand, for `replaceError(with:)`.
- Recorded calls: `replaceError(with: 40)` over the logging publisher, which hands over its
  subscription at once; the publisher then sends the element `1` to what the operator subscribed to
  it, in each of these states:
  - the downstream subscriber requested nothing at all when it received the subscription and would
    return `.none` from `receive(_:)` (first run; the process ended at that first element, also
    when the probe was reduced to that one element);
  - the subscriber requested `.max(1)`, received one element, and returned `.none` (demand used up;
    second run);
  - the subscriber requested only `.none` (second run);
  - the subscriber requested nothing, and the publisher had sent a failure before the element,
    which the operator holds for a later request (second run, followed there by
    `request(.max(1))`; fourth run, with nothing after the element, which ended the process by
    itself).
- Precondition, first part (the first three recorded states): the operator, having received its
  upstream's subscription and passed it on, and having received neither a completion from the
  upstream nor a `cancel()` from its subscriber, receives an element while its subscriber's
  outstanding demand is zero, the outstanding demand being the sum of what the subscriber requested
  and returned from `receive(_:)`, less the elements delivered.
- Precondition, second part (the fourth recorded state): the operator holds a failure of the
  upstream for want of demand and has delivered no replacement yet, and receives an element before
  any `cancel()`; the element itself ends the process, whatever follows it. An element after a
  finish the operator passed on, or after a replacement it delivered at the failure, meets neither
  part: the goldens of `replace_error_value_after_finish_without_demand` and
  `replace_error_value_after_replacement_used_demand` show such an element dropped with `.max(0)`
  handed back and the process going on. An element after a replacement delivered later, at a
  request that followed a held failure, has no golden and is under "Not probed". Both parts together read: an element that arrives after
  the subscription, before any `cancel()` and before the operator has passed an end on to its
  subscriber, while the subscriber's outstanding demand is zero.
- The first part is how the article on processing published elements with subscribers
  (https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers,
  fetched 2026-12-04; `docs/spec/Combine/Protocols.md` [Art]) counts unsatisfied demand, and it
  describes a publisher with zero demand as one that produces no elements; the upstream of each
  recorded call does otherwise, and every recorded call meets one part of the precondition. No
  golden contradicts it: `replace_error_late_subscription` shows an element sent before the subscription
  dropped with `.max(0)` handed back and the process going on, which the precondition excludes;
  `replace_error_value_after_cancel_without_demand` shows an element after a `cancel()` with no
  demand dropped with `.max(0)` handed back, which it excludes as well; `replace_error_returned_demand`
  and `replace_error_value_after_late_request` show elements within a demand requested late or
  renewed from `receive(_:)` delivered; `replace_error_after_completion` shows an element after a
  failure dropped while the demand was unlimited, which is not zero.
- Bounding public probes: one step short of each recorded state, the same state with a completion
  in place of the element, `replace_error_finish_without_demand` (nothing requested, a finish),
  `replace_error_failure_demand_used_up` (demand used up, a failure), and
  `replace_error_end_without_demand` (nothing requested, a failure, the element left out); a
  cancel and then an element, `replace_error_value_after_cancel_without_demand`; the nearest state
  with demand, `replace_error_value_after_late_request` (nothing requested, then `.max(1)`, then
  elements with `.max(1)` returned) and `replace_error_after_completion` (an element after a
  failure with unlimited demand); the nearest states after a completion, an element after a
  finish with nothing requested, `replace_error_value_after_finish_without_demand`, and an element
  after a failure whose replacement used up a demand of `.max(1)`,
  `replace_error_value_after_replacement_used_demand`. `replaceEmpty(with:)` in
  the first recorded state is recorded by `replace_empty_value_without_demand`, which shows the element delivered because that operator
  asks the upstream for an unlimited demand of its own.

## Not probed

- A subscriber that requests or cancels from inside its own `receive(_:)` while the operator is
  delivering to it. Inputs that would settle it: the subscriber of the battery with a `receive(_:)`
  that calls `request(.max(1))` or `cancel()` on the subscription it holds, over the logging
  publisher.
- Calls from two threads at once (an element and a `cancel()`, or two requests). Inputs that would
  settle it: none that a probe may use, since the outcome depends on timing.
- A demand that overflows when it is added up (requests of `.max(Int.max)` twice). Inputs that would
  settle it: the demand probe with those two requests.
- What `removeDuplicates()` holds on to after the upstream finished or failed (whether the element
  published last is released). Inputs that would settle it: an element of a class type and a weak
  reference to it, read after the completion while the publisher and the subscription are still
  referred to.
- The exact text an error thrown by a closure has inside the failure when it is not the probe's own
  enumeration.
- The sequences of `replaceError(with:)` with more than one request after a held failure other
  than the recorded one (no demand ever requested, a failure, two requests of `.max(1)`): a failure
  after the demand was requested and used up, then two requests; a `cancel()` after the failure,
  then two requests; and two requests of `.none`. The implementation treats all of them as the
  recorded case and delivers the replacement and the end at every request. Inputs that would
  settle it: `replace_error_failure_demand_used_up` with two requests;
  `replace_error_end_without_demand` with `cancel()` and then two requests of `.max(1)`; and
  `replace_error_end_without_demand` with two requests of `.none`.
- A request that the subscriber of `replaceError(with:)` makes from inside `receive(_:)` while a
  held replacement is being delivered to it. The implementation delivers nothing for that request,
  so that the delivery in progress, which ends with the end, is the only one, instead of a
  recursion without bound. Inputs that would settle it: the logging publisher, a subscriber that
  requests nothing on subscription and whose `receive(_:)` calls `request(.max(1))`, a failure,
  then one `request(.max(1))`.
- A request of `.none` to `replaceError(with:)` after the upstream failed while the subscriber had
  no demand, and to `replaceEmpty(with:)` after the upstream finished empty while the subscriber had
  no demand. The implementation delivers the replacement and the end for it as for any request,
  which for `replaceError(with:)` means at every such request.
  Inputs that would settle it: the logging publisher, a subscriber that requests nothing, a failure
  (or a finish), then `request(.none)`.
- A `cancel()` between a failure that `replaceError(with:)` holds for the later requests and the
  first of them, in the sequences other than the recorded one
  (`conformance/regressions/Combine/s12049.json` as commit 2eafdcdd added it, before it was
  minimized again: no demand ever requested, one cancel, then
  `request(.max(1))`): a failure after the demand was requested and used up, a second `cancel()`
  before the request, and a request of `.none` after the cancel. The implementation treats all of
  them as the recorded case: the upstream has ended, so the cancel reaches nothing and changes
  nothing, however often it is made, and each later request of any size delivers the replacement
  and the end. Inputs that would settle it: `replace_error_failure_demand_used_up` with `cancel()`
  before the request; `replace_error_end_without_demand` with two `cancel()` calls before the
  request; and `replace_error_end_without_demand` with `cancel()` and then `request(.none)`.
- A completion the upstream sends before it handed over a subscription, for `filter`,
  `compactMap`, `replaceEmpty(with:)`, and `replaceError(with:)` (for the other five it ends the
  process, E1). The implementation of `replaceEmpty(with:)` and `replaceError(with:)`
  ignores it; `filter` and `compactMap` pass it on. Inputs that would settle it: the logging
  publisher with `handsOver: false`, `send(completion: .finished)`, then the subscription handed
  over.
- An element that `replaceError(with:)` receives after a `cancel()` made while it held a failure
  for want of demand. The implementation drops it with `.max(0)` handed back, as after a
  `cancel()` in any other state. Inputs that would settle it: the logging publisher, a subscriber
  that requests nothing, a failure, `cancel()`, one element, the events recorded.
- An element that `replaceError(with:)` receives after a request delivered the replacement of a
  failure it held for want of demand. The implementation drops it with `.max(0)` handed back, as
  after a replacement delivered at the failure. Inputs that would settle it: the logging
  publisher, a subscriber that requests nothing, a failure, `request(.max(1))`, one element, the
  events recorded.
- An element that the upstream of `replaceError(with:)` sends from inside the subscriber's
  `receive(_:)` while the subscriber is using its last unit of demand and has not yet returned
  more. The implementation counts the returned demand only after `receive(_:)` returns, so such an
  element meets the E2 precondition and ends the process. Inputs that would settle it: a
  subscriber that requests `.max(1)` and returns `.max(1)`, over a subject whose `send` the
  subscriber's `receive(_:)` calls once.
- Whether an element `replaceEmpty(with:)` drops because it arrived before the subscription counts
  as the upstream not being empty. The implementation does not count it, so a later finish still
  delivers the replacement. Inputs that would settle it: the logging publisher with
  `handsOver: false`, one element, the subscription handed over, then a finish.
