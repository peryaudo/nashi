<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Reducing

Spec memo for the operators of `Publisher` that turn a whole stream into one element or none
(`collect()`, `collect(_:)` with a number, `ignoreOutput()`, `reduce(_:_:)`, `tryReduce(_:_:)`,
`count()`, `min()`, `min(by:)`, `max()`, `max(by:)`, `tryMin(by:)`, `tryMax(by:)`, `contains(_:)`,
`contains(where:)`, `tryContains(where:)`, `allSatisfy(_:)`, `tryAllSatisfy(_:)`) and the thirteen
publishers they return (`Publishers.Collect`, `CollectByCount`, `IgnoreOutput`, `Reduce`,
`TryReduce`, `Count`, `Comparison`, `TryComparison`, `Contains`, `ContainsWhere`,
`TryContainsWhere`, `AllSatisfy`, `TryAllSatisfy`) (PROMPT.md §7.6 step 2). Every statement is an
own-words summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not
say; each such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Reducing/`; holdout probes are counted but never named here (RULEBOOK
R56).

The oracle has run every public probe of the area, and each has a golden. Every Unspecified item
below states its answer and the public probe whose golden shows it (RULEBOOK R63), and the
documented statements the simulator contradicts say so where they stand.

## Sources

Fetched 2026-11-27, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [collect] | https://developer.apple.com/documentation/combine/publisher/collect() |
| [collectN] | https://developer.apple.com/documentation/combine/publisher/collect(_:) |
| [ignoreOutput] | https://developer.apple.com/documentation/combine/publisher/ignoreoutput() |
| [reduce] | https://developer.apple.com/documentation/combine/publisher/reduce(_:_:) |
| [tryReduce] | https://developer.apple.com/documentation/combine/publisher/tryreduce(_:_:) |
| [count] | https://developer.apple.com/documentation/combine/publisher/count() |
| [min] | https://developer.apple.com/documentation/combine/publisher/min() |
| [minBy] | https://developer.apple.com/documentation/combine/publisher/min(by:) |
| [max] | https://developer.apple.com/documentation/combine/publisher/max() |
| [maxBy] | https://developer.apple.com/documentation/combine/publisher/max(by:) |
| [tryMin] | https://developer.apple.com/documentation/combine/publisher/trymin(by:) |
| [tryMax] | https://developer.apple.com/documentation/combine/publisher/trymax(by:) |
| [contains] | https://developer.apple.com/documentation/combine/publisher/contains(_:) |
| [containsWhere] | https://developer.apple.com/documentation/combine/publisher/contains(where:) |
| [tryContains] | https://developer.apple.com/documentation/combine/publisher/trycontains(where:) |
| [allSatisfy] | https://developer.apple.com/documentation/combine/publisher/allsatisfy(_:) |
| [tryAllSatisfy] | https://developer.apple.com/documentation/combine/publisher/tryallsatisfy(_:) |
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

Pages that do not exist (HTTP 404 on 2026-11-27): `receive(subscriber:)` under each of the thirteen
types; `output` under `reduce` and `tryreduce`, where the output is a generic parameter. Statements
about `Publisher`, `Subscriber`, `Subscription`, and demand rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about `Publishers.Sequence` and its own
overloads of these operators on `docs/spec/Combine/Sequence.md`.

## Scope

- In: the 128 entries `api-docs/Combine.json` lists under the area `Combine/Reducing`: the 17
  operators of `Publisher`, the 13 structures, their 18 conformances (`Publisher` for each,
  `Equatable` for `Collect`, `CollectByCount`, `IgnoreOutput`, `Count`, and `Contains`), 24 type
  aliases with a page, 13 initializers, 25 properties, the operator `==` of the five `Equatable`
  structures, and the 13 `receive(subscriber:)` that `Publisher` requires, which have no page under
  the type (recorded with `requirementOf` and the protocol's page).
- Everything is available from iOS 13. Nothing is deprecated.
- `Publisher.min()` and `Publisher.max()` exist only where the output is `Comparable`, and
  `Publisher.contains(_:)` only where it is `Equatable`; the entries carry that in `where`.
  `Publishers.Contains` itself requires an upstream with an `Equatable` output, in the declaration
  of the structure.
- None of the thirteen structures declares an operator of its own: their pages list an initializer,
  the aliases, the properties, and for five of them `==`, and nothing else.
- Out: the overloads of these operators that `Publishers.Sequence`, `Optional.Publisher`, and
  `Result.Publisher` declare (`Combine/Sequence`), and those of `Just`, `Empty`, and `Fail`. Out as
  well: `collect(_:options:)` and `Publishers.CollectByTime`, which group by time and need a
  scheduler (`Combine/Timing`); `Publishers.Output`, the page the lists of [Reduce] and [TryReduce]
  link under "Output" although it is another publisher (`Combine/SequenceOperators`); and `catch`,
  which the example of [tryReduce] uses (`Combine/ErrorHandling`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `Publishers.Reduce` and `Publishers.TryReduce` have no page for `Output` (404): it is their second
  generic parameter. `api-docs` has no entry for it, and `compile_conformances_Reduce` and
  `compile_conformances_TryReduce` check the output type on the Mac.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for that
  type's output and failure; the `where` clause in `api-docs` is written from those, since no page
  states it.
- [TryReduce], [TryComparison], [TryContainsWhere], and [TryAllSatisfy] give the alias as `typealias
  Failure = Error`; `api-docs` keeps that text and the declaration writes the same type as `any
  Error`.
- The five `Equatable` conformances are conditional. The type pages list the conformance without a
  condition; the pages of `==` state it: the upstream is `Equatable` (for `Contains` the page adds
  the upstream's output, which the structure requires anyway). The declarations and `api-docs`
  follow the pages of `==`.
- `min()`, `min(by:)`, `max()`, and `max(by:)` all return `Publishers.Comparison`, and `tryMin(by:)`
  and `tryMax(by:)` both return `Publishers.TryComparison`. The pages of the two types describe a
  publisher that publishes an element again only when it is in increasing order after the one before
  it; the six operator pages describe one that publishes a single element after the upstream
  finished. The operator pages are followed, because they carry the examples; `min_values`,
  `max_values`, and the probes beside them record which holds. What a publisher made with the type's
  initializer delivers, the smallest or the largest element, is on no page and is an Unspecified
  item below. The goldens settle both: every ordering operator delivers one element, after the
  upstream finished (`min_values`, `max_values`), and a publisher made with the initializer behaves
  as `min(by:)` with the same closure (`Comparison_init_same_as_operator`), so the pages of the two
  types do not describe what the simulator does.
- The parameter of `max(by:)` is described as true for two elements in increasing order, while the
  example on the page passes a closure that is true when the first has the greater value and reports
  the greatest element as the result. The declaration has one reading; which contract the closure
  has is recorded by `max_by_values` (an increasing-order closure) and `max_by_page_example` (the
  page's closure). The goldens follow the parameter's description: an increasing-order closure gives
  the largest element (`max_by_values`), and the page's closure gives the smallest
  (`max_by_page_example`), so the page's example contradicts the result it reports.
- The examples of [tryMin] and [tryMax] end in a failure only if the one odd element reaches the
  closure as its first operand, so they imply an order of operands that no sentence states.
  `try_min_page_example` and `try_max_page_example` run them as written. The goldens show the new
  element as the first operand of `tryMin(by:)` and as the second of `tryMax(by:)`: the example of
  [tryMin] fails at 13 as the page says, and that of [tryMax] never throws and delivers 0, which
  contradicts the page.
- The discussion of [min] names `min(by:)` where it describes `min()`, and the page of `==` under
  [Count] has its parameter list inside the summary. Both are taken as slips of the pages; the
  declarations are unambiguous.

## Documented behavior

`collect()` [collect], `Publishers.Collect` [Collect]
- Gathers every element of the upstream and delivers them as one array, in order, once the upstream
  has finished. In the page's example a sequence publisher of the integers 0 through 10 delivers one
  array of those eleven integers.
- When the upstream fails, the failure is passed on in place of the array.
- It asks the upstream for an unlimited number of elements and keeps all of them in memory. The
  array is sent only after the subscriber requested more than nothing; until then the operator
  waits.
- The output is an array of the upstream's output and the failure is the upstream's.
  `init(upstream:)` takes the upstream and `upstream` holds it. `==` is true exactly when the two
  upstream publishers are equal.

`collect(_:)` [collectN], `Publishers.CollectByCount` [CollectByCount]
- Delivers arrays of at most the number of elements given. When the upstream finishes before an
  array is full, the elements collected so far are delivered as a shorter array. In the example the
  integers 0 through 10 collected by five deliver two arrays of five and one of one.
- When the upstream fails, the failure is passed on in place of the output.
- For a request of a number of arrays it asks the upstream for that number times the count.
- Output and failure as for `Collect`. `init(upstream:count:)`, `upstream`, and `count` take and
  hold the upstream and the number. `==` is true exactly when the upstream publishers and the
  numbers are equal.

`ignoreOutput()` [ignoreOutput], `Publishers.IgnoreOutput` [IgnoreOutput]
- Consumes the elements of the upstream without publishing any and passes on how the upstream ends,
  normally or with a failure. In the example a `tryFilter` that throws for the sixth of ten
  integers, followed by `ignoreOutput()`, delivers only the failure to a sink.
- The output type is `Never` and the failure is the upstream's. `init(upstream:)`, `upstream`, and
  `==` as for `Collect`.

`reduce(_:_:)` [reduce], `Publishers.Reduce` [Reduce]
- Calls the closure with the value accumulated so far and each element; the first call receives the
  initial result. When the upstream finishes, the accumulated value is delivered. In the example the
  integers 0 through 10 added up from zero deliver 55.
- When the upstream fails, the failure is delivered and no value.
- The closure is escaping. The result is `Publishers.Reduce<Self, T>` for an initial result of type
  `T`; the output is `T` and the failure is the upstream's.
  `init(upstream:initial:nextPartialResult:)`, `upstream`, `initial`, and `nextPartialResult` take
  and hold the three.

`tryReduce(_:_:)` [tryReduce], `Publishers.TryReduce` [TryReduce]
- As `reduce`, with a closure that can throw; when it throws, the publisher fails with that error.
  In the example a division that throws for a zero divisor fails at the last of six numbers, and a
  `catch` after it replaces the failure.
- The failure type is `Error`. Initializer and properties as for `Reduce`.

`count()` [count], `Publishers.Count` [Count]
- Consumes the elements and, when the upstream finishes, delivers how many it received. In the
  example the integers 0 through 10 deliver 11.
- The output is `Int` and the failure is the upstream's. `init(upstream:)`, `upstream`, and `==` as
  for `Collect`.

`min()` [min], `min(by:)` [minBy], `max()` [max], `max(by:)` [maxBy], `Publishers.Comparison` [Comparison]
- After the upstream finishes, deliver the smallest (`min`) or the largest (`max`) element received.
  `min()` and `max()` exist where the output is `Comparable`; the `by` forms take an escaping
  closure of two elements that says whether they are in increasing order, for outputs that are not
  `Comparable` or are to be ordered otherwise.
- Examples: -1, 0, 10, 5 has the minimum -1; 0, 10, 5 has the maximum 10; five playing-card ranks
  ordered by their raw value have the ace as minimum and the queen as maximum (see the decision
  above on the closure of that last example).
- Once the subscriber requested more than nothing, the publisher asks the upstream for an unlimited
  number of elements. The simulator contradicts this: the unlimited request goes upstream as soon as
  the subscriber has its subscription, before any request (`min_demand_in_steps`).
- All four return `Publishers.Comparison<Self>`; output and failure are the upstream's.
  `init(upstream:areInIncreasingOrder:)`, `upstream`, and `areInIncreasingOrder` take and hold the
  upstream and the closure.

`tryMin(by:)` [tryMin], `tryMax(by:)` [tryMax], `Publishers.TryComparison` [TryComparison]
- As `min(by:)` and `max(by:)`, with a closure that can throw; when it throws, the publisher ends
  with a failure. In both examples a closure that throws when its first operand is odd, over 0, 10,
  6, 13, 22, 22, ends in a failure. The simulator contradicts this for [tryMax], whose example
  delivers 0 and finishes (`try_max_page_example`).
- The same sentence about an unlimited request to the upstream as for `min` and `max`.
- The output is the upstream's and the failure type is `Error`. Initializer and properties as for
  `Comparison`.

`contains(_:)` [contains], `Publishers.Contains` [Contains]
- Consumes elements until one equals the element given; then delivers true and finishes normally.
  When the upstream finishes normally without such an element, delivers false and finishes. In the
  example -1, 5, 10, 5 searched for 5 delivers true at the first 5.
- Exists where the output is `Equatable`. The output is `Bool` and the failure is the upstream's.
  `init(upstream:output:)`, `upstream`, and `output` take and hold the upstream and the element.
  `==` is true exactly when the upstream publishers and the elements are equal.

`contains(where:)` [containsWhere], `Publishers.ContainsWhere` [ContainsWhere]
- Consumes elements until the closure returns true for one, then delivers true and finishes
  normally; meant for outputs that are not `Equatable`. In the example -1, 0, 10, 5 tested for being
  greater than 4 delivers true. (The page does not say what happens when no element matches; see
  below.)
- The closure is escaping. The output is `Bool` and the failure is the upstream's.
  `init(upstream:predicate:)`, `upstream`, and `predicate` take and hold the upstream and the
  closure.

`tryContains(where:)` [tryContains], `Publishers.TryContainsWhere` [TryContainsWhere]
- As `contains(where:)`, with a closure that can throw: true and a normal end at the first match,
  false and a normal end when the upstream finishes without one, and a failure with the error when
  the closure throws. In the example a closure that throws for odd numbers fails at the first
  element, 3.
- The failure type is `Error`. Initializer and properties as for `ContainsWhere`.

`allSatisfy(_:)` [allSatisfy], `Publishers.AllSatisfy` [AllSatisfy]
- Runs the closure for each element. When it returns false, delivers false and finishes; the
  parameter's description adds that returning false cancels the upstream. When the upstream finishes
  normally, delivers true and finishes. At most one element is ever delivered. In the example four
  integers inside a range deliver true.
- On any request greater than zero the publisher asks the upstream for an unlimited number of
  elements. The simulator contradicts this: the unlimited request goes upstream as soon as the
  subscriber has its subscription, before any request (`all_satisfy_demand_in_steps`).
- The closure is escaping. The output is `Bool` and the failure is the upstream's.
  `init(upstream:predicate:)`, `upstream`, and `predicate` take and hold the upstream and the
  closure.

`tryAllSatisfy(_:)` [tryAllSatisfy], `Publishers.TryAllSatisfy` [TryAllSatisfy]
- As `allSatisfy`, with a closure that can throw; when it throws, the publisher cancels the upstream
  and fails with the error thrown. In the example a closure that throws for zero fails at the last
  of four elements.
- The same sentence about an unlimited request as for `allSatisfy`.
- The failure type is `Error`. Initializer and properties as for `AllSatisfy`.

Probes that record documented statements only (their headers start with "Documented" and name no
open question): `reduce_other_type`, `try_reduce_other_type`, `prop_Collect_upstream`,
`prop_Collect_upstream_boundary`, `prop_Collect_upstream_subscribed_directly`,
`prop_CollectByCount_upstream`, `prop_CollectByCount_upstream_boundary`,
`prop_CollectByCount_upstream_subscribed_directly`, `prop_CollectByCount_count`,
`prop_CollectByCount_count_boundary`, `prop_CollectByCount_count_from_init`,
`prop_IgnoreOutput_upstream`, `prop_IgnoreOutput_upstream_boundary`,
`prop_IgnoreOutput_upstream_subscribed_directly`, `prop_Reduce_upstream`,
`prop_Reduce_upstream_boundary`, `prop_Reduce_upstream_subscribed_directly`, `prop_Reduce_initial`,
`prop_Reduce_initial_boundary`, `prop_Reduce_initial_from_init`, `prop_Reduce_nextPartialResult`,
`prop_Reduce_nextPartialResult_boundary`, `prop_Reduce_nextPartialResult_from_init`,
`prop_TryReduce_upstream`, `prop_TryReduce_upstream_boundary`,
`prop_TryReduce_upstream_subscribed_directly`, `prop_TryReduce_initial`,
`prop_TryReduce_initial_boundary`, `prop_TryReduce_initial_from_init`,
`prop_TryReduce_nextPartialResult`, `prop_TryReduce_nextPartialResult_boundary`,
`prop_TryReduce_nextPartialResult_from_init`, `prop_Count_upstream`, `prop_Count_upstream_boundary`,
`prop_Count_upstream_subscribed_directly`, `prop_Comparison_upstream`,
`prop_Comparison_upstream_boundary`, `prop_Comparison_upstream_subscribed_directly`,
`prop_Comparison_areInIncreasingOrder_boundary`, `prop_Comparison_areInIncreasingOrder_from_init`,
`prop_TryComparison_upstream`, `prop_TryComparison_upstream_boundary`,
`prop_TryComparison_upstream_subscribed_directly`,
`prop_TryComparison_areInIncreasingOrder_boundary`,
`prop_TryComparison_areInIncreasingOrder_from_init`, `prop_Contains_upstream`,
`prop_Contains_upstream_boundary`, `prop_Contains_upstream_subscribed_directly`,
`prop_Contains_output`, `prop_Contains_output_boundary`, `prop_Contains_output_from_init`,
`prop_ContainsWhere_upstream`, `prop_ContainsWhere_upstream_boundary`,
`prop_ContainsWhere_upstream_subscribed_directly`, `prop_ContainsWhere_predicate`,
`prop_ContainsWhere_predicate_boundary`, `prop_ContainsWhere_predicate_from_init`,
`prop_TryContainsWhere_upstream`, `prop_TryContainsWhere_upstream_boundary`,
`prop_TryContainsWhere_upstream_subscribed_directly`, `prop_TryContainsWhere_predicate`,
`prop_TryContainsWhere_predicate_boundary`, `prop_TryContainsWhere_predicate_from_init`,
`prop_AllSatisfy_upstream`, `prop_AllSatisfy_upstream_boundary`,
`prop_AllSatisfy_upstream_subscribed_directly`, `prop_AllSatisfy_predicate`,
`prop_AllSatisfy_predicate_boundary`, `prop_AllSatisfy_predicate_from_init`,
`prop_TryAllSatisfy_upstream`, `prop_TryAllSatisfy_upstream_boundary`,
`prop_TryAllSatisfy_upstream_subscribed_directly`, `prop_TryAllSatisfy_predicate`,
`prop_TryAllSatisfy_predicate_boundary`, `prop_TryAllSatisfy_predicate_from_init`,
`collect_equal_same`, `collect_equal_different_upstream`, `collect_by_count_equal_same`,
`collect_by_count_equal_different_upstream`, `collect_by_count_equal_different_count`,
`ignore_output_equal_same`, `ignore_output_equal_different_upstream`, `count_equal_same`,
`count_equal_different_upstream`, `contains_equal_same`, `contains_equal_different_upstream`,
`contains_equal_different_output`.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs when it is
subscribed to, what its subscription is asked for, each element it sends, and what demand each
element hands back, and from a subscriber written in the probe, which logs every call. The inputs
are chosen so that the open answers differ in the log: a request that is passed on, replaced, or
dropped shows as a line of the upstream's subscription, with its demand, or as its absence; an
element delivered before or at the completion shows on one side or the other of the line of the
completion; an order of delivery and cancel() shows as the order of two lines; the operands of a
comparison show in the line the comparison logs. `min()`, `max()`, and `contains(_:)` are driven
with an element type of the probe whose `<` and `==` log their operands and that carries a mark
besides the value compared, so that elements equal in the order can be told apart; the `by` forms
compare integers by their tens and are told apart by their units. Each item names the public probe
whose golden settles it; "and a holdout probe" marks the items whose probe has a sibling in the
holdout.

The pages say what comes out and, for some operators, one sentence about the request to the
upstream. Everything else about demand (when the upstream is asked and for how much, what is handed
back for an element, what happens to a result while the subscriber has requested nothing),
cancellation, what is subscribed to the upstream, the subscriptions, what happens after a
completion, and what keeps a subscriber alive is open.

`Publisher.collect()`
- What collect() asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion: `collect_values` and a holdout probe.
  Answer, from the golden of `collect_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end.
- What a subscriber of collect() receives when the upstream finishes without an element: an element
  and the end, or the end alone: `collect_empty`.
  Answer, from the golden of `collect_empty`: The subscriber receives an empty array and then the
  end.
- Whether collect() delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `collect_upstream_failure` and a holdout probe.
  Answer, from the golden of `collect_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped, and the later end
  is not delivered.
- Whether collect() asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `collect_demand_in_steps` and a holdout probe.
  Answer, from the golden of `collect_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on.
- Whether collect() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `collect_end_without_demand`.
  Answer, from the golden of `collect_end_without_demand`: It holds its element and the end until
  the first request and then delivers both; a second request delivers nothing.
- Whether collect() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `collect_failure_without_demand`.
  Answer, from the golden of `collect_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether collect() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `collect_cancel` and a holdout probe.
  Answer, from the golden of `collect_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What collect() passes upstream for a second cancel() and for a request after cancel():
  `collect_cancel_twice`.
  Answer, from the golden of `collect_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What collect() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `collect_after_completion` and a
  holdout probe.
  Answer, from the golden of `collect_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether collect() passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `collect_request_after_completion`.
  Answer, from the golden of `collect_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of collect() receives is the one the upstream handed over or
  one of its own, and its text: `collect_subscription_identity`.
  Answer, from the golden of `collect_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Collect".
- Whether the subscription a subscriber of collect() receives has a text, a mirror, and a playground
  description of its own: `collect_subscription_describable`.
  Answer, from the golden of `collect_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect() receives: `collect_subscription_mirror`.
  Answer, from the golden of `collect_subscription_mirror`: The labels are `count`, and the display
  style is none.
- The playground description of the subscription a subscriber of collect() receives:
  `collect_subscription_playground`.
  Answer, from the golden of `collect_subscription_playground`: A string, "Collect".
- Whether collect() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `collect_inner_identity`.
  Answer, from the golden of `collect_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Collect".
- Whether what collect() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_inner_describable`.
  Answer, from the golden of `collect_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what collect() subscribes to the
  upstream: `collect_inner_mirror`.
  Answer, from the golden of `collect_inner_mirror`: The labels are `count`, and the display style
  is none.
- The playground description of what collect() subscribes to the upstream:
  `collect_inner_playground`.
  Answer, from the golden of `collect_inner_playground`: A string, "Collect".
- Whether a subscriber of collect() receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `collect_late_subscription`.
  Answer, from the golden of `collect_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What collect() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `collect_second_subscription`.
  Answer, from the golden of `collect_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether collect() subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `collect_stored`.
  Answer, from the golden of `collect_stored`: It does not subscribe before a subscriber arrives,
  and the publisher holds that upstream.
- What two sinks on one publisher made by collect() over a PassthroughSubject receive:
  `collect_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `collect_subject_two_sinks`: Each sink receives the whole result and
  the end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by collect() after the first element
  starts from nothing or shares what the first sink has accumulated: `collect_subject_late_sink` and
  a holdout probe.
  Answer, from the golden of `collect_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether collect() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `collect_sequence_demand` and a holdout probe.
  Answer, from the golden of `collect_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether collect() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `collect_releases_on_finish`.
  Answer, from the golden of `collect_releases_on_finish`: It keeps the subscriber: the subscriber
  is still alive after the completion.
- Whether collect() lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_releases_on_cancel`.
  Answer, from the golden of `collect_releases_on_cancel`: It keeps the subscriber: the subscriber
  is still alive after cancel().

`Publisher.collect(_:)`
- What collect(_:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion: `collect_by_count_values` and a holdout probe.
  Answer, from the golden of `collect_by_count_values`: It passes the subscriber's request on
  multiplied by the number (unlimited stays unlimited) and asks nothing of its own; an element that
  does not fill an array gets max 0 back; a full array is delivered at once, inside the call of the
  element that fills it, which gets back the subscriber's demand for it times the number; at the
  completion an array that is not full comes first and then the end.
- What a subscriber of collect(_:) receives when the upstream finishes without an element: an
  element and the end, or the end alone: `collect_by_count_empty`.
  Answer, from the golden of `collect_by_count_empty`: The subscriber receives the end alone.
- Whether collect(_:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `collect_by_count_upstream_failure` and a
  holdout probe.
  Answer, from the golden of `collect_by_count_upstream_failure`: Only the failure is delivered, at
  once, and the array that is not full is dropped; afterwards the element gets max 0 back and is
  dropped, but the later end is delivered as well.
- Whether collect(_:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `collect_by_count_demand_in_steps` and a holdout probe.
  Answer, from the golden of `collect_by_count_demand_in_steps`: It asks the upstream for nothing
  before a request, and passes each request on multiplied by the number: max 1 as max 2, max 2 as
  max 4, unlimited as unlimited.
- Whether collect(_:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `collect_by_count_end_without_demand`.
  Answer, from the golden of `collect_by_count_end_without_demand`: The end is delivered at once,
  without a request; later requests deliver nothing.
- Whether collect(_:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `collect_by_count_failure_without_demand`.
  Answer, from the golden of `collect_by_count_failure_without_demand`: The failure is passed on at
  once; a later request delivers nothing and reaches no upstream.
- Whether collect(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `collect_by_count_cancel` and a holdout probe.
  Answer, from the golden of `collect_by_count_cancel`: cancel() reaches the upstream once and drops
  the array that is not full; afterwards an element gets max 0 back and is dropped, but the later
  end is delivered.
- What collect(_:) passes upstream for a second cancel() and for a request after cancel():
  `collect_by_count_cancel_twice`.
  Answer, from the golden of `collect_by_count_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What collect(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `collect_by_count_after_completion` and a holdout probe.
  Answer, from the golden of `collect_by_count_after_completion`: The element gets max 0 back and is
  dropped, while the second end is delivered again.
- Whether collect(_:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `collect_by_count_request_after_completion`.
  Answer, from the golden of `collect_by_count_request_after_completion`: Neither is passed upstream
  and nothing is delivered (no events are added).
- Whether the subscription a subscriber of collect(_:) receives is the one the upstream handed over
  or one of its own, and its text: `collect_by_count_subscription_identity`.
  Answer, from the golden of `collect_by_count_subscription_identity`: It is an object of its own,
  not the upstream's, with the text "CollectByCount".
- Whether the subscription a subscriber of collect(_:) receives has a text, a mirror, and a
  playground description of its own: `collect_by_count_subscription_describable`.
  Answer, from the golden of `collect_by_count_subscription_describable`: It has a text, a mirror,
  and a playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect(_:) receives: `collect_by_count_subscription_mirror`.
  Answer, from the golden of `collect_by_count_subscription_mirror`: The labels are `downstream`,
  `upstreamSubscription`, `buffer`, `count`, and the display style is none.
- The playground description of the subscription a subscriber of collect(_:) receives:
  `collect_by_count_subscription_playground`.
  Answer, from the golden of `collect_by_count_subscription_playground`: A string, "CollectByCount".
- Whether collect(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `collect_by_count_inner_identity`.
  Answer, from the golden of `collect_by_count_inner_identity`: An object of its own, the same kind
  as the subscription the subscriber receives, with the text "CollectByCount".
- Whether what collect(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_by_count_inner_describable`.
  Answer, from the golden of `collect_by_count_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what collect(_:) subscribes to
  the upstream: `collect_by_count_inner_mirror`.
  Answer, from the golden of `collect_by_count_inner_mirror`: The labels are `downstream`,
  `upstreamSubscription`, `buffer`, `count`, and the display style is none.
- The playground description of what collect(_:) subscribes to the upstream:
  `collect_by_count_inner_playground`.
  Answer, from the golden of `collect_by_count_inner_playground`: A string, "CollectByCount".
- Whether a subscriber of collect(_:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `collect_by_count_late_subscription`.
  Answer, from the golden of `collect_by_count_late_subscription`: Only then; the subscriber's
  unlimited request is then passed on as unlimited.
- What collect(_:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `collect_by_count_second_subscription`.
  Answer, from the golden of `collect_by_count_second_subscription`: It cancels the second
  subscription at once and passes nothing of it on.
- Whether collect(_:) subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `collect_by_count_stored`.
  Answer, from the golden of `collect_by_count_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by collect(_:) over a PassthroughSubject receive:
  `collect_by_count_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `collect_by_count_subject_two_sinks`: Each sink receives the same
  arrays and the end on its own.
- Whether a second sink that subscribes to a publisher made by collect(_:) after the first element
  starts from nothing or shares what the first sink has accumulated:
  `collect_by_count_subject_late_sink` and a holdout probe.
  Answer, from the golden of `collect_by_count_subject_late_sink`: The second sink starts from
  nothing: its arrays begin with the first element sent after it subscribed.
- Whether collect(_:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `collect_by_count_sequence_demand` and a holdout probe.
  Answer, from the golden of `collect_by_count_sequence_demand`: Nothing is consumed before a
  request; a request of one delivers one full array of the first two elements, without the end.
- Whether collect(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `collect_by_count_releases_on_finish`.
  Answer, from the golden of `collect_by_count_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether collect(_:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_by_count_releases_on_cancel`.
  Answer, from the golden of `collect_by_count_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether collect(_:) delivers an empty array or the end alone when the upstream finishes right
  after a full array: `collect_by_count_exact_multiple`.
  Answer, from the golden of `collect_by_count_exact_multiple`: The end alone.
- What collect(_:) does with the demand its subscriber returns from receive(_:) for an array:
  whether it hands it back to the upstream as it is or multiplied by the number given, requests it
  from the subscription, or drops it: `collect_by_count_returned_demand`.
  Answer, from the golden of `collect_by_count_returned_demand`: It hands it back to the upstream
  multiplied by the number (max 1 as max 2).
- What collect(_:) with the number one delivers: an array of one element for each element and the
  end alone, or also an empty array at the end: `collect_by_count_count_one`.
  Answer, from the golden of `collect_by_count_count_one`: An array of one element for each element,
  inside its call, and the end alone.

`Publisher.ignoreOutput()`
- What ignoreOutput() asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion: `ignore_output_values` and a holdout probe.
  Answer, from the golden of `ignore_output_values`: It hands the subscriber the upstream's own
  subscription, so the subscriber's unlimited request reaches the upstream, and then asks the
  upstream for an unlimited demand of its own; it hands back max 0 for every element and delivers
  none; at the completion only the end.
- What a subscriber of ignoreOutput() receives when the upstream finishes without an element: an
  element and the end, or the end alone: `ignore_output_empty`.
  Answer, from the golden of `ignore_output_empty`: The subscriber receives the end alone.
- Whether ignoreOutput() delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `ignore_output_upstream_failure` and a
  holdout probe.
  Answer, from the golden of `ignore_output_upstream_failure`: The failure is delivered at once;
  afterwards the element gets max 0 back and the later end is delivered as well.
- Whether ignoreOutput() asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `ignore_output_demand_in_steps` and a holdout probe.
  Answer, from the golden of `ignore_output_demand_in_steps`: It asks the upstream for an unlimited
  demand of its own before any request, and every request of the subscriber reaches the upstream
  unchanged, since the subscriber holds the upstream's subscription.
- Whether ignoreOutput() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `ignore_output_end_without_demand`.
  Answer, from the golden of `ignore_output_end_without_demand`: The end is delivered at once,
  without a request; later requests reach the upstream unchanged.
- Whether ignoreOutput() passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `ignore_output_failure_without_demand`.
  Answer, from the golden of `ignore_output_failure_without_demand`: The failure is passed on at
  once; a later request reaches the upstream unchanged.
- Whether ignoreOutput() passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `ignore_output_cancel` and a holdout probe.
  Answer, from the golden of `ignore_output_cancel`: cancel() reaches the upstream; afterwards an
  element gets max 0 back and the later end is delivered.
- What ignoreOutput() passes upstream for a second cancel() and for a request after cancel():
  `ignore_output_cancel_twice`.
  Answer, from the golden of `ignore_output_cancel_twice`: Both cancel() calls and the request after
  them reach the upstream.
- What ignoreOutput() does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `ignore_output_after_completion` and a holdout probe.
  Answer, from the golden of `ignore_output_after_completion`: The element gets max 0 back, and the
  second end is delivered again.
- Whether ignoreOutput() passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `ignore_output_request_after_completion`.
  Answer, from the golden of `ignore_output_request_after_completion`: Both reach the upstream (two
  events are added); nothing is delivered.
- Whether the subscription a subscriber of ignoreOutput() receives is the one the upstream handed
  over or one of its own, and its text: `ignore_output_subscription_identity`.
  Answer, from the golden of `ignore_output_subscription_identity`: It is the subscription the
  upstream handed over, with the upstream's text ("Link" in the probe).
- Whether the subscription a subscriber of ignoreOutput() receives has a text, a mirror, and a
  playground description of its own: `ignore_output_subscription_describable`.
  Answer, from the golden of `ignore_output_subscription_describable`: It is the upstream's
  subscription, so it has what that one has: in the probe a text, and no mirror or playground
  description of its own.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  ignoreOutput() receives: `ignore_output_subscription_mirror`.
  Answer, from the golden of `ignore_output_subscription_mirror`: The upstream's subscription of the
  probe has no mirror, so there are no labels.
- The playground description of the subscription a subscriber of ignoreOutput() receives:
  `ignore_output_subscription_playground`.
  Answer, from the golden of `ignore_output_subscription_playground`: The upstream's subscription of
  the probe has none.
- Whether ignoreOutput() subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `ignore_output_inner_identity`.
  Answer, from the golden of `ignore_output_inner_identity`: An object of its own, not the
  downstream subscriber, with the text "IgnoreOutput".
- Whether what ignoreOutput() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `ignore_output_inner_describable`.
  Answer, from the golden of `ignore_output_inner_describable`: It has a text, a mirror, and a
  playground description, and it is not a subscription.
- The labels of the children and the display style of the mirror of what ignoreOutput() subscribes
  to the upstream: `ignore_output_inner_mirror`.
  Answer, from the golden of `ignore_output_inner_mirror`: The mirror has no children, and the
  display style is none.
- The playground description of what ignoreOutput() subscribes to the upstream:
  `ignore_output_inner_playground`.
  Answer, from the golden of `ignore_output_inner_playground`: A string, "IgnoreOutput".
- Whether a subscriber of ignoreOutput() receives a subscription before the upstream hands one over
  or only then, and what the upstream is asked for when it does: `ignore_output_late_subscription`.
  Answer, from the golden of `ignore_output_late_subscription`: Only then; the subscriber's
  unlimited request and then one of its own reach the upstream.
- What ignoreOutput() does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `ignore_output_second_subscription`.
  Answer, from the golden of `ignore_output_second_subscription`: It passes the second subscription
  on to the subscriber as well and asks it for an unlimited demand of its own, after the
  subscriber's request.
- Whether ignoreOutput() subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `ignore_output_stored`.
  Answer, from the golden of `ignore_output_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by ignoreOutput() over a PassthroughSubject receive:
  `ignore_output_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `ignore_output_subject_two_sinks`: Each sink receives the end alone.
- Whether ignoreOutput() over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `ignore_output_sequence_demand` and a holdout probe.
  Answer, from the golden of `ignore_output_sequence_demand`: The sequence is consumed and the end
  delivered as soon as the subscriber has its subscription, before any request; the request of one
  delivers nothing.
- Whether ignoreOutput() lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `ignore_output_releases_on_finish`.
  Answer, from the golden of `ignore_output_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether ignoreOutput() lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `ignore_output_releases_on_cancel`.
  Answer, from the golden of `ignore_output_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().

`Publisher.reduce(_:_:)`
- What reduce asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its closure runs: `reduce_values` and a holdout probe.
  Answer, from the golden of `reduce_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs once for each element
  as it arrives, with the value accumulated so far first.
- What a subscriber of reduce receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its closure runs: `reduce_empty`.
  Answer, from the golden of `reduce_empty`: The subscriber receives the initial result and then the
  end; the closure does not run.
- Whether reduce delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `reduce_upstream_failure` and a holdout probe.
  Answer, from the golden of `reduce_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether reduce asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `reduce_demand_in_steps` and a holdout probe.
  Answer, from the golden of `reduce_demand_in_steps`: It asks the upstream for one unlimited demand
  as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on.
- Whether reduce delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `reduce_end_without_demand`.
  Answer, from the golden of `reduce_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether reduce passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `reduce_failure_without_demand`.
  Answer, from the golden of `reduce_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether reduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `reduce_cancel` and a holdout probe.
  Answer, from the golden of `reduce_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What reduce passes upstream for a second cancel() and for a request after cancel():
  `reduce_cancel_twice`.
  Answer, from the golden of `reduce_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What reduce does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `reduce_after_completion` and a
  holdout probe.
  Answer, from the golden of `reduce_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether reduce passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `reduce_request_after_completion`.
  Answer, from the golden of `reduce_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of reduce receives is the one the upstream handed over or
  one of its own, and its text: `reduce_subscription_identity`.
  Answer, from the golden of `reduce_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Reduce".
- Whether the subscription a subscriber of reduce receives has a text, a mirror, and a playground
  description of its own: `reduce_subscription_describable`.
  Answer, from the golden of `reduce_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  reduce receives: `reduce_subscription_mirror`.
  Answer, from the golden of `reduce_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of reduce receives:
  `reduce_subscription_playground`.
  Answer, from the golden of `reduce_subscription_playground`: A string, "Reduce".
- Whether reduce subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `reduce_inner_identity`.
  Answer, from the golden of `reduce_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Reduce".
- Whether what reduce subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `reduce_inner_describable`.
  Answer, from the golden of `reduce_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what reduce subscribes to the
  upstream: `reduce_inner_mirror`.
  Answer, from the golden of `reduce_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what reduce subscribes to the upstream: `reduce_inner_playground`.
  Answer, from the golden of `reduce_inner_playground`: A string, "Reduce".
- Whether a subscriber of reduce receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `reduce_late_subscription`.
  Answer, from the golden of `reduce_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What reduce does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `reduce_second_subscription`.
  Answer, from the golden of `reduce_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether reduce subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `reduce_stored`.
  Answer, from the golden of `reduce_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by reduce over a PassthroughSubject receive, and how often
  its closure runs for each element: `reduce_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `reduce_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by reduce after the first element starts
  from nothing or shares what the first sink has accumulated: `reduce_subject_late_sink` and a
  holdout probe.
  Answer, from the golden of `reduce_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether reduce over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `reduce_sequence_demand` and a holdout probe.
  Answer, from the golden of `reduce_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether reduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `reduce_releases_on_finish`.
  Answer, from the golden of `reduce_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether reduce lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `reduce_releases_on_cancel`.
  Answer, from the golden of `reduce_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().

`Publisher.tryReduce(_:_:)`
- What tryReduce asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `try_reduce_values` and a holdout probe.
  Answer, from the golden of `try_reduce_values`: It asks the upstream for an unlimited demand of
  its own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs once for each element
  as it arrives, with the value accumulated so far first.
- What a subscriber of tryReduce receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `try_reduce_empty`.
  Answer, from the golden of `try_reduce_empty`: The subscriber receives the initial result and then
  the end; the closure does not run.
- Whether tryReduce delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `try_reduce_upstream_failure` and a holdout
  probe.
  Answer, from the golden of `try_reduce_upstream_failure`: Only the failure is delivered, at once,
  and nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether tryReduce asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `try_reduce_demand_in_steps` and a holdout probe.
  Answer, from the golden of `try_reduce_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on.
- Whether tryReduce delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_reduce_end_without_demand`.
  Answer, from the golden of `try_reduce_end_without_demand`: It holds its element and the end until
  the first request and then delivers both; a second request delivers nothing.
- Whether tryReduce passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_reduce_failure_without_demand`.
  Answer, from the golden of `try_reduce_failure_without_demand`: The failure is passed on at once;
  a later request delivers nothing and reaches no upstream.
- Whether tryReduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_reduce_cancel` and a holdout probe.
  Answer, from the golden of `try_reduce_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What tryReduce passes upstream for a second cancel() and for a request after cancel():
  `try_reduce_cancel_twice`.
  Answer, from the golden of `try_reduce_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What tryReduce does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `try_reduce_after_completion`
  and a holdout probe.
  Answer, from the golden of `try_reduce_after_completion`: Nothing: the element gets max 0 back and
  is dropped, and the second completion is not delivered.
- Whether tryReduce passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_reduce_request_after_completion`.
  Answer, from the golden of `try_reduce_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of tryReduce receives is the one the upstream handed over or
  one of its own, and its text: `try_reduce_subscription_identity`.
  Answer, from the golden of `try_reduce_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "TryReduce".
- Whether the subscription a subscriber of tryReduce receives has a text, a mirror, and a playground
  description of its own: `try_reduce_subscription_describable`.
  Answer, from the golden of `try_reduce_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryReduce receives: `try_reduce_subscription_mirror`.
  Answer, from the golden of `try_reduce_subscription_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of tryReduce receives:
  `try_reduce_subscription_playground`.
  Answer, from the golden of `try_reduce_subscription_playground`: A string, "TryReduce".
- Whether tryReduce subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `try_reduce_inner_identity`.
  Answer, from the golden of `try_reduce_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "TryReduce".
- Whether what tryReduce subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_reduce_inner_describable`.
  Answer, from the golden of `try_reduce_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what tryReduce subscribes to the
  upstream: `try_reduce_inner_mirror`.
  Answer, from the golden of `try_reduce_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what tryReduce subscribes to the upstream:
  `try_reduce_inner_playground`.
  Answer, from the golden of `try_reduce_inner_playground`: A string, "TryReduce".
- Whether a subscriber of tryReduce receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_reduce_late_subscription`.
  Answer, from the golden of `try_reduce_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What tryReduce does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_reduce_second_subscription`.
  Answer, from the golden of `try_reduce_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether tryReduce subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `try_reduce_stored`.
  Answer, from the golden of `try_reduce_stored`: It does not subscribe before a subscriber arrives,
  and the publisher holds that upstream.
- What two sinks on one publisher made by tryReduce over a PassthroughSubject receive, and how often
  its closure runs for each element: `try_reduce_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `try_reduce_subject_two_sinks`: Each sink receives the whole result and
  the end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by tryReduce after the first element
  starts from nothing or shares what the first sink has accumulated: `try_reduce_subject_late_sink`
  and a holdout probe.
  Answer, from the golden of `try_reduce_subject_late_sink`: The second sink starts from nothing:
  its result covers only the elements sent after it subscribed.
- Whether tryReduce over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_reduce_sequence_demand` and a holdout probe.
  Answer, from the golden of `try_reduce_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether tryReduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_reduce_releases_on_finish`.
  Answer, from the golden of `try_reduce_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether tryReduce lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_reduce_releases_on_cancel`.
  Answer, from the golden of `try_reduce_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether tryReduce cancels the upstream when its closure throws, in which order the failure and the
  cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_reduce_throws` and a holdout probe.
  Answer, from the golden of `try_reduce_throws`: It cancels the upstream first and then delivers
  the failure with the error thrown, both inside the call of the element, which then gets max 0
  back; later elements get max 0 back and are dropped without the closure running, and the later end
  is not delivered.
- Whether tryReduce passes a request and a cancel() upstream after its closure threw:
  `try_reduce_throws_then_request` and a holdout probe.
  Answer, from the golden of `try_reduce_throws_then_request`: Neither is passed upstream (no events
  are added).
- Whether tryReduce passes a failure of the upstream on unchanged, as an error of the same type and
  value: `try_reduce_upstream_error_identity` and a holdout probe.
  Answer, from the golden of `try_reduce_upstream_error_identity`: Unchanged: the failure is the
  probe's error type with the value that was sent.

`Publisher.count()`
- What count() asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion: `count_values` and a holdout probe.
  Answer, from the golden of `count_values`: It asks the upstream for an unlimited demand of its own
  right after the subscriber has its subscription, and nothing more for the subscriber's request; it
  hands back max 0 for every element; nothing is delivered before the upstream finishes; at the
  completion the element comes first and then the end.
- What a subscriber of count() receives when the upstream finishes without an element: an element
  and the end, or the end alone: `count_empty`.
  Answer, from the golden of `count_empty`: The subscriber receives 0 and then the end.
- Whether count() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `count_upstream_failure` and a holdout probe.
  Answer, from the golden of `count_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped, and the later end
  is not delivered.
- Whether count() asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `count_demand_in_steps` and a holdout probe.
  Answer, from the golden of `count_demand_in_steps`: It asks the upstream for one unlimited demand
  as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on.
- Whether count() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `count_end_without_demand`.
  Answer, from the golden of `count_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether count() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `count_failure_without_demand`.
  Answer, from the golden of `count_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether count() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `count_cancel` and a holdout probe.
  Answer, from the golden of `count_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What count() passes upstream for a second cancel() and for a request after cancel():
  `count_cancel_twice`.
  Answer, from the golden of `count_cancel_twice`: Only the first cancel() reaches the upstream; the
  second and the request after it pass nothing on.
- What count() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `count_after_completion` and a
  holdout probe.
  Answer, from the golden of `count_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether count() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `count_request_after_completion`.
  Answer, from the golden of `count_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of count() receives is the one the upstream handed over or
  one of its own, and its text: `count_subscription_identity`.
  Answer, from the golden of `count_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Count".
- Whether the subscription a subscriber of count() receives has a text, a mirror, and a playground
  description of its own: `count_subscription_describable`.
  Answer, from the golden of `count_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  count() receives: `count_subscription_mirror`.
  Answer, from the golden of `count_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of count() receives:
  `count_subscription_playground`.
  Answer, from the golden of `count_subscription_playground`: A string, "Count".
- Whether count() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `count_inner_identity`.
  Answer, from the golden of `count_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Count".
- Whether what count() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `count_inner_describable`.
  Answer, from the golden of `count_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what count() subscribes to the
  upstream: `count_inner_mirror`.
  Answer, from the golden of `count_inner_mirror`: The labels are `downstream`, `result`, `initial`,
  `status`, and the display style is none.
- The playground description of what count() subscribes to the upstream: `count_inner_playground`.
  Answer, from the golden of `count_inner_playground`: A string, "Count".
- Whether a subscriber of count() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `count_late_subscription`.
  Answer, from the golden of `count_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What count() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `count_second_subscription`.
  Answer, from the golden of `count_second_subscription`: It cancels the second subscription at once
  and passes nothing of it on.
- Whether count() subscribes to the upstream before a subscriber arrives, and whether the publisher
  it returns holds the upstream it was called on: `count_stored`.
  Answer, from the golden of `count_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by count() over a PassthroughSubject receive:
  `count_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `count_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by count() after the first element
  starts from nothing or shares what the first sink has accumulated: `count_subject_late_sink` and a
  holdout probe.
  Answer, from the golden of `count_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether count() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `count_sequence_demand` and a holdout probe.
  Answer, from the golden of `count_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether count() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `count_releases_on_finish`.
  Answer, from the golden of `count_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether count() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `count_releases_on_cancel`.
  Answer, from the golden of `count_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().

`Publisher.min()`
- What min() asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its comparison of the elements runs: `min_values` and a holdout
  probe.
  Answer, from the golden of `min_values`: It asks the upstream for an unlimited demand of its own
  right after the subscriber has its subscription, and nothing more for the subscriber's request; it
  hands back max 0 for every element; nothing is delivered before the upstream finishes; at the
  completion the element comes first and then the end. `<` runs from the second element on, once as
  each arrives, as `new < kept`, and the new element is kept when it is true.
- What a subscriber of min() receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its comparison of the elements runs: `min_empty`.
  Answer, from the golden of `min_empty`: The subscriber receives the end alone; `<` does not run.
- Whether min() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `min_upstream_failure` and a holdout probe.
  Answer, from the golden of `min_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether min() asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `min_demand_in_steps` and a holdout probe.
  Answer, from the golden of `min_demand_in_steps`: It asks the upstream for one unlimited demand as
  soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether min() delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `min_end_without_demand`.
  Answer, from the golden of `min_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether min() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `min_failure_without_demand`.
  Answer, from the golden of `min_failure_without_demand`: The failure is passed on at once; a later
  request delivers nothing and reaches no upstream.
- Whether min() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `min_cancel` and a holdout probe.
  Answer, from the golden of `min_cancel`: cancel() reaches the upstream once; afterwards an element
  gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What min() passes upstream for a second cancel() and for a request after cancel():
  `min_cancel_twice`.
  Answer, from the golden of `min_cancel_twice`: Only the first cancel() reaches the upstream; the
  second and the request after it pass nothing on.
- What min() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `min_after_completion` and a
  holdout probe.
  Answer, from the golden of `min_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether min() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `min_request_after_completion`.
  Answer, from the golden of `min_request_after_completion`: Neither is passed upstream and nothing
  is delivered (no events are added).
- Whether the subscription a subscriber of min() receives is the one the upstream handed over or one
  of its own, and its text: `min_subscription_identity`.
  Answer, from the golden of `min_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Comparison".
- Whether the subscription a subscriber of min() receives has a text, a mirror, and a playground
  description of its own: `min_subscription_describable`.
  Answer, from the golden of `min_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min() receives: `min_subscription_mirror`.
  Answer, from the golden of `min_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of min() receives:
  `min_subscription_playground`.
  Answer, from the golden of `min_subscription_playground`: A string, "Comparison".
- Whether min() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `min_inner_identity`.
  Answer, from the golden of `min_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Comparison".
- Whether what min() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `min_inner_describable`.
  Answer, from the golden of `min_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what min() subscribes to the
  upstream: `min_inner_mirror`.
  Answer, from the golden of `min_inner_mirror`: The labels are `downstream`, `result`, `initial`,
  `status`, and the display style is none.
- The playground description of what min() subscribes to the upstream: `min_inner_playground`.
  Answer, from the golden of `min_inner_playground`: A string, "Comparison".
- Whether a subscriber of min() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `min_late_subscription`.
  Answer, from the golden of `min_late_subscription`: Only then; right after the subscriber receives
  it, the upstream is asked for an unlimited demand.
- What min() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `min_second_subscription`.
  Answer, from the golden of `min_second_subscription`: It cancels the second subscription at once
  and passes nothing of it on.
- Whether min() subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `min_stored`.
  Answer, from the golden of `min_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by min() over a PassthroughSubject receive, and how often its
  comparison of the elements runs for each element: `min_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `min_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by min() after the first element starts
  from nothing or shares what the first sink has accumulated: `min_subject_late_sink` and a holdout
  probe.
  Answer, from the golden of `min_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether min() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `min_sequence_demand` and a holdout probe.
  Answer, from the golden of `min_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether min() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_releases_on_finish`.
  Answer, from the golden of `min_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether min() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `min_releases_on_cancel`.
  Answer, from the golden of `min_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().
- Which of three elements that are equal in the order min() delivers (the first, the last, or
  another), and with which operands and in which order its comparison of the elements runs:
  `min_ties` and a holdout probe.
  Answer, from the golden of `min_ties`: It delivers the first of the three, since the comparison is
  false for equal elements and the new element is kept only when it is true. `<` runs from the
  second element on, once as each arrives, as `new < kept`, and the new element is kept when it is
  true.

`Publisher.max()`
- What max() asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its comparison of the elements runs: `max_values` and a holdout
  probe.
  Answer, from the golden of `max_values`: It asks the upstream for an unlimited demand of its own
  right after the subscriber has its subscription, and nothing more for the subscriber's request; it
  hands back max 0 for every element; nothing is delivered before the upstream finishes; at the
  completion the element comes first and then the end. `<` runs from the second element on, once as
  each arrives, as `kept < new`, and the new element is kept when it is true.
- What a subscriber of max() receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its comparison of the elements runs: `max_empty`.
  Answer, from the golden of `max_empty`: The subscriber receives the end alone; `<` does not run.
- Whether max() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `max_upstream_failure` and a holdout probe.
  Answer, from the golden of `max_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether max() asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `max_demand_in_steps` and a holdout probe.
  Answer, from the golden of `max_demand_in_steps`: It asks the upstream for one unlimited demand as
  soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether max() delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `max_end_without_demand`.
  Answer, from the golden of `max_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether max() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `max_failure_without_demand`.
  Answer, from the golden of `max_failure_without_demand`: The failure is passed on at once; a later
  request delivers nothing and reaches no upstream.
- Whether max() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `max_cancel` and a holdout probe.
  Answer, from the golden of `max_cancel`: cancel() reaches the upstream once; afterwards an element
  gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What max() passes upstream for a second cancel() and for a request after cancel():
  `max_cancel_twice`.
  Answer, from the golden of `max_cancel_twice`: Only the first cancel() reaches the upstream; the
  second and the request after it pass nothing on.
- What max() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `max_after_completion` and a
  holdout probe.
  Answer, from the golden of `max_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether max() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `max_request_after_completion`.
  Answer, from the golden of `max_request_after_completion`: Neither is passed upstream and nothing
  is delivered (no events are added).
- Whether the subscription a subscriber of max() receives is the one the upstream handed over or one
  of its own, and its text: `max_subscription_identity`.
  Answer, from the golden of `max_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Comparison".
- Whether the subscription a subscriber of max() receives has a text, a mirror, and a playground
  description of its own: `max_subscription_describable`.
  Answer, from the golden of `max_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max() receives: `max_subscription_mirror`.
  Answer, from the golden of `max_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of max() receives:
  `max_subscription_playground`.
  Answer, from the golden of `max_subscription_playground`: A string, "Comparison".
- Whether max() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `max_inner_identity`.
  Answer, from the golden of `max_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Comparison".
- Whether what max() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `max_inner_describable`.
  Answer, from the golden of `max_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what max() subscribes to the
  upstream: `max_inner_mirror`.
  Answer, from the golden of `max_inner_mirror`: The labels are `downstream`, `result`, `initial`,
  `status`, and the display style is none.
- The playground description of what max() subscribes to the upstream: `max_inner_playground`.
  Answer, from the golden of `max_inner_playground`: A string, "Comparison".
- Whether a subscriber of max() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `max_late_subscription`.
  Answer, from the golden of `max_late_subscription`: Only then; right after the subscriber receives
  it, the upstream is asked for an unlimited demand.
- What max() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `max_second_subscription`.
  Answer, from the golden of `max_second_subscription`: It cancels the second subscription at once
  and passes nothing of it on.
- Whether max() subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `max_stored`.
  Answer, from the golden of `max_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by max() over a PassthroughSubject receive, and how often its
  comparison of the elements runs for each element: `max_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `max_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by max() after the first element starts
  from nothing or shares what the first sink has accumulated: `max_subject_late_sink` and a holdout
  probe.
  Answer, from the golden of `max_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether max() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `max_sequence_demand` and a holdout probe.
  Answer, from the golden of `max_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether max() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_releases_on_finish`.
  Answer, from the golden of `max_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether max() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `max_releases_on_cancel`.
  Answer, from the golden of `max_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().
- Which of three elements that are equal in the order max() delivers (the first, the last, or
  another), and with which operands and in which order its comparison of the elements runs:
  `max_ties` and a holdout probe.
  Answer, from the golden of `max_ties`: It delivers the first of the three, since the comparison is
  false for equal elements and the new element is kept only when it is true. `<` runs from the
  second element on, once as each arrives, as `kept < new`, and the new element is kept when it is
  true.

`Publisher.min(by:)`
- What min(by:) asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `min_by_values` and a holdout probe.
  Answer, from the golden of `min_by_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs from the second
  element on, once as each arrives, with the new element first and the element kept so far second,
  and the new element is kept when it returns true.
- What a subscriber of min(by:) receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `min_by_empty`.
  Answer, from the golden of `min_by_empty`: The subscriber receives the end alone; the closure does
  not run.
- Whether min(by:) delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `min_by_upstream_failure` and a holdout probe.
  Answer, from the golden of `min_by_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether min(by:) asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `min_by_demand_in_steps` and a holdout probe.
  Answer, from the golden of `min_by_demand_in_steps`: It asks the upstream for one unlimited demand
  as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether min(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `min_by_end_without_demand`.
  Answer, from the golden of `min_by_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether min(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `min_by_failure_without_demand`.
  Answer, from the golden of `min_by_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether min(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `min_by_cancel` and a holdout probe.
  Answer, from the golden of `min_by_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What min(by:) passes upstream for a second cancel() and for a request after cancel():
  `min_by_cancel_twice`.
  Answer, from the golden of `min_by_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What min(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `min_by_after_completion` and a
  holdout probe.
  Answer, from the golden of `min_by_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether min(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `min_by_request_after_completion`.
  Answer, from the golden of `min_by_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of min(by:) receives is the one the upstream handed over or
  one of its own, and its text: `min_by_subscription_identity`.
  Answer, from the golden of `min_by_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Comparison".
- Whether the subscription a subscriber of min(by:) receives has a text, a mirror, and a playground
  description of its own: `min_by_subscription_describable`.
  Answer, from the golden of `min_by_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min(by:) receives: `min_by_subscription_mirror`.
  Answer, from the golden of `min_by_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of min(by:) receives:
  `min_by_subscription_playground`.
  Answer, from the golden of `min_by_subscription_playground`: A string, "Comparison".
- Whether min(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `min_by_inner_identity`.
  Answer, from the golden of `min_by_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Comparison".
- Whether what min(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `min_by_inner_describable`.
  Answer, from the golden of `min_by_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what min(by:) subscribes to the
  upstream: `min_by_inner_mirror`.
  Answer, from the golden of `min_by_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what min(by:) subscribes to the upstream: `min_by_inner_playground`.
  Answer, from the golden of `min_by_inner_playground`: A string, "Comparison".
- Whether a subscriber of min(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `min_by_late_subscription`.
  Answer, from the golden of `min_by_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What min(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `min_by_second_subscription`.
  Answer, from the golden of `min_by_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether min(by:) subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `min_by_stored`.
  Answer, from the golden of `min_by_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by min(by:) over a PassthroughSubject receive, and how often
  its closure runs for each element: `min_by_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `min_by_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by min(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `min_by_subject_late_sink` and
  a holdout probe.
  Answer, from the golden of `min_by_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether min(by:) over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `min_by_sequence_demand` and a holdout probe.
  Answer, from the golden of `min_by_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether min(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_by_releases_on_finish`.
  Answer, from the golden of `min_by_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether min(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `min_by_releases_on_cancel`.
  Answer, from the golden of `min_by_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().
- Which of three elements that are equal in the order min(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `min_by_ties` and a holdout
  probe.
  Answer, from the golden of `min_by_ties`: It delivers the first of the three, since the comparison
  is false for equal elements and the new element is kept only when it is true. The closure runs
  from the second element on, once as each arrives, with the new element first and the element kept
  so far second, and the new element is kept when it returns true.
- With which operands and in which order the closure runs for each element: `min_by_page_example`.
  Answer, from the golden of `min_by_page_example`: The closure runs as `(new, kept)` from the
  second element on: (12, 5), (1, 5), (8, 1), (13, 1); 1 is delivered.

`Publisher.max(by:)`
- What max(by:) asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `max_by_values` and a holdout probe.
  Answer, from the golden of `max_by_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs from the second
  element on, once as each arrives, with the element kept so far first and the new element second,
  and the new element is kept when it returns true.
- What a subscriber of max(by:) receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `max_by_empty`.
  Answer, from the golden of `max_by_empty`: The subscriber receives the end alone; the closure does
  not run.
- Whether max(by:) delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `max_by_upstream_failure` and a holdout probe.
  Answer, from the golden of `max_by_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether max(by:) asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `max_by_demand_in_steps` and a holdout probe.
  Answer, from the golden of `max_by_demand_in_steps`: It asks the upstream for one unlimited demand
  as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether max(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `max_by_end_without_demand`.
  Answer, from the golden of `max_by_end_without_demand`: It holds its element and the end until the
  first request and then delivers both; a second request delivers nothing.
- Whether max(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `max_by_failure_without_demand`.
  Answer, from the golden of `max_by_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether max(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `max_by_cancel` and a holdout probe.
  Answer, from the golden of `max_by_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What max(by:) passes upstream for a second cancel() and for a request after cancel():
  `max_by_cancel_twice`.
  Answer, from the golden of `max_by_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What max(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `max_by_after_completion` and a
  holdout probe.
  Answer, from the golden of `max_by_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether max(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `max_by_request_after_completion`.
  Answer, from the golden of `max_by_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of max(by:) receives is the one the upstream handed over or
  one of its own, and its text: `max_by_subscription_identity`.
  Answer, from the golden of `max_by_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Comparison".
- Whether the subscription a subscriber of max(by:) receives has a text, a mirror, and a playground
  description of its own: `max_by_subscription_describable`.
  Answer, from the golden of `max_by_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max(by:) receives: `max_by_subscription_mirror`.
  Answer, from the golden of `max_by_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of max(by:) receives:
  `max_by_subscription_playground`.
  Answer, from the golden of `max_by_subscription_playground`: A string, "Comparison".
- Whether max(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `max_by_inner_identity`.
  Answer, from the golden of `max_by_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Comparison".
- Whether what max(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `max_by_inner_describable`.
  Answer, from the golden of `max_by_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what max(by:) subscribes to the
  upstream: `max_by_inner_mirror`.
  Answer, from the golden of `max_by_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what max(by:) subscribes to the upstream: `max_by_inner_playground`.
  Answer, from the golden of `max_by_inner_playground`: A string, "Comparison".
- Whether a subscriber of max(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `max_by_late_subscription`.
  Answer, from the golden of `max_by_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What max(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `max_by_second_subscription`.
  Answer, from the golden of `max_by_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether max(by:) subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `max_by_stored`.
  Answer, from the golden of `max_by_stored`: It does not subscribe before a subscriber arrives, and
  the publisher holds that upstream.
- What two sinks on one publisher made by max(by:) over a PassthroughSubject receive, and how often
  its closure runs for each element: `max_by_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `max_by_subject_two_sinks`: Each sink receives the whole result and the
  end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by max(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `max_by_subject_late_sink` and
  a holdout probe.
  Answer, from the golden of `max_by_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether max(by:) over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `max_by_sequence_demand` and a holdout probe.
  Answer, from the golden of `max_by_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether max(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_by_releases_on_finish`.
  Answer, from the golden of `max_by_releases_on_finish`: It keeps the subscriber: the subscriber is
  still alive after the completion.
- Whether max(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `max_by_releases_on_cancel`.
  Answer, from the golden of `max_by_releases_on_cancel`: It keeps the subscriber: the subscriber is
  still alive after cancel().
- Which of three elements that are equal in the order max(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `max_by_ties` and a holdout
  probe.
  Answer, from the golden of `max_by_ties`: It delivers the first of the three, since the comparison
  is false for equal elements and the new element is kept only when it is true. The closure runs
  from the second element on, once as each arrives, with the element kept so far first and the new
  element second, and the new element is kept when it returns true.
- Whether that outcome holds, since the parameter is described as true for operands in increasing
  order and the example's closure is true for decreasing ones: `max_by_page_example`.
  Answer, from the golden of `max_by_page_example`: It does not hold: with the page's closure, which
  is true for decreasing operands, the smallest element (1) is delivered, not the greatest; the
  closure runs as `(kept, new)`. With a closure that is true for increasing operands,
  `max_by_values` delivers the largest. The page's example contradicts its own description of the
  result.

`Publisher.tryMin(by:)`
- What tryMin(by:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_min_values` and a holdout
  probe.
  Answer, from the golden of `try_min_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs from the second
  element on, once as each arrives, with the new element first and the element kept so far second,
  and the new element is kept when it returns true.
- What a subscriber of tryMin(by:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_min_empty`.
  Answer, from the golden of `try_min_empty`: The subscriber receives the end alone; the closure
  does not run.
- Whether tryMin(by:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_min_upstream_failure` and a holdout
  probe.
  Answer, from the golden of `try_min_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether tryMin(by:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_min_demand_in_steps` and a holdout probe.
  Answer, from the golden of `try_min_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether tryMin(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_min_end_without_demand`.
  Answer, from the golden of `try_min_end_without_demand`: It holds its element and the end until
  the first request and then delivers both; a second request delivers nothing.
- Whether tryMin(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_min_failure_without_demand`.
  Answer, from the golden of `try_min_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether tryMin(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_min_cancel` and a holdout probe.
  Answer, from the golden of `try_min_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What tryMin(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_min_cancel_twice`.
  Answer, from the golden of `try_min_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What tryMin(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_min_after_completion` and a holdout probe.
  Answer, from the golden of `try_min_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether tryMin(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_min_request_after_completion`.
  Answer, from the golden of `try_min_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of tryMin(by:) receives is the one the upstream handed over
  or one of its own, and its text: `try_min_subscription_identity`.
  Answer, from the golden of `try_min_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "TryComparison".
- Whether the subscription a subscriber of tryMin(by:) receives has a text, a mirror, and a
  playground description of its own: `try_min_subscription_describable`.
  Answer, from the golden of `try_min_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMin(by:) receives: `try_min_subscription_mirror`.
  Answer, from the golden of `try_min_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of tryMin(by:) receives:
  `try_min_subscription_playground`.
  Answer, from the golden of `try_min_subscription_playground`: A string, "TryComparison".
- Whether tryMin(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_min_inner_identity`.
  Answer, from the golden of `try_min_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "TryComparison".
- Whether what tryMin(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_min_inner_describable`.
  Answer, from the golden of `try_min_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what tryMin(by:) subscribes to
  the upstream: `try_min_inner_mirror`.
  Answer, from the golden of `try_min_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what tryMin(by:) subscribes to the upstream:
  `try_min_inner_playground`.
  Answer, from the golden of `try_min_inner_playground`: A string, "TryComparison".
- Whether a subscriber of tryMin(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_min_late_subscription`.
  Answer, from the golden of `try_min_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What tryMin(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_min_second_subscription`.
  Answer, from the golden of `try_min_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether tryMin(by:) subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on: `try_min_stored`.
  Answer, from the golden of `try_min_stored`: It does not subscribe before a subscriber arrives,
  and the publisher holds that upstream.
- What two sinks on one publisher made by tryMin(by:) over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_min_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `try_min_subject_two_sinks`: Each sink receives the whole result and
  the end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by tryMin(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `try_min_subject_late_sink` and
  a holdout probe.
  Answer, from the golden of `try_min_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether tryMin(by:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_min_sequence_demand` and a holdout probe.
  Answer, from the golden of `try_min_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether tryMin(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_min_releases_on_finish`.
  Answer, from the golden of `try_min_releases_on_finish`: It keeps the subscriber: the subscriber
  is still alive after the completion.
- Whether tryMin(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_min_releases_on_cancel`.
  Answer, from the golden of `try_min_releases_on_cancel`: It keeps the subscriber: the subscriber
  is still alive after cancel().
- Whether tryMin(by:) cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_min_throws` and a holdout probe.
  Answer, from the golden of `try_min_throws`: It cancels the upstream first and then delivers the
  failure with the error thrown, both inside the call of the element, which then gets max 0 back;
  later elements get max 0 back and are dropped without the closure running, and the later end is
  not delivered.
- Whether tryMin(by:) passes a request and a cancel() upstream after its closure threw:
  `try_min_throws_then_request` and a holdout probe.
  Answer, from the golden of `try_min_throws_then_request`: Neither is passed upstream (no events
  are added).
- Whether tryMin(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_min_upstream_error_identity` and a holdout probe.
  Answer, from the golden of `try_min_upstream_error_identity`: Unchanged: the failure is the
  probe's error type with the value that was sent.
- Which of three elements that are equal in the order tryMin(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `try_min_ties` and a
  holdout probe.
  Answer, from the golden of `try_min_ties`: It delivers the first of the three, since the
  comparison is false for equal elements and the new element is kept only when it is true. The
  closure runs from the second element on, once as each arrives, with the new element first and the
  element kept so far second, and the new element is kept when it returns true.
- With which operands the closure runs before it throws, and whether the page's outcome holds at
  all, since it does only if the odd element reaches the closure as the first operand:
  `try_min_page_example`.
  Answer, from the golden of `try_min_page_example`: The closure runs as `(new, kept)`: (10, 0), (6,
  0), (13, 0); it throws at 13, the upstream is cancelled, and the failure is delivered, as the page
  says.

`Publisher.tryMax(by:)`
- What tryMax(by:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_max_values` and a holdout
  probe.
  Answer, from the golden of `try_max_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs from the second
  element on, once as each arrives, with the element kept so far first and the new element second,
  and the new element is kept when it returns true.
- What a subscriber of tryMax(by:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_max_empty`.
  Answer, from the golden of `try_max_empty`: The subscriber receives the end alone; the closure
  does not run.
- Whether tryMax(by:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_max_upstream_failure` and a holdout
  probe.
  Answer, from the golden of `try_max_upstream_failure`: Only the failure is delivered, at once, and
  nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether tryMax(by:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_max_demand_in_steps` and a holdout probe.
  Answer, from the golden of `try_max_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether tryMax(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_max_end_without_demand`.
  Answer, from the golden of `try_max_end_without_demand`: It holds its element and the end until
  the first request and then delivers both; a second request delivers nothing.
- Whether tryMax(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_max_failure_without_demand`.
  Answer, from the golden of `try_max_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether tryMax(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_max_cancel` and a holdout probe.
  Answer, from the golden of `try_max_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What tryMax(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_max_cancel_twice`.
  Answer, from the golden of `try_max_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What tryMax(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_max_after_completion` and a holdout probe.
  Answer, from the golden of `try_max_after_completion`: Nothing: the element gets max 0 back and is
  dropped, and the second completion is not delivered.
- Whether tryMax(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_max_request_after_completion`.
  Answer, from the golden of `try_max_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of tryMax(by:) receives is the one the upstream handed over
  or one of its own, and its text: `try_max_subscription_identity`.
  Answer, from the golden of `try_max_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "TryComparison".
- Whether the subscription a subscriber of tryMax(by:) receives has a text, a mirror, and a
  playground description of its own: `try_max_subscription_describable`.
  Answer, from the golden of `try_max_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMax(by:) receives: `try_max_subscription_mirror`.
  Answer, from the golden of `try_max_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of tryMax(by:) receives:
  `try_max_subscription_playground`.
  Answer, from the golden of `try_max_subscription_playground`: A string, "TryComparison".
- Whether tryMax(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_max_inner_identity`.
  Answer, from the golden of `try_max_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "TryComparison".
- Whether what tryMax(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_max_inner_describable`.
  Answer, from the golden of `try_max_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what tryMax(by:) subscribes to
  the upstream: `try_max_inner_mirror`.
  Answer, from the golden of `try_max_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what tryMax(by:) subscribes to the upstream:
  `try_max_inner_playground`.
  Answer, from the golden of `try_max_inner_playground`: A string, "TryComparison".
- Whether a subscriber of tryMax(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_max_late_subscription`.
  Answer, from the golden of `try_max_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What tryMax(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_max_second_subscription`.
  Answer, from the golden of `try_max_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether tryMax(by:) subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on: `try_max_stored`.
  Answer, from the golden of `try_max_stored`: It does not subscribe before a subscriber arrives,
  and the publisher holds that upstream.
- What two sinks on one publisher made by tryMax(by:) over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_max_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `try_max_subject_two_sinks`: Each sink receives the whole result and
  the end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by tryMax(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `try_max_subject_late_sink` and
  a holdout probe.
  Answer, from the golden of `try_max_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether tryMax(by:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_max_sequence_demand` and a holdout probe.
  Answer, from the golden of `try_max_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether tryMax(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_max_releases_on_finish`.
  Answer, from the golden of `try_max_releases_on_finish`: It keeps the subscriber: the subscriber
  is still alive after the completion.
- Whether tryMax(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_max_releases_on_cancel`.
  Answer, from the golden of `try_max_releases_on_cancel`: It keeps the subscriber: the subscriber
  is still alive after cancel().
- Whether tryMax(by:) cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_max_throws` and a holdout probe.
  Answer, from the golden of `try_max_throws`: It cancels the upstream first and then delivers the
  failure with the error thrown, both inside the call of the element, which then gets max 0 back;
  later elements get max 0 back and are dropped without the closure running, and the later end is
  not delivered.
- Whether tryMax(by:) passes a request and a cancel() upstream after its closure threw:
  `try_max_throws_then_request` and a holdout probe.
  Answer, from the golden of `try_max_throws_then_request`: Neither is passed upstream (no events
  are added).
- Whether tryMax(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_max_upstream_error_identity` and a holdout probe.
  Answer, from the golden of `try_max_upstream_error_identity`: Unchanged: the failure is the
  probe's error type with the value that was sent.
- Which of three elements that are equal in the order tryMax(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `try_max_ties` and a
  holdout probe.
  Answer, from the golden of `try_max_ties`: It delivers the first of the three, since the
  comparison is false for equal elements and the new element is kept only when it is true. The
  closure runs from the second element on, once as each arrives, with the element kept so far first
  and the new element second, and the new element is kept when it returns true.
- With which operands the closure runs before it throws, and whether the page's outcome holds at
  all, since it does only if the odd element reaches the closure as the first operand:
  `try_max_page_example`.
  Answer, from the golden of `try_max_page_example`: The closure runs as `(kept, new)`, so 0 stays
  the first operand throughout and the closure never throws: the publisher delivers 0 and finishes.
  The page's claim that the example ends in a failure does not hold in the simulator.

`Publisher.contains(_:)`
- What contains(_:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its comparison of the elements runs:
  `contains_values` and a holdout probe.
  Answer, from the golden of `contains_values`: It asks the upstream for an unlimited demand of its
  own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. `==` runs once for each element as it
  arrives, with the element on the left and the element given on the right.
- What a subscriber of contains(_:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its comparison of the elements runs:
  `contains_empty`.
  Answer, from the golden of `contains_empty`: The subscriber receives false and then the end; `==`
  does not run.
- Whether contains(_:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `contains_upstream_failure` and a holdout
  probe.
  Answer, from the golden of `contains_upstream_failure`: Only the failure is delivered, at once,
  and nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether contains(_:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `contains_demand_in_steps` and a holdout probe.
  Answer, from the golden of `contains_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on.
- Whether contains(_:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `contains_end_without_demand`.
  Answer, from the golden of `contains_end_without_demand`: It holds its element and the end until
  the first request and then delivers both; a second request delivers nothing.
- Whether contains(_:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `contains_failure_without_demand`.
  Answer, from the golden of `contains_failure_without_demand`: The failure is passed on at once; a
  later request delivers nothing and reaches no upstream.
- Whether contains(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `contains_cancel` and a holdout probe.
  Answer, from the golden of `contains_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What contains(_:) passes upstream for a second cancel() and for a request after cancel():
  `contains_cancel_twice`.
  Answer, from the golden of `contains_cancel_twice`: Only the first cancel() reaches the upstream;
  the second and the request after it pass nothing on.
- What contains(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `contains_after_completion` and a holdout probe.
  Answer, from the golden of `contains_after_completion`: Nothing: the element gets max 0 back and
  is dropped, and the second completion is not delivered.
- Whether contains(_:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `contains_request_after_completion`.
  Answer, from the golden of `contains_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of contains(_:) receives is the one the upstream handed over
  or one of its own, and its text: `contains_subscription_identity`.
  Answer, from the golden of `contains_subscription_identity`: It is an object of its own, not the
  upstream's, with the text "Contains".
- Whether the subscription a subscriber of contains(_:) receives has a text, a mirror, and a
  playground description of its own: `contains_subscription_describable`.
  Answer, from the golden of `contains_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(_:) receives: `contains_subscription_mirror`.
  Answer, from the golden of `contains_subscription_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of contains(_:) receives:
  `contains_subscription_playground`.
  Answer, from the golden of `contains_subscription_playground`: A string, "Contains".
- Whether contains(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `contains_inner_identity`.
  Answer, from the golden of `contains_inner_identity`: An object of its own, the same kind as the
  subscription the subscriber receives, with the text "Contains".
- Whether what contains(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_inner_describable`.
  Answer, from the golden of `contains_inner_describable`: It has a text, a mirror, and a playground
  description, and it is a subscription.
- The labels of the children and the display style of the mirror of what contains(_:) subscribes to
  the upstream: `contains_inner_mirror`.
  Answer, from the golden of `contains_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what contains(_:) subscribes to the upstream:
  `contains_inner_playground`.
  Answer, from the golden of `contains_inner_playground`: A string, "Contains".
- Whether a subscriber of contains(_:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `contains_late_subscription`.
  Answer, from the golden of `contains_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What contains(_:) does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `contains_second_subscription`.
  Answer, from the golden of `contains_second_subscription`: It cancels the second subscription at
  once and passes nothing of it on.
- Whether contains(_:) subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `contains_stored`.
  Answer, from the golden of `contains_stored`: It does not subscribe before a subscriber arrives,
  and the publisher holds that upstream.
- What two sinks on one publisher made by contains(_:) over a PassthroughSubject receive, and how
  often its comparison of the elements runs for each element: `contains_subject_two_sinks` and a
  holdout probe.
  Answer, from the golden of `contains_subject_two_sinks`: Each sink receives the whole result and
  the end on its own; where there is a closure or a comparison, it runs once for each sink at each
  element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by contains(_:) after the first element
  starts from nothing or shares what the first sink has accumulated: `contains_subject_late_sink`
  and a holdout probe.
  Answer, from the golden of `contains_subject_late_sink`: The second sink starts from nothing: its
  result covers only the elements sent after it subscribed.
- Whether contains(_:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `contains_sequence_demand` and a holdout probe.
  Answer, from the golden of `contains_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether contains(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `contains_releases_on_finish`.
  Answer, from the golden of `contains_releases_on_finish`: It keeps the subscriber: the subscriber
  is still alive after the completion.
- Whether contains(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_releases_on_cancel`.
  Answer, from the golden of `contains_releases_on_cancel`: It keeps the subscriber: the subscriber
  is still alive after cancel().
- Whether contains(_:) cancels the upstream at that element, in which order the element, the end,
  and the cancel() come, what it hands back to the upstream for that element, and what it does with
  an element and a completion the upstream sends afterwards: `contains_early_result` and a holdout
  probe.
  Answer, from the golden of `contains_early_result`: At that element it cancels the upstream, then
  delivers true and then the end, all inside the call of the element, which then gets max 0 back; a
  later element gets max 0 back and is dropped without the closure running, and the later end is not
  delivered.
- Whether contains(_:) passes a request and a cancel() upstream after it delivered its result before
  the upstream finished: `contains_early_result_then_request`.
  Answer, from the golden of `contains_early_result_then_request`: Neither is passed upstream (no
  events are added).

`Publisher.contains(where:)`
- What contains(where:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `contains_where_values` and a
  holdout probe.
  Answer, from the golden of `contains_where_values`: It asks the upstream for an unlimited demand
  of its own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs once for each element
  as it arrives.
- What a subscriber of contains(where:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `contains_where_empty`.
  Answer, from the golden of `contains_where_empty`: The subscriber receives false and then the end;
  the closure does not run.
- Whether contains(where:) delivers what it holds before the failure, and what it does with an
  element and a normal end the upstream sends after the failure: `contains_where_upstream_failure`
  and a holdout probe.
  Answer, from the golden of `contains_where_upstream_failure`: Only the failure is delivered, at
  once, and nothing of what was held; afterwards the element gets max 0 back and is dropped without
  the closure running, and the later end is not delivered.
- Whether contains(where:) asks the upstream for anything before its subscriber requests, and what
  it asks for at a first request of a number, at a second request of a number, and at an unlimited
  one: each request passed on, each replaced by an unlimited one, one request only, or none:
  `contains_where_demand_in_steps` and a holdout probe.
  Answer, from the golden of `contains_where_demand_in_steps`: It asks the upstream for one
  unlimited demand as soon as the subscriber has its subscription, before any request, and passes
  none of the subscriber's requests on.
- Whether contains(where:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `contains_where_end_without_demand`.
  Answer, from the golden of `contains_where_end_without_demand`: It holds its element and the end
  until the first request and then delivers both; a second request delivers nothing.
- Whether contains(where:) passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `contains_where_failure_without_demand`.
  Answer, from the golden of `contains_where_failure_without_demand`: The failure is passed on at
  once; a later request delivers nothing and reaches no upstream.
- Whether contains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its closure still runs and whether the
  subscriber receives anything: `contains_where_cancel` and a holdout probe.
  Answer, from the golden of `contains_where_cancel`: cancel() reaches the upstream once; afterwards
  an element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What contains(where:) passes upstream for a second cancel() and for a request after cancel():
  `contains_where_cancel_twice`.
  Answer, from the golden of `contains_where_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What contains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `contains_where_after_completion` and a holdout probe.
  Answer, from the golden of `contains_where_after_completion`: Nothing: the element gets max 0 back
  and is dropped, and the second completion is not delivered.
- Whether contains(where:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `contains_where_request_after_completion`.
  Answer, from the golden of `contains_where_request_after_completion`: Neither is passed upstream
  and nothing is delivered (no events are added).
- Whether the subscription a subscriber of contains(where:) receives is the one the upstream handed
  over or one of its own, and its text: `contains_where_subscription_identity`.
  Answer, from the golden of `contains_where_subscription_identity`: It is an object of its own, not
  the upstream's, with the text "ContainsWhere".
- Whether the subscription a subscriber of contains(where:) receives has a text, a mirror, and a
  playground description of its own: `contains_where_subscription_describable`.
  Answer, from the golden of `contains_where_subscription_describable`: It has a text, a mirror, and
  a playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(where:) receives: `contains_where_subscription_mirror`.
  Answer, from the golden of `contains_where_subscription_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of contains(where:) receives:
  `contains_where_subscription_playground`.
  Answer, from the golden of `contains_where_subscription_playground`: A string, "ContainsWhere".
- Whether contains(where:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `contains_where_inner_identity`.
  Answer, from the golden of `contains_where_inner_identity`: An object of its own, the same kind as
  the subscription the subscriber receives, with the text "ContainsWhere".
- Whether what contains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_where_inner_describable`.
  Answer, from the golden of `contains_where_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what contains(where:) subscribes
  to the upstream: `contains_where_inner_mirror`.
  Answer, from the golden of `contains_where_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what contains(where:) subscribes to the upstream:
  `contains_where_inner_playground`.
  Answer, from the golden of `contains_where_inner_playground`: A string, "ContainsWhere".
- Whether a subscriber of contains(where:) receives a subscription before the upstream hands one
  over or only then, and what the upstream is asked for when it does:
  `contains_where_late_subscription`.
  Answer, from the golden of `contains_where_late_subscription`: Only then; right after the
  subscriber receives it, the upstream is asked for an unlimited demand.
- What contains(where:) does with a second subscription the upstream hands over: whether it passes
  it on, requests from it, cancels it, or ignores it: `contains_where_second_subscription`.
  Answer, from the golden of `contains_where_second_subscription`: It cancels the second
  subscription at once and passes nothing of it on.
- Whether contains(where:) subscribes to the upstream or runs its closure before a subscriber
  arrives, and whether the publisher it returns holds the upstream it was called on:
  `contains_where_stored`.
  Answer, from the golden of `contains_where_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by contains(where:) over a PassthroughSubject receive, and
  how often its closure runs for each element: `contains_where_subject_two_sinks` and a holdout
  probe.
  Answer, from the golden of `contains_where_subject_two_sinks`: Each sink receives the whole result
  and the end on its own; where there is a closure or a comparison, it runs once for each sink at
  each element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by contains(where:) after the first
  element starts from nothing or shares what the first sink has accumulated:
  `contains_where_subject_late_sink` and a holdout probe.
  Answer, from the golden of `contains_where_subject_late_sink`: The second sink starts from
  nothing: its result covers only the elements sent after it subscribed.
- Whether contains(where:) over a sequence publisher consumes the sequence when it is subscribed to
  or only once its subscriber requests, and what the subscriber receives for a demand of one:
  `contains_where_sequence_demand` and a holdout probe.
  Answer, from the golden of `contains_where_sequence_demand`: The sequence is consumed as soon as
  the subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether contains(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `contains_where_releases_on_finish`.
  Answer, from the golden of `contains_where_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether contains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_where_releases_on_cancel`.
  Answer, from the golden of `contains_where_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether contains(where:) cancels the upstream at that element, in which order the element, the
  end, and the cancel() come, what it hands back to the upstream for that element, and what it does
  with an element and a completion the upstream sends afterwards: `contains_where_early_result` and
  a holdout probe.
  Answer, from the golden of `contains_where_early_result`: At that element it cancels the upstream,
  then delivers true and then the end, all inside the call of the element, which then gets max 0
  back; a later element gets max 0 back and is dropped without the closure running, and the later
  end is not delivered.
- Whether contains(where:) passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `contains_where_early_result_then_request`.
  Answer, from the golden of `contains_where_early_result_then_request`: Neither is passed upstream
  (no events are added).

`Publisher.tryContains(where:)`
- What tryContains(where:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_contains_where_values` and
  a holdout probe.
  Answer, from the golden of `try_contains_where_values`: It asks the upstream for an unlimited
  demand of its own right after the subscriber has its subscription, and nothing more for the
  subscriber's request; it hands back max 0 for every element; nothing is delivered before the
  upstream finishes; at the completion the element comes first and then the end. The closure runs
  once for each element as it arrives.
- What a subscriber of tryContains(where:) receives when the upstream finishes without an element:
  an element and the end, or the end alone, and whether its closure runs:
  `try_contains_where_empty`.
  Answer, from the golden of `try_contains_where_empty`: The subscriber receives false and then the
  end; the closure does not run.
- Whether tryContains(where:) delivers what it holds before the failure, and what it does with an
  element and a normal end the upstream sends after the failure:
  `try_contains_where_upstream_failure` and a holdout probe.
  Answer, from the golden of `try_contains_where_upstream_failure`: Only the failure is delivered,
  at once, and nothing of what was held; afterwards the element gets max 0 back and is dropped
  without the closure running, and the later end is not delivered.
- Whether tryContains(where:) asks the upstream for anything before its subscriber requests, and
  what it asks for at a first request of a number, at a second request of a number, and at an
  unlimited one: each request passed on, each replaced by an unlimited one, one request only, or
  none: `try_contains_where_demand_in_steps` and a holdout probe.
  Answer, from the golden of `try_contains_where_demand_in_steps`: It asks the upstream for one
  unlimited demand as soon as the subscriber has its subscription, before any request, and passes
  none of the subscriber's requests on.
- Whether tryContains(where:) delivers its element and the end at once, holds them until its
  subscriber requests, or never delivers them, when the upstream finishes before the subscriber
  requested anything, and what a second request then does: `try_contains_where_end_without_demand`.
  Answer, from the golden of `try_contains_where_end_without_demand`: It holds its element and the
  end until the first request and then delivers both; a second request delivers nothing.
- Whether tryContains(where:) passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `try_contains_where_failure_without_demand`.
  Answer, from the golden of `try_contains_where_failure_without_demand`: The failure is passed on
  at once; a later request delivers nothing and reaches no upstream.
- Whether tryContains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its closure still runs and whether the
  subscriber receives anything: `try_contains_where_cancel` and a holdout probe.
  Answer, from the golden of `try_contains_where_cancel`: cancel() reaches the upstream once;
  afterwards an element gets max 0 back and is dropped, and the subscriber receives nothing, not
  even the end.
- What tryContains(where:) passes upstream for a second cancel() and for a request after cancel():
  `try_contains_where_cancel_twice`.
  Answer, from the golden of `try_contains_where_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What tryContains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_contains_where_after_completion` and a holdout probe.
  Answer, from the golden of `try_contains_where_after_completion`: Nothing: the element gets max 0
  back and is dropped, and the second completion is not delivered.
- Whether tryContains(where:) passes a request and a cancel() upstream, or delivers anything, after
  the upstream finished and the end was delivered: `try_contains_where_request_after_completion`.
  Answer, from the golden of `try_contains_where_request_after_completion`: Neither is passed
  upstream and nothing is delivered (no events are added).
- Whether the subscription a subscriber of tryContains(where:) receives is the one the upstream
  handed over or one of its own, and its text: `try_contains_where_subscription_identity`.
  Answer, from the golden of `try_contains_where_subscription_identity`: It is an object of its own,
  not the upstream's, with the text "TryContainsWhere".
- Whether the subscription a subscriber of tryContains(where:) receives has a text, a mirror, and a
  playground description of its own: `try_contains_where_subscription_describable`.
  Answer, from the golden of `try_contains_where_subscription_describable`: It has a text, a mirror,
  and a playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryContains(where:) receives: `try_contains_where_subscription_mirror`.
  Answer, from the golden of `try_contains_where_subscription_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of tryContains(where:) receives:
  `try_contains_where_subscription_playground`.
  Answer, from the golden of `try_contains_where_subscription_playground`: A string,
  "TryContainsWhere".
- Whether tryContains(where:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `try_contains_where_inner_identity`.
  Answer, from the golden of `try_contains_where_inner_identity`: An object of its own, the same
  kind as the subscription the subscriber receives, with the text "TryContainsWhere".
- Whether what tryContains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_contains_where_inner_describable`.
  Answer, from the golden of `try_contains_where_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what tryContains(where:)
  subscribes to the upstream: `try_contains_where_inner_mirror`.
  Answer, from the golden of `try_contains_where_inner_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of what tryContains(where:) subscribes to the upstream:
  `try_contains_where_inner_playground`.
  Answer, from the golden of `try_contains_where_inner_playground`: A string, "TryContainsWhere".
- Whether a subscriber of tryContains(where:) receives a subscription before the upstream hands one
  over or only then, and what the upstream is asked for when it does:
  `try_contains_where_late_subscription`.
  Answer, from the golden of `try_contains_where_late_subscription`: Only then; right after the
  subscriber receives it, the upstream is asked for an unlimited demand.
- What tryContains(where:) does with a second subscription the upstream hands over: whether it
  passes it on, requests from it, cancels it, or ignores it:
  `try_contains_where_second_subscription`.
  Answer, from the golden of `try_contains_where_second_subscription`: It cancels the second
  subscription at once and passes nothing of it on.
- Whether tryContains(where:) subscribes to the upstream or runs its closure before a subscriber
  arrives, and whether the publisher it returns holds the upstream it was called on:
  `try_contains_where_stored`.
  Answer, from the golden of `try_contains_where_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by tryContains(where:) over a PassthroughSubject receive, and
  how often its closure runs for each element: `try_contains_where_subject_two_sinks` and a holdout
  probe.
  Answer, from the golden of `try_contains_where_subject_two_sinks`: Each sink receives the whole
  result and the end on its own; where there is a closure or a comparison, it runs once for each
  sink at each element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by tryContains(where:) after the first
  element starts from nothing or shares what the first sink has accumulated:
  `try_contains_where_subject_late_sink` and a holdout probe.
  Answer, from the golden of `try_contains_where_subject_late_sink`: The second sink starts from
  nothing: its result covers only the elements sent after it subscribed.
- Whether tryContains(where:) over a sequence publisher consumes the sequence when it is subscribed
  to or only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_contains_where_sequence_demand` and a holdout probe.
  Answer, from the golden of `try_contains_where_sequence_demand`: The sequence is consumed as soon
  as the subscriber has its subscription, before any request, and the request of one then delivers
  the result and the end.
- Whether tryContains(where:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `try_contains_where_releases_on_finish`.
  Answer, from the golden of `try_contains_where_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether tryContains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_contains_where_releases_on_cancel`.
  Answer, from the golden of `try_contains_where_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether tryContains(where:) cancels the upstream when its closure throws, in which order the
  failure and the cancel() come, what it hands back to the upstream for that element, and what it
  does with an element and a completion the upstream sends afterwards: `try_contains_where_throws`
  and a holdout probe.
  Answer, from the golden of `try_contains_where_throws`: It cancels the upstream first and then
  delivers the failure with the error thrown, both inside the call of the element, which then gets
  max 0 back; later elements get max 0 back and are dropped without the closure running, and the
  later end is not delivered.
- Whether tryContains(where:) passes a request and a cancel() upstream after its closure threw:
  `try_contains_where_throws_then_request` and a holdout probe.
  Answer, from the golden of `try_contains_where_throws_then_request`: Neither is passed upstream
  (no events are added).
- Whether tryContains(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_contains_where_upstream_error_identity` and a holdout probe.
  Answer, from the golden of `try_contains_where_upstream_error_identity`: Unchanged: the failure is
  the probe's error type with the value that was sent.
- Whether tryContains(where:) cancels the upstream at that element, in which order the element, the
  end, and the cancel() come, what it hands back to the upstream for that element, and what it does
  with an element and a completion the upstream sends afterwards: `try_contains_where_early_result`
  and a holdout probe.
  Answer, from the golden of `try_contains_where_early_result`: At that element it cancels the
  upstream, then delivers true and then the end, all inside the call of the element, which then gets
  max 0 back; a later element gets max 0 back and is dropped without the closure running, and the
  later end is not delivered.
- Whether tryContains(where:) passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `try_contains_where_early_result_then_request`.
  Answer, from the golden of `try_contains_where_early_result_then_request`: Neither is passed
  upstream (no events are added).

`Publisher.allSatisfy(_:)`
- What allSatisfy asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `all_satisfy_values` and a holdout
  probe.
  Answer, from the golden of `all_satisfy_values`: It asks the upstream for an unlimited demand of
  its own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs once for each element
  as it arrives.
- What a subscriber of allSatisfy receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `all_satisfy_empty`.
  Answer, from the golden of `all_satisfy_empty`: The subscriber receives true and then the end; the
  closure does not run.
- Whether allSatisfy delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `all_satisfy_upstream_failure` and a holdout
  probe.
  Answer, from the golden of `all_satisfy_upstream_failure`: Only the failure is delivered, at once,
  and nothing of what was held; afterwards the element gets max 0 back and is dropped without the
  closure running, and the later end is not delivered.
- Whether allSatisfy asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `all_satisfy_demand_in_steps` and a holdout probe.
  Answer, from the golden of `all_satisfy_demand_in_steps`: It asks the upstream for one unlimited
  demand as soon as the subscriber has its subscription, before any request, and passes none of the
  subscriber's requests on. This contradicts the page, which has the unlimited request made once the
  subscriber requested more than nothing.
- Whether allSatisfy delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `all_satisfy_end_without_demand`.
  Answer, from the golden of `all_satisfy_end_without_demand`: It holds its element and the end
  until the first request and then delivers both; a second request delivers nothing.
- Whether allSatisfy passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `all_satisfy_failure_without_demand`.
  Answer, from the golden of `all_satisfy_failure_without_demand`: The failure is passed on at once;
  a later request delivers nothing and reaches no upstream.
- Whether allSatisfy passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `all_satisfy_cancel` and a holdout probe.
  Answer, from the golden of `all_satisfy_cancel`: cancel() reaches the upstream once; afterwards an
  element gets max 0 back and is dropped, and the subscriber receives nothing, not even the end.
- What allSatisfy passes upstream for a second cancel() and for a request after cancel():
  `all_satisfy_cancel_twice`.
  Answer, from the golden of `all_satisfy_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What allSatisfy does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `all_satisfy_after_completion`
  and a holdout probe.
  Answer, from the golden of `all_satisfy_after_completion`: Nothing: the element gets max 0 back
  and is dropped, and the second completion is not delivered.
- Whether allSatisfy passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `all_satisfy_request_after_completion`.
  Answer, from the golden of `all_satisfy_request_after_completion`: Neither is passed upstream and
  nothing is delivered (no events are added).
- Whether the subscription a subscriber of allSatisfy receives is the one the upstream handed over
  or one of its own, and its text: `all_satisfy_subscription_identity`.
  Answer, from the golden of `all_satisfy_subscription_identity`: It is an object of its own, not
  the upstream's, with the text "AllSatisfy".
- Whether the subscription a subscriber of allSatisfy receives has a text, a mirror, and a
  playground description of its own: `all_satisfy_subscription_describable`.
  Answer, from the golden of `all_satisfy_subscription_describable`: It has a text, a mirror, and a
  playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  allSatisfy receives: `all_satisfy_subscription_mirror`.
  Answer, from the golden of `all_satisfy_subscription_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of allSatisfy receives:
  `all_satisfy_subscription_playground`.
  Answer, from the golden of `all_satisfy_subscription_playground`: A string, "AllSatisfy".
- Whether allSatisfy subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `all_satisfy_inner_identity`.
  Answer, from the golden of `all_satisfy_inner_identity`: An object of its own, the same kind as
  the subscription the subscriber receives, with the text "AllSatisfy".
- Whether what allSatisfy subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `all_satisfy_inner_describable`.
  Answer, from the golden of `all_satisfy_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what allSatisfy subscribes to
  the upstream: `all_satisfy_inner_mirror`.
  Answer, from the golden of `all_satisfy_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what allSatisfy subscribes to the upstream:
  `all_satisfy_inner_playground`.
  Answer, from the golden of `all_satisfy_inner_playground`: A string, "AllSatisfy".
- Whether a subscriber of allSatisfy receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `all_satisfy_late_subscription`.
  Answer, from the golden of `all_satisfy_late_subscription`: Only then; right after the subscriber
  receives it, the upstream is asked for an unlimited demand.
- What allSatisfy does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `all_satisfy_second_subscription`.
  Answer, from the golden of `all_satisfy_second_subscription`: It cancels the second subscription
  at once and passes nothing of it on.
- Whether allSatisfy subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `all_satisfy_stored`.
  Answer, from the golden of `all_satisfy_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by allSatisfy over a PassthroughSubject receive, and how
  often its closure runs for each element: `all_satisfy_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `all_satisfy_subject_two_sinks`: Each sink receives the whole result
  and the end on its own; where there is a closure or a comparison, it runs once for each sink at
  each element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by allSatisfy after the first element
  starts from nothing or shares what the first sink has accumulated: `all_satisfy_subject_late_sink`
  and a holdout probe.
  Answer, from the golden of `all_satisfy_subject_late_sink`: The second sink starts from nothing:
  its result covers only the elements sent after it subscribed.
- Whether allSatisfy over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `all_satisfy_sequence_demand` and a holdout probe.
  Answer, from the golden of `all_satisfy_sequence_demand`: The sequence is consumed as soon as the
  subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether allSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `all_satisfy_releases_on_finish`.
  Answer, from the golden of `all_satisfy_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether allSatisfy lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `all_satisfy_releases_on_cancel`.
  Answer, from the golden of `all_satisfy_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether allSatisfy cancels the upstream at that element, in which order the element, the end, and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `all_satisfy_early_result` and a holdout
  probe.
  Answer, from the golden of `all_satisfy_early_result`: At that element it cancels the upstream,
  then delivers false and then the end, all inside the call of the element, which then gets max 0
  back; a later element gets max 0 back and is dropped without the closure running, and the later
  end is not delivered.
- Whether allSatisfy passes a request and a cancel() upstream after it delivered its result before
  the upstream finished: `all_satisfy_early_result_then_request`.
  Answer, from the golden of `all_satisfy_early_result_then_request`: Neither is passed upstream (no
  events are added).

`Publisher.tryAllSatisfy(_:)`
- What tryAllSatisfy asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_all_satisfy_values` and a
  holdout probe.
  Answer, from the golden of `try_all_satisfy_values`: It asks the upstream for an unlimited demand
  of its own right after the subscriber has its subscription, and nothing more for the subscriber's
  request; it hands back max 0 for every element; nothing is delivered before the upstream finishes;
  at the completion the element comes first and then the end. The closure runs once for each element
  as it arrives.
- What a subscriber of tryAllSatisfy receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_all_satisfy_empty`.
  Answer, from the golden of `try_all_satisfy_empty`: The subscriber receives true and then the end;
  the closure does not run.
- Whether tryAllSatisfy delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_all_satisfy_upstream_failure` and a
  holdout probe.
  Answer, from the golden of `try_all_satisfy_upstream_failure`: Only the failure is delivered, at
  once, and nothing of what was held; afterwards the element gets max 0 back and is dropped without
  the closure running, and the later end is not delivered.
- Whether tryAllSatisfy asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_all_satisfy_demand_in_steps` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_demand_in_steps`: It asks the upstream for one
  unlimited demand as soon as the subscriber has its subscription, before any request, and passes
  none of the subscriber's requests on. This contradicts the page, which has the unlimited request
  made once the subscriber requested more than nothing.
- Whether tryAllSatisfy delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_all_satisfy_end_without_demand`.
  Answer, from the golden of `try_all_satisfy_end_without_demand`: It holds its element and the end
  until the first request and then delivers both; a second request delivers nothing.
- Whether tryAllSatisfy passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_all_satisfy_failure_without_demand`.
  Answer, from the golden of `try_all_satisfy_failure_without_demand`: The failure is passed on at
  once; a later request delivers nothing and reaches no upstream.
- Whether tryAllSatisfy passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_all_satisfy_cancel` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_cancel`: cancel() reaches the upstream once;
  afterwards an element gets max 0 back and is dropped, and the subscriber receives nothing, not
  even the end.
- What tryAllSatisfy passes upstream for a second cancel() and for a request after cancel():
  `try_all_satisfy_cancel_twice`.
  Answer, from the golden of `try_all_satisfy_cancel_twice`: Only the first cancel() reaches the
  upstream; the second and the request after it pass nothing on.
- What tryAllSatisfy does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_all_satisfy_after_completion` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_after_completion`: Nothing: the element gets max 0
  back and is dropped, and the second completion is not delivered.
- Whether tryAllSatisfy passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_all_satisfy_request_after_completion`.
  Answer, from the golden of `try_all_satisfy_request_after_completion`: Neither is passed upstream
  and nothing is delivered (no events are added).
- Whether the subscription a subscriber of tryAllSatisfy receives is the one the upstream handed
  over or one of its own, and its text: `try_all_satisfy_subscription_identity`.
  Answer, from the golden of `try_all_satisfy_subscription_identity`: It is an object of its own,
  not the upstream's, with the text "TryAllSatisfy".
- Whether the subscription a subscriber of tryAllSatisfy receives has a text, a mirror, and a
  playground description of its own: `try_all_satisfy_subscription_describable`.
  Answer, from the golden of `try_all_satisfy_subscription_describable`: It has a text, a mirror,
  and a playground description.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryAllSatisfy receives: `try_all_satisfy_subscription_mirror`.
  Answer, from the golden of `try_all_satisfy_subscription_mirror`: The labels are `downstream`,
  `result`, `initial`, `status`, and the display style is none.
- The playground description of the subscription a subscriber of tryAllSatisfy receives:
  `try_all_satisfy_subscription_playground`.
  Answer, from the golden of `try_all_satisfy_subscription_playground`: A string, "TryAllSatisfy".
- Whether tryAllSatisfy subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_all_satisfy_inner_identity`.
  Answer, from the golden of `try_all_satisfy_inner_identity`: An object of its own, the same kind
  as the subscription the subscriber receives, with the text "TryAllSatisfy".
- Whether what tryAllSatisfy subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_all_satisfy_inner_describable`.
  Answer, from the golden of `try_all_satisfy_inner_describable`: It has a text, a mirror, and a
  playground description, and it is a subscription.
- The labels of the children and the display style of the mirror of what tryAllSatisfy subscribes to
  the upstream: `try_all_satisfy_inner_mirror`.
  Answer, from the golden of `try_all_satisfy_inner_mirror`: The labels are `downstream`, `result`,
  `initial`, `status`, and the display style is none.
- The playground description of what tryAllSatisfy subscribes to the upstream:
  `try_all_satisfy_inner_playground`.
  Answer, from the golden of `try_all_satisfy_inner_playground`: A string, "TryAllSatisfy".
- Whether a subscriber of tryAllSatisfy receives a subscription before the upstream hands one over
  or only then, and what the upstream is asked for when it does:
  `try_all_satisfy_late_subscription`.
  Answer, from the golden of `try_all_satisfy_late_subscription`: Only then; right after the
  subscriber receives it, the upstream is asked for an unlimited demand.
- What tryAllSatisfy does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `try_all_satisfy_second_subscription`.
  Answer, from the golden of `try_all_satisfy_second_subscription`: It cancels the second
  subscription at once and passes nothing of it on.
- Whether tryAllSatisfy subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on:
  `try_all_satisfy_stored`.
  Answer, from the golden of `try_all_satisfy_stored`: It does not subscribe before a subscriber
  arrives, and the publisher holds that upstream.
- What two sinks on one publisher made by tryAllSatisfy over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_all_satisfy_subject_two_sinks` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_subject_two_sinks`: Each sink receives the whole
  result and the end on its own; where there is a closure or a comparison, it runs once for each
  sink at each element, for the first sink before the second.
- Whether a second sink that subscribes to a publisher made by tryAllSatisfy after the first element
  starts from nothing or shares what the first sink has accumulated:
  `try_all_satisfy_subject_late_sink` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_subject_late_sink`: The second sink starts from
  nothing: its result covers only the elements sent after it subscribed.
- Whether tryAllSatisfy over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_all_satisfy_sequence_demand` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_sequence_demand`: The sequence is consumed as soon as
  the subscriber has its subscription, before any request, and the request of one then delivers the
  result and the end.
- Whether tryAllSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_all_satisfy_releases_on_finish`.
  Answer, from the golden of `try_all_satisfy_releases_on_finish`: It keeps the subscriber: the
  subscriber is still alive after the completion.
- Whether tryAllSatisfy lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_all_satisfy_releases_on_cancel`.
  Answer, from the golden of `try_all_satisfy_releases_on_cancel`: It keeps the subscriber: the
  subscriber is still alive after cancel().
- Whether tryAllSatisfy cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_all_satisfy_throws` and a holdout
  probe.
  Answer, from the golden of `try_all_satisfy_throws`: It cancels the upstream first and then
  delivers the failure with the error thrown, both inside the call of the element, which then gets
  max 0 back; later elements get max 0 back and are dropped without the closure running, and the
  later end is not delivered.
- Whether tryAllSatisfy passes a request and a cancel() upstream after its closure threw:
  `try_all_satisfy_throws_then_request` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_throws_then_request`: Neither is passed upstream (no
  events are added).
- Whether tryAllSatisfy passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_all_satisfy_upstream_error_identity` and a holdout probe.
  Answer, from the golden of `try_all_satisfy_upstream_error_identity`: Unchanged: the failure is
  the probe's error type with the value that was sent.
- Whether tryAllSatisfy cancels the upstream at that element, in which order the element, the end,
  and the cancel() come, what it hands back to the upstream for that element, and what it does with
  an element and a completion the upstream sends afterwards: `try_all_satisfy_early_result` and a
  holdout probe.
  Answer, from the golden of `try_all_satisfy_early_result`: At that element it cancels the
  upstream, then delivers false and then the end, all inside the call of the element, which then
  gets max 0 back; a later element gets max 0 back and is dropped without the closure running, and
  the later end is not delivered.
- Whether tryAllSatisfy passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `try_all_satisfy_early_result_then_request`.
  Answer, from the golden of `try_all_satisfy_early_result_then_request`: Neither is passed upstream
  (no events are added).

`Publishers.Collect.init(upstream:)`
- What a subscriber of a publisher made with Publishers.Collect.init(upstream:) receives:
  `Collect_init_values` and a holdout probe.
  Answer, from the golden of `Collect_init_values`: The same as collect(): one array of the elements
  at the end.
- What Publishers.Collect.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Collect_init_boundary`.
  Answer, from the golden of `Collect_init_boundary`: Nothing happens at the call; when the upstream
  finishes without an element the subscriber receives an empty array and the end.
- Whether a publisher made with Publishers.Collect.init(upstream:) behaves as the one collect()
  returns: the events of both for the same elements: `Collect_init_same_as_operator`.
  Answer, from the golden of `Collect_init_same_as_operator`: Yes: the events of both are the same.

`Publishers.CollectByCount.init(upstream:count:)`
- What a subscriber of a publisher made with Publishers.CollectByCount.init(upstream:count:)
  receives: `CollectByCount_init_values` and a holdout probe.
  Answer, from the golden of `CollectByCount_init_values`: The same as collect(_:): full arrays at
  once, the rest before the end.
- What Publishers.CollectByCount.init(upstream:count:) does at the call: whether it subscribes to
  the upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `CollectByCount_init_boundary`.
  Answer, from the golden of `CollectByCount_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives the end alone.
- Whether a publisher made with Publishers.CollectByCount.init(upstream:count:) behaves as the one
  collect(_:) returns: the events of both for the same elements:
  `CollectByCount_init_same_as_operator`.
  Answer, from the golden of `CollectByCount_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.IgnoreOutput.init(upstream:)`
- What a subscriber of a publisher made with Publishers.IgnoreOutput.init(upstream:) receives:
  `IgnoreOutput_init_values` and a holdout probe.
  Answer, from the golden of `IgnoreOutput_init_values`: The same as ignoreOutput(): the end alone.
- What Publishers.IgnoreOutput.init(upstream:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `IgnoreOutput_init_boundary`.
  Answer, from the golden of `IgnoreOutput_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives the end alone.
- Whether a publisher made with Publishers.IgnoreOutput.init(upstream:) behaves as the one
  ignoreOutput() returns: the events of both for the same elements:
  `IgnoreOutput_init_same_as_operator`.
  Answer, from the golden of `IgnoreOutput_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.Reduce.init(upstream:initial:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.Reduce.init(upstream:initial:nextPartialResult:) receives: `Reduce_init_values` and a
  holdout probe.
  Answer, from the golden of `Reduce_init_values`: The same as reduce: the accumulated value at the
  end.
- What Publishers.Reduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Reduce_init_boundary`.
  Answer, from the golden of `Reduce_init_boundary`: Nothing happens at the call; when the upstream
  finishes without an element the subscriber receives the initial result and the end.
- Whether a publisher made with Publishers.Reduce.init(upstream:initial:nextPartialResult:) behaves
  as the one reduce returns: the events of both for the same elements:
  `Reduce_init_same_as_operator`.
  Answer, from the golden of `Reduce_init_same_as_operator`: Yes: the events of both are the same.

`Publishers.TryReduce.init(upstream:initial:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.TryReduce.init(upstream:initial:nextPartialResult:) receives: `TryReduce_init_values`
  and a holdout probe.
  Answer, from the golden of `TryReduce_init_values`: The same as tryReduce: the accumulated value
  at the end.
- What Publishers.TryReduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryReduce_init_boundary`.
  Answer, from the golden of `TryReduce_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives the initial result and the end.
- Whether a publisher made with Publishers.TryReduce.init(upstream:initial:nextPartialResult:)
  behaves as the one tryReduce returns: the events of both for the same elements:
  `TryReduce_init_same_as_operator`.
  Answer, from the golden of `TryReduce_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.Count.init(upstream:)`
- What a subscriber of a publisher made with Publishers.Count.init(upstream:) receives:
  `Count_init_values` and a holdout probe.
  Answer, from the golden of `Count_init_values`: The same as count(): the number of elements at the
  end.
- What Publishers.Count.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Count_init_boundary`.
  Answer, from the golden of `Count_init_boundary`: Nothing happens at the call; when the upstream
  finishes without an element the subscriber receives 0 and the end.
- Whether a publisher made with Publishers.Count.init(upstream:) behaves as the one count() returns:
  the events of both for the same elements: `Count_init_same_as_operator`.
  Answer, from the golden of `Count_init_same_as_operator`: Yes: the events of both are the same.

`Publishers.Comparison.init(upstream:areInIncreasingOrder:)`
- What a subscriber of a publisher made with
  Publishers.Comparison.init(upstream:areInIncreasingOrder:) receives: above all whether it delivers
  the smallest or the largest element by the closure, which the pages of the type do not say:
  `Comparison_init_values` and a holdout probe.
  Answer, from the golden of `Comparison_init_values`: The smallest element by the closure, kept as
  min(by:) keeps it: the closure runs as `(new, kept)` and a true result keeps the new element.
- What Publishers.Comparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Comparison_init_boundary`.
  Answer, from the golden of `Comparison_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives the end alone, and the closure does
  not run.
- Whether a publisher made with Publishers.Comparison.init(upstream:areInIncreasingOrder:) behaves
  as the one min(by:) returns or as the one max(by:) returns for the same closure and elements:
  `Comparison_init_same_as_operator`.
  Answer, from the golden of `Comparison_init_same_as_operator`: As the one min(by:) returns: the
  events are the same, while max(by:) gives other operands and the largest element.

`Publishers.TryComparison.init(upstream:areInIncreasingOrder:)`
- What a subscriber of a publisher made with
  Publishers.TryComparison.init(upstream:areInIncreasingOrder:) receives: above all whether it
  delivers the smallest or the largest element by the closure, which the pages of the type do not
  say: `TryComparison_init_values` and a holdout probe.
  Answer, from the golden of `TryComparison_init_values`: The smallest element by the closure, kept
  as tryMin(by:) keeps it: the closure runs as `(new, kept)` and a true result keeps the new
  element.
- What Publishers.TryComparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryComparison_init_boundary`.
  Answer, from the golden of `TryComparison_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives the end alone, and the closure does
  not run.
- Whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:)
  behaves as the one tryMin(by:) returns or as the one tryMax(by:) returns for the same closure and
  elements: `TryComparison_init_same_as_operator`.
  Answer, from the golden of `TryComparison_init_same_as_operator`: As the one tryMin(by:) returns:
  the events are the same, while tryMax(by:) gives other operands and the largest element.

`Publishers.Contains.init(upstream:output:)`
- What a subscriber of a publisher made with Publishers.Contains.init(upstream:output:) receives:
  `Contains_init_values` and a holdout probe.
  Answer, from the golden of `Contains_init_values`: The same as contains(_:).
- What Publishers.Contains.init(upstream:output:) does at the call: whether it subscribes to the
  upstream or runs the closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Contains_init_boundary`.
  Answer, from the golden of `Contains_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives false and the end.
- Whether a publisher made with Publishers.Contains.init(upstream:output:) behaves as the one
  contains(_:) returns: the events of both for the same elements: `Contains_init_same_as_operator`.
  Answer, from the golden of `Contains_init_same_as_operator`: Yes: the events of both are the same.

`Publishers.ContainsWhere.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.ContainsWhere.init(upstream:predicate:)
  receives: `ContainsWhere_init_values` and a holdout probe.
  Answer, from the golden of `ContainsWhere_init_values`: The same as contains(where:).
- What Publishers.ContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `ContainsWhere_init_boundary`.
  Answer, from the golden of `ContainsWhere_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives false and the end.
- Whether a publisher made with Publishers.ContainsWhere.init(upstream:predicate:) behaves as the
  one contains(where:) returns: the events of both for the same elements:
  `ContainsWhere_init_same_as_operator`.
  Answer, from the golden of `ContainsWhere_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.TryContainsWhere.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:)
  receives: `TryContainsWhere_init_values` and a holdout probe.
  Answer, from the golden of `TryContainsWhere_init_values`: The same as tryContains(where:).
- What Publishers.TryContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes
  to the upstream or runs the closure before a subscriber arrives, and what a subscriber receives
  when the upstream then finishes without an element: `TryContainsWhere_init_boundary`.
  Answer, from the golden of `TryContainsWhere_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives false and the end.
- Whether a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:) behaves as the
  one tryContains(where:) returns: the events of both for the same elements:
  `TryContainsWhere_init_same_as_operator`.
  Answer, from the golden of `TryContainsWhere_init_same_as_operator`: Yes: the events of both are
  the same.

`Publishers.AllSatisfy.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.AllSatisfy.init(upstream:predicate:)
  receives: `AllSatisfy_init_values` and a holdout probe.
  Answer, from the golden of `AllSatisfy_init_values`: The same as allSatisfy.
- What Publishers.AllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `AllSatisfy_init_boundary`.
  Answer, from the golden of `AllSatisfy_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives true and the end.
- Whether a publisher made with Publishers.AllSatisfy.init(upstream:predicate:) behaves as the one
  allSatisfy returns: the events of both for the same elements: `AllSatisfy_init_same_as_operator`.
  Answer, from the golden of `AllSatisfy_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.TryAllSatisfy.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:)
  receives: `TryAllSatisfy_init_values` and a holdout probe.
  Answer, from the golden of `TryAllSatisfy_init_values`: The same as tryAllSatisfy.
- What Publishers.TryAllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryAllSatisfy_init_boundary`.
  Answer, from the golden of `TryAllSatisfy_init_boundary`: Nothing happens at the call; when the
  upstream finishes without an element the subscriber receives true and the end.
- Whether a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:) behaves as the
  one tryAllSatisfy returns: the events of both for the same elements:
  `TryAllSatisfy_init_same_as_operator`.
  Answer, from the golden of `TryAllSatisfy_init_same_as_operator`: Yes: the events of both are the
  same.

`Publishers.Comparison.areInIncreasingOrder`
- Whether Publishers.Comparison.areInIncreasingOrder of a publisher min(by:) returned is the closure
  given or one that changes the operands or the result: the operands the closure logs and the result
  for two elements in increasing order: `prop_Comparison_areInIncreasingOrder` and a holdout probe.
  Answer, from the golden of `prop_Comparison_areInIncreasingOrder`: It is the closure given: it
  logs (10, 20) and returns true.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max(by:) returned is: the closure
  given, or one with the operands exchanged or the result inverted, shown by the operands it logs
  and the result for two elements in increasing order:
  `prop_Comparison_areInIncreasingOrder_max_by`.
  Answer, from the golden of `prop_Comparison_areInIncreasingOrder_max_by`: The closure given with
  the operands exchanged: for (10, 20) it logs (20, 10) and returns false.
- What Publishers.Comparison.areInIncreasingOrder of a publisher min() returned is: a comparison by
  <, by >, or another, and with the operands in which order, shown by the operands it logs and the
  result for two elements in increasing order: `prop_Comparison_areInIncreasingOrder_min`.
  Answer, from the golden of `prop_Comparison_areInIncreasingOrder_min`: A comparison by `<` with
  the operands in order: for (t1, t2) it runs `t1 < t2` and returns true.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max() returned is: a comparison by
  <, by >, or another, and with the operands in which order, shown by the operands it logs and the
  result for two elements in increasing order: `prop_Comparison_areInIncreasingOrder_max`.
  Answer, from the golden of `prop_Comparison_areInIncreasingOrder_max`: A comparison by `<` with
  the operands exchanged: for (t1, t2) it runs `t2 < t1` and returns false.

`Publishers.TryComparison.areInIncreasingOrder`
- Whether Publishers.TryComparison.areInIncreasingOrder of a publisher tryMin(by:) returned is the
  closure given or one that changes the operands or the result: the operands the closure logs and
  the result for two elements in increasing order: `prop_TryComparison_areInIncreasingOrder` and a
  holdout probe.
  Answer, from the golden of `prop_TryComparison_areInIncreasingOrder`: It is the closure given: it
  logs (10, 20) and returns true.
- What Publishers.TryComparison.areInIncreasingOrder of a publisher tryMax(by:) returned is: the
  closure given, or one with the operands exchanged or the result inverted, shown by the operands it
  logs and the result for two elements in increasing order:
  `prop_TryComparison_areInIncreasingOrder_try_max`.
  Answer, from the golden of `prop_TryComparison_areInIncreasingOrder_try_max`: The closure given
  with the operands exchanged: for (10, 20) it logs (20, 10) and returns false.

`Publishers.Collect.==(_:_:)`
- Whether a publisher collect() returns equals one made with the initializer from an equal upstream:
  `collect_equal_operator_and_init`.
  Answer, from the golden of `collect_equal_operator_and_init`: They are equal.

`Publishers.CollectByCount.==(_:_:)`
- Whether a publisher collect(_:) returns equals one made with the initializer from an equal
  upstream and the same number: `collect_by_count_equal_operator_and_init`.
  Answer, from the golden of `collect_by_count_equal_operator_and_init`: They are equal.

`Publishers.IgnoreOutput.==(_:_:)`
- Whether a publisher ignoreOutput() returns equals one made with the initializer from an equal
  upstream: `ignore_output_equal_operator_and_init`.
  Answer, from the golden of `ignore_output_equal_operator_and_init`: They are equal.

`Publishers.Count.==(_:_:)`
- Whether a publisher count() returns equals one made with the initializer from an equal upstream:
  `count_equal_operator_and_init`.
  Answer, from the golden of `count_equal_operator_and_init`: They are equal.

`Publishers.Contains.==(_:_:)`
- Whether a publisher contains(_:) returns equals one made with the initializer from an equal
  upstream and an equal element: `contains_equal_operator_and_init`.
  Answer, from the golden of `contains_equal_operator_and_init`: They are equal.

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformances, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types, inside a local function that is never called or as a function value, so that
no compile probe reaches an unimplemented body, and records one value, so that a build on the Mac
confirms the signature and a build on Linux confirms the declaration: `compile_Publisher_collect`,
`compile_Publisher_collect_by_count`, `compile_Publisher_ignore_output`, `compile_Publisher_reduce`,
`compile_Publisher_try_reduce`, `compile_Publisher_count`, `compile_Publisher_min`,
`compile_Publisher_min_by`, `compile_Publisher_try_min`, `compile_Publisher_max`,
`compile_Publisher_max_by`, `compile_Publisher_try_max`, `compile_Publisher_contains`,
`compile_Publisher_contains_where`, `compile_Publisher_try_contains_where`,
`compile_Publisher_all_satisfy`, `compile_Publisher_try_all_satisfy`, `compile_type_Collect`,
`compile_conformances_Collect`, `compile_Collect_init`, `compile_Collect_upstream`,
`compile_Collect_equal`, `compile_type_CollectByCount`, `compile_conformances_CollectByCount`,
`compile_CollectByCount_init`, `compile_CollectByCount_upstream`, `compile_CollectByCount_count`,
`compile_CollectByCount_equal`, `compile_type_IgnoreOutput`, `compile_conformances_IgnoreOutput`,
`compile_IgnoreOutput_init`, `compile_IgnoreOutput_upstream`, `compile_IgnoreOutput_equal`,
`compile_type_Reduce`, `compile_conformances_Reduce`, `compile_Reduce_init`,
`compile_Reduce_upstream`, `compile_Reduce_initial`, `compile_Reduce_nextPartialResult`,
`compile_type_TryReduce`, `compile_conformances_TryReduce`, `compile_TryReduce_init`,
`compile_TryReduce_upstream`, `compile_TryReduce_initial`, `compile_TryReduce_nextPartialResult`,
`compile_type_Count`, `compile_conformances_Count`, `compile_Count_init`, `compile_Count_upstream`,
`compile_Count_equal`, `compile_type_Comparison`, `compile_conformances_Comparison`,
`compile_Comparison_init`, `compile_Comparison_upstream`, `compile_Comparison_areInIncreasingOrder`,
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

702 public probes, 86 of them compile probes, and 191 holdout probes (21.4% of the 893). 529 of the
616 public behavior probes settle an Unspecified item above (58 of them also record a documented
statement, named in their header before the open question); the other 87 record documented
statements only.

Every operator has the same battery: the plain run to a normal end (`_values`), an upstream that
finishes at once and one that fails (boundary), an end and a failure before any request, the probes
of demand, cancellation, subscriptions, identity, and lifetime, and three that use the operator with
another API (`PassthroughSubject` and `sink`, twice; `Publishers.Sequence`). The six `try` operators
add a closure that throws, the five operators that can end before the upstream does add the element
that ends them, and the six ordering operators add elements equal in the order and, for the four
`by` forms, the example of their page. Every initializer has a plain case, a boundary, and a
comparison with the operator (`<Type>_init_values`, `_init_boundary`, `_init_same_as_operator`);
every property a plain case, a boundary, and a use with another API or member
(`prop_<Type>_<property>`, `_boundary`, and `_from_init` or `_subscribed_directly`); `==` an equal
pair, an unequal pair for each property it compares, and the operator against the initializer.

Every holdout probe is the sibling of one public probe: the same statements and the same record keys
with other elements, another initial result, another number for `collect(_:)`, other demands, or the
other error, chosen so that the same branch is taken, and its header names that public probe. No
public probe has two siblings. The 191 public probes with a sibling are the 176 marked "and a
holdout probe" above together with these that record documented statements only:
`prop_CollectByCount_count`, `prop_Reduce_initial`, `prop_Reduce_nextPartialResult`,
`prop_TryReduce_initial`, `prop_TryReduce_nextPartialResult`, `prop_Contains_output`,
`prop_ContainsWhere_predicate`, `prop_TryContainsWhere_predicate`, `prop_AllSatisfy_predicate`,
`prop_TryAllSatisfy_predicate`, `collect_equal_same`, `collect_by_count_equal_same`,
`ignore_output_equal_same`, `count_equal_same`, `contains_equal_same`. A script over the files
checked each of the 191 holdout probes against the public probe its header names: the record keys
are the same and the inputs differ. No behavior is observed by the holdout alone.

Types a probe needs (the logging publisher and its subscription, the logging subscriber, a
subscriber that does not own its subscription, an error type, the marked element type) are declared
inside the probe function, because all probes are compiled into one module. The logging subscription
and subscriber have a text of their own (`Link`, `Sub`), so that a probe that records the text of
"the subscription the subscriber received" or of "what was subscribed to the upstream" records a
fixed string when the operator passes the probe's own object through. A demand is logged as `max
<n>` or `unlimited`. Probes that observe deallocation subscribe inside a function that returns a
closure with a weak reference, and keep the upstream and the holder of the subscription alive with
`withExtendedLifetime` up to the line that records. No probe depends on the locale, the time zone,
the clock, the run loop, the file system, or Foundation.

State of the builds: the oracle wrote a golden for each of the 702 public probes, none of them a
crash or a quarantine. With the implementation of this area `harness/build-request` reported no
error and no warning, and `make conform FILTER=Combine/Reducing` reported 702 of 702 public probes
`PASS`. The holdout probes were not run by the implementer, whose role does not run the
comparator's holdout mode.

## Not probed

Open questions without a probe, with the inputs that would settle each (RULEBOOK R62). Where the
implementation needs one of these, it takes the behavior the pages permit that assumes the least.

- A request of `.none`. The pages speak of requests greater than zero only, and whether the
  simulator accepts a request of nothing or stops the process is not known. The implementation
  does not count it as a request, so it releases no result of the operators that publish at the
  end; `collect(_:)` passes it on as `.none`, and `ignoreOutput()` passes it on unchanged. Inputs that would settle
  it: the subscriber of the battery with no initial request, then `request(.none)`, over the logging
  publisher.
- An element the upstream sends before it handed over a subscription. For the `try` operators of
  `Combine/Filtering` the oracle run showed that the simulator stops the process with a fatal error,
  so the question is kept out of this area's first run. Inputs that would settle it: the logging
  publisher with `handsOver: false` and one element sent before the subscription. The
  `_late_subscription` probes hand the subscription over late and send nothing before it.
- Elements the upstream sends although nothing was requested from it. `replaceError(with:)` ended
  the simulator's process in this situation. Inputs that would settle it: the logging publisher, a
  subscriber that requests nothing, two elements, a normal end, then a request of one. A result that
  is complete while the subscriber has requested nothing after elements were received is settled:
  it waits for the first request (`reduce_sequence_demand` and the other `_sequence_demand`
  goldens, where the elements come from the operator's own unlimited request).
- An element or a completion the upstream sends from inside the operator's own closure (the
  closure of `reduce`, `tryReduce`, `min(by:)`, `contains(where:)`, `allSatisfy`, and their forms).
  The implementation folds such an element in after the closure that is running returns, in the
  order the elements came, and delivers a normal end only after that, with the result. A failure
  goes out at once and the result is dropped. Inputs that would settle it: a `PassthroughSubject`
  whose `reduce(0)` closure calls `send(3)` or `send(completion: .finished)` on the subject when it
  receives 2, after `send(1)` and `send(2)`, with a subscriber that requests `.unlimited`.
- More elements than `collect(_:)` asked the upstream for, and a partial array left when the demand
  for arrays is used up. Inputs that would settle it: `collect(2)`, a subscriber that requests one
  array, three elements, a normal end, then a second request. The implementation
  sends the partial array before the end whatever the demand for arrays.
- `collect(_:)` with zero or a negative number, and a product of the number and the demand that
  overflows. The simulator may stop the process. Inputs that would settle it: `collect(0)` and
  `collect(-1)` with one element; `collect(Int.max)` with a request of two. The implementation
  does not check the number: below one every element goes out as an array of one, and a request is
  passed upstream as the demand multiplied by the number, as Demand's `*` computes it.
- A subscriber that requests or cancels from inside its own `receive(_:)` or `receive(completion:)`
  while the operator is delivering to it. Inputs that would settle it: the subscriber of the battery
  with a `receive(_:)` that calls `request(.max(1))` or `cancel()` on the subscription it holds.
- Calls from two threads at once (an element and a `cancel()`, or two requests). Inputs that would
  settle it: none that a probe may use, since the outcome depends on timing.
- A demand that overflows when it is added up (requests of `.max(Int.max)` twice). Inputs that would
  settle it: the demand probe with those two requests.
- What the operators hold on to after the upstream finished, failed, or was cancelled (whether the
  collected elements, the accumulated value, or the element compared last are released). Inputs that
  would settle it: elements of a class type and a weak reference to one, read after the completion
  while the publisher and the subscription are still referred to. The implementation keeps the
  accumulated value of the operators that publish at the end until the subscription is released,
  and drops the collected elements of `collect(_:)` at a cancel or a completion.
- The values of the children of the mirrors, as opposed to their labels and the display style, which
  the `_mirror` probes record. Inputs that would settle it: the same probes recording
  `String(describing:)` of each child.
- The exact text an error thrown by a closure has inside the failure when it is not the probe's own
  enumeration.
- A completion the upstream sends before it handed over a subscription. Inputs that would settle it:
  the logging publisher with `handsOver: false`, `send(completion: .finished)`, then the
  subscription handed over. The implementation ignores it for the operators that publish at the end
  and passes it on for `collect(_:)` and `ignoreOutput()`, which pass on every completion after the
  first in their goldens (`collect_by_count_after_completion`, `ignore_output_after_completion`).
- A result found before the upstream finished (`contains`, `allSatisfy`, and their forms) while the
  subscriber has requested nothing. The implementation cancels the upstream at once and holds the
  result and the end until the first request, as it holds them after a normal end
  (`contains_end_without_demand`). Inputs that would settle it: the subscriber of the battery with
  no initial request, an element that decides the result, then a request of one.
- A subscriber that cancels from inside its `receive(subscription:)`. The implementation of the
  operators that publish at the end then asks the upstream for nothing. Inputs that would settle
  it: a subscriber whose `receive(subscription:)` calls `cancel()`, over the logging publisher.
- A closure that throws for the first element of `tryMin(by:)` or `tryMax(by:)`. The `_values`
  probes show whether the closure runs for a first element at all; if it does not, no input can make
  it throw there.

## Declarations

`Sources/Combine/PublishersCollect.swift` declares `Collect`, `CollectByCount`, their `==`, and the
two forms of `collect`; `PublishersIgnoreOutput.swift` `IgnoreOutput`, its `==`, and
`ignoreOutput()`; `PublishersReduce.swift` `Reduce`, `TryReduce`, `reduce(_:_:)`, and
`tryReduce(_:_:)`; `PublishersCount.swift` `Count`, its `==`, and `count()`;
`PublishersComparison.swift` `Comparison`, `TryComparison`, and the six ordering operators;
`PublishersContains.swift` `Contains`, its `==`, `ContainsWhere`, `TryContainsWhere`, and the three
operators; `PublishersAllSatisfy.swift` `AllSatisfy`, `TryAllSatisfy`, and the two operators. Every
initializer, `receive(subscriber:)`, `==`, and operator is implemented. `collect()`, `reduce`,
`tryReduce`, `count()`, the six ordering operators, and the five `contains` and `allSatisfy` forms
share one subscription, `ReducingSubscription` in `PublishersReduce.swift`; `collect(_:)` has
`CollectByCountSubscription` and `ignoreOutput()` `IgnoreOutputSubscriber`, because their goldens
show other demand and completion behavior.
