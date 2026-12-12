<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Reducing

Spec memo for the operators of `Publisher` that reduce a stream to one value or to fewer values
(`collect()`, `collect(_:)`, `ignoreOutput()`, `reduce(_:_:)`, `tryReduce(_:_:)`, `count()`,
`min()`, `min(by:)`, `max()`, `max(by:)`, `tryMin(by:)`, `tryMax(by:)`, `contains(_:)`,
`contains(where:)`, `tryContains(where:)`, `allSatisfy(_:)`, `tryAllSatisfy(_:)`) and the thirteen
publishers they return (`Publishers.Collect`, `CollectByCount`, `IgnoreOutput`, `Reduce`,
`TryReduce`, `Count`, `Comparison`, `TryComparison`, `Contains`, `ContainsWhere`,
`TryContainsWhere`, `AllSatisfy`, `TryAllSatisfy`) (PROMPT.md §7.6 step 2). Every statement is an
own-words summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not
say; each such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Reducing/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The oracle has run: every public probe of the area has a golden, except the one under "Ended the
process". The answer to each Unspecified item is stated under "Answers from the oracle run", with
the public probe whose golden shows it; the implementation under `Sources/Combine/` follows those
answers. Besides that section, two statements below are oracle observations: that the simulator
serves two sinks of one `PassthroughSubject` in an order that varies between runs (the oracle's
three runs of earlier two-sink probes of the area disagreed), and the section "Ended the
process". Everything else is from the cited pages.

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
| [TryReduce] | https://developer.apple.com/documentation/combine/publishers/tryreduce and the member pages of the same names |
| [Count] | https://developer.apple.com/documentation/combine/publishers/count and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)`, `equatable-implementations` |
| [Comparison] | https://developer.apple.com/documentation/combine/publishers/comparison and its member pages `init(upstream:areinincreasingorder:)`, `output`, `failure`, `upstream`, `areinincreasingorder` |
| [TryComparison] | https://developer.apple.com/documentation/combine/publishers/trycomparison and the member pages of the same names |
| [Contains] | https://developer.apple.com/documentation/combine/publishers/contains and its member pages `init(upstream:output:)`, `output-swift.typealias`, `failure`, `upstream`, `output-swift.property`, `==(_:_:)`, `equatable-implementations` |
| [ContainsWhere] | https://developer.apple.com/documentation/combine/publishers/containswhere and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [TryContainsWhere] | https://developer.apple.com/documentation/combine/publishers/trycontainswhere and the member pages of the same names |
| [AllSatisfy] | https://developer.apple.com/documentation/combine/publishers/allsatisfy and the member pages of the same names |
| [TryAllSatisfy] | https://developer.apple.com/documentation/combine/publishers/tryallsatisfy and the member pages of the same names |
| [collectByTime] | https://developer.apple.com/documentation/combine/publisher/collect(_:options:) (read to draw the border of the area only) |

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
  aliases with a page (`Output` and `Failure` of eleven types, `Failure` of `Reduce` and
  `TryReduce`), 13 initializers, 25 properties, the operator `==` of the five `Equatable` types, and
  the 13 `receive(subscriber:)` that `Publisher` requires, which have no page under the type
  (recorded with `requirementOf` and the protocol's page).
- Everything is available from iOS 13. Nothing is deprecated.
- `Publisher.min()` and `Publisher.max()` exist only where the output is `Comparable`, and
  `Publisher.contains(_:)` only where it is `Equatable`; the entries carry that in `where`.
  `Publishers.Contains` itself requires an `Equatable` output of its upstream.
- None of the thirteen types declares an overload of an operator for itself: their pages list an
  initializer, the two aliases, the properties, and for five of them `==`.
- Out: `collect(_:options:)` and `Publishers.CollectByTime` with `TimeGroupingStrategy`
  [collectByTime], which need a scheduler (`Combine/Timing`). Out as well: the overloads of these
  operators that `Publishers.Sequence`, `Optional.Publisher`, and `Result.Publisher` declare
  (`Combine/Sequence`), and those of `Just`; `Publishers.Output`, the page the lists of [Reduce] and
  [TryReduce] link under "Output" although it is another publisher (`Combine/SequenceOperators`);
  and `catch`, which the example of [tryReduce] uses (`Combine/ErrorHandling`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `Publishers.Reduce` and `Publishers.TryReduce` have no page for `Output` (404): it is their second
  generic parameter. `api-docs` has no alias entry for it, and `compile_conformances_Reduce` and
  `compile_conformances_TryReduce` check the type on the Mac.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for that
  type's output and failure; the `where` clause in `api-docs` is written from those, since no page
  states it.
- [TryReduce], [TryComparison], [TryContainsWhere], and [TryAllSatisfy] give the alias as
  `typealias Failure = Error`; `api-docs` keeps that text and the declaration writes the same type
  as `any Error`.
- The five `Equatable` types are declared `Equatable` where the upstream is: the page of each `==`
  states that condition, and the type pages list the conformance without it. The page of `==` of
  `Contains` adds that the output of the upstream is `Equatable`, which the structure requires of
  every instance already, so the declaration and the `where` of the entry name the upstream only.
- [Comparison] and [TryComparison] describe the type as one that publishes again each element that
  is in increasing order after the one published before, which is another behavior than the four
  operators that return the type document (one element, when the upstream finishes). The pages of
  the operators are followed; what a publisher made with the initializer does is Unspecified below
  (`Comparison_init_values`, `TryComparison_init_values`).
- `min(by:)` and `max(by:)` return the same type from a closure of the same meaning, and no page
  says how the publisher knows which of the two elements to keep, so what the property
  `areInIncreasingOrder` of each holds is Unspecified below. The examples of [maxBy] and [tryMax]
  pass a closure that returns true for a pair in decreasing order and show the greatest value as
  the result; `max_by_inverted_closure` and `try_max_inverted_closure` record what that closure
  gives.
- The discussion of [min] names `min(by:)` where it describes `min()`; the declaration and the
  example leave one reading.
- On the page of `==` of [Count] the parameter descriptions stand in the summary and the
  discussion; the declaration is as for the other four.
- [containsWhere] says when the publisher sends true and does not say that it sends false when the
  upstream ends without a match, which [contains] and [tryContains] say for themselves. The false
  case of `contains(where:)` is therefore Unspecified below (`contains_where_no_match`).

## Documented behavior

`collect()` [collect], `Publishers.Collect` [Collect]
- Gathers every element of the upstream and, when the upstream finishes, sends them as one array. In
  the example a sequence publisher of the integers 0 to 10 delivers one array of the eleven.
- When the upstream fails, the failure is passed on in place of the array.
- Asks the upstream for an unlimited number of elements and keeps all of them in memory.
- Sends the array only after a request for more than zero; until then it waits.
- The output is an array of the upstream's output; the failure is the upstream's.
  `init(upstream:)` takes the upstream and `upstream` holds it. `==` is true when the two upstream
  publishers are equal; it exists where the upstream is `Equatable`.

`collect(_:)` [collectN], `Publishers.CollectByCount` [CollectByCount]
- Sends arrays of at most the count given. When the upstream finishes before an array is full, the
  elements received so far are sent as a shorter array. In the example the integers 0 to 10 with a
  count of five deliver two arrays of five and one of one.
- When the upstream fails, the failure is passed on in place of the output.
- For a request of n arrays it asks the upstream for the count times n elements.
- Output and failure as for `Collect`. `init(upstream:count:)` takes the upstream and the count,
  described as the greatest number of elements to hold before publishing; `upstream` and `count`
  hold them. `==` is true when the upstream publishers and the counts are equal.

`ignoreOutput()` [ignoreOutput], `Publishers.IgnoreOutput` [IgnoreOutput]
- Drops every element of the upstream and passes on its completion, a normal end or a failure. In
  the example a sequence publisher behind a `tryFilter` whose closure throws for the sixth element
  delivers to a sink no value and that failure.
- The output type is `Never`; the failure is the upstream's. `init(upstream:)`, `upstream`, and `==`
  as for `Collect`.

`reduce(_:_:)` [reduce], `Publishers.Reduce` [Reduce]
- Calls the closure for each element with the value accumulated so far and the element, the first
  time with the initial value, and sends the last result when the upstream finishes. In the example
  the integers 0 to 10 summed from zero deliver 55.
- When the upstream fails, the failure is passed on and no value is sent.
- The closure is escaping. The output is the type of the initial value; the failure is the
  upstream's. `init(upstream:initial:nextPartialResult:)` takes the three, and `upstream`,
  `initial`, and `nextPartialResult` hold them.

`tryReduce(_:_:)` [tryReduce], `Publishers.TryReduce` [TryReduce]
- As `reduce`, with a closure that can throw; when it throws, the publisher fails with that error.
  In the example a division function that throws for a zero divisor is folded over 5, 4, 3, 2, 1, 0
  and a `catch` after the operator turns the failure into one substitute value.
- The failure type is `Error`. Initializer and properties as for `Reduce`.

`count()` [count], `Publishers.Count` [Count]
- Consumes the elements until the upstream finishes and then sends their number as one value. In the
  example the integers 0 to 10 deliver 11.
- The output is `Int`; the failure is the upstream's. `init(upstream:)`, `upstream`, and `==` as for
  `Collect`.

`min()` [min], `min(by:)` [minBy], `max()` [max], `max(by:)` [maxBy], `Publishers.Comparison`
[Comparison]
- Each sends one element after the upstream finished: the least or the greatest of those received.
  `min()` and `max()` exist where the output is `Comparable`; `min(by:)` and `max(by:)` take an
  escaping closure of two elements that returns true when they are in increasing order, for outputs
  that are not `Comparable` or are to be ordered otherwise.
- Examples: -1, 0, 10, 5 gives -1 for `min()`; 0, 10, 5 gives 10 for `max()`; five playing-card
  ranks compared by their raw value give the ace for `min(by:)`; five ranks give the queen, the
  highest of them, for `max(by:)` (with the closure discussed under the decisions).
- After a request for more than zero each asks the upstream for an unlimited number.
- Output and failure are the upstream's. `init(upstream:areInIncreasingOrder:)` takes the upstream
  and the closure, and `upstream` and `areInIncreasingOrder` hold them.

`tryMin(by:)` [tryMin], `tryMax(by:)` [tryMax], `Publishers.TryComparison` [TryComparison]
- As `min(by:)` and `max(by:)`, with a closure that can throw; when it throws, the publisher ends
  with a failure. In both examples the closure throws when its first operand is odd, over 0, 10, 6,
  13, 22, 22, and the sink receives the failure and no value.
- After a request for more than zero each asks the upstream for an unlimited number.
- The failure type is `Error`. Initializer and properties as for `Comparison`.

`contains(_:)` [contains], `Publishers.Contains` [Contains]
- Consumes elements until one equals the element given; at the first such element it sends true and
  finishes normally. When the upstream finishes normally without one, it sends false and finishes.
  In the example -1, 5, 10, 5 searched for 5 delivers true.
- Exists where the output is `Equatable`. The output is `Bool`; the failure is the upstream's.
  `init(upstream:output:)` takes the upstream and the element, and `upstream` and `output` hold
  them. `==` is true when the upstream publishers and the elements are equal.

`contains(where:)` [containsWhere], `Publishers.ContainsWhere` [ContainsWhere]
- Consumes elements until the closure returns true for one, and then sends true and finishes
  normally. In the example -1, 0, 10, 5 tested for being greater than 4 delivers true.
- The closure is escaping. The output is `Bool`; the failure is the upstream's.
  `init(upstream:predicate:)` takes the upstream and the closure, and `upstream` and `predicate`
  hold them.

`tryContains(where:)` [tryContains], `Publishers.TryContainsWhere` [TryContainsWhere]
- As `contains(where:)`, with a closure that can throw: true and a normal end at the first match,
  false and a normal end when the upstream finishes without one, and a failure with the error
  thrown when the closure throws. In the example the closure throws for an odd number and the first
  element is 3, so the sink receives the failure.
- The failure type is `Error`. Initializer and properties as for `ContainsWhere`.

`allSatisfy(_:)` [allSatisfy], `Publishers.AllSatisfy` [AllSatisfy]
- Runs the closure for each element. When it returns false, the publisher sends false and finishes,
  and the upstream is cancelled (the parameter's description); when the upstream finishes normally,
  it sends true and finishes. It sends at most one value. In the example four integers inside a
  range deliver true.
- On any request for more than zero it asks the upstream for an unlimited number.
- The output is `Bool`; the failure is the upstream's. Initializer and properties as for
  `ContainsWhere`; the page of `predicate` repeats that false cancels the upstream.

`tryAllSatisfy(_:)` [tryAllSatisfy], `Publishers.TryAllSatisfy` [TryAllSatisfy]
- As `allSatisfy`, with a closure that can throw; when it throws, the publisher cancels the upstream
  and fails with the error thrown. In the example the closure throws for zero, the last of four
  elements, and the sink receives the failure.
- The failure type is `Error`. Initializer and properties as for `AllSatisfy`.

Probes of documented statements (their headers start with "Documented"): `collect_values`,
`collect_upstream_failure`, `collect_demand_in_steps`, `collect_end_without_demand`,
`collect_by_count_values`, `collect_by_count_upstream_failure`, `collect_by_count_demand_in_steps`,
`collect_by_count_count_one`, `ignore_output_values`, `ignore_output_empty`,
`ignore_output_upstream_failure`, `reduce_values`, `reduce_upstream_failure`, `try_reduce_values`,
`try_reduce_no_throw`, `count_values`, `min_values`, `min_demand_in_steps`, `max_values`,
`max_demand_in_steps`, `min_by_values`, `min_by_demand_in_steps`, `max_by_values`,
`max_by_demand_in_steps`, `try_min_values`, `try_min_no_throw`, `try_min_demand_in_steps`,
`try_max_values`, `try_max_no_throw`, `try_max_demand_in_steps`, `contains_values`,
`contains_no_match`, `contains_where_values`, `try_contains_where_values`,
`try_contains_where_match`, `try_contains_where_no_match`, `all_satisfy_values`,
`all_satisfy_no_match`, `all_satisfy_demand_in_steps`, `try_all_satisfy_values`,
`try_all_satisfy_match`, `try_all_satisfy_no_match`, `try_all_satisfy_demand_in_steps`,
`prop_Collect_upstream`, `prop_Collect_upstream_boundary`,
`prop_Collect_upstream_subscribed_directly`, `prop_CollectByCount_upstream`,
`prop_CollectByCount_upstream_boundary`, `prop_CollectByCount_upstream_subscribed_directly`,
`prop_IgnoreOutput_upstream`, `prop_IgnoreOutput_upstream_boundary`,
`prop_IgnoreOutput_upstream_subscribed_directly`, `prop_Reduce_upstream`,
`prop_Reduce_upstream_boundary`, `prop_Reduce_upstream_subscribed_directly`,
`prop_TryReduce_upstream`, `prop_TryReduce_upstream_boundary`,
`prop_TryReduce_upstream_subscribed_directly`, `prop_Count_upstream`,
`prop_Count_upstream_boundary`, `prop_Count_upstream_subscribed_directly`,
`prop_Comparison_upstream`, `prop_Comparison_upstream_boundary`,
`prop_Comparison_upstream_subscribed_directly`, `prop_TryComparison_upstream`,
`prop_TryComparison_upstream_boundary`, `prop_TryComparison_upstream_subscribed_directly`,
`prop_Contains_upstream`, `prop_Contains_upstream_boundary`,
`prop_Contains_upstream_subscribed_directly`, `prop_ContainsWhere_upstream`,
`prop_ContainsWhere_upstream_boundary`, `prop_ContainsWhere_upstream_subscribed_directly`,
`prop_TryContainsWhere_upstream`, `prop_TryContainsWhere_upstream_boundary`,
`prop_TryContainsWhere_upstream_subscribed_directly`, `prop_AllSatisfy_upstream`,
`prop_AllSatisfy_upstream_boundary`, `prop_AllSatisfy_upstream_subscribed_directly`,
`prop_TryAllSatisfy_upstream`, `prop_TryAllSatisfy_upstream_boundary`,
`prop_TryAllSatisfy_upstream_subscribed_directly`, `prop_CollectByCount_count`,
`prop_CollectByCount_count_from_init`, `prop_Reduce_initial`, `prop_Reduce_initial_from_init`,
`prop_TryReduce_initial`, `prop_TryReduce_initial_from_init`, `prop_Contains_output`,
`prop_Contains_output_from_init`, `collect_equal_same`, `collect_equal_different_upstream`,
`collect_equal_from_operator`, `collect_by_count_equal_same`,
`collect_by_count_equal_different_upstream`, `collect_by_count_equal_different_count`,
`collect_by_count_equal_from_operator`, `ignore_output_equal_same`,
`ignore_output_equal_different_upstream`, `ignore_output_equal_from_operator`, `count_equal_same`,
`count_equal_different_upstream`, `count_equal_from_operator`, `contains_equal_same`,
`contains_equal_different_upstream`, `contains_equal_different_output`,
`contains_equal_from_operator`. Those whose header goes on with "and, unspecified" also record what
the pages leave open and are listed again below.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs when it is
subscribed to, what its subscription is asked for, and what demand each element it sends hands back,
and from a subscriber written in the probe, which logs every call. The inputs are chosen so that the
open answers differ in the log: a request that is made at subscription, at the first request of the
subscriber, or passed through shows as a line of the upstream's subscription and its place before or
after the subscriber's own lines, which the probes that subscribe without a request record
separately; a value that is delivered at once, held until a request, or dropped shows in the record
taken before the request and in the one taken after; the operands of a closure or of a comparison
show in the line it logs; a cancellation shows as a line of the upstream's subscription. The
closure of `reduce` is not commutative (twice the accumulated value plus the element), so the order
of the calls shows in the value. `min()` and `max()` are driven with an element type of the probe
whose `<` and `==` log their operands and whose values carry a label, so that two elements that
compare as equal can be told apart; `contains(_:)` with one whose `==` logs its operands. Each item
names the public probe whose golden settles it; "and a holdout probe" marks the items whose probe
has a sibling in the holdout.

The `<operator>_subject_two_sinks` probes attach two sinks to one publisher over a
`PassthroughSubject`. Which of the two sinks the subject serves first varies between runs of the
simulator, so these probes record nothing that depends on it (R65 of
`.claude/agents/nashi-probe-author.md`): each sink appends to a log of its own, recorded under its
own key (`first`, `second`); the lines the closure of the operator, or the `<` and `==` of the
elements, log while only the first sink is subscribed are recorded in order under a third key; and
the lines logged once both are subscribed are recorded sorted under a fourth, so that the record
holds which calls were made for the two sinks together and not which sink they were made for first.
The order of the calls for one subscriber is what the probes over the logging publisher record.

Three groups of probes re-enter an operator or hand it an input the pages do not mention, and the
pages do not say that the process survives them: `<operator>_closure_sends_element` and
`<operator>_closure_finishes_upstream` (the closure calls the logging publisher, which calls the
operator again on the same thread before the closure has returned), and the probes of `collect(_:)`
with a count below one. If the oracle host's process ends in one of them, R64 of
`.claude/agents/nashi-probe-author.md` applies. The probes of the last group bound each other:
`collect_by_count_count_zero` (count zero, a request of three, no element),
`collect_by_count_count_zero_elements` (count zero, an unlimited request, two elements),
`collect_by_count_count_negative` (negative count, an unlimited request, no element),
`collect_by_count_count_negative_elements` (the same with two elements),
`collect_by_count_count_negative_no_request` (negative count, no request, no element),
`collect_by_count_count_negative_request_after_end` and
`collect_by_count_count_negative_request_after_cancel` (negative count, an unlimited request, then
the end or `cancel()`, then a request of three). A sixth probe, a negative count with a request of
three as the first request, ended the process; see "Ended the process".

The pages say which value comes out and when, that the `try` forms fail with the error thrown, and
for some operators what the upstream is asked for. When the upstream is asked, what it is handed
back, what happens without demand, cancellation, what is subscribed to the upstream, the
subscriptions, what happens after a completion, and what keeps a subscriber alive are open, and so
is nearly everything about the properties and the initializers. `min()`, `max()`, `max(by:)`, and
`tryMax(by:)` have a shorter battery than `min(by:)` and `tryMin(by:)`, whose types they return; what
that leaves out is under "Not probed".

`Publisher.collect()`
- What the upstream is handed back for each element, and in which order the value and the end reach
  the subscriber: `collect_values` and a holdout probe.
- What a subscriber of collect() receives when the upstream finishes without an element: an empty
  array and the end, or the end alone: `collect_empty`.
- What the upstream is handed back for an element it sends after the failure, and whether anything
  more reaches the subscriber: `collect_upstream_failure` and a holdout probe.
- Whether collect() asks before its subscriber requests or at the first request, and what it passes
  upstream for the second and the third request: `collect_demand_in_steps` and a holdout probe.
- Whether the elements that arrive before any request are collected, and whether the end is held
  back with the array or passed on at once: `collect_end_without_demand` and a holdout probe.
- Whether collect() passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `collect_failure_without_demand` and a holdout probe.
- What collect() does with the demand its subscriber returns from receive(_:) for the value: whether
  it requests it from the upstream or drops it: `collect_returned_demand` and a holdout probe.
- Whether collect() passes a request and a cancel() upstream after it delivered the end:
  `collect_request_after_result`.
- Whether collect() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `collect_cancel` and a
  holdout probe.
- What collect() passes upstream for a second cancel() and for a request after cancel():
  `collect_cancel_twice`.
- What collect() does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `collect_after_completion`.
- Whether the subscription a subscriber of collect() receives is the one the upstream handed over,
  and its text: `collect_subscription_identity`.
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
- Whether a subscriber of collect() receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `collect_late_subscription`.
- What collect() does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `collect_value_before_subscription`.
- What collect() does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `collect_second_subscription`.
- Whether collect() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `collect_releases_on_finish`.
- Whether collect() lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_releases_on_cancel`.
- What a subscriber of collect() over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one: `collect_sequence_demand`.
- What the publisher collect() returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `collect_stored`.
- What two sinks on one publisher made by collect() over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `collect_subject_two_sinks` and a holdout probe.
- What collect() does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether collect() then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `collect_completion_before_subscription`.
- What collect() does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether collect()
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `collect_failure_before_subscription` and a holdout
  probe.

`Publisher.collect(_:)`
- What the upstream is handed back for each element, and in which order the last array and the end
  reach the subscriber: `collect_by_count_values` and a holdout probe.
- What a subscriber of collect(_:) receives when the upstream finishes without an element: an empty
  array and the end, or the end alone: `collect_by_count_empty`.
- What the upstream is handed back for an element it sends after the failure, and whether anything
  more reaches the subscriber: `collect_by_count_upstream_failure` and a holdout probe.
- Whether collect(_:) asks the upstream for anything before its subscriber requests, and what it
  asks for when its subscriber requests an unlimited number: `collect_by_count_demand_in_steps` and
  a holdout probe.
- What collect(_:) does with elements that arrive although its subscriber requested nothing: whether
  it delivers arrays of them at once, holds them until a request, or drops them, and whether the end
  is held back or passed on at once: `collect_by_count_end_without_demand` and a holdout probe.
- Whether collect(_:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `collect_by_count_failure_without_demand` and a holdout
  probe.
- What collect(_:) does with the demand its subscriber returns from receive(_:) for an array:
  whether it hands the count times that number back to the upstream, requests it from the
  subscription, hands the number back unchanged, or drops it: `collect_by_count_returned_demand` and
  a holdout probe.
- Whether collect(_:) passes a request and a cancel() upstream after it delivered the end:
  `collect_by_count_request_after_result`.
- Whether collect(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber:
  `collect_by_count_cancel` and a holdout probe.
- What a subscriber of collect(_:) receives at the end of an upstream whose elements filled the last
  array exactly: the end alone, or an empty array before it: `collect_by_count_exact_multiple`.
- What collect(_:) does with the elements left over when the upstream finishes after the demand of
  its subscriber was used up: whether it delivers them at once, holds them and the end until a
  request, or drops them: `collect_by_count_partial_without_demand` and a holdout probe.
- Whether collect(_:) delivers a second array when the upstream sends more elements than it was
  asked for and the subscriber requested one array: `collect_by_count_more_than_demand`.
- What the upstream is asked for and handed back, and whether an array comes before the end:
  `collect_by_count_count_one`.
- What collect(_:) with a count of zero asks the upstream for when its subscriber requests three
  arrays, and what the subscriber receives when the upstream then finishes without an element:
  `collect_by_count_count_zero`.
- What collect(_:) passes upstream for a second cancel() and for a request after cancel():
  `collect_by_count_cancel_twice`.
- What collect(_:) does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `collect_by_count_after_completion`.
- Whether the subscription a subscriber of collect(_:) receives is the one the upstream handed over,
  and its text: `collect_by_count_subscription_identity`.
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
- Whether a subscriber of collect(_:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `collect_by_count_late_subscription`.
- What collect(_:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `collect_by_count_value_before_subscription`.
- What collect(_:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `collect_by_count_second_subscription`.
- Whether collect(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `collect_by_count_releases_on_finish`.
- Whether collect(_:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `collect_by_count_releases_on_cancel`.
- What a subscriber of collect(_:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one: `collect_by_count_sequence_demand`.
- What the publisher collect(_:) returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `collect_by_count_stored`.
- What two sinks on one publisher made by collect(_:) over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `collect_by_count_subject_two_sinks` and a holdout probe.
- What collect(_:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether collect(_:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `collect_by_count_completion_before_subscription` and a holdout probe.
- What collect(_:) does with a limited request its subscriber makes (two, where the probe above
  requests an unlimited number) when the upstream sent a normal end before it handed over a
  subscription: whether the request reaches the subscription handed over afterwards as it was made,
  as another number, as an unlimited one, or not at all, and whether a value and the end reach the
  subscriber within it: `collect_by_count_completion_before_subscription_limited`.
- What collect(_:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether collect(_:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `collect_by_count_failure_before_subscription`.
- What collect(_:) with a count of zero does with two elements when its subscriber requested an
  unlimited number: whether it publishes an empty array before or after each, one array of both when
  the upstream finishes, or nothing, and what the upstream is handed back for each element:
  `collect_by_count_count_zero_elements`.
- What collect(_:) with a negative count asks the upstream for when its subscriber requests an
  unlimited number, and what the subscriber receives when the upstream then finishes without an
  element: `collect_by_count_count_negative`.
- What collect(_:) with a negative count does with two elements when its subscriber requested an
  unlimited number: whether it publishes an array for each, one array of both when the upstream
  finishes, or nothing, and what the upstream is handed back for each element:
  `collect_by_count_count_negative_elements`.
- What collect(_:) with a negative count asks the upstream for when its subscriber requests
  nothing, and what the subscriber receives when the upstream then finishes without an element:
  `collect_by_count_count_negative_no_request`.
- Whether collect(_:) with a negative count, whose subscriber requested an unlimited number, passes
  a request of three arrays upstream after it delivered the end, ignores it, or ends the process as
  it does for that request before the end: `collect_by_count_count_negative_request_after_end`.
- Whether collect(_:) with a negative count, whose subscriber requested an unlimited number, passes
  a request of three arrays upstream after cancel(), ignores it, or ends the process as it does for
  that request before cancel(): `collect_by_count_count_negative_request_after_cancel`.

`Publisher.ignoreOutput()`
- What the upstream is handed back for each element it sends to ignoreOutput():
  `ignore_output_values` and a holdout probe.
- What the upstream is handed back for an element it sends after the failure, and whether anything
  more reaches the subscriber: `ignore_output_upstream_failure` and a holdout probe.
- What ignoreOutput() asks the upstream for: an unlimited number when it is subscribed, an unlimited
  number at the first request of its subscriber, or what its subscriber requests each time:
  `ignore_output_demand_in_steps` and a holdout probe.
- Whether ignoreOutput() passes the end of the upstream on although its subscriber requested
  nothing, and what a request made afterwards does: `ignore_output_end_without_demand` and a holdout
  probe.
- Whether ignoreOutput() passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `ignore_output_failure_without_demand` and a
  holdout probe.
- Whether ignoreOutput() passes a request and a cancel() upstream after it delivered the end:
  `ignore_output_request_after_result`.
- Whether ignoreOutput() passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber:
  `ignore_output_cancel` and a holdout probe.
- What ignoreOutput() passes upstream for a second cancel() and for a request after cancel():
  `ignore_output_cancel_twice`.
- What ignoreOutput() does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `ignore_output_after_completion`.
- Whether the subscription a subscriber of ignoreOutput() receives is the one the upstream handed
  over, and its text: `ignore_output_subscription_identity`.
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
- Whether a subscriber of ignoreOutput() receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `ignore_output_late_subscription`.
- What ignoreOutput() does with an element the upstream sends before it handed over a subscription:
  what the upstream is handed back for it, and whether the later end still reaches the subscriber:
  `ignore_output_value_before_subscription`.
- What ignoreOutput() does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `ignore_output_second_subscription`.
- Whether ignoreOutput() lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `ignore_output_releases_on_finish`.
- Whether ignoreOutput() lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `ignore_output_releases_on_cancel`.
- What a subscriber of ignoreOutput() over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one: `ignore_output_sequence_demand`.
- What the publisher ignoreOutput() returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `ignore_output_stored`.
- What two sinks on one publisher made by ignoreOutput() over a PassthroughSubject receive when the
  second subscribes after the first element: whether both receive the end and neither a value:
  `ignore_output_subject_two_sinks` and a holdout probe.
- What ignoreOutput() does with a normal end the upstream sends before it handed over a
  subscription: whether the end, or a value and the end, reach the subscriber then, are held, or are
  dropped, and whether ignoreOutput() then requests from the subscription handed over afterwards,
  cancels it, or ignores it, and still takes an element and an end from the upstream:
  `ignore_output_completion_before_subscription`.
- What ignoreOutput() does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether
  ignoreOutput() then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `ignore_output_failure_before_subscription`.

`Publisher.reduce(_:_:)`
- What the upstream is handed back for each element, and in which order the value and the end reach
  the subscriber: `reduce_values` and a holdout probe.
- What a subscriber of reduce receives when the upstream finishes without an element: the initial
  value and the end, or the end alone, and whether the closure runs: `reduce_empty`.
- Whether reduce still runs the closure for an element the upstream sends after the failure, what
  the upstream is handed back for it, and whether anything more reaches the subscriber:
  `reduce_upstream_failure` and a holdout probe.
- What reduce asks the upstream for: an unlimited number when it is subscribed, an unlimited number
  at the first request of its subscriber, or what its subscriber requests each time:
  `reduce_demand_in_steps` and a holdout probe.
- What reduce does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `reduce_end_without_demand` and a holdout probe.
- Whether reduce passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `reduce_failure_without_demand` and a holdout probe.
- What reduce does with the demand its subscriber returns from receive(_:) for the value: whether it
  requests it from the upstream or drops it: `reduce_returned_demand` and a holdout probe.
- Whether reduce passes a request and a cancel() upstream after it delivered the end:
  `reduce_request_after_result`.
- Whether reduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `reduce_cancel` and a
  holdout probe.
- What reduce passes upstream for a second cancel() and for a request after cancel():
  `reduce_cancel_twice`.
- What reduce does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `reduce_after_completion`.
- Whether the subscription a subscriber of reduce receives is the one the upstream handed over, and
  its text: `reduce_subscription_identity`.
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
- Whether a subscriber of reduce receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `reduce_late_subscription`.
- What reduce does with an element the upstream sends before it handed over a subscription: whether
  anything runs for it and whether it counts toward what the subscriber receives at the end:
  `reduce_value_before_subscription`.
- What reduce does with a second subscription the upstream hands over: whether it requests from it,
  cancels it, or ignores it: `reduce_second_subscription`.
- Whether reduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `reduce_releases_on_finish`.
- Whether reduce lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `reduce_releases_on_cancel`.
- What a subscriber of reduce over a sequence publisher receives before it requests, after a demand
  of one, and after an unlimited one, and for how many elements the closure has run each time:
  `reduce_sequence_demand`.
- What the publisher reduce returns holds, and that nothing runs and the upstream is not subscribed
  to before a subscriber arrives: `reduce_stored`.
- What two sinks on one publisher made by reduce over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `reduce_subject_two_sinks` and a holdout probe.
- What reduce does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether reduce then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `reduce_completion_before_subscription` and a holdout probe.
- What reduce does with a limited request its subscriber makes (two, where the probe above requests
  an unlimited number) when the upstream sent a normal end before it handed over a subscription:
  whether the request reaches the subscription handed over afterwards as it was made, as another
  number, as an unlimited one, or not at all, and whether a value and the end reach the subscriber
  within it: `reduce_completion_before_subscription_limited`.
- What reduce does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether reduce then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `reduce_failure_before_subscription`.
- What reduce does when its closure, while it runs for one element, makes the upstream send another:
  whether the closure runs for the inner element at once and from which accumulated value, what the
  upstream is handed back for each of the two, and whether the value the subscriber receives at the
  end counts the inner element, the outer one, or both: `reduce_closure_sends_element` and a holdout
  probe.
- What reduce does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what reduce
  does with an element and an end the upstream sends afterwards: `reduce_closure_finishes_upstream`.

`Publisher.tryReduce(_:_:)`
- Whether tryReduce cancels the upstream when its closure throws, in which order the cancellation
  and the failure come, and what tryReduce does with the elements and the completion the upstream
  sends afterwards: `try_reduce_values` and a holdout probe.
- What the upstream is handed back for each element, and in which order the value and the end reach
  the subscriber: `try_reduce_no_throw` and a holdout probe.
- What a subscriber of tryReduce receives when the upstream finishes without an element: the initial
  value and the end, or the end alone, and whether the closure runs: `try_reduce_empty`.
- What a subscriber of tryReduce receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether tryReduce still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `try_reduce_upstream_failure` and a holdout probe.
- What tryReduce asks the upstream for: an unlimited number when it is subscribed, an unlimited
  number at the first request of its subscriber, or what its subscriber requests each time:
  `try_reduce_demand_in_steps` and a holdout probe.
- What tryReduce does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `try_reduce_end_without_demand` and a holdout probe.
- Whether tryReduce passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `try_reduce_failure_without_demand` and a holdout probe.
- What tryReduce does with the demand its subscriber returns from receive(_:) for the value: whether
  it requests it from the upstream or drops it: `try_reduce_returned_demand` and a holdout probe.
- Whether tryReduce passes a request and a cancel() upstream after it delivered the end:
  `try_reduce_request_after_result`.
- Whether tryReduce passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `try_reduce_cancel` and
  a holdout probe.
- Whether tryReduce passes a request and a cancel() upstream after its closure threw:
  `try_reduce_throws_then_request` and a holdout probe.
- Whether tryReduce passes a failure of the upstream on unchanged, as an error of the same type and
  value: `try_reduce_upstream_error_identity` and a holdout probe.
- What tryReduce does when its closure throws although its subscriber requested nothing: whether the
  upstream is cancelled and the failure delivered at once, or the failure is held until a request:
  `try_reduce_throws_without_demand`.
- What tryReduce passes upstream for a second cancel() and for a request after cancel():
  `try_reduce_cancel_twice`.
- What tryReduce does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `try_reduce_after_completion`.
- Whether the subscription a subscriber of tryReduce receives is the one the upstream handed over,
  and its text: `try_reduce_subscription_identity`.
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
- Whether a subscriber of tryReduce receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `try_reduce_late_subscription`.
- What tryReduce does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `try_reduce_value_before_subscription`.
- What tryReduce does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `try_reduce_second_subscription`.
- Whether tryReduce lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `try_reduce_releases_on_finish`.
- Whether tryReduce lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_reduce_releases_on_cancel`.
- What a subscriber of tryReduce over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `try_reduce_sequence_demand`.
- What the publisher tryReduce returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `try_reduce_stored`.
- What two sinks on one publisher made by tryReduce over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `try_reduce_subject_two_sinks` and a holdout probe.
- What tryReduce does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether tryReduce then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_reduce_completion_before_subscription`.
- What tryReduce does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether tryReduce
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `try_reduce_failure_before_subscription` and a
  holdout probe.
- What tryReduce does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once and from which accumulated value,
  what the upstream is handed back for each of the two, and whether the value the subscriber
  receives at the end counts the inner element, the outer one, or both:
  `try_reduce_closure_sends_element`.
- What tryReduce does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what
  tryReduce does with an element and an end the upstream sends afterwards:
  `try_reduce_closure_finishes_upstream` and a holdout probe.

`Publisher.count()`
- What the upstream is handed back for each element, and in which order the value and the end reach
  the subscriber: `count_values` and a holdout probe.
- What a subscriber of count() receives when the upstream finishes without an element: zero and the
  end, or the end alone: `count_empty`.
- What a subscriber of count() receives when the upstream fails after one element: the failure
  alone, or a value before it, and what the upstream is handed back for an element it sends after
  the failure, and whether anything more reaches the subscriber: `count_upstream_failure` and a
  holdout probe.
- What count() asks the upstream for: an unlimited number when it is subscribed, an unlimited number
  at the first request of its subscriber, or what its subscriber requests each time:
  `count_demand_in_steps` and a holdout probe.
- What count() does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `count_end_without_demand` and a holdout probe.
- Whether count() passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `count_failure_without_demand` and a holdout probe.
- What count() does with the demand its subscriber returns from receive(_:) for the value: whether
  it requests it from the upstream or drops it: `count_returned_demand` and a holdout probe.
- Whether count() passes a request and a cancel() upstream after it delivered the end:
  `count_request_after_result`.
- Whether count() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `count_cancel` and a
  holdout probe.
- What count() passes upstream for a second cancel() and for a request after cancel():
  `count_cancel_twice`.
- What count() does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `count_after_completion`.
- Whether the subscription a subscriber of count() receives is the one the upstream handed over, and
  its text: `count_subscription_identity`.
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
- Whether a subscriber of count() receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `count_late_subscription`.
- What count() does with an element the upstream sends before it handed over a subscription: whether
  anything runs for it and whether it counts toward what the subscriber receives at the end:
  `count_value_before_subscription`.
- What count() does with a second subscription the upstream hands over: whether it requests from it,
  cancels it, or ignores it: `count_second_subscription`.
- Whether count() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `count_releases_on_finish`.
- Whether count() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `count_releases_on_cancel`.
- What a subscriber of count() over a sequence publisher receives before it requests, after a demand
  of one, and after an unlimited one: `count_sequence_demand`.
- What the publisher count() returns holds, and that nothing runs and the upstream is not subscribed
  to before a subscriber arrives: `count_stored`.
- What two sinks on one publisher made by count() over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `count_subject_two_sinks` and a holdout probe.
- What count() does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether count() then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `count_completion_before_subscription`.
- What count() does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether count() then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `count_failure_before_subscription` and a holdout probe.

`Publisher.min()`
- What the upstream is handed back for each element, which comparison of the element type runs and
  with which operands, and in which order the value and the end reach the subscriber: `min_values`
  and a holdout probe.
- What a subscriber of min() receives when the upstream finishes without an element: the end alone,
  or something before it: `min_empty`.
- What a subscriber of min() receives when the upstream fails after one element: the failure alone,
  or a value before it, and whether min() still runs a comparison for an element the upstream sends
  after the failure, what the upstream is handed back for it, and whether anything more reaches the
  subscriber: `min_upstream_failure`.
- Whether min() asks the upstream for anything before its subscriber requests, and what it passes
  upstream for the second and the third request: `min_demand_in_steps`.
- What min() does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `min_end_without_demand`.
- Whether min() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `min_cancel`.
- Which of two elements that compare as equal a subscriber of min() receives, the earlier or the
  later: `min_tie` and a holdout probe.
- What a subscriber of min() receives for a single element, and whether a comparison runs for it:
  `min_single`.
- What the publisher min() returns holds, above all whether the closure it holds answers as the
  ordering given or as its reverse and with which operands it calls what was given, and that nothing
  runs and the upstream is not subscribed to before a subscriber arrives: `min_stored`.
- What two sinks on one publisher made by min() over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `min_subject_two_sinks`.
- What min() does with a normal end the upstream sends before it handed over a subscription: whether
  the end, or a value and the end, reach the subscriber then, are held, or are dropped, and whether
  min() then requests from the subscription handed over afterwards, cancels it, or ignores it, and
  still takes an element and an end from the upstream: `min_completion_before_subscription`.
- What min() does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether min() then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `min_failure_before_subscription`.

`Publisher.max()`
- What the upstream is handed back for each element, which comparison of the element type runs and
  with which operands, and in which order the value and the end reach the subscriber: `max_values`
  and a holdout probe.
- What a subscriber of max() receives when the upstream finishes without an element: the end alone,
  or something before it: `max_empty`.
- What a subscriber of max() receives when the upstream fails after one element: the failure alone,
  or a value before it, and whether max() still runs a comparison for an element the upstream sends
  after the failure, what the upstream is handed back for it, and whether anything more reaches the
  subscriber: `max_upstream_failure`.
- Whether max() asks the upstream for anything before its subscriber requests, and what it passes
  upstream for the second and the third request: `max_demand_in_steps`.
- What max() does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `max_end_without_demand`.
- Whether max() passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `max_cancel`.
- Which of two elements that compare as equal a subscriber of max() receives, the earlier or the
  later: `max_tie` and a holdout probe.
- What a subscriber of max() receives for a single element, and whether a comparison runs for it:
  `max_single`.
- What the publisher max() returns holds, above all whether the closure it holds answers as the
  ordering given or as its reverse and with which operands it calls what was given, and that nothing
  runs and the upstream is not subscribed to before a subscriber arrives: `max_stored`.
- What two sinks on one publisher made by max() over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `max_subject_two_sinks`.
- What max() does with a normal end the upstream sends before it handed over a subscription: whether
  the end, or a value and the end, reach the subscriber then, are held, or are dropped, and whether
  max() then requests from the subscription handed over afterwards, cancels it, or ignores it, and
  still takes an element and an end from the upstream: `max_completion_before_subscription`.
- What max() does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether max() then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `max_failure_before_subscription`.

`Publisher.min(by:)`
- What the upstream is handed back for each element, with which operands and in which order the
  closure runs, and whether it runs for the first element, and in which order the value and the end
  reach the subscriber: `min_by_values` and a holdout probe.
- What a subscriber of min(by:) receives when the upstream finishes without an element: the end
  alone, or something before it, and whether the closure runs: `min_by_empty`.
- What a subscriber of min(by:) receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether min(by:) still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `min_by_upstream_failure` and a holdout probe.
- Whether min(by:) asks the upstream for anything before its subscriber requests, and what it passes
  upstream for the second and the third request: `min_by_demand_in_steps` and a holdout probe.
- What min(by:) does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `min_by_end_without_demand` and a holdout probe.
- Whether min(by:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `min_by_failure_without_demand` and a holdout probe.
- What min(by:) does with the demand its subscriber returns from receive(_:) for the value: whether
  it requests it from the upstream or drops it: `min_by_returned_demand` and a holdout probe.
- Whether min(by:) passes a request and a cancel() upstream after it delivered the end:
  `min_by_request_after_result`.
- Whether min(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `min_by_cancel` and a
  holdout probe.
- Which of two elements that compare as equal a subscriber of min(by:) receives, the earlier or the
  later: `min_by_tie` and a holdout probe.
- What a subscriber of min(by:) receives for a single element, and whether a comparison runs for it:
  `min_by_single`.
- What min(by:) passes upstream for a second cancel() and for a request after cancel():
  `min_by_cancel_twice`.
- What min(by:) does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `min_by_after_completion`.
- Whether the subscription a subscriber of min(by:) receives is the one the upstream handed over,
  and its text: `min_by_subscription_identity`.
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
- Whether a subscriber of min(by:) receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `min_by_late_subscription`.
- What min(by:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `min_by_value_before_subscription`.
- What min(by:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `min_by_second_subscription`.
- Whether min(by:) lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `min_by_releases_on_finish`.
- Whether min(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `min_by_releases_on_cancel`.
- What a subscriber of min(by:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `min_by_sequence_demand`.
- What the publisher min(by:) returns holds, above all whether the closure it holds answers as the
  ordering given or as its reverse and with which operands it calls what was given, and that nothing
  runs and the upstream is not subscribed to before a subscriber arrives: `min_by_stored`.
- What two sinks on one publisher made by min(by:) over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `min_by_subject_two_sinks` and a holdout probe.
- What min(by:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether min(by:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `min_by_completion_before_subscription`.
- What min(by:) does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether min(by:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `min_by_failure_before_subscription`.
- What min(by:) does when its closure, while it compares one element, makes the upstream send
  another: whether the closure runs for the inner element at once and with which operands, what the
  upstream is handed back for each of the two, and which of the elements the subscriber receives at
  the end: `min_by_closure_sends_element`.
- What min(by:) does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what
  min(by:) does with an element and an end the upstream sends afterwards:
  `min_by_closure_finishes_upstream` and a holdout probe.

`Publisher.max(by:)`
- What the upstream is handed back for each element, with which operands and in which order the
  closure runs, and whether it runs for the first element, and in which order the value and the end
  reach the subscriber: `max_by_values` and a holdout probe.
- What a subscriber of max(by:) receives when the upstream finishes without an element: the end
  alone, or something before it, and whether the closure runs: `max_by_empty`.
- What a subscriber of max(by:) receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether max(by:) still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `max_by_upstream_failure`.
- Whether max(by:) asks the upstream for anything before its subscriber requests, and what it passes
  upstream for the second and the third request: `max_by_demand_in_steps`.
- What max(by:) does when the upstream sends elements and finishes although its subscriber requested
  nothing: whether the elements count, and whether the value and the end are delivered at once, held
  until a request, or dropped: `max_by_end_without_demand`.
- Whether max(by:) passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `max_by_cancel`.
- Which of two elements that compare as equal a subscriber of max(by:) receives, the earlier or the
  later: `max_by_tie` and a holdout probe.
- What a subscriber of max(by:) receives for a single element, and whether a comparison runs for it:
  `max_by_single`.
- Which element a subscriber of max(by:) receives when the closure returns true for a pair in
  decreasing order, as the closure of the page's example does: the greatest by value, as the
  example's comment says, or the least: `max_by_inverted_closure`.
- What the publisher max(by:) returns holds, above all whether the closure it holds answers as the
  ordering given or as its reverse and with which operands it calls what was given, and that nothing
  runs and the upstream is not subscribed to before a subscriber arrives: `max_by_stored`.
- What two sinks on one publisher made by max(by:) over a PassthroughSubject receive when the second
  subscribes after the first element: whether each has a result of its own from the elements sent
  since it subscribed: `max_by_subject_two_sinks`.
- What max(by:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether max(by:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `max_by_completion_before_subscription`.
- What max(by:) does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether max(by:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `max_by_failure_before_subscription`.
- What max(by:) does when its closure, while it compares one element, makes the upstream send
  another: whether the closure runs for the inner element at once and with which operands, what the
  upstream is handed back for each of the two, and which of the elements the subscriber receives at
  the end: `max_by_closure_sends_element`.
- What max(by:) does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what
  max(by:) does with an element and an end the upstream sends afterwards:
  `max_by_closure_finishes_upstream`.

`Publisher.tryMin(by:)`
- Whether tryMin(by:) cancels the upstream when its closure throws, in which order the cancellation
  and the failure come, and what tryMin(by:) does with the elements and the completion the upstream
  sends afterwards: `try_min_values` and a holdout probe.
- What the upstream is handed back for each element, with which operands and in which order the
  closure runs, and whether it runs for the first element, and in which order the value and the end
  reach the subscriber: `try_min_no_throw` and a holdout probe.
- What a subscriber of tryMin(by:) receives when the upstream finishes without an element: the end
  alone, or something before it, and whether the closure runs: `try_min_empty`.
- What a subscriber of tryMin(by:) receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether tryMin(by:) still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `try_min_upstream_failure` and a holdout probe.
- Whether tryMin(by:) asks the upstream for anything before its subscriber requests, and what it
  passes upstream for the second and the third request: `try_min_demand_in_steps` and a holdout
  probe.
- What tryMin(by:) does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `try_min_end_without_demand` and a holdout probe.
- Whether tryMin(by:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `try_min_failure_without_demand` and a holdout probe.
- What tryMin(by:) does with the demand its subscriber returns from receive(_:) for the value:
  whether it requests it from the upstream or drops it: `try_min_returned_demand` and a holdout
  probe.
- Whether tryMin(by:) passes a request and a cancel() upstream after it delivered the end:
  `try_min_request_after_result`.
- Whether tryMin(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber: `try_min_cancel` and
  a holdout probe.
- Whether tryMin(by:) passes a request and a cancel() upstream after its closure threw:
  `try_min_throws_then_request` and a holdout probe.
- Whether tryMin(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_min_upstream_error_identity` and a holdout probe.
- What tryMin(by:) does when its closure throws although its subscriber requested nothing: whether
  the upstream is cancelled and the failure delivered at once, or the failure is held until a
  request: `try_min_throws_without_demand`.
- Which of two elements that compare as equal a subscriber of tryMin(by:) receives, the earlier or
  the later: `try_min_tie` and a holdout probe.
- What a subscriber of tryMin(by:) receives for a single element, and whether a comparison runs for
  it: `try_min_single`.
- What tryMin(by:) passes upstream for a second cancel() and for a request after cancel():
  `try_min_cancel_twice`.
- What tryMin(by:) does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `try_min_after_completion`.
- Whether the subscription a subscriber of tryMin(by:) receives is the one the upstream handed over,
  and its text: `try_min_subscription_identity`.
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
- Whether a subscriber of tryMin(by:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `try_min_late_subscription`.
- What tryMin(by:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `try_min_value_before_subscription`.
- What tryMin(by:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `try_min_second_subscription`.
- Whether tryMin(by:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_min_releases_on_finish`.
- Whether tryMin(by:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `try_min_releases_on_cancel`.
- What a subscriber of tryMin(by:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `try_min_sequence_demand`.
- What the publisher tryMin(by:) returns holds, above all whether the closure it holds answers as
  the ordering given or as its reverse and with which operands it calls what was given, and that
  nothing runs and the upstream is not subscribed to before a subscriber arrives: `try_min_stored`.
- What two sinks on one publisher made by tryMin(by:) over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `try_min_subject_two_sinks` and a holdout probe.
- What tryMin(by:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether tryMin(by:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_min_completion_before_subscription` and a holdout probe.
- What tryMin(by:) does with a limited request its subscriber makes (two, where the probe above
  requests an unlimited number) when the upstream sent a normal end before it handed over a
  subscription: whether the request reaches the subscription handed over afterwards as it was made,
  as another number, as an unlimited one, or not at all, and whether a value and the end reach the
  subscriber within it: `try_min_completion_before_subscription_limited`.
- What tryMin(by:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether tryMin(by:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `try_min_failure_before_subscription`.
- What tryMin(by:) does when its closure, while it compares one element, makes the upstream send
  another: whether the closure runs for the inner element at once and with which operands, what the
  upstream is handed back for each of the two, and which of the elements the subscriber receives at
  the end: `try_min_closure_sends_element` and a holdout probe.
- What tryMin(by:) does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what
  tryMin(by:) does with an element and an end the upstream sends afterwards:
  `try_min_closure_finishes_upstream`.

`Publisher.tryMax(by:)`
- Whether tryMax(by:) cancels the upstream when its closure throws, in which order the cancellation
  and the failure come, and what tryMax(by:) does with the elements and the completion the upstream
  sends afterwards: `try_max_values` and a holdout probe.
- What the upstream is handed back for each element, with which operands and in which order the
  closure runs, and whether it runs for the first element, and in which order the value and the end
  reach the subscriber: `try_max_no_throw`.
- What a subscriber of tryMax(by:) receives when the upstream finishes without an element: the end
  alone, or something before it, and whether the closure runs: `try_max_empty`.
- What a subscriber of tryMax(by:) receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether tryMax(by:) still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `try_max_upstream_failure`.
- Whether tryMax(by:) asks the upstream for anything before its subscriber requests, and what it
  passes upstream for the second and the third request: `try_max_demand_in_steps`.
- What tryMax(by:) does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `try_max_end_without_demand`.
- Whether tryMax(by:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber: `try_max_cancel`.
- Whether tryMax(by:) passes a request and a cancel() upstream after its closure threw:
  `try_max_throws_then_request`.
- Whether tryMax(by:) passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_max_upstream_error_identity`.
- Which of two elements that compare as equal a subscriber of tryMax(by:) receives, the earlier or
  the later: `try_max_tie` and a holdout probe.
- What a subscriber of tryMax(by:) receives for a single element, and whether a comparison runs for
  it: `try_max_single`.
- Which element a subscriber of tryMax(by:) receives when the closure returns true for a pair in
  decreasing order, as the closure of the page's example does: the greatest by value, as the
  example's comment says, or the least: `try_max_inverted_closure`.
- What the publisher tryMax(by:) returns holds, above all whether the closure it holds answers as
  the ordering given or as its reverse and with which operands it calls what was given, and that
  nothing runs and the upstream is not subscribed to before a subscriber arrives: `try_max_stored`.
- What two sinks on one publisher made by tryMax(by:) over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `try_max_subject_two_sinks`.
- What tryMax(by:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether tryMax(by:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_max_completion_before_subscription`.
- What tryMax(by:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether tryMax(by:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `try_max_failure_before_subscription`.
- What tryMax(by:) does when its closure, while it compares one element, makes the upstream send
  another: whether the closure runs for the inner element at once and with which operands, what the
  upstream is handed back for each of the two, and which of the elements the subscriber receives at
  the end: `try_max_closure_sends_element`.
- What tryMax(by:) does when its closure, while it runs for one element, makes the upstream finish:
  whether the subscriber receives the value as it stood before that element, the value that includes
  it, or no value, whether that happens while the closure runs or after it returned, and what
  tryMax(by:) does with an element and an end the upstream sends afterwards:
  `try_max_closure_finishes_upstream`.

`Publisher.contains(_:)`
- Whether contains(_:) cancels the upstream at that element, with which operands == runs, what the
  upstream is handed back for each element, in which order the cancellation, the value, and the end
  come, and what contains(_:) does with the elements and the completion the upstream sends
  afterwards: `contains_values` and a holdout probe.
- What the upstream is handed back for each element, with which operands == runs, and in which order
  the value and the end reach the subscriber: `contains_no_match` and a holdout probe.
- What a subscriber of contains(_:) receives when the upstream finishes without any element: the
  value the pages give for an upstream without a deciding element, or the end alone:
  `contains_empty`.
- What a subscriber of contains(_:) receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether contains(_:) still runs == for an element the upstream
  sends after the failure, what the upstream is handed back for it, and whether anything more
  reaches the subscriber: `contains_upstream_failure` and a holdout probe.
- What contains(_:) asks the upstream for: an unlimited number when it is subscribed, an unlimited
  number at the first request of its subscriber, or what its subscriber requests each time:
  `contains_demand_in_steps` and a holdout probe.
- What contains(_:) does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `contains_end_without_demand` and a holdout probe.
- Whether contains(_:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `contains_failure_without_demand` and a holdout probe.
- What contains(_:) does with the demand its subscriber returns from receive(_:) for the value:
  whether it requests it from the upstream or drops it: `contains_returned_demand` and a holdout
  probe.
- Whether contains(_:) passes a request and a cancel() upstream after it delivered the end:
  `contains_request_after_result`.
- Whether contains(_:) passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber: `contains_cancel`
  and a holdout probe.
- What contains(_:) does when the deciding element arrives although its subscriber requested
  nothing: whether the upstream is cancelled at once, and whether the value and the end are
  delivered at once or held until a request: `contains_match_without_demand` and a holdout probe.
- What contains(_:) passes upstream for a second cancel() and for a request after cancel():
  `contains_cancel_twice`.
- What contains(_:) does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `contains_after_completion`.
- Whether the subscription a subscriber of contains(_:) receives is the one the upstream handed
  over, and its text: `contains_subscription_identity`.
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
- Whether a subscriber of contains(_:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `contains_late_subscription`.
- What contains(_:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `contains_value_before_subscription`.
- What contains(_:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `contains_second_subscription`.
- Whether contains(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `contains_releases_on_finish`.
- Whether contains(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_releases_on_cancel`.
- What a subscriber of contains(_:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements == has run each time:
  `contains_sequence_demand`.
- What the publisher contains(_:) returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `contains_stored`.
- What two sinks on one publisher made by contains(_:) over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `contains_subject_two_sinks` and a holdout probe.
- What contains(_:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether contains(_:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `contains_completion_before_subscription`.
- What contains(_:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether contains(_:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `contains_failure_before_subscription`.

`Publisher.contains(where:)`
- Whether contains(where:) cancels the upstream at that element, in which order the closure and the
  delivery run, what the upstream is handed back for each element, in which order the cancellation,
  the value, and the end come, and what contains(where:) does with the elements and the completion
  the upstream sends afterwards: `contains_where_values` and a holdout probe.
- Whether a subscriber of contains(where:) receives false, as the pages of contains(_:) and
  tryContains(where:) say for those operators, or the end alone, when the upstream finishes without
  an element for which the closure returns true, and what the upstream is handed back for each
  element, in which order the closure and the delivery run, and in which order the value and the end
  reach the subscriber: `contains_where_no_match` and a holdout probe.
- What a subscriber of contains(where:) receives when the upstream finishes without any element: the
  value the pages give for an upstream without a deciding element, or the end alone, and whether the
  closure runs: `contains_where_empty`.
- What a subscriber of contains(where:) receives when the upstream fails after one element: the
  failure alone, or a value before it, and whether contains(where:) still runs the closure for an
  element the upstream sends after the failure, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `contains_where_upstream_failure` and a holdout probe.
- What contains(where:) asks the upstream for: an unlimited number when it is subscribed, an
  unlimited number at the first request of its subscriber, or what its subscriber requests each
  time: `contains_where_demand_in_steps` and a holdout probe.
- What contains(where:) does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `contains_where_end_without_demand` and a holdout probe.
- Whether contains(where:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `contains_where_failure_without_demand` and a
  holdout probe.
- What contains(where:) does with the demand its subscriber returns from receive(_:) for the value:
  whether it requests it from the upstream or drops it: `contains_where_returned_demand` and a
  holdout probe.
- Whether contains(where:) passes a request and a cancel() upstream after it delivered the end:
  `contains_where_request_after_result`.
- Whether contains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether anything still reaches the subscriber:
  `contains_where_cancel` and a holdout probe.
- What contains(where:) does when the deciding element arrives although its subscriber requested
  nothing: whether the upstream is cancelled at once, and whether the value and the end are
  delivered at once or held until a request: `contains_where_match_without_demand` and a holdout
  probe.
- What contains(where:) passes upstream for a second cancel() and for a request after cancel():
  `contains_where_cancel_twice`.
- What contains(where:) does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `contains_where_after_completion`.
- Whether the subscription a subscriber of contains(where:) receives is the one the upstream handed
  over, and its text: `contains_where_subscription_identity`.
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
  over, and what the upstream is asked for once it does: `contains_where_late_subscription`.
- What contains(where:) does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it and whether it counts toward what the subscriber
  receives at the end: `contains_where_value_before_subscription`.
- What contains(where:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `contains_where_second_subscription`.
- Whether contains(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `contains_where_releases_on_finish`.
- Whether contains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `contains_where_releases_on_cancel`.
- What a subscriber of contains(where:) over a sequence publisher receives before it requests, after
  a demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `contains_where_sequence_demand`.
- What the publisher contains(where:) returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `contains_where_stored`.
- What two sinks on one publisher made by contains(where:) over a PassthroughSubject receive when
  the second subscribes after the first element: whether each has a result of its own from the
  elements sent since it subscribed: `contains_where_subject_two_sinks` and a holdout probe.
- What contains(where:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end, or a value and the end, reach the subscriber then, are held, or are
  dropped, and whether contains(where:) then requests from the subscription handed over afterwards,
  cancels it, or ignores it, and still takes an element and an end from the upstream:
  `contains_where_completion_before_subscription` and a holdout probe.
- What contains(where:) does with a limited request its subscriber makes (two, where the probe above
  requests an unlimited number) when the upstream sent a normal end before it handed over a
  subscription: whether the request reaches the subscription handed over afterwards as it was made,
  as another number, as an unlimited one, or not at all, and whether a value and the end reach the
  subscriber within it: `contains_where_completion_before_subscription_limited`.
- What contains(where:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether
  contains(where:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `contains_where_failure_before_subscription`.
- What contains(where:) does when its closure, while it runs for one element that decides the
  result, makes the upstream send another that decides it too: whether the closure runs for the
  inner element at once, whether the subscriber receives the value and the end once or twice, how
  often the upstream is cancelled, and what the upstream is handed back for each of the two:
  `contains_where_closure_sends_element`.
- What contains(where:) does when its closure, while it runs for an element that decides the result,
  makes the upstream finish: whether the subscriber receives the value of an upstream that ended
  undecided, the value the closure then returns, or both, how many ends it receives, and whether the
  upstream is cancelled after it finished: `contains_where_closure_finishes_upstream` and a holdout
  probe.

`Publisher.tryContains(where:)`
- Whether tryContains(where:) cancels the upstream when its closure throws, in which order the
  cancellation and the failure come, and what tryContains(where:) does with the elements and the
  completion the upstream sends afterwards: `try_contains_where_values` and a holdout probe.
- Whether tryContains(where:) cancels the upstream at that element, in which order the closure and
  the delivery run, what the upstream is handed back for each element, in which order the
  cancellation, the value, and the end come, and what tryContains(where:) does with the elements and
  the completion the upstream sends afterwards: `try_contains_where_match` and a holdout probe.
- What the upstream is handed back for each element, in which order the closure and the delivery
  run, and in which order the value and the end reach the subscriber: `try_contains_where_no_match`
  and a holdout probe.
- What a subscriber of tryContains(where:) receives when the upstream finishes without any element:
  the value the pages give for an upstream without a deciding element, or the end alone, and whether
  the closure runs: `try_contains_where_empty`.
- What a subscriber of tryContains(where:) receives when the upstream fails after one element: the
  failure alone, or a value before it, and whether tryContains(where:) still runs the closure for an
  element the upstream sends after the failure, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `try_contains_where_upstream_failure` and a holdout probe.
- What tryContains(where:) asks the upstream for: an unlimited number when it is subscribed, an
  unlimited number at the first request of its subscriber, or what its subscriber requests each
  time: `try_contains_where_demand_in_steps` and a holdout probe.
- What tryContains(where:) does when the upstream sends elements and finishes although its
  subscriber requested nothing: whether the elements count, and whether the value and the end are
  delivered at once, held until a request, or dropped: `try_contains_where_end_without_demand` and a
  holdout probe.
- Whether tryContains(where:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_contains_where_failure_without_demand` and a
  holdout probe.
- What tryContains(where:) does with the demand its subscriber returns from receive(_:) for the
  value: whether it requests it from the upstream or drops it: `try_contains_where_returned_demand`
  and a holdout probe.
- Whether tryContains(where:) passes a request and a cancel() upstream after it delivered the end:
  `try_contains_where_request_after_result`.
- Whether tryContains(where:) passes cancel() upstream, and what it does with an element and a
  completion the upstream sends afterwards: whether anything still reaches the subscriber:
  `try_contains_where_cancel` and a holdout probe.
- What tryContains(where:) does when the deciding element arrives although its subscriber requested
  nothing: whether the upstream is cancelled at once, and whether the value and the end are
  delivered at once or held until a request: `try_contains_where_match_without_demand` and a holdout
  probe.
- Whether tryContains(where:) passes a request and a cancel() upstream after its closure threw:
  `try_contains_where_throws_then_request` and a holdout probe.
- Whether tryContains(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_contains_where_upstream_error_identity` and a holdout probe.
- What tryContains(where:) does when its closure throws although its subscriber requested nothing:
  whether the upstream is cancelled and the failure delivered at once, or the failure is held until
  a request: `try_contains_where_throws_without_demand`.
- What tryContains(where:) passes upstream for a second cancel() and for a request after cancel():
  `try_contains_where_cancel_twice`.
- What tryContains(where:) does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `try_contains_where_after_completion`.
- Whether the subscription a subscriber of tryContains(where:) receives is the one the upstream
  handed over, and its text: `try_contains_where_subscription_identity`.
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
  over, and what the upstream is asked for once it does: `try_contains_where_late_subscription`.
- What tryContains(where:) does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it and whether it counts toward what the subscriber
  receives at the end: `try_contains_where_value_before_subscription`.
- What tryContains(where:) does with a second subscription the upstream hands over: whether it
  requests from it, cancels it, or ignores it: `try_contains_where_second_subscription`.
- Whether tryContains(where:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `try_contains_where_releases_on_finish`.
- Whether tryContains(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_contains_where_releases_on_cancel`.
- What a subscriber of tryContains(where:) over a sequence publisher receives before it requests,
  after a demand of one, and after an unlimited one, and for how many elements the closure has run
  each time: `try_contains_where_sequence_demand`.
- What the publisher tryContains(where:) returns holds, and that nothing runs and the upstream is
  not subscribed to before a subscriber arrives: `try_contains_where_stored`.
- What two sinks on one publisher made by tryContains(where:) over a PassthroughSubject receive when
  the second subscribes after the first element: whether each has a result of its own from the
  elements sent since it subscribed: `try_contains_where_subject_two_sinks` and a holdout probe.
- What tryContains(where:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end, or a value and the end, reach the subscriber then, are held, or are
  dropped, and whether tryContains(where:) then requests from the subscription handed over
  afterwards, cancels it, or ignores it, and still takes an element and an end from the upstream:
  `try_contains_where_completion_before_subscription`.
- What tryContains(where:) does with a failure the upstream sends before it handed over a
  subscription: whether the failure reaches the subscriber then, is held, or is dropped, and whether
  tryContains(where:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_contains_where_failure_before_subscription`.
- What tryContains(where:) does when its closure, while it runs for one element that decides the
  result, makes the upstream send another that decides it too: whether the closure runs for the
  inner element at once, whether the subscriber receives the value and the end once or twice, how
  often the upstream is cancelled, and what the upstream is handed back for each of the two:
  `try_contains_where_closure_sends_element`.
- What tryContains(where:) does when its closure, while it runs for an element that decides the
  result, makes the upstream finish: whether the subscriber receives the value of an upstream that
  ended undecided, the value the closure then returns, or both, how many ends it receives, and
  whether the upstream is cancelled after it finished:
  `try_contains_where_closure_finishes_upstream`.

`Publisher.allSatisfy(_:)`
- In which order the closure and the delivery run, what the upstream is handed back for each
  element, in which order the cancellation, the value, and the end come, and what allSatisfy does
  with the elements and the completion the upstream sends afterwards: `all_satisfy_values` and a
  holdout probe.
- What the upstream is handed back for each element, in which order the closure and the delivery
  run, and in which order the value and the end reach the subscriber: `all_satisfy_no_match` and a
  holdout probe.
- What a subscriber of allSatisfy receives when the upstream finishes without any element: the value
  the pages give for an upstream without a deciding element, or the end alone, and whether the
  closure runs: `all_satisfy_empty`.
- What a subscriber of allSatisfy receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether allSatisfy still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `all_satisfy_upstream_failure` and a holdout probe.
- Whether allSatisfy asks the upstream for anything before its subscriber requests, and what it
  passes upstream for the second and the third request: `all_satisfy_demand_in_steps` and a holdout
  probe.
- What allSatisfy does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `all_satisfy_end_without_demand` and a holdout probe.
- Whether allSatisfy passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `all_satisfy_failure_without_demand` and a holdout probe.
- What allSatisfy does with the demand its subscriber returns from receive(_:) for the value:
  whether it requests it from the upstream or drops it: `all_satisfy_returned_demand` and a holdout
  probe.
- Whether allSatisfy passes a request and a cancel() upstream after it delivered the end:
  `all_satisfy_request_after_result`.
- Whether allSatisfy passes cancel() upstream, and what it does with an element and a completion the
  upstream sends afterwards: whether anything still reaches the subscriber: `all_satisfy_cancel` and
  a holdout probe.
- What allSatisfy does when the deciding element arrives although its subscriber requested nothing:
  whether the upstream is cancelled at once, and whether the value and the end are delivered at once
  or held until a request: `all_satisfy_match_without_demand` and a holdout probe.
- What allSatisfy passes upstream for a second cancel() and for a request after cancel():
  `all_satisfy_cancel_twice`.
- What allSatisfy does with an element and a second completion the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back for it, and whether
  anything more reaches the subscriber: `all_satisfy_after_completion`.
- Whether the subscription a subscriber of allSatisfy receives is the one the upstream handed over,
  and its text: `all_satisfy_subscription_identity`.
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
- Whether a subscriber of allSatisfy receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `all_satisfy_late_subscription`.
- What allSatisfy does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `all_satisfy_value_before_subscription`.
- What allSatisfy does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `all_satisfy_second_subscription`.
- Whether allSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `all_satisfy_releases_on_finish`.
- Whether allSatisfy lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `all_satisfy_releases_on_cancel`.
- What a subscriber of allSatisfy over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `all_satisfy_sequence_demand`.
- What the publisher allSatisfy returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `all_satisfy_stored`.
- What two sinks on one publisher made by allSatisfy over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `all_satisfy_subject_two_sinks` and a holdout probe.
- What allSatisfy does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether allSatisfy then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `all_satisfy_completion_before_subscription`.
- What allSatisfy does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether allSatisfy
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `all_satisfy_failure_before_subscription` and a
  holdout probe.
- What allSatisfy does when its closure, while it runs for one element that decides the result,
  makes the upstream send another that decides it too: whether the closure runs for the inner
  element at once, whether the subscriber receives the value and the end once or twice, how often
  the upstream is cancelled, and what the upstream is handed back for each of the two:
  `all_satisfy_closure_sends_element` and a holdout probe.
- What allSatisfy does when its closure, while it runs for an element that decides the result, makes
  the upstream finish: whether the subscriber receives the value of an upstream that ended
  undecided, the value the closure then returns, or both, how many ends it receives, and whether the
  upstream is cancelled after it finished: `all_satisfy_closure_finishes_upstream`.

`Publisher.tryAllSatisfy(_:)`
- In which order the cancellation and the failure come, and what tryAllSatisfy does with the
  elements and the completion the upstream sends afterwards: `try_all_satisfy_values` and a holdout
  probe.
- In which order the closure and the delivery run, what the upstream is handed back for each
  element, in which order the cancellation, the value, and the end come, and what tryAllSatisfy does
  with the elements and the completion the upstream sends afterwards: `try_all_satisfy_match` and a
  holdout probe.
- What the upstream is handed back for each element, in which order the closure and the delivery
  run, and in which order the value and the end reach the subscriber: `try_all_satisfy_no_match` and
  a holdout probe.
- What a subscriber of tryAllSatisfy receives when the upstream finishes without any element: the
  value the pages give for an upstream without a deciding element, or the end alone, and whether the
  closure runs: `try_all_satisfy_empty`.
- What a subscriber of tryAllSatisfy receives when the upstream fails after one element: the failure
  alone, or a value before it, and whether tryAllSatisfy still runs the closure for an element the
  upstream sends after the failure, what the upstream is handed back for it, and whether anything
  more reaches the subscriber: `try_all_satisfy_upstream_failure` and a holdout probe.
- Whether tryAllSatisfy asks the upstream for anything before its subscriber requests, and what it
  passes upstream for the second and the third request: `try_all_satisfy_demand_in_steps` and a
  holdout probe.
- What tryAllSatisfy does when the upstream sends elements and finishes although its subscriber
  requested nothing: whether the elements count, and whether the value and the end are delivered at
  once, held until a request, or dropped: `try_all_satisfy_end_without_demand` and a holdout probe.
- Whether tryAllSatisfy passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_all_satisfy_failure_without_demand` and a
  holdout probe.
- What tryAllSatisfy does with the demand its subscriber returns from receive(_:) for the value:
  whether it requests it from the upstream or drops it: `try_all_satisfy_returned_demand` and a
  holdout probe.
- Whether tryAllSatisfy passes a request and a cancel() upstream after it delivered the end:
  `try_all_satisfy_request_after_result`.
- Whether tryAllSatisfy passes cancel() upstream, and what it does with an element and a completion
  the upstream sends afterwards: whether anything still reaches the subscriber:
  `try_all_satisfy_cancel` and a holdout probe.
- What tryAllSatisfy does when the deciding element arrives although its subscriber requested
  nothing: whether the upstream is cancelled at once, and whether the value and the end are
  delivered at once or held until a request: `try_all_satisfy_match_without_demand` and a holdout
  probe.
- Whether tryAllSatisfy passes a request and a cancel() upstream after its closure threw:
  `try_all_satisfy_throws_then_request` and a holdout probe.
- Whether tryAllSatisfy passes a failure of the upstream on unchanged, as an error of the same type
  and value: `try_all_satisfy_upstream_error_identity` and a holdout probe.
- What tryAllSatisfy does when its closure throws although its subscriber requested nothing: whether
  the upstream is cancelled and the failure delivered at once, or the failure is held until a
  request: `try_all_satisfy_throws_without_demand`.
- What tryAllSatisfy passes upstream for a second cancel() and for a request after cancel():
  `try_all_satisfy_cancel_twice`.
- What tryAllSatisfy does with an element and a second completion the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back for it, and
  whether anything more reaches the subscriber: `try_all_satisfy_after_completion`.
- Whether the subscription a subscriber of tryAllSatisfy receives is the one the upstream handed
  over, and its text: `try_all_satisfy_subscription_identity`.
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
- Whether a subscriber of tryAllSatisfy receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `try_all_satisfy_late_subscription`.
- What tryAllSatisfy does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it and whether it counts toward what the subscriber receives at the end:
  `try_all_satisfy_value_before_subscription`.
- What tryAllSatisfy does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `try_all_satisfy_second_subscription`.
- Whether tryAllSatisfy lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `try_all_satisfy_releases_on_finish`.
- Whether tryAllSatisfy lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_all_satisfy_releases_on_cancel`.
- What a subscriber of tryAllSatisfy over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and for how many elements the closure has run each
  time: `try_all_satisfy_sequence_demand`.
- What the publisher tryAllSatisfy returns holds, and that nothing runs and the upstream is not
  subscribed to before a subscriber arrives: `try_all_satisfy_stored`.
- What two sinks on one publisher made by tryAllSatisfy over a PassthroughSubject receive when the
  second subscribes after the first element: whether each has a result of its own from the elements
  sent since it subscribed: `try_all_satisfy_subject_two_sinks` and a holdout probe.
- What tryAllSatisfy does with a normal end the upstream sends before it handed over a subscription:
  whether the end, or a value and the end, reach the subscriber then, are held, or are dropped, and
  whether tryAllSatisfy then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_all_satisfy_completion_before_subscription`.
- What tryAllSatisfy does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether tryAllSatisfy
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `try_all_satisfy_failure_before_subscription`.
- What tryAllSatisfy does when its closure, while it runs for one element that decides the result,
  makes the upstream send another that decides it too: whether the closure runs for the inner
  element at once, whether the subscriber receives the value and the end once or twice, how often
  the upstream is cancelled, and what the upstream is handed back for each of the two:
  `try_all_satisfy_closure_sends_element`.
- What tryAllSatisfy does when its closure, while it runs for an element that decides the result,
  makes the upstream finish: whether the subscriber receives the value of an upstream that ended
  undecided, the value the closure then returns, or both, how many ends it receives, and whether the
  upstream is cancelled after it finished: `try_all_satisfy_closure_finishes_upstream`.

The initializers
- What a subscriber of a publisher made with Publishers.Collect.init(upstream:) receives:
  `Collect_init_values` and a holdout probe.
- What Publishers.Collect.init(upstream:) does at the call: whether it subscribes to the upstream or
  runs anything before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `Collect_init_boundary`.
- Whether a publisher made with Publishers.Collect.init(upstream:) behaves as the one collect()
  returns: the events of both for the same elements: `Collect_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.CollectByCount.init(upstream:count:)
  receives: `CollectByCount_init_values` and a holdout probe.
- What Publishers.CollectByCount.init(upstream:count:) does at the call: whether it subscribes to
  the upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `CollectByCount_init_boundary`.
- Whether a publisher made with Publishers.CollectByCount.init(upstream:count:) behaves as the one
  collect(_:) returns: the events of both for the same elements:
  `CollectByCount_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.IgnoreOutput.init(upstream:) receives:
  `IgnoreOutput_init_values` and a holdout probe.
- What Publishers.IgnoreOutput.init(upstream:) does at the call: whether it subscribes to the
  upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `IgnoreOutput_init_boundary`.
- Whether a publisher made with Publishers.IgnoreOutput.init(upstream:) behaves as the one
  ignoreOutput() returns: the events of both for the same elements:
  `IgnoreOutput_init_same_as_operator`.
- What a subscriber of a publisher made with
  Publishers.Reduce.init(upstream:initial:nextPartialResult:) receives: `Reduce_init_values` and a
  holdout probe.
- What Publishers.Reduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs anything before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Reduce_init_boundary`.
- Whether a publisher made with Publishers.Reduce.init(upstream:initial:nextPartialResult:) behaves
  as the one reduce returns: the events of both for the same elements:
  `Reduce_init_same_as_operator`.
- What a subscriber of a publisher made with
  Publishers.TryReduce.init(upstream:initial:nextPartialResult:) receives: `TryReduce_init_values`
  and a holdout probe.
- What Publishers.TryReduce.init(upstream:initial:nextPartialResult:) does at the call: whether it
  subscribes to the upstream or runs anything before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryReduce_init_boundary`.
- Whether a publisher made with Publishers.TryReduce.init(upstream:initial:nextPartialResult:)
  behaves as the one tryReduce returns: the events of both for the same elements:
  `TryReduce_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.Count.init(upstream:) receives:
  `Count_init_values` and a holdout probe.
- What Publishers.Count.init(upstream:) does at the call: whether it subscribes to the upstream or
  runs anything before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `Count_init_boundary`.
- Whether a publisher made with Publishers.Count.init(upstream:) behaves as the one count() returns:
  the events of both for the same elements: `Count_init_same_as_operator`.
- What a subscriber of a publisher made with
  Publishers.Comparison.init(upstream:areInIncreasingOrder:) receives: above all whether it is the
  least or the greatest element by the closure: `Comparison_init_values` and a holdout probe.
- What Publishers.Comparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs anything before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `Comparison_init_boundary`.
- Whether a publisher made with Publishers.Comparison.init(upstream:areInIncreasingOrder:) behaves
  as the one min(by:) returns: the events of both for the same elements:
  `Comparison_init_same_as_operator`.
- Whether a publisher made with Publishers.Comparison.init(upstream:areInIncreasingOrder:) behaves
  as the one max(by:) returns: the events of both for the same elements:
  `Comparison_init_same_as_max_operator`.
- What a subscriber of a publisher made with
  Publishers.TryComparison.init(upstream:areInIncreasingOrder:) receives: above all whether it is
  the least or the greatest element by the closure: `TryComparison_init_values` and a holdout probe.
- What Publishers.TryComparison.init(upstream:areInIncreasingOrder:) does at the call: whether it
  subscribes to the upstream or runs anything before a subscriber arrives, and what a subscriber
  receives when the upstream then finishes without an element: `TryComparison_init_boundary`.
- Whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:)
  behaves as the one tryMin(by:) returns: the events of both for the same elements:
  `TryComparison_init_same_as_operator`.
- Whether a publisher made with Publishers.TryComparison.init(upstream:areInIncreasingOrder:)
  behaves as the one tryMax(by:) returns: the events of both for the same elements:
  `TryComparison_init_same_as_max_operator`.
- What a subscriber of a publisher made with Publishers.Contains.init(upstream:output:) receives:
  `Contains_init_values` and a holdout probe.
- What Publishers.Contains.init(upstream:output:) does at the call: whether it subscribes to the
  upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Contains_init_boundary`.
- Whether a publisher made with Publishers.Contains.init(upstream:output:) behaves as the one
  contains(_:) returns: the events of both for the same elements: `Contains_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.ContainsWhere.init(upstream:predicate:)
  receives: `ContainsWhere_init_values` and a holdout probe.
- What Publishers.ContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `ContainsWhere_init_boundary`.
- Whether a publisher made with Publishers.ContainsWhere.init(upstream:predicate:) behaves as the
  one contains(where:) returns: the events of both for the same elements:
  `ContainsWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:)
  receives: `TryContainsWhere_init_values` and a holdout probe.
- What Publishers.TryContainsWhere.init(upstream:predicate:) does at the call: whether it subscribes
  to the upstream or runs anything before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryContainsWhere_init_boundary`.
- Whether a publisher made with Publishers.TryContainsWhere.init(upstream:predicate:) behaves as the
  one tryContains(where:) returns: the events of both for the same elements:
  `TryContainsWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.AllSatisfy.init(upstream:predicate:)
  receives: `AllSatisfy_init_values` and a holdout probe.
- What Publishers.AllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `AllSatisfy_init_boundary`.
- Whether a publisher made with Publishers.AllSatisfy.init(upstream:predicate:) behaves as the one
  allSatisfy returns: the events of both for the same elements: `AllSatisfy_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:)
  receives: `TryAllSatisfy_init_values` and a holdout probe.
- What Publishers.TryAllSatisfy.init(upstream:predicate:) does at the call: whether it subscribes to
  the upstream or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `TryAllSatisfy_init_boundary`.
- Whether a publisher made with Publishers.TryAllSatisfy.init(upstream:predicate:) behaves as the
  one tryAllSatisfy returns: the events of both for the same elements:
  `TryAllSatisfy_init_same_as_operator`.

The properties
- What Publishers.CollectByCount.count holds for a count of zero and for a negative count, with
  nothing subscribed: the number given or a corrected one: `prop_CollectByCount_count_boundary`.
- What Publishers.Reduce.initial holds, and what a subscriber receives for an upstream without
  elements, when the result type is an optional and the initial value is nil:
  `prop_Reduce_initial_boundary`.
- What Publishers.Reduce.nextPartialResult of a publisher reduce returned gives when it is called:
  the result of the closure given, with the arguments in the order given, and whether the closure
  given runs: `prop_Reduce_nextPartialResult` and a holdout probe.
- Whether a call of Publishers.Reduce.nextPartialResult changes what a later subscriber receives:
  whether the publisher keeps the accumulated value of the call or starts again from the initial
  value: `prop_Reduce_nextPartialResult_boundary`.
- What Publishers.Reduce.nextPartialResult of a publisher made with the initializer gives when it is
  called: `prop_Reduce_nextPartialResult_from_init`.
- What Publishers.TryReduce.initial holds, and what a subscriber receives for an upstream without
  elements, when the result type is an optional and the initial value is nil:
  `prop_TryReduce_initial_boundary`.
- What Publishers.TryReduce.nextPartialResult of a publisher tryReduce returned gives when it is
  called: the result of the closure given, with the arguments in the order given, and whether the
  closure given runs: `prop_TryReduce_nextPartialResult` and a holdout probe.
- What Publishers.TryReduce.nextPartialResult does for an element the closure given throws for:
  whether the error thrown comes out of the call unchanged:
  `prop_TryReduce_nextPartialResult_boundary`.
- What Publishers.TryReduce.nextPartialResult of a publisher made with the initializer gives when it
  is called: `prop_TryReduce_nextPartialResult_from_init`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher min(by:) returned gives when it is
  called for a pair in increasing order and for the same pair reversed: the answers of the closure
  given or their opposite, and with which operands the closure given runs:
  `prop_Comparison_areInIncreasingOrder` and a holdout probe.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max(by:) returned gives when it is
  called: whether it is the closure given unchanged, or one that exchanges the operands or reverses
  the answer: `prop_Comparison_areInIncreasingOrder_boundary`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher made with the initializer gives
  when it is called: `prop_Comparison_areInIncreasingOrder_from_init`.
- What Publishers.TryComparison.areInIncreasingOrder of a publisher tryMin(by:) returned gives when
  it is called for a pair in increasing order and for the same pair reversed: the answers of the
  closure given or their opposite, and with which operands the closure given runs:
  `prop_TryComparison_areInIncreasingOrder` and a holdout probe.
- What Publishers.TryComparison.areInIncreasingOrder of a publisher tryMax(by:) returned gives when
  it is called: whether it is the closure given unchanged, or one that exchanges the operands or
  reverses the answer: `prop_TryComparison_areInIncreasingOrder_boundary`.
- What Publishers.TryComparison.areInIncreasingOrder of a publisher made with the initializer gives
  when it is called: `prop_TryComparison_areInIncreasingOrder_from_init`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher min() returned gives when it is
  called for a pair in increasing order, for the same pair reversed, and for two equal elements, and
  which comparison of the element type it runs with which operands:
  `prop_Comparison_areInIncreasingOrder_min_comparable`.
- What Publishers.Comparison.areInIncreasingOrder of a publisher max() returned gives when it is
  called for a pair in increasing order, for the same pair reversed, and for two equal elements, and
  which comparison of the element type it runs with which operands:
  `prop_Comparison_areInIncreasingOrder_max_comparable`.
- What Publishers.TryComparison.areInIncreasingOrder does for a pair the closure given throws for:
  whether the error thrown comes out of the call unchanged:
  `prop_TryComparison_areInIncreasingOrder_throws`.
- What Publishers.Contains.output holds, and what a subscriber receives for an element that is nil,
  when the output of the upstream is an optional and the element given is nil:
  `prop_Contains_output_boundary`.
- What Publishers.ContainsWhere.predicate of a publisher contains(where:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_ContainsWhere_predicate` and a holdout probe.
- What Publishers.ContainsWhere.predicate gives for the element that decides the result of the
  operator: the answer of the closure given or its opposite:
  `prop_ContainsWhere_predicate_boundary`.
- What Publishers.ContainsWhere.predicate of a publisher made with the initializer gives when it is
  called: `prop_ContainsWhere_predicate_from_init`.
- What Publishers.TryContainsWhere.predicate of a publisher tryContains(where:) returned gives when
  it is called: the result of the closure given, and whether the closure given runs:
  `prop_TryContainsWhere_predicate` and a holdout probe.
- What Publishers.TryContainsWhere.predicate does for an element the closure given throws for:
  whether the error thrown comes out of the call unchanged:
  `prop_TryContainsWhere_predicate_boundary`.
- What Publishers.TryContainsWhere.predicate of a publisher made with the initializer gives when it
  is called: `prop_TryContainsWhere_predicate_from_init`.
- What Publishers.AllSatisfy.predicate of a publisher allSatisfy returned gives when it is called:
  the result of the closure given, and whether the closure given runs: `prop_AllSatisfy_predicate`
  and a holdout probe.
- What Publishers.AllSatisfy.predicate gives for the element that decides the result of the
  operator: the answer of the closure given or its opposite: `prop_AllSatisfy_predicate_boundary`.
- What Publishers.AllSatisfy.predicate of a publisher made with the initializer gives when it is
  called: `prop_AllSatisfy_predicate_from_init`.
- What Publishers.TryAllSatisfy.predicate of a publisher tryAllSatisfy returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_TryAllSatisfy_predicate` and a holdout probe.
- What Publishers.TryAllSatisfy.predicate does for an element the closure given throws for: whether
  the error thrown comes out of the call unchanged: `prop_TryAllSatisfy_predicate_boundary`.
- What Publishers.TryAllSatisfy.predicate of a publisher made with the initializer gives when it is
  called: `prop_TryAllSatisfy_predicate_from_init`.

`==` of the five `Equatable` types is documented, and its probes record documented statements only
(`collect_equal_same` and the others listed above).

## Answers from the oracle run

Each answer names the public probes whose goldens show it. `<op>` stands for the probe prefix of an
operator. "The fifteen" are every operator but `ignoreOutput()` and `collect(_:)`: `collect`,
`reduce`, `try_reduce`, `count`, `min`, `max`, `min_by`, `max_by`, `try_min`, `try_max`, `contains`,
`contains_where`, `try_contains_where`, `all_satisfy`, `try_all_satisfy`. Where a battery is shorter
for `min`, `max`, `max_by`, and `try_max` (see the scope of the battery above), the answer rests on
the probes of `min_by` and `try_min`, whose type they return.

The fifteen
- Subscribe an object of their own to the upstream that is also the subscription their subscriber
  receives (`<op>_inner_identity`, `<op>_subscription_identity`, `<op>_inner_describable`,
  `<op>_subscription_describable`). Its text and playground description are the name of the type:
  `Collect`, `Reduce`, `TryReduce`, `Count`, `Comparison` (min, max, and their `by:` forms),
  `TryComparison`, `Contains`, `ContainsWhere`, `TryContainsWhere`, `AllSatisfy`, `TryAllSatisfy`
  (`<op>_inner_playground`, `<op>_subscription_playground`). Its mirror has no display style and
  the children `downstream`, `result`, `initial`, `status`, except that of `collect()`, whose only
  child is `count` (`<op>_inner_mirror`, `<op>_subscription_mirror`).
- Give the subscriber the subscription only once the upstream handed one over, and then, after the
  subscriber's `receive(subscription:)` returned, ask the upstream for an unlimited number
  (`<op>_values`, `<op>_late_subscription`). Pass no request of the subscriber upstream, at the
  first or later (`<op>_demand_in_steps`). Cancel a second subscription the upstream hands over
  (`<op>_second_subscription`).
- Hand the upstream back a demand of zero for every element (`<op>_values`), and drop the demand the
  subscriber returns for the value (`<op>_returned_demand`).
- Fold the elements as they arrive, whatever was requested (`<op>_end_without_demand`,
  `<op>_sequence_demand`). `reduce` and `tryReduce` call the closure with the accumulated value and
  the element, the first time with the initial value (`reduce_values`, `try_reduce_values`).
  `count()` counts (`count_values`). The comparisons keep the first element without a call and then
  call the stored ordering closure with the new element first and the element kept second, keeping
  the new one when it answers true (`min_by_values`, `min_values`, `min_tie`, `min_by_tie`,
  `Comparison_init_values`, `TryComparison_init_values`). `min()` stores `<` of the element type;
  `max()` stores one that answers `b < a` for `(a, b)`; `max(by:)` and `tryMax(by:)` store one
  that calls the closure given with the operands exchanged, while `min(by:)`, `tryMin(by:)`, and
  the initializers store the closure as given (`max_values`, `max_tie`, `max_by_values`,
  `max_by_tie`, `max_by_inverted_closure`, `try_max_inverted_closure`,
  `prop_Comparison_areInIncreasingOrder`, `prop_Comparison_areInIncreasingOrder_boundary`,
  `prop_Comparison_areInIncreasingOrder_min_comparable`,
  `prop_Comparison_areInIncreasingOrder_max_comparable`, `Comparison_init_same_as_max_operator`).
  So on a tie the earlier element stays, and with a closure that answers true for decreasing pairs
  `max(by:)` gives the least. `contains(_:)` calls `==` with the element as the left operand and
  the element given as the right (`contains_values`).
- When the upstream finishes: publish the result and the end at once if the subscriber has
  requested more than none, otherwise both at its first request (`<op>_values`,
  `<op>_end_without_demand`, `<op>_sequence_demand`). The result of an upstream without elements
  is an empty array for `collect()`, the initial value for `reduce`, zero for `count()`, false for
  the `contains` forms, true for the `allSatisfy` forms, and nothing (the end alone) for the
  comparisons (`<op>_empty`, `Comparison_init_boundary`, `TryComparison_init_boundary`).
- The `contains` forms at the first match and the `allSatisfy` forms at the first element the
  closure rejects: cancel the upstream, then publish the result and the end at once if the
  subscriber has requested anything, otherwise at its first request (`contains_values`,
  `contains_where_values`, `try_contains_where_match`, `all_satisfy_values`,
  `<op>_match_without_demand`).
- A failure of the upstream is passed on at once, as the same error for the `try` forms, without a
  value (`<op>_upstream_failure`, `<op>_failure_without_demand`, `<op>_upstream_error_identity`).
  When a closure throws: cancel the upstream, then fail the subscriber with the error at once,
  whatever was requested (`try_reduce_values`, `try_min_values`, `try_max_values`,
  `try_contains_where_values`, `try_all_satisfy_values`, `<op>_throws_without_demand`).
- Before the upstream handed over a subscription, drop elements and completions: nothing runs, the
  upstream is handed back zero, and the subscription handed over afterwards is used as usual
  (`<op>_value_before_subscription`, `<op>_completion_before_subscription`,
  `<op>_completion_before_subscription_limited`, `<op>_failure_before_subscription`).
- After the end, a throw, or a cancel: an element runs nothing and gets zero back, a completion
  passes nothing on (`<op>_after_completion`, `<op>_upstream_failure`, `<op>_cancel`, the `try`
  `<op>_values`); a request and a cancel reach nothing (`<op>_request_after_result`,
  `<op>_throws_then_request`); cancel passes one cancel upstream, and a second cancel and a request
  after it reach nothing (`<op>_cancel`, `<op>_cancel_twice`).
- A cancel that comes after the upstream finished while the subscriber had requested nothing does
  not withdraw the end that waits: the first request after it still publishes the end, as the
  simulator recorded for `min()` over an upstream without elements (the fuzzer's regression case
  `conformance/regressions/Combine/s39259.json`). That case has no value to publish, so it shows
  nothing about a value that waits with the end (see "Not probed").
- A closure that makes the upstream send an element while it runs: the inner element is folded at
  once from the value accumulated before the outer one, and the outer result then replaces it
  (`reduce_closure_sends_element`, `min_by_closure_sends_element`, and the other
  `<op>_closure_sends_element`). Where both elements decide the result, the upstream is cancelled
  and the result and the end are published for each, twice in all
  (`contains_where_closure_sends_element`, `all_satisfy_closure_sends_element`,
  `try_contains_where_closure_sends_element`, `try_all_satisfy_closure_sends_element`).
- A closure that makes the upstream finish while it runs: the result as it stood before that element
  and the end are published then; when the closure returns, a result it decided is published again
  after a cancel of the upstream, and one it did not decide is dropped
  (`reduce_closure_finishes_upstream`, `min_by_closure_finishes_upstream`,
  `contains_where_closure_finishes_upstream`, and the other `<op>_closure_finishes_upstream`).
- Keep the subscriber after the end and after a cancel (`<op>_releases_on_finish`,
  `<op>_releases_on_cancel`). Each subscriber of a subject has its own result from the elements
  sent since it subscribed (`<op>_subject_two_sinks`).

`collect(_:)`
- Is the subscription its subscriber receives, given only once the upstream handed one over; text
  and playground description `CollectByCount`; a mirror without display style and with the
  children `downstream`, `upstreamSubscription`, `buffer`, `count` (`collect_by_count_inner_*`,
  `collect_by_count_subscription_*`, `collect_by_count_late_subscription`).
- Asks the upstream for nothing of its own; passes each request on multiplied by the count, an
  unlimited one as unlimited and any request as zero for a count of zero
  (`collect_by_count_demand_in_steps`, `collect_by_count_count_one`, `collect_by_count_count_zero`,
  `collect_by_count_count_negative`, `collect_by_count_count_negative_no_request`).
- Publishes an array as soon as it holds the count of elements, whatever was requested, and hands
  the upstream back the count times the demand the subscriber returned; for other elements zero
  (`collect_by_count_values`, `collect_by_count_end_without_demand`,
  `collect_by_count_more_than_demand`, `collect_by_count_returned_demand`,
  `collect_by_count_sequence_demand`). A count of zero or below never fills an array, so all the
  elements come in one array at the end (`collect_by_count_count_zero_elements`,
  `collect_by_count_count_negative_elements`).
- At a normal end publishes the elements left over, if any, and then the end, whatever was
  requested (`collect_by_count_values`, `collect_by_count_empty`, `collect_by_count_exact_multiple`,
  `collect_by_count_partial_without_demand`); at a failure drops them and passes the failure on
  (`collect_by_count_upstream_failure`, `collect_by_count_failure_without_demand`).
- Passes on every completion, also one before the subscription, after the end, and after a cancel,
  and then cancels a subscription handed over later (`collect_by_count_completion_before_subscription`,
  `collect_by_count_completion_before_subscription_limited`,
  `collect_by_count_failure_before_subscription`, `collect_by_count_after_completion`,
  `collect_by_count_cancel`). Drops an element before the subscription, after the end, and after a
  cancel (`collect_by_count_value_before_subscription`, `collect_by_count_after_completion`,
  `collect_by_count_cancel`). Cancels once; a second cancel and a request after the end or a cancel
  reach nothing (`collect_by_count_cancel_twice`, `collect_by_count_request_after_result`,
  `collect_by_count_count_negative_request_after_end`,
  `collect_by_count_count_negative_request_after_cancel`). Cancels a second subscription
  (`collect_by_count_second_subscription`). Keeps the subscriber after the end and a cancel, and
  gives each subscriber of a subject its own arrays (`collect_by_count_releases_on_*`,
  `collect_by_count_subject_two_sinks`).

`ignoreOutput()`
- Subscribes an object of its own to the upstream that is not a subscription, with the text and
  playground description `IgnoreOutput` and a mirror without children or display style
  (`ignore_output_inner_*`), and hands the upstream's subscription to the subscriber unchanged
  (`ignore_output_subscription_*`).
- After the subscriber's `receive(subscription:)` returned, asks that subscription for an unlimited
  number itself; so every request, cancel, and request after a cancel or the end of the subscriber
  reaches the upstream (`ignore_output_values`, `ignore_output_demand_in_steps`,
  `ignore_output_cancel_twice`, `ignore_output_request_after_result`). A second subscription is
  handed to the subscriber and asked for an unlimited number as well
  (`ignore_output_second_subscription`, `ignore_output_late_subscription`).
- Hands the upstream back zero for every element and passes on every completion: before a
  subscription, after the end, and after a cancel (`ignore_output_values`,
  `ignore_output_value_before_subscription`, `ignore_output_completion_before_subscription`,
  `ignore_output_failure_before_subscription`, `ignore_output_after_completion`,
  `ignore_output_cancel`, `ignore_output_failure_without_demand`,
  `ignore_output_sequence_demand`). Keeps the subscriber (`ignore_output_releases_on_*`).

All seventeen
- Run nothing and subscribe to nothing before a subscriber arrives, and hold the upstream and the
  values and closures given, whether made by the operator or the initializer, which behave alike
  (`<op>_stored`, `*_init_boundary`, `*_init_same_as_operator`, `prop_*`). A property that holds a
  closure gives the closure's own answer when called (`prop_*_predicate_boundary`,
  `prop_Reduce_nextPartialResult_boundary`, `prop_TryComparison_areInIncreasingOrder_throws`).

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformances, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types and records one value, so that a build on the Mac confirms the signature and a
build on Linux confirms the declaration:
`compile_Publisher_collect`, `compile_Publisher_collect_by_count`,
`compile_Publisher_ignore_output`, `compile_Publisher_reduce`, `compile_Publisher_try_reduce`,
`compile_Publisher_count`, `compile_Publisher_min`, `compile_Publisher_max`,
`compile_Publisher_min_by`, `compile_Publisher_max_by`, `compile_Publisher_try_min`,
`compile_Publisher_try_max`, `compile_Publisher_contains`, `compile_Publisher_contains_where`,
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

716 public probes, 86 of them compile probes, and 180 holdout probes (20.1% of the 896). The
section above has 565 Unspecified items, each with its public probe. Every initializer and
property has a plain case, a boundary, and a use with another API (`<Type>_init_values`,
`_init_boundary`, `_init_same_as_operator`; `prop_<Type>_<property>`, `_boundary`, and `_from_init`
or `_subscribed_directly`), every `==` a case of equal publishers, one or two of unequal ones, and
one against a publisher an operator returned, and every operator the battery listed above.

Every holdout probe is the sibling of one public probe: the same statements with other elements,
other demands, or the other error, and its header names that public probe. The 180 public
probes that have a sibling are the 171 marked "and a holdout probe" above, together with
these that record documented statements only:
`prop_CollectByCount_count`, `prop_Reduce_initial`, `prop_TryReduce_initial`,
`prop_Contains_output`, `collect_equal_same`, `collect_by_count_equal_same`,
`ignore_output_equal_same`, `count_equal_same`, `contains_equal_same`.
No behavior is observed by the holdout alone.

## Ended the process

One public probe ended the oracle host's process and has no golden; it is discarded (PROMPT.md §7.6
step 5, R64 of `.claude/agents/nashi-probe-author.md`) and the three probes named below take its
place.

- Call: `request(_:)` on the subscription that a subscriber of `collect(_:)` received, made by the
  subscriber inside its `receive(subscription:)`.
- Receiver: the subscription of a `Publishers.CollectByCount<Source<Int, Oops>>` over the logging
  publisher, made with `collect(-3)`; the upstream had handed over its subscription, nothing had
  been requested before, no element had been sent, and the upstream had not ended.
- Inputs: `.max(3)`.
- What the host reported: the start of the probe and then the end of the process; no record was
  written, so the report does not name the statement. The statements before the request (making
  the publisher, reading `count`, subscribing, receiving the subscription) and the end of the
  upstream that follows it are the statements of `collect_by_count_count_negative_no_request`,
  which has a golden; the request is the only statement in which the two differ.
- Precondition, as a property of the receiver and the input: the request is limited and its
  product with the count of the publisher is negative (a count below zero and a request of at
  least one array), while the subscription is live (the upstream has handed over its subscription
  and has not ended, and the subscriber has not cancelled). It rests on
  `docs/spec/Combine/Protocols.md`: `Subscribers.Demand.max(_:)` with a negative count is a fatal
  error by its page, and a positive demand times a negative integer ended the process there. That
  `collect(_:)` multiplies the request by the count is an inference from the goldens: a request of
  three with a count of zero asks the upstream for `max 0` (`collect_by_count_count_zero`), and
  the requests of `collect_by_count_demand_in_steps` with a positive count. No golden contradicts
  it.
- Goldens on each side: one step short of the call, no request at all, then the end
  (`collect_by_count_count_negative_no_request`: nothing is asked of the upstream, the end is
  passed on); the nearest other input, an unlimited request (`collect_by_count_count_negative`:
  the upstream is asked for an unlimited number); the nearest other count, zero, with the same
  request (`collect_by_count_count_zero`); the nearest other states, the same request after the
  end and after `cancel()` (`collect_by_count_count_negative_request_after_end`,
  `collect_by_count_count_negative_request_after_cancel`: the request adds no event and the
  process goes on, so the precondition does not hold once the subscription has ended or been
  cancelled).

## Not probed

- The values of the children of the mirrors (the goldens record only the labels). The
  implementation gives `count` of `collect()` the number of elements gathered, `result` the state
  folded so far, `initial` the state before any element, `status` the state of the subscription,
  and for `collect(_:)` the subscription of the upstream while it is live, the elements held, and
  the count. Inputs that would settle it: `<op>_subscription_mirror` recording the values after
  two elements.
- A subscriber that cancels inside its `receive(subscription:)`: whether the operator still asks
  the upstream for an unlimited number. The implementation does not. Inputs that would settle it:
  the logging publisher and a subscriber that calls `cancel()` in `receive(subscription:)`.
- A subscriber that cancels while a closure that decides the result runs (from another element's
  delivery or the closure itself): whether the result is still published when the closure returns.
  The implementation publishes it, as it does after an end that came while the closure ran
  (`contains_where_closure_finishes_upstream`). Inputs that would settle it:
  `contains_where_closure_sends_element` with a closure that cancels the subscriber's subscription
  in place of sending an element.
- A request of `.none` to the subscription a subscriber of any of the operators receives. The
  fifteen ignore it, since the pages say the result comes after a request of more than zero;
  `collect(_:)` passes it upstream as zero, and `ignoreOutput()` hands it to the upstream's own
  subscription. Inputs that would settle it: the logging publisher, a subscriber that requests nothing, then
  `request(.none)`, before and after the upstream finished.
- A subscriber that requests or cancels from inside its own `receive(_:)` or `receive(completion:)`
  while the operator is delivering to it. Inputs that would settle it: the subscriber of the battery
  with a `receive(_:)` that calls `request(.max(1))` or `cancel()` on the subscription it holds,
  over the logging publisher.
- A `<` or `==` of an element that sends another element into the upstream, or finishes it, while
  `min()`, `max()`, or `contains(_:)` calls it (the closures of the ten operators that take one are
  probed: `<operator>_closure_sends_element`, `<operator>_closure_finishes_upstream`). Inputs that
  would settle it: the element types of the probes with a `<` or `==` that calls `source.send`
  once, and the elements of `min_by_closure_sends_element`.
- A closure that sends an element into the upstream, or finishes it, when the upstream is a
  `PassthroughSubject` and not the logging publisher. Inputs that would settle it:
  `reduce_closure_sends_element` with a subject as the upstream and `subject.send` in the closure.
- A closure that makes the upstream fail, or that sends more than one element, while it runs.
  Inputs that would settle it: `reduce_closure_finishes_upstream` with `.failure(.boom)`, and
  `reduce_closure_sends_element` without the flag that stops the closure from sending again.
- A closure of a `try` operator that throws after it made the upstream send or finish. Inputs that
  would settle it: `try_reduce_closure_finishes_upstream` with `throw Oops.bang` after the call.
- A closure that makes the upstream send an element or finish while the subscriber has requested
  nothing, and an inner element that decides the result while the outer one does not (or the
  reverse); the twenty re-entrancy probes attach with an unlimited request and make both elements
  decide. The implementation drops the state an outer closure returns without deciding once the
  operator ended while it ran, so the result published at the first request is the one the inner
  element decided, or the one that stood when the upstream finished, as it is with demand; a
  result the outer closure decides replaces it, as the second delivery with demand shows
  (`contains_where_closure_finishes_upstream`). Inputs that
  would settle it: `contains_where_closure_sends_element` and `reduce_closure_finishes_upstream`
  with `initial: nil`, an outer closure for element 1 that returns false, and `request(.max(1))`
  after the elements.
- A cancel between the end of the upstream and the first request, for the operators other than
  `min()` and for an upstream that sent elements, and a cancel between an element that decided the
  result of a `contains` or `allSatisfy` form and the first request. The one recorded case
  (`conformance/regressions/Combine/s39259.json`) had no value, only an end, so it does not tell
  three answers apart for a result that is a value: the request after the cancel publishes the
  value and the end, only the end, or nothing. The implementation takes the first: the operator
  has ended, the cancel reaches nothing, and the value and the end are published at the first
  request. Inputs that would settle it: `<op>_end_without_demand` over an upstream that sent
  elements (`count()` always has a value) and `<op>_match_without_demand`, each with `cancel()` on
  the subscriber's subscription before `request(.max(1))`, recording the subscriber's log: it
  holds the value and `finished`, `finished` alone, or neither.
- Calls from two threads at once (an element and a `cancel()`, or two requests). Inputs that would
  settle it: none that a probe may use, since the outcome depends on timing.
- A demand that overflows when `collect(_:)` multiplies it by the count (a request of
  `.max(Int.max)` with a count of two). Inputs that would settle it: `collect_by_count_demand_in_steps`
  with that request.
- `collect(_:)` with a count below one and a subscriber that returns a demand from `receive(_:)`,
  a count of zero with a request of one array, and a negative count other than -3 with an unlimited
  request. Inputs that would settle it: `collect_by_count_returned_demand` with a count of zero and
  of -3, `collect_by_count_count_zero` with `initial: .max(1)`, and
  `collect_by_count_count_negative` with a count of -1 and of `Int.min`.
- `collect(_:)` with a negative count and a limited request of at least one array in a state other
  than the three probed (before any other request and before the end: the process ended; after the
  end and after `cancel()`: ignored): a limited request that follows an unlimited one while the
  upstream is still live, and a first request made later than `receive(subscription:)`. Inputs
  that would settle them: `collect_by_count_count_negative` with
  `subscriber.subscription?.request(.max(3))` before the end, and
  `collect_by_count_count_negative_no_request` with that request before the end. A precondition
  covers no case reached only by analogy, which stays not probed: these are cases reached by
  analogy, and the precondition of "Ended the process" is not stated for them.
- A completion before a subscription when the subscriber requested nothing, and a second
  completion before the subscription. Inputs that would settle it:
  `<operator>_completion_before_subscription` with `initial: nil`, and with
  `send(completion: .finished)` twice before the subscription is handed over.
- A limited request after an end that came before the subscription, for the thirteen operators
  other than `collect(_:)`, `reduce`, `tryMin(by:)`, and `contains(where:)`, and after a failure
  that came before it for all seventeen. Inputs that would settle it:
  `<operator>_completion_before_subscription` and `<operator>_failure_before_subscription` with
  `initial: .max(2)`.
- For `min()`, `max()`, `max(by:)`, and `tryMax(by:)`: a second `cancel()`, a request after the end,
  an element after the completion, a failure or a thrown error without demand, the demand returned
  for the value, the identity and the descriptions of the subscription and of what is subscribed to
  the upstream, a subscription handed over late or twice, a sequence publisher as the upstream, and
  what keeps the subscriber alive. Inputs that would settle them: the probes of those names of
  `min(by:)` and `tryMin(by:)` with the operator exchanged.
- What `collect()`, `collect(_:)`, `reduce`, and the comparison operators hold on to after the
  upstream finished or failed (whether the elements and the accumulated value are released). Inputs
  that would settle it: an element of a class type and a weak reference to it, read after the
  completion while the publisher and the subscription are still referred to.
- The exact text an error thrown by a closure has inside the failure when it is not the probe's own
  enumeration.
- Two subscribers of the probe on one publisher over the logging publisher (the two-sink probes use
  a `PassthroughSubject`). Inputs that would settle it: `attach` twice on one publisher and the
  elements of `<operator>_values`.
