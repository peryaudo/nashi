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

The oracle has not run yet: no probe of the area has a golden, and every member under
`Sources/Combine/` that this memo covers traps with `nashiUnimplemented`. This memo therefore states
no answer to an Unspecified item. The implementer adds the answers from the goldens before review
(RULEBOOK R63).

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
  item below.
- The parameter of `max(by:)` is described as true for two elements in increasing order, while the
  example on the page passes a closure that is true when the first has the greater value and reports
  the greatest element as the result. The declaration has one reading; which contract the closure
  has is recorded by `max_by_values` (an increasing-order closure) and `max_by_page_example` (the
  page's closure).
- The examples of [tryMin] and [tryMax] end in a failure only if the one odd element reaches the
  closure as its first operand, so they imply an order of operands that no sentence states.
  `try_min_page_example` and `try_max_page_example` run them as written.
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
  number of elements.
- All four return `Publishers.Comparison<Self>`; output and failure are the upstream's.
  `init(upstream:areInIncreasingOrder:)`, `upstream`, and `areInIncreasingOrder` take and hold the
  upstream and the closure.

`tryMin(by:)` [tryMin], `tryMax(by:)` [tryMax], `Publishers.TryComparison` [TryComparison]
- As `min(by:)` and `max(by:)`, with a closure that can throw; when it throws, the publisher ends
  with a failure. In both examples a closure that throws when its first operand is odd, over 0, 10,
  6, 13, 22, 22, ends in a failure.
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
  elements.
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
- What a subscriber of collect() receives when the upstream finishes without an element: an element
  and the end, or the end alone: `collect_empty`.
- Whether collect() delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `collect_upstream_failure` and a holdout probe.
- Whether collect() asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `collect_demand_in_steps` and a holdout probe.
- Whether collect() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `collect_end_without_demand`.
- Whether collect() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `collect_failure_without_demand`.
- Whether collect() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `collect_cancel` and a holdout probe.
- What collect() passes upstream for a second cancel() and for a request after cancel():
  `collect_cancel_twice`.
- What collect() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `collect_after_completion` and a
  holdout probe.
- Whether collect() passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `collect_request_after_completion`.
- Whether the subscription a subscriber of collect() receives is the one the upstream handed over or
  one of its own, and its text: `collect_subscription_identity`.
- Whether the subscription a subscriber of collect() receives has a text, a mirror, and a playground
  description of its own: `collect_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect() receives: `collect_subscription_mirror`.
- The playground description of the subscription a subscriber of collect() receives:
  `collect_subscription_playground`.
- Whether collect() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `collect_inner_identity`.
- Whether what collect() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_inner_describable`.
- The labels of the children and the display style of the mirror of what collect() subscribes to the
  upstream: `collect_inner_mirror`.
- The playground description of what collect() subscribes to the upstream:
  `collect_inner_playground`.
- Whether a subscriber of collect() receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `collect_late_subscription`.
- What collect() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `collect_second_subscription`.
- Whether collect() subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `collect_stored`.
- What two sinks on one publisher made by collect() over a PassthroughSubject receive:
  `collect_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by collect() after the first element
  starts from nothing or shares what the first sink has accumulated: `collect_subject_late_sink` and
  a holdout probe.
- Whether collect() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `collect_sequence_demand` and a holdout probe.
- Whether collect() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `collect_releases_on_finish`.
- Whether collect() lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_releases_on_cancel`.

`Publisher.collect(_:)`
- What collect(_:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion: `collect_by_count_values` and a holdout probe.
- What a subscriber of collect(_:) receives when the upstream finishes without an element: an
  element and the end, or the end alone: `collect_by_count_empty`.
- Whether collect(_:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `collect_by_count_upstream_failure` and a
  holdout probe.
- Whether collect(_:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `collect_by_count_demand_in_steps` and a holdout probe.
- Whether collect(_:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `collect_by_count_end_without_demand`.
- Whether collect(_:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `collect_by_count_failure_without_demand`.
- Whether collect(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `collect_by_count_cancel` and a holdout probe.
- What collect(_:) passes upstream for a second cancel() and for a request after cancel():
  `collect_by_count_cancel_twice`.
- What collect(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `collect_by_count_after_completion` and a holdout probe.
- Whether collect(_:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `collect_by_count_request_after_completion`.
- Whether the subscription a subscriber of collect(_:) receives is the one the upstream handed over
  or one of its own, and its text: `collect_by_count_subscription_identity`.
- Whether the subscription a subscriber of collect(_:) receives has a text, a mirror, and a
  playground description of its own: `collect_by_count_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  collect(_:) receives: `collect_by_count_subscription_mirror`.
- The playground description of the subscription a subscriber of collect(_:) receives:
  `collect_by_count_subscription_playground`.
- Whether collect(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `collect_by_count_inner_identity`.
- Whether what collect(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `collect_by_count_inner_describable`.
- The labels of the children and the display style of the mirror of what collect(_:) subscribes to
  the upstream: `collect_by_count_inner_mirror`.
- The playground description of what collect(_:) subscribes to the upstream:
  `collect_by_count_inner_playground`.
- Whether a subscriber of collect(_:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `collect_by_count_late_subscription`.
- What collect(_:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `collect_by_count_second_subscription`.
- Whether collect(_:) subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `collect_by_count_stored`.
- What two sinks on one publisher made by collect(_:) over a PassthroughSubject receive:
  `collect_by_count_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by collect(_:) after the first element
  starts from nothing or shares what the first sink has accumulated:
  `collect_by_count_subject_late_sink` and a holdout probe.
- Whether collect(_:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `collect_by_count_sequence_demand` and a holdout probe.
- Whether collect(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `collect_by_count_releases_on_finish`.
- Whether collect(_:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_by_count_releases_on_cancel`.
- Whether collect(_:) delivers an empty array or the end alone when the upstream finishes right
  after a full array: `collect_by_count_exact_multiple`.
- What collect(_:) does with the demand its subscriber returns from receive(_:) for an array:
  whether it hands it back to the upstream as it is or multiplied by the number given, requests it
  from the subscription, or drops it: `collect_by_count_returned_demand`.
- What collect(_:) with the number one delivers: an array of one element for each element and the
  end alone, or also an empty array at the end: `collect_by_count_count_one`.

`Publisher.ignoreOutput()`
- What ignoreOutput() asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion: `ignore_output_values` and a holdout probe.
- What a subscriber of ignoreOutput() receives when the upstream finishes without an element: an
  element and the end, or the end alone: `ignore_output_empty`.
- Whether ignoreOutput() delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `ignore_output_upstream_failure` and a
  holdout probe.
- Whether ignoreOutput() asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `ignore_output_demand_in_steps` and a holdout probe.
- Whether ignoreOutput() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `ignore_output_end_without_demand`.
- Whether ignoreOutput() passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `ignore_output_failure_without_demand`.
- Whether ignoreOutput() passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `ignore_output_cancel` and a holdout probe.
- What ignoreOutput() passes upstream for a second cancel() and for a request after cancel():
  `ignore_output_cancel_twice`.
- What ignoreOutput() does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `ignore_output_after_completion` and a holdout probe.
- Whether ignoreOutput() passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `ignore_output_request_after_completion`.
- Whether the subscription a subscriber of ignoreOutput() receives is the one the upstream handed
  over or one of its own, and its text: `ignore_output_subscription_identity`.
- Whether the subscription a subscriber of ignoreOutput() receives has a text, a mirror, and a
  playground description of its own: `ignore_output_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  ignoreOutput() receives: `ignore_output_subscription_mirror`.
- The playground description of the subscription a subscriber of ignoreOutput() receives:
  `ignore_output_subscription_playground`.
- Whether ignoreOutput() subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `ignore_output_inner_identity`.
- Whether what ignoreOutput() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `ignore_output_inner_describable`.
- The labels of the children and the display style of the mirror of what ignoreOutput() subscribes
  to the upstream: `ignore_output_inner_mirror`.
- The playground description of what ignoreOutput() subscribes to the upstream:
  `ignore_output_inner_playground`.
- Whether a subscriber of ignoreOutput() receives a subscription before the upstream hands one over
  or only then, and what the upstream is asked for when it does: `ignore_output_late_subscription`.
- What ignoreOutput() does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `ignore_output_second_subscription`.
- Whether ignoreOutput() subscribes to the upstream before a subscriber arrives, and whether the
  publisher it returns holds the upstream it was called on: `ignore_output_stored`.
- What two sinks on one publisher made by ignoreOutput() over a PassthroughSubject receive:
  `ignore_output_subject_two_sinks` and a holdout probe.
- Whether ignoreOutput() over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `ignore_output_sequence_demand` and a holdout probe.
- Whether ignoreOutput() lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `ignore_output_releases_on_finish`.
- Whether ignoreOutput() lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `ignore_output_releases_on_cancel`.

`Publisher.reduce(_:_:)`
- What reduce asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its closure runs: `reduce_values` and a holdout probe.
- What a subscriber of reduce receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its closure runs: `reduce_empty`.
- Whether reduce delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `reduce_upstream_failure` and a holdout probe.
- Whether reduce asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `reduce_demand_in_steps` and a holdout probe.
- Whether reduce delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `reduce_end_without_demand`.
- Whether reduce passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `reduce_failure_without_demand`.
- Whether reduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `reduce_cancel` and a holdout probe.
- What reduce passes upstream for a second cancel() and for a request after cancel():
  `reduce_cancel_twice`.
- What reduce does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `reduce_after_completion` and a
  holdout probe.
- Whether reduce passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `reduce_request_after_completion`.
- Whether the subscription a subscriber of reduce receives is the one the upstream handed over or
  one of its own, and its text: `reduce_subscription_identity`.
- Whether the subscription a subscriber of reduce receives has a text, a mirror, and a playground
  description of its own: `reduce_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  reduce receives: `reduce_subscription_mirror`.
- The playground description of the subscription a subscriber of reduce receives:
  `reduce_subscription_playground`.
- Whether reduce subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `reduce_inner_identity`.
- Whether what reduce subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `reduce_inner_describable`.
- The labels of the children and the display style of the mirror of what reduce subscribes to the
  upstream: `reduce_inner_mirror`.
- The playground description of what reduce subscribes to the upstream: `reduce_inner_playground`.
- Whether a subscriber of reduce receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `reduce_late_subscription`.
- What reduce does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `reduce_second_subscription`.
- Whether reduce subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `reduce_stored`.
- What two sinks on one publisher made by reduce over a PassthroughSubject receive, and how often
  its closure runs for each element: `reduce_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by reduce after the first element starts
  from nothing or shares what the first sink has accumulated: `reduce_subject_late_sink` and a
  holdout probe.
- Whether reduce over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `reduce_sequence_demand` and a holdout probe.
- Whether reduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `reduce_releases_on_finish`.
- Whether reduce lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `reduce_releases_on_cancel`.

`Publisher.tryReduce(_:_:)`
- What tryReduce asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `try_reduce_values` and a holdout probe.
- What a subscriber of tryReduce receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `try_reduce_empty`.
- Whether tryReduce delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `try_reduce_upstream_failure` and a holdout
  probe.
- Whether tryReduce asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `try_reduce_demand_in_steps` and a holdout probe.
- Whether tryReduce delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_reduce_end_without_demand`.
- Whether tryReduce passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_reduce_failure_without_demand`.
- Whether tryReduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_reduce_cancel` and a holdout probe.
- What tryReduce passes upstream for a second cancel() and for a request after cancel():
  `try_reduce_cancel_twice`.
- What tryReduce does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `try_reduce_after_completion`
  and a holdout probe.
- Whether tryReduce passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_reduce_request_after_completion`.
- Whether the subscription a subscriber of tryReduce receives is the one the upstream handed over or
  one of its own, and its text: `try_reduce_subscription_identity`.
- Whether the subscription a subscriber of tryReduce receives has a text, a mirror, and a playground
  description of its own: `try_reduce_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryReduce receives: `try_reduce_subscription_mirror`.
- The playground description of the subscription a subscriber of tryReduce receives:
  `try_reduce_subscription_playground`.
- Whether tryReduce subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `try_reduce_inner_identity`.
- Whether what tryReduce subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_reduce_inner_describable`.
- The labels of the children and the display style of the mirror of what tryReduce subscribes to the
  upstream: `try_reduce_inner_mirror`.
- The playground description of what tryReduce subscribes to the upstream:
  `try_reduce_inner_playground`.
- Whether a subscriber of tryReduce receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_reduce_late_subscription`.
- What tryReduce does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_reduce_second_subscription`.
- Whether tryReduce subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `try_reduce_stored`.
- What two sinks on one publisher made by tryReduce over a PassthroughSubject receive, and how often
  its closure runs for each element: `try_reduce_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by tryReduce after the first element
  starts from nothing or shares what the first sink has accumulated: `try_reduce_subject_late_sink`
  and a holdout probe.
- Whether tryReduce over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_reduce_sequence_demand` and a holdout probe.
- Whether tryReduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_reduce_releases_on_finish`.
- Whether tryReduce lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_reduce_releases_on_cancel`.
- Whether tryReduce cancels the upstream when its closure throws, in which order the failure and the
  cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_reduce_throws` and a holdout probe.
- Whether tryReduce passes a request and a cancel() upstream after its closure threw:
  `try_reduce_throws_then_request` and a holdout probe.
- Whether tryReduce passes a failure of the upstream on unchanged, as an error of the same type and
  value: `try_reduce_upstream_error_identity` and a holdout probe.

`Publisher.count()`
- What count() asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion: `count_values` and a holdout probe.
- What a subscriber of count() receives when the upstream finishes without an element: an element
  and the end, or the end alone: `count_empty`.
- Whether count() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `count_upstream_failure` and a holdout probe.
- Whether count() asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `count_demand_in_steps` and a holdout probe.
- Whether count() delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `count_end_without_demand`.
- Whether count() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `count_failure_without_demand`.
- Whether count() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: what it hands back to the upstream for the element and whether the
  subscriber receives anything: `count_cancel` and a holdout probe.
- What count() passes upstream for a second cancel() and for a request after cancel():
  `count_cancel_twice`.
- What count() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `count_after_completion` and a
  holdout probe.
- Whether count() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `count_request_after_completion`.
- Whether the subscription a subscriber of count() receives is the one the upstream handed over or
  one of its own, and its text: `count_subscription_identity`.
- Whether the subscription a subscriber of count() receives has a text, a mirror, and a playground
  description of its own: `count_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  count() receives: `count_subscription_mirror`.
- The playground description of the subscription a subscriber of count() receives:
  `count_subscription_playground`.
- Whether count() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `count_inner_identity`.
- Whether what count() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `count_inner_describable`.
- The labels of the children and the display style of the mirror of what count() subscribes to the
  upstream: `count_inner_mirror`.
- The playground description of what count() subscribes to the upstream: `count_inner_playground`.
- Whether a subscriber of count() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `count_late_subscription`.
- What count() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `count_second_subscription`.
- Whether count() subscribes to the upstream before a subscriber arrives, and whether the publisher
  it returns holds the upstream it was called on: `count_stored`.
- What two sinks on one publisher made by count() over a PassthroughSubject receive:
  `count_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by count() after the first element
  starts from nothing or shares what the first sink has accumulated: `count_subject_late_sink` and a
  holdout probe.
- Whether count() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `count_sequence_demand` and a holdout probe.
- Whether count() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `count_releases_on_finish`.
- Whether count() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `count_releases_on_cancel`.

`Publisher.min()`
- What min() asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its comparison of the elements runs: `min_values` and a holdout
  probe.
- What a subscriber of min() receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its comparison of the elements runs: `min_empty`.
- Whether min() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `min_upstream_failure` and a holdout probe.
- Whether min() asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `min_demand_in_steps` and a holdout probe.
- Whether min() delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `min_end_without_demand`.
- Whether min() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `min_failure_without_demand`.
- Whether min() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `min_cancel` and a holdout probe.
- What min() passes upstream for a second cancel() and for a request after cancel():
  `min_cancel_twice`.
- What min() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `min_after_completion` and a
  holdout probe.
- Whether min() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `min_request_after_completion`.
- Whether the subscription a subscriber of min() receives is the one the upstream handed over or one
  of its own, and its text: `min_subscription_identity`.
- Whether the subscription a subscriber of min() receives has a text, a mirror, and a playground
  description of its own: `min_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min() receives: `min_subscription_mirror`.
- The playground description of the subscription a subscriber of min() receives:
  `min_subscription_playground`.
- Whether min() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `min_inner_identity`.
- Whether what min() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `min_inner_describable`.
- The labels of the children and the display style of the mirror of what min() subscribes to the
  upstream: `min_inner_mirror`.
- The playground description of what min() subscribes to the upstream: `min_inner_playground`.
- Whether a subscriber of min() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `min_late_subscription`.
- What min() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `min_second_subscription`.
- Whether min() subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `min_stored`.
- What two sinks on one publisher made by min() over a PassthroughSubject receive, and how often its
  comparison of the elements runs for each element: `min_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by min() after the first element starts
  from nothing or shares what the first sink has accumulated: `min_subject_late_sink` and a holdout
  probe.
- Whether min() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `min_sequence_demand` and a holdout probe.
- Whether min() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_releases_on_finish`.
- Whether min() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `min_releases_on_cancel`.
- Which of three elements that are equal in the order min() delivers (the first, the last, or
  another), and with which operands and in which order its comparison of the elements runs:
  `min_ties` and a holdout probe.

`Publisher.max()`
- What max() asks the upstream for when a subscriber with an unlimited demand arrives (nothing, the
  same demand, or an unlimited one of its own), what it hands back to the upstream for each element,
  whether anything is delivered before the upstream finishes, and the order of the element and the
  end at the completion, and when its comparison of the elements runs: `max_values` and a holdout
  probe.
- What a subscriber of max() receives when the upstream finishes without an element: an element and
  the end, or the end alone, and whether its comparison of the elements runs: `max_empty`.
- Whether max() delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `max_upstream_failure` and a holdout probe.
- Whether max() asks the upstream for anything before its subscriber requests, and what it asks for
  at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `max_demand_in_steps` and a holdout probe.
- Whether max() delivers its element and the end at once, holds them until its subscriber requests,
  or never delivers them, when the upstream finishes before the subscriber requested anything, and
  what a second request then does: `max_end_without_demand`.
- Whether max() passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `max_failure_without_demand`.
- Whether max() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `max_cancel` and a holdout probe.
- What max() passes upstream for a second cancel() and for a request after cancel():
  `max_cancel_twice`.
- What max() does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `max_after_completion` and a
  holdout probe.
- Whether max() passes a request and a cancel() upstream, or delivers anything, after the upstream
  finished and the end was delivered: `max_request_after_completion`.
- Whether the subscription a subscriber of max() receives is the one the upstream handed over or one
  of its own, and its text: `max_subscription_identity`.
- Whether the subscription a subscriber of max() receives has a text, a mirror, and a playground
  description of its own: `max_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max() receives: `max_subscription_mirror`.
- The playground description of the subscription a subscriber of max() receives:
  `max_subscription_playground`.
- Whether max() subscribes the downstream subscriber itself to the upstream or an object of its own,
  and the text of what it subscribes: `max_inner_identity`.
- Whether what max() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `max_inner_describable`.
- The labels of the children and the display style of the mirror of what max() subscribes to the
  upstream: `max_inner_mirror`.
- The playground description of what max() subscribes to the upstream: `max_inner_playground`.
- Whether a subscriber of max() receives a subscription before the upstream hands one over or only
  then, and what the upstream is asked for when it does: `max_late_subscription`.
- What max() does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `max_second_subscription`.
- Whether max() subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `max_stored`.
- What two sinks on one publisher made by max() over a PassthroughSubject receive, and how often its
  comparison of the elements runs for each element: `max_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by max() after the first element starts
  from nothing or shares what the first sink has accumulated: `max_subject_late_sink` and a holdout
  probe.
- Whether max() over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `max_sequence_demand` and a holdout probe.
- Whether max() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_releases_on_finish`.
- Whether max() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `max_releases_on_cancel`.
- Which of three elements that are equal in the order max() delivers (the first, the last, or
  another), and with which operands and in which order its comparison of the elements runs:
  `max_ties` and a holdout probe.

`Publisher.min(by:)`
- What min(by:) asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `min_by_values` and a holdout probe.
- What a subscriber of min(by:) receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `min_by_empty`.
- Whether min(by:) delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `min_by_upstream_failure` and a holdout probe.
- Whether min(by:) asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `min_by_demand_in_steps` and a holdout probe.
- Whether min(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `min_by_end_without_demand`.
- Whether min(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `min_by_failure_without_demand`.
- Whether min(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `min_by_cancel` and a holdout probe.
- What min(by:) passes upstream for a second cancel() and for a request after cancel():
  `min_by_cancel_twice`.
- What min(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `min_by_after_completion` and a
  holdout probe.
- Whether min(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `min_by_request_after_completion`.
- Whether the subscription a subscriber of min(by:) receives is the one the upstream handed over or
  one of its own, and its text: `min_by_subscription_identity`.
- Whether the subscription a subscriber of min(by:) receives has a text, a mirror, and a playground
  description of its own: `min_by_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  min(by:) receives: `min_by_subscription_mirror`.
- The playground description of the subscription a subscriber of min(by:) receives:
  `min_by_subscription_playground`.
- Whether min(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `min_by_inner_identity`.
- Whether what min(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `min_by_inner_describable`.
- The labels of the children and the display style of the mirror of what min(by:) subscribes to the
  upstream: `min_by_inner_mirror`.
- The playground description of what min(by:) subscribes to the upstream: `min_by_inner_playground`.
- Whether a subscriber of min(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `min_by_late_subscription`.
- What min(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `min_by_second_subscription`.
- Whether min(by:) subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `min_by_stored`.
- What two sinks on one publisher made by min(by:) over a PassthroughSubject receive, and how often
  its closure runs for each element: `min_by_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by min(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `min_by_subject_late_sink` and
  a holdout probe.
- Whether min(by:) over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `min_by_sequence_demand` and a holdout probe.
- Whether min(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_by_releases_on_finish`.
- Whether min(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `min_by_releases_on_cancel`.
- Which of three elements that are equal in the order min(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `min_by_ties` and a holdout
  probe.
- With which operands and in which order the closure runs for each element: `min_by_page_example`.

`Publisher.max(by:)`
- What max(by:) asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `max_by_values` and a holdout probe.
- What a subscriber of max(by:) receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `max_by_empty`.
- Whether max(by:) delivers what it holds before the failure, and what it does with an element and a
  normal end the upstream sends after the failure: `max_by_upstream_failure` and a holdout probe.
- Whether max(by:) asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `max_by_demand_in_steps` and a holdout probe.
- Whether max(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `max_by_end_without_demand`.
- Whether max(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `max_by_failure_without_demand`.
- Whether max(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `max_by_cancel` and a holdout probe.
- What max(by:) passes upstream for a second cancel() and for a request after cancel():
  `max_by_cancel_twice`.
- What max(by:) does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `max_by_after_completion` and a
  holdout probe.
- Whether max(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `max_by_request_after_completion`.
- Whether the subscription a subscriber of max(by:) receives is the one the upstream handed over or
  one of its own, and its text: `max_by_subscription_identity`.
- Whether the subscription a subscriber of max(by:) receives has a text, a mirror, and a playground
  description of its own: `max_by_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  max(by:) receives: `max_by_subscription_mirror`.
- The playground description of the subscription a subscriber of max(by:) receives:
  `max_by_subscription_playground`.
- Whether max(by:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `max_by_inner_identity`.
- Whether what max(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `max_by_inner_describable`.
- The labels of the children and the display style of the mirror of what max(by:) subscribes to the
  upstream: `max_by_inner_mirror`.
- The playground description of what max(by:) subscribes to the upstream: `max_by_inner_playground`.
- Whether a subscriber of max(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `max_by_late_subscription`.
- What max(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `max_by_second_subscription`.
- Whether max(by:) subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `max_by_stored`.
- What two sinks on one publisher made by max(by:) over a PassthroughSubject receive, and how often
  its closure runs for each element: `max_by_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by max(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `max_by_subject_late_sink` and
  a holdout probe.
- Whether max(by:) over a sequence publisher consumes the sequence when it is subscribed to or only
  once its subscriber requests, and what the subscriber receives for a demand of one:
  `max_by_sequence_demand` and a holdout probe.
- Whether max(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `max_by_releases_on_finish`.
- Whether max(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `max_by_releases_on_cancel`.
- Which of three elements that are equal in the order max(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `max_by_ties` and a holdout
  probe.
- Whether that outcome holds, since the parameter is described as true for operands in increasing
  order and the example's closure is true for decreasing ones: `max_by_page_example`.

`Publisher.tryMin(by:)`
- What tryMin(by:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_min_values` and a holdout
  probe.
- What a subscriber of tryMin(by:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_min_empty`.
- Whether tryMin(by:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_min_upstream_failure` and a holdout
  probe.
- Whether tryMin(by:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_min_demand_in_steps` and a holdout probe.
- Whether tryMin(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_min_end_without_demand`.
- Whether tryMin(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_min_failure_without_demand`.
- Whether tryMin(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_min_cancel` and a holdout probe.
- What tryMin(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_min_cancel_twice`.
- What tryMin(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_min_after_completion` and a holdout probe.
- Whether tryMin(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_min_request_after_completion`.
- Whether the subscription a subscriber of tryMin(by:) receives is the one the upstream handed over
  or one of its own, and its text: `try_min_subscription_identity`.
- Whether the subscription a subscriber of tryMin(by:) receives has a text, a mirror, and a
  playground description of its own: `try_min_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMin(by:) receives: `try_min_subscription_mirror`.
- The playground description of the subscription a subscriber of tryMin(by:) receives:
  `try_min_subscription_playground`.
- Whether tryMin(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_min_inner_identity`.
- Whether what tryMin(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_min_inner_describable`.
- The labels of the children and the display style of the mirror of what tryMin(by:) subscribes to
  the upstream: `try_min_inner_mirror`.
- The playground description of what tryMin(by:) subscribes to the upstream:
  `try_min_inner_playground`.
- Whether a subscriber of tryMin(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_min_late_subscription`.
- What tryMin(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_min_second_subscription`.
- Whether tryMin(by:) subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on: `try_min_stored`.
- What two sinks on one publisher made by tryMin(by:) over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_min_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by tryMin(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `try_min_subject_late_sink` and
  a holdout probe.
- Whether tryMin(by:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_min_sequence_demand` and a holdout probe.
- Whether tryMin(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_min_releases_on_finish`.
- Whether tryMin(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_min_releases_on_cancel`.
- Whether tryMin(by:) cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_min_throws` and a holdout probe.
- Whether tryMin(by:) passes a request and a cancel() upstream after its closure threw:
  `try_min_throws_then_request` and a holdout probe.
- Whether tryMin(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_min_upstream_error_identity` and a holdout probe.
- Which of three elements that are equal in the order tryMin(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `try_min_ties` and a
  holdout probe.
- With which operands the closure runs before it throws, and whether the page's outcome holds at
  all, since it does only if the odd element reaches the closure as the first operand:
  `try_min_page_example`.

`Publisher.tryMax(by:)`
- What tryMax(by:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_max_values` and a holdout
  probe.
- What a subscriber of tryMax(by:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_max_empty`.
- Whether tryMax(by:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_max_upstream_failure` and a holdout
  probe.
- Whether tryMax(by:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_max_demand_in_steps` and a holdout probe.
- Whether tryMax(by:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_max_end_without_demand`.
- Whether tryMax(by:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_max_failure_without_demand`.
- Whether tryMax(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_max_cancel` and a holdout probe.
- What tryMax(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_max_cancel_twice`.
- What tryMax(by:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_max_after_completion` and a holdout probe.
- Whether tryMax(by:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_max_request_after_completion`.
- Whether the subscription a subscriber of tryMax(by:) receives is the one the upstream handed over
  or one of its own, and its text: `try_max_subscription_identity`.
- Whether the subscription a subscriber of tryMax(by:) receives has a text, a mirror, and a
  playground description of its own: `try_max_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryMax(by:) receives: `try_max_subscription_mirror`.
- The playground description of the subscription a subscriber of tryMax(by:) receives:
  `try_max_subscription_playground`.
- Whether tryMax(by:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_max_inner_identity`.
- Whether what tryMax(by:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_max_inner_describable`.
- The labels of the children and the display style of the mirror of what tryMax(by:) subscribes to
  the upstream: `try_max_inner_mirror`.
- The playground description of what tryMax(by:) subscribes to the upstream:
  `try_max_inner_playground`.
- Whether a subscriber of tryMax(by:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `try_max_late_subscription`.
- What tryMax(by:) does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `try_max_second_subscription`.
- Whether tryMax(by:) subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on: `try_max_stored`.
- What two sinks on one publisher made by tryMax(by:) over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_max_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by tryMax(by:) after the first element
  starts from nothing or shares what the first sink has accumulated: `try_max_subject_late_sink` and
  a holdout probe.
- Whether tryMax(by:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_max_sequence_demand` and a holdout probe.
- Whether tryMax(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_max_releases_on_finish`.
- Whether tryMax(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_max_releases_on_cancel`.
- Whether tryMax(by:) cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_max_throws` and a holdout probe.
- Whether tryMax(by:) passes a request and a cancel() upstream after its closure threw:
  `try_max_throws_then_request` and a holdout probe.
- Whether tryMax(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_max_upstream_error_identity` and a holdout probe.
- Which of three elements that are equal in the order tryMax(by:) delivers (the first, the last, or
  another), and with which operands and in which order its closure runs: `try_max_ties` and a
  holdout probe.
- With which operands the closure runs before it throws, and whether the page's outcome holds at
  all, since it does only if the odd element reaches the closure as the first operand:
  `try_max_page_example`.

`Publisher.contains(_:)`
- What contains(_:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its comparison of the elements runs:
  `contains_values` and a holdout probe.
- What a subscriber of contains(_:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its comparison of the elements runs:
  `contains_empty`.
- Whether contains(_:) delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `contains_upstream_failure` and a holdout
  probe.
- Whether contains(_:) asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `contains_demand_in_steps` and a holdout probe.
- Whether contains(_:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `contains_end_without_demand`.
- Whether contains(_:) passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `contains_failure_without_demand`.
- Whether contains(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its comparison of the elements still runs and whether the
  subscriber receives anything: `contains_cancel` and a holdout probe.
- What contains(_:) passes upstream for a second cancel() and for a request after cancel():
  `contains_cancel_twice`.
- What contains(_:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `contains_after_completion` and a holdout probe.
- Whether contains(_:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `contains_request_after_completion`.
- Whether the subscription a subscriber of contains(_:) receives is the one the upstream handed over
  or one of its own, and its text: `contains_subscription_identity`.
- Whether the subscription a subscriber of contains(_:) receives has a text, a mirror, and a
  playground description of its own: `contains_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(_:) receives: `contains_subscription_mirror`.
- The playground description of the subscription a subscriber of contains(_:) receives:
  `contains_subscription_playground`.
- Whether contains(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `contains_inner_identity`.
- Whether what contains(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_inner_describable`.
- The labels of the children and the display style of the mirror of what contains(_:) subscribes to
  the upstream: `contains_inner_mirror`.
- The playground description of what contains(_:) subscribes to the upstream:
  `contains_inner_playground`.
- Whether a subscriber of contains(_:) receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `contains_late_subscription`.
- What contains(_:) does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `contains_second_subscription`.
- Whether contains(_:) subscribes to the upstream or runs its comparison of the elements before a
  subscriber arrives, and whether the publisher it returns holds the upstream it was called on:
  `contains_stored`.
- What two sinks on one publisher made by contains(_:) over a PassthroughSubject receive, and how
  often its comparison of the elements runs for each element: `contains_subject_two_sinks` and a
  holdout probe.
- Whether a second sink that subscribes to a publisher made by contains(_:) after the first element
  starts from nothing or shares what the first sink has accumulated: `contains_subject_late_sink`
  and a holdout probe.
- Whether contains(_:) over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `contains_sequence_demand` and a holdout probe.
- Whether contains(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `contains_releases_on_finish`.
- Whether contains(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_releases_on_cancel`.
- Whether contains(_:) cancels the upstream at that element, in which order the element, the end,
  and the cancel() come, what it hands back to the upstream for that element, and what it does with
  an element and a completion the upstream sends afterwards: `contains_early_result` and a holdout
  probe.
- Whether contains(_:) passes a request and a cancel() upstream after it delivered its result before
  the upstream finished: `contains_early_result_then_request`.

`Publisher.contains(where:)`
- What contains(where:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `contains_where_values` and a
  holdout probe.
- What a subscriber of contains(where:) receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `contains_where_empty`.
- Whether contains(where:) delivers what it holds before the failure, and what it does with an
  element and a normal end the upstream sends after the failure: `contains_where_upstream_failure`
  and a holdout probe.
- Whether contains(where:) asks the upstream for anything before its subscriber requests, and what
  it asks for at a first request of a number, at a second request of a number, and at an unlimited
  one: each request passed on, each replaced by an unlimited one, one request only, or none:
  `contains_where_demand_in_steps` and a holdout probe.
- Whether contains(where:) delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `contains_where_end_without_demand`.
- Whether contains(where:) passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `contains_where_failure_without_demand`.
- Whether contains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its closure still runs and whether the
  subscriber receives anything: `contains_where_cancel` and a holdout probe.
- What contains(where:) passes upstream for a second cancel() and for a request after cancel():
  `contains_where_cancel_twice`.
- What contains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `contains_where_after_completion` and a holdout probe.
- Whether contains(where:) passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `contains_where_request_after_completion`.
- Whether the subscription a subscriber of contains(where:) receives is the one the upstream handed
  over or one of its own, and its text: `contains_where_subscription_identity`.
- Whether the subscription a subscriber of contains(where:) receives has a text, a mirror, and a
  playground description of its own: `contains_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  contains(where:) receives: `contains_where_subscription_mirror`.
- The playground description of the subscription a subscriber of contains(where:) receives:
  `contains_where_subscription_playground`.
- Whether contains(where:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `contains_where_inner_identity`.
- Whether what contains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `contains_where_inner_describable`.
- The labels of the children and the display style of the mirror of what contains(where:) subscribes
  to the upstream: `contains_where_inner_mirror`.
- The playground description of what contains(where:) subscribes to the upstream:
  `contains_where_inner_playground`.
- Whether a subscriber of contains(where:) receives a subscription before the upstream hands one
  over or only then, and what the upstream is asked for when it does:
  `contains_where_late_subscription`.
- What contains(where:) does with a second subscription the upstream hands over: whether it passes
  it on, requests from it, cancels it, or ignores it: `contains_where_second_subscription`.
- Whether contains(where:) subscribes to the upstream or runs its closure before a subscriber
  arrives, and whether the publisher it returns holds the upstream it was called on:
  `contains_where_stored`.
- What two sinks on one publisher made by contains(where:) over a PassthroughSubject receive, and
  how often its closure runs for each element: `contains_where_subject_two_sinks` and a holdout
  probe.
- Whether a second sink that subscribes to a publisher made by contains(where:) after the first
  element starts from nothing or shares what the first sink has accumulated:
  `contains_where_subject_late_sink` and a holdout probe.
- Whether contains(where:) over a sequence publisher consumes the sequence when it is subscribed to
  or only once its subscriber requests, and what the subscriber receives for a demand of one:
  `contains_where_sequence_demand` and a holdout probe.
- Whether contains(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `contains_where_releases_on_finish`.
- Whether contains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_where_releases_on_cancel`.
- Whether contains(where:) cancels the upstream at that element, in which order the element, the
  end, and the cancel() come, what it hands back to the upstream for that element, and what it does
  with an element and a completion the upstream sends afterwards: `contains_where_early_result` and
  a holdout probe.
- Whether contains(where:) passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `contains_where_early_result_then_request`.

`Publisher.tryContains(where:)`
- What tryContains(where:) asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_contains_where_values` and
  a holdout probe.
- What a subscriber of tryContains(where:) receives when the upstream finishes without an element:
  an element and the end, or the end alone, and whether its closure runs:
  `try_contains_where_empty`.
- Whether tryContains(where:) delivers what it holds before the failure, and what it does with an
  element and a normal end the upstream sends after the failure:
  `try_contains_where_upstream_failure` and a holdout probe.
- Whether tryContains(where:) asks the upstream for anything before its subscriber requests, and
  what it asks for at a first request of a number, at a second request of a number, and at an
  unlimited one: each request passed on, each replaced by an unlimited one, one request only, or
  none: `try_contains_where_demand_in_steps` and a holdout probe.
- Whether tryContains(where:) delivers its element and the end at once, holds them until its
  subscriber requests, or never delivers them, when the upstream finishes before the subscriber
  requested anything, and what a second request then does: `try_contains_where_end_without_demand`.
- Whether tryContains(where:) passes a failure of the upstream on at once or holds it until its
  subscriber requests, when the subscriber requested nothing:
  `try_contains_where_failure_without_demand`.
- Whether tryContains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether its closure still runs and whether the
  subscriber receives anything: `try_contains_where_cancel` and a holdout probe.
- What tryContains(where:) passes upstream for a second cancel() and for a request after cancel():
  `try_contains_where_cancel_twice`.
- What tryContains(where:) does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_contains_where_after_completion` and a holdout probe.
- Whether tryContains(where:) passes a request and a cancel() upstream, or delivers anything, after
  the upstream finished and the end was delivered: `try_contains_where_request_after_completion`.
- Whether the subscription a subscriber of tryContains(where:) receives is the one the upstream
  handed over or one of its own, and its text: `try_contains_where_subscription_identity`.
- Whether the subscription a subscriber of tryContains(where:) receives has a text, a mirror, and a
  playground description of its own: `try_contains_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryContains(where:) receives: `try_contains_where_subscription_mirror`.
- The playground description of the subscription a subscriber of tryContains(where:) receives:
  `try_contains_where_subscription_playground`.
- Whether tryContains(where:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `try_contains_where_inner_identity`.
- Whether what tryContains(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_contains_where_inner_describable`.
- The labels of the children and the display style of the mirror of what tryContains(where:)
  subscribes to the upstream: `try_contains_where_inner_mirror`.
- The playground description of what tryContains(where:) subscribes to the upstream:
  `try_contains_where_inner_playground`.
- Whether a subscriber of tryContains(where:) receives a subscription before the upstream hands one
  over or only then, and what the upstream is asked for when it does:
  `try_contains_where_late_subscription`.
- What tryContains(where:) does with a second subscription the upstream hands over: whether it
  passes it on, requests from it, cancels it, or ignores it:
  `try_contains_where_second_subscription`.
- Whether tryContains(where:) subscribes to the upstream or runs its closure before a subscriber
  arrives, and whether the publisher it returns holds the upstream it was called on:
  `try_contains_where_stored`.
- What two sinks on one publisher made by tryContains(where:) over a PassthroughSubject receive, and
  how often its closure runs for each element: `try_contains_where_subject_two_sinks` and a holdout
  probe.
- Whether a second sink that subscribes to a publisher made by tryContains(where:) after the first
  element starts from nothing or shares what the first sink has accumulated:
  `try_contains_where_subject_late_sink` and a holdout probe.
- Whether tryContains(where:) over a sequence publisher consumes the sequence when it is subscribed
  to or only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_contains_where_sequence_demand` and a holdout probe.
- Whether tryContains(where:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `try_contains_where_releases_on_finish`.
- Whether tryContains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_contains_where_releases_on_cancel`.
- Whether tryContains(where:) cancels the upstream when its closure throws, in which order the
  failure and the cancel() come, what it hands back to the upstream for that element, and what it
  does with an element and a completion the upstream sends afterwards: `try_contains_where_throws`
  and a holdout probe.
- Whether tryContains(where:) passes a request and a cancel() upstream after its closure threw:
  `try_contains_where_throws_then_request` and a holdout probe.
- Whether tryContains(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_contains_where_upstream_error_identity` and a holdout probe.
- Whether tryContains(where:) cancels the upstream at that element, in which order the element, the
  end, and the cancel() come, what it hands back to the upstream for that element, and what it does
  with an element and a completion the upstream sends afterwards: `try_contains_where_early_result`
  and a holdout probe.
- Whether tryContains(where:) passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `try_contains_where_early_result_then_request`.

`Publisher.allSatisfy(_:)`
- What allSatisfy asks the upstream for when a subscriber with an unlimited demand arrives (nothing,
  the same demand, or an unlimited one of its own), what it hands back to the upstream for each
  element, whether anything is delivered before the upstream finishes, and the order of the element
  and the end at the completion, and when its closure runs: `all_satisfy_values` and a holdout
  probe.
- What a subscriber of allSatisfy receives when the upstream finishes without an element: an element
  and the end, or the end alone, and whether its closure runs: `all_satisfy_empty`.
- Whether allSatisfy delivers what it holds before the failure, and what it does with an element and
  a normal end the upstream sends after the failure: `all_satisfy_upstream_failure` and a holdout
  probe.
- Whether allSatisfy asks the upstream for anything before its subscriber requests, and what it asks
  for at a first request of a number, at a second request of a number, and at an unlimited one: each
  request passed on, each replaced by an unlimited one, one request only, or none:
  `all_satisfy_demand_in_steps` and a holdout probe.
- Whether allSatisfy delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `all_satisfy_end_without_demand`.
- Whether allSatisfy passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `all_satisfy_failure_without_demand`.
- Whether allSatisfy passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `all_satisfy_cancel` and a holdout probe.
- What allSatisfy passes upstream for a second cancel() and for a request after cancel():
  `all_satisfy_cancel_twice`.
- What allSatisfy does with an element and a second completion the upstream sends after it finished:
  whether its subscriber receives a second element or a second end: `all_satisfy_after_completion`
  and a holdout probe.
- Whether allSatisfy passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `all_satisfy_request_after_completion`.
- Whether the subscription a subscriber of allSatisfy receives is the one the upstream handed over
  or one of its own, and its text: `all_satisfy_subscription_identity`.
- Whether the subscription a subscriber of allSatisfy receives has a text, a mirror, and a
  playground description of its own: `all_satisfy_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  allSatisfy receives: `all_satisfy_subscription_mirror`.
- The playground description of the subscription a subscriber of allSatisfy receives:
  `all_satisfy_subscription_playground`.
- Whether allSatisfy subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `all_satisfy_inner_identity`.
- Whether what allSatisfy subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `all_satisfy_inner_describable`.
- The labels of the children and the display style of the mirror of what allSatisfy subscribes to
  the upstream: `all_satisfy_inner_mirror`.
- The playground description of what allSatisfy subscribes to the upstream:
  `all_satisfy_inner_playground`.
- Whether a subscriber of allSatisfy receives a subscription before the upstream hands one over or
  only then, and what the upstream is asked for when it does: `all_satisfy_late_subscription`.
- What allSatisfy does with a second subscription the upstream hands over: whether it passes it on,
  requests from it, cancels it, or ignores it: `all_satisfy_second_subscription`.
- Whether allSatisfy subscribes to the upstream or runs its closure before a subscriber arrives, and
  whether the publisher it returns holds the upstream it was called on: `all_satisfy_stored`.
- What two sinks on one publisher made by allSatisfy over a PassthroughSubject receive, and how
  often its closure runs for each element: `all_satisfy_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by allSatisfy after the first element
  starts from nothing or shares what the first sink has accumulated: `all_satisfy_subject_late_sink`
  and a holdout probe.
- Whether allSatisfy over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `all_satisfy_sequence_demand` and a holdout probe.
- Whether allSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `all_satisfy_releases_on_finish`.
- Whether allSatisfy lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `all_satisfy_releases_on_cancel`.
- Whether allSatisfy cancels the upstream at that element, in which order the element, the end, and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `all_satisfy_early_result` and a holdout
  probe.
- Whether allSatisfy passes a request and a cancel() upstream after it delivered its result before
  the upstream finished: `all_satisfy_early_result_then_request`.

`Publisher.tryAllSatisfy(_:)`
- What tryAllSatisfy asks the upstream for when a subscriber with an unlimited demand arrives
  (nothing, the same demand, or an unlimited one of its own), what it hands back to the upstream for
  each element, whether anything is delivered before the upstream finishes, and the order of the
  element and the end at the completion, and when its closure runs: `try_all_satisfy_values` and a
  holdout probe.
- What a subscriber of tryAllSatisfy receives when the upstream finishes without an element: an
  element and the end, or the end alone, and whether its closure runs: `try_all_satisfy_empty`.
- Whether tryAllSatisfy delivers what it holds before the failure, and what it does with an element
  and a normal end the upstream sends after the failure: `try_all_satisfy_upstream_failure` and a
  holdout probe.
- Whether tryAllSatisfy asks the upstream for anything before its subscriber requests, and what it
  asks for at a first request of a number, at a second request of a number, and at an unlimited one:
  each request passed on, each replaced by an unlimited one, one request only, or none:
  `try_all_satisfy_demand_in_steps` and a holdout probe.
- Whether tryAllSatisfy delivers its element and the end at once, holds them until its subscriber
  requests, or never delivers them, when the upstream finishes before the subscriber requested
  anything, and what a second request then does: `try_all_satisfy_end_without_demand`.
- Whether tryAllSatisfy passes a failure of the upstream on at once or holds it until its subscriber
  requests, when the subscriber requested nothing: `try_all_satisfy_failure_without_demand`.
- Whether tryAllSatisfy passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether its closure still runs and whether the subscriber receives
  anything: `try_all_satisfy_cancel` and a holdout probe.
- What tryAllSatisfy passes upstream for a second cancel() and for a request after cancel():
  `try_all_satisfy_cancel_twice`.
- What tryAllSatisfy does with an element and a second completion the upstream sends after it
  finished: whether its subscriber receives a second element or a second end:
  `try_all_satisfy_after_completion` and a holdout probe.
- Whether tryAllSatisfy passes a request and a cancel() upstream, or delivers anything, after the
  upstream finished and the end was delivered: `try_all_satisfy_request_after_completion`.
- Whether the subscription a subscriber of tryAllSatisfy receives is the one the upstream handed
  over or one of its own, and its text: `try_all_satisfy_subscription_identity`.
- Whether the subscription a subscriber of tryAllSatisfy receives has a text, a mirror, and a
  playground description of its own: `try_all_satisfy_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryAllSatisfy receives: `try_all_satisfy_subscription_mirror`.
- The playground description of the subscription a subscriber of tryAllSatisfy receives:
  `try_all_satisfy_subscription_playground`.
- Whether tryAllSatisfy subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `try_all_satisfy_inner_identity`.
- Whether what tryAllSatisfy subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_all_satisfy_inner_describable`.
- The labels of the children and the display style of the mirror of what tryAllSatisfy subscribes to
  the upstream: `try_all_satisfy_inner_mirror`.
- The playground description of what tryAllSatisfy subscribes to the upstream:
  `try_all_satisfy_inner_playground`.
- Whether a subscriber of tryAllSatisfy receives a subscription before the upstream hands one over
  or only then, and what the upstream is asked for when it does:
  `try_all_satisfy_late_subscription`.
- What tryAllSatisfy does with a second subscription the upstream hands over: whether it passes it
  on, requests from it, cancels it, or ignores it: `try_all_satisfy_second_subscription`.
- Whether tryAllSatisfy subscribes to the upstream or runs its closure before a subscriber arrives,
  and whether the publisher it returns holds the upstream it was called on:
  `try_all_satisfy_stored`.
- What two sinks on one publisher made by tryAllSatisfy over a PassthroughSubject receive, and how
  often its closure runs for each element: `try_all_satisfy_subject_two_sinks` and a holdout probe.
- Whether a second sink that subscribes to a publisher made by tryAllSatisfy after the first element
  starts from nothing or shares what the first sink has accumulated:
  `try_all_satisfy_subject_late_sink` and a holdout probe.
- Whether tryAllSatisfy over a sequence publisher consumes the sequence when it is subscribed to or
  only once its subscriber requests, and what the subscriber receives for a demand of one:
  `try_all_satisfy_sequence_demand` and a holdout probe.
- Whether tryAllSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_all_satisfy_releases_on_finish`.
- Whether tryAllSatisfy lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_all_satisfy_releases_on_cancel`.
- Whether tryAllSatisfy cancels the upstream when its closure throws, in which order the failure and
  the cancel() come, what it hands back to the upstream for that element, and what it does with an
  element and a completion the upstream sends afterwards: `try_all_satisfy_throws` and a holdout
  probe.
- Whether tryAllSatisfy passes a request and a cancel() upstream after its closure threw:
  `try_all_satisfy_throws_then_request` and a holdout probe.
- Whether tryAllSatisfy passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_all_satisfy_upstream_error_identity` and a holdout probe.
- Whether tryAllSatisfy cancels the upstream at that element, in which order the element, the end,
  and the cancel() come, what it hands back to the upstream for that element, and what it does with
  an element and a completion the upstream sends afterwards: `try_all_satisfy_early_result` and a
  holdout probe.
- Whether tryAllSatisfy passes a request and a cancel() upstream after it delivered its result
  before the upstream finished: `try_all_satisfy_early_result_then_request`.

`Publishers.Collect.init(upstream:)`
- What a subscriber of a publisher made with Publishers.Collect.init(upstream:) receives:
  `Collect_init_values` and a holdout probe.
- What Publishers.Collect.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Collect_init_boundary`.
- Whether a publisher made with Publishers.Collect.init(upstream:) behaves as the one collect()
  returns: the events of both for the same elements: `Collect_init_same_as_operator`.

`Publishers.CollectByCount.init(upstream:count:)`
- What a subscriber of a publisher made with Publishers.CollectByCount.init(upstream:count:)
  receives: `CollectByCount_init_values` and a holdout probe.
- What Publishers.CollectByCount.init(upstream:count:) does at the call: whether it subscribes to
  the upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `CollectByCount_init_boundary`.
- Whether a publisher made with Publishers.CollectByCount.init(upstream:count:) behaves as the one
  collect(_:) returns: the events of both for the same elements:
  `CollectByCount_init_same_as_operator`.

`Publishers.IgnoreOutput.init(upstream:)`
- What a subscriber of a publisher made with Publishers.IgnoreOutput.init(upstream:) receives:
  `IgnoreOutput_init_values` and a holdout probe.
- What Publishers.IgnoreOutput.init(upstream:) does at the call: whether it subscribes to the
  upstream before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `IgnoreOutput_init_boundary`.
- Whether a publisher made with Publishers.IgnoreOutput.init(upstream:) behaves as the one
  ignoreOutput() returns: the events of both for the same elements:
  `IgnoreOutput_init_same_as_operator`.

`Publishers.Reduce.init(upstream:initial:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.Reduce.init(upstream:initial:nextPartialResult:) receives: `Reduce_init_values` and a
  holdout probe.
- What Publishers.Reduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Reduce_init_boundary`.
- Whether a publisher made with Publishers.Reduce.init(upstream:initial:nextPartialResult:) behaves
  as the one reduce returns: the events of both for the same elements:
  `Reduce_init_same_as_operator`.

`Publishers.TryReduce.init(upstream:initial:nextPartialResult:)`
- What a subscriber of a publisher made with
  Publishers.TryReduce.init(upstream:initial:nextPartialResult:) receives: `TryReduce_init_values`
  and a holdout probe.
- What Publishers.TryReduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryReduce_init_boundary`.
- Whether a publisher made with Publishers.TryReduce.init(upstream:initial:nextPartialResult:)
  behaves as the one tryReduce returns: the events of both for the same elements:
  `TryReduce_init_same_as_operator`.

`Publishers.Count.init(upstream:)`
- What a subscriber of a publisher made with Publishers.Count.init(upstream:) receives:
  `Count_init_values` and a holdout probe.
- What Publishers.Count.init(upstream:) does at the call: whether it subscribes to the upstream
  before a subscriber arrives, and what a subscriber receives when the upstream then finishes
  without an element: `Count_init_boundary`.
- Whether a publisher made with Publishers.Count.init(upstream:) behaves as the one count() returns:
  the events of both for the same elements: `Count_init_same_as_operator`.

`Publishers.Comparison.init(upstream:areInIncreasingOrder:)`
- What a subscriber of a publisher made with
  Publishers.Comparison.init(upstream:areInIncreasingOrder:) receives: above all whether it delivers
  the smallest or the largest element by the closure, which the pages of the type do not say:
  `Comparison_init_values` and a holdout probe.
- What Publishers.Comparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Comparison_init_boundary`.
- Whether a publisher made with Publishers.Comparison.init(upstream:areInIncreasingOrder:) behaves
  as the one min(by:) returns or as the one max(by:) returns for the same closure and elements:
  `Comparison_init_same_as_operator`.

`Publishers.TryComparison.init(upstream:areInIncreasingOrder:)`
- What a subscriber of a publisher made with
  Publishers.TryComparison.init(upstream:areInIncreasingOrder:) receives: above all whether it
  delivers the smallest or the largest element by the closure, which the pages of the type do not
  say: `TryComparison_init_values` and a holdout probe.
- What Publishers.TryComparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs the closure before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryComparison_init_boundary`.
- Whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:)
  behaves as the one tryMin(by:) returns or as the one tryMax(by:) returns for the same closure and
  elements: `TryComparison_init_same_as_operator`.

`Publishers.Contains.init(upstream:output:)`
- What a subscriber of a publisher made with Publishers.Contains.init(upstream:output:) receives:
  `Contains_init_values` and a holdout probe.
- What Publishers.Contains.init(upstream:output:) does at the call: whether it subscribes to the
  upstream or runs the closure before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Contains_init_boundary`.
- Whether a publisher made with Publishers.Contains.init(upstream:output:) behaves as the one
  contains(_:) returns: the events of both for the same elements: `Contains_init_same_as_operator`.

`Publishers.ContainsWhere.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.ContainsWhere.init(upstream:predicate:)
  receives: `ContainsWhere_init_values` and a holdout probe.
- What Publishers.ContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `ContainsWhere_init_boundary`.
- Whether a publisher made with Publishers.ContainsWhere.init(upstream:predicate:) behaves as the
  one contains(where:) returns: the events of both for the same elements:
  `ContainsWhere_init_same_as_operator`.

`Publishers.TryContainsWhere.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:)
  receives: `TryContainsWhere_init_values` and a holdout probe.
- What Publishers.TryContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes
  to the upstream or runs the closure before a subscriber arrives, and what a subscriber receives
  when the upstream then finishes without an element: `TryContainsWhere_init_boundary`.
- Whether a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:) behaves as the
  one tryContains(where:) returns: the events of both for the same elements:
  `TryContainsWhere_init_same_as_operator`.

`Publishers.AllSatisfy.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.AllSatisfy.init(upstream:predicate:)
  receives: `AllSatisfy_init_values` and a holdout probe.
- What Publishers.AllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `AllSatisfy_init_boundary`.
- Whether a publisher made with Publishers.AllSatisfy.init(upstream:predicate:) behaves as the one
  allSatisfy returns: the events of both for the same elements: `AllSatisfy_init_same_as_operator`.

`Publishers.TryAllSatisfy.init(upstream:predicate:)`
- What a subscriber of a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:)
  receives: `TryAllSatisfy_init_values` and a holdout probe.
- What Publishers.TryAllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs the closure before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryAllSatisfy_init_boundary`.
- Whether a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:) behaves as the
  one tryAllSatisfy returns: the events of both for the same elements:
  `TryAllSatisfy_init_same_as_operator`.

`Publishers.Comparison.areInIncreasingOrder`
- Whether Publishers.Comparison.areInIncreasingOrder of a publisher min(by:) returned is the closure
  given or one that changes the operands or the result: the operands the closure logs and the result
  for two elements in increasing order: `prop_Comparison_areInIncreasingOrder` and a holdout probe.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max(by:) returned is: the closure
  given, or one with the operands exchanged or the result inverted, shown by the operands it logs
  and the result for two elements in increasing order:
  `prop_Comparison_areInIncreasingOrder_max_by`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher min() returned is: a comparison by
  <, by >, or another, and with the operands in which order, shown by the operands it logs and the
  result for two elements in increasing order: `prop_Comparison_areInIncreasingOrder_min`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max() returned is: a comparison by
  <, by >, or another, and with the operands in which order, shown by the operands it logs and the
  result for two elements in increasing order: `prop_Comparison_areInIncreasingOrder_max`.

`Publishers.TryComparison.areInIncreasingOrder`
- Whether Publishers.TryComparison.areInIncreasingOrder of a publisher tryMin(by:) returned is the
  closure given or one that changes the operands or the result: the operands the closure logs and
  the result for two elements in increasing order: `prop_TryComparison_areInIncreasingOrder` and a
  holdout probe.
- What Publishers.TryComparison.areInIncreasingOrder of a publisher tryMax(by:) returned is: the
  closure given, or one with the operands exchanged or the result inverted, shown by the operands it
  logs and the result for two elements in increasing order:
  `prop_TryComparison_areInIncreasingOrder_try_max`.

`Publishers.Collect.==(_:_:)`
- Whether a publisher collect() returns equals one made with the initializer from an equal upstream:
  `collect_equal_operator_and_init`.

`Publishers.CollectByCount.==(_:_:)`
- Whether a publisher collect(_:) returns equals one made with the initializer from an equal
  upstream and the same number: `collect_by_count_equal_operator_and_init`.

`Publishers.IgnoreOutput.==(_:_:)`
- Whether a publisher ignoreOutput() returns equals one made with the initializer from an equal
  upstream: `ignore_output_equal_operator_and_init`.

`Publishers.Count.==(_:_:)`
- Whether a publisher count() returns equals one made with the initializer from an equal upstream:
  `count_equal_operator_and_init`.

`Publishers.Contains.==(_:_:)`
- Whether a publisher contains(_:) returns equals one made with the initializer from an equal
  upstream and an equal element: `contains_equal_operator_and_init`.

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

State of the builds: `harness/build-request` built the package with the declarations of this area,
and `make conform FILTER=Combine/Reducing` built the 702 public probes on Linux and reported each as
`NO_GOLDEN`. The holdout probes were not built by this unit's author, whose role does not run the
comparator's holdout mode; they come from the same templates as their siblings and differ from them
in literals only.

## Not probed

Open questions without a probe, with the inputs that would settle each (RULEBOOK R62). Where the
implementation needs one of these, it takes the behavior the pages permit that assumes the least.

- A request of `.none`. The pages speak of requests greater than zero only, and whether the
  simulator accepts a request of nothing or stops the process is not known. Inputs that would settle
  it: the subscriber of the battery with no initial request, then `request(.none)`, over the logging
  publisher.
- An element the upstream sends before it handed over a subscription. For the `try` operators of
  `Combine/Filtering` the oracle run showed that the simulator stops the process with a fatal error,
  so the question is kept out of this area's first run. Inputs that would settle it: the logging
  publisher with `handsOver: false` and one element sent before the subscription. The
  `_late_subscription` probes hand the subscription over late and send nothing before it.
- Elements the upstream sends although nothing was requested from it, and with them what becomes of
  a result that is complete while the subscriber has requested nothing after elements were received
  (the `_end_without_demand` probes cover the upstream that finishes without an element).
  `replaceError(with:)` ended the simulator's process in this situation. Inputs that would settle
  it: the logging publisher, a subscriber that requests nothing, two elements, a normal end, then a
  request of one.
- More elements than `collect(_:)` asked the upstream for, and a partial array left when the demand
  for arrays is used up. Inputs that would settle it: `collect(2)`, a subscriber that requests one
  array, three elements, a normal end, then a second request.
- `collect(_:)` with zero or a negative number, and a product of the number and the demand that
  overflows. The simulator may stop the process. Inputs that would settle it: `collect(0)` and
  `collect(-1)` with one element; `collect(Int.max)` with a request of two.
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
  while the publisher and the subscription are still referred to.
- The values of the children of the mirrors, as opposed to their labels and the display style, which
  the `_mirror` probes record. Inputs that would settle it: the same probes recording
  `String(describing:)` of each child.
- The exact text an error thrown by a closure has inside the failure when it is not the probe's own
  enumeration.
- A completion the upstream sends before it handed over a subscription. Inputs that would settle it:
  the logging publisher with `handsOver: false`, `send(completion: .finished)`, then the
  subscription handed over.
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
initializer, `receive(subscriber:)`, `==`, and operator has the body
`nashiUnimplemented("<Type.member>")`; nothing is implemented.
