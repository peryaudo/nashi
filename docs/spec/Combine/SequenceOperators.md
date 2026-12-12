<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/SequenceOperators

Spec memo for the operators of `Publisher` that select elements by position or by a condition, or
put the elements of two publishers one after the other (`first()`, `first(where:)`,
`tryFirst(where:)`, `last()`, `last(where:)`, `tryLast(where:)`, `dropFirst(_:)`, `drop(while:)`,
`tryDrop(while:)`, `prefix(_:)`, `prefix(while:)`, `tryPrefix(while:)`, `output(at:)`,
`output(in:)`, the three `append(_:)`, the three `prepend(_:)`, `drop(untilOutputFrom:)`,
`prefix(untilOutputFrom:)`) and the fifteen publishers they return (`Publishers.First`,
`FirstWhere`, `TryFirstWhere`, `Last`, `LastWhere`, `TryLastWhere`, `Drop`, `DropWhile`,
`TryDropWhile`, `Output`, `PrefixWhile`, `TryPrefixWhile`, `Concatenate`, `DropUntilOutput`,
`PrefixUntilOutput`) (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited
page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item names the
public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/SequenceOperators/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The oracle has run: every public probe named below has a golden under
`conformance/goldens/Combine/SequenceOperators/` except the three that
`conformance/quarantine.txt` lists (`prefix_until_output_inner_identity`,
`prefix_until_output_other_inner_identity`, `prefix_until_output_subscription_identity`, whose
three runs did not agree). The oracle observations stated in this memo are those of "Ended the
process" and that the simulator serves two sinks of one `PassthroughSubject` in an order that
varies between runs (the oracle's three runs of two-sink probes of `Combine/Reducing` disagreed);
the answers to the Unspecified items are in the goldens, and "Answers of the oracle run" below
states, per operator, the ones the implementation under `Sources/Combine/` uses, each with a public probe whose golden shows it
(R63 of `.claude/agents/nashi-implementer.md`).

## Sources

Fetched 2026-11-27, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the lists "Applying sequence operations to elements" and "Selecting specific elements", which name the operators of the area) |
| [first] | https://developer.apple.com/documentation/combine/publisher/first() |
| [firstWhere] | https://developer.apple.com/documentation/combine/publisher/first(where:) |
| [tryFirst] | https://developer.apple.com/documentation/combine/publisher/tryfirst(where:) |
| [last] | https://developer.apple.com/documentation/combine/publisher/last() |
| [lastWhere] | https://developer.apple.com/documentation/combine/publisher/last(where:) |
| [tryLast] | https://developer.apple.com/documentation/combine/publisher/trylast(where:) |
| [dropFirst] | https://developer.apple.com/documentation/combine/publisher/dropfirst(_:) |
| [dropWhile] | https://developer.apple.com/documentation/combine/publisher/drop(while:) |
| [tryDrop] | https://developer.apple.com/documentation/combine/publisher/trydrop(while:) |
| [prefix] | https://developer.apple.com/documentation/combine/publisher/prefix(_:) |
| [prefixWhile] | https://developer.apple.com/documentation/combine/publisher/prefix(while:) |
| [tryPrefix] | https://developer.apple.com/documentation/combine/publisher/tryprefix(while:) |
| [outputAt] | https://developer.apple.com/documentation/combine/publisher/output(at:) |
| [outputIn] | https://developer.apple.com/documentation/combine/publisher/output(in:) |
| [appendElements] | https://developer.apple.com/documentation/combine/publisher/append(_:)-1qb8d |
| [appendSequence] | https://developer.apple.com/documentation/combine/publisher/append(_:)-69sdn |
| [appendPublisher] | https://developer.apple.com/documentation/combine/publisher/append(_:)-5yh02 |
| [prependElements] | https://developer.apple.com/documentation/combine/publisher/prepend(_:)-7wk5l |
| [prependSequence] | https://developer.apple.com/documentation/combine/publisher/prepend(_:)-v9sb |
| [prependPublisher] | https://developer.apple.com/documentation/combine/publisher/prepend(_:)-5dj9c |
| [dropUntil] | https://developer.apple.com/documentation/combine/publisher/drop(untiloutputfrom:) |
| [prefixUntil] | https://developer.apple.com/documentation/combine/publisher/prefix(untiloutputfrom:) |
| [First] | https://developer.apple.com/documentation/combine/publishers/first and its member pages `init(upstream:)`, `output`, `failure`, `upstream`, `==(_:_:)`, `equatable-implementations` |
| [FirstWhere] | https://developer.apple.com/documentation/combine/publishers/firstwhere and its member pages `init(upstream:predicate:)`, `output`, `failure`, `upstream`, `predicate` |
| [TryFirstWhere] | https://developer.apple.com/documentation/combine/publishers/tryfirstwhere and the member pages of the same names |
| [Last] | https://developer.apple.com/documentation/combine/publishers/last and the member pages of the same names as [First] |
| [LastWhere] | https://developer.apple.com/documentation/combine/publishers/lastwhere and the member pages of the same names as [FirstWhere] |
| [TryLastWhere] | https://developer.apple.com/documentation/combine/publishers/trylastwhere and the member pages of the same names |
| [Drop] | https://developer.apple.com/documentation/combine/publishers/drop and its member pages `init(upstream:count:)`, `output`, `failure`, `upstream`, `count`, `==(_:_:)`, `equatable-implementations` |
| [DropWhile] | https://developer.apple.com/documentation/combine/publishers/dropwhile and the member pages of the same names as [FirstWhere] |
| [TryDropWhile] | https://developer.apple.com/documentation/combine/publishers/trydropwhile and the member pages of the same names |
| [Output] | https://developer.apple.com/documentation/combine/publishers/output and its member pages `init(upstream:range:)`, `output`, `failure`, `upstream`, `range`, `==(_:_:)`, `equatable-implementations` |
| [PrefixWhile] | https://developer.apple.com/documentation/combine/publishers/prefixwhile and the member pages of the same names as [FirstWhere] |
| [TryPrefixWhile] | https://developer.apple.com/documentation/combine/publishers/tryprefixwhile and the member pages of the same names |
| [Concatenate] | https://developer.apple.com/documentation/combine/publishers/concatenate and its member pages `init(prefix:suffix:)`, `output`, `failure`, `prefix`, `suffix`, `==(_:_:)`, `equatable-implementations` |
| [DropUntilOutput] | https://developer.apple.com/documentation/combine/publishers/dropuntiloutput and its member pages `init(upstream:other:)`, `output`, `failure`, `upstream`, `other`, `==(_:_:)`, `equatable-implementations` |
| [PrefixUntilOutput] | https://developer.apple.com/documentation/combine/publishers/prefixuntiloutput and its member pages `init(upstream:other:)`, `output`, `failure`, `upstream`, `other` |

None of the fifteen type pages lists `receive(subscriber:)` among its members; the entries for it
cite the page of the requirement of `Publisher`. Statements about `Publisher`, `Subscriber`,
`Subscription`, and demand rest on `docs/spec/Combine/Protocols.md`; about `sink` and `Just` on
`docs/spec/Combine/Sink.md`; about `PassthroughSubject` on `docs/spec/Combine/Subjects.md`; about
`Publishers.Sequence` and its own overloads of these operators on `docs/spec/Combine/Sequence.md`.

## Scope

- In: the 152 entries `api-docs/Combine.json` lists under the area `Combine/SequenceOperators`:
  the 22 operators of `Publisher` (18 names; `append(_:)` and `prepend(_:)` have three overloads
  each, which share a name in `api-docs` and differ in declaration and `url`), the 15 structures,
  their 21 conformances (`Publisher` for each; `Equatable` for `First`, `Last`, `Drop`, `Output`,
  `Concatenate`, and `DropUntilOutput`), the 30 type aliases `Output` and `Failure`, 15
  initializers, 28 properties, the operator `==` of the six `Equatable` types, and the 15
  `receive(subscriber:)` that `Publisher` requires (recorded with `requirementOf` and the
  protocol's page).
- Everything is available from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- `prefix(_:)`, `output(at:)`, and `output(in:)` return the same type, `Publishers.Output`;
  the six `append` and `prepend` return `Publishers.Concatenate`, with a `Publishers.Sequence` on
  one side for the forms that take elements or a sequence.
- `append(_:)` and `prepend(_:)` with a publisher require the same output and the same failure of
  the two publishers; `drop(untilOutputFrom:)` requires the same failure and any output of the
  second publisher; `prefix(untilOutputFrom:)` requires nothing of the second publisher.
- Out: the overloads of these operators that `Publishers.Sequence`, `Optional.Publisher`,
  `Result.Publisher`, and `Just` declare for themselves (`Combine/Sequence`); the probes here that
  put an operator over a sequence publisher or over `Just` state the type of the result, which
  selects the operator of `Publisher`. Out as well: `ignoreOutput()` (`Combine/Reducing`),
  `catch`, which the examples of the `try` pages could be combined with (`Combine/ErrorHandling`),
  and the scheduler-based relatives (`Combine/Timing`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The three `append(_:)` and the three `prepend(_:)` are six pages with one name each; `api-docs`
  has an entry per page, all named `Publisher.append(_:)` or `Publisher.prepend(_:)`, as the
  overloads of `Publishers.Sequence` are recorded in `Combine/Sequence`.
- The initializers and the property `predicate` of the eight closure types write the parameter of
  the closure as the alias `Output` of the type itself; that alias is the output of the upstream,
  and the declarations write `Upstream.Output`. `api-docs` keeps the text of the page.
- [TryFirstWhere], [TryLastWhere], [TryDropWhile], and [TryPrefixWhile] give the alias as
  `typealias Failure = Error`; `api-docs` keeps that text and the declaration writes the same type
  as `any Error`.
- The six `Equatable` types are declared `Equatable` where their publishers are: the page of each
  `==` states that condition (for `Concatenate` and `DropUntilOutput`, of both publishers), and the
  type pages list the conformance without it.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for
  that type's output and failure; the `where` clause in `api-docs` is written from those, since no
  page states it.
- [Output] declares the range as `CountableRange<Int>`; the declaration keeps that name.
- [appendPublisher] says in one sentence that the operator produces nothing until the upstream
  finishes and in the next that it then produces the elements of the upstream followed by those of
  the given publisher; its example and the wording of [appendSequence] describe the elements of the
  upstream as republished. Whether a subscriber sees the elements of the upstream as they arrive or
  only at its end is therefore recorded by `append_publisher_values`, `append_elements_values`, and
  `append_sequence_values`, each of which records the events before the upstream finished.
- The discussion of [appendElements] uses the word for the other operator where it says what
  `append` is for, and its return value has a misspelling; the declaration and the example leave
  one reading. The page of `==` of [First] calls its operands drop publishers; the declaration is
  as for the others.
- The example of [outputAt] calls the element at index 5 the fifth and shows the sixth element as
  the result, so the index counts from zero; `output_at_zero` records it.
- The example of [tryLast] has a condition that does not depend on the element; it is not used as
  a statement of behavior.
- [FirstWhere] and [TryFirstWhere] have an initializer page without a summary; the declaration is
  all they give.
- [prefixUntil] has two sentences. Everything else about `prefix(untilOutputFrom:)` is Unspecified
  below.

## Documented behavior

`first()` [first], `Publishers.First` [First]
- Republishes the first element of the upstream and then finishes normally.
- Asks the upstream for an unlimited number of elements as soon as its subscriber requested at
  least one.
- When the upstream completes before any element, it completes without a value.
- Two `First` are equal when their upstreams are equal.

`first(where:)` [firstWhere], `Publishers.FirstWhere` [FirstWhere]; `tryFirst(where:)` [tryFirst],
`Publishers.TryFirstWhere` [TryFirstWhere]
- Republishes the first element for which the closure returns true, ignores every element after
  it, and finishes normally. When no element arrives it finishes without a value.
- `tryFirst(where:)` fails when the closure throws; its failure type is `Error`.
- The property `predicate` is the closure that decides whether an element is published.

`last()` [last], `Publishers.Last` [Last]
- Publishes the last element of the upstream, after the upstream finished; the type is described
  as waiting until the stream finishes.
- Two `Last` are equal when their upstreams are equal.

`last(where:)` [lastWhere], `Publishers.LastWhere` [LastWhere]; `tryLast(where:)` [tryLast],
`Publishers.TryLastWhere` [TryLastWhere]
- Publishes the last element for which the closure returns true, after the upstream finished.
- `tryLast(where:)` fails when the closure throws.

`dropFirst(_:)` [dropFirst], `Publishers.Drop` [Drop]
- Omits the given number of elements and republishes the ones after them. The count defaults to 1.
- `count` is the number of elements to drop. Two `Drop` are equal when upstream and count are.

`drop(while:)` [dropWhile], `Publishers.DropWhile` [DropWhile]; `tryDrop(while:)` [tryDrop],
`Publishers.TryDropWhile` [TryDropWhile]
- Omits elements until the closure returns false, then republishes that element (the example shows
  it) and all remaining ones.
- When the closure of `tryDrop(while:)` throws, the publisher fails with an error and no element
  is emitted.

`prefix(_:)` [prefix], `Publishers.Output` [Output]
- Republishes elements up to the given count; the example finishes normally after them.

`prefix(while:)` [prefixWhile], `Publishers.PrefixWhile` [PrefixWhile]; `tryPrefix(while:)`
[tryPrefix], `Publishers.TryPrefixWhile` [TryPrefixWhile]
- Republishes elements while the closure returns true and finishes when it returns false.
- When the closure of `tryPrefix(while:)` throws, the publisher fails with that error.

`output(at:)` [outputAt], `output(in:)` [outputIn], `Publishers.Output` [Output]
- `output(at:)` publishes the element at the given position of the stream. When the upstream
  completes, normally or with an error, before that element, no element is produced.
- `output(in:)` publishes the elements whose positions lie in the range and then finishes
  normally. When the upstream completes, normally or with an error, before all of them, the
  remaining ones are not published. The range is any `RangeExpression` over `Int`.
- `range` is the range of elements to publish. Two `Output` are equal when upstream and range are.

`append(_:)` [appendElements] [appendSequence] [appendPublisher], `prepend(_:)` [prependElements]
[prependSequence] [prependPublisher], `Publishers.Concatenate` [Concatenate]
- `append` publishes the given elements, the elements of the given sequence, or the elements of
  the given publisher after those of the upstream; `prepend` publishes them before.
- [appendPublisher]: when the upstream fails, the elements of the given publisher are not
  published; and the sentence discussed under "Decisions taken from the pages".
- `Concatenate` emits all elements of `prefix` before those of `suffix`; `suffix` is republished
  only after `prefix` finishes. Output and failure are those of `suffix`. Two `Concatenate` are
  equal when their `prefix` and their `suffix` are.

`drop(untilOutputFrom:)` [dropUntil], `Publishers.DropUntilOutput` [DropUntilOutput]
- Drops the elements of the upstream until the second publisher produces an element. It requests
  a single element from the second publisher; after that element it cancels its subscription to
  the second publisher and lets the events of the upstream pass.
- After it received a subscription from the upstream it passes the requests of its subscriber on
  to the upstream; elements the upstream delivers before the second publisher produced one are
  dropped.
- Two `DropUntilOutput` are equal when `upstream` and `other` are.

`prefix(untilOutputFrom:)` [prefixUntil], `Publishers.PrefixUntilOutput` [PrefixUntilOutput]
- Republishes elements until the second publisher publishes an element; after that element the
  publisher finishes. `other` is the publisher whose first output ends it.

All types [First] ... [PrefixUntilOutput]
- `Output` is the output of the upstream (of `suffix` for `Concatenate`); `Failure` is the failure
  of the upstream (of `suffix` for `Concatenate`), and `Error` for the four `try` types.
- `upstream` is the publisher the elements come from.

Probes that record documented statements only:
`prop_First_upstream`, `prop_First_upstream_boundary`, `prop_First_upstream_subscribed_directly`,
  `prop_FirstWhere_upstream`, `prop_FirstWhere_upstream_boundary`,
  `prop_FirstWhere_upstream_subscribed_directly`, `prop_TryFirstWhere_upstream`,
  `prop_TryFirstWhere_upstream_boundary`, `prop_TryFirstWhere_upstream_subscribed_directly`,
  `prop_Last_upstream`, `prop_Last_upstream_boundary`, `prop_Last_upstream_subscribed_directly`,
  `prop_LastWhere_upstream`, `prop_LastWhere_upstream_boundary`,
  `prop_LastWhere_upstream_subscribed_directly`, `prop_TryLastWhere_upstream`,
  `prop_TryLastWhere_upstream_boundary`, `prop_TryLastWhere_upstream_subscribed_directly`,
  `prop_Drop_upstream`, `prop_Drop_upstream_boundary`, `prop_Drop_upstream_subscribed_directly`,
  `prop_Drop_count`, `prop_Drop_count_boundary`, `prop_Drop_count_from_init`,
  `prop_DropWhile_upstream`, `prop_DropWhile_upstream_boundary`,
  `prop_DropWhile_upstream_subscribed_directly`, `prop_TryDropWhile_upstream`,
  `prop_TryDropWhile_upstream_boundary`, `prop_TryDropWhile_upstream_subscribed_directly`,
  `prop_Output_upstream`, `prop_Output_upstream_boundary`,
  `prop_Output_upstream_subscribed_directly`, `prop_Output_range_from_init`,
  `prop_PrefixWhile_upstream`, `prop_PrefixWhile_upstream_boundary`,
  `prop_PrefixWhile_upstream_subscribed_directly`, `prop_TryPrefixWhile_upstream`,
  `prop_TryPrefixWhile_upstream_boundary`, `prop_TryPrefixWhile_upstream_subscribed_directly`,
  `prop_Concatenate_prefix`, `prop_Concatenate_prefix_subscribed_directly`,
  `prop_Concatenate_suffix`, `prop_Concatenate_suffix_subscribed_directly`,
  `prop_DropUntilOutput_upstream`, `prop_DropUntilOutput_upstream_boundary`,
  `prop_DropUntilOutput_upstream_subscribed_directly`, `prop_DropUntilOutput_other`,
  `prop_DropUntilOutput_other_boundary`, `prop_DropUntilOutput_other_subscribed_directly`,
  `prop_PrefixUntilOutput_upstream`, `prop_PrefixUntilOutput_upstream_boundary`,
  `prop_PrefixUntilOutput_upstream_subscribed_directly`, `prop_PrefixUntilOutput_other`,
  `prop_PrefixUntilOutput_other_boundary`, `prop_PrefixUntilOutput_other_subscribed_directly`,
  `first_equal_same`, `first_equal_different_upstream`, `first_equal_from_operator`,
  `last_equal_same`, `last_equal_different_upstream`, `last_equal_from_operator`,
  `drop_first_equal_same`, `drop_first_equal_different_upstream`,
  `drop_first_equal_different_count`, `drop_first_equal_from_operator`, `output_equal_same`,
  `output_equal_different_upstream`, `output_equal_different_range`, `concatenate_equal_same`,
  `concatenate_equal_different_prefix`, `concatenate_equal_different_suffix`,
  `concatenate_equal_from_operator`, `drop_until_output_equal_same`,
  `drop_until_output_equal_different_upstream`, `drop_until_output_equal_different_other`,
  `drop_until_output_equal_from_operator`.

## Unspecified: confirm with a probe

Most probes drive the operator from a publisher written in the probe, which logs under its label
(`upstream`, `other`, `prefix`, `suffix`) when it is subscribed to, what its subscription is asked
for, and what demand each element it sends hands back, and from a subscriber written in the probe,
which logs every call. The inputs are chosen so that the open answers differ in the log: a request
that is made at subscription, at the first request of the subscriber, or passed through shows as a
line of the publisher's subscription and its place before or after the subscriber's own lines,
which the probes that subscribe without a request record separately; a value that is delivered at
once, held until a request, or dropped shows in the record taken before the request and in the one
taken after; a call of a closure shows in the line it logs with its element; a cancellation shows
as a line of the subscription of the publisher that was cancelled; which of two publishers is
subscribed to first shows in the order of their lines. The upstream of the probes sends the
elements 1 to 5 whatever it was asked for, so that what an operator does with an element beyond
the demand is visible; the predicates change their answer at the third element, the counts are 2,
the index is 2, and the range is 1 up to 3, so that every operator has elements before and after
the point at which it changes what it does. Each item names the public probe whose golden settles
it; "and a holdout probe" marks the items whose probe has a sibling in the holdout.

The `<operator>_subject_two_sinks` probes attach two sinks to one publisher over a
`PassthroughSubject`. Which of the two sinks the subject serves first varies between runs of the
simulator, so these probes record nothing that depends on it (R65 of
`.claude/agents/nashi-probe-author.md`): each sink appends to a log of its own, recorded under its
own key (`first`, `second`); for the operators that take a closure, the lines the closure logs while
only the first sink is subscribed are recorded in order under a third key, and the lines logged once
both are subscribed are recorded sorted under a fourth.

The pages do not say that the process survives the following probes, and R64 of
`.claude/agents/nashi-probe-author.md` applies to any of them that ends the oracle host's process:
- the probes of a negative count and of the greatest bounds that still have a golden:
  `drop_first_count_negative_made`, `Drop_init_count_negative_made`,
  `output_at_int_max_minus_two_made`, `Output_init_upper_int_max_made`,
  `output_in_upper_int_max_made`. Each stops after the publisher was made and records what it
  holds. The probes of this kind that ended the process were discarded and are recorded under
  "Ended the process", with the probes that bound each case;
- `<operator>_closure_sends_element` and `<operator>_closure_finishes_upstream` of the eight
  operators that take a closure, in which the closure calls the logging publisher, which calls the
  operator again on the same thread before the closure has returned;
- the probes in which a publisher sends before it handed over a subscription or hands over a
  second one (`_late_subscription`, `_completion_before_subscription`,
  `_failure_before_subscription`, `_value_before_subscription`, `_second_subscription`,
  `_other_late_subscription`, `_other_value_before_subscription`, `_other_second_subscription`,
  `_suffix_late_subscription`), and those in which it sends after it completed
  (`_after_completion`, `_prefix_element_after_finish`, `_other_sends_twice`,
  `_other_fails_after_element`).

`append(_:)` and `prepend(_:)` with elements or with a sequence have a shorter battery than the
forms with a publisher, whose type they return; what that leaves out is under "Not probed". For
`prepend(_:)` with a publisher the upstream is the suffix side, so the probes of what is
subscribed first (`inner_*`, `subscription_identity`) look at the publisher given.

`Publisher.first()`
- What the upstream is handed back for each element, whether and when first() cancels the upstream,
  and in which order the values and the end reach the subscriber: `first_values` and a holdout
  probe.
- What a subscriber of first() receives when the upstream finishes without an element, and whether
  the upstream is cancelled then: `first_empty`.
- Whether first() passes a failure of the upstream on at once, what reaches the subscriber of the
  two elements sent before it, and what the upstream is handed back for an element it sends after
  the failure: `first_upstream_failure` and a holdout probe.
- Whether first() asks a publisher for anything before its subscriber requests, and what it passes
  on for a first request of 2, a second of 1, and an unlimited third: `first_demand_in_steps` and a
  holdout probe.
- What first() does with elements the upstream sends beyond the 2 its subscriber requested: which of
  them reach the subscriber, and what the upstream is handed back for each: `first_more_than_demand`
  and a holdout probe.
- What first() does with the demand of one its subscriber returns from receive(_:) for each value
  after a first request of one: whether the upstream is handed it back, is asked for it through its
  subscription, or neither: `first_returned_demand` and a holdout probe.
- What first() does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `first_end_without_demand` and a holdout probe.
- Whether first() passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `first_failure_without_demand` and a holdout probe.
- Whether first() passes cancel() on to the publishers it is subscribed to, and what it does with
  elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `first_cancel` and a holdout probe.
- What first() passes on for a cancel() that comes before any element, and whether elements and an
  end sent after it still run anything or reach the subscriber: `first_cancel_before_elements` and a
  holdout probe.
- What first() passes on for a second cancel() and for a request after cancel():
  `first_cancel_twice`.
- Whether first() passes a request and a cancel() on after its subscriber received the end:
  `first_request_after_result` and a holdout probe.
- What first() does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `first_after_completion` and a holdout probe.
- Whether a subscriber of first() receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `first_late_subscription`.
- What first() does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether first() then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `first_completion_before_subscription`.
- What first() does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether first() then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `first_failure_before_subscription`.
- What first() does with an element the upstream sends before it handed over a subscription: whether
  anything runs for it, whether it reaches the subscriber or counts, and what the upstream is handed
  back for it: `first_value_before_subscription`.
- What first() does with a second subscription the upstream hands over: whether it requests from it,
  cancels it, or ignores it: `first_second_subscription`.
- Whether the subscription a subscriber of first() receives is the one the upstream handed over, and
  its text: `first_subscription_identity`.
- Whether the subscription a subscriber of first() receives has a text, a mirror, and a playground
  description of its own: `first_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  first() receives: `first_subscription_mirror`.
- The playground description of the subscription a subscriber of first() receives:
  `first_subscription_playground`.
- Whether first() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `first_inner_identity`.
- Whether what first() subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `first_inner_describable`.
- The labels of the children and the display style of the mirror of what first() subscribes to the
  upstream: `first_inner_mirror`.
- The playground description of what first() subscribes to the upstream: `first_inner_playground`.
- Whether first() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `first_releases_on_cancel`.
- Whether first() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `first_releases_on_finish`.
- What the publisher first() returns holds, and whether anything runs or a publisher is subscribed
  to before a subscriber arrives: `first_stored`.
- What a subscriber of first() over a sequence publisher receives before it requests, after a demand
  of one, and after an unlimited one, and what has run each time: `first_sequence_demand`.
- What two sinks on one publisher made by first() over a PassthroughSubject receive when the second
  subscribes after two elements: whether each has a state of its own that starts when it subscribes:
  `first_subject_two_sinks`.

`Publisher.first(where:)`
- What the upstream is handed back for each element, whether and when first(where:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `first_where_values` and
  a holdout probe.
- What a subscriber of first(where:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `first_where_empty`.
- Whether first(where:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `first_where_upstream_failure` and a holdout probe.
- Whether first(where:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `first_where_demand_in_steps` and a holdout probe.
- What first(where:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `first_where_more_than_demand` and a holdout probe.
- What first(where:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `first_where_returned_demand` and a holdout probe.
- What first(where:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `first_where_end_without_demand` and a holdout probe.
- Whether first(where:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `first_where_failure_without_demand` and a holdout
  probe.
- Whether first(where:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `first_where_cancel` and a holdout probe.
- What first(where:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `first_where_cancel_before_elements` and a holdout probe.
- What first(where:) passes on for a second cancel() and for a request after cancel():
  `first_where_cancel_twice`.
- Whether first(where:) passes a request and a cancel() on after its subscriber received the end:
  `first_where_request_after_result` and a holdout probe.
- What first(where:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `first_where_after_completion` and a holdout probe.
- Whether a subscriber of first(where:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `first_where_late_subscription`.
- What first(where:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether first(where:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `first_where_completion_before_subscription`.
- What first(where:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether first(where:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `first_where_failure_before_subscription`.
- What first(where:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `first_where_value_before_subscription`.
- What first(where:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `first_where_second_subscription`.
- Whether the subscription a subscriber of first(where:) receives is the one the upstream handed
  over, and its text: `first_where_subscription_identity`.
- Whether the subscription a subscriber of first(where:) receives has a text, a mirror, and a
  playground description of its own: `first_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  first(where:) receives: `first_where_subscription_mirror`.
- The playground description of the subscription a subscriber of first(where:) receives:
  `first_where_subscription_playground`.
- Whether first(where:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `first_where_inner_identity`.
- Whether what first(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `first_where_inner_describable`.
- The labels of the children and the display style of the mirror of what first(where:) subscribes to
  the upstream: `first_where_inner_mirror`.
- The playground description of what first(where:) subscribes to the upstream:
  `first_where_inner_playground`.
- Whether first(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `first_where_releases_on_cancel`.
- Whether first(where:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `first_where_releases_on_finish`.
- What the publisher first(where:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `first_where_stored`.
- What a subscriber of first(where:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `first_where_sequence_demand`.
- What two sinks on one publisher made by first(where:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `first_where_subject_two_sinks`.
- What first(where:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `first_where_closure_sends_element` and a holdout probe.
- What first(where:) does when its closure, while it runs for an element, makes the upstream finish:
  what the subscriber receives for that element once the closure returns, how many ends it receives
  and in which order, and whether the upstream is cancelled after it finished:
  `first_where_closure_finishes_upstream`.

`Publisher.tryFirst(where:)`
- What the upstream is handed back for each element, whether and when tryFirst(where:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `try_first_where_values`
  and a holdout probe.
- What a subscriber of tryFirst(where:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `try_first_where_empty`.
- Whether tryFirst(where:) passes a failure of the upstream on at once, what reaches the subscriber
  of the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `try_first_where_upstream_failure` and a holdout probe.
- Whether tryFirst(where:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `try_first_where_demand_in_steps` and a holdout probe.
- What tryFirst(where:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `try_first_where_more_than_demand` and a holdout probe.
- What tryFirst(where:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `try_first_where_returned_demand` and a holdout probe.
- What tryFirst(where:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `try_first_where_end_without_demand` and a holdout probe.
- Whether tryFirst(where:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_first_where_failure_without_demand` and a
  holdout probe.
- Whether tryFirst(where:) passes cancel() on to the publishers it is subscribed to, and what it
  does with elements and an end the upstream sends afterwards: whether anything still runs or
  reaches the subscriber, and what the upstream is handed back: `try_first_where_cancel` and a
  holdout probe.
- What tryFirst(where:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `try_first_where_cancel_before_elements` and a holdout probe.
- What tryFirst(where:) passes on for a second cancel() and for a request after cancel():
  `try_first_where_cancel_twice`.
- Whether tryFirst(where:) passes a request and a cancel() on after its subscriber received the end:
  `try_first_where_request_after_result` and a holdout probe.
- What tryFirst(where:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `try_first_where_after_completion` and a holdout probe.
- Whether a subscriber of tryFirst(where:) receives a subscription before the upstream hands one
  over, and what the upstream is asked for once it does: `try_first_where_late_subscription`.
- What tryFirst(where:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  tryFirst(where:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_first_where_completion_before_subscription`.
- What tryFirst(where:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether
  tryFirst(where:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `try_first_where_failure_before_subscription`.
- What tryFirst(where:) does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it, whether it reaches the subscriber or counts, and what
  the upstream is handed back for it: `try_first_where_value_before_subscription`.
- What tryFirst(where:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `try_first_where_second_subscription`.
- Whether the subscription a subscriber of tryFirst(where:) receives is the one the upstream handed
  over, and its text: `try_first_where_subscription_identity`.
- Whether the subscription a subscriber of tryFirst(where:) receives has a text, a mirror, and a
  playground description of its own: `try_first_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryFirst(where:) receives: `try_first_where_subscription_mirror`.
- The playground description of the subscription a subscriber of tryFirst(where:) receives:
  `try_first_where_subscription_playground`.
- Whether tryFirst(where:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_first_where_inner_identity`.
- Whether what tryFirst(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_first_where_inner_describable`.
- The labels of the children and the display style of the mirror of what tryFirst(where:) subscribes
  to the upstream: `try_first_where_inner_mirror`.
- The playground description of what tryFirst(where:) subscribes to the upstream:
  `try_first_where_inner_playground`.
- Whether tryFirst(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_first_where_releases_on_cancel`.
- Whether tryFirst(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_first_where_releases_on_finish`.
- What the publisher tryFirst(where:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `try_first_where_stored`.
- What a subscriber of tryFirst(where:) over a sequence publisher receives before it requests, after
  a demand of one, and after an unlimited one, and what has run each time:
  `try_first_where_sequence_demand`.
- What two sinks on one publisher made by tryFirst(where:) over a PassthroughSubject receive when
  the second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `try_first_where_subject_two_sinks`.
- What tryFirst(where:) does when its closure, while it runs for one element, makes the upstream
  send another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `try_first_where_closure_sends_element` and a holdout probe.
- What tryFirst(where:) does when its closure, while it runs for an element, makes the upstream
  finish: what the subscriber receives for that element once the closure returns, how many ends it
  receives and in which order, and whether the upstream is cancelled after it finished:
  `try_first_where_closure_finishes_upstream`.
- Whether the subscriber of tryFirst(where:) receives the error thrown as its failure, whether the
  upstream is cancelled, what the upstream is handed back for the element whose closure threw, and
  whether the closure still runs for the elements after it: `try_first_where_throws` and a holdout
  probe.
- What tryFirst(where:) does when its closure throws although its subscriber requested nothing:
  whether the failure is delivered at once or held until a request, and whether the upstream is
  cancelled: `try_first_where_throws_without_demand`.
- What tryFirst(where:) passes upstream for a request and a cancel() after its closure threw:
  `try_first_where_throws_then_request`.
- Whether tryFirst(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_first_where_upstream_error_identity`.
- Whether the closure of tryFirst(where:) still runs, and can still fail the publisher, for the
  fourth element, which arrives after the element that decided what tryFirst(where:) does with the
  rest: `try_first_where_throws_after_decided`.

`Publisher.last()`
- What the upstream is handed back for each element, whether and when last() cancels the upstream,
  and in which order the values and the end reach the subscriber: `last_values` and a holdout probe.
- What a subscriber of last() receives when the upstream finishes without an element, and whether
  the upstream is cancelled then: `last_empty`.
- Whether last() passes a failure of the upstream on at once, what reaches the subscriber of the two
  elements sent before it, and what the upstream is handed back for an element it sends after the
  failure: `last_upstream_failure` and a holdout probe.
- Whether last() asks a publisher for anything before its subscriber requests, and what it passes on
  for a first request of 2, a second of 1, and an unlimited third: `last_demand_in_steps` and a
  holdout probe.
- What last() does with elements the upstream sends beyond the 2 its subscriber requested: which of
  them reach the subscriber, and what the upstream is handed back for each: `last_more_than_demand`
  and a holdout probe.
- What last() does with the demand of one its subscriber returns from receive(_:) for each value
  after a first request of one: whether the upstream is handed it back, is asked for it through its
  subscription, or neither: `last_returned_demand` and a holdout probe.
- What last() does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `last_end_without_demand` and a holdout probe.
- Whether last() passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `last_failure_without_demand` and a holdout probe.
- Whether last() passes cancel() on to the publishers it is subscribed to, and what it does with
  elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `last_cancel` and a holdout probe.
- What last() passes on for a cancel() that comes before any element, and whether elements and an
  end sent after it still run anything or reach the subscriber: `last_cancel_before_elements` and a
  holdout probe.
- What last() passes on for a second cancel() and for a request after cancel(): `last_cancel_twice`.
- Whether last() passes a request and a cancel() on after its subscriber received the end:
  `last_request_after_result` and a holdout probe.
- What last() does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `last_after_completion` and a holdout probe.
- Whether a subscriber of last() receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `last_late_subscription`.
- What last() does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether last() then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `last_completion_before_subscription`.
- What last() does with a failure the upstream sends before it handed over a subscription: whether
  the failure reaches the subscriber then, is held, or is dropped, and whether last() then requests
  from the subscription handed over afterwards, cancels it, or ignores it, and still takes an
  element and an end from the upstream: `last_failure_before_subscription`.
- What last() does with an element the upstream sends before it handed over a subscription: whether
  anything runs for it, whether it reaches the subscriber or counts, and what the upstream is handed
  back for it: `last_value_before_subscription`.
- What last() does with a second subscription the upstream hands over: whether it requests from it,
  cancels it, or ignores it: `last_second_subscription`.
- Whether the subscription a subscriber of last() receives is the one the upstream handed over, and
  its text: `last_subscription_identity`.
- Whether the subscription a subscriber of last() receives has a text, a mirror, and a playground
  description of its own: `last_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  last() receives: `last_subscription_mirror`.
- The playground description of the subscription a subscriber of last() receives:
  `last_subscription_playground`.
- Whether last() subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `last_inner_identity`.
- Whether what last() subscribes to the upstream has a text, a mirror, and a playground description,
  and is a subscription: `last_inner_describable`.
- The labels of the children and the display style of the mirror of what last() subscribes to the
  upstream: `last_inner_mirror`.
- The playground description of what last() subscribes to the upstream: `last_inner_playground`.
- Whether last() lets go of its subscriber on cancel(), while the upstream and the subscription are
  still referred to: `last_releases_on_cancel`.
- Whether last() lets go of its subscriber when the upstream finishes, while the upstream and the
  subscription are still referred to: `last_releases_on_finish`.
- What the publisher last() returns holds, and whether anything runs or a publisher is subscribed to
  before a subscriber arrives: `last_stored`.
- What a subscriber of last() over a sequence publisher receives before it requests, after a demand
  of one, and after an unlimited one, and what has run each time: `last_sequence_demand`.
- What two sinks on one publisher made by last() over a PassthroughSubject receive when the second
  subscribes after two elements: whether each has a state of its own that starts when it subscribes:
  `last_subject_two_sinks`.

`Publisher.last(where:)`
- What the upstream is handed back for each element, whether and when last(where:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `last_where_values` and
  a holdout probe.
- What a subscriber of last(where:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `last_where_empty`.
- Whether last(where:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `last_where_upstream_failure` and a holdout probe.
- Whether last(where:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `last_where_demand_in_steps` and a holdout probe.
- What last(where:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `last_where_more_than_demand` and a holdout probe.
- What last(where:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `last_where_returned_demand` and a holdout probe.
- What last(where:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `last_where_end_without_demand` and a holdout probe.
- Whether last(where:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `last_where_failure_without_demand` and a holdout probe.
- Whether last(where:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `last_where_cancel` and a holdout probe.
- What last(where:) passes on for a cancel() that comes before any element, and whether elements and
  an end sent after it still run anything or reach the subscriber:
  `last_where_cancel_before_elements` and a holdout probe.
- What last(where:) passes on for a second cancel() and for a request after cancel():
  `last_where_cancel_twice`.
- Whether last(where:) passes a request and a cancel() on after its subscriber received the end:
  `last_where_request_after_result` and a holdout probe.
- What last(where:) does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `last_where_after_completion` and a holdout probe.
- Whether a subscriber of last(where:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `last_where_late_subscription`.
- What last(where:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether last(where:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `last_where_completion_before_subscription`.
- What last(where:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether last(where:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `last_where_failure_before_subscription`.
- What last(where:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `last_where_value_before_subscription`.
- What last(where:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `last_where_second_subscription`.
- Whether the subscription a subscriber of last(where:) receives is the one the upstream handed
  over, and its text: `last_where_subscription_identity`.
- Whether the subscription a subscriber of last(where:) receives has a text, a mirror, and a
  playground description of its own: `last_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  last(where:) receives: `last_where_subscription_mirror`.
- The playground description of the subscription a subscriber of last(where:) receives:
  `last_where_subscription_playground`.
- Whether last(where:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `last_where_inner_identity`.
- Whether what last(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `last_where_inner_describable`.
- The labels of the children and the display style of the mirror of what last(where:) subscribes to
  the upstream: `last_where_inner_mirror`.
- The playground description of what last(where:) subscribes to the upstream:
  `last_where_inner_playground`.
- Whether last(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `last_where_releases_on_cancel`.
- Whether last(where:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `last_where_releases_on_finish`.
- What the publisher last(where:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `last_where_stored`.
- What a subscriber of last(where:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `last_where_sequence_demand`.
- What two sinks on one publisher made by last(where:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `last_where_subject_two_sinks`.
- What last(where:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `last_where_closure_sends_element` and a holdout probe.
- What last(where:) does when its closure, while it runs for an element, makes the upstream finish:
  what the subscriber receives for that element once the closure returns, how many ends it receives
  and in which order, and whether the upstream is cancelled after it finished:
  `last_where_closure_finishes_upstream`.

`Publisher.tryLast(where:)`
- What the upstream is handed back for each element, whether and when tryLast(where:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `try_last_where_values`
  and a holdout probe.
- What a subscriber of tryLast(where:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `try_last_where_empty`.
- Whether tryLast(where:) passes a failure of the upstream on at once, what reaches the subscriber
  of the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `try_last_where_upstream_failure` and a holdout probe.
- Whether tryLast(where:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `try_last_where_demand_in_steps` and a holdout probe.
- What tryLast(where:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `try_last_where_more_than_demand` and a holdout probe.
- What tryLast(where:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `try_last_where_returned_demand` and a holdout probe.
- What tryLast(where:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `try_last_where_end_without_demand` and a holdout probe.
- Whether tryLast(where:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_last_where_failure_without_demand` and a
  holdout probe.
- Whether tryLast(where:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `try_last_where_cancel` and a holdout probe.
- What tryLast(where:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `try_last_where_cancel_before_elements` and a holdout probe.
- What tryLast(where:) passes on for a second cancel() and for a request after cancel():
  `try_last_where_cancel_twice`.
- Whether tryLast(where:) passes a request and a cancel() on after its subscriber received the end:
  `try_last_where_request_after_result` and a holdout probe.
- What tryLast(where:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `try_last_where_after_completion` and a holdout probe.
- Whether a subscriber of tryLast(where:) receives a subscription before the upstream hands one
  over, and what the upstream is asked for once it does: `try_last_where_late_subscription`.
- What tryLast(where:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  tryLast(where:) then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `try_last_where_completion_before_subscription`.
- What tryLast(where:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether
  tryLast(where:) then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `try_last_where_failure_before_subscription`.
- What tryLast(where:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `try_last_where_value_before_subscription`.
- What tryLast(where:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `try_last_where_second_subscription`.
- Whether the subscription a subscriber of tryLast(where:) receives is the one the upstream handed
  over, and its text: `try_last_where_subscription_identity`.
- Whether the subscription a subscriber of tryLast(where:) receives has a text, a mirror, and a
  playground description of its own: `try_last_where_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryLast(where:) receives: `try_last_where_subscription_mirror`.
- The playground description of the subscription a subscriber of tryLast(where:) receives:
  `try_last_where_subscription_playground`.
- Whether tryLast(where:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_last_where_inner_identity`.
- Whether what tryLast(where:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_last_where_inner_describable`.
- The labels of the children and the display style of the mirror of what tryLast(where:) subscribes
  to the upstream: `try_last_where_inner_mirror`.
- The playground description of what tryLast(where:) subscribes to the upstream:
  `try_last_where_inner_playground`.
- Whether tryLast(where:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_last_where_releases_on_cancel`.
- Whether tryLast(where:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_last_where_releases_on_finish`.
- What the publisher tryLast(where:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `try_last_where_stored`.
- What a subscriber of tryLast(where:) over a sequence publisher receives before it requests, after
  a demand of one, and after an unlimited one, and what has run each time:
  `try_last_where_sequence_demand`.
- What two sinks on one publisher made by tryLast(where:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `try_last_where_subject_two_sinks`.
- What tryLast(where:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `try_last_where_closure_sends_element` and a holdout probe.
- What tryLast(where:) does when its closure, while it runs for an element, makes the upstream
  finish: what the subscriber receives for that element once the closure returns, how many ends it
  receives and in which order, and whether the upstream is cancelled after it finished:
  `try_last_where_closure_finishes_upstream`.
- Whether the subscriber of tryLast(where:) receives the error thrown as its failure, whether the
  upstream is cancelled, what the upstream is handed back for the element whose closure threw, and
  whether the closure still runs for the elements after it: `try_last_where_throws` and a holdout
  probe.
- What tryLast(where:) does when its closure throws although its subscriber requested nothing:
  whether the failure is delivered at once or held until a request, and whether the upstream is
  cancelled: `try_last_where_throws_without_demand`.
- What tryLast(where:) passes upstream for a request and a cancel() after its closure threw:
  `try_last_where_throws_then_request`.
- Whether tryLast(where:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_last_where_upstream_error_identity`.

`Publisher.dropFirst(_:)`
- What the upstream is handed back for each element, whether and when dropFirst(_:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `drop_first_values` and
  a holdout probe.
- What a subscriber of dropFirst(_:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `drop_first_empty`.
- Whether dropFirst(_:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `drop_first_upstream_failure` and a holdout probe.
- Whether dropFirst(_:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `drop_first_demand_in_steps` and a holdout probe.
- What dropFirst(_:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `drop_first_more_than_demand` and a holdout probe.
- What dropFirst(_:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `drop_first_returned_demand` and a holdout probe.
- What dropFirst(_:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `drop_first_end_without_demand` and a holdout probe.
- Whether dropFirst(_:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `drop_first_failure_without_demand` and a holdout
  probe.
- Whether dropFirst(_:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `drop_first_cancel` and a holdout probe.
- What dropFirst(_:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `drop_first_cancel_before_elements` and a holdout probe.
- What dropFirst(_:) passes on for a second cancel() and for a request after cancel():
  `drop_first_cancel_twice`.
- Whether dropFirst(_:) passes a request and a cancel() on after its subscriber received the end:
  `drop_first_request_after_result` and a holdout probe.
- What dropFirst(_:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `drop_first_after_completion` and a holdout probe.
- Whether a subscriber of dropFirst(_:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `drop_first_late_subscription`.
- What dropFirst(_:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether dropFirst(_:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `drop_first_completion_before_subscription`.
- What dropFirst(_:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether dropFirst(_:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `drop_first_failure_before_subscription`.
- What dropFirst(_:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `drop_first_value_before_subscription`.
- What dropFirst(_:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `drop_first_second_subscription`.
- Whether the subscription a subscriber of dropFirst(_:) receives is the one the upstream handed
  over, and its text: `drop_first_subscription_identity`.
- Whether the subscription a subscriber of dropFirst(_:) receives has a text, a mirror, and a
  playground description of its own: `drop_first_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  dropFirst(_:) receives: `drop_first_subscription_mirror`.
- The playground description of the subscription a subscriber of dropFirst(_:) receives:
  `drop_first_subscription_playground`.
- Whether dropFirst(_:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `drop_first_inner_identity`.
- Whether what dropFirst(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `drop_first_inner_describable`.
- The labels of the children and the display style of the mirror of what dropFirst(_:) subscribes to
  the upstream: `drop_first_inner_mirror`.
- The playground description of what dropFirst(_:) subscribes to the upstream:
  `drop_first_inner_playground`.
- Whether dropFirst(_:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `drop_first_releases_on_cancel`.
- Whether dropFirst(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `drop_first_releases_on_finish`.
- What the publisher dropFirst(_:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `drop_first_stored`.
- What a subscriber of dropFirst(_:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `drop_first_sequence_demand`.
- What two sinks on one publisher made by dropFirst(_:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `drop_first_subject_two_sinks`.
- What the upstream is handed back for the element omitted: `drop_first_default`.
- What dropFirst(_:) does with a count of zero: whether every element reaches the subscriber and
  what the upstream is asked for and handed back: `drop_first_count_zero`.
- What a subscriber of dropFirst(_:) receives when the upstream finishes before it sent as many
  elements as the count: `drop_first_count_beyond`.
- Whether dropFirst(_:) returns a publisher for a negative count, and the count that publisher
  holds: `drop_first_count_negative_made`.

`Publisher.drop(while:)`
- What the upstream is handed back for each element, whether and when drop(while:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `drop_while_values` and
  a holdout probe.
- What a subscriber of drop(while:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `drop_while_empty`.
- Whether drop(while:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `drop_while_upstream_failure` and a holdout probe.
- Whether drop(while:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `drop_while_demand_in_steps` and a holdout probe.
- What drop(while:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `drop_while_more_than_demand` and a holdout probe.
- What drop(while:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `drop_while_returned_demand` and a holdout probe.
- What drop(while:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `drop_while_end_without_demand` and a holdout probe.
- Whether drop(while:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `drop_while_failure_without_demand` and a holdout probe.
- Whether drop(while:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `drop_while_cancel` and a holdout probe.
- What drop(while:) passes on for a cancel() that comes before any element, and whether elements and
  an end sent after it still run anything or reach the subscriber:
  `drop_while_cancel_before_elements` and a holdout probe.
- What drop(while:) passes on for a second cancel() and for a request after cancel():
  `drop_while_cancel_twice`.
- Whether drop(while:) passes a request and a cancel() on after its subscriber received the end:
  `drop_while_request_after_result` and a holdout probe.
- What drop(while:) does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `drop_while_after_completion` and a holdout probe.
- Whether a subscriber of drop(while:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `drop_while_late_subscription`.
- What drop(while:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether drop(while:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `drop_while_completion_before_subscription`.
- What drop(while:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether drop(while:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `drop_while_failure_before_subscription`.
- What drop(while:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `drop_while_value_before_subscription`.
- What drop(while:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `drop_while_second_subscription`.
- Whether the subscription a subscriber of drop(while:) receives is the one the upstream handed
  over, and its text: `drop_while_subscription_identity`.
- Whether the subscription a subscriber of drop(while:) receives has a text, a mirror, and a
  playground description of its own: `drop_while_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  drop(while:) receives: `drop_while_subscription_mirror`.
- The playground description of the subscription a subscriber of drop(while:) receives:
  `drop_while_subscription_playground`.
- Whether drop(while:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `drop_while_inner_identity`.
- Whether what drop(while:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `drop_while_inner_describable`.
- The labels of the children and the display style of the mirror of what drop(while:) subscribes to
  the upstream: `drop_while_inner_mirror`.
- The playground description of what drop(while:) subscribes to the upstream:
  `drop_while_inner_playground`.
- Whether drop(while:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `drop_while_releases_on_cancel`.
- Whether drop(while:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `drop_while_releases_on_finish`.
- What the publisher drop(while:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `drop_while_stored`.
- What a subscriber of drop(while:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `drop_while_sequence_demand`.
- What two sinks on one publisher made by drop(while:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `drop_while_subject_two_sinks`.
- What drop(while:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `drop_while_closure_sends_element` and a holdout probe.
- What drop(while:) does when its closure, while it runs for an element, makes the upstream finish:
  what the subscriber receives for that element once the closure returns, how many ends it receives
  and in which order, and whether the upstream is cancelled after it finished:
  `drop_while_closure_finishes_upstream`.

`Publisher.tryDrop(while:)`
- What the upstream is handed back for each element, whether and when tryDrop(while:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `try_drop_while_values`
  and a holdout probe.
- What a subscriber of tryDrop(while:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `try_drop_while_empty`.
- Whether tryDrop(while:) passes a failure of the upstream on at once, what reaches the subscriber
  of the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `try_drop_while_upstream_failure` and a holdout probe.
- Whether tryDrop(while:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `try_drop_while_demand_in_steps` and a holdout probe.
- What tryDrop(while:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `try_drop_while_more_than_demand` and a holdout probe.
- What tryDrop(while:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `try_drop_while_returned_demand` and a holdout probe.
- What tryDrop(while:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `try_drop_while_end_without_demand` and a holdout probe.
- Whether tryDrop(while:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_drop_while_failure_without_demand` and a
  holdout probe.
- Whether tryDrop(while:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `try_drop_while_cancel` and a holdout probe.
- What tryDrop(while:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `try_drop_while_cancel_before_elements` and a holdout probe.
- What tryDrop(while:) passes on for a second cancel() and for a request after cancel():
  `try_drop_while_cancel_twice`.
- Whether tryDrop(while:) passes a request and a cancel() on after its subscriber received the end:
  `try_drop_while_request_after_result` and a holdout probe.
- What tryDrop(while:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `try_drop_while_after_completion` and a holdout probe.
- Whether a subscriber of tryDrop(while:) receives a subscription before the upstream hands one
  over, and what the upstream is asked for once it does: `try_drop_while_late_subscription`.
- What tryDrop(while:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  tryDrop(while:) then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `try_drop_while_completion_before_subscription`.
- What tryDrop(while:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether
  tryDrop(while:) then requests from the subscription handed over afterwards, cancels it, or ignores
  it, and still takes an element and an end from the upstream:
  `try_drop_while_failure_before_subscription`.
- What tryDrop(while:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `try_drop_while_value_before_subscription`.
- What tryDrop(while:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `try_drop_while_second_subscription`.
- Whether the subscription a subscriber of tryDrop(while:) receives is the one the upstream handed
  over, and its text: `try_drop_while_subscription_identity`.
- Whether the subscription a subscriber of tryDrop(while:) receives has a text, a mirror, and a
  playground description of its own: `try_drop_while_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryDrop(while:) receives: `try_drop_while_subscription_mirror`.
- The playground description of the subscription a subscriber of tryDrop(while:) receives:
  `try_drop_while_subscription_playground`.
- Whether tryDrop(while:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_drop_while_inner_identity`.
- Whether what tryDrop(while:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_drop_while_inner_describable`.
- The labels of the children and the display style of the mirror of what tryDrop(while:) subscribes
  to the upstream: `try_drop_while_inner_mirror`.
- The playground description of what tryDrop(while:) subscribes to the upstream:
  `try_drop_while_inner_playground`.
- Whether tryDrop(while:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_drop_while_releases_on_cancel`.
- Whether tryDrop(while:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_drop_while_releases_on_finish`.
- What the publisher tryDrop(while:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `try_drop_while_stored`.
- What a subscriber of tryDrop(while:) over a sequence publisher receives before it requests, after
  a demand of one, and after an unlimited one, and what has run each time:
  `try_drop_while_sequence_demand`.
- What two sinks on one publisher made by tryDrop(while:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `try_drop_while_subject_two_sinks`.
- What tryDrop(while:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `try_drop_while_closure_sends_element` and a holdout probe.
- What tryDrop(while:) does when its closure, while it runs for an element, makes the upstream
  finish: what the subscriber receives for that element once the closure returns, how many ends it
  receives and in which order, and whether the upstream is cancelled after it finished:
  `try_drop_while_closure_finishes_upstream`.
- Whether the subscriber of tryDrop(while:) receives the error thrown as its failure, whether the
  upstream is cancelled, what the upstream is handed back for the element whose closure threw, and
  whether the closure still runs for the elements after it: `try_drop_while_throws` and a holdout
  probe.
- What tryDrop(while:) does when its closure throws although its subscriber requested nothing:
  whether the failure is delivered at once or held until a request, and whether the upstream is
  cancelled: `try_drop_while_throws_without_demand`.
- What tryDrop(while:) passes upstream for a request and a cancel() after its closure threw:
  `try_drop_while_throws_then_request`.
- Whether tryDrop(while:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_drop_while_upstream_error_identity`.
- Whether the closure of tryDrop(while:) still runs, and can still fail the publisher, for the
  fourth element, which arrives after the element that decided what tryDrop(while:) does with the
  rest: `try_drop_while_throws_after_decided`.

`Publisher.prefix(_:)`
- What the upstream is handed back for each element, whether and when prefix(_:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `prefix_values` and a
  holdout probe.
- What a subscriber of prefix(_:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `prefix_empty`.
- Whether prefix(_:) passes a failure of the upstream on at once, what reaches the subscriber of the
  two elements sent before it, and what the upstream is handed back for an element it sends after
  the failure: `prefix_upstream_failure` and a holdout probe.
- Whether prefix(_:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `prefix_demand_in_steps` and a holdout probe.
- What prefix(_:) does with elements the upstream sends beyond the 2 its subscriber requested: which
  of them reach the subscriber, and what the upstream is handed back for each:
  `prefix_more_than_demand` and a holdout probe.
- What prefix(_:) does with the demand of one its subscriber returns from receive(_:) for each value
  after a first request of one: whether the upstream is handed it back, is asked for it through its
  subscription, or neither: `prefix_returned_demand` and a holdout probe.
- What prefix(_:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `prefix_end_without_demand` and a holdout probe.
- Whether prefix(_:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `prefix_failure_without_demand` and a holdout probe.
- Whether prefix(_:) passes cancel() on to the publishers it is subscribed to, and what it does with
  elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `prefix_cancel` and a holdout probe.
- What prefix(_:) passes on for a cancel() that comes before any element, and whether elements and
  an end sent after it still run anything or reach the subscriber: `prefix_cancel_before_elements`
  and a holdout probe.
- What prefix(_:) passes on for a second cancel() and for a request after cancel():
  `prefix_cancel_twice`.
- Whether prefix(_:) passes a request and a cancel() on after its subscriber received the end:
  `prefix_request_after_result` and a holdout probe.
- What prefix(_:) does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `prefix_after_completion` and a holdout probe.
- Whether a subscriber of prefix(_:) receives a subscription before the upstream hands one over, and
  what the upstream is asked for once it does: `prefix_late_subscription`.
- What prefix(_:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether prefix(_:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `prefix_completion_before_subscription`.
- What prefix(_:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether prefix(_:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `prefix_failure_before_subscription`.
- What prefix(_:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `prefix_value_before_subscription`.
- What prefix(_:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `prefix_second_subscription`.
- Whether the subscription a subscriber of prefix(_:) receives is the one the upstream handed over,
  and its text: `prefix_subscription_identity`.
- Whether the subscription a subscriber of prefix(_:) receives has a text, a mirror, and a
  playground description of its own: `prefix_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  prefix(_:) receives: `prefix_subscription_mirror`.
- The playground description of the subscription a subscriber of prefix(_:) receives:
  `prefix_subscription_playground`.
- Whether prefix(_:) subscribes the downstream subscriber itself to the upstream or an object of its
  own, and the text of what it subscribes: `prefix_inner_identity`.
- Whether what prefix(_:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `prefix_inner_describable`.
- The labels of the children and the display style of the mirror of what prefix(_:) subscribes to
  the upstream: `prefix_inner_mirror`.
- The playground description of what prefix(_:) subscribes to the upstream:
  `prefix_inner_playground`.
- Whether prefix(_:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `prefix_releases_on_cancel`.
- Whether prefix(_:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `prefix_releases_on_finish`.
- What the publisher prefix(_:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `prefix_stored`.
- What a subscriber of prefix(_:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time: `prefix_sequence_demand`.
- What two sinks on one publisher made by prefix(_:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `prefix_subject_two_sinks`.
- What prefix(_:) does with a count of zero: whether it subscribes to the upstream, and whether its
  subscriber receives the end at subscription, at its first request, or when the first element
  arrives: `prefix_zero`.
- What prefix(_:) with a count of one hands back to the upstream for the one element it republishes,
  and whether the end follows before the upstream is handed anything back: `prefix_one`.
- What a subscriber of prefix(_:) receives when the upstream finishes before it sent as many
  elements as the count: `prefix_beyond`.

`Publisher.prefix(while:)`
- What the upstream is handed back for each element, whether and when prefix(while:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `prefix_while_values`
  and a holdout probe.
- What a subscriber of prefix(while:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `prefix_while_empty`.
- Whether prefix(while:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `prefix_while_upstream_failure` and a holdout probe.
- Whether prefix(while:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `prefix_while_demand_in_steps` and a holdout probe.
- What prefix(while:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `prefix_while_more_than_demand` and a holdout probe.
- What prefix(while:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `prefix_while_returned_demand` and a holdout probe.
- What prefix(while:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `prefix_while_end_without_demand` and a holdout probe.
- Whether prefix(while:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `prefix_while_failure_without_demand` and a
  holdout probe.
- Whether prefix(while:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `prefix_while_cancel` and a holdout probe.
- What prefix(while:) passes on for a cancel() that comes before any element, and whether elements
  and an end sent after it still run anything or reach the subscriber:
  `prefix_while_cancel_before_elements` and a holdout probe.
- What prefix(while:) passes on for a second cancel() and for a request after cancel():
  `prefix_while_cancel_twice`.
- Whether prefix(while:) passes a request and a cancel() on after its subscriber received the end:
  `prefix_while_request_after_result` and a holdout probe.
- What prefix(while:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `prefix_while_after_completion` and a holdout probe.
- Whether a subscriber of prefix(while:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `prefix_while_late_subscription`.
- What prefix(while:) does with a normal end the upstream sends as its first event after it handed
  over its subscription late: whether the end reaches the subscriber and whether the upstream is
  cancelled: `prefix_while_end_after_late_subscription`.
- What prefix(while:) does with a failure the upstream sends as its first event after it handed
  over its subscription late: whether the failure reaches the subscriber and whether the upstream
  is cancelled: `prefix_while_failure_after_late_subscription`.
- What prefix(while:) does with a second subscription the upstream hands over: whether it requests
  from it, cancels it, or ignores it: `prefix_while_second_subscription`.
- Whether the subscription a subscriber of prefix(while:) receives is the one the upstream handed
  over, and its text: `prefix_while_subscription_identity`.
- Whether the subscription a subscriber of prefix(while:) receives has a text, a mirror, and a
  playground description of its own: `prefix_while_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  prefix(while:) receives: `prefix_while_subscription_mirror`.
- The playground description of the subscription a subscriber of prefix(while:) receives:
  `prefix_while_subscription_playground`.
- Whether prefix(while:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `prefix_while_inner_identity`.
- Whether what prefix(while:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `prefix_while_inner_describable`.
- The labels of the children and the display style of the mirror of what prefix(while:) subscribes
  to the upstream: `prefix_while_inner_mirror`.
- The playground description of what prefix(while:) subscribes to the upstream:
  `prefix_while_inner_playground`.
- Whether prefix(while:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `prefix_while_releases_on_cancel`.
- Whether prefix(while:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `prefix_while_releases_on_finish`.
- What the publisher prefix(while:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `prefix_while_stored`.
- What a subscriber of prefix(while:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `prefix_while_sequence_demand`.
- What two sinks on one publisher made by prefix(while:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `prefix_while_subject_two_sinks`.
- What prefix(while:) does when its closure, while it runs for one element, makes the upstream send
  another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `prefix_while_closure_sends_element` and a holdout probe.
- What prefix(while:) does when its closure, while it runs for an element, makes the upstream
  finish: what the subscriber receives for that element once the closure returns, how many ends it
  receives and in which order, and whether the upstream is cancelled after it finished:
  `prefix_while_closure_finishes_upstream`.

`Publisher.tryPrefix(while:)`
- What the upstream is handed back for each element, whether and when tryPrefix(while:) cancels the
  upstream, and in which order the values and the end reach the subscriber:
  `try_prefix_while_values` and a holdout probe.
- What a subscriber of tryPrefix(while:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `try_prefix_while_empty`.
- Whether tryPrefix(while:) passes a failure of the upstream on at once, what reaches the subscriber
  of the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `try_prefix_while_upstream_failure` and a holdout probe.
- Whether tryPrefix(while:) asks a publisher for anything before its subscriber requests, and what
  it passes on for a first request of 2, a second of 1, and an unlimited third:
  `try_prefix_while_demand_in_steps` and a holdout probe.
- What tryPrefix(while:) does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `try_prefix_while_more_than_demand` and a holdout probe.
- What tryPrefix(while:) does with the demand of one its subscriber returns from receive(_:) for
  each value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `try_prefix_while_returned_demand` and a holdout probe.
- What tryPrefix(while:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `try_prefix_while_end_without_demand` and a holdout probe.
- Whether tryPrefix(while:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `try_prefix_while_failure_without_demand` and a
  holdout probe.
- Whether tryPrefix(while:) passes cancel() on to the publishers it is subscribed to, and what it
  does with elements and an end the upstream sends afterwards: whether anything still runs or
  reaches the subscriber, and what the upstream is handed back: `try_prefix_while_cancel` and a
  holdout probe.
- What tryPrefix(while:) passes on for a cancel() that comes before any element, and whether
  elements and an end sent after it still run anything or reach the subscriber:
  `try_prefix_while_cancel_before_elements` and a holdout probe.
- What tryPrefix(while:) passes on for a second cancel() and for a request after cancel():
  `try_prefix_while_cancel_twice`.
- Whether tryPrefix(while:) passes a request and a cancel() on after its subscriber received the
  end: `try_prefix_while_request_after_result` and a holdout probe.
- What tryPrefix(while:) does with an element and a failure the upstream sends after it finished:
  whether anything runs for the element, what the upstream is handed back, and whether anything more
  reaches the subscriber: `try_prefix_while_after_completion` and a holdout probe.
- Whether a subscriber of tryPrefix(while:) receives a subscription before the upstream hands one
  over, and what the upstream is asked for once it does: `try_prefix_while_late_subscription`.
- What tryPrefix(while:) does with a normal end the upstream sends as its first event after it
  handed over its subscription late: whether the end reaches the subscriber and whether the
  upstream is cancelled: `try_prefix_while_end_after_late_subscription`.
- What tryPrefix(while:) does with a failure the upstream sends as its first event after it handed
  over its subscription late: whether the failure reaches the subscriber, in which form, and
  whether the upstream is cancelled: `try_prefix_while_failure_after_late_subscription`.
- What tryPrefix(while:) does with a second subscription the upstream hands over: whether it
  requests from it, cancels it, or ignores it: `try_prefix_while_second_subscription`.
- Whether the subscription a subscriber of tryPrefix(while:) receives is the one the upstream handed
  over, and its text: `try_prefix_while_subscription_identity`.
- Whether the subscription a subscriber of tryPrefix(while:) receives has a text, a mirror, and a
  playground description of its own: `try_prefix_while_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  tryPrefix(while:) receives: `try_prefix_while_subscription_mirror`.
- The playground description of the subscription a subscriber of tryPrefix(while:) receives:
  `try_prefix_while_subscription_playground`.
- Whether tryPrefix(while:) subscribes the downstream subscriber itself to the upstream or an object
  of its own, and the text of what it subscribes: `try_prefix_while_inner_identity`.
- Whether what tryPrefix(while:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `try_prefix_while_inner_describable`.
- The labels of the children and the display style of the mirror of what tryPrefix(while:)
  subscribes to the upstream: `try_prefix_while_inner_mirror`.
- The playground description of what tryPrefix(while:) subscribes to the upstream:
  `try_prefix_while_inner_playground`.
- Whether tryPrefix(while:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `try_prefix_while_releases_on_cancel`.
- Whether tryPrefix(while:) lets go of its subscriber when the upstream finishes, while the upstream
  and the subscription are still referred to: `try_prefix_while_releases_on_finish`.
- What the publisher tryPrefix(while:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `try_prefix_while_stored`.
- What a subscriber of tryPrefix(while:) over a sequence publisher receives before it requests,
  after a demand of one, and after an unlimited one, and what has run each time:
  `try_prefix_while_sequence_demand`.
- What two sinks on one publisher made by tryPrefix(while:) over a PassthroughSubject receive when
  the second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `try_prefix_while_subject_two_sinks`.
- What tryPrefix(while:) does when its closure, while it runs for one element, makes the upstream
  send another: whether the closure runs for the inner element at once, in which order the two take
  effect, what the subscriber receives, and what the upstream is handed back for each of the two:
  `try_prefix_while_closure_sends_element` and a holdout probe.
- What tryPrefix(while:) does when its closure, while it runs for an element, makes the upstream
  finish: what the subscriber receives for that element once the closure returns, how many ends it
  receives and in which order, and whether the upstream is cancelled after it finished:
  `try_prefix_while_closure_finishes_upstream`.
- Whether the subscriber of tryPrefix(while:) receives the error thrown as its failure, whether the
  upstream is cancelled, what the upstream is handed back for the element whose closure threw, and
  whether the closure still runs for the elements after it: `try_prefix_while_throws` and a holdout
  probe.
- What tryPrefix(while:) does when its closure throws although its subscriber requested nothing:
  whether the failure is delivered at once or held until a request, and whether the upstream is
  cancelled: `try_prefix_while_throws_without_demand`.
- What tryPrefix(while:) passes upstream for a request and a cancel() after its closure threw:
  `try_prefix_while_throws_then_request`.
- Whether tryPrefix(while:) passes a failure of the upstream on unchanged, as an error of the same
  type and value: `try_prefix_while_upstream_error_identity`.
- Whether the closure of tryPrefix(while:) still runs, and can still fail the publisher, for the
  fourth element, which arrives after the element that decided what tryPrefix(while:) does with the
  rest: `try_prefix_while_throws_after_decided`.

`Publisher.output(at:)`
- What the upstream is handed back for each element, whether and when output(at:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `output_at_values` and a
  holdout probe.
- What a subscriber of output(at:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `output_at_empty`.
- Whether output(at:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `output_at_upstream_failure` and a holdout probe.
- Whether output(at:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `output_at_demand_in_steps` and a holdout probe.
- What output(at:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `output_at_more_than_demand` and a holdout probe.
- What output(at:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `output_at_returned_demand` and a holdout probe.
- What output(at:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `output_at_end_without_demand` and a holdout probe.
- Whether output(at:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `output_at_failure_without_demand` and a holdout probe.
- Whether output(at:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `output_at_cancel` and a holdout probe.
- What output(at:) passes on for a cancel() that comes before any element, and whether elements and
  an end sent after it still run anything or reach the subscriber:
  `output_at_cancel_before_elements` and a holdout probe.
- What output(at:) passes on for a second cancel() and for a request after cancel():
  `output_at_cancel_twice`.
- Whether output(at:) passes a request and a cancel() on after its subscriber received the end:
  `output_at_request_after_result` and a holdout probe.
- What output(at:) does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `output_at_after_completion` and a holdout probe.
- Whether a subscriber of output(at:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `output_at_late_subscription`.
- What output(at:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether output(at:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `output_at_completion_before_subscription`.
- What output(at:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether output(at:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `output_at_failure_before_subscription`.
- What output(at:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `output_at_value_before_subscription`.
- What output(at:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `output_at_second_subscription`.
- Whether the subscription a subscriber of output(at:) receives is the one the upstream handed over,
  and its text: `output_at_subscription_identity`.
- Whether the subscription a subscriber of output(at:) receives has a text, a mirror, and a
  playground description of its own: `output_at_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  output(at:) receives: `output_at_subscription_mirror`.
- The playground description of the subscription a subscriber of output(at:) receives:
  `output_at_subscription_playground`.
- Whether output(at:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `output_at_inner_identity`.
- Whether what output(at:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `output_at_inner_describable`.
- The labels of the children and the display style of the mirror of what output(at:) subscribes to
  the upstream: `output_at_inner_mirror`.
- The playground description of what output(at:) subscribes to the upstream:
  `output_at_inner_playground`.
- Whether output(at:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `output_at_releases_on_cancel`.
- Whether output(at:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `output_at_releases_on_finish`.
- What the publisher output(at:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `output_at_stored`.
- What a subscriber of output(at:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `output_at_sequence_demand`.
- What two sinks on one publisher made by output(at:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `output_at_subject_two_sinks`.
- Whether output(at:) with the index zero publishes the first element, and whether it then finishes
  and cancels the upstream: `output_at_zero`.
- What the upstream is handed back for each element before the index, and whether the end of the
  upstream is passed on: `output_at_beyond`.
- Whether output(at:) returns a publisher for the index two below the greatest an Int holds, and
  the range that publisher holds: `output_at_int_max_minus_two_made`.
- Whether output(at:) returns a publisher for the index two to the power 62, and the range that
  publisher holds: `output_at_two_to_62_made`.
- Whether output(at:) returns a publisher for the index two to the power 32, and the range that
  publisher holds: `output_at_two_to_32_made`.
- Whether output(at:) returns a publisher for the index one million, and the range that publisher
  holds: `output_at_million_made`.

`Publisher.output(in:)`
- What the upstream is handed back for each element, whether and when output(in:) cancels the
  upstream, and in which order the values and the end reach the subscriber: `output_in_values` and a
  holdout probe.
- What a subscriber of output(in:) receives when the upstream finishes without an element, and
  whether the upstream is cancelled then: `output_in_empty`.
- Whether output(in:) passes a failure of the upstream on at once, what reaches the subscriber of
  the two elements sent before it, and what the upstream is handed back for an element it sends
  after the failure: `output_in_upstream_failure` and a holdout probe.
- Whether output(in:) asks a publisher for anything before its subscriber requests, and what it
  passes on for a first request of 2, a second of 1, and an unlimited third:
  `output_in_demand_in_steps` and a holdout probe.
- What output(in:) does with elements the upstream sends beyond the 2 its subscriber requested:
  which of them reach the subscriber, and what the upstream is handed back for each:
  `output_in_more_than_demand` and a holdout probe.
- What output(in:) does with the demand of one its subscriber returns from receive(_:) for each
  value after a first request of one: whether the upstream is handed it back, is asked for it
  through its subscription, or neither: `output_in_returned_demand` and a holdout probe.
- What output(in:) does with elements and a normal end that arrive before its subscriber requested
  anything: whether the values and the end are delivered at once, held until a request, or dropped:
  `output_in_end_without_demand` and a holdout probe.
- Whether output(in:) passes a failure of the upstream on at once although its subscriber requested
  nothing, or holds it until a request: `output_in_failure_without_demand` and a holdout probe.
- Whether output(in:) passes cancel() on to the publishers it is subscribed to, and what it does
  with elements and an end the upstream sends afterwards: whether anything still runs or reaches the
  subscriber, and what the upstream is handed back: `output_in_cancel` and a holdout probe.
- What output(in:) passes on for a cancel() that comes before any element, and whether elements and
  an end sent after it still run anything or reach the subscriber:
  `output_in_cancel_before_elements` and a holdout probe.
- What output(in:) passes on for a second cancel() and for a request after cancel():
  `output_in_cancel_twice`.
- Whether output(in:) passes a request and a cancel() on after its subscriber received the end:
  `output_in_request_after_result` and a holdout probe.
- What output(in:) does with an element and a failure the upstream sends after it finished: whether
  anything runs for the element, what the upstream is handed back, and whether anything more reaches
  the subscriber: `output_in_after_completion` and a holdout probe.
- Whether a subscriber of output(in:) receives a subscription before the upstream hands one over,
  and what the upstream is asked for once it does: `output_in_late_subscription`.
- What output(in:) does with a normal end the upstream sends before it handed over a subscription:
  whether the end reaches the subscriber then, is held, or is dropped, and whether output(in:) then
  requests from the subscription handed over afterwards, cancels it, or ignores it, and still takes
  an element and an end from the upstream: `output_in_completion_before_subscription`.
- What output(in:) does with a failure the upstream sends before it handed over a subscription:
  whether the failure reaches the subscriber then, is held, or is dropped, and whether output(in:)
  then requests from the subscription handed over afterwards, cancels it, or ignores it, and still
  takes an element and an end from the upstream: `output_in_failure_before_subscription`.
- What output(in:) does with an element the upstream sends before it handed over a subscription:
  whether anything runs for it, whether it reaches the subscriber or counts, and what the upstream
  is handed back for it: `output_in_value_before_subscription`.
- What output(in:) does with a second subscription the upstream hands over: whether it requests from
  it, cancels it, or ignores it: `output_in_second_subscription`.
- Whether the subscription a subscriber of output(in:) receives is the one the upstream handed over,
  and its text: `output_in_subscription_identity`.
- Whether the subscription a subscriber of output(in:) receives has a text, a mirror, and a
  playground description of its own: `output_in_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  output(in:) receives: `output_in_subscription_mirror`.
- The playground description of the subscription a subscriber of output(in:) receives:
  `output_in_subscription_playground`.
- Whether output(in:) subscribes the downstream subscriber itself to the upstream or an object of
  its own, and the text of what it subscribes: `output_in_inner_identity`.
- Whether what output(in:) subscribes to the upstream has a text, a mirror, and a playground
  description, and is a subscription: `output_in_inner_describable`.
- The labels of the children and the display style of the mirror of what output(in:) subscribes to
  the upstream: `output_in_inner_mirror`.
- The playground description of what output(in:) subscribes to the upstream:
  `output_in_inner_playground`.
- Whether output(in:) lets go of its subscriber on cancel(), while the upstream and the subscription
  are still referred to: `output_in_releases_on_cancel`.
- Whether output(in:) lets go of its subscriber when the upstream finishes, while the upstream and
  the subscription are still referred to: `output_in_releases_on_finish`.
- What the publisher output(in:) returns holds, and whether anything runs or a publisher is
  subscribed to before a subscriber arrives: `output_in_stored`.
- What a subscriber of output(in:) over a sequence publisher receives before it requests, after a
  demand of one, and after an unlimited one, and what has run each time:
  `output_in_sequence_demand`.
- What two sinks on one publisher made by output(in:) over a PassthroughSubject receive when the
  second subscribes after two elements: whether each has a state of its own that starts when it
  subscribes: `output_in_subject_two_sinks`.
- What output(in:) does with an empty range: whether it subscribes to the upstream, and whether its
  subscriber receives the end at subscription, at its first request, or when an element arrives:
  `output_in_empty_range`.
- What output(in:) does with a range that starts at zero: whether the first element is published,
  and what the upstream is handed back for the last element of the range: `output_in_from_zero`.
- Which elements output(in:) publishes for a closed range, and whether it finishes after the element
  at the upper bound: `output_in_closed`.
- What output(in:) does with a range that has a lower bound only: which elements it publishes, and
  whether it finishes before the upstream does: `output_in_partial_from`.
- Which elements output(in:) publishes for a range through an upper bound, and when it finishes:
  `output_in_partial_through`.
- Which elements output(in:) publishes for a range up to an upper bound, and when it finishes:
  `output_in_partial_up_to`.
- Whether the end of the upstream is passed on when the range was not exhausted: `output_in_beyond`.
- Whether output(in:) returns a publisher for a range from zero up to the greatest an Int holds,
  and the range that publisher holds: `output_in_upper_int_max_made`.

`Publisher.append(_:)` with elements
- Whether the elements of the upstream reach the subscriber as they arrive or only once the upstream
  finished, and what the upstream is handed back for each element: `append_elements_values` and a
  holdout probe.
- What a subscriber of append(_:) with elements receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `append_elements_empty`.
- Whether append(_:) with elements passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `append_elements_upstream_failure`.
- Whether append(_:) with elements asks a publisher for anything before its subscriber requests, and
  what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `append_elements_demand_in_steps` and a holdout probe.
- What append(_:) with elements does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `append_elements_more_than_demand` and a holdout probe.
- Whether append(_:) with elements passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `append_elements_cancel`.
- What the publisher append(_:) with elements returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `append_elements_stored`.
- What a subscriber of append(_:) with elements over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `append_elements_sequence_demand`.
- What two sinks on one publisher made by append(_:) with elements over a PassthroughSubject receive
  when the second subscribes after two elements: whether each has a state of its own that starts
  when it subscribes: `append_elements_subject_two_sinks`.

`Publisher.append(_:)` with a sequence
- Whether the elements of the upstream reach the subscriber as they arrive or only once the upstream
  finished, and what the upstream is handed back for each element: `append_sequence_values` and a
  holdout probe.
- What a subscriber of append(_:) with a sequence receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `append_sequence_empty`.
- Whether append(_:) with a sequence passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `append_sequence_upstream_failure`.
- Whether append(_:) with a sequence asks a publisher for anything before its subscriber requests,
  and what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `append_sequence_demand_in_steps` and a holdout probe.
- What append(_:) with a sequence does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `append_sequence_more_than_demand` and a holdout probe.
- Whether append(_:) with a sequence passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `append_sequence_cancel`.
- What the publisher append(_:) with a sequence returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `append_sequence_stored`.
- What a subscriber of append(_:) with a sequence over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `append_sequence_sequence_demand`.
- What two sinks on one publisher made by append(_:) with a sequence over a PassthroughSubject
  receive when the second subscribes after two elements: whether each has a state of its own that
  starts when it subscribes: `append_sequence_subject_two_sinks`.

`Publisher.append(_:)` with a publisher
- Whether the elements of the upstream reach the subscriber as they arrive or only once the upstream
  finished, when the given publisher is subscribed to and what it is asked for, and what each
  publisher is handed back for each element: `append_publisher_values` and a holdout probe.
- What a subscriber of append(_:) with a publisher receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `append_publisher_empty`.
- Whether append(_:) with a publisher passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `append_publisher_upstream_failure` and a holdout probe.
- Whether append(_:) with a publisher asks a publisher for anything before its subscriber requests,
  and what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `append_publisher_demand_in_steps` and a holdout probe.
- What append(_:) with a publisher does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `append_publisher_more_than_demand` and a holdout probe.
- What append(_:) with a publisher does with the demand of one its subscriber returns from
  receive(_:) for each value after a first request of one: whether the upstream is handed it back,
  is asked for it through its subscription, or neither: `append_publisher_returned_demand` and a
  holdout probe.
- What append(_:) with a publisher does with elements and a normal end that arrive before its
  subscriber requested anything: whether the values and the end are delivered at once, held until a
  request, or dropped: `append_publisher_end_without_demand` and a holdout probe.
- Whether append(_:) with a publisher passes a failure of the upstream on at once although its
  subscriber requested nothing, or holds it until a request:
  `append_publisher_failure_without_demand` and a holdout probe.
- Whether append(_:) with a publisher passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `append_publisher_cancel` and a
  holdout probe.
- What append(_:) with a publisher passes on for a cancel() that comes before any element, and
  whether elements and an end sent after it still run anything or reach the subscriber:
  `append_publisher_cancel_before_elements` and a holdout probe.
- What append(_:) with a publisher passes on for a second cancel() and for a request after cancel():
  `append_publisher_cancel_twice`.
- Whether append(_:) with a publisher passes a request and a cancel() on after its subscriber
  received the end: `append_publisher_request_after_result` and a holdout probe.
- What append(_:) with a publisher does with an element and a failure the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back, and whether
  anything more reaches the subscriber: `append_publisher_after_completion` and a holdout probe.
- Whether a subscriber of append(_:) with a publisher receives a subscription before the upstream
  hands one over, and what the upstream is asked for once it does:
  `append_publisher_late_subscription`.
- What append(_:) with a publisher does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  append(_:) with a publisher then requests from the subscription handed over afterwards, cancels
  it, or ignores it, and still takes an element and an end from the upstream:
  `append_publisher_completion_before_subscription`.
- What append(_:) with a publisher does with a failure the upstream sends before it handed over a
  subscription: whether the failure reaches the subscriber then, is held, or is dropped, and whether
  append(_:) with a publisher then requests from the subscription handed over afterwards, cancels
  it, or ignores it, and still takes an element and an end from the upstream:
  `append_publisher_failure_before_subscription`.
- What append(_:) with a publisher does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it, whether it reaches the subscriber or counts, and what
  the upstream is handed back for it: `append_publisher_value_before_subscription`.
- What append(_:) with a publisher does with a second subscription the upstream hands over: whether
  it requests from it, cancels it, or ignores it: `append_publisher_second_subscription`.
- Whether the subscription a subscriber of append(_:) with a publisher receives is the one the
  upstream handed over, and its text: `append_publisher_subscription_identity`.
- Whether the subscription a subscriber of append(_:) with a publisher receives has a text, a
  mirror, and a playground description of its own: `append_publisher_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  append(_:) with a publisher receives: `append_publisher_subscription_mirror`.
- The playground description of the subscription a subscriber of append(_:) with a publisher
  receives: `append_publisher_subscription_playground`.
- Whether append(_:) with a publisher subscribes the downstream subscriber itself to the upstream or
  an object of its own, and the text of what it subscribes: `append_publisher_inner_identity`.
- Whether what append(_:) with a publisher subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `append_publisher_inner_describable`.
- The labels of the children and the display style of the mirror of what append(_:) with a publisher
  subscribes to the upstream: `append_publisher_inner_mirror`.
- The playground description of what append(_:) with a publisher subscribes to the upstream:
  `append_publisher_inner_playground`.
- Whether append(_:) with a publisher lets go of its subscriber on cancel(), while the upstream and
  the subscription are still referred to: `append_publisher_releases_on_cancel`.
- Whether append(_:) with a publisher lets go of its subscriber when the upstream finishes, while
  the upstream and the subscription are still referred to: `append_publisher_releases_on_finish`.
- What the publisher append(_:) with a publisher returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `append_publisher_stored`.
- What a subscriber of append(_:) with a publisher over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `append_publisher_sequence_demand`.
- What two sinks on one publisher made by append(_:) with a publisher over a PassthroughSubject
  receive when the second subscribes after two elements: whether each has a state of its own that
  starts when it subscribes: `append_publisher_subject_two_sinks`.
- What append(_:) with a publisher does when the publisher on the prefix side fails after an
  element: whether the failure reaches the subscriber at once and whether the publisher on the
  suffix side is subscribed to or asked for anything: `append_publisher_prefix_fails`.
- What append(_:) with a publisher does when the publisher on the suffix side fails after the prefix
  side finished: whether the failure reaches the subscriber, and what the suffix side is handed back
  for an element afterwards: `append_publisher_suffix_fails` and a holdout probe.
- What the publisher on the suffix side is asked for when the prefix side finishes after it
  delivered 2 of the 3 elements requested: the rest of the demand, all of it, or nothing, and
  whether an element beyond it still reaches the subscriber: `append_publisher_demand_carried` and a
  holdout probe.
- Whether append(_:) with a publisher subscribes to the publisher on the suffix side, and asks it
  for anything, when the prefix side finishes while its subscriber has requested nothing, and what a
  request afterwards passes on: `append_publisher_prefix_finishes_without_demand`.
- Which publisher append(_:) with a publisher cancels for a cancel() that comes while the suffix
  side is delivering, and what the suffix side is handed back for an element afterwards:
  `append_publisher_cancel_during_suffix`.
- Whether append(_:) with a publisher still subscribes to the publisher on the suffix side when the
  prefix side finishes after cancel(): `append_publisher_cancel_then_prefix_finishes`.
- Which publisher a request reaches that comes while the suffix side is delivering, after a first
  request of one that the prefix side used up: `append_publisher_request_during_suffix`.
- What append(_:) with a publisher does while the publisher on the suffix side has not handed over a
  subscription after the prefix side finished: what a request and an element do then, and what the
  suffix side is asked for once it hands one over: `append_publisher_suffix_late_subscription`.
- What append(_:) with a publisher does with an element the prefix side sends after it finished:
  whether it reaches the subscriber among the elements of the suffix side, and what the prefix side
  is handed back: `append_publisher_prefix_element_after_finish`.
- What append(_:) with a publisher subscribes to the publisher on the suffix side: whether it is the
  object it subscribed to the prefix side, and its text: `append_publisher_suffix_inner_identity`.
- The labels of the children and the display style of the mirror of what append(_:) with a publisher
  subscribes to the publisher on the suffix side: `append_publisher_suffix_inner_mirror`.

`Publisher.prepend(_:)` with elements
- What the upstream is handed back for each element, whether and when prepend(_:) with elements
  cancels the upstream, and in which order the values and the end reach the subscriber:
  `prepend_elements_values` and a holdout probe.
- What a subscriber of prepend(_:) with elements receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `prepend_elements_empty`.
- Whether prepend(_:) with elements passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `prepend_elements_upstream_failure`.
- Whether prepend(_:) with elements asks a publisher for anything before its subscriber requests,
  and what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `prepend_elements_demand_in_steps` and a holdout probe.
- What prepend(_:) with elements does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `prepend_elements_more_than_demand` and a holdout probe.
- Whether prepend(_:) with elements passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `prepend_elements_cancel`.
- What the publisher prepend(_:) with elements returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `prepend_elements_stored`.
- What a subscriber of prepend(_:) with elements over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `prepend_elements_sequence_demand`.
- What two sinks on one publisher made by prepend(_:) with elements over a PassthroughSubject
  receive when the second subscribes after two elements: whether each has a state of its own that
  starts when it subscribes: `prepend_elements_subject_two_sinks`.

`Publisher.prepend(_:)` with a sequence
- What the upstream is handed back for each element, whether and when prepend(_:) with a sequence
  cancels the upstream, and in which order the values and the end reach the subscriber:
  `prepend_sequence_values` and a holdout probe.
- What a subscriber of prepend(_:) with a sequence receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `prepend_sequence_empty`.
- Whether prepend(_:) with a sequence passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `prepend_sequence_upstream_failure`.
- Whether prepend(_:) with a sequence asks a publisher for anything before its subscriber requests,
  and what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `prepend_sequence_demand_in_steps` and a holdout probe.
- What prepend(_:) with a sequence does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `prepend_sequence_more_than_demand` and a holdout probe.
- Whether prepend(_:) with a sequence passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `prepend_sequence_cancel`.
- What the publisher prepend(_:) with a sequence returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `prepend_sequence_stored`.
- What a subscriber of prepend(_:) with a sequence over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `prepend_sequence_sequence_demand`.
- What two sinks on one publisher made by prepend(_:) with a sequence over a PassthroughSubject
  receive when the second subscribes after two elements: whether each has a state of its own that
  starts when it subscribes: `prepend_sequence_subject_two_sinks`.

`Publisher.prepend(_:)` with a publisher
- Whether the upstream is subscribed to before the given publisher finished, what each publisher is
  asked for and handed back, and what becomes of an element the upstream sends while the given
  publisher has not finished: `prepend_publisher_values` and a holdout probe.
- What a subscriber of prepend(_:) with a publisher receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `prepend_publisher_empty`.
- Whether prepend(_:) with a publisher passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `prepend_publisher_upstream_failure` and a holdout probe.
- Whether prepend(_:) with a publisher asks a publisher for anything before its subscriber requests,
  and what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `prepend_publisher_demand_in_steps` and a holdout probe.
- What prepend(_:) with a publisher does with elements the upstream sends beyond the 2 its
  subscriber requested: which of them reach the subscriber, and what the upstream is handed back for
  each: `prepend_publisher_more_than_demand` and a holdout probe.
- What prepend(_:) with a publisher does with the demand of one its subscriber returns from
  receive(_:) for each value after a first request of one: whether the upstream is handed it back,
  is asked for it through its subscription, or neither: `prepend_publisher_returned_demand` and a
  holdout probe.
- What prepend(_:) with a publisher does with elements and a normal end that arrive before its
  subscriber requested anything: whether the values and the end are delivered at once, held until a
  request, or dropped: `prepend_publisher_end_without_demand` and a holdout probe.
- Whether prepend(_:) with a publisher passes a failure of the upstream on at once although its
  subscriber requested nothing, or holds it until a request:
  `prepend_publisher_failure_without_demand` and a holdout probe.
- Whether prepend(_:) with a publisher passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `prepend_publisher_cancel` and a
  holdout probe.
- What prepend(_:) with a publisher passes on for a cancel() that comes before any element, and
  whether elements and an end sent after it still run anything or reach the subscriber:
  `prepend_publisher_cancel_before_elements` and a holdout probe.
- What prepend(_:) with a publisher passes on for a second cancel() and for a request after
  cancel(): `prepend_publisher_cancel_twice`.
- Whether prepend(_:) with a publisher passes a request and a cancel() on after its subscriber
  received the end: `prepend_publisher_request_after_result` and a holdout probe.
- What prepend(_:) with a publisher does with an element and a failure the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back, and whether
  anything more reaches the subscriber: `prepend_publisher_after_completion` and a holdout probe.
- Whether a subscriber of prepend(_:) with a publisher receives a subscription before the upstream
  hands one over, and what the upstream is asked for once it does:
  `prepend_publisher_late_subscription`.
- What prepend(_:) with a publisher does with a normal end the upstream sends before it handed over
  a subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  prepend(_:) with a publisher then requests from the subscription handed over afterwards, cancels
  it, or ignores it, and still takes an element and an end from the upstream:
  `prepend_publisher_completion_before_subscription`.
- What prepend(_:) with a publisher does with a failure the upstream sends before it handed over a
  subscription: whether the failure reaches the subscriber then, is held, or is dropped, and whether
  prepend(_:) with a publisher then requests from the subscription handed over afterwards, cancels
  it, or ignores it, and still takes an element and an end from the upstream:
  `prepend_publisher_failure_before_subscription`.
- What prepend(_:) with a publisher does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it, whether it reaches the subscriber or counts, and what
  the upstream is handed back for it: `prepend_publisher_value_before_subscription`.
- What prepend(_:) with a publisher does with a second subscription the upstream hands over: whether
  it requests from it, cancels it, or ignores it: `prepend_publisher_second_subscription`.
- Whether the subscription a subscriber of prepend(_:) with a publisher receives is the one the
  publisher on the prefix side handed over, and its text: `prepend_publisher_subscription_identity`.
- Whether the subscription a subscriber of prepend(_:) with a publisher receives has a text, a
  mirror, and a playground description of its own: `prepend_publisher_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  prepend(_:) with a publisher receives: `prepend_publisher_subscription_mirror`.
- The playground description of the subscription a subscriber of prepend(_:) with a publisher
  receives: `prepend_publisher_subscription_playground`.
- Whether prepend(_:) with a publisher subscribes the downstream subscriber itself to the publisher
  on the prefix side or an object of its own, and the text of what it subscribes:
  `prepend_publisher_inner_identity`.
- Whether what prepend(_:) with a publisher subscribes to the publisher on the prefix side has a
  text, a mirror, and a playground description, and is a subscription:
  `prepend_publisher_inner_describable`.
- The labels of the children and the display style of the mirror of what prepend(_:) with a
  publisher subscribes to the publisher on the prefix side: `prepend_publisher_inner_mirror`.
- The playground description of what prepend(_:) with a publisher subscribes to the publisher on the
  prefix side: `prepend_publisher_inner_playground`.
- Whether prepend(_:) with a publisher lets go of its subscriber on cancel(), while the upstream and
  the subscription are still referred to: `prepend_publisher_releases_on_cancel`.
- Whether prepend(_:) with a publisher lets go of its subscriber when the upstream finishes, while
  the upstream and the subscription are still referred to: `prepend_publisher_releases_on_finish`.
- What the publisher prepend(_:) with a publisher returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `prepend_publisher_stored`.
- What a subscriber of prepend(_:) with a publisher over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `prepend_publisher_sequence_demand`.
- What two sinks on one publisher made by prepend(_:) with a publisher over a PassthroughSubject
  receive when the second subscribes after two elements: whether each has a state of its own that
  starts when it subscribes: `prepend_publisher_subject_two_sinks`.
- What prepend(_:) with a publisher does when the publisher on the prefix side fails after an
  element: whether the failure reaches the subscriber at once and whether the publisher on the
  suffix side is subscribed to or asked for anything: `prepend_publisher_prefix_fails`.
- What prepend(_:) with a publisher does when the publisher on the suffix side fails after the
  prefix side finished: whether the failure reaches the subscriber, and what the suffix side is
  handed back for an element afterwards: `prepend_publisher_suffix_fails` and a holdout probe.
- What the publisher on the suffix side is asked for when the prefix side finishes after it
  delivered 2 of the 3 elements requested: the rest of the demand, all of it, or nothing, and
  whether an element beyond it still reaches the subscriber: `prepend_publisher_demand_carried` and
  a holdout probe.
- Whether prepend(_:) with a publisher subscribes to the publisher on the suffix side, and asks it
  for anything, when the prefix side finishes while its subscriber has requested nothing, and what a
  request afterwards passes on: `prepend_publisher_prefix_finishes_without_demand`.
- Which publisher prepend(_:) with a publisher cancels for a cancel() that comes while the suffix
  side is delivering, and what the suffix side is handed back for an element afterwards:
  `prepend_publisher_cancel_during_suffix`.
- Whether prepend(_:) with a publisher still subscribes to the publisher on the suffix side when the
  prefix side finishes after cancel(): `prepend_publisher_cancel_then_prefix_finishes`.
- Which publisher a request reaches that comes while the suffix side is delivering, after a first
  request of one that the prefix side used up: `prepend_publisher_request_during_suffix`.
- What prepend(_:) with a publisher does while the publisher on the suffix side has not handed over
  a subscription after the prefix side finished: what a request and an element do then, and what the
  suffix side is asked for once it hands one over: `prepend_publisher_suffix_late_subscription`.
- What prepend(_:) with a publisher does with an element the prefix side sends after it finished:
  whether it reaches the subscriber among the elements of the suffix side, and what the prefix side
  is handed back: `prepend_publisher_prefix_element_after_finish`.
- What prepend(_:) with a publisher subscribes to the publisher on the suffix side: whether it is
  the object it subscribed to the prefix side, and its text:
  `prepend_publisher_suffix_inner_identity`.
- The labels of the children and the display style of the mirror of what prepend(_:) with a
  publisher subscribes to the publisher on the suffix side: `prepend_publisher_suffix_inner_mirror`.

`Publisher.drop(untilOutputFrom:)`
- Which of the two publishers is subscribed to first, what each is asked for, and what the upstream
  is handed back for an element that is dropped and for one that is let through:
  `drop_until_output_values` and a holdout probe.
- What a subscriber of drop(untilOutputFrom:) receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `drop_until_output_empty`.
- Whether drop(untilOutputFrom:) passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `drop_until_output_upstream_failure` and a holdout probe.
- Whether drop(untilOutputFrom:) asks a publisher for anything before its subscriber requests, and
  what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `drop_until_output_demand_in_steps` and a holdout probe.
- What drop(untilOutputFrom:) does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `drop_until_output_more_than_demand` and a holdout probe.
- What drop(untilOutputFrom:) does with the demand of one its subscriber returns from receive(_:)
  for each value after a first request of one: whether the upstream is handed it back, is asked for
  it through its subscription, or neither: `drop_until_output_returned_demand` and a holdout probe.
- What drop(untilOutputFrom:) does with elements and a normal end that arrive before its subscriber
  requested anything: whether the values and the end are delivered at once, held until a request, or
  dropped: `drop_until_output_end_without_demand` and a holdout probe.
- Whether drop(untilOutputFrom:) passes a failure of the upstream on at once although its subscriber
  requested nothing, or holds it until a request: `drop_until_output_failure_without_demand` and a
  holdout probe.
- Whether drop(untilOutputFrom:) passes cancel() on to the publishers it is subscribed to, and what
  it does with elements and an end the upstream sends afterwards: whether anything still runs or
  reaches the subscriber, and what the upstream is handed back: `drop_until_output_cancel` and a
  holdout probe.
- What drop(untilOutputFrom:) passes on for a cancel() that comes before any element, and whether
  elements and an end sent after it still run anything or reach the subscriber:
  `drop_until_output_cancel_before_elements` and a holdout probe.
- What drop(untilOutputFrom:) passes on for a second cancel() and for a request after cancel():
  `drop_until_output_cancel_twice`.
- Whether drop(untilOutputFrom:) passes a request and a cancel() on after its subscriber received
  the end: `drop_until_output_request_after_result` and a holdout probe.
- What drop(untilOutputFrom:) does with an element and a failure the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back, and whether
  anything more reaches the subscriber: `drop_until_output_after_completion` and a holdout probe.
- Whether a subscriber of drop(untilOutputFrom:) receives a subscription before the upstream hands
  one over, and what the upstream is asked for once it does: `drop_until_output_late_subscription`.
- What drop(untilOutputFrom:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  drop(untilOutputFrom:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `drop_until_output_completion_before_subscription`.
- What drop(untilOutputFrom:) does with a failure the upstream sends before it handed over a
  subscription: whether the failure reaches the subscriber then, is held, or is dropped, and whether
  drop(untilOutputFrom:) then requests from the subscription handed over afterwards, cancels it, or
  ignores it, and still takes an element and an end from the upstream:
  `drop_until_output_failure_before_subscription`.
- What drop(untilOutputFrom:) does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it, whether it reaches the subscriber or counts, and what
  the upstream is handed back for it: `drop_until_output_value_before_subscription`.
- What drop(untilOutputFrom:) does with a second subscription the upstream hands over: whether it
  requests from it, cancels it, or ignores it: `drop_until_output_second_subscription`.
- Whether the subscription a subscriber of drop(untilOutputFrom:) receives is the one the upstream
  handed over, and its text: `drop_until_output_subscription_identity`.
- Whether the subscription a subscriber of drop(untilOutputFrom:) receives has a text, a mirror, and
  a playground description of its own: `drop_until_output_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  drop(untilOutputFrom:) receives: `drop_until_output_subscription_mirror`.
- The playground description of the subscription a subscriber of drop(untilOutputFrom:) receives:
  `drop_until_output_subscription_playground`.
- Whether drop(untilOutputFrom:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `drop_until_output_inner_identity`.
- Whether what drop(untilOutputFrom:) subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `drop_until_output_inner_describable`.
- The labels of the children and the display style of the mirror of what drop(untilOutputFrom:)
  subscribes to the upstream: `drop_until_output_inner_mirror`.
- The playground description of what drop(untilOutputFrom:) subscribes to the upstream:
  `drop_until_output_inner_playground`.
- Whether drop(untilOutputFrom:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `drop_until_output_releases_on_cancel`.
- Whether drop(untilOutputFrom:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `drop_until_output_releases_on_finish`.
- What the publisher drop(untilOutputFrom:) returns holds, and whether anything runs or a publisher
  is subscribed to before a subscriber arrives: `drop_until_output_stored`.
- What a subscriber of drop(untilOutputFrom:) over a sequence publisher receives before it requests,
  after a demand of one, and after an unlimited one, and what has run each time:
  `drop_until_output_sequence_demand`.
- What two sinks on one publisher made by drop(untilOutputFrom:) over a PassthroughSubject receive
  when the second subscribes after two elements: whether each has a state of its own that starts
  when it subscribes: `drop_until_output_subject_two_sinks`.
- What drop(untilOutputFrom:) does when the upstream finishes before the second publisher sent
  anything: whether the end reaches the subscriber, whether the second publisher is cancelled, and
  what an element of the second publisher does afterwards: `drop_until_output_finish_before_other`.
- What drop(untilOutputFrom:) does when the upstream fails before the second publisher sent
  anything: whether the failure reaches the subscriber and whether the second publisher is
  cancelled: `drop_until_output_failure_before_other`.
- What drop(untilOutputFrom:) does when the second publisher finishes without an element: whether
  the subscriber receives an end, whether the upstream is cancelled, and what becomes of the
  elements the upstream sends afterwards: `drop_until_output_other_finishes` and a holdout probe.
- What drop(untilOutputFrom:) does when the second publisher fails without an element: whether the
  subscriber receives the failure, whether the upstream is cancelled, and what becomes of the
  elements the upstream sends afterwards: `drop_until_output_other_fails` and a holdout probe.
- What the second publisher is handed back for its first element, and what drop(untilOutputFrom:)
  does with a second element and an end of the second publisher:
  `drop_until_output_other_sends_twice`.
- What drop(untilOutputFrom:) does with a failure the second publisher sends after its element:
  whether it reaches the subscriber: `drop_until_output_other_fails_after_element`.
- What drop(untilOutputFrom:) does while the second publisher has not handed over a subscription:
  whether the subscriber has a subscription and the upstream is asked, and what the second publisher
  is asked for once it hands one over: `drop_until_output_other_late_subscription`.
- Whether an element the second publisher sends before it handed over a subscription counts as its
  element: `drop_until_output_other_value_before_subscription`.
- What drop(untilOutputFrom:) does with an element of the second publisher that arrives before its
  subscriber requested anything, and what its subscriber receives for a request afterwards:
  `drop_until_output_other_without_demand`.
- What drop(untilOutputFrom:) does with a second subscription the second publisher hands over:
  whether it requests from it, cancels it, or ignores it:
  `drop_until_output_other_second_subscription`.
- What drop(untilOutputFrom:) subscribes to the second publisher: whether it is the object it
  subscribes to the upstream, and its text: `drop_until_output_other_inner_identity`.
- The labels of the children and the display style of the mirror of what drop(untilOutputFrom:)
  subscribes to the second publisher: `drop_until_output_other_inner_mirror`.

`Publisher.prefix(untilOutputFrom:)`
- Which of the two publishers is subscribed to first, what each is asked for, whether both are
  cancelled when the second sends its element, and what the upstream is handed back for an element
  it sends afterwards: `prefix_until_output_values` and a holdout probe.
- What a subscriber of prefix(untilOutputFrom:) receives when the upstream finishes without an
  element, and whether the upstream is cancelled then: `prefix_until_output_empty`.
- Whether prefix(untilOutputFrom:) passes a failure of the upstream on at once, what reaches the
  subscriber of the two elements sent before it, and what the upstream is handed back for an element
  it sends after the failure: `prefix_until_output_upstream_failure` and a holdout probe.
- Whether prefix(untilOutputFrom:) asks a publisher for anything before its subscriber requests, and
  what it passes on for a first request of 2, a second of 1, and an unlimited third:
  `prefix_until_output_demand_in_steps` and a holdout probe.
- What prefix(untilOutputFrom:) does with elements the upstream sends beyond the 2 its subscriber
  requested: which of them reach the subscriber, and what the upstream is handed back for each:
  `prefix_until_output_more_than_demand` and a holdout probe.
- What prefix(untilOutputFrom:) does with the demand of one its subscriber returns from receive(_:)
  for each value after a first request of one: whether the upstream is handed it back, is asked for
  it through its subscription, or neither: `prefix_until_output_returned_demand` and a holdout
  probe.
- What prefix(untilOutputFrom:) does with elements and a normal end that arrive before its
  subscriber requested anything: whether the values and the end are delivered at once, held until a
  request, or dropped: `prefix_until_output_end_without_demand` and a holdout probe.
- Whether prefix(untilOutputFrom:) passes a failure of the upstream on at once although its
  subscriber requested nothing, or holds it until a request:
  `prefix_until_output_failure_without_demand` and a holdout probe.
- Whether prefix(untilOutputFrom:) passes cancel() on to the publishers it is subscribed to, and
  what it does with elements and an end the upstream sends afterwards: whether anything still runs
  or reaches the subscriber, and what the upstream is handed back: `prefix_until_output_cancel` and
  a holdout probe.
- What prefix(untilOutputFrom:) passes on for a cancel() that comes before any element, and whether
  elements and an end sent after it still run anything or reach the subscriber:
  `prefix_until_output_cancel_before_elements` and a holdout probe.
- What prefix(untilOutputFrom:) passes on for a second cancel() and for a request after cancel():
  `prefix_until_output_cancel_twice`.
- Whether prefix(untilOutputFrom:) passes a request and a cancel() on after its subscriber received
  the end: `prefix_until_output_request_after_result` and a holdout probe.
- What prefix(untilOutputFrom:) does with an element and a failure the upstream sends after it
  finished: whether anything runs for the element, what the upstream is handed back, and whether
  anything more reaches the subscriber: `prefix_until_output_after_completion` and a holdout probe.
- Whether a subscriber of prefix(untilOutputFrom:) receives a subscription before the upstream hands
  one over, and what the upstream is asked for once it does:
  `prefix_until_output_late_subscription`.
- What prefix(untilOutputFrom:) does with a normal end the upstream sends before it handed over a
  subscription: whether the end reaches the subscriber then, is held, or is dropped, and whether
  prefix(untilOutputFrom:) then requests from the subscription handed over afterwards, cancels it,
  or ignores it, and still takes an element and an end from the upstream:
  `prefix_until_output_completion_before_subscription`.
- What prefix(untilOutputFrom:) does with a failure the upstream sends before it handed over a
  subscription: whether the failure reaches the subscriber then, is held, or is dropped, and whether
  prefix(untilOutputFrom:) then requests from the subscription handed over afterwards, cancels it,
  or ignores it, and still takes an element and an end from the upstream:
  `prefix_until_output_failure_before_subscription`.
- What prefix(untilOutputFrom:) does with an element the upstream sends before it handed over a
  subscription: whether anything runs for it, whether it reaches the subscriber or counts, and what
  the upstream is handed back for it: `prefix_until_output_value_before_subscription`.
- What prefix(untilOutputFrom:) does with a second subscription the upstream hands over: whether it
  requests from it, cancels it, or ignores it: `prefix_until_output_second_subscription`.
- Whether the subscription a subscriber of prefix(untilOutputFrom:) receives is the one the upstream
  handed over, and its text: `prefix_until_output_subscription_identity`.
- Whether the subscription a subscriber of prefix(untilOutputFrom:) receives has a text, a mirror,
  and a playground description of its own: `prefix_until_output_subscription_describable`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  prefix(untilOutputFrom:) receives: `prefix_until_output_subscription_mirror`.
- The playground description of the subscription a subscriber of prefix(untilOutputFrom:) receives:
  `prefix_until_output_subscription_playground`.
- Whether prefix(untilOutputFrom:) subscribes the downstream subscriber itself to the upstream or an
  object of its own, and the text of what it subscribes: `prefix_until_output_inner_identity`.
- Whether what prefix(untilOutputFrom:) subscribes to the upstream has a text, a mirror, and a
  playground description, and is a subscription: `prefix_until_output_inner_describable`.
- The labels of the children and the display style of the mirror of what prefix(untilOutputFrom:)
  subscribes to the upstream: `prefix_until_output_inner_mirror`.
- The playground description of what prefix(untilOutputFrom:) subscribes to the upstream:
  `prefix_until_output_inner_playground`.
- Whether prefix(untilOutputFrom:) lets go of its subscriber on cancel(), while the upstream and the
  subscription are still referred to: `prefix_until_output_releases_on_cancel`.
- Whether prefix(untilOutputFrom:) lets go of its subscriber when the upstream finishes, while the
  upstream and the subscription are still referred to: `prefix_until_output_releases_on_finish`.
- What the publisher prefix(untilOutputFrom:) returns holds, and whether anything runs or a
  publisher is subscribed to before a subscriber arrives: `prefix_until_output_stored`.
- What a subscriber of prefix(untilOutputFrom:) over a sequence publisher receives before it
  requests, after a demand of one, and after an unlimited one, and what has run each time:
  `prefix_until_output_sequence_demand`.
- What two sinks on one publisher made by prefix(untilOutputFrom:) over a PassthroughSubject receive
  when the second subscribes after two elements: whether each has a state of its own that starts
  when it subscribes: `prefix_until_output_subject_two_sinks`.
- What prefix(untilOutputFrom:) does when the upstream finishes before the second publisher sent
  anything: whether the end reaches the subscriber, whether the second publisher is cancelled, and
  what an element of the second publisher does afterwards:
  `prefix_until_output_finish_before_other`.
- What prefix(untilOutputFrom:) does when the upstream fails before the second publisher sent
  anything: whether the failure reaches the subscriber and whether the second publisher is
  cancelled: `prefix_until_output_failure_before_other`.
- What prefix(untilOutputFrom:) does when the second publisher finishes without an element: whether
  the subscriber receives an end, whether the upstream is cancelled, and what becomes of the
  elements the upstream sends afterwards: `prefix_until_output_other_finishes` and a holdout probe.
- What prefix(untilOutputFrom:) does when the second publisher fails without an element: whether the
  subscriber receives the failure, whether the upstream is cancelled, and what becomes of the
  elements the upstream sends afterwards: `prefix_until_output_other_fails` and a holdout probe.
- What the second publisher is handed back for its first element, and what prefix(untilOutputFrom:)
  does with a second element and an end of the second publisher:
  `prefix_until_output_other_sends_twice`.
- What prefix(untilOutputFrom:) does with a failure the second publisher sends after its element:
  whether it reaches the subscriber: `prefix_until_output_other_fails_after_element`.
- What prefix(untilOutputFrom:) does while the second publisher has not handed over a subscription:
  whether the subscriber has a subscription and the upstream is asked, and what the second publisher
  is asked for once it hands one over: `prefix_until_output_other_late_subscription`.
- Whether an element the second publisher sends before it handed over a subscription counts as its
  element: `prefix_until_output_other_value_before_subscription`.
- What prefix(untilOutputFrom:) does with an element of the second publisher that arrives before its
  subscriber requested anything, and what its subscriber receives for a request afterwards:
  `prefix_until_output_other_without_demand`.
- What prefix(untilOutputFrom:) does with a second subscription the second publisher hands over:
  whether it requests from it, cancels it, or ignores it:
  `prefix_until_output_other_second_subscription`.
- What prefix(untilOutputFrom:) subscribes to the second publisher: whether it is the object it
  subscribes to the upstream, and its text: `prefix_until_output_other_inner_identity`.
- The labels of the children and the display style of the mirror of what prefix(untilOutputFrom:)
  subscribes to the second publisher: `prefix_until_output_other_inner_mirror`.

Initializers
- What a subscriber of a publisher made with Publishers.First.init(upstream:) receives, and what the
  publishers given are asked for and handed back: `First_init_values` and a holdout probe.
- What Publishers.First.init(upstream:) does at the call: whether it subscribes to a publisher or
  runs anything before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `First_init_boundary`.
- Whether a publisher made with Publishers.First.init(upstream:) behaves as the one first() returns:
  the events of both for the same elements: `First_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.FirstWhere.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `FirstWhere_init_values`
  and a holdout probe.
- What Publishers.FirstWhere.init(upstream:predicate:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `FirstWhere_init_boundary`.
- Whether a publisher made with Publishers.FirstWhere.init(upstream:predicate:) behaves as the one
  first(where:) returns: the events of both for the same elements:
  `FirstWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryFirstWhere.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `TryFirstWhere_init_values`
  and a holdout probe.
- What Publishers.TryFirstWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  a publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `TryFirstWhere_init_boundary`.
- Whether a publisher made with Publishers.TryFirstWhere.init(upstream:predicate:) behaves as the
  one tryFirst(where:) returns: the events of both for the same elements:
  `TryFirstWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.Last.init(upstream:) receives, and what the
  publishers given are asked for and handed back: `Last_init_values` and a holdout probe.
- What Publishers.Last.init(upstream:) does at the call: whether it subscribes to a publisher or
  runs anything before a subscriber arrives, and what a subscriber receives when the upstream then
  finishes without an element: `Last_init_boundary`.
- Whether a publisher made with Publishers.Last.init(upstream:) behaves as the one last() returns:
  the events of both for the same elements: `Last_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.LastWhere.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `LastWhere_init_values` and
  a holdout probe.
- What Publishers.LastWhere.init(upstream:predicate:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `LastWhere_init_boundary`.
- Whether a publisher made with Publishers.LastWhere.init(upstream:predicate:) behaves as the one
  last(where:) returns: the events of both for the same elements: `LastWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryLastWhere.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `TryLastWhere_init_values`
  and a holdout probe.
- What Publishers.TryLastWhere.init(upstream:predicate:) does at the call: whether it subscribes to
  a publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `TryLastWhere_init_boundary`.
- Whether a publisher made with Publishers.TryLastWhere.init(upstream:predicate:) behaves as the one
  tryLast(where:) returns: the events of both for the same elements:
  `TryLastWhere_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.Drop.init(upstream:count:) receives, and
  what the publishers given are asked for and handed back: `Drop_init_values` and a holdout probe.
- What Publishers.Drop.init(upstream:count:) does at the call: whether it subscribes to a publisher
  or runs anything before a subscriber arrives, and what a subscriber receives when the upstream
  then finishes without an element: `Drop_init_boundary`.
- Whether a publisher made with Publishers.Drop.init(upstream:count:) behaves as the one
  dropFirst(_:) returns: the events of both for the same elements: `Drop_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.DropWhile.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `DropWhile_init_values` and
  a holdout probe.
- What Publishers.DropWhile.init(upstream:predicate:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `DropWhile_init_boundary`.
- Whether a publisher made with Publishers.DropWhile.init(upstream:predicate:) behaves as the one
  drop(while:) returns: the events of both for the same elements: `DropWhile_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryDropWhile.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `TryDropWhile_init_values`
  and a holdout probe.
- What Publishers.TryDropWhile.init(upstream:predicate:) does at the call: whether it subscribes to
  a publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `TryDropWhile_init_boundary`.
- Whether a publisher made with Publishers.TryDropWhile.init(upstream:predicate:) behaves as the one
  tryDrop(while:) returns: the events of both for the same elements:
  `TryDropWhile_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.Output.init(upstream:range:) receives, and
  what the publishers given are asked for and handed back: `Output_init_values` and a holdout probe.
- What Publishers.Output.init(upstream:range:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Output_init_boundary`.
- Whether a publisher made with Publishers.Output.init(upstream:range:) behaves as the one
  output(in:) returns: the events of both for the same elements: `Output_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.PrefixWhile.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back: `PrefixWhile_init_values`
  and a holdout probe.
- What Publishers.PrefixWhile.init(upstream:predicate:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `PrefixWhile_init_boundary`.
- Whether a publisher made with Publishers.PrefixWhile.init(upstream:predicate:) behaves as the one
  prefix(while:) returns: the events of both for the same elements:
  `PrefixWhile_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.TryPrefixWhile.init(upstream:predicate:)
  receives, and what the publishers given are asked for and handed back:
  `TryPrefixWhile_init_values` and a holdout probe.
- What Publishers.TryPrefixWhile.init(upstream:predicate:) does at the call: whether it subscribes
  to a publisher or runs anything before a subscriber arrives, and what a subscriber receives when
  the upstream then finishes without an element: `TryPrefixWhile_init_boundary`.
- Whether a publisher made with Publishers.TryPrefixWhile.init(upstream:predicate:) behaves as the
  one tryPrefix(while:) returns: the events of both for the same elements:
  `TryPrefixWhile_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.Concatenate.init(prefix:suffix:) receives,
  and what the publishers given are asked for and handed back: `Concatenate_init_values` and a
  holdout probe.
- What Publishers.Concatenate.init(prefix:suffix:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `Concatenate_init_boundary`.
- Whether a publisher made with Publishers.Concatenate.init(prefix:suffix:) behaves as the one
  append(_:) with a publisher returns: the events of both for the same elements:
  `Concatenate_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.DropUntilOutput.init(upstream:other:)
  receives, and what the publishers given are asked for and handed back:
  `DropUntilOutput_init_values` and a holdout probe.
- What Publishers.DropUntilOutput.init(upstream:other:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `DropUntilOutput_init_boundary`.
- Whether a publisher made with Publishers.DropUntilOutput.init(upstream:other:) behaves as the one
  drop(untilOutputFrom:) returns: the events of both for the same elements:
  `DropUntilOutput_init_same_as_operator`.
- What a subscriber of a publisher made with Publishers.PrefixUntilOutput.init(upstream:other:)
  receives, and what the publishers given are asked for and handed back:
  `PrefixUntilOutput_init_values` and a holdout probe.
- What Publishers.PrefixUntilOutput.init(upstream:other:) does at the call: whether it subscribes to
  a publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  upstream then finishes without an element: `PrefixUntilOutput_init_boundary`.
- Whether a publisher made with Publishers.PrefixUntilOutput.init(upstream:other:) behaves as the
  one prefix(untilOutputFrom:) returns: the events of both for the same elements:
  `PrefixUntilOutput_init_same_as_operator`.
- Whether Publishers.Drop.init(upstream:count:) returns a publisher for a negative count, and the
  count that publisher holds: `Drop_init_count_negative_made`.
- Whether Publishers.Output.init(upstream:range:) returns a publisher for a range whose lower
  bound is zero, and the range that publisher holds: `Output_init_zero_lower_made`.
- Whether Publishers.Output.init(upstream:range:) returns a publisher for a range of one index
  whose upper bound is the greatest an Int holds, and the range that publisher holds:
  `Output_init_upper_int_max_made`.
- Whether Publishers.Output.init(upstream:range:) returns a publisher for a range of one index
  whose upper bound is one below the greatest an Int holds, and the range that publisher holds:
  `Output_init_upper_below_int_max_made`.
- What a publisher made with Publishers.Output.init(upstream:range:) from an empty range does:
  whether it subscribes to the upstream, and when its subscriber receives the end:
  `Output_init_empty_range`.

Properties
- What Publishers.FirstWhere.predicate of a publisher first(where:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_FirstWhere_predicate`.
- What Publishers.FirstWhere.predicate gives for the element at which the closure given changes its
  answer: the answer of the closure given or its opposite: `prop_FirstWhere_predicate_boundary`.
- What Publishers.FirstWhere.predicate of a publisher made with the initializer gives when it is
  called: `prop_FirstWhere_predicate_from_init`.
- What Publishers.TryFirstWhere.predicate of a publisher tryFirst(where:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_TryFirstWhere_predicate`.
- What Publishers.TryFirstWhere.predicate gives for the element at which the closure given changes
  its answer: the answer of the closure given or its opposite:
  `prop_TryFirstWhere_predicate_boundary`.
- What Publishers.TryFirstWhere.predicate of a publisher made with the initializer gives when it is
  called: `prop_TryFirstWhere_predicate_from_init`.
- Whether an error the closure given throws passes out of Publishers.TryFirstWhere.predicate
  unchanged: `prop_TryFirstWhere_predicate_throws`.
- What Publishers.LastWhere.predicate of a publisher last(where:) returned gives when it is called:
  the result of the closure given, and whether the closure given runs: `prop_LastWhere_predicate`.
- What Publishers.LastWhere.predicate gives for the element at which the closure given changes its
  answer: the answer of the closure given or its opposite: `prop_LastWhere_predicate_boundary`.
- What Publishers.LastWhere.predicate of a publisher made with the initializer gives when it is
  called: `prop_LastWhere_predicate_from_init`.
- What Publishers.TryLastWhere.predicate of a publisher tryLast(where:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_TryLastWhere_predicate`.
- What Publishers.TryLastWhere.predicate gives for the element at which the closure given changes
  its answer: the answer of the closure given or its opposite:
  `prop_TryLastWhere_predicate_boundary`.
- What Publishers.TryLastWhere.predicate of a publisher made with the initializer gives when it is
  called: `prop_TryLastWhere_predicate_from_init`.
- Whether an error the closure given throws passes out of Publishers.TryLastWhere.predicate
  unchanged: `prop_TryLastWhere_predicate_throws`.
- What Publishers.DropWhile.predicate of a publisher drop(while:) returned gives when it is called:
  the result of the closure given, and whether the closure given runs: `prop_DropWhile_predicate`.
- What Publishers.DropWhile.predicate gives for the element at which the closure given changes its
  answer: the answer of the closure given or its opposite: `prop_DropWhile_predicate_boundary`.
- What Publishers.DropWhile.predicate of a publisher made with the initializer gives when it is
  called: `prop_DropWhile_predicate_from_init`.
- What Publishers.TryDropWhile.predicate of a publisher tryDrop(while:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_TryDropWhile_predicate`.
- What Publishers.TryDropWhile.predicate gives for the element at which the closure given changes
  its answer: the answer of the closure given or its opposite:
  `prop_TryDropWhile_predicate_boundary`.
- What Publishers.TryDropWhile.predicate of a publisher made with the initializer gives when it is
  called: `prop_TryDropWhile_predicate_from_init`.
- Whether an error the closure given throws passes out of Publishers.TryDropWhile.predicate
  unchanged: `prop_TryDropWhile_predicate_throws`.
- What Publishers.Output.range holds after output(in:) with a half-open range: the bounds given or
  others: `prop_Output_range`.
- What Publishers.Output.range holds after output(in:) with an empty range:
  `prop_Output_range_boundary`.
- What Publishers.Output.range holds after prefix(_:) with a count of two: its lower and upper
  bound: `prop_Output_range_of_prefix`.
- What Publishers.Output.range holds after prefix(_:) with a count of zero: its lower and upper
  bound: `prop_Output_range_of_prefix_zero`.
- What Publishers.Output.range holds after output(at:) with an index of two: its lower and upper
  bound: `prop_Output_range_of_output_at`.
- What Publishers.Output.range holds after output(at:) with an index of zero: its lower and upper
  bound: `prop_Output_range_of_output_at_zero`.
- What Publishers.Output.range holds after output(in:) with a closed range: its lower and upper
  bound: `prop_Output_range_of_closed`.
- What Publishers.Output.range holds after output(in:) with a range that has a lower bound only: its
  lower and upper bound: `prop_Output_range_of_partial_from`.
- What Publishers.Output.range holds after output(in:) with a range through an upper bound: its
  lower and upper bound: `prop_Output_range_of_partial_through`.
- What Publishers.Output.range holds after output(in:) with a range up to an upper bound: its lower
  and upper bound: `prop_Output_range_of_partial_up_to`.
- What Publishers.PrefixWhile.predicate of a publisher prefix(while:) returned gives when it is
  called: the result of the closure given, and whether the closure given runs:
  `prop_PrefixWhile_predicate`.
- What Publishers.PrefixWhile.predicate gives for the element at which the closure given changes its
  answer: the answer of the closure given or its opposite: `prop_PrefixWhile_predicate_boundary`.
- What Publishers.PrefixWhile.predicate of a publisher made with the initializer gives when it is
  called: `prop_PrefixWhile_predicate_from_init`.
- What Publishers.TryPrefixWhile.predicate of a publisher tryPrefix(while:) returned gives when it
  is called: the result of the closure given, and whether the closure given runs:
  `prop_TryPrefixWhile_predicate`.
- What Publishers.TryPrefixWhile.predicate gives for the element at which the closure given changes
  its answer: the answer of the closure given or its opposite:
  `prop_TryPrefixWhile_predicate_boundary`.
- What Publishers.TryPrefixWhile.predicate of a publisher made with the initializer gives when it is
  called: `prop_TryPrefixWhile_predicate_from_init`.
- Whether an error the closure given throws passes out of Publishers.TryPrefixWhile.predicate
  unchanged: `prop_TryPrefixWhile_predicate_throws`.
- What the sequence publisher that Publishers.Concatenate.prefix holds after prepend(_:) with
  elements contains, and whether anything ran: `prop_Concatenate_prefix_boundary`.
- What the sequence publisher that Publishers.Concatenate.suffix holds after append(_:) with
  elements contains, and whether anything ran: `prop_Concatenate_suffix_boundary`.

Equality
- Whether a publisher output(in:) returned over Just for a half-open range is equal to one made with
  the initializer from an equal upstream and the same range: `output_equal_from_operator`.
- Whether the publisher prefix(_:) returns for a count of two is equal to the one output(in:)
  returns for the range from zero up to two: `prefix_equal_output_in`.
- Whether the publisher output(at:) returns for the index two is equal to the one output(in:)
  returns for the range of that one index: `output_at_equal_output_in`.

## Answers of the oracle run

What the goldens of the public probes show and the implementation follows. "The battery" means
the probes named above for the operator; a probe is named when one golden settles the point.

Documented statements the simulator contradicts (PROMPT.md §3):
- [first] says the upstream is asked for an unlimited number once the subscriber requested at
  least one; the simulator asks for it when the subscriber receives its subscription, before any
  request (`first_demand_in_steps`; the same for `last()` and the four closure forms,
  `last_demand_in_steps`).
- [dropUntil] says the subscription to the second publisher is cancelled after its element; the
  simulator cancels nothing then (`drop_until_output_values`, `drop_until_output_other_sends_twice`).

`first()`, `first(where:)`, `tryFirst(where:)`, `last()`, `last(where:)`, `tryLast(where:)`
- The operator subscribes one object to the upstream that is also the subscription of its
  subscriber; once the subscriber has it, the upstream is asked for an unlimited number and no
  request of the subscriber is passed on (`first_demand_in_steps`). Every element is handed back
  no demand (`first_values`, `last_values`).
- The first forms decide at the element that matches: they cancel the upstream, then publish it and
  finish if the subscriber requested anything, otherwise at its first request
  (`first_values`, `first_end_without_demand`, `first_where_values`). The last forms publish the
  last matching element with the end of the upstream, or at the first request after it
  (`last_values`, `last_end_without_demand`). A failure of the upstream or of the closure is passed
  on at once, the latter after the upstream is cancelled (`last_failure_without_demand`,
  `try_first_where_throws`, `try_last_where_throws_without_demand`); once decided, a later failure
  is ignored (`first_failure_without_demand`).
- An element or a completion before the subscription is ignored and the subscription handed over
  later is used (`first_value_before_subscription`, `first_completion_before_subscription`); a
  second subscription is cancelled (`first_second_subscription`); nothing passes after the end or
  a `cancel()` made while the upstream runs (`first_after_completion`, `first_cancel`,
  `first_request_after_result`).
- A `cancel()` made while a result waits for the first request does not withdraw it: that request
  still publishes it. The simulator recorded it for the fuzzer's regression cases
  `conformance/regressions/Combine/s13894.json` (`first()`, no initial demand, an element,
  `cancel()`, `request(.max(1))`: the element and the end) and
  `conformance/regressions/Combine/s10004.json` (`first(where:)`, no initial demand, the end of the
  upstream, `cancel()`, `request(.max(2))`: the end). These are the only observations of it: the
  cases log what the subscriber receives and nothing of what the upstream is handed, and no public
  probe has this sequence. In `first_cancel_twice`, which the "Unspecified" item on a request after
  `cancel()` names, the subscriber asks for everything at once, so the result is delivered before
  the first `cancel()` and nothing waits. What is not observed is under "Not probed".
- A closure runs outside any lock with the state as it stood when its element arrived: an element
  sent from inside the closure is handled first, and when both match the outer element then
  replaces it for `last(where:)` (`last_where_closure_sends_element`); a result decided while the upstream finished
  inside the closure is still delivered (`first_where_closure_finishes_upstream`).
- Text and playground description `First`, `TryFirst` (for `first(where:)`), `TryFirstWhere`,
  `Last`, `LastWhere`, `TryLastWhere`; mirror children `downstream`, `result`, `initial`,
  `status` (`first_where_subscription_identity`, `first_inner_mirror`).

`dropFirst(_:)`
- The subscriber receives the subscription before the upstream is subscribed to; its requests wait
  for the upstream's subscription, which is then asked for them plus the count (`drop_first_values`,
  `drop_first_demand_in_steps`, `drop_first_more_than_demand`); later requests pass unchanged.
- The first `count` elements are handed back no demand, also one before the subscription or after
  `cancel()` (`drop_first_value_before_subscription`, `drop_first_cancel_before_elements`); every
  other element and every completion is passed on, also after a completion or `cancel()`
  (`drop_first_after_completion`, `drop_first_cancel`). A completion or `cancel()` lets go of the
  upstream's subscription (`drop_first_request_after_result`, `drop_first_cancel_twice`); one handed
  over after a completion is used (`drop_first_completion_before_subscription`).
- Subscribing with a negative count traps (see "Ended the process"). Text `Drop`, no mirror children.

`drop(while:)`, `tryDrop(while:)`, `prefix(while:)`, `tryPrefix(while:)`
- The subscriber receives the subscription once the upstream handed one over; requests pass
  unchanged and elements are delivered whatever was requested (`drop_while_demand_in_steps`,
  `drop_while_end_without_demand`).
- Dropping hands back a demand of one per element and stops at the first false, after which the
  closure is not called again (`drop_while_values`, `try_drop_while_throws_after_decided`); the
  prefix forms cancel the upstream and finish at the first false (`prefix_while_values`). A throw
  cancels the upstream and fails (`try_drop_while_throws`, `try_prefix_while_throws`).
- An element whose closure was running when the operator ended is still handled by the answer
  (`drop_while_closure_finishes_upstream`, `prefix_while_closure_sends_element`).
- For the drop forms an element or a completion before the subscription is ignored
  (`drop_while_value_before_subscription`, `drop_while_completion_before_subscription`); for the
  prefix forms it traps (see "Ended the process"). Nothing passes after the end or `cancel()`.
- Text `DropWhile`, `TryDropWhile` with no mirror children; `PrefixWhile`, `TryPrefixWhile` with the
  child `downstream`.

`prefix(_:)`, `output(at:)`, `output(in:)`
- Requests pass unchanged once the upstream handed over a subscription (`output_at_demand_in_steps`).
  Every element counts, also one before the subscription, after a completion, or after `cancel()`:
  one before the range is handed back a demand of one, one in the range is delivered, and the last
  one of the range, or the first one after an empty range, cancels the upstream and finishes while
  its subscription is held (`output_at_values`, `prefix_value_before_subscription`,
  `output_at_cancel`, `output_at_after_completion`, `prefix_zero`, `output_in_empty_range`).
- A completion is passed on only while the upstream's subscription is held, and lets go of it; one
  before the subscription is ignored and the later subscription is used
  (`output_at_completion_before_subscription`, `output_at_upstream_failure`).
- `output(in:)` takes the range relative to `0..<Int.max` (`prop_Output_range_of_partial_from`,
  `prop_Output_range_of_closed`). Text `Output`, no mirror children.

`append(_:)`, `prepend(_:)` (`Publishers.Concatenate`)
- The prefix is subscribed to first; its first subscription gives the subscriber its subscription.
  Requests go to the side that runs; the elements of the prefix are delivered only against the
  demand not yet used and the others are handed back no demand (`append_publisher_more_than_demand`,
  `append_publisher_returned_demand`). The upstream's elements are delivered as they arrive
  (`append_publisher_values`, the reading left open under "Decisions taken from the pages").
- When the prefix finishes the suffix is subscribed to with the same subscriber object and asked
  for the demand left (`append_publisher_demand_carried`, `append_publisher_suffix_late_subscription`,
  `append_publisher_suffix_inner_identity`); its elements are delivered whatever was requested
  (`prepend_publisher_more_than_demand`). A failure of the prefix, or a completion of the suffix, is
  passed on and ends it (`append_publisher_prefix_fails`, `append_publisher_suffix_fails`).
- Events of a side that is not the one running, or that has not handed over a subscription, are
  ignored (`append_publisher_prefix_element_after_finish`, `prepend_publisher_late_subscription`,
  `append_publisher_completion_before_subscription`); `cancel()` cancels the running side and ends
  it (`append_publisher_cancel_during_suffix`, `append_publisher_cancel_then_prefix_finishes`).
- Text `Concatenate` and no mirror children for both objects; what is subscribed to the sides is not
  a subscription (`append_publisher_inner_describable`).

`drop(untilOutputFrom:)`
- The subscriber receives the subscription first, then the second publisher and then the upstream
  are subscribed to; requests wait for the upstream's subscription and then pass
  (`drop_until_output_values`, `drop_until_output_demand_in_steps`). The second publisher is asked
  for one element; its first element, even one before its subscription, lets the upstream's elements
  through, which are delivered whatever was requested (`drop_until_output_other_value_before_subscription`,
  `drop_until_output_end_without_demand`). Before it, elements are handed back no demand.
- A completion of the second publisher before its element cancels the upstream and is passed on,
  and a later completion of the upstream is passed on again (`drop_until_output_other_finishes`,
  `drop_until_output_other_fails`); one after its element is ignored
  (`drop_until_output_other_fails_after_element`).
- A completion of the upstream is passed on, also before its subscription, after which a
  subscription it hands over is cancelled (`drop_until_output_completion_before_subscription`);
  requests and `cancel()` still reach it afterwards (`drop_until_output_request_after_result`).
  `cancel()` cancels the upstream and a second publisher that has not sent
  (`drop_until_output_cancel_before_elements`). Text `DropUntilOutput`, no mirror children, for both
  objects, which share an identifier (`drop_until_output_other_inner_identity`).

`prefix(untilOutputFrom:)`
- The second publisher is subscribed to first and asked for one element, then the upstream; the
  subscriber receives its subscription when the upstream hands one over, and requests pass
  (`prefix_until_output_values`). The first element of the second publisher after its subscription
  cancels the upstream and finishes, also for a subscriber that has no subscription yet
  (`prefix_until_output_sequence_demand`); an element before that subscription and its completions
  are ignored (`prefix_until_output_other_value_before_subscription`, `prefix_until_output_other_finishes`).
- A completion of the upstream cancels the second publisher and is passed on; before the upstream's
  subscription it is not passed on and a later subscription is cancelled
  (`prefix_until_output_completion_before_subscription`). Nothing passes after the end or `cancel()`.
- Neither object has a text, a mirror, or a playground description of its own
  (`prefix_until_output_inner_describable`, `prefix_until_output_subscription_describable`).

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformances, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types and records one value, so that a build on the Mac confirms the signature and a
build on Linux confirms the declaration:
`compile_Publisher_first`, `compile_Publisher_first_where`, `compile_Publisher_try_first_where`,
  `compile_Publisher_last`, `compile_Publisher_last_where`, `compile_Publisher_try_last_where`,
  `compile_Publisher_drop_first`, `compile_Publisher_drop_while`,
  `compile_Publisher_try_drop_while`, `compile_Publisher_prefix`, `compile_Publisher_prefix_while`,
  `compile_Publisher_try_prefix_while`, `compile_Publisher_output_at`,
  `compile_Publisher_output_in`, `compile_Publisher_append_elements`,
  `compile_Publisher_append_sequence`, `compile_Publisher_append_publisher`,
  `compile_Publisher_prepend_elements`, `compile_Publisher_prepend_sequence`,
  `compile_Publisher_prepend_publisher`, `compile_Publisher_drop_until_output`,
  `compile_Publisher_prefix_until_output`, `compile_type_First`, `compile_conformances_First`,
  `compile_First_init`, `compile_First_upstream`, `compile_First_equal`, `compile_type_FirstWhere`,
  `compile_conformances_FirstWhere`, `compile_FirstWhere_init`, `compile_FirstWhere_upstream`,
  `compile_FirstWhere_predicate`, `compile_type_TryFirstWhere`,
  `compile_conformances_TryFirstWhere`, `compile_TryFirstWhere_init`,
  `compile_TryFirstWhere_upstream`, `compile_TryFirstWhere_predicate`, `compile_type_Last`,
  `compile_conformances_Last`, `compile_Last_init`, `compile_Last_upstream`, `compile_Last_equal`,
  `compile_type_LastWhere`, `compile_conformances_LastWhere`, `compile_LastWhere_init`,
  `compile_LastWhere_upstream`, `compile_LastWhere_predicate`, `compile_type_TryLastWhere`,
  `compile_conformances_TryLastWhere`, `compile_TryLastWhere_init`, `compile_TryLastWhere_upstream`,
  `compile_TryLastWhere_predicate`, `compile_type_Drop`, `compile_conformances_Drop`,
  `compile_Drop_init`, `compile_Drop_upstream`, `compile_Drop_count`, `compile_Drop_equal`,
  `compile_type_DropWhile`, `compile_conformances_DropWhile`, `compile_DropWhile_init`,
  `compile_DropWhile_upstream`, `compile_DropWhile_predicate`, `compile_type_TryDropWhile`,
  `compile_conformances_TryDropWhile`, `compile_TryDropWhile_init`, `compile_TryDropWhile_upstream`,
  `compile_TryDropWhile_predicate`, `compile_type_Output`, `compile_conformances_Output`,
  `compile_Output_init`, `compile_Output_upstream`, `compile_Output_range`, `compile_Output_equal`,
  `compile_type_PrefixWhile`, `compile_conformances_PrefixWhile`, `compile_PrefixWhile_init`,
  `compile_PrefixWhile_upstream`, `compile_PrefixWhile_predicate`, `compile_type_TryPrefixWhile`,
  `compile_conformances_TryPrefixWhile`, `compile_TryPrefixWhile_init`,
  `compile_TryPrefixWhile_upstream`, `compile_TryPrefixWhile_predicate`, `compile_type_Concatenate`,
  `compile_conformances_Concatenate`, `compile_Concatenate_init`, `compile_Concatenate_prefix`,
  `compile_Concatenate_suffix`, `compile_Concatenate_equal`, `compile_type_DropUntilOutput`,
  `compile_conformances_DropUntilOutput`, `compile_DropUntilOutput_init`,
  `compile_DropUntilOutput_upstream`, `compile_DropUntilOutput_other`,
  `compile_DropUntilOutput_equal`, `compile_type_PrefixUntilOutput`,
  `compile_conformances_PrefixUntilOutput`, `compile_PrefixUntilOutput_init`,
  `compile_PrefixUntilOutput_upstream`, `compile_PrefixUntilOutput_other`.

## Probes and holdout

965 public probes, 101 of them compile probes, and 251 holdout probes (20.6% of the
1216). The section above has 787 Unspecified items, each with its public probe. Every
operator has the battery listed above (a plain case, the boundaries of demand, completion, and
cancellation, and uses with `Publishers.Sequence`, `PassthroughSubject`, and `sink`); every
initializer has a plain case, a boundary, and a comparison with its operator (`<Type>_init_values`,
`_init_boundary`, `_init_same_as_operator`); every property has a plain case, a boundary, and a
use with another API (`prop_<Type>_<property>`, `_boundary`, and `_from_init` or
`_subscribed_directly`); every `==` has a case of equal publishers, one or two of unequal ones, and
one against a publisher an operator returned.

Every holdout probe is the sibling of one public probe: the same statements with other elements
(11 to 15), other counts, indices, ranges, and demands, and the other error, and its header names
that public probe. The 251 public probes that have a sibling are the 245 marked "and a
holdout probe" above, together with these 6 that record documented statements only:
`first_equal_same`, `last_equal_same`, `drop_first_equal_same`, `output_equal_same`,
  `concatenate_equal_same`, `drop_until_output_equal_same`.
No behavior is observed by the holdout alone.

## Ended the process

Oracle observations of the public probes that ended the oracle host's process (R64 of
`.claude/agents/nashi-probe-author.md`). The probes were discarded; the probes named beside each
case have goldens and bound it. Where the log of the run carried no fatal-error line, none is
described.

1. Making a `Publishers.Output` from a negative position.
   - Calls: `output(at:)`, `output(in:)` with a half-open range, `prefix(_:)`, and
     `Publishers.Output.init(upstream:range:)`. The process ended inside the call, before a
     publisher was returned; the log has no fatal-error line.
   - Receiver and state: the logging publisher of the probes, to which nothing had subscribed (for
     the initializer it is the `upstream` argument).
   - Inputs recorded: the index -1; the range -1 up to 2, for the operator and for the
     initializer; the count -1.
   - Precondition: the index of `output(at:)` is not negative, the lower bound of the range of
     `output(in:)` and of the initializer is not negative, and the count of `prefix(_:)` is not
     negative. The pages cited under Sources state none of these; the recorded cases meet them and
     no golden contradicts them.
   - Bounded by: `output_at_zero`, `prop_Output_range_of_output_at_zero`, `output_in_from_zero`,
     `Output_init_zero_lower_made`, `prefix_zero`, `prop_Output_range_of_prefix_zero`, and the
     empty ranges of `output_in_empty_range` and `Output_init_empty_range`.
   - Discarded: `output_at_negative_made`, `output_at_negative_elements`,
     `output_in_negative_lower_made`, `output_in_negative_lower_elements`,
     `Output_init_negative_lower_made`, `prefix_negative_made`, `prefix_negative_elements`. The
     `_elements` probes made the same call and went no further than the `_made` ones.
2. `output(at:)` with one of the two greatest indices.
   - Call: `output(at:)`. The process ended inside the call; the log has no fatal-error line.
   - Receiver and state: the logging publisher, to which nothing had subscribed.
   - Inputs recorded: the greatest `Int`, and the `Int` one below it.
   - Precondition: the index is at most the greatest `Int` less two. The pages state none; the
     two recorded cases meet it and no golden contradicts it.
   - Bounded by: `output_at_int_max_minus_two_made` (the nearest index, which returns a publisher
     of that index alone), `output_at_two_to_62_made`, `output_at_two_to_32_made`,
     `output_at_million_made`; and by `Output_init_upper_int_max_made`,
     `Output_init_upper_below_int_max_made`, and `output_in_upper_int_max_made`, which show that
     the initializer and `output(in:)` accept ranges that end at the greatest `Int` and one below
     it, so the precondition is one of `output(at:)` and not of the range.
   - Discarded: `output_at_int_max_made`, and three probes written after the first run to find the
     boundary, of the index one below the greatest (made only, made with the bounds compared, and
     subscribed with two elements and an end).
3. Subscribing to a `Publishers.Drop` whose count is negative.
   - Call: `subscribe(_:)` on the publisher (which reaches its `receive(subscriber:)`). The
     process ended inside the call; the log has no fatal-error line.
   - Receiver and state: the `Publishers.Drop` that `dropFirst(_:)` returned, and the one
     `Publishers.Drop.init(upstream:count:)` returned, over the logging publisher, with no earlier
     subscriber. Making either publisher does not end the process.
   - Inputs recorded: the count -1, with a subscriber that requests nothing in
     `receive(subscription:)` (both publishers) and with one that requests without limit there
     (the one of `dropFirst(_:)`).
   - Precondition: the count of the `Publishers.Drop` that is subscribed to is not negative. The
     pages state none; the recorded cases meet it and no golden contradicts it. What the publisher
     had reached when the process ended (whether it had subscribed to the upstream or handed its
     subscriber a subscription) is not observed.
   - Bounded by: `drop_first_count_negative_made` and `Drop_init_count_negative_made` (one step
     short: the publisher exists and holds the count -1, and nothing has run), and
     `drop_first_count_zero` (the nearest count).
   - Discarded: `drop_first_count_negative_elements`, and five probes written after the first run
     to find the step: subscribing without a request to either publisher, then a request of one,
     an unlimited request at subscription, and a first element. All ended at the subscription.
4. An element or a completion before a subscription, for `prefix(while:)` and `tryPrefix(while:)`.
   - Calls: `receive(_:)` and `receive(completion:)`, with `.finished` and with a failure, on the
     subscriber that the operator handed to its upstream. The log of each run has a fatal-error
     line that reports an invalid state: for the element, a value received before a subscription;
     for the two completions, a completion received before a subscription.
   - Receiver and state: the subscriber `Publishers.PrefixWhile` or `Publishers.TryPrefixWhile`
     gave to the logging publisher in `receive(subscriber:)`, to which the upstream had not yet
     handed a subscription; the operator had one subscriber, which had received nothing.
   - Inputs recorded: the element 1; `.finished`; `.failure` of the probe's error.
   - Precondition: the upstream hands the operator a subscription before it sends it an element
     or a completion. The pages cited under Sources do not state it for these operators; the
     six recorded cases meet it (each sent an event with no subscription handed over) and no
     golden contradicts it.
   - Bounded by: `prefix_while_late_subscription` and `try_prefix_while_late_subscription` (one
     step short: their first record is taken while the operator waits for the subscription, and
     elements after the late subscription are handled as usual),
     `prefix_while_end_after_late_subscription`, `prefix_while_failure_after_late_subscription`,
     `try_prefix_while_end_after_late_subscription`, and
     `try_prefix_while_failure_after_late_subscription` (the same completions as the first event
     after the late subscription).
   - Discarded: `prefix_while_value_before_subscription`,
     `prefix_while_completion_before_subscription`, `prefix_while_failure_before_subscription`,
     and the three `try_prefix_while_` probes of the same names.
   - The `_value_before_subscription`, `_completion_before_subscription`, and
     `_failure_before_subscription` probes of the other operators of this area have goldens, so
     this precondition holds for these two operators only.

## Not probed

- The values of the children of the mirrors (the probes record the labels and the display style).
  Inputs that would settle it: `<operator>_subscription_mirror` and `<operator>_inner_mirror`
  recording `"\(child.value)"` after two elements.
- `append(_:)` and `prepend(_:)` with elements and with a sequence outside their shorter battery:
  a demand returned from `receive(_:)`, elements and completions without demand, repeated
  cancellation, requests after the end, events after a completion, events before a subscription,
  a second subscription, the subscription and what is subscribed to the upstream, and release of
  the subscriber. Inputs that would settle it: the scenarios of `append_publisher_*` and
  `prepend_publisher_*` with `append(8, 9)`, `append(8...9)`, `prepend(8, 9)`, and
  `prepend(8...9)` in place of the publisher.
- A request of `.none` to the subscription a subscriber of any of the operators receives. Inputs
  that would settle it: the logging publisher, a subscriber that requests nothing, then
  `request(.none)`, before and after the upstream finished.
- A subscriber that requests or cancels from inside its own `receive(subscription:)`,
  `receive(_:)`, or `receive(completion:)` while the operator is delivering to it. Inputs that
  would settle it: the subscriber of the battery with a `receive(_:)` that calls
  `request(.max(1))` or `cancel()` on the subscription it holds, over the logging publisher.
- A closure that makes the upstream fail, that sends more than one element, or that cancels the
  subscriber's subscription while it runs, and a closure of a `try` operator that throws after it
  made the upstream send or finish. Inputs that would settle it: `<operator>_closure_sends_element`
  and `<operator>_closure_finishes_upstream` with `.failure(.boom)`, without the flag that stops
  the closure from sending again, with `cancel()` in place of the send, and with a `throw` after
  the send.
- A closure that sends into the upstream when the upstream is a `PassthroughSubject` and not the
  logging publisher. Inputs that would settle it: `first_where_closure_sends_element` with a
  subject as the upstream and `subject.send` in the closure.
- A second publisher that sends into the upstream, or an upstream that sends into the second
  publisher, from inside `receive(_:)` of the operator's subscribers, and one object given as both
  publishers of `drop(untilOutputFrom:)`, `prefix(untilOutputFrom:)`, `append(_:)`, or
  `prepend(_:)`. Inputs that would settle it: a logging publisher whose `receive(subscriber:)`
  sends an element to the other one, and `source.append(source)`.
- `prefix(untilOutputFrom:)` with a second publisher whose failure type differs from that of the
  upstream and that fails (the probes use the same failure type for both; `compile_Publisher_prefix_until_output`
  checks that another one is accepted). Inputs that would settle it:
  `prefix_until_output_other_fails` with a second publisher of another error type.
- `output(in:)` with a closed range or a range through an upper bound that ends at the greatest
  `Int`, `dropFirst(_:)` and `prefix(_:)` with the greatest `Int`, and demands so large that the
  sum of a demand and a count would not fit an `Int`. Inputs that would settle it:
  `source.output(in: 0...Int.max)`, `source.dropFirst(Int.max)` with a subscriber that requests
  `.max(Int.max)`.
- What a subscriber receives from the publishers of the greatest bounds that can be made
  (`output(at: Int.max - 2)`, `output(in: 0..<Int.max)`, and the initializer with a range that ends
  at the greatest `Int`): the probes stop after the publisher was made. Inputs that would settle
  it: `output_at_int_max_minus_two_made` and `output_in_upper_int_max_made` with a subscriber and
  two elements and an end.
- A negative position reached another way than the cases of "Ended the process": `output(in:)`
  with a closed or a partial range whose bounds are negative, and a range that is negative and
  empty. These are reached only by analogy (which leaves them not probed). Inputs that would settle
  it: `source.output(in: (-2)...(-1))`, `source.output(in: ...(-1))`,
  `source.output(in: (-1)..<(-1))`, each stopping after the call.
- Whether `last()`, `last(where:)`, and `tryLast(where:)` keep one element or all of them while the
  upstream runs (no public API shows it).
- A `cancel()` between the result and the first request for `tryFirst(where:)`, `last()`,
  `last(where:)`, and `tryLast(where:)`, for `first(where:)` after an element that matched, and
  for `first()` after an upstream that ended without an element. No source decides these forms.
  The two recorded cases (`conformance/regressions/Combine/s13894.json`, `s10004.json`) cover an
  element held by `first()` and a bare end held by `first(where:)`; the implementation gives the
  other forms the same answer, the result published at the first request, because that is the
  only recorded answer to a `cancel()` that finds a result waiting and no observation tells the
  forms apart. The `last` forms differ from the recorded cases in holding an element together
  with the end of an upstream that ended by itself. Inputs that would settle it:
  `<operator>_end_without_demand` with `cancel()` on the subscriber's subscription before the
  request, with and without a matching element.
- What the upstream is handed by a `cancel()` that finds a result waiting. In both recorded cases
  the upstream has ended or `first()` has cancelled it before that `cancel()`, and the
  implementation passes it nothing more, as it does for a `cancel()` after the delivery
  (`first_request_after_result`). Inputs that would settle it: `first_where_end_without_demand`
  and `first_end_without_demand` with an element, each with `cancel()` on the subscriber's
  subscription before the request, recording the events of the upstream's subscription.
- Delivery from more than one thread at a time. Inputs that would settle it: none that a probe of
  one second can make deterministic.
- `!=` of the six `Equatable` types beyond the `_equal_same` and `_equal_different_*` probes, and
  `==` over upstreams whose own `==` has side effects. Inputs that would settle it: an upstream of
  the probe whose `==` logs its operands.
- Choices the implementation makes where no golden decides (R62 of
  `.claude/agents/nashi-implementer.md`), each the reading that assumes the least:
  - `dropFirst(0)` with a subscriber that has requested nothing asks the upstream for nothing when
    it hands over its subscription. Inputs that would settle it: `source.dropFirst(0)` with
    `initial: nil`, recording the events after subscribing.
  - `dropFirst(_:)` and `drop(untilOutputFrom:)` cancel a subscription the upstream hands over after
    the subscriber called `cancel()`; `dropFirst(_:)`, `prefix(_:)`, `output(at:)`, and
    `output(in:)` use one handed over after the upstream completed, without handing the subscriber
    a second subscription. Inputs that would settle it: `cancel()` and then
    `source.subscription?(source.link)` over `handsOver: false`, and a completion followed by
    `source.subscription?(second)`.
  - `last(where:)` and `tryLast(where:)` keep an element sent from inside the closure that matches
    when the outer element does not, since the documentation says the last element for which the
    closure returned true is published. Inputs that would settle it: `source.last { x in if x == 1
    { source.send(3) }; return x >= 3 }`, `source.send(1)`, `source.send(completion: .finished)`
    with unlimited demand, recording the values and the completion.
  - `drop(untilOutputFrom:)` ignores a completion of the second publisher after the upstream
    completed or after `cancel()`, and cancels a subscription the second publisher hands over after
    `cancel()`. Inputs that would settle it: `source.send(completion: .finished)` and then
    `other.send(completion: .finished)`; `cancel()` and then `other.subscription?(other.link)` over
    `handsOver: false`.
