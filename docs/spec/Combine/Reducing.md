<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Reducing

Spec memo for the operators of `Publisher` that turn a stream into one value or into arrays
(`collect()`, `collect(_:)`, `ignoreOutput()`, `reduce(_:_:)`, `tryReduce(_:_:)`, `count()`,
`min()`, `max()`, `min(by:)`, `max(by:)`, `tryMin(by:)`, `tryMax(by:)`, `contains(_:)`,
`contains(where:)`, `tryContains(where:)`, `allSatisfy(_:)`, `tryAllSatisfy(_:)`) and the thirteen
publishers they return (`Publishers.Collect`, `CollectByCount`, `IgnoreOutput`, `Reduce`,
`TryReduce`, `Count`, `Comparison`, `TryComparison`, `Contains`, `ContainsWhere`,
`TryContainsWhere`, `AllSatisfy`, `TryAllSatisfy`) (PROMPT.md §7.6 step 2). Every statement is an
own-words summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not
say; each such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Reducing/`; holdout probes are counted but never named here (RULEBOOK
R56).

The oracle has run (job 001795788588674-3535ecab): every probe of the area has a golden, and each
Unspecified item below states the answer its public probe's golden shows ("Observed:"). The
declarations under `Sources/Combine/` are implemented from those answers, and all 677 public probes
pass on Linux. Where the simulator contradicts a documented statement, the statement says so.

## Sources

Fetched 2026-11-27, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [collect()] | https://developer.apple.com/documentation/combine/publisher/collect() |
| [collect(_:)] | https://developer.apple.com/documentation/combine/publisher/collect(_:) |
| [ignoreOutput()] | https://developer.apple.com/documentation/combine/publisher/ignoreoutput() |
| [reduce(_:_:)] | https://developer.apple.com/documentation/combine/publisher/reduce(_:_:) |
| [tryReduce(_:_:)] | https://developer.apple.com/documentation/combine/publisher/tryreduce(_:_:) |
| [count()] | https://developer.apple.com/documentation/combine/publisher/count() |
| [min()] | https://developer.apple.com/documentation/combine/publisher/min() |
| [max()] | https://developer.apple.com/documentation/combine/publisher/max() |
| [min(by:)] | https://developer.apple.com/documentation/combine/publisher/min(by:) |
| [max(by:)] | https://developer.apple.com/documentation/combine/publisher/max(by:) |
| [tryMin(by:)] | https://developer.apple.com/documentation/combine/publisher/trymin(by:) |
| [tryMax(by:)] | https://developer.apple.com/documentation/combine/publisher/trymax(by:) |
| [contains(_:)] | https://developer.apple.com/documentation/combine/publisher/contains(_:) |
| [contains(where:)] | https://developer.apple.com/documentation/combine/publisher/contains(where:) |
| [tryContains(where:)] | https://developer.apple.com/documentation/combine/publisher/trycontains(where:) |
| [allSatisfy(_:)] | https://developer.apple.com/documentation/combine/publisher/allsatisfy(_:) |
| [tryAllSatisfy(_:)] | https://developer.apple.com/documentation/combine/publisher/tryallsatisfy(_:) |
| [Collect] | https://developer.apple.com/documentation/combine/publishers/collect and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)`, `equatable-implementations` |
| [CollectByCount] | https://developer.apple.com/documentation/combine/publishers/collectbycount and its member pages `init(upstream:count:)`, `output`, `failure`, `upstream`, `count`, `==(_:_:)`, `equatable-implementations` |
| [IgnoreOutput] | https://developer.apple.com/documentation/combine/publishers/ignoreoutput and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)`, `equatable-implementations` |
| [Reduce] | https://developer.apple.com/documentation/combine/publishers/reduce and its member pages `init(upstream:initial:nextpartialresult:)`, `failure`, `upstream`, `initial`, `nextpartialresult` |
| [TryReduce] | https://developer.apple.com/documentation/combine/publishers/tryreduce and its member pages `init(upstream:initial:nextpartialresult:)`, `failure`, `upstream`, `initial`, `nextpartialresult` |
| [Count] | https://developer.apple.com/documentation/combine/publishers/count and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)`, `equatable-implementations` |
| [Comparison] | https://developer.apple.com/documentation/combine/publishers/comparison and its member pages `init(upstream:areinincreasingorder:)`, `output`, `failure`, `upstream`, `areinincreasingorder` |
| [TryComparison] | https://developer.apple.com/documentation/combine/publishers/trycomparison and its member pages `init(upstream:areinincreasingorder:)`, `output`, `failure`, `upstream`, `areinincreasingorder` |
| [Contains] | https://developer.apple.com/documentation/combine/publishers/contains and its member pages `init(upstream:output:)`, `output-swift.typealias`, `failure`, `upstream`, `output-swift.property`, `==(_:_:)`, `equatable-implementations` |
| [ContainsWhere] | https://developer.apple.com/documentation/combine/publishers/containswhere and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [TryContainsWhere] | https://developer.apple.com/documentation/combine/publishers/trycontainswhere and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [AllSatisfy] | https://developer.apple.com/documentation/combine/publishers/allsatisfy and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [TryAllSatisfy] | https://developer.apple.com/documentation/combine/publishers/tryallsatisfy and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |

The 102 pages fetched are these and no others. No page of the thirteen types lists
`receive(subscriber:)` among its topics; `Reduce` and `TryReduce` list no alias `Output` of their
own (their topic "Output" leads to `Publishers.Output`, another publisher), since their output is a
generic parameter. Statements about `Publisher`, `Subscriber`, `Subscription`, and demand rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about `Publishers.Sequence` and its own
overloads of these operators on `docs/spec/Combine/Sequence.md`.

## Scope

- In: the 128 entries `api-docs/Combine.json` lists under the area `Combine/Reducing`: the 17
  operators of `Publisher`, the 13 structures, their 18 conformances (`Publisher` for each,
  `Equatable` for `Collect`, `CollectByCount`, `IgnoreOutput`, `Count`, and `Contains`), 24 type
  aliases with a page (`Failure` of each, `Output` of the eleven whose output is not a generic
  parameter), 13 initializers, 25 properties, the operator `==` of the five `Equatable` structures,
  and the 13 `receive(subscriber:)` that `Publisher` requires, which have no page under the type
  (recorded with `requirementOf` and the protocol's page).
- Everything is available from iOS 13. Nothing is deprecated.
- `Publisher.min()` and `Publisher.max()` exist only where the output is `Comparable`, and
  `Publisher.contains(_:)` only where it is `Equatable`; the entries carry that in `where`.
- Out: the overloads of these operators that `Publishers.Sequence`, `Optional.Publisher`, and
  `Result.Publisher` declare (`Combine/Sequence`), and those of `Just`. Out as well:
  `collect(_:options:)` and the other forms of collecting by time, which need a scheduler
  (`Combine/Timing`); `Publishers.Output` (`Combine/SequenceOperators`); `catch`, which the example
  of [tryReduce(_:_:)] uses (`Combine/ErrorHandling`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `Publishers.Reduce` and `Publishers.TryReduce` have two generic parameters, the upstream and
  `Output`; no alias `Output` is declared or recorded for them. Their failure aliases have pages and
  are recorded.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for that
  type's output and failure; the `where` clause in `api-docs` is written from those, since no page
  states it.
- The pages of the five `try` publishers give the alias as `typealias Failure = Error`; `api-docs`
  keeps that text and the declaration writes the same type as `any Error`.
- `==` of `Collect`, `CollectByCount`, `IgnoreOutput`, and `Count` exists where the upstream is
  `Equatable`; the page of `==` of `Contains` adds that the upstream's output is `Equatable`, which
  the structure requires of every upstream anyway. `api-docs` records the page's two conditions for
  `Contains`; the declaration states the one that is not already a requirement of the structure.
- The abstracts of [Comparison] and [TryComparison] and of their initializers describe a publisher
  that passes an element on only when it is in increasing order after the one before. The pages of
  the six operators that return these types say instead that one element, the least or the greatest,
  is published after the upstream finished. The operators' pages are followed;
  `Comparison_init_values`, `TryComparison_init_values`, and the `_values` probes of the six
  operators record which the simulator does (RULEBOOK R2). The simulator follows the operators'
  pages: a `Comparison` or `TryComparison` publishes one element after the upstream finished, and
  never an element before (`Comparison_init_values`, `TryComparison_init_values`, `min_values`).
- [Comparison] is returned by both `min` and `max` and has one initializer, which takes the ordering
  closure only. Whether a publisher made with the initializer publishes the least or the greatest
  element is not stated; it is an Unspecified item (`Comparison_init_values`,
  `Comparison_init_same_as_operator`, and the same for `TryComparison`), and what closure `min()`
  and `max()` store is another (`min_stored`, `max_stored`). Observed: the publisher keeps a new
  element when the stored closure answers true for the new element and the kept one, in that order,
  so the initializer gives the least element under the closure as given; `min(by:)` and
  `tryMin(by:)` store the closure as given, `max(by:)` and `tryMax(by:)` store it with its arguments
  swapped, `min()` stores `a < b`, and `max()` stores `b < a` (`min_by_stored`, `max_by_stored`,
  `try_min_stored`, `try_max_stored`, `min_stored`, `max_stored`).
- The example of [max(by:)] passes a closure that answers true for a descending pair and states that
  the greatest element is printed, while the parameter is described as answering true for an
  increasing pair. `max_by_descending_closure` records what the simulator publishes for such a
  closure; every other probe passes a closure that answers true for an increasing pair. The
  simulator contradicts the example: with such a closure `max(by:)` publishes the least element.
- The text of [min()] names `min(by:)` where it describes its own example; the declaration and the
  example are of `min()`.
- The page of `==` of [Count] carries the parameter descriptions inside its abstract and return
  text; they say the same as on the other four pages.

## Documented behavior

`collect()` [collect()], `Publishers.Collect` [Collect]
- Gathers every element of the upstream and publishes them as one array when the upstream finishes.
  In the example a sequence publisher of 0 through 10 delivers one array of the eleven integers.
- When the upstream fails, the failure is passed on in place of the array.
- Asks the upstream for an unlimited number of elements and stores them without bound.
- The array is sent only after the subscriber requested more than nothing; until then the operator
  waits.
- The output is an array of the upstream's output; the failure is the upstream's. `init(upstream:)`
  takes the upstream and `upstream` holds it. `==` is true exactly when the two upstream publishers
  are equal.

`collect(_:)` [collect(_:)], `Publishers.CollectByCount` [CollectByCount]
- Gathers up to `count` elements and publishes them as an array, again and again. When the upstream
  finishes before an array is full, the elements gathered so far are published as a shorter array.
  In the example 0 through 10 collected by five delivers two arrays of five and one of one.
- When the upstream fails, the failure is passed on in place of the elements gathered.
- For a request of a number n the operator asks the upstream for `count` times n.
- Output and failure as for `Collect`. `init(upstream:count:)`, `upstream`, and `count` take and
  hold the upstream and the count. `==` is true exactly when the upstream publishers and the counts
  are equal.

`ignoreOutput()` [ignoreOutput()], `Publishers.IgnoreOutput` [IgnoreOutput]
- Consumes every element of the upstream without publishing it and passes on the completion, normal
  or a failure. In the example a `tryFilter` that throws at the sixth element ends the sink with
  that failure and no value.
- The output type is `Never`; the failure is the upstream's. `init(upstream:)`, `upstream`; `==` is
  true exactly when the upstream publishers are equal.

`reduce(_:_:)` [reduce(_:_:)], `Publishers.Reduce` [Reduce]
- Calls the closure with the value accumulated so far and each element, starting from the initial
  result, and publishes the accumulated value when the upstream finishes. In the example 0 through
  10 summed from 0 delivers 55.
- A failure of the upstream is passed on and no value is published.
- The closure is escaping. The output is the type of the initial result; the failure is the
  upstream's. `init(upstream:initial:nextPartialResult:)`, `upstream`, `initial`, and
  `nextPartialResult` take and hold the three.

`tryReduce(_:_:)` [tryReduce(_:_:)], `Publishers.TryReduce` [TryReduce]
- As `reduce`, with a closure that can throw; when it throws, the publisher fails with that error.
  In the example a division that throws for a zero divisor fails at the last element, and a `catch`
  after it publishes a substitute.
- The failure type is `Error`. Initializer and properties as for `Reduce`.

`count()` [count()], `Publishers.Count` [Count]
- Consumes every element and, when the upstream finishes, publishes one value, the number of
  elements received. In the example 0 through 10 delivers 11.
- The output is `Int`; the failure is the upstream's. `init(upstream:)`, `upstream`; `==` is true
  exactly when the upstream publishers are equal.

`min()`, `max()`, `min(by:)`, `max(by:)` [min()] [max()] [min(by:)] [max(by:)], `Publishers.Comparison` [Comparison]
- After the upstream finished, publishes the least (`min`) or the greatest (`max`) element received.
  `min()` and `max()` exist where the output is `Comparable`; the `by` forms take an escaping
  closure of two elements that answers whether they are in increasing order, for outputs that are
  not `Comparable` or are to be ordered otherwise. Examples: -1, 0, 10, 5 has the minimum -1; 0, 10,
  5 the maximum 10; five card ranks ordered by raw value have the minimum ace and the maximum queen.
- Once the subscriber requested more than nothing, the operator asks the upstream for an unlimited
  number. The simulator contradicts the order: the unlimited request is made as soon as the
  subscriber has the subscription, before it requested anything (`min_without_demand`,
  `max_by_without_demand`).
- Output and failure are the upstream's. `init(upstream:areInIncreasingOrder:)`, `upstream`, and
  `areInIncreasingOrder` take and hold the upstream and the closure. See the decisions above for
  what the type page says the publisher does.

`tryMin(by:)`, `tryMax(by:)` [tryMin(by:)] [tryMax(by:)], `Publishers.TryComparison` [TryComparison]
- As `min(by:)` and `max(by:)`, with a closure that can throw; when it throws, the publisher ends
  with a failure. In both examples the closure throws when its first argument is odd, and the sink
  receives the failure and no value.
- The same statement about the unlimited request, contradicted in the same way
  (`try_min_without_demand`). The output is the upstream's and the failure type is `Error`.
  Initializer and properties as for `Comparison`.

`contains(_:)` [contains(_:)], `Publishers.Contains` [Contains]
- Consumes elements until one equals the element given; at the first such element publishes true and
  finishes normally. When the upstream finishes normally without one, publishes false and finishes.
  In the example -1, 5, 10, 5 with 5 delivers true.
- Exists where the output is `Equatable`. The output is `Bool`; the failure is the upstream's.
  `init(upstream:output:)`, `upstream`, and `output` take and hold the upstream and the element.
  `==` is true exactly when the upstream publishers and the elements are equal.

`contains(where:)` [contains(where:)], `Publishers.ContainsWhere` [ContainsWhere]
- As `contains(_:)`, with an escaping closure that answers whether an element matches, for outputs
  that are not `Equatable`: consumes elements until the closure accepts one, then publishes true and
  finishes. In the example -1, 0, 10, 5 with "greater than 4" delivers true. The page does not say
  what happens when no element matches; by [contains(_:)] and [tryContains(where:)] it is false and
  a normal end, and `contains_where_no_match` records it.
- The output is `Bool`; the failure is the upstream's. `init(upstream:predicate:)`, `upstream`,
  `predicate`.

`tryContains(where:)` [tryContains(where:)], `Publishers.TryContainsWhere` [TryContainsWhere]
- As `contains(where:)`, with a closure that can throw: true and a normal end at the first element
  accepted, false and a normal end when the upstream finishes without one, and a failure with the
  error thrown when the closure throws. In the example the closure throws for the first element,
  which is odd, and the sink receives the failure.
- The failure type is `Error`. Initializer and properties as for `ContainsWhere`.

`allSatisfy(_:)` [allSatisfy(_:)], `Publishers.AllSatisfy` [AllSatisfy]
- Runs the closure for each element. When it answers false, publishes false and finishes; the
  description of the parameter adds that the upstream is cancelled then. When the upstream finishes
  normally, publishes true and finishes. At most one value is published. In the example four
  integers inside a range deliver true.
- For any request of more than nothing the operator asks the upstream for an unlimited number. The
  simulator makes that request before any request of the subscriber, as soon as the subscriber has
  the subscription (`all_satisfy_without_demand`).
- The output is `Bool`; the failure is the upstream's. `init(upstream:predicate:)`, `upstream`,
  `predicate`.

`tryAllSatisfy(_:)` [tryAllSatisfy(_:)], `Publishers.TryAllSatisfy` [TryAllSatisfy]
- As `allSatisfy`, with a closure that can throw; when it throws, the publisher cancels the upstream
  and fails with the error thrown. In the example the closure throws for the last element, a zero,
  and the sink receives the failure.
- The same statement about the unlimited request, contradicted in the same way
  (`try_all_satisfy_without_demand`). The failure type is `Error`. Initializer and properties as for
  `AllSatisfy`.

Probes of documented statements (their headers start with "Documented"): `collect_values`,
`collect_upstream_failure`, `collect_demand_in_steps`, `collect_without_demand`,
`collect_count_values`, `collect_count_upstream_failure`, `collect_count_demand_in_steps`,
`collect_count_full_array_then_failure`, `ignore_output_values`, `ignore_output_upstream_failure`,
`reduce_values`, `reduce_upstream_failure`, `try_reduce_values`, `try_reduce_no_throw`,
`try_reduce_upstream_failure`, `count_values`, `count_upstream_failure`, `min_values`,
`min_upstream_failure`, `min_demand_in_steps`, `max_values`, `max_upstream_failure`,
`max_demand_in_steps`, `min_by_values`, `min_by_upstream_failure`, `min_by_demand_in_steps`,
`max_by_values`, `max_by_upstream_failure`, `max_by_demand_in_steps`, `max_by_descending_closure`,
`try_min_values`, `try_min_no_throw`, `try_min_upstream_failure`, `try_min_demand_in_steps`,
`try_max_values`, `try_max_no_throw`, `try_max_upstream_failure`, `try_max_demand_in_steps`,
`contains_values`, `contains_no_match`, `contains_upstream_failure`, `contains_where_values`,
`contains_where_no_match`, `contains_where_upstream_failure`, `try_contains_where_values`,
`try_contains_where_match`, `try_contains_where_no_throw`, `try_contains_where_upstream_failure`,
`all_satisfy_values`, `all_satisfy_no_match`, `all_satisfy_upstream_failure`,
`all_satisfy_demand_in_steps`, `try_all_satisfy_values`, `try_all_satisfy_match`,
`try_all_satisfy_no_throw`, `try_all_satisfy_upstream_failure`, `try_all_satisfy_demand_in_steps`,
`prop_Collect_upstream`, `prop_Collect_upstream_boundary`,
`prop_Collect_upstream_subscribed_directly`, `collect_equal_same`,
`collect_equal_different_upstream`, `collect_equal_made_by_init`, `prop_CollectByCount_upstream`,
`prop_CollectByCount_upstream_boundary`, `prop_CollectByCount_upstream_subscribed_directly`,
`prop_CollectByCount_count`, `prop_CollectByCount_count_boundary`,
`prop_CollectByCount_count_from_init`, `collect_count_equal_same`,
`collect_count_equal_different_upstream`, `collect_count_equal_made_by_init`,
`collect_count_equal_different_count`, `prop_IgnoreOutput_upstream`,
`prop_IgnoreOutput_upstream_boundary`, `prop_IgnoreOutput_upstream_subscribed_directly`,
`ignore_output_equal_same`, `ignore_output_equal_different_upstream`,
`ignore_output_equal_made_by_init`, `prop_Reduce_upstream`, `prop_Reduce_upstream_boundary`,
`prop_Reduce_upstream_subscribed_directly`, `prop_Reduce_initial`, `prop_Reduce_initial_boundary`,
`prop_Reduce_initial_from_init`, `prop_Reduce_nextPartialResult`,
`prop_Reduce_nextPartialResult_boundary`, `prop_Reduce_nextPartialResult_from_init`,
`prop_TryReduce_upstream`, `prop_TryReduce_upstream_boundary`,
`prop_TryReduce_upstream_subscribed_directly`, `prop_TryReduce_initial`,
`prop_TryReduce_initial_boundary`, `prop_TryReduce_initial_from_init`,
`prop_TryReduce_nextPartialResult`, `prop_TryReduce_nextPartialResult_boundary`,
`prop_TryReduce_nextPartialResult_from_init`, `prop_Count_upstream`, `prop_Count_upstream_boundary`,
`prop_Count_upstream_subscribed_directly`, `count_equal_same`, `count_equal_different_upstream`,
`count_equal_made_by_init`, `prop_Comparison_upstream`, `prop_Comparison_upstream_boundary`,
`prop_Comparison_upstream_subscribed_directly`, `prop_Comparison_areInIncreasingOrder`,
`prop_Comparison_areInIncreasingOrder_boundary`, `prop_Comparison_areInIncreasingOrder_from_init`,
`prop_TryComparison_upstream`, `prop_TryComparison_upstream_boundary`,
`prop_TryComparison_upstream_subscribed_directly`, `prop_TryComparison_areInIncreasingOrder`,
`prop_TryComparison_areInIncreasingOrder_boundary`,
`prop_TryComparison_areInIncreasingOrder_from_init`, `prop_Contains_upstream`,
`prop_Contains_upstream_boundary`, `prop_Contains_upstream_subscribed_directly`,
`prop_Contains_output`, `prop_Contains_output_boundary`, `prop_Contains_output_from_init`,
`contains_equal_same`, `contains_equal_different_upstream`, `contains_equal_made_by_init`,
`contains_equal_different_output`, `prop_ContainsWhere_upstream`,
`prop_ContainsWhere_upstream_boundary`, `prop_ContainsWhere_upstream_subscribed_directly`,
`prop_ContainsWhere_predicate`, `prop_ContainsWhere_predicate_boundary`,
`prop_ContainsWhere_predicate_from_init`, `prop_TryContainsWhere_upstream`,
`prop_TryContainsWhere_upstream_boundary`, `prop_TryContainsWhere_upstream_subscribed_directly`,
`prop_TryContainsWhere_predicate`, `prop_TryContainsWhere_predicate_boundary`,
`prop_TryContainsWhere_predicate_from_init`, `prop_AllSatisfy_upstream`,
`prop_AllSatisfy_upstream_boundary`, `prop_AllSatisfy_upstream_subscribed_directly`,
`prop_AllSatisfy_predicate`, `prop_AllSatisfy_predicate_boundary`,
`prop_AllSatisfy_predicate_from_init`, `prop_TryAllSatisfy_upstream`,
`prop_TryAllSatisfy_upstream_boundary`, `prop_TryAllSatisfy_upstream_subscribed_directly`,
`prop_TryAllSatisfy_predicate`, `prop_TryAllSatisfy_predicate_boundary`,
`prop_TryAllSatisfy_predicate_from_init`. Those whose header goes on with "and, unspecified" also
record what the pages leave open and are listed again below.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs when it is
subscribed to, what its subscription is asked for, and what demand each element it sends hands back,
and from a subscriber written in the probe, which logs every call. The inputs are chosen so that the
open answers differ in the log: a request that is passed on, replaced by an unlimited one, or
dropped shows as a line of the upstream's subscription or its absence; a value that waits for demand
shows in the record taken before the request and not only in the one after it; a cancel shows as a
line; an order of closure, value, and end shows as the order of the lines; the operands of a
comparison show in the line the comparison logs. The elements are sent out of order (the least last
and the greatest in the middle) so that least, greatest, first, and last differ. `min()` and `max()`
are driven with an element type of the probe whose `<` and `==` log their operands and which carries
a mark that the comparison ignores, so that two elements that compare as equal can be told apart;
`contains(_:)` with one whose `==` logs its operands; the closures of `reduce` and `tryReduce` are
not commutative, so that the order of their arguments shows in the result. Each item names the
public probe whose golden settles it; "and a holdout probe" marks the items whose probe has a
sibling in the holdout.

The pages say which value comes out and when, that the `try` forms fail with the error thrown, and,
for some operators, one sentence about the request made upstream. Everything else about demand (what
is asked before a request, what a second request does, whether a value waits for demand),
cancellation, what is handed back for an element, what is subscribed to the upstream, the
subscriptions, what happens after a completion, ties between equal elements, and what keeps a
subscriber alive is open.

`Publisher.collect()`
- What collect() asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `collect_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`collect_values`).
- What a subscriber of collect() receives when the upstream finishes without an element: a value and
  the end, or the end alone: `collect_empty`.
  Observed: an empty array and then the end (`collect_empty`).
- What collect() does with an element sent after the failure: `collect_upstream_failure` and a
  holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`collect_upstream_failure`).
- Whether collect() asks for it when it is subscribed to or at the first request of its subscriber,
  and what collect() passes upstream for the requests that follow: `collect_demand_in_steps` and a
  holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`collect_demand_in_steps`).
- What collect() asks the upstream for before the request of its subscriber, and whether the end
  arrives with the array or before it: `collect_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`collect_without_demand`).
- Whether collect() passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `collect_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`collect_request_after_result`).
- Whether collect() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end:
  `collect_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`collect_cancel`).
- What collect() passes upstream for a second cancel() and for a request after cancel():
  `collect_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`collect_cancel_twice`).
- What collect() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `collect_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`collect_after_completion`).
- Whether the subscription a subscriber of collect() receives is the one the upstream handed over or
  an object of the operator, and its text: `collect_subscription_identity`.
  Observed: an object of the operator, whose text is `Collect` (`collect_subscription_identity`).
- Whether the subscription a subscriber of collect() receives has a text, a mirror, and a playground
  description of its own: `collect_subscription_describable`.
  Observed: it has all three (`collect_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect() receives: `collect_subscription_mirror`.
  Observed: the labels are `count` alone, and the display style is nil
  (`collect_subscription_mirror`).
- The playground description of the subscription a subscriber of collect() receives:
  `collect_subscription_playground`.
  Observed: the string `Collect` (`collect_subscription_playground`).
- Whether collect() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `collect_inner_identity`.
  Observed: an object of its own, whose text is `Collect` (`collect_inner_identity`).
- Whether what collect() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_inner_describable`.
  Observed: it has all three and is a subscription (`collect_inner_describable`).
- The labels of the children and the display style of the mirror of what collect() subscribes to the
  upstream: `collect_inner_mirror`.
  Observed: the labels are `count` alone, and the display style is nil (`collect_inner_mirror`).
- The playground description of what collect() subscribes to the upstream:
  `collect_inner_playground`.
  Observed: the string `Collect` (`collect_inner_playground`).
- Whether a subscriber of collect() receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `collect_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`collect_late_subscription`).
- What collect() does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `collect_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`collect_second_subscription`).
- What the publisher collect() returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `collect_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`collect_stored`).
- What two sinks on one publisher made by collect() over a PassthroughSubject receive: whether each
  gets a value of its own: `collect_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`collect_subject_two_sinks`).
- What a subscriber of collect() over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request:
  `collect_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`collect_sequence_demand`).
- Whether collect() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `collect_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`collect_releases_on_finish`).
- Whether collect() lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`collect_releases_on_cancel`).

`Publisher.collect(_:)`
- What collect(_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `collect_count_values` and a holdout
  probe.
  Observed: it passes each request upstream multiplied by the count, publishes an array as soon as
  it is full, hands back none for an element that does not fill one, and at a normal end publishes
  the partial array and then the end (`collect_count_values`).
- What a subscriber of collect(_:) receives when the upstream finishes without an element: a value
  and the end, or the end alone: `collect_count_empty`.
  Observed: the end alone (`collect_count_empty`).
- What collect(_:) does with an element sent after the failure: `collect_count_upstream_failure` and
  a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (the elements gathered are dropped too) (`collect_count_upstream_failure`).
- What collect(_:) asks the upstream for at an unlimited request after two limited ones:
  `collect_count_demand_in_steps` and a holdout probe.
  Observed: each request goes upstream multiplied by the count: with a count of 2, max 2 and max 1
  become max 4 and max 2, and unlimited stays unlimited (`collect_count_demand_in_steps`).
- What collect(_:) asks the upstream for before its subscriber requested anything, whether it takes
  in the elements the upstream sends meanwhile, and whether its subscriber receives the value and
  the end when the upstream finishes before a request or only at the request that follows:
  `collect_count_without_demand` and a holdout probe.
  Observed: it asks the upstream for nothing before a request, yet takes in the elements,
  publishes a full array and the end without waiting for demand; the later request adds nothing
  (`collect_count_without_demand`).
- Whether collect(_:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `collect_count_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing
  (`collect_count_request_after_result`).
- Whether collect(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `collect_count_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once and the elements gathered are dropped; later elements
  get none back and are dropped, but the upstream's end is still passed on, with no array
  (`collect_count_cancel`).
- What collect(_:) passes upstream for a second cancel() and for a request after cancel():
  `collect_count_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`collect_count_cancel_twice`).
- What collect(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `collect_count_after_completion` and a holdout probe.
  Observed: the element gets none back and is dropped, but the second end is passed on again
  (`collect_count_after_completion`).
- Whether the subscription a subscriber of collect(_:) receives is the one the upstream handed over
  or an object of the operator, and its text: `collect_count_subscription_identity`.
  Observed: an object of the operator, whose text is `CollectByCount`
  (`collect_count_subscription_identity`).
- Whether the subscription a subscriber of collect(_:) receives has a text, a mirror, and a
  playground description of its own: `collect_count_subscription_describable`.
  Observed: it has all three (`collect_count_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect(_:) receives: `collect_count_subscription_mirror`.
  Observed: the labels are `downstream`, `upstreamSubscription`, `buffer`, `count`, and the
  display style is nil (`collect_count_subscription_mirror`).
- The playground description of the subscription a subscriber of collect(_:) receives:
  `collect_count_subscription_playground`.
  Observed: the string `CollectByCount` (`collect_count_subscription_playground`).
- Whether collect(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `collect_count_inner_identity`.
  Observed: an object of its own, whose text is `CollectByCount` (`collect_count_inner_identity`).
- Whether what collect(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_count_inner_describable`.
  Observed: it has all three and is a subscription (`collect_count_inner_describable`).
- The labels of the children and the display style of the mirror of what collect(_:) subscribes to
  the upstream: `collect_count_inner_mirror`.
  Observed: the labels are `downstream`, `upstreamSubscription`, `buffer`, `count`, and the
  display style is nil (`collect_count_inner_mirror`).
- The playground description of what collect(_:) subscribes to the upstream:
  `collect_count_inner_playground`.
  Observed: the string `CollectByCount` (`collect_count_inner_playground`).
- Whether a subscriber of collect(_:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `collect_count_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`collect_count_late_subscription`).
- What collect(_:) does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `collect_count_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`collect_count_second_subscription`).
- What the publisher collect(_:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `collect_count_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`collect_count_stored`).
- What two sinks on one publisher made by collect(_:) over a PassthroughSubject receive: whether
  each gets a value of its own: `collect_count_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`collect_count_subject_two_sinks`).
- What a subscriber of collect(_:) over a sequence publisher receives for a demand of one and then
  an unlimited one: whether the value and the end arrive with the first request:
  `collect_count_sequence_demand`.
  Observed: the request of one delivers one full array; the unlimited one delivers the partial
  array and the end (`collect_count_sequence_demand`).
- Whether collect(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `collect_count_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`collect_count_releases_on_finish`).
- Whether collect(_:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_count_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`collect_count_releases_on_cancel`).
- Whether a subscriber of collect(_:) receives an empty array at the end when the upstream finishes
  right after a full array: `collect_count_exact_multiple` and a holdout probe.
  Observed: two full arrays, each as soon as it is full, and then the end alone
  (`collect_count_exact_multiple`).
- What collect(_:) does with the demand its subscriber returns from receive(_:) for an array:
  whether it asks the upstream for the count times that demand, hands it back, or drops it, and
  whether a later array arrives: `collect_count_returned_demand` and a holdout probe.
  Observed: for an element that fills an array it hands back what its subscriber handed back times
  the count; for the others none (`collect_count_returned_demand`).
- What a subscriber of collect(_:) with a count of one receives: an array for every element, and
  what the upstream is handed back each time: `collect_count_count_one`.
  Observed: each element is published as an array of one as it arrives
  (`collect_count_count_one`).

`Publisher.ignoreOutput()`
- What ignoreOutput() asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `ignore_output_values` and a holdout
  probe.
  Observed: it hands the upstream's own subscription to its subscriber and then asks it for an
  unlimited demand itself, hands back none for every element, and passes the end on
  (`ignore_output_values`).
- What a subscriber of ignoreOutput() receives when the upstream finishes without an element: a
  value and the end, or the end alone: `ignore_output_empty`.
  Observed: the end alone (`ignore_output_empty`).
- What ignoreOutput() does with an element sent after the failure: `ignore_output_upstream_failure`
  and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`ignore_output_upstream_failure`).
- What ignoreOutput() asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `ignore_output_demand_in_steps` and a holdout probe.
  Observed: the requests reach the upstream's own subscription unchanged; the operator's own
  unlimited request follows the first one of its subscriber (`ignore_output_demand_in_steps`).
- What ignoreOutput() asks the upstream for before its subscriber requested anything, whether it
  takes in the elements the upstream sends meanwhile, and whether its subscriber receives the value
  and the end when the upstream finishes before a request or only at the request that follows:
  `ignore_output_without_demand` and a holdout probe.
  Observed: the operator's own unlimited request is made at once, the end is passed on without
  waiting, and the later request goes to the upstream's subscription
  (`ignore_output_without_demand`).
- Whether ignoreOutput() passes a request and a cancel() upstream after the upstream finished and
  its subscriber received the end: `ignore_output_request_after_result` and a holdout probe.
  Observed: both reach the upstream, since the subscriber holds the upstream's own subscription
  (`ignore_output_request_after_result`).
- Whether ignoreOutput() passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `ignore_output_cancel` and a holdout probe.
  Observed: cancel() goes to the upstream directly; later elements get none back and the
  upstream's end is still passed on (`ignore_output_cancel`).
- What ignoreOutput() passes upstream for a second cancel() and for a request after cancel():
  `ignore_output_cancel_twice`.
  Observed: both cancel() calls and the request reach the upstream's subscription
  (`ignore_output_cancel_twice`).
- What ignoreOutput() does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `ignore_output_after_completion` and a holdout probe.
  Observed: the element gets none back, and the second end is passed on again
  (`ignore_output_after_completion`).
- Whether the subscription a subscriber of ignoreOutput() receives is the one the upstream handed
  over or an object of the operator, and its text: `ignore_output_subscription_identity`.
  Observed: the upstream's own subscription, whose text here is the probe's `Link`
  (`ignore_output_subscription_identity`).
- Whether the subscription a subscriber of ignoreOutput() receives has a text, a mirror, and a
  playground description of its own: `ignore_output_subscription_describable`.
  Observed: it is the upstream's own subscription, which here has a text and neither of the others
  (`ignore_output_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  ignoreOutput() receives: `ignore_output_subscription_mirror`.
  Observed: there is no mirror of the operator, since the subscription is the upstream's own
  (`ignore_output_subscription_mirror`).
- The playground description of the subscription a subscriber of ignoreOutput() receives:
  `ignore_output_subscription_playground`.
  Observed: none, since the subscription is the upstream's own
  (`ignore_output_subscription_playground`).
- Whether ignoreOutput() subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `ignore_output_inner_identity`.
  Observed: an object of its own, whose text is `IgnoreOutput` (`ignore_output_inner_identity`).
- Whether what ignoreOutput() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `ignore_output_inner_describable`.
  Observed: it has all three and is not a subscription (`ignore_output_inner_describable`).
- The labels of the children and the display style of the mirror of what ignoreOutput() subscribes
  to the upstream: `ignore_output_inner_mirror`.
  Observed: the mirror has no children, and the display style is nil
  (`ignore_output_inner_mirror`).
- The playground description of what ignoreOutput() subscribes to the upstream:
  `ignore_output_inner_playground`.
  Observed: the string `IgnoreOutput` (`ignore_output_inner_playground`).
- Whether a subscriber of ignoreOutput() receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `ignore_output_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`ignore_output_late_subscription`).
- What ignoreOutput() does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, requests from it, or ignores it: `ignore_output_second_subscription`.
  Observed: it passes the second one on to its subscriber as well, and both the subscriber and the
  operator ask it for an unlimited demand (`ignore_output_second_subscription`).
- What the publisher ignoreOutput() returns holds, and that the upstream is not subscribed to before
  a subscriber arrives: `ignore_output_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`ignore_output_stored`).
- What two sinks on one publisher made by ignoreOutput() over a PassthroughSubject receive: whether
  each gets a value of its own: `ignore_output_subject_two_sinks`.
  Observed: each sink receives the end of its own, and no value
  (`ignore_output_subject_two_sinks`).
- What a subscriber of ignoreOutput() over a sequence publisher receives for a demand of one and
  then an unlimited one: whether the value and the end arrive with the first request:
  `ignore_output_sequence_demand`.
  Observed: the end arrives with the first request (`ignore_output_sequence_demand`).
- Whether ignoreOutput() lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `ignore_output_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`ignore_output_releases_on_finish`).
- Whether ignoreOutput() lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `ignore_output_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`ignore_output_releases_on_cancel`).

`Publisher.reduce(_:_:)`
- What reduce(_:_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, when its closure runs and with which arguments, and in which order the value and the end
  arrive: `reduce_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`reduce_values`).
- What a subscriber of reduce(_:_:) receives when the upstream finishes without an element: a value
  and the end, or the end alone: `reduce_empty`.
  Observed: the initial result and then the end (`reduce_empty`).
- What reduce(_:_:) does with an element sent after the failure: `reduce_upstream_failure` and a
  holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`reduce_upstream_failure`).
- What reduce(_:_:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `reduce_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`reduce_demand_in_steps`).
- What reduce(_:_:) asks the upstream for before its subscriber requested anything, whether it takes
  in the elements the upstream sends meanwhile, and whether its subscriber receives the value and
  the end when the upstream finishes before a request or only at the request that follows:
  `reduce_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`reduce_without_demand`).
- Whether reduce(_:_:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `reduce_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`reduce_request_after_result`).
- Whether reduce(_:_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `reduce_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`reduce_cancel`).
- What reduce(_:_:) passes upstream for a second cancel() and for a request after cancel():
  `reduce_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`reduce_cancel_twice`).
- What reduce(_:_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `reduce_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`reduce_after_completion`).
- Whether the subscription a subscriber of reduce(_:_:) receives is the one the upstream handed over
  or an object of the operator, and its text: `reduce_subscription_identity`.
  Observed: an object of the operator, whose text is `Reduce` (`reduce_subscription_identity`).
- Whether the subscription a subscriber of reduce(_:_:) receives has a text, a mirror, and a
  playground description of its own: `reduce_subscription_describable`.
  Observed: it has all three (`reduce_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  reduce(_:_:) receives: `reduce_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`reduce_subscription_mirror`).
- The playground description of the subscription a subscriber of reduce(_:_:) receives:
  `reduce_subscription_playground`.
  Observed: the string `Reduce` (`reduce_subscription_playground`).
- Whether reduce(_:_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `reduce_inner_identity`.
  Observed: an object of its own, whose text is `Reduce` (`reduce_inner_identity`).
- Whether what reduce(_:_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `reduce_inner_describable`.
  Observed: it has all three and is a subscription (`reduce_inner_describable`).
- The labels of the children and the display style of the mirror of what reduce(_:_:) subscribes to
  the upstream: `reduce_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`reduce_inner_mirror`).
- The playground description of what reduce(_:_:) subscribes to the upstream:
  `reduce_inner_playground`.
  Observed: the string `Reduce` (`reduce_inner_playground`).
- Whether a subscriber of reduce(_:_:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `reduce_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`reduce_late_subscription`).
- What reduce(_:_:) does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, requests from it, or ignores it: `reduce_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`reduce_second_subscription`).
- What the publisher reduce(_:_:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `reduce_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`reduce_stored`).
- What two sinks on one publisher made by reduce(_:_:) over a PassthroughSubject receive: whether
  each gets a value of its own, and how often the closure runs for each element:
  `reduce_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`reduce_subject_two_sinks`).
- What a subscriber of reduce(_:_:) over a sequence publisher receives for a demand of one and then
  an unlimited one: whether the value and the end arrive with the first request:
  `reduce_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`reduce_sequence_demand`).
- Whether reduce(_:_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `reduce_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`reduce_releases_on_finish`).
- Whether reduce(_:_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `reduce_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`reduce_releases_on_cancel`).

`Publisher.tryReduce(_:_:)`
- Whether tryReduce(_:_:) cancels the upstream when its closure throws, what tryReduce(_:_:) hands
  back for each element, when its closure runs and with which arguments, and what it does with the
  element and the completion the upstream sends afterwards: `try_reduce_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; when the closure throws it cancels the
  upstream and then fails at once with the error; later elements get none back and the upstream's
  end is not passed on (`try_reduce_values`).
- What tryReduce(_:_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, when its closure runs and with which arguments, and in which order the value and the end
  arrive: `try_reduce_no_throw`.
  Observed: the same as the operator without `try`: the value and then the end
  (`try_reduce_no_throw`).
- What a subscriber of tryReduce(_:_:) receives when the upstream finishes without an element: a
  value and the end, or the end alone: `try_reduce_empty`.
  Observed: the initial result and then the end (`try_reduce_empty`).
- What tryReduce(_:_:) does with an element sent after the failure: `try_reduce_upstream_failure`
  and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`try_reduce_upstream_failure`).
- What tryReduce(_:_:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `try_reduce_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`try_reduce_demand_in_steps`).
- What tryReduce(_:_:) asks the upstream for before its subscriber requested anything, whether it
  takes in the elements the upstream sends meanwhile, and whether its subscriber receives the value
  and the end when the upstream finishes before a request or only at the request that follows:
  `try_reduce_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`try_reduce_without_demand`).
- Whether tryReduce(_:_:) passes a request and a cancel() upstream after the upstream finished and
  its subscriber received the end: `try_reduce_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`try_reduce_request_after_result`).
- Whether tryReduce(_:_:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `try_reduce_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`try_reduce_cancel`).
- What tryReduce(_:_:) passes upstream for a second cancel() and for a request after cancel():
  `try_reduce_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`try_reduce_cancel_twice`).
- What tryReduce(_:_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `try_reduce_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`try_reduce_after_completion`).
- Whether the subscription a subscriber of tryReduce(_:_:) receives is the one the upstream handed
  over or an object of the operator, and its text: `try_reduce_subscription_identity`.
  Observed: an object of the operator, whose text is `TryReduce`
  (`try_reduce_subscription_identity`).
- Whether the subscription a subscriber of tryReduce(_:_:) receives has a text, a mirror, and a
  playground description of its own: `try_reduce_subscription_describable`.
  Observed: it has all three (`try_reduce_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryReduce(_:_:) receives: `try_reduce_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_reduce_subscription_mirror`).
- The playground description of the subscription a subscriber of tryReduce(_:_:) receives:
  `try_reduce_subscription_playground`.
  Observed: the string `TryReduce` (`try_reduce_subscription_playground`).
- Whether tryReduce(_:_:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_reduce_inner_identity`.
  Observed: an object of its own, whose text is `TryReduce` (`try_reduce_inner_identity`).
- Whether what tryReduce(_:_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_reduce_inner_describable`.
  Observed: it has all three and is a subscription (`try_reduce_inner_describable`).
- The labels of the children and the display style of the mirror of what tryReduce(_:_:) subscribes
  to the upstream: `try_reduce_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_reduce_inner_mirror`).
- The playground description of what tryReduce(_:_:) subscribes to the upstream:
  `try_reduce_inner_playground`.
  Observed: the string `TryReduce` (`try_reduce_inner_playground`).
- Whether a subscriber of tryReduce(_:_:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does: whether it counts toward
  the value published at the end: `try_reduce_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`try_reduce_late_subscription`).
- What tryReduce(_:_:) does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, requests from it, or ignores it: `try_reduce_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`try_reduce_second_subscription`).
- What the publisher tryReduce(_:_:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `try_reduce_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`try_reduce_stored`).
- What two sinks on one publisher made by tryReduce(_:_:) over a PassthroughSubject receive: whether
  each gets a value of its own, and how often the closure runs for each element:
  `try_reduce_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`try_reduce_subject_two_sinks`).
- What a subscriber of tryReduce(_:_:) over a sequence publisher receives for a demand of one and
  then an unlimited one: whether the value and the end arrive with the first request:
  `try_reduce_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`try_reduce_sequence_demand`).
- Whether tryReduce(_:_:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_reduce_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`try_reduce_releases_on_finish`).
- Whether tryReduce(_:_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_reduce_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`try_reduce_releases_on_cancel`).
- Whether tryReduce(_:_:) passes a request and a cancel() upstream after its closure threw:
  `try_reduce_throws_then_request` and a holdout probe.
  Observed: the upstream is cancelled and the failure arrives at once; the request and the
  cancel() that follow add nothing (`try_reduce_throws_then_request`).
- Whether a subscriber of tryReduce(_:_:) that requested nothing receives the failure at once when
  the closure throws, or only at its next request, and whether the upstream is cancelled meanwhile:
  `try_reduce_throws_without_demand`.
  Observed: the upstream is cancelled and the failure arrives at once, without waiting for a
  request (`try_reduce_throws_without_demand`).
- Whether tryReduce(_:_:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_reduce_upstream_error_identity` and a holdout probe.
  Observed: the upstream's error arrives unchanged, as the same value of its own type
  (`try_reduce_upstream_error_identity`).

`Publisher.count()`
- What count() asks the upstream for when it is subscribed to, what it hands back for each element,
  and in which order the value and the end arrive: `count_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`count_values`).
- What a subscriber of count() receives when the upstream finishes without an element: a value and
  the end, or the end alone: `count_empty`.
  Observed: 0 and then the end (`count_empty`).
- What count() does with an element sent after the failure: `count_upstream_failure` and a holdout
  probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`count_upstream_failure`).
- What count() asks the upstream for when its subscriber requests a number, then another number,
  then an unlimited number: each request passed on, one unlimited request at the first, or nothing
  after the first: `count_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`count_demand_in_steps`).
- What count() asks the upstream for before its subscriber requested anything, whether it takes in
  the elements the upstream sends meanwhile, and whether its subscriber receives the value and the
  end when the upstream finishes before a request or only at the request that follows:
  `count_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`count_without_demand`).
- Whether count() passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `count_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`count_request_after_result`).
- Whether count() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end: `count_cancel`
  and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`count_cancel`).
- What count() passes upstream for a second cancel() and for a request after cancel():
  `count_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`count_cancel_twice`).
- What count() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `count_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`count_after_completion`).
- Whether the subscription a subscriber of count() receives is the one the upstream handed over or
  an object of the operator, and its text: `count_subscription_identity`.
  Observed: an object of the operator, whose text is `Count` (`count_subscription_identity`).
- Whether the subscription a subscriber of count() receives has a text, a mirror, and a playground
  description of its own: `count_subscription_describable`.
  Observed: it has all three (`count_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  count() receives: `count_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`count_subscription_mirror`).
- The playground description of the subscription a subscriber of count() receives:
  `count_subscription_playground`.
  Observed: the string `Count` (`count_subscription_playground`).
- Whether count() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `count_inner_identity`.
  Observed: an object of its own, whose text is `Count` (`count_inner_identity`).
- Whether what count() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `count_inner_describable`.
  Observed: it has all three and is a subscription (`count_inner_describable`).
- The labels of the children and the display style of the mirror of what count() subscribes to the
  upstream: `count_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`count_inner_mirror`).
- The playground description of what count() subscribes to the upstream: `count_inner_playground`.
  Observed: the string `Count` (`count_inner_playground`).
- Whether a subscriber of count() receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `count_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`count_late_subscription`).
- What count() does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `count_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`count_second_subscription`).
- What the publisher count() returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `count_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`count_stored`).
- What two sinks on one publisher made by count() over a PassthroughSubject receive: whether each
  gets a value of its own: `count_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`count_subject_two_sinks`).
- What a subscriber of count() over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request:
  `count_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`count_sequence_demand`).
- Whether count() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `count_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`count_releases_on_finish`).
- Whether count() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `count_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`count_releases_on_cancel`).

`Publisher.min()`
- What min() asks the upstream for when it is subscribed to, what it hands back for each element,
  which comparisons of the elements it makes and with which operands, and in which order the value
  and the end arrive: `min_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`min_values`).
- What a subscriber of min() receives when the upstream finishes without an element: a value and the
  end, or the end alone: `min_empty`.
  Observed: the end alone, with no value (`min_empty`).
- What min() does with an element sent after the failure: `min_upstream_failure` and a holdout
  probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`min_upstream_failure`).
- What min() passes upstream for the two requests that follow the first: `min_demand_in_steps` and a
  holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`min_demand_in_steps`).
- What min() asks the upstream for before its subscriber requested anything, whether it takes in the
  elements the upstream sends meanwhile, and whether its subscriber receives the value and the end
  when the upstream finishes before a request or only at the request that follows:
  `min_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`min_without_demand`).
- Whether min() passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `min_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`min_request_after_result`).
- Whether min() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end: `min_cancel`
  and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`min_cancel`).
- What min() passes upstream for a second cancel() and for a request after cancel():
  `min_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`min_cancel_twice`).
- What min() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `min_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`min_after_completion`).
- Whether the subscription a subscriber of min() receives is the one the upstream handed over or an
  object of the operator, and its text: `min_subscription_identity`.
  Observed: an object of the operator, whose text is `Comparison` (`min_subscription_identity`).
- Whether the subscription a subscriber of min() receives has a text, a mirror, and a playground
  description of its own: `min_subscription_describable`.
  Observed: it has all three (`min_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min() receives: `min_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`min_subscription_mirror`).
- The playground description of the subscription a subscriber of min() receives:
  `min_subscription_playground`.
  Observed: the string `Comparison` (`min_subscription_playground`).
- Whether min() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `min_inner_identity`.
  Observed: an object of its own, whose text is `Comparison` (`min_inner_identity`).
- Whether what min() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `min_inner_describable`.
  Observed: it has all three and is a subscription (`min_inner_describable`).
- The labels of the children and the display style of the mirror of what min() subscribes to the
  upstream: `min_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`min_inner_mirror`).
- The playground description of what min() subscribes to the upstream: `min_inner_playground`.
  Observed: the string `Comparison` (`min_inner_playground`).
- Whether a subscriber of min() receives a subscription before the upstream hands one over, and what
  happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `min_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`min_late_subscription`).
- What min() does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `min_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`min_second_subscription`).
- Which closure the publisher min() returns holds as areInIncreasingOrder: what it answers for an
  ascending pair, a descending pair, and an equal pair, and which comparison of the elements it
  makes with which operands; and that the upstream is not subscribed to before a subscriber arrives:
  `min_stored`.
  Observed: the upstream and a closure that answers `a < b`; nothing is subscribed (`min_stored`).
- What two sinks on one publisher made by min() over a PassthroughSubject receive: whether each gets
  a value of its own: `min_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`min_subject_two_sinks`).
- What a subscriber of min() over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request: `min_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`min_sequence_demand`).
- Whether min() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`min_releases_on_finish`).
- Whether min() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `min_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`min_releases_on_cancel`).
- Which of two elements that compare as equal a subscriber of min() receives, the earlier or the
  later, and in which order the operands of each comparison are given: the element held first or the
  new one first: `min_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the new element
  first and the kept one second, and a true answer replaces the kept one (`min_equal_elements`).
- Whether min() makes a comparison when the upstream sends one element only, and what its subscriber
  receives: `min_single_element`.
  Observed: the element and the end, without a call of the closure (`min_single_element`).

`Publisher.max()`
- What max() asks the upstream for when it is subscribed to, what it hands back for each element,
  which comparisons of the elements it makes and with which operands, and in which order the value
  and the end arrive: `max_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`max_values`).
- What a subscriber of max() receives when the upstream finishes without an element: a value and the
  end, or the end alone: `max_empty`.
  Observed: the end alone, with no value (`max_empty`).
- What max() does with an element sent after the failure: `max_upstream_failure` and a holdout
  probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`max_upstream_failure`).
- What max() passes upstream for the two requests that follow the first: `max_demand_in_steps` and a
  holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`max_demand_in_steps`).
- What max() asks the upstream for before its subscriber requested anything, whether it takes in the
  elements the upstream sends meanwhile, and whether its subscriber receives the value and the end
  when the upstream finishes before a request or only at the request that follows:
  `max_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`max_without_demand`).
- Whether max() passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `max_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`max_request_after_result`).
- Whether max() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end: `max_cancel`
  and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`max_cancel`).
- What max() passes upstream for a second cancel() and for a request after cancel():
  `max_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`max_cancel_twice`).
- What max() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `max_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`max_after_completion`).
- Whether the subscription a subscriber of max() receives is the one the upstream handed over or an
  object of the operator, and its text: `max_subscription_identity`.
  Observed: an object of the operator, whose text is `Comparison` (`max_subscription_identity`).
- Whether the subscription a subscriber of max() receives has a text, a mirror, and a playground
  description of its own: `max_subscription_describable`.
  Observed: it has all three (`max_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max() receives: `max_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`max_subscription_mirror`).
- The playground description of the subscription a subscriber of max() receives:
  `max_subscription_playground`.
  Observed: the string `Comparison` (`max_subscription_playground`).
- Whether max() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `max_inner_identity`.
  Observed: an object of its own, whose text is `Comparison` (`max_inner_identity`).
- Whether what max() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `max_inner_describable`.
  Observed: it has all three and is a subscription (`max_inner_describable`).
- The labels of the children and the display style of the mirror of what max() subscribes to the
  upstream: `max_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`max_inner_mirror`).
- The playground description of what max() subscribes to the upstream: `max_inner_playground`.
  Observed: the string `Comparison` (`max_inner_playground`).
- Whether a subscriber of max() receives a subscription before the upstream hands one over, and what
  happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `max_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`max_late_subscription`).
- What max() does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `max_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`max_second_subscription`).
- Which closure the publisher max() returns holds as areInIncreasingOrder: what it answers for an
  ascending pair, a descending pair, and an equal pair, and which comparison of the elements it
  makes with which operands; and that the upstream is not subscribed to before a subscriber arrives:
  `max_stored`.
  Observed: the upstream and a closure that answers `b < a`; nothing is subscribed (`max_stored`).
- What two sinks on one publisher made by max() over a PassthroughSubject receive: whether each gets
  a value of its own: `max_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`max_subject_two_sinks`).
- What a subscriber of max() over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request: `max_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`max_sequence_demand`).
- Whether max() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`max_releases_on_finish`).
- Whether max() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `max_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`max_releases_on_cancel`).
- Which of two elements that compare as equal a subscriber of max() receives, the earlier or the
  later, and in which order the operands of each comparison are given: the element held first or the
  new one first: `max_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the kept element
  first and the new one second, and a true answer replaces the kept one (`max_equal_elements`).
- Whether max() makes a comparison when the upstream sends one element only, and what its subscriber
  receives: `max_single_element`.
  Observed: the element and the end, without a call of the closure (`max_single_element`).

`Publisher.min(by:)`
- What min(by:) asks the upstream for when it is subscribed to, what it hands back for each element,
  when its closure runs and with which arguments, and in which order the value and the end arrive:
  `min_by_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`min_by_values`).
- What a subscriber of min(by:) receives when the upstream finishes without an element: a value and
  the end, or the end alone: `min_by_empty`.
  Observed: the end alone, with no value (`min_by_empty`).
- What min(by:) does with an element sent after the failure: `min_by_upstream_failure` and a holdout
  probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`min_by_upstream_failure`).
- What min(by:) passes upstream for the two requests that follow the first: `min_by_demand_in_steps`
  and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`min_by_demand_in_steps`).
- What min(by:) asks the upstream for before its subscriber requested anything, whether it takes in
  the elements the upstream sends meanwhile, and whether its subscriber receives the value and the
  end when the upstream finishes before a request or only at the request that follows:
  `min_by_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`min_by_without_demand`).
- Whether min(by:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `min_by_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`min_by_request_after_result`).
- Whether min(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end:
  `min_by_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`min_by_cancel`).
- What min(by:) passes upstream for a second cancel() and for a request after cancel():
  `min_by_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`min_by_cancel_twice`).
- What min(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `min_by_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`min_by_after_completion`).
- Whether the subscription a subscriber of min(by:) receives is the one the upstream handed over or
  an object of the operator, and its text: `min_by_subscription_identity`.
  Observed: an object of the operator, whose text is `Comparison`
  (`min_by_subscription_identity`).
- Whether the subscription a subscriber of min(by:) receives has a text, a mirror, and a playground
  description of its own: `min_by_subscription_describable`.
  Observed: it has all three (`min_by_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min(by:) receives: `min_by_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`min_by_subscription_mirror`).
- The playground description of the subscription a subscriber of min(by:) receives:
  `min_by_subscription_playground`.
  Observed: the string `Comparison` (`min_by_subscription_playground`).
- Whether min(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `min_by_inner_identity`.
  Observed: an object of its own, whose text is `Comparison` (`min_by_inner_identity`).
- Whether what min(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `min_by_inner_describable`.
  Observed: it has all three and is a subscription (`min_by_inner_describable`).
- The labels of the children and the display style of the mirror of what min(by:) subscribes to the
  upstream: `min_by_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`min_by_inner_mirror`).
- The playground description of what min(by:) subscribes to the upstream: `min_by_inner_playground`.
  Observed: the string `Comparison` (`min_by_inner_playground`).
- Whether a subscriber of min(by:) receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `min_by_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`min_by_late_subscription`).
- What min(by:) does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `min_by_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`min_by_second_subscription`).
- What the publisher min(by:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `min_by_stored`.
  Observed: the upstream and the closure as given; nothing is subscribed (`min_by_stored`).
- What two sinks on one publisher made by min(by:) over a PassthroughSubject receive: whether each
  gets a value of its own, and how often the closure runs for each element:
  `min_by_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`min_by_subject_two_sinks`).
- What a subscriber of min(by:) over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request:
  `min_by_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`min_by_sequence_demand`).
- Whether min(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_by_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`min_by_releases_on_finish`).
- Whether min(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `min_by_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`min_by_releases_on_cancel`).
- Which of two elements that compare as equal a subscriber of min(by:) receives, the earlier or the
  later, and in which order the operands of each comparison are given: the element held first or the
  new one first: `min_by_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the new element
  first and the kept one second, and a true answer replaces the kept one
  (`min_by_equal_elements`).
- Whether min(by:) makes a comparison when the upstream sends one element only, and what its
  subscriber receives: `min_by_single_element`.
  Observed: the element and the end, without a call of the closure (`min_by_single_element`).

`Publisher.max(by:)`
- What max(by:) asks the upstream for when it is subscribed to, what it hands back for each element,
  when its closure runs and with which arguments, and in which order the value and the end arrive:
  `max_by_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; after the upstream finished it publishes the
  value and then the end (`max_by_values`).
- What a subscriber of max(by:) receives when the upstream finishes without an element: a value and
  the end, or the end alone: `max_by_empty`.
  Observed: the end alone, with no value (`max_by_empty`).
- What max(by:) does with an element sent after the failure: `max_by_upstream_failure` and a holdout
  probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`max_by_upstream_failure`).
- What max(by:) passes upstream for the two requests that follow the first: `max_by_demand_in_steps`
  and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`max_by_demand_in_steps`).
- What max(by:) asks the upstream for before its subscriber requested anything, whether it takes in
  the elements the upstream sends meanwhile, and whether its subscriber receives the value and the
  end when the upstream finishes before a request or only at the request that follows:
  `max_by_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`max_by_without_demand`).
- Whether max(by:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `max_by_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`max_by_request_after_result`).
- Whether max(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its subscriber still receives a value or an end:
  `max_by_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`max_by_cancel`).
- What max(by:) passes upstream for a second cancel() and for a request after cancel():
  `max_by_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`max_by_cancel_twice`).
- What max(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second value or a second end: `max_by_after_completion` and a
  holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`max_by_after_completion`).
- Whether the subscription a subscriber of max(by:) receives is the one the upstream handed over or
  an object of the operator, and its text: `max_by_subscription_identity`.
  Observed: an object of the operator, whose text is `Comparison`
  (`max_by_subscription_identity`).
- Whether the subscription a subscriber of max(by:) receives has a text, a mirror, and a playground
  description of its own: `max_by_subscription_describable`.
  Observed: it has all three (`max_by_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max(by:) receives: `max_by_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`max_by_subscription_mirror`).
- The playground description of the subscription a subscriber of max(by:) receives:
  `max_by_subscription_playground`.
  Observed: the string `Comparison` (`max_by_subscription_playground`).
- Whether max(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `max_by_inner_identity`.
  Observed: an object of its own, whose text is `Comparison` (`max_by_inner_identity`).
- Whether what max(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `max_by_inner_describable`.
  Observed: it has all three and is a subscription (`max_by_inner_describable`).
- The labels of the children and the display style of the mirror of what max(by:) subscribes to the
  upstream: `max_by_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`max_by_inner_mirror`).
- The playground description of what max(by:) subscribes to the upstream: `max_by_inner_playground`.
  Observed: the string `Comparison` (`max_by_inner_playground`).
- Whether a subscriber of max(by:) receives a subscription before the upstream hands one over, and
  what happens to an element the upstream sends before it does: whether it counts toward the value
  published at the end: `max_by_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`max_by_late_subscription`).
- What max(by:) does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `max_by_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`max_by_second_subscription`).
- What the publisher max(by:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `max_by_stored`.
  Observed: the upstream and the closure with its two arguments swapped; nothing is subscribed
  (`max_by_stored`).
- What two sinks on one publisher made by max(by:) over a PassthroughSubject receive: whether each
  gets a value of its own, and how often the closure runs for each element:
  `max_by_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`max_by_subject_two_sinks`).
- What a subscriber of max(by:) over a sequence publisher receives for a demand of one and then an
  unlimited one: whether the value and the end arrive with the first request:
  `max_by_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`max_by_sequence_demand`).
- Whether max(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_by_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`max_by_releases_on_finish`).
- Whether max(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `max_by_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`max_by_releases_on_cancel`).
- Which of two elements that compare as equal a subscriber of max(by:) receives, the earlier or the
  later, and in which order the operands of each comparison are given: the element held first or the
  new one first: `max_by_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the kept element
  first and the new one second, and a true answer replaces the kept one (`max_by_equal_elements`).
- Whether max(by:) makes a comparison when the upstream sends one element only, and what its
  subscriber receives: `max_by_single_element`.
  Observed: the element and the end, without a call of the closure (`max_by_single_element`).
- Whether max(by:) with a closure that answers true for a descending pair publishes the greatest
  element, as the example of its page states, or the least: `max_by_descending_closure` and a
  holdout probe.
  Observed: the least element: the closure is called with the kept element first and the new one
  second, and a true answer replaces the kept one (`max_by_descending_closure`).

`Publisher.tryMin(by:)`
- Whether tryMin(by:) cancels the upstream when its closure throws, what tryMin(by:) hands back for
  each element, when its closure runs and with which arguments, and what it does with the element
  and the completion the upstream sends afterwards: `try_min_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; when the closure throws it cancels the
  upstream and then fails at once with the error; later elements get none back and the upstream's
  end is not passed on (`try_min_values`).
- What tryMin(by:) asks the upstream for when it is subscribed to, what it hands back for each
  element, when its closure runs and with which arguments, and in which order the value and the end
  arrive: `try_min_no_throw`.
  Observed: the same as the operator without `try`: the value and then the end
  (`try_min_no_throw`).
- What a subscriber of tryMin(by:) receives when the upstream finishes without an element: a value
  and the end, or the end alone: `try_min_empty`.
  Observed: the end alone, with no value (`try_min_empty`).
- What tryMin(by:) does with an element sent after the failure: `try_min_upstream_failure` and a
  holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`try_min_upstream_failure`).
- What tryMin(by:) passes upstream for the two requests that follow the first:
  `try_min_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`try_min_demand_in_steps`).
- What tryMin(by:) asks the upstream for before its subscriber requested anything, whether it takes
  in the elements the upstream sends meanwhile, and whether its subscriber receives the value and
  the end when the upstream finishes before a request or only at the request that follows:
  `try_min_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`try_min_without_demand`).
- Whether tryMin(by:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `try_min_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`try_min_request_after_result`).
- Whether tryMin(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `try_min_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`try_min_cancel`).
- What tryMin(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_min_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`try_min_cancel_twice`).
- What tryMin(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `try_min_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`try_min_after_completion`).
- Whether the subscription a subscriber of tryMin(by:) receives is the one the upstream handed over
  or an object of the operator, and its text: `try_min_subscription_identity`.
  Observed: an object of the operator, whose text is `TryComparison`
  (`try_min_subscription_identity`).
- Whether the subscription a subscriber of tryMin(by:) receives has a text, a mirror, and a
  playground description of its own: `try_min_subscription_describable`.
  Observed: it has all three (`try_min_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMin(by:) receives: `try_min_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_min_subscription_mirror`).
- The playground description of the subscription a subscriber of tryMin(by:) receives:
  `try_min_subscription_playground`.
  Observed: the string `TryComparison` (`try_min_subscription_playground`).
- Whether tryMin(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_min_inner_identity`.
  Observed: an object of its own, whose text is `TryComparison` (`try_min_inner_identity`).
- Whether what tryMin(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_min_inner_describable`.
  Observed: it has all three and is a subscription (`try_min_inner_describable`).
- The labels of the children and the display style of the mirror of what tryMin(by:) subscribes to
  the upstream: `try_min_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_min_inner_mirror`).
- The playground description of what tryMin(by:) subscribes to the upstream:
  `try_min_inner_playground`.
  Observed: the string `TryComparison` (`try_min_inner_playground`).
- Whether a subscriber of tryMin(by:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `try_min_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`try_min_late_subscription`).
- What tryMin(by:) does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `try_min_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`try_min_second_subscription`).
- What the publisher tryMin(by:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `try_min_stored`.
  Observed: the upstream and the closure as given; nothing is subscribed (`try_min_stored`).
- What two sinks on one publisher made by tryMin(by:) over a PassthroughSubject receive: whether
  each gets a value of its own, and how often the closure runs for each element:
  `try_min_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`try_min_subject_two_sinks`).
- What a subscriber of tryMin(by:) over a sequence publisher receives for a demand of one and then
  an unlimited one: whether the value and the end arrive with the first request:
  `try_min_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`try_min_sequence_demand`).
- Whether tryMin(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_min_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`try_min_releases_on_finish`).
- Whether tryMin(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_min_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`try_min_releases_on_cancel`).
- Whether tryMin(by:) passes a request and a cancel() upstream after its closure threw:
  `try_min_throws_then_request` and a holdout probe.
  Observed: the upstream is cancelled and the failure arrives at once; the request and the
  cancel() that follow add nothing (`try_min_throws_then_request`).
- Whether a subscriber of tryMin(by:) that requested nothing receives the failure at once when the
  closure throws, or only at its next request, and whether the upstream is cancelled meanwhile:
  `try_min_throws_without_demand`.
  Observed: the upstream is cancelled and the failure arrives at once, without waiting for a
  request (`try_min_throws_without_demand`).
- Whether tryMin(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_min_upstream_error_identity` and a holdout probe.
  Observed: the upstream's error arrives unchanged, as the same value of its own type
  (`try_min_upstream_error_identity`).
- Which of two elements that compare as equal a subscriber of tryMin(by:) receives, the earlier or
  the later, and in which order the operands of each comparison are given: the element held first or
  the new one first: `try_min_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the new element
  first and the kept one second, and a true answer replaces the kept one
  (`try_min_equal_elements`).
- Whether tryMin(by:) makes a comparison when the upstream sends one element only, and what its
  subscriber receives: `try_min_single_element`.
  Observed: the element and the end, without a call of the closure (`try_min_single_element`).

`Publisher.tryMax(by:)`
- Whether tryMax(by:) cancels the upstream when its closure throws, what tryMax(by:) hands back for
  each element, when its closure runs and with which arguments, and what it does with the element
  and the completion the upstream sends afterwards: `try_max_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; when the closure throws it cancels the
  upstream and then fails at once with the error; later elements get none back and the upstream's
  end is not passed on (`try_max_values`).
- What tryMax(by:) asks the upstream for when it is subscribed to, what it hands back for each
  element, when its closure runs and with which arguments, and in which order the value and the end
  arrive: `try_max_no_throw`.
  Observed: the same as the operator without `try`: the value and then the end
  (`try_max_no_throw`).
- What a subscriber of tryMax(by:) receives when the upstream finishes without an element: a value
  and the end, or the end alone: `try_max_empty`.
  Observed: the end alone, with no value (`try_max_empty`).
- What tryMax(by:) does with an element sent after the failure: `try_max_upstream_failure` and a
  holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`try_max_upstream_failure`).
- What tryMax(by:) passes upstream for the two requests that follow the first:
  `try_max_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`try_max_demand_in_steps`).
- What tryMax(by:) asks the upstream for before its subscriber requested anything, whether it takes
  in the elements the upstream sends meanwhile, and whether its subscriber receives the value and
  the end when the upstream finishes before a request or only at the request that follows:
  `try_max_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`try_max_without_demand`).
- Whether tryMax(by:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `try_max_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`try_max_request_after_result`).
- Whether tryMax(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `try_max_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`try_max_cancel`).
- What tryMax(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_max_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`try_max_cancel_twice`).
- What tryMax(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `try_max_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`try_max_after_completion`).
- Whether the subscription a subscriber of tryMax(by:) receives is the one the upstream handed over
  or an object of the operator, and its text: `try_max_subscription_identity`.
  Observed: an object of the operator, whose text is `TryComparison`
  (`try_max_subscription_identity`).
- Whether the subscription a subscriber of tryMax(by:) receives has a text, a mirror, and a
  playground description of its own: `try_max_subscription_describable`.
  Observed: it has all three (`try_max_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMax(by:) receives: `try_max_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_max_subscription_mirror`).
- The playground description of the subscription a subscriber of tryMax(by:) receives:
  `try_max_subscription_playground`.
  Observed: the string `TryComparison` (`try_max_subscription_playground`).
- Whether tryMax(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_max_inner_identity`.
  Observed: an object of its own, whose text is `TryComparison` (`try_max_inner_identity`).
- Whether what tryMax(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_max_inner_describable`.
  Observed: it has all three and is a subscription (`try_max_inner_describable`).
- The labels of the children and the display style of the mirror of what tryMax(by:) subscribes to
  the upstream: `try_max_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_max_inner_mirror`).
- The playground description of what tryMax(by:) subscribes to the upstream:
  `try_max_inner_playground`.
  Observed: the string `TryComparison` (`try_max_inner_playground`).
- Whether a subscriber of tryMax(by:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `try_max_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`try_max_late_subscription`).
- What tryMax(by:) does with a second subscription the upstream hands over: whether it passes it on,
  cancels it, requests from it, or ignores it: `try_max_second_subscription`.
  Observed: it cancels the second one at once and keeps the first (`try_max_second_subscription`).
- What the publisher tryMax(by:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `try_max_stored`.
  Observed: the upstream and the closure with its two arguments swapped; nothing is subscribed
  (`try_max_stored`).
- What two sinks on one publisher made by tryMax(by:) over a PassthroughSubject receive: whether
  each gets a value of its own, and how often the closure runs for each element:
  `try_max_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`try_max_subject_two_sinks`).
- What a subscriber of tryMax(by:) over a sequence publisher receives for a demand of one and then
  an unlimited one: whether the value and the end arrive with the first request:
  `try_max_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`try_max_sequence_demand`).
- Whether tryMax(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_max_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`try_max_releases_on_finish`).
- Whether tryMax(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_max_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`try_max_releases_on_cancel`).
- Whether tryMax(by:) passes a request and a cancel() upstream after its closure threw:
  `try_max_throws_then_request` and a holdout probe.
  Observed: the upstream is cancelled and the failure arrives at once; the request and the
  cancel() that follow add nothing (`try_max_throws_then_request`).
- Whether a subscriber of tryMax(by:) that requested nothing receives the failure at once when the
  closure throws, or only at its next request, and whether the upstream is cancelled meanwhile:
  `try_max_throws_without_demand`.
  Observed: the upstream is cancelled and the failure arrives at once, without waiting for a
  request (`try_max_throws_without_demand`).
- Whether tryMax(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_max_upstream_error_identity` and a holdout probe.
  Observed: the upstream's error arrives unchanged, as the same value of its own type
  (`try_max_upstream_error_identity`).
- Which of two elements that compare as equal a subscriber of tryMax(by:) receives, the earlier or
  the later, and in which order the operands of each comparison are given: the element held first or
  the new one first: `try_max_equal_elements` and a holdout probe.
  Observed: the first of the equal elements is kept; the closure is called with the kept element
  first and the new one second, and a true answer replaces the kept one
  (`try_max_equal_elements`).
- Whether tryMax(by:) makes a comparison when the upstream sends one element only, and what its
  subscriber receives: `try_max_single_element`.
  Observed: the element and the end, without a call of the closure (`try_max_single_element`).

`Publisher.contains(_:)`
- Whether contains(_:) cancels the upstream at that element, which comparisons with the element
  given it makes and with which operands, and what contains(_:) does with the element and the
  completion the upstream sends afterwards: `contains_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; at the element that decides the answer it
  cancels the upstream first and then publishes the value and the end; later elements get none
  back without the closure being called, and the upstream's end is not passed on
  (`contains_values`).
- What contains(_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `contains_no_match`.
  Observed: false and then the end (`contains_no_match`).
- What a subscriber of contains(_:) receives when the upstream finishes without an element: a value
  and the end, or the end alone: `contains_empty`.
  Observed: false and then the end (`contains_empty`).
- What contains(_:) does with an element sent after the failure: `contains_upstream_failure` and a
  holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`contains_upstream_failure`).
- What contains(_:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `contains_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`contains_demand_in_steps`).
- What contains(_:) asks the upstream for before its subscriber requested anything, whether it takes
  in the elements the upstream sends meanwhile, and whether its subscriber receives the value and
  the end when the upstream finishes before a request or only at the request that follows:
  `contains_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`contains_without_demand`).
- Whether contains(_:) passes a request and a cancel() upstream after the upstream finished and its
  subscriber received the end: `contains_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing (`contains_request_after_result`).
- Whether contains(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `contains_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`contains_cancel`).
- What contains(_:) passes upstream for a second cancel() and for a request after cancel():
  `contains_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`contains_cancel_twice`).
- What contains(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `contains_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`contains_after_completion`).
- Whether the subscription a subscriber of contains(_:) receives is the one the upstream handed over
  or an object of the operator, and its text: `contains_subscription_identity`.
  Observed: an object of the operator, whose text is `Contains`
  (`contains_subscription_identity`).
- Whether the subscription a subscriber of contains(_:) receives has a text, a mirror, and a
  playground description of its own: `contains_subscription_describable`.
  Observed: it has all three (`contains_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(_:) receives: `contains_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`contains_subscription_mirror`).
- The playground description of the subscription a subscriber of contains(_:) receives:
  `contains_subscription_playground`.
  Observed: the string `Contains` (`contains_subscription_playground`).
- Whether contains(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `contains_inner_identity`.
  Observed: an object of its own, whose text is `Contains` (`contains_inner_identity`).
- Whether what contains(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_inner_describable`.
  Observed: it has all three and is a subscription (`contains_inner_describable`).
- The labels of the children and the display style of the mirror of what contains(_:) subscribes to
  the upstream: `contains_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`contains_inner_mirror`).
- The playground description of what contains(_:) subscribes to the upstream:
  `contains_inner_playground`.
  Observed: the string `Contains` (`contains_inner_playground`).
- Whether a subscriber of contains(_:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `contains_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`contains_late_subscription`).
- What contains(_:) does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, requests from it, or ignores it: `contains_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`contains_second_subscription`).
- What the publisher contains(_:) returns holds, and that the upstream is not subscribed to before a
  subscriber arrives: `contains_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`contains_stored`).
- What two sinks on one publisher made by contains(_:) over a PassthroughSubject receive: whether
  each gets a value of its own: `contains_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`contains_subject_two_sinks`).
- What a subscriber of contains(_:) over a sequence publisher receives for a demand of one and then
  an unlimited one: whether the value and the end arrive with the first request:
  `contains_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`contains_sequence_demand`).
- Whether contains(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `contains_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`contains_releases_on_finish`).
- Whether contains(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`contains_releases_on_cancel`).
- Whether contains(_:) passes a request and a cancel() upstream after it published its value at the
  deciding element and finished: `contains_match_then_request`.
  Observed: the upstream is cancelled and then the value and the end arrive; the request and the
  cancel() that follow add nothing (`contains_match_then_request`).
- Whether a subscriber of contains(_:) that requested nothing receives the value and the end at once
  when the deciding element arrives, or only at its next request, and whether the upstream is
  cancelled meanwhile: `contains_match_without_demand` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element, while the value and the end wait
  for the first request (`contains_match_without_demand`).

`Publisher.contains(where:)`
- Whether contains(where:) cancels the upstream at that element, when its closure runs and with
  which arguments, and what contains(where:) does with the element and the completion the upstream
  sends afterwards: `contains_where_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; at the element that decides the answer it
  cancels the upstream first and then publishes the value and the end; later elements get none
  back without the closure being called, and the upstream's end is not passed on
  (`contains_where_values`).
- What contains(where:) asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `contains_where_no_match`.
  Observed: false and then the end (`contains_where_no_match`).
- What a subscriber of contains(where:) receives when the upstream finishes without an element: a
  value and the end, or the end alone: `contains_where_empty`.
  Observed: false and then the end (`contains_where_empty`).
- What contains(where:) does with an element sent after the failure:
  `contains_where_upstream_failure` and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`contains_where_upstream_failure`).
- What contains(where:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `contains_where_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`contains_where_demand_in_steps`).
- What contains(where:) asks the upstream for before its subscriber requested anything, whether it
  takes in the elements the upstream sends meanwhile, and whether its subscriber receives the value
  and the end when the upstream finishes before a request or only at the request that follows:
  `contains_where_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`contains_where_without_demand`).
- Whether contains(where:) passes a request and a cancel() upstream after the upstream finished and
  its subscriber received the end: `contains_where_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing
  (`contains_where_request_after_result`).
- Whether contains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `contains_where_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`contains_where_cancel`).
- What contains(where:) passes upstream for a second cancel() and for a request after cancel():
  `contains_where_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`contains_where_cancel_twice`).
- What contains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `contains_where_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`contains_where_after_completion`).
- Whether the subscription a subscriber of contains(where:) receives is the one the upstream handed
  over or an object of the operator, and its text: `contains_where_subscription_identity`.
  Observed: an object of the operator, whose text is `ContainsWhere`
  (`contains_where_subscription_identity`).
- Whether the subscription a subscriber of contains(where:) receives has a text, a mirror, and a
  playground description of its own: `contains_where_subscription_describable`.
  Observed: it has all three (`contains_where_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(where:) receives: `contains_where_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`contains_where_subscription_mirror`).
- The playground description of the subscription a subscriber of contains(where:) receives:
  `contains_where_subscription_playground`.
  Observed: the string `ContainsWhere` (`contains_where_subscription_playground`).
- Whether contains(where:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `contains_where_inner_identity`.
  Observed: an object of its own, whose text is `ContainsWhere` (`contains_where_inner_identity`).
- Whether what contains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_where_inner_describable`.
  Observed: it has all three and is a subscription (`contains_where_inner_describable`).
- The labels of the children and the display style of the mirror of what contains(where:) subscribes
  to the upstream: `contains_where_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`contains_where_inner_mirror`).
- The playground description of what contains(where:) subscribes to the upstream:
  `contains_where_inner_playground`.
  Observed: the string `ContainsWhere` (`contains_where_inner_playground`).
- Whether a subscriber of contains(where:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does: whether it counts toward
  the value published at the end: `contains_where_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`contains_where_late_subscription`).
- What contains(where:) does with a second subscription the upstream hands over: whether it passes
  it on, cancels it, requests from it, or ignores it: `contains_where_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`contains_where_second_subscription`).
- What the publisher contains(where:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `contains_where_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`contains_where_stored`).
- What two sinks on one publisher made by contains(where:) over a PassthroughSubject receive:
  whether each gets a value of its own, and how often the closure runs for each element:
  `contains_where_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`contains_where_subject_two_sinks`).
- What a subscriber of contains(where:) over a sequence publisher receives for a demand of one and
  then an unlimited one: whether the value and the end arrive with the first request:
  `contains_where_sequence_demand`.
  Observed: the value and the end arrive with the request of one
  (`contains_where_sequence_demand`).
- Whether contains(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `contains_where_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`contains_where_releases_on_finish`).
- Whether contains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_where_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`contains_where_releases_on_cancel`).
- Whether contains(where:) passes a request and a cancel() upstream after it published its value at
  the deciding element and finished: `contains_where_match_then_request`.
  Observed: the upstream is cancelled and then the value and the end arrive; the request and the
  cancel() that follow add nothing (`contains_where_match_then_request`).
- Whether a subscriber of contains(where:) that requested nothing receives the value and the end at
  once when the deciding element arrives, or only at its next request, and whether the upstream is
  cancelled meanwhile: `contains_where_match_without_demand` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element, while the value and the end wait
  for the first request (`contains_where_match_without_demand`).

`Publisher.tryContains(where:)`
- Whether tryContains(where:) cancels the upstream when its closure throws, what tryContains(where:)
  hands back for each element, when its closure runs and with which arguments, and what it does with
  the element and the completion the upstream sends afterwards: `try_contains_where_values` and a
  holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; when the closure throws it cancels the
  upstream and then fails at once with the error; later elements get none back and the upstream's
  end is not passed on (`try_contains_where_values`).
- Whether tryContains(where:) cancels the upstream at that element, whether the closure runs for a
  later element, and what tryContains(where:) does with the element and the completion the upstream
  sends afterwards: `try_contains_where_match` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element and then the value and the end
  arrive; the upstream's end is not passed on (`try_contains_where_match`).
- What tryContains(where:) asks the upstream for when it is subscribed to, what it hands back for
  each element, and in which order the value and the end arrive: `try_contains_where_no_throw`.
  Observed: the same as the operator without `try`: the value and then the end
  (`try_contains_where_no_throw`).
- What a subscriber of tryContains(where:) receives when the upstream finishes without an element: a
  value and the end, or the end alone: `try_contains_where_empty`.
  Observed: false and then the end (`try_contains_where_empty`).
- What tryContains(where:) does with an element sent after the failure:
  `try_contains_where_upstream_failure` and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`try_contains_where_upstream_failure`).
- What tryContains(where:) asks the upstream for when its subscriber requests a number, then another
  number, then an unlimited number: each request passed on, one unlimited request at the first, or
  nothing after the first: `try_contains_where_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`try_contains_where_demand_in_steps`).
- What tryContains(where:) asks the upstream for before its subscriber requested anything, whether
  it takes in the elements the upstream sends meanwhile, and whether its subscriber receives the
  value and the end when the upstream finishes before a request or only at the request that follows:
  `try_contains_where_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`try_contains_where_without_demand`).
- Whether tryContains(where:) passes a request and a cancel() upstream after the upstream finished
  and its subscriber received the end: `try_contains_where_request_after_result` and a holdout
  probe.
  Observed: neither: the request and the cancel() add nothing
  (`try_contains_where_request_after_result`).
- Whether tryContains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `try_contains_where_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber
  (`try_contains_where_cancel`).
- What tryContains(where:) passes upstream for a second cancel() and for a request after cancel():
  `try_contains_where_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`try_contains_where_cancel_twice`).
- What tryContains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `try_contains_where_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`try_contains_where_after_completion`).
- Whether the subscription a subscriber of tryContains(where:) receives is the one the upstream
  handed over or an object of the operator, and its text:
  `try_contains_where_subscription_identity`.
  Observed: an object of the operator, whose text is `TryContainsWhere`
  (`try_contains_where_subscription_identity`).
- Whether the subscription a subscriber of tryContains(where:) receives has a text, a mirror, and a
  playground description of its own: `try_contains_where_subscription_describable`.
  Observed: it has all three (`try_contains_where_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryContains(where:) receives: `try_contains_where_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_contains_where_subscription_mirror`).
- The playground description of the subscription a subscriber of tryContains(where:) receives:
  `try_contains_where_subscription_playground`.
  Observed: the string `TryContainsWhere` (`try_contains_where_subscription_playground`).
- Whether tryContains(where:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `try_contains_where_inner_identity`.
  Observed: an object of its own, whose text is `TryContainsWhere`
  (`try_contains_where_inner_identity`).
- Whether what tryContains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_contains_where_inner_describable`.
  Observed: it has all three and is a subscription (`try_contains_where_inner_describable`).
- The labels of the children and the display style of the mirror of what tryContains(where:)
  subscribes to the upstream: `try_contains_where_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_contains_where_inner_mirror`).
- The playground description of what tryContains(where:) subscribes to the upstream:
  `try_contains_where_inner_playground`.
  Observed: the string `TryContainsWhere` (`try_contains_where_inner_playground`).
- Whether a subscriber of tryContains(where:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does: whether it counts toward
  the value published at the end: `try_contains_where_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count
  (`try_contains_where_late_subscription`).
- What tryContains(where:) does with a second subscription the upstream hands over: whether it
  passes it on, cancels it, requests from it, or ignores it:
  `try_contains_where_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`try_contains_where_second_subscription`).
- What the publisher tryContains(where:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `try_contains_where_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`try_contains_where_stored`).
- What two sinks on one publisher made by tryContains(where:) over a PassthroughSubject receive:
  whether each gets a value of its own, and how often the closure runs for each element:
  `try_contains_where_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`try_contains_where_subject_two_sinks`).
- What a subscriber of tryContains(where:) over a sequence publisher receives for a demand of one
  and then an unlimited one: whether the value and the end arrive with the first request:
  `try_contains_where_sequence_demand`.
  Observed: the value and the end arrive with the request of one
  (`try_contains_where_sequence_demand`).
- Whether tryContains(where:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `try_contains_where_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`try_contains_where_releases_on_finish`).
- Whether tryContains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_contains_where_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`try_contains_where_releases_on_cancel`).
- Whether tryContains(where:) passes a request and a cancel() upstream after its closure threw:
  `try_contains_where_throws_then_request` and a holdout probe.
  Observed: the upstream is cancelled and the failure arrives at once; the request and the
  cancel() that follow add nothing (`try_contains_where_throws_then_request`).
- Whether a subscriber of tryContains(where:) that requested nothing receives the failure at once
  when the closure throws, or only at its next request, and whether the upstream is cancelled
  meanwhile: `try_contains_where_throws_without_demand`.
  Observed: the upstream is cancelled and the failure arrives at once, without waiting for a
  request (`try_contains_where_throws_without_demand`).
- Whether tryContains(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_contains_where_upstream_error_identity` and a holdout probe.
  Observed: the upstream's error arrives unchanged, as the same value of its own type
  (`try_contains_where_upstream_error_identity`).
- Whether tryContains(where:) passes a request and a cancel() upstream after it published its value
  at the deciding element and finished: `try_contains_where_match_then_request`.
  Observed: the upstream is cancelled and then the value and the end arrive; the request and the
  cancel() that follow add nothing (`try_contains_where_match_then_request`).
- Whether a subscriber of tryContains(where:) that requested nothing receives the value and the end
  at once when the deciding element arrives, or only at its next request, and whether the upstream
  is cancelled meanwhile: `try_contains_where_match_without_demand` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element, while the value and the end wait
  for the first request (`try_contains_where_match_without_demand`).

`Publisher.allSatisfy(_:)`
- When its closure runs and with which arguments, and what allSatisfy(_:) does with the element and
  the completion the upstream sends afterwards: `all_satisfy_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; at the element that decides the answer it
  cancels the upstream first and then publishes the value and the end; later elements get none
  back without the closure being called, and the upstream's end is not passed on
  (`all_satisfy_values`).
- What allSatisfy(_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `all_satisfy_no_match`.
  Observed: true and then the end (`all_satisfy_no_match`).
- What a subscriber of allSatisfy(_:) receives when the upstream finishes without an element: a
  value and the end, or the end alone: `all_satisfy_empty`.
  Observed: true and then the end (`all_satisfy_empty`).
- What allSatisfy(_:) does with an element sent after the failure: `all_satisfy_upstream_failure`
  and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`all_satisfy_upstream_failure`).
- What allSatisfy(_:) passes upstream for the two requests that follow the first:
  `all_satisfy_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`all_satisfy_demand_in_steps`).
- What allSatisfy(_:) asks the upstream for before its subscriber requested anything, whether it
  takes in the elements the upstream sends meanwhile, and whether its subscriber receives the value
  and the end when the upstream finishes before a request or only at the request that follows:
  `all_satisfy_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`all_satisfy_without_demand`).
- Whether allSatisfy(_:) passes a request and a cancel() upstream after the upstream finished and
  its subscriber received the end: `all_satisfy_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing
  (`all_satisfy_request_after_result`).
- Whether allSatisfy(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `all_satisfy_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`all_satisfy_cancel`).
- What allSatisfy(_:) passes upstream for a second cancel() and for a request after cancel():
  `all_satisfy_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`all_satisfy_cancel_twice`).
- What allSatisfy(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `all_satisfy_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`all_satisfy_after_completion`).
- Whether the subscription a subscriber of allSatisfy(_:) receives is the one the upstream handed
  over or an object of the operator, and its text: `all_satisfy_subscription_identity`.
  Observed: an object of the operator, whose text is `AllSatisfy`
  (`all_satisfy_subscription_identity`).
- Whether the subscription a subscriber of allSatisfy(_:) receives has a text, a mirror, and a
  playground description of its own: `all_satisfy_subscription_describable`.
  Observed: it has all three (`all_satisfy_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  allSatisfy(_:) receives: `all_satisfy_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`all_satisfy_subscription_mirror`).
- The playground description of the subscription a subscriber of allSatisfy(_:) receives:
  `all_satisfy_subscription_playground`.
  Observed: the string `AllSatisfy` (`all_satisfy_subscription_playground`).
- Whether allSatisfy(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `all_satisfy_inner_identity`.
  Observed: an object of its own, whose text is `AllSatisfy` (`all_satisfy_inner_identity`).
- Whether what allSatisfy(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `all_satisfy_inner_describable`.
  Observed: it has all three and is a subscription (`all_satisfy_inner_describable`).
- The labels of the children and the display style of the mirror of what allSatisfy(_:) subscribes
  to the upstream: `all_satisfy_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`all_satisfy_inner_mirror`).
- The playground description of what allSatisfy(_:) subscribes to the upstream:
  `all_satisfy_inner_playground`.
  Observed: the string `AllSatisfy` (`all_satisfy_inner_playground`).
- Whether a subscriber of allSatisfy(_:) receives a subscription before the upstream hands one over,
  and what happens to an element the upstream sends before it does: whether it counts toward the
  value published at the end: `all_satisfy_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count (`all_satisfy_late_subscription`).
- What allSatisfy(_:) does with a second subscription the upstream hands over: whether it passes it
  on, cancels it, requests from it, or ignores it: `all_satisfy_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`all_satisfy_second_subscription`).
- What the publisher allSatisfy(_:) returns holds, and that the upstream is not subscribed to before
  a subscriber arrives: `all_satisfy_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`all_satisfy_stored`).
- What two sinks on one publisher made by allSatisfy(_:) over a PassthroughSubject receive: whether
  each gets a value of its own, and how often the closure runs for each element:
  `all_satisfy_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`all_satisfy_subject_two_sinks`).
- What a subscriber of allSatisfy(_:) over a sequence publisher receives for a demand of one and
  then an unlimited one: whether the value and the end arrive with the first request:
  `all_satisfy_sequence_demand`.
  Observed: the value and the end arrive with the request of one (`all_satisfy_sequence_demand`).
- Whether allSatisfy(_:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `all_satisfy_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`all_satisfy_releases_on_finish`).
- Whether allSatisfy(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `all_satisfy_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`all_satisfy_releases_on_cancel`).
- Whether allSatisfy(_:) passes a request and a cancel() upstream after it published its value at
  the deciding element and finished: `all_satisfy_match_then_request`.
  Observed: the upstream is cancelled and then the value and the end arrive; the request and the
  cancel() that follow add nothing (`all_satisfy_match_then_request`).
- Whether a subscriber of allSatisfy(_:) that requested nothing receives the value and the end at
  once when the deciding element arrives, or only at its next request, and whether the upstream is
  cancelled meanwhile: `all_satisfy_match_without_demand` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element, while the value and the end wait
  for the first request (`all_satisfy_match_without_demand`).

`Publisher.tryAllSatisfy(_:)`
- What tryAllSatisfy(_:) hands back for each element, when its closure runs and with which
  arguments, and what it does with the element and the completion the upstream sends afterwards:
  `try_all_satisfy_values` and a holdout probe.
  Observed: it asks the upstream for an unlimited demand as soon as its subscriber has the
  subscription and hands back none for every element; when the closure throws it cancels the
  upstream and then fails at once with the error; later elements get none back and the upstream's
  end is not passed on (`try_all_satisfy_values`).
- Whether the closure runs for a later element, and what tryAllSatisfy(_:) does with the element and
  the completion the upstream sends afterwards: `try_all_satisfy_match` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element and then the value and the end
  arrive; the upstream's end is not passed on (`try_all_satisfy_match`).
- What tryAllSatisfy(_:) asks the upstream for when it is subscribed to, what it hands back for each
  element, and in which order the value and the end arrive: `try_all_satisfy_no_throw`.
  Observed: the same as the operator without `try`: the value and then the end
  (`try_all_satisfy_no_throw`).
- What a subscriber of tryAllSatisfy(_:) receives when the upstream finishes without an element: a
  value and the end, or the end alone: `try_all_satisfy_empty`.
  Observed: true and then the end (`try_all_satisfy_empty`).
- What tryAllSatisfy(_:) does with an element sent after the failure:
  `try_all_satisfy_upstream_failure` and a holdout probe.
  Observed: the failure is passed on at once, and an element sent afterwards gets none back and is
  dropped (`try_all_satisfy_upstream_failure`).
- What tryAllSatisfy(_:) passes upstream for the two requests that follow the first:
  `try_all_satisfy_demand_in_steps` and a holdout probe.
  Observed: one unlimited request when it is subscribed to, before any request of its subscriber;
  no request of its subscriber is passed upstream (`try_all_satisfy_demand_in_steps`).
- What tryAllSatisfy(_:) asks the upstream for before its subscriber requested anything, whether it
  takes in the elements the upstream sends meanwhile, and whether its subscriber receives the value
  and the end when the upstream finishes before a request or only at the request that follows:
  `try_all_satisfy_without_demand` and a holdout probe.
  Observed: the unlimited request is made at once and the elements are taken in; when the upstream
  finishes first, nothing is published until the first request, which delivers the value and the
  end together (`try_all_satisfy_without_demand`).
- Whether tryAllSatisfy(_:) passes a request and a cancel() upstream after the upstream finished and
  its subscriber received the end: `try_all_satisfy_request_after_result` and a holdout probe.
  Observed: neither: the request and the cancel() add nothing
  (`try_all_satisfy_request_after_result`).
- Whether tryAllSatisfy(_:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its subscriber still receives a value or an end:
  `try_all_satisfy_cancel` and a holdout probe.
  Observed: cancel() is passed upstream once; later elements get none back without any closure
  being called, and neither a value nor the end reaches the subscriber (`try_all_satisfy_cancel`).
- What tryAllSatisfy(_:) passes upstream for a second cancel() and for a request after cancel():
  `try_all_satisfy_cancel_twice`.
  Observed: only the first cancel() reaches the upstream; the second and the request are dropped
  (`try_all_satisfy_cancel_twice`).
- What tryAllSatisfy(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second value or a second end:
  `try_all_satisfy_after_completion` and a holdout probe.
  Observed: neither: the element gets none back and the second end is dropped
  (`try_all_satisfy_after_completion`).
- Whether the subscription a subscriber of tryAllSatisfy(_:) receives is the one the upstream handed
  over or an object of the operator, and its text: `try_all_satisfy_subscription_identity`.
  Observed: an object of the operator, whose text is `TryAllSatisfy`
  (`try_all_satisfy_subscription_identity`).
- Whether the subscription a subscriber of tryAllSatisfy(_:) receives has a text, a mirror, and a
  playground description of its own: `try_all_satisfy_subscription_describable`.
  Observed: it has all three (`try_all_satisfy_subscription_describable`).
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryAllSatisfy(_:) receives: `try_all_satisfy_subscription_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_all_satisfy_subscription_mirror`).
- The playground description of the subscription a subscriber of tryAllSatisfy(_:) receives:
  `try_all_satisfy_subscription_playground`.
  Observed: the string `TryAllSatisfy` (`try_all_satisfy_subscription_playground`).
- Whether tryAllSatisfy(_:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_all_satisfy_inner_identity`.
  Observed: an object of its own, whose text is `TryAllSatisfy`
  (`try_all_satisfy_inner_identity`).
- Whether what tryAllSatisfy(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_all_satisfy_inner_describable`.
  Observed: it has all three and is a subscription (`try_all_satisfy_inner_describable`).
- The labels of the children and the display style of the mirror of what tryAllSatisfy(_:)
  subscribes to the upstream: `try_all_satisfy_inner_mirror`.
  Observed: the labels are `downstream`, `result`, `initial`, `status`, and the display style is
  nil (`try_all_satisfy_inner_mirror`).
- The playground description of what tryAllSatisfy(_:) subscribes to the upstream:
  `try_all_satisfy_inner_playground`.
  Observed: the string `TryAllSatisfy` (`try_all_satisfy_inner_playground`).
- Whether a subscriber of tryAllSatisfy(_:) receives a subscription before the upstream hands one
  over, and what happens to an element the upstream sends before it does: whether it counts toward
  the value published at the end: `try_all_satisfy_late_subscription`.
  Observed: no subscription reaches the subscriber before the upstream hands one over, and an
  element sent before that gets none back and does not count
  (`try_all_satisfy_late_subscription`).
- What tryAllSatisfy(_:) does with a second subscription the upstream hands over: whether it passes
  it on, cancels it, requests from it, or ignores it: `try_all_satisfy_second_subscription`.
  Observed: it cancels the second one at once and keeps the first
  (`try_all_satisfy_second_subscription`).
- What the publisher tryAllSatisfy(_:) returns holds, and that the upstream is not subscribed to
  before a subscriber arrives: `try_all_satisfy_stored`.
  Observed: what was given, unchanged; nothing is subscribed (`try_all_satisfy_stored`).
- What two sinks on one publisher made by tryAllSatisfy(_:) over a PassthroughSubject receive:
  whether each gets a value of its own, and how often the closure runs for each element:
  `try_all_satisfy_subject_two_sinks`.
  Observed: each sink receives a value and an end of its own, and the closure runs once per
  subscriber (`try_all_satisfy_subject_two_sinks`).
- What a subscriber of tryAllSatisfy(_:) over a sequence publisher receives for a demand of one and
  then an unlimited one: whether the value and the end arrive with the first request:
  `try_all_satisfy_sequence_demand`.
  Observed: the value and the end arrive with the request of one
  (`try_all_satisfy_sequence_demand`).
- Whether tryAllSatisfy(_:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_all_satisfy_releases_on_finish`.
  Observed: the subscriber is still alive afterwards (`try_all_satisfy_releases_on_finish`).
- Whether tryAllSatisfy(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_all_satisfy_releases_on_cancel`.
  Observed: the subscriber is still alive afterwards (`try_all_satisfy_releases_on_cancel`).
- Whether tryAllSatisfy(_:) passes a request and a cancel() upstream after its closure threw:
  `try_all_satisfy_throws_then_request` and a holdout probe.
  Observed: the upstream is cancelled and the failure arrives at once; the request and the
  cancel() that follow add nothing (`try_all_satisfy_throws_then_request`).
- Whether a subscriber of tryAllSatisfy(_:) that requested nothing receives the failure at once when
  the closure throws, or only at its next request, and whether the upstream is cancelled meanwhile:
  `try_all_satisfy_throws_without_demand`.
  Observed: the upstream is cancelled and the failure arrives at once, without waiting for a
  request (`try_all_satisfy_throws_without_demand`).
- Whether tryAllSatisfy(_:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_all_satisfy_upstream_error_identity` and a holdout probe.
  Observed: the upstream's error arrives unchanged, as the same value of its own type
  (`try_all_satisfy_upstream_error_identity`).
- Whether tryAllSatisfy(_:) passes a request and a cancel() upstream after it published its value at
  the deciding element and finished: `try_all_satisfy_match_then_request`.
  Observed: the upstream is cancelled and then the value and the end arrive; the request and the
  cancel() that follow add nothing (`try_all_satisfy_match_then_request`).
- Whether a subscriber of tryAllSatisfy(_:) that requested nothing receives the value and the end at
  once when the deciding element arrives, or only at its next request, and whether the upstream is
  cancelled meanwhile: `try_all_satisfy_match_without_demand` and a holdout probe.
  Observed: the upstream is cancelled at the deciding element, while the value and the end wait
  for the first request (`try_all_satisfy_match_without_demand`).

`Publishers.Collect`
- What a subscriber of a publisher made with Publishers.Collect.init(upstream:) receives; the events
  for the elements sent: `Collect_init_values` and a holdout probe.
  Observed: the same log as the operator (`Collect_init_values`).
- What Publishers.Collect.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Collect_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives an empty array and then the end (`Collect_init_boundary`).
- Whether a publisher made with Publishers.Collect.init(upstream:) behaves as the one collect()
  returns: the events of each for the same elements: `Collect_init_same_as_operator`.
  Observed: the same log as the operator (`Collect_init_same_as_operator`).

`Publishers.CollectByCount`
- What a subscriber of a publisher made with Publishers.CollectByCount.init(upstream:count:)
  receives; the events for the elements sent: `CollectByCount_init_values` and a holdout probe.
  Observed: the same log as the operator (`CollectByCount_init_values`).
- What Publishers.CollectByCount.init(upstream:count:) does at the call: whether it subscribes to
  the upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `CollectByCount_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the end alone (`CollectByCount_init_boundary`).
- Whether a publisher made with Publishers.CollectByCount.init(upstream:count:) behaves as the one
  collect(_:) returns: the events of each for the same elements:
  `CollectByCount_init_same_as_operator`.
  Observed: the same log as the operator (`CollectByCount_init_same_as_operator`).

`Publishers.IgnoreOutput`
- What a subscriber of a publisher made with Publishers.IgnoreOutput.init(upstream:) receives; the
  events for the elements sent: `IgnoreOutput_init_values` and a holdout probe.
  Observed: the same log as the operator (`IgnoreOutput_init_values`).
- What Publishers.IgnoreOutput.init(upstream:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `IgnoreOutput_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the end alone (`IgnoreOutput_init_boundary`).
- Whether a publisher made with Publishers.IgnoreOutput.init(upstream:) behaves as the one
  ignoreOutput() returns: the events of each for the same elements:
  `IgnoreOutput_init_same_as_operator`.
  Observed: the same log as the operator (`IgnoreOutput_init_same_as_operator`).

`Publishers.Reduce`
- What a subscriber of a publisher made with
  Publishers.Reduce.init(upstream:initial:nextPartialResult:) receives; the events for the elements
  sent: `Reduce_init_values` and a holdout probe.
  Observed: the same log as the operator (`Reduce_init_values`).
- What Publishers.Reduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Reduce_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the initial result and then the end (`Reduce_init_boundary`).
- Whether a publisher made with Publishers.Reduce.init(upstream:initial:nextPartialResult:) behaves
  as the one reduce(_:_:) returns: the events of each for the same elements:
  `Reduce_init_same_as_operator`.
  Observed: the same log as the operator (`Reduce_init_same_as_operator`).

`Publishers.TryReduce`
- What a subscriber of a publisher made with
  Publishers.TryReduce.init(upstream:initial:nextPartialResult:) receives; the events for the
  elements sent: `TryReduce_init_values` and a holdout probe.
  Observed: the same log as the operator (`TryReduce_init_values`).
- What Publishers.TryReduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryReduce_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the initial result and then the end (`TryReduce_init_boundary`).
- Whether a publisher made with Publishers.TryReduce.init(upstream:initial:nextPartialResult:)
  behaves as the one tryReduce(_:_:) returns: the events of each for the same elements:
  `TryReduce_init_same_as_operator`.
  Observed: the same log as the operator (`TryReduce_init_same_as_operator`).

`Publishers.Count`
- What a subscriber of a publisher made with Publishers.Count.init(upstream:) receives; the events
  for the elements sent: `Count_init_values` and a holdout probe.
  Observed: the same log as the operator (`Count_init_values`).
- What Publishers.Count.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Count_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives 0 and then the end (`Count_init_boundary`).
- Whether a publisher made with Publishers.Count.init(upstream:) behaves as the one count() returns:
  the events of each for the same elements: `Count_init_same_as_operator`.
  Observed: the same log as the operator (`Count_init_same_as_operator`).

`Publishers.Comparison`
- What a subscriber of a publisher made with
  Publishers.Comparison.init(upstream:areInIncreasingOrder:) receives; and, for this type that both
  min(by:) and max(by:) return, whether it publishes the least or the greatest element; the events
  for the elements sent: `Comparison_init_values` and a holdout probe.
  Observed: it publishes the least element under the closure as given: the closure is called with
  the new element first, and a true answer replaces the kept one (`Comparison_init_values`).
- What Publishers.Comparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Comparison_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the end alone, with no value (`Comparison_init_boundary`).
- Whether a publisher made with Publishers.Comparison.init(upstream:areInIncreasingOrder:) behaves
  as the one min(by:) and max(by:) returns: the events of each for the same elements:
  `Comparison_init_same_as_operator`.
  Observed: the same log as the `min` form with the same closure, and not the one of the `max`
  form (`Comparison_init_same_as_operator`).

`Publishers.TryComparison`
- What a subscriber of a publisher made with
  Publishers.TryComparison.init(upstream:areInIncreasingOrder:) receives; and, for this type that
  both min(by:) and max(by:) return, whether it publishes the least or the greatest element; the
  events for the elements sent: `TryComparison_init_values` and a holdout probe.
  Observed: it publishes the least element under the closure as given: the closure is called with
  the new element first, and a true answer replaces the kept one (`TryComparison_init_values`).
- What Publishers.TryComparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryComparison_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives the end alone, with no value (`TryComparison_init_boundary`).
- Whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:)
  behaves as the one tryMin(by:) and tryMax(by:) returns: the events of each for the same elements:
  `TryComparison_init_same_as_operator`.
  Observed: the same log as the `min` form with the same closure, and not the one of the `max`
  form (`TryComparison_init_same_as_operator`).

`Publishers.Contains`
- What a subscriber of a publisher made with Publishers.Contains.init(upstream:output:) receives;
  the events for the elements sent: `Contains_init_values` and a holdout probe.
  Observed: the same log as the operator (`Contains_init_values`).
- What Publishers.Contains.init(upstream:output:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `Contains_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives false and then the end (`Contains_init_boundary`).
- Whether a publisher made with Publishers.Contains.init(upstream:output:) behaves as the one
  contains(_:) returns: the events of each for the same elements: `Contains_init_same_as_operator`.
  Observed: the same log as the operator (`Contains_init_same_as_operator`).

`Publishers.ContainsWhere`
- What a subscriber of a publisher made with Publishers.ContainsWhere.init(upstream:predicate:)
  receives; the events for the elements sent: `ContainsWhere_init_values` and a holdout probe.
  Observed: the same log as the operator (`ContainsWhere_init_values`).
- What Publishers.ContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `ContainsWhere_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives false and then the end (`ContainsWhere_init_boundary`).
- Whether a publisher made with Publishers.ContainsWhere.init(upstream:predicate:) behaves as the
  one contains(where:) returns: the events of each for the same elements:
  `ContainsWhere_init_same_as_operator`.
  Observed: the same log as the operator (`ContainsWhere_init_same_as_operator`).

`Publishers.TryContainsWhere`
- What a subscriber of a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:)
  receives; the events for the elements sent: `TryContainsWhere_init_values` and a holdout probe.
  Observed: the same log as the operator (`TryContainsWhere_init_values`).
- What Publishers.TryContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes
  to the upstream or runs the closure before a subscriber arrives, and what a subscriber receives
  when the upstream then finishes without an element: `TryContainsWhere_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives false and then the end (`TryContainsWhere_init_boundary`).
- Whether a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:) behaves as the
  one tryContains(where:) returns: the events of each for the same elements:
  `TryContainsWhere_init_same_as_operator`.
  Observed: the same log as the operator (`TryContainsWhere_init_same_as_operator`).

`Publishers.AllSatisfy`
- What a subscriber of a publisher made with Publishers.AllSatisfy.init(upstream:predicate:)
  receives; the events for the elements sent: `AllSatisfy_init_values` and a holdout probe.
  Observed: the same log as the operator (`AllSatisfy_init_values`).
- What Publishers.AllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `AllSatisfy_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives true and then the end (`AllSatisfy_init_boundary`).
- Whether a publisher made with Publishers.AllSatisfy.init(upstream:predicate:) behaves as the one
  allSatisfy(_:) returns: the events of each for the same elements:
  `AllSatisfy_init_same_as_operator`.
  Observed: the same log as the operator (`AllSatisfy_init_same_as_operator`).

`Publishers.TryAllSatisfy`
- What a subscriber of a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:)
  receives; the events for the elements sent: `TryAllSatisfy_init_values` and a holdout probe.
  Observed: the same log as the operator (`TryAllSatisfy_init_values`).
- What Publishers.TryAllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryAllSatisfy_init_boundary`.
  Observed: the initializer calls nothing; for an upstream that finishes at once the subscriber
  receives true and then the end (`TryAllSatisfy_init_boundary`).
- Whether a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:) behaves as the
  one tryAllSatisfy(_:) returns: the events of each for the same elements:
  `TryAllSatisfy_init_same_as_operator`.
  Observed: the same log as the operator (`TryAllSatisfy_init_same_as_operator`).

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformances, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types inside a function that is never called, and records one value, so that a build
on the Mac confirms the signature and a build on Linux confirms the declaration:
`compile_Publisher_collect`, `compile_Publisher_collect_count`, `compile_Publisher_ignore_output`,
`compile_Publisher_reduce`, `compile_Publisher_try_reduce`, `compile_Publisher_count`,
`compile_Publisher_min`, `compile_Publisher_max`, `compile_Publisher_min_by`,
`compile_Publisher_max_by`, `compile_Publisher_try_min`, `compile_Publisher_try_max`,
`compile_Publisher_contains`, `compile_Publisher_contains_where`,
`compile_Publisher_try_contains_where`, `compile_Publisher_all_satisfy`,
`compile_Publisher_try_all_satisfy`, `compile_type_Collect`, `compile_conformances_Collect`,
`compile_Collect_init`, `compile_Collect_upstream`, `compile_Collect_equal`,
`compile_type_CollectByCount`, `compile_conformances_CollectByCount`, `compile_CollectByCount_init`,
`compile_CollectByCount_upstream`, `compile_CollectByCount_count`, `compile_CollectByCount_equal`,
`compile_type_IgnoreOutput`, `compile_conformances_IgnoreOutput`, `compile_IgnoreOutput_init`,
`compile_IgnoreOutput_upstream`, `compile_IgnoreOutput_equal`, `compile_type_Reduce`,
`compile_conformances_Reduce`, `compile_Reduce_init`, `compile_Reduce_upstream`,
`compile_Reduce_initial`, `compile_Reduce_nextPartialResult`, `compile_type_TryReduce`,
`compile_conformances_TryReduce`, `compile_TryReduce_init`, `compile_TryReduce_upstream`,
`compile_TryReduce_initial`, `compile_TryReduce_nextPartialResult`, `compile_type_Count`,
`compile_conformances_Count`, `compile_Count_init`, `compile_Count_upstream`, `compile_Count_equal`,
`compile_type_Comparison`, `compile_conformances_Comparison`, `compile_Comparison_init`,
`compile_Comparison_upstream`, `compile_Comparison_areInIncreasingOrder`,
`compile_type_TryComparison`, `compile_conformances_TryComparison`, `compile_TryComparison_init`,
`compile_TryComparison_upstream`, `compile_TryComparison_areInIncreasingOrder`,
`compile_type_Contains`, `compile_conformances_Contains`, `compile_Contains_init`,
`compile_Contains_upstream`, `compile_Contains_output`, `compile_Contains_equal`,
`compile_type_ContainsWhere`, `compile_conformances_ContainsWhere`, `compile_ContainsWhere_init`,
`compile_ContainsWhere_upstream`, `compile_ContainsWhere_predicate`,
`compile_type_TryContainsWhere`, `compile_conformances_TryContainsWhere`,
`compile_TryContainsWhere_init`, `compile_TryContainsWhere_upstream`,
`compile_TryContainsWhere_predicate`, `compile_type_AllSatisfy`, `compile_conformances_AllSatisfy`,
`compile_AllSatisfy_init`, `compile_AllSatisfy_upstream`, `compile_AllSatisfy_predicate`,
`compile_type_TryAllSatisfy`, `compile_conformances_TryAllSatisfy`, `compile_TryAllSatisfy_init`,
`compile_TryAllSatisfy_upstream`, `compile_TryAllSatisfy_predicate`.

## Probes and holdout

677 public probes, 86 of them compile probes, and 180 holdout probes (21.0% of the 857). Every
operator has the battery listed above: a plain case, boundaries (no element, one element, no demand,
a failure, calls after the end), and uses with other APIs (`PassthroughSubject` and `sink`,
`Publishers.Sequence`, the initializer of its type). Every initializer has a plain case, a boundary,
and a comparison with the operator (`<Type>_init_values`, `_init_boundary`,
`_init_same_as_operator`); every property a plain case, a boundary, and a use after the initializer
or a subscription (`prop_<Type>_<property>`, `_boundary`, and `_from_init` or
`_subscribed_directly`); every `==` an equal pair, an unequal pair, and a pair of which one was made
with the initializer (`<operator>_equal_same`, `_equal_different_upstream`, `_equal_made_by_init`,
and `_equal_different_count` or `_equal_different_output` where the type holds a second value).
`receive(subscriber:)`, the conformances, and the aliases of a type are exercised by every probe
that subscribes to it.

Every holdout probe is the sibling of one public probe: the same statements driven with other
elements, other demands, the other error, another count, or another closure, and its header names
that public probe. A script over the files found, for each of the 180 holdout probes, the public
probe its header names, with the same first header line and the same statements apart from those
inputs. The 180 public probes that have a sibling are the ones marked "and a holdout probe" above,
together with these that record documented statements only: `collect_equal_same`,
`collect_equal_different_upstream`, `prop_CollectByCount_count`, `collect_count_equal_same`,
`collect_count_equal_different_upstream`, `ignore_output_equal_same`,
`ignore_output_equal_different_upstream`, `prop_Reduce_initial`, `prop_Reduce_nextPartialResult`,
`prop_TryReduce_initial`, `prop_TryReduce_nextPartialResult`, `count_equal_same`,
`count_equal_different_upstream`, `prop_Comparison_areInIncreasingOrder`,
`prop_TryComparison_areInIncreasingOrder`, `prop_Contains_output`, `contains_equal_same`,
`contains_equal_different_upstream`, `prop_ContainsWhere_predicate`,
`prop_TryContainsWhere_predicate`, `prop_AllSatisfy_predicate`, `prop_TryAllSatisfy_predicate`. No
behavior is observed by the holdout alone.

## Not probed

No golden will decide the cases below. Each names the inputs that would settle it (RULEBOOK R62).

- `collect(_:)` with a count of zero or a negative count. The pages do not say whether such a count
  is accepted; a probe could end the simulator's process or never finish. Inputs that would settle
  it: the logging publisher, `collect(0)` and `collect(-1)`, one element, and a normal end.
- A request for no values (`request(.none)`) through any of the operators.
  `docs/spec/Combine/Sink.md` records that such a request ended the oracle host's process; no probe
  of this area makes one. Inputs that would settle it: `subscription.request(.none)` in the
  subscriber of the battery, if the process survives.
- A subscriber that requests or cancels from inside its own `receive(_:)` or `receive(completion:)`,
  and a closure that cancels or requests while it runs. Inputs that would settle it: the subscriber
  of the battery with a `receive(_:)` that calls `request(.max(1))` or `cancel()` on the
  subscription it holds.
- Calls from two threads at once. Inputs that would settle it: none that a probe may use, since the
  outcome depends on timing.
- A demand that overflows when it is added up or multiplied: requests of `.max(Int.max)` twice, and
  `collect(_:)` with a count and a request whose product exceeds `Int.max`. Inputs that would settle
  it: `<operator>_demand_in_steps` with those requests, and `collect(Int.max)` with a request of
  `.max(2)`.
- A completion the upstream sends before it handed over a subscription, and a subscription handed
  over after a completion. `<operator>_late_subscription` covers an element sent before the
  subscription and nothing more. Inputs that would settle it: the logging publisher with `handsOver:
  false`, `send(completion: .finished)`, then the subscription.
- A third subscription, or a second one after `cancel()`; `<operator>_second_subscription` covers
  one second subscription while the first is live.
- A closure that throws for an element sent after the upstream completed or after `cancel()`. Inputs
  that would settle it: `<operator>_after_completion` and `<operator>_cancel` of the five `try`
  operators with the element the closure throws for in place of the ordinary one.
- What the operators hold on to after the end: whether the elements `collect()` gathered, the value
  `reduce` accumulated, or the element `min` holds are released when the upstream finishes, fails,
  or is cancelled. Inputs that would settle it: elements of a class type with weak references, read
  after the end while the publisher and the subscription are still referred to.
- The values (not the labels) of the children of the mirrors, and the type names of the objects the
  operators subscribe to the upstream, which are not public types.
- The texts `String(describing:)` gives for the thirteen publisher structures: no page lists them as
  `CustomStringConvertible`.
- The exact text an error thrown by a closure has inside the failure when it is not the probe's own
  enumeration.
- Which overload the compiler picks where the result type is not written and the receiver declares
  an overload of its own (`Publishers.Sequence`, `Optional.Publisher`, `Result.Publisher`, `Just`).
  Every probe annotates the result with the type of the overload's page, so the goldens are about
  that overload.
- That `min()`, `max()`, and `contains(_:)` do not exist outside their constraints: a probe must
  build.
- Whether `==` of the five `Equatable` structures calls `==` of the upstream once or more, and in
  which order it compares the upstream and the second value. Inputs that would settle it: an
  upstream publisher of the probe whose `==` counts its calls.
- Choices the implementation makes where no golden decides (RULEBOOK R62). `collect(_:)` with a
  count below one publishes every element as an array of one and asks the upstream for nothing,
  neither for a request of its subscriber nor for the demand its subscriber returns. A request of
  `.none` is not demand: it does not release a result that waits for a request, and `collect(_:)`
  does not pass it upstream. An element or a completion the upstream sends while a closure of the
  operator runs (the closure sends to the subject it reads) is handled once the closure returns, in
  the order sent: the element is folded into the result the closure returned, and the completion
  publishes that result. Inputs that would settle it: `reduce` over a `PassthroughSubject` whose
  closure sends a second element, or the normal end, for the first element. A completion the upstream sends before it handed over a
  subscription is ignored by the operators that publish one value at the end, and passed on by
  `collect(_:)` and `ignoreOutput()`, which pass on every completion. No closure is called while the
  operator holds its lock. The mirrors' children hold the downstream, the value accumulated so far
  (for `collect()` the number of elements gathered), the initial result (`nil` for the comparison
  operators), and the state of the subscription; for `collect(_:)` the upstream's subscription while
  it is held, the elements gathered, and the count.
- `min()` and `max()` over elements whose `<` is not a strict weak ordering (floating-point NaN).
  Inputs that would settle it: `min_values` and `max_values` with `Double` elements one of which is
  NaN, in each position.
