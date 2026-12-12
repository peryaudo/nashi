<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Combining

Spec memo for the operators of `Publisher` that put the elements of several publishers into one
stream (the six `combineLatest`, the eight `merge(with:)`, the six `zip`) and the fourteen
publishers they return (`Publishers.CombineLatest`, `CombineLatest3`, `CombineLatest4`, `Merge`,
`Merge3` to `Merge8`, `MergeMany`, `Zip`, `Zip3`, `Zip4`), with the `merge(with:)` that the merge
publishers declare for themselves (PROMPT.md §7.6 step 2). Every statement is an own-words summary
of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Combining/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The oracle has run: every public probe named below has a golden under
`conformance/goldens/Combine/Combining/` except `combine_latest_same_subject`, which
`conformance/quarantine.txt` lists because its three runs did not agree. No public probe ended the
oracle host's process. The answers to the Unspecified items are in the goldens, and "Answers of the
oracle run" below states, per operator, the ones the implementation under `Sources/Combine/` uses,
each with a public probe whose golden shows it (R63 of `.claude/agents/nashi-implementer.md`).

## Sources

Fetched 2026-11-27, one page at a time, more than one second apart. The developer.apple.com pages
were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the lists that name the operators of the area: the latest elements of several publishers, an interleaved stream, the oldest unconsumed elements) |
| [cl2] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:) |
| [cl2t] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:_:)-1n30g |
| [cl3] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:_:)-5crqg |
| [cl3t] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:_:_:)-6ekpz |
| [cl4] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:_:_:)-48buc |
| [cl4t] | https://developer.apple.com/documentation/combine/publisher/combinelatest(_:_:_:_:) |
| [mergeSame] | https://developer.apple.com/documentation/combine/publisher/merge(with:)-7fk3a |
| [merge2] | https://developer.apple.com/documentation/combine/publisher/merge(with:)-7qt71 |
| [merge3] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:) |
| [merge4] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:_:) |
| [merge5] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:_:_:) |
| [merge6] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:_:_:_:) |
| [merge7] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:_:_:_:_:) |
| [merge8] | https://developer.apple.com/documentation/combine/publisher/merge(with:_:_:_:_:_:_:) |
| [zip2] | https://developer.apple.com/documentation/combine/publisher/zip(_:) |
| [zip2t] | https://developer.apple.com/documentation/combine/publisher/zip(_:_:)-4xn21 |
| [zip3] | https://developer.apple.com/documentation/combine/publisher/zip(_:_:)-8d7k7 |
| [zip3t] | https://developer.apple.com/documentation/combine/publisher/zip(_:_:_:)-9yqi1 |
| [zip4] | https://developer.apple.com/documentation/combine/publisher/zip(_:_:_:)-16rcy |
| [zip4t] | https://developer.apple.com/documentation/combine/publisher/zip(_:_:_:_:) |
| [CombineLatest] | https://developer.apple.com/documentation/combine/publishers/combinelatest and its member pages `init(_:_:)`, `output`, `failure`, `a`, `b`, `==(_:_:)`, `equatable-implementations` |
| [CombineLatest3] | https://developer.apple.com/documentation/combine/publishers/combinelatest3 and its member pages `init(_:_:_:)`, `output`, `failure`, `a`, `b`, `c` |
| [CombineLatest4] | https://developer.apple.com/documentation/combine/publishers/combinelatest4 and its member pages `init(_:_:_:_:)`, `output`, `failure`, `a` to `d` |
| [Merge] | https://developer.apple.com/documentation/combine/publishers/merge and its member pages `init(_:_:)`, `output`, `failure`, `a`, `b`, the six `merge(with:)` to `merge(with:_:_:_:_:_:)`, `==(_:_:)`, `equatable-implementations` |
| [Merge3] to [Merge8] | https://developer.apple.com/documentation/combine/publishers/merge3 (and `merge4` to `merge8`) and the member pages of the same names: the initializer with one unnamed parameter per publisher, `output`, `failure`, the properties `a` onwards, the `merge(with:)` forms that still fit into eight publishers (five for `Merge3` down to one for `Merge7`, none for `Merge8`), `==(_:_:)`, `equatable-implementations` |
| [MergeMany] | https://developer.apple.com/documentation/combine/publishers/mergemany and its member pages `init(_:)-1hsqd`, `init(_:)-3hrmo`, `output`, `failure`, `publishers`, `merge(with:)`, `==(_:_:)`, `equatable-implementations` |
| [Zip] | https://developer.apple.com/documentation/combine/publishers/zip and its member pages `init(_:_:)`, `output`, `failure`, `a`, `b`, `==(_:_:)`, `equatable-implementations` |
| [Zip3] | https://developer.apple.com/documentation/combine/publishers/zip3 and the member pages of the same names with `c` |
| [Zip4] | https://developer.apple.com/documentation/combine/publishers/zip4 and the member pages of the same names with `c` and `d` |

None of the fourteen type pages lists `receive(subscriber:)` among its members; the entries for it
cite the page of the requirement of `Publisher`. [CombineLatest3] and [CombineLatest4] have no page
for `==`; the requests for `==(_:_:)`, `equatable-implementations`, and `!=(_:_:)` under both
answered 404. Statements about `Publisher`, `Subscriber`, `Subscription`, and demand rest on
`docs/spec/Combine/Protocols.md`; about `sink` and `Just` on `docs/spec/Combine/Sink.md`; about
`PassthroughSubject` and `CurrentValueSubject` on `docs/spec/Combine/Subjects.md`; about
`Publishers.Sequence` on `docs/spec/Combine/Sequence.md`; about `Publishers.Map` on
`docs/spec/Combine/Mapping.md`.

## Scope

- In: the 209 entries `api-docs/Combine.json` lists under the area `Combine/Combining`: the
  20 operators of `Publisher` (three names; the overloads share a name where their labels agree and
  differ in declaration and `url`), the 14 structures, their 28 conformances (`Publisher` and
  `Equatable` for each), the 28 type aliases `Output` and `Failure`, 15 initializers (two of
  `MergeMany`), 54 properties, the 22 `merge(with:)` of the merge publishers, the operator `==` of
  the 14 types, and the 14 `receive(subscriber:)` that `Publisher` requires (recorded with
  `requirementOf` and the protocol's page).
- Everything is available from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- The forms of `combineLatest` and `zip` that take a closure return `Publishers.Map` over the
  publisher of the form without one; they add no type.
- `combineLatest` and `zip` require the same failure of all publishers and nothing of their
  outputs; `merge(with:)` requires the same output and the same failure.
- `merge(with:)` with one argument has two overloads: one for an argument of the type of the
  receiver, which returns `Publishers.MergeMany`, and a generic one, which returns
  `Publishers.Merge`. Which of them a call without a type context selects is a rule of the
  compiler; every probe states the type of the result.
- Out: `Publishers.Map` itself (`Combine/Mapping`), `flatMap` and `switchToLatest`
  (`Combine/Flattening`), `append` and `prepend` (`Combine/SequenceOperators`), and the
  scheduler-based operators (`Combine/Schedulers`, `Combine/Timing`).
- Not in `api-docs`: `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The overloads are one page each. `api-docs` has an entry per page; `combineLatest(_:_:)`,
  `combineLatest(_:_:_:)`, `zip(_:_:)`, `zip(_:_:_:)`, and `merge(with:)` each name two entries
  that differ in declaration and `url`, as the overloads of `append(_:)` are recorded in
  `Combine/SequenceOperators`.
- [CombineLatest3] and [CombineLatest4] list `Equatable` among their conformances and have no page
  for `==`. A conformance cannot be declared without the operator, so `api-docs` records `==` of
  both as a requirement of `Equatable` with that protocol's page, as `receive(subscriber:)` is
  recorded for `Publisher`. What equality means for them is Unspecified below.
- The fourteen types are declared `Equatable` where their publishers are: the page of each `==`
  states that condition, and the type pages list the conformance without it.
- `receive(subscriber:)` of each type is declared with the constraints `Publisher` requires for that
  type's output and failure; the `where` clause in `api-docs` is written from those, since no page
  states it.
- [MergeMany] constrains the second initializer with the name `Sequence`. Inside `Publishers` that
  name is the sequence publisher, so the declaration writes `Swift.Sequence`; `api-docs` keeps the
  text of the page.
- [cl2] and [cl4t] have no sentence about a failure; the other four pages of `combineLatest` say
  that the publisher fails when one of the combined publishers does. The statement is taken for all
  six, and `combine_latest_upstream_failure` and `combine_latest4_transform_upstream_failure`
  record the two forms whose pages lack it.
- The pages of `combineLatest` say both that the publisher finishes when all publishers have
  finished and that it never finishes when a publisher never publishes a value. What happens when a
  publisher finishes without ever publishing is therefore Unspecified (`*_empty`,
  `*_last_finishes_without_element`).
- [zip2] and the three type pages open by saying that zip combines the latest elements and go on to
  say that it delivers the oldest element of each publisher that was not yet consumed; the return
  values of [zip2t], [zip3t], and [zip4t] speak of the most recent value. The examples pair the
  elements in the order of their arrival, so the oldest unconsumed element is taken as the
  statement; `zip_values` records it.
- [mergeSame] has a summary and a return value only. The discussion of [merge2] names the overload
  of [mergeSame] where it means itself, and the discussion of [merge6] names the operator with one
  publisher more; the declarations leave one reading.
- The 21 pages of `merge(with:)` of [Merge] to [Merge7] give a declaration and nothing else; the
  one of [MergeMany] has the summary of [mergeSame].
- The page of `==` of [Merge] breaks off in the sentence that states the result; the pages of `==`
  of [Merge3] to [Merge8] state it (equal source publishers). Equality of `Publishers.Merge` is
  Unspecified below.
- [CombineLatest], [CombineLatest3], and [CombineLatest4] have a summary only, and their
  properties have none. The properties are taken to hold the publishers given to the initializer,
  as the parameters of the initializer are named after them.
- The parameter texts of the two initializers of [MergeMany] allow zero publishers. Nothing says
  what such a publisher does when it is subscribed to; see `merge_many_no_publishers` below.

## Documented behavior

`combineLatest` [cl2] [cl3] [cl4], `Publishers.CombineLatest` [CombineLatest],
`CombineLatest3` [CombineLatest3], `CombineLatest4` [CombineLatest4]
- Subscribes to one, two, or three further publishers and publishes a tuple of the most recent
  element of each whenever one of them publishes.
- Produces nothing until each publisher has published at least one element.
- Passes the requests of its subscriber on to all publishers, and still sends its subscriber no
  more than was requested: when the demand is not unlimited it drops elements of the publishers,
  keeping one, the most recent, for each.
- Finishes when all publishers have finished; fails when one of them fails (see the decisions for
  the pages that lack the sentence, and for a publisher that never publishes).
- `Output` is the tuple of the outputs, in the order of the publishers; `Failure` is the failure
  they share. Two `CombineLatest` are equal when their corresponding publishers are.

`combineLatest` with a closure [cl2t] [cl3t] [cl4t]
- As above, and the closure receives the most recent element of each publisher and returns the
  value that is published.

`merge(with:)` [mergeSame] [merge2] to [merge8], `Publishers.Merge` [Merge], `Merge3` to `Merge8`,
`MergeMany` [MergeMany]
- Republishes the elements of this publisher and of one to seven further publishers of the same
  output and failure as an interleaved stream: a new element whenever any of them emits one.
- Goes on until all publishers have finished; fails with the error of a publisher that fails.
- `Output` and `Failure` are those the publishers share. The properties `a` to `h` are the first to
  the eighth publisher merged.
- `MergeMany` merges any number of publishers of one type, given written out or as a sequence;
  `publishers` is the array of them; its `merge(with:)` takes another publisher of that type. Two
  `MergeMany` are equal when their `publishers` are; two `Merge3` (to `Merge8`) are equal when
  their source publishers are.

`zip` [zip2] [zip3] [zip4], `Publishers.Zip` [Zip], `Zip3` [Zip3], `Zip4` [Zip4]
- Waits until every publisher has emitted an element and then delivers the oldest element of each
  that was not yet consumed, together as a tuple; then waits for the next group.
- When one of the publishers finishes or fails, the zipped publisher does the same.
- `Output` is the tuple of the outputs, in the order of the publishers; `Failure` is the failure
  they share. The properties `a` to `d` are the publishers zipped. Two `Zip` (`Zip3`, `Zip4`) are
  equal when their corresponding publishers are.

`zip` with a closure [zip2t] [zip3t] [zip4t]
- As above, and the closure receives the group of elements and returns the value that is
  published.

Probes that record documented statements only:
`prop_CombineLatest_a`, `prop_CombineLatest_a_boundary`, `prop_CombineLatest_a_subscribed_directly`,
  `prop_CombineLatest_b`, `prop_CombineLatest_b_boundary`,
  `prop_CombineLatest_b_subscribed_directly`, `prop_CombineLatest3_a`,
  `prop_CombineLatest3_a_boundary`, `prop_CombineLatest3_a_subscribed_directly`,
  `prop_CombineLatest3_b`, `prop_CombineLatest3_b_boundary`,
  `prop_CombineLatest3_b_subscribed_directly`, `prop_CombineLatest3_c`,
  `prop_CombineLatest3_c_boundary`, `prop_CombineLatest3_c_subscribed_directly`,
  `prop_CombineLatest4_a`, `prop_CombineLatest4_a_boundary`,
  `prop_CombineLatest4_a_subscribed_directly`, `prop_CombineLatest4_b`,
  `prop_CombineLatest4_b_boundary`, `prop_CombineLatest4_b_subscribed_directly`,
  `prop_CombineLatest4_c`, `prop_CombineLatest4_c_boundary`,
  `prop_CombineLatest4_c_subscribed_directly`, `prop_CombineLatest4_d`,
  `prop_CombineLatest4_d_boundary`, `prop_CombineLatest4_d_subscribed_directly`, `prop_Zip_a`,
  `prop_Zip_a_boundary`, `prop_Zip_a_subscribed_directly`, `prop_Zip_b`, `prop_Zip_b_boundary`,
  `prop_Zip_b_subscribed_directly`, `prop_Zip3_a`, `prop_Zip3_a_boundary`,
  `prop_Zip3_a_subscribed_directly`, `prop_Zip3_b`, `prop_Zip3_b_boundary`,
  `prop_Zip3_b_subscribed_directly`, `prop_Zip3_c`, `prop_Zip3_c_boundary`,
  `prop_Zip3_c_subscribed_directly`, `prop_Zip4_a`, `prop_Zip4_a_boundary`,
  `prop_Zip4_a_subscribed_directly`, `prop_Zip4_b`, `prop_Zip4_b_boundary`,
  `prop_Zip4_b_subscribed_directly`, `prop_Zip4_c`, `prop_Zip4_c_boundary`,
  `prop_Zip4_c_subscribed_directly`, `prop_Zip4_d`, `prop_Zip4_d_boundary`,
  `prop_Zip4_d_subscribed_directly`, `prop_Merge_a`, `prop_Merge_a_boundary`,
  `prop_Merge_a_subscribed_directly`, `prop_Merge_b`, `prop_Merge_b_boundary`,
  `prop_Merge_b_subscribed_directly`, `prop_Merge3_a`, `prop_Merge3_a_boundary`,
  `prop_Merge3_a_subscribed_directly`, `prop_Merge3_b`, `prop_Merge3_b_boundary`,
  `prop_Merge3_b_subscribed_directly`, `prop_Merge3_c`, `prop_Merge3_c_boundary`,
  `prop_Merge3_c_subscribed_directly`, `prop_Merge4_a`, `prop_Merge4_a_boundary`,
  `prop_Merge4_a_subscribed_directly`, `prop_Merge4_b`, `prop_Merge4_b_boundary`,
  `prop_Merge4_b_subscribed_directly`, `prop_Merge4_c`, `prop_Merge4_c_boundary`,
  `prop_Merge4_c_subscribed_directly`, `prop_Merge4_d`, `prop_Merge4_d_boundary`,
  `prop_Merge4_d_subscribed_directly`, `prop_Merge5_a`, `prop_Merge5_a_boundary`,
  `prop_Merge5_a_subscribed_directly`, `prop_Merge5_b`, `prop_Merge5_b_boundary`,
  `prop_Merge5_b_subscribed_directly`, `prop_Merge5_c`, `prop_Merge5_c_boundary`,
  `prop_Merge5_c_subscribed_directly`, `prop_Merge5_d`, `prop_Merge5_d_boundary`,
  `prop_Merge5_d_subscribed_directly`, `prop_Merge5_e`, `prop_Merge5_e_boundary`,
  `prop_Merge5_e_subscribed_directly`, `prop_Merge6_a`, `prop_Merge6_a_boundary`,
  `prop_Merge6_a_subscribed_directly`, `prop_Merge6_b`, `prop_Merge6_b_boundary`,
  `prop_Merge6_b_subscribed_directly`, `prop_Merge6_c`, `prop_Merge6_c_boundary`,
  `prop_Merge6_c_subscribed_directly`, `prop_Merge6_d`, `prop_Merge6_d_boundary`,
  `prop_Merge6_d_subscribed_directly`, `prop_Merge6_e`, `prop_Merge6_e_boundary`,
  `prop_Merge6_e_subscribed_directly`, `prop_Merge6_f`, `prop_Merge6_f_boundary`,
  `prop_Merge6_f_subscribed_directly`, `prop_Merge7_a`, `prop_Merge7_a_boundary`,
  `prop_Merge7_a_subscribed_directly`, `prop_Merge7_b`, `prop_Merge7_b_boundary`,
  `prop_Merge7_b_subscribed_directly`, `prop_Merge7_c`, `prop_Merge7_c_boundary`,
  `prop_Merge7_c_subscribed_directly`, `prop_Merge7_d`, `prop_Merge7_d_boundary`,
  `prop_Merge7_d_subscribed_directly`, `prop_Merge7_e`, `prop_Merge7_e_boundary`,
  `prop_Merge7_e_subscribed_directly`, `prop_Merge7_f`, `prop_Merge7_f_boundary`,
  `prop_Merge7_f_subscribed_directly`, `prop_Merge7_g`, `prop_Merge7_g_boundary`,
  `prop_Merge7_g_subscribed_directly`, `prop_Merge8_a`, `prop_Merge8_a_boundary`,
  `prop_Merge8_a_subscribed_directly`, `prop_Merge8_b`, `prop_Merge8_b_boundary`,
  `prop_Merge8_b_subscribed_directly`, `prop_Merge8_c`, `prop_Merge8_c_boundary`,
  `prop_Merge8_c_subscribed_directly`, `prop_Merge8_d`, `prop_Merge8_d_boundary`,
  `prop_Merge8_d_subscribed_directly`, `prop_Merge8_e`, `prop_Merge8_e_boundary`,
  `prop_Merge8_e_subscribed_directly`, `prop_Merge8_f`, `prop_Merge8_f_boundary`,
  `prop_Merge8_f_subscribed_directly`, `prop_Merge8_g`, `prop_Merge8_g_boundary`,
  `prop_Merge8_g_subscribed_directly`, `prop_Merge8_h`, `prop_Merge8_h_boundary`,
  `prop_Merge8_h_subscribed_directly`, `prop_MergeMany_publishers_boundary`,
  `prop_MergeMany_publishers_subscribed_directly`, `combine_latest_equal_same`,
  `combine_latest_equal_different_first`, `combine_latest_equal_different_last`, `zip_equal_same`,
  `zip_equal_different_first`, `zip_equal_different_last`, `zip3_equal_same`,
  `zip3_equal_different_first`, `zip3_equal_different_last`, `zip4_equal_same`,
  `zip4_equal_different_first`, `zip4_equal_different_last`, `merge3_equal_same`,
  `merge3_equal_different_first`, `merge3_equal_different_last`, `merge4_equal_same`,
  `merge4_equal_different_first`, `merge4_equal_different_last`, `merge5_equal_same`,
  `merge5_equal_different_first`, `merge5_equal_different_last`, `merge6_equal_same`,
  `merge6_equal_different_first`, `merge6_equal_different_last`, `merge7_equal_same`,
  `merge7_equal_different_first`, `merge7_equal_different_last`, `merge8_equal_same`,
  `merge8_equal_different_first`, `merge8_equal_different_last`, `merge_many_equal_same`,
  `merge_many_equal_different_count`, `merge_many_equal_different_order`.

## Unspecified: confirm with a probe

497 items. Most probes drive the operator from publishers written in the probe, one per place,
each of which logs under its label (`a` to `h`, the name of the property that holds it) when it is
subscribed to, what its subscription is asked for, and what demand each element it sends hands
back, and from a subscriber written in the probe, which logs every call. All publishers and the
subscriber write to one log on one thread, so the order of the lines is the order of the calls. The
inputs are chosen so that the open answers differ in the log:
- which publisher is subscribed to first, and whether a request reaches every publisher or one,
  shows in the order and the labels of the lines of the publishers;
- a request that is made at subscription, at the first request of the subscriber, or passed
  through shows as a line of a publisher's subscription and its place before or after the
  subscriber's own lines, which the probes that subscribe without a request record separately;
- the publishers send what the probe tells them whatever they were asked for, so an element
  beyond the demand arrives, and whether it is delivered at once, held until a request, or
  dropped shows in the record taken before the request and in the one taken after;
- every place sends elements of its own (the first 1, 2, 3; the second "a", "b" or, for merge, 11,
  12; the third 21, 22; the fourth "k", "l"; and so on in tens), so a tuple or a merged element
  shows from which publisher, and from which of its elements, it was made: the first publisher
  sends two elements before the others send one, which separates the latest element from the
  oldest one for `combineLatest` and `zip`;
- a cancellation shows as a line of the subscription of the publisher that was cancelled, and
  the end of the subscriber as a line of its own, so that an end at the first or at the last of
  the ends of the publishers is told apart by the record taken between them.

The `<operator>_subject_two_sinks` probes attach two sinks to one publisher over
`PassthroughSubject`s. Which of two subscribers of one subject is served first varies between runs
of the simulator (ADR-0030), so these probes record nothing that depends on it (R65 of
`.claude/agents/nashi-probe-author.md`): each sink appends to a log of its own, recorded under its
own key (`first`, `second`). No other probe attaches two subscribers to one publisher or subject;
`<operator>_same_subject` gives one subject in every place of one operator, and its record depends
on the order in which the operator itself subscribed, which is one of the open answers of the item.

The pages do not say that the process survives the following probes, and R64 of
`.claude/agents/nashi-probe-author.md` applies to any of them that ends the oracle host's process:
- `merge_many_no_publishers`, which subscribes to a `MergeMany` of no publishers; the probes
  `MergeMany_init_variadic_none_made`, `MergeMany_init_sequence_boundary`, and
  `MergeMany_merge_with_boundary` stop after the publisher was made and bound the case;
- the probes in which a publisher sends before it handed over a subscription or hands over a
  second one (`_late_subscription`, `_late_subscription_last`, `_value_before_subscription`,
  `_completion_before_subscription`, `_failure_before_subscription`, `_second_subscription`), and
  those in which it sends after it completed (`_after_completion`, `_second_failure`, and the
  elements sent after a failure or a cancellation in `_upstream_failure`, `_cancel`, and
  `_cancel_before_elements`);
- `_same_subject`, in which one subject reaches the operator through every place within one
  `send`.

The batteries: the forms with two publishers (`combine_latest_*`, `zip_*`, `merge_*`,
`merge_many_*`) have the full battery; the forms with three and four publishers of
`combineLatest` and `zip` a shorter one; `merge3_*` to `merge8_*` the shortest; the forms with a
closure six probes each. What the shorter batteries leave out is under "Not probed". Each item
names the public probe whose golden settles it; "and a holdout probe" marks the items whose probe
has a sibling in the holdout.

`Publisher.combineLatest(_:)` (two publishers), `Publishers.CombineLatest`
- Beyond the documented statement (that combineLatest with one publisher publishes nothing until
  every publisher has sent an element and then, for each element that arrives, a tuple of the latest
  element of each): in which order the publishers are subscribed to, what each is asked for and
  when, what each is handed back for an element, and at which of the ends the subscriber is
  finished: `combine_latest_values` and a holdout probe.
- Unspecified, which says of combineLatest with one publisher both that it finishes when all
  publishers have finished and that it never finishes when a publisher never publishes: what the
  subscriber receives when the first publisher finishes without an element, whether the others are
  cancelled then, and what follows when they finish too: `combine_latest_empty`.
- Whether combineLatest with one publisher keeps the last element of a publisher that finished and
  combines it with the elements the others send afterwards, and whether the subscriber is finished
  only when the others end: `combine_latest_one_finishes_first` and a holdout probe.
- What combineLatest with one publisher does when the last publisher finishes without ever sending
  an element while the first has sent one: whether the subscriber is finished at once, whether the
  other publishers are cancelled, and what an element the first sends afterwards is handed back:
  `combine_latest_last_finishes_without_element`.
- Beyond the documented statement (that combineLatest with one publisher fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `combine_latest_upstream_failure` and a holdout probe.
- Whether combineLatest with one publisher passes on a failure of its last publisher that comes
  before any element, whether the publishers before it are cancelled, and what the first is handed
  back for an element it sends afterwards: `combine_latest_failure_before_elements` and a holdout
  probe.
- How many failures a subscriber of combineLatest with one publisher receives, and which, when two
  publishers fail one after the other with different errors: `combine_latest_second_failure`.
- What combineLatest with one publisher does with an element and a failure its publishers send after
  all of them finished: what the publisher is handed back and whether anything more reaches the
  subscriber: `combine_latest_after_completion` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether combineLatest with one publisher asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `combine_latest_demand_in_steps` and a holdout probe.
- Beyond the documented statement (that combineLatest with one publisher sends its subscriber no
  more than was requested and keeps only the most recent element of each publisher): whether a
  combination that arrives beyond a demand of one is dropped or delivered at the next request, with
  which elements, and what the publishers are asked for at each request:
  `combine_latest_more_than_demand` and a holdout probe.
- What combineLatest with one publisher does with the demand of one its subscriber returns from
  receive(_:) for each value after a first request of one: whether a publisher is handed it back, is
  asked for it through its subscription, or neither, and whether the following values are delivered:
  `combine_latest_returned_demand` and a holdout probe.
- What combineLatest with one publisher does with elements its publishers send although its
  subscriber has requested nothing: what each publisher is handed back, and which of the elements,
  if any, the subscriber receives once it requests one and then an unlimited number:
  `combine_latest_value_without_demand` and a holdout probe.
- Whether combineLatest with one publisher passes cancel() on to every publisher and in which order,
  and what it does with an element, an end, and a failure that arrive afterwards:
  `combine_latest_cancel` and a holdout probe.
- What combineLatest with one publisher passes on for a second cancel() and for a request made after
  cancel(): `combine_latest_cancel_twice`.
- What combineLatest with one publisher passes on for a cancel() that comes before any element, and
  whether elements and ends sent after it still reach the subscriber:
  `combine_latest_cancel_before_elements` and a holdout probe.
- What combineLatest with one publisher does with requests its subscriber makes after it finished:
  whether anything is passed on to a publisher: `combine_latest_request_after_result` and a holdout
  probe.
- Whether combineLatest with one publisher finishes its subscriber although it requested nothing,
  and at which of the ends of its publishers: `combine_latest_end_without_demand`.
- Whether combineLatest with one publisher passes a failure of a publisher on at once although its
  subscriber requested nothing, and whether the other publishers are cancelled then:
  `combine_latest_failure_without_demand` and a holdout probe.
- What a subscriber of combineLatest with one publisher that requested nothing receives when every
  publisher sent an element and then finished: whether the end comes at once or only after a
  request, and whether the elements sent before are delivered at that request:
  `combine_latest_finish_while_holding` and a holdout probe.
- Whether a subscriber of combineLatest with one publisher receives its subscription before the
  first publisher has handed one over, whether the other publishers are asked for anything in the
  meantime, and what that publisher is asked for once it does: `combine_latest_late_subscription`
  and a holdout probe.
- Whether a subscriber of combineLatest with one publisher receives its subscription before the last
  publisher has handed one over, whether the other publishers are asked for anything in the
  meantime, and what that publisher is asked for once it does:
  `combine_latest_late_subscription_last`.
- What combineLatest with one publisher does with a second subscription its first publisher hands
  over: whether it requests from it, cancels it, or ignores it:
  `combine_latest_second_subscription`.
- What combineLatest with one publisher does with an element its first publisher sends before it
  handed over a subscription: whether the element counts, what the publisher is handed back, and
  what follows once the subscription arrives: `combine_latest_value_before_subscription`.
- What combineLatest with one publisher does with an end its first publisher sends before it handed
  over a subscription, and with the subscription that arrives afterwards:
  `combine_latest_completion_before_subscription`.
- What combineLatest with one publisher does with a failure its first publisher sends before it
  handed over a subscription: whether the subscriber receives it, whether the other publishers are
  cancelled, and what becomes of the subscription that arrives afterwards:
  `combine_latest_failure_before_subscription`.
- What the publisher combineLatest with one publisher returns holds, in which place it holds each
  publisher, and whether a publisher is subscribed to before a subscriber arrives:
  `combine_latest_stored`.
- What a subscriber of combineLatest with one publisher over sequence publishers of three and of two
  elements receives before it requests, after a request of one, and after an unlimited one: which
  elements are combined with which when every publisher delivers all it has at once:
  `combine_latest_sequence_demand` and a holdout probe.
- What a sink on combineLatest with one publisher over sequence publishers that cannot fail
  receives, and whether it is finished: `combine_latest_sequence_values`.
- What a sink on combineLatest with one publisher over Just publishers receives: the one value of
  each and the end: `combine_latest_just`.
- What two sinks on one publisher made by combineLatest with one publisher over PassthroughSubjects
  receive when the second subscribes after every subject sent an element: whether each has a state
  of its own that starts when it subscribes: `combine_latest_subject_two_sinks`.
- What a sink on combineLatest with one publisher over CurrentValueSubjects receives at once from
  their current values, and for the next element of each: `combine_latest_current_value_subjects`.
- What a subscriber of combineLatest with one publisher receives when one PassthroughSubject is
  given in every place: how often and with which elements each element of the subject is published,
  and how many ends arrive: `combine_latest_same_subject`.
- What combineLatest with one publisher does when its first publisher is a Fail, which fails while
  it is being subscribed to: whether the other publishers are still subscribed to, asked, or
  cancelled, and when the subscriber receives its subscription and the failure:
  `combine_latest_first_is_fail`.
- What combineLatest with one publisher does when its first publisher is an Empty, which finishes
  while it is being subscribed to: whether the other publishers are still subscribed to and asked,
  and whether the subscriber is finished before they end: `combine_latest_first_is_empty`.
- Whether what combineLatest with one publisher subscribes to its first publisher has a text, a
  mirror, and a playground description, and is a subscription: `combine_latest_inner_describable`.
- Whether combineLatest with one publisher subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes:
  `combine_latest_inner_identity`.
- The labels of the children and the display style of the mirror of what combineLatest with one
  publisher subscribes to its first publisher: `combine_latest_inner_mirror`.
- The playground description of what combineLatest with one publisher subscribes to its first
  publisher: `combine_latest_inner_playground`.
- Whether combineLatest with one publisher subscribes the downstream subscriber itself to its last
  publisher or an object of its own, and the text of what it subscribes:
  `combine_latest_inner_last_identity`.
- The labels of the children and the display style of the mirror of what combineLatest with one
  publisher subscribes to its last publisher: `combine_latest_inner_last_mirror`.
- Whether the subscription a subscriber of combineLatest with one publisher receives has a text, a
  mirror, and a playground description of its own: `combine_latest_subscription_describable`.
- Whether the subscription a subscriber of combineLatest with one publisher receives is one a
  publisher handed over or an object of the operator, and its text:
  `combine_latest_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  combineLatest with one publisher receives: `combine_latest_subscription_mirror`.
- The playground description of the subscription a subscriber of combineLatest with one publisher
  receives: `combine_latest_subscription_playground`.
- Whether combineLatest with one publisher lets go of its subscriber on cancel(), while the
  publishers and the subscription are still referred to: `combine_latest_releases_on_cancel`.
- Whether combineLatest with one publisher lets go of its subscriber when all its publishers have
  finished, while the publishers and the subscription are still referred to:
  `combine_latest_releases_on_finish`.

`Publisher.combineLatest(_:_:)` (three publishers), `Publishers.CombineLatest3`
- Beyond the documented statement (that combineLatest with two publishers publishes nothing until
  every publisher has sent an element and then, for each element that arrives, a tuple of the latest
  element of each): in which order the publishers are subscribed to, what each is asked for and
  when, what each is handed back for an element, and at which of the ends the subscriber is
  finished: `combine_latest3_values` and a holdout probe.
- Unspecified, which says of combineLatest with two publishers both that it finishes when all
  publishers have finished and that it never finishes when a publisher never publishes: what the
  subscriber receives when the first publisher finishes without an element, whether the others are
  cancelled then, and what follows when they finish too: `combine_latest3_empty`.
- Whether combineLatest with two publishers keeps the last element of a publisher that finished and
  combines it with the elements the others send afterwards, and whether the subscriber is finished
  only when the others end: `combine_latest3_one_finishes_first` and a holdout probe.
- What combineLatest with two publishers does when the last publisher finishes without ever sending
  an element while the first has sent one: whether the subscriber is finished at once, whether the
  other publishers are cancelled, and what an element the first sends afterwards is handed back:
  `combine_latest3_last_finishes_without_element`.
- Beyond the documented statement (that combineLatest with two publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `combine_latest3_upstream_failure` and a holdout probe.
- Whether combineLatest with two publishers passes on a failure of its last publisher that comes
  before any element, whether the publishers before it are cancelled, and what the first is handed
  back for an element it sends afterwards: `combine_latest3_failure_before_elements` and a holdout
  probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether combineLatest with two publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `combine_latest3_demand_in_steps` and a holdout probe.
- Beyond the documented statement (that combineLatest with two publishers sends its subscriber no
  more than was requested and keeps only the most recent element of each publisher): whether a
  combination that arrives beyond a demand of one is dropped or delivered at the next request, with
  which elements, and what the publishers are asked for at each request:
  `combine_latest3_more_than_demand` and a holdout probe.
- What combineLatest with two publishers does with the demand of one its subscriber returns from
  receive(_:) for each value after a first request of one: whether a publisher is handed it back, is
  asked for it through its subscription, or neither, and whether the following values are delivered:
  `combine_latest3_returned_demand` and a holdout probe.
- What combineLatest with two publishers does with elements its publishers send although its
  subscriber has requested nothing: what each publisher is handed back, and which of the elements,
  if any, the subscriber receives once it requests one and then an unlimited number:
  `combine_latest3_value_without_demand` and a holdout probe.
- Whether combineLatest with two publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `combine_latest3_cancel` and a holdout probe.
- Whether combineLatest with two publishers finishes its subscriber although it requested nothing,
  and at which of the ends of its publishers: `combine_latest3_end_without_demand`.
- What a subscriber of combineLatest with two publishers that requested nothing receives when every
  publisher sent an element and then finished: whether the end comes at once or only after a
  request, and whether the elements sent before are delivered at that request:
  `combine_latest3_finish_while_holding` and a holdout probe.
- What the publisher combineLatest with two publishers returns holds, in which place it holds each
  publisher, and whether a publisher is subscribed to before a subscriber arrives:
  `combine_latest3_stored`.
- What a subscriber of combineLatest with two publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `combine_latest3_sequence_demand` and a holdout probe.
- What a sink on combineLatest with two publishers over sequence publishers that cannot fail
  receives, and whether it is finished: `combine_latest3_sequence_values`.
- What a sink on combineLatest with two publishers over Just publishers receives: the one value of
  each and the end: `combine_latest3_just`.
- Whether combineLatest with two publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes:
  `combine_latest3_inner_identity`.
- The labels of the children and the display style of the mirror of what combineLatest with two
  publishers subscribes to its first publisher: `combine_latest3_inner_mirror`.
- Whether the subscription a subscriber of combineLatest with two publishers receives is one a
  publisher handed over or an object of the operator, and its text:
  `combine_latest3_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  combineLatest with two publishers receives: `combine_latest3_subscription_mirror`.

`Publisher.combineLatest(_:_:_:)` (four publishers), `Publishers.CombineLatest4`
- Beyond the documented statement (that combineLatest with three publishers publishes nothing until
  every publisher has sent an element and then, for each element that arrives, a tuple of the latest
  element of each): in which order the publishers are subscribed to, what each is asked for and
  when, what each is handed back for an element, and at which of the ends the subscriber is
  finished: `combine_latest4_values` and a holdout probe.
- Unspecified, which says of combineLatest with three publishers both that it finishes when all
  publishers have finished and that it never finishes when a publisher never publishes: what the
  subscriber receives when the first publisher finishes without an element, whether the others are
  cancelled then, and what follows when they finish too: `combine_latest4_empty`.
- Whether combineLatest with three publishers keeps the last element of a publisher that finished
  and combines it with the elements the others send afterwards, and whether the subscriber is
  finished only when the others end: `combine_latest4_one_finishes_first` and a holdout probe.
- What combineLatest with three publishers does when the last publisher finishes without ever
  sending an element while the first has sent one: whether the subscriber is finished at once,
  whether the other publishers are cancelled, and what an element the first sends afterwards is
  handed back: `combine_latest4_last_finishes_without_element`.
- Beyond the documented statement (that combineLatest with three publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `combine_latest4_upstream_failure` and a holdout probe.
- Whether combineLatest with three publishers passes on a failure of its last publisher that comes
  before any element, whether the publishers before it are cancelled, and what the first is handed
  back for an element it sends afterwards: `combine_latest4_failure_before_elements` and a holdout
  probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether combineLatest with three publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `combine_latest4_demand_in_steps` and a holdout probe.
- Beyond the documented statement (that combineLatest with three publishers sends its subscriber no
  more than was requested and keeps only the most recent element of each publisher): whether a
  combination that arrives beyond a demand of one is dropped or delivered at the next request, with
  which elements, and what the publishers are asked for at each request:
  `combine_latest4_more_than_demand` and a holdout probe.
- What combineLatest with three publishers does with the demand of one its subscriber returns from
  receive(_:) for each value after a first request of one: whether a publisher is handed it back, is
  asked for it through its subscription, or neither, and whether the following values are delivered:
  `combine_latest4_returned_demand` and a holdout probe.
- What combineLatest with three publishers does with elements its publishers send although its
  subscriber has requested nothing: what each publisher is handed back, and which of the elements,
  if any, the subscriber receives once it requests one and then an unlimited number:
  `combine_latest4_value_without_demand` and a holdout probe.
- Whether combineLatest with three publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `combine_latest4_cancel` and a holdout probe.
- Whether combineLatest with three publishers finishes its subscriber although it requested nothing,
  and at which of the ends of its publishers: `combine_latest4_end_without_demand`.
- What a subscriber of combineLatest with three publishers that requested nothing receives when
  every publisher sent an element and then finished: whether the end comes at once or only after a
  request, and whether the elements sent before are delivered at that request:
  `combine_latest4_finish_while_holding` and a holdout probe.
- What the publisher combineLatest with three publishers returns holds, in which place it holds each
  publisher, and whether a publisher is subscribed to before a subscriber arrives:
  `combine_latest4_stored`.
- What a subscriber of combineLatest with three publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `combine_latest4_sequence_demand` and a holdout probe.
- What a sink on combineLatest with three publishers over sequence publishers that cannot fail
  receives, and whether it is finished: `combine_latest4_sequence_values`.
- What a sink on combineLatest with three publishers over Just publishers receives: the one value of
  each and the end: `combine_latest4_just`.
- Whether combineLatest with three publishers subscribes the downstream subscriber itself to its
  first publisher or an object of its own, and the text of what it subscribes:
  `combine_latest4_inner_identity`.
- The labels of the children and the display style of the mirror of what combineLatest with three
  publishers subscribes to its first publisher: `combine_latest4_inner_mirror`.
- Whether the subscription a subscriber of combineLatest with three publishers receives is one a
  publisher handed over or an object of the operator, and its text:
  `combine_latest4_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  combineLatest with three publishers receives: `combine_latest4_subscription_mirror`.

`Publisher.zip(_:)` (two publishers), `Publishers.Zip`
- Beyond the documented statement (that zip with one publisher waits until every publisher has sent
  an element and then publishes the oldest element of each that it has not yet used, as a tuple): in
  which order the publishers are subscribed to, what each is asked for and when, what each is handed
  back for an element, whether an element without a partner is kept, and at which of the ends the
  subscriber is finished: `zip_values` and a holdout probe.
- Beyond the documented statement (that zip with one publisher finishes when a publisher finishes):
  whether that holds at once for a publisher that never sent an element, whether the others are
  cancelled then, and what their ends do afterwards: `zip_empty`.
- Whether zip with one publisher finishes at once when a publisher finishes while an element of it
  is still without a partner, or uses that element first; what the elements the others send
  afterwards do; and when the others are cancelled: `zip_one_finishes_first` and a holdout probe.
- What zip with one publisher does when the last publisher finishes without ever sending an element
  while the first has sent one: whether the subscriber is finished at once, whether the other
  publishers are cancelled, and what an element the first sends afterwards is handed back:
  `zip_last_finishes_without_element`.
- Beyond the documented statement (that zip with one publisher fails when one of its publishers
  fails): whether the failure is passed on at once, whether and in which order the other publishers
  are cancelled, and what a publisher is handed back for an element it sends after the failure:
  `zip_upstream_failure` and a holdout probe.
- Whether zip with one publisher passes on a failure of its last publisher that comes before any
  element, whether the publishers before it are cancelled, and what the first is handed back for an
  element it sends afterwards: `zip_failure_before_elements` and a holdout probe.
- How many failures a subscriber of zip with one publisher receives, and which, when two publishers
  fail one after the other with different errors: `zip_second_failure`.
- What zip with one publisher does with an element and a failure its publishers send after all of
  them finished: what the publisher is handed back and whether anything more reaches the subscriber:
  `zip_after_completion` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether zip with one publisher asks a publisher for
  anything before its subscriber requests, and what each publisher is asked for, and in which order,
  for a first request of 2, a second of 1, and an unlimited third: `zip_demand_in_steps` and a
  holdout probe.
- What zip with one publisher does with a complete group of elements that arrives beyond a demand of
  one: whether it is kept and delivered at the next request or dropped, and what the publishers are
  asked for at each request: `zip_more_than_demand` and a holdout probe.
- What zip with one publisher does with the demand of one its subscriber returns from receive(_:)
  for each value after a first request of one: whether a publisher is handed it back, is asked for
  it through its subscription, or neither, and whether the following values are delivered:
  `zip_returned_demand` and a holdout probe.
- What zip with one publisher does with elements its publishers send although its subscriber has
  requested nothing: what each publisher is handed back, and which of the elements, if any, the
  subscriber receives once it requests one and then an unlimited number: `zip_value_without_demand`
  and a holdout probe.
- Whether zip with one publisher passes cancel() on to every publisher and in which order, and what
  it does with an element, an end, and a failure that arrive afterwards: `zip_cancel` and a holdout
  probe.
- What zip with one publisher passes on for a second cancel() and for a request made after cancel():
  `zip_cancel_twice`.
- What zip with one publisher passes on for a cancel() that comes before any element, and whether
  elements and ends sent after it still reach the subscriber: `zip_cancel_before_elements` and a
  holdout probe.
- What zip with one publisher does with requests its subscriber makes after it finished: whether
  anything is passed on to a publisher: `zip_request_after_result` and a holdout probe.
- Whether zip with one publisher finishes its subscriber although it requested nothing, and at which
  of the ends of its publishers: `zip_end_without_demand`.
- Whether zip with one publisher passes a failure of a publisher on at once although its subscriber
  requested nothing, and whether the other publishers are cancelled then:
  `zip_failure_without_demand` and a holdout probe.
- What a subscriber of zip with one publisher that requested nothing receives when every publisher
  sent an element and then finished: whether the end comes at once or only after a request, and
  whether the elements sent before are delivered at that request: `zip_finish_while_holding` and a
  holdout probe.
- Unspecified, which says only that zip with one publisher finishes when a publisher finishes:
  whether the end of a publisher whose two elements are still unused is held back until the others
  have sent their partners, and at which point the subscriber is finished and the others are
  cancelled: `zip_finish_with_unpaired` and a holdout probe.
- Whether a subscriber of zip with one publisher receives its subscription before the first
  publisher has handed one over, whether the other publishers are asked for anything in the
  meantime, and what that publisher is asked for once it does: `zip_late_subscription` and a holdout
  probe.
- Whether a subscriber of zip with one publisher receives its subscription before the last publisher
  has handed one over, whether the other publishers are asked for anything in the meantime, and what
  that publisher is asked for once it does: `zip_late_subscription_last`.
- What zip with one publisher does with a second subscription its first publisher hands over:
  whether it requests from it, cancels it, or ignores it: `zip_second_subscription`.
- What zip with one publisher does with an element its first publisher sends before it handed over a
  subscription: whether the element counts, what the publisher is handed back, and what follows once
  the subscription arrives: `zip_value_before_subscription`.
- What zip with one publisher does with an end its first publisher sends before it handed over a
  subscription, and with the subscription that arrives afterwards:
  `zip_completion_before_subscription`.
- What zip with one publisher does with a failure its first publisher sends before it handed over a
  subscription: whether the subscriber receives it, whether the other publishers are cancelled, and
  what becomes of the subscription that arrives afterwards: `zip_failure_before_subscription`.
- What the publisher zip with one publisher returns holds, in which place it holds each publisher,
  and whether a publisher is subscribed to before a subscriber arrives: `zip_stored`.
- What a subscriber of zip with one publisher over sequence publishers of three and of two elements
  receives before it requests, after a request of one, and after an unlimited one: which elements
  are combined with which when every publisher delivers all it has at once: `zip_sequence_demand`
  and a holdout probe.
- What a sink on zip with one publisher over sequence publishers that cannot fail receives, and
  whether it is finished: `zip_sequence_values`.
- What a sink on zip with one publisher over Just publishers receives: the one value of each and the
  end: `zip_just`.
- What two sinks on one publisher made by zip with one publisher over PassthroughSubjects receive
  when the second subscribes after every subject sent an element: whether each has a state of its
  own that starts when it subscribes: `zip_subject_two_sinks`.
- What a sink on zip with one publisher over CurrentValueSubjects receives at once from their
  current values, and for the next element of each: `zip_current_value_subjects`.
- What a subscriber of zip with one publisher receives when one PassthroughSubject is given in every
  place: how often and with which elements each element of the subject is published, and how many
  ends arrive: `zip_same_subject`.
- What zip with one publisher does when its first publisher is a Fail, which fails while it is being
  subscribed to: whether the other publishers are still subscribed to, asked, or cancelled, and when
  the subscriber receives its subscription and the failure: `zip_first_is_fail`.
- What zip with one publisher does when its first publisher is an Empty, which finishes while it is
  being subscribed to: whether the other publishers are still subscribed to and asked, and whether
  the subscriber is finished before they end: `zip_first_is_empty`.
- Whether what zip with one publisher subscribes to its first publisher has a text, a mirror, and a
  playground description, and is a subscription: `zip_inner_describable`.
- Whether zip with one publisher subscribes the downstream subscriber itself to its first publisher
  or an object of its own, and the text of what it subscribes: `zip_inner_identity`.
- The labels of the children and the display style of the mirror of what zip with one publisher
  subscribes to its first publisher: `zip_inner_mirror`.
- The playground description of what zip with one publisher subscribes to its first publisher:
  `zip_inner_playground`.
- Whether zip with one publisher subscribes the downstream subscriber itself to its last publisher
  or an object of its own, and the text of what it subscribes: `zip_inner_last_identity`.
- The labels of the children and the display style of the mirror of what zip with one publisher
  subscribes to its last publisher: `zip_inner_last_mirror`.
- Whether the subscription a subscriber of zip with one publisher receives has a text, a mirror, and
  a playground description of its own: `zip_subscription_describable`.
- Whether the subscription a subscriber of zip with one publisher receives is one a publisher handed
  over or an object of the operator, and its text: `zip_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  zip with one publisher receives: `zip_subscription_mirror`.
- The playground description of the subscription a subscriber of zip with one publisher receives:
  `zip_subscription_playground`.
- Whether zip with one publisher lets go of its subscriber on cancel(), while the publishers and the
  subscription are still referred to: `zip_releases_on_cancel`.
- Whether zip with one publisher lets go of its subscriber when all its publishers have finished,
  while the publishers and the subscription are still referred to: `zip_releases_on_finish`.

`Publisher.zip(_:_:)` (three publishers), `Publishers.Zip3`
- Beyond the documented statement (that zip with two publishers waits until every publisher has sent
  an element and then publishes the oldest element of each that it has not yet used, as a tuple): in
  which order the publishers are subscribed to, what each is asked for and when, what each is handed
  back for an element, whether an element without a partner is kept, and at which of the ends the
  subscriber is finished: `zip3_values` and a holdout probe.
- Beyond the documented statement (that zip with two publishers finishes when a publisher finishes):
  whether that holds at once for a publisher that never sent an element, whether the others are
  cancelled then, and what their ends do afterwards: `zip3_empty`.
- Whether zip with two publishers finishes at once when a publisher finishes while an element of it
  is still without a partner, or uses that element first; what the elements the others send
  afterwards do; and when the others are cancelled: `zip3_one_finishes_first` and a holdout probe.
- What zip with two publishers does when the last publisher finishes without ever sending an element
  while the first has sent one: whether the subscriber is finished at once, whether the other
  publishers are cancelled, and what an element the first sends afterwards is handed back:
  `zip3_last_finishes_without_element`.
- Beyond the documented statement (that zip with two publishers fails when one of its publishers
  fails): whether the failure is passed on at once, whether and in which order the other publishers
  are cancelled, and what a publisher is handed back for an element it sends after the failure:
  `zip3_upstream_failure` and a holdout probe.
- Whether zip with two publishers passes on a failure of its last publisher that comes before any
  element, whether the publishers before it are cancelled, and what the first is handed back for an
  element it sends afterwards: `zip3_failure_before_elements` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether zip with two publishers asks a publisher for
  anything before its subscriber requests, and what each publisher is asked for, and in which order,
  for a first request of 2, a second of 1, and an unlimited third: `zip3_demand_in_steps` and a
  holdout probe.
- What zip with two publishers does with a complete group of elements that arrives beyond a demand
  of one: whether it is kept and delivered at the next request or dropped, and what the publishers
  are asked for at each request: `zip3_more_than_demand` and a holdout probe.
- What zip with two publishers does with the demand of one its subscriber returns from receive(_:)
  for each value after a first request of one: whether a publisher is handed it back, is asked for
  it through its subscription, or neither, and whether the following values are delivered:
  `zip3_returned_demand` and a holdout probe.
- What zip with two publishers does with elements its publishers send although its subscriber has
  requested nothing: what each publisher is handed back, and which of the elements, if any, the
  subscriber receives once it requests one and then an unlimited number: `zip3_value_without_demand`
  and a holdout probe.
- Whether zip with two publishers passes cancel() on to every publisher and in which order, and what
  it does with an element, an end, and a failure that arrive afterwards: `zip3_cancel` and a holdout
  probe.
- Whether zip with two publishers finishes its subscriber although it requested nothing, and at
  which of the ends of its publishers: `zip3_end_without_demand`.
- What a subscriber of zip with two publishers that requested nothing receives when every publisher
  sent an element and then finished: whether the end comes at once or only after a request, and
  whether the elements sent before are delivered at that request: `zip3_finish_while_holding` and a
  holdout probe.
- Unspecified, which says only that zip with two publishers finishes when a publisher finishes:
  whether the end of a publisher whose two elements are still unused is held back until the others
  have sent their partners, and at which point the subscriber is finished and the others are
  cancelled: `zip3_finish_with_unpaired` and a holdout probe.
- What the publisher zip with two publishers returns holds, in which place it holds each publisher,
  and whether a publisher is subscribed to before a subscriber arrives: `zip3_stored`.
- What a subscriber of zip with two publishers over sequence publishers of three and of two elements
  receives before it requests, after a request of one, and after an unlimited one: which elements
  are combined with which when every publisher delivers all it has at once: `zip3_sequence_demand`
  and a holdout probe.
- What a sink on zip with two publishers over sequence publishers that cannot fail receives, and
  whether it is finished: `zip3_sequence_values`.
- What a sink on zip with two publishers over Just publishers receives: the one value of each and
  the end: `zip3_just`.
- Whether zip with two publishers subscribes the downstream subscriber itself to its first publisher
  or an object of its own, and the text of what it subscribes: `zip3_inner_identity`.
- The labels of the children and the display style of the mirror of what zip with two publishers
  subscribes to its first publisher: `zip3_inner_mirror`.
- Whether the subscription a subscriber of zip with two publishers receives is one a publisher
  handed over or an object of the operator, and its text: `zip3_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  zip with two publishers receives: `zip3_subscription_mirror`.

`Publisher.zip(_:_:_:)` (four publishers), `Publishers.Zip4`
- Beyond the documented statement (that zip with three publishers waits until every publisher has
  sent an element and then publishes the oldest element of each that it has not yet used, as a
  tuple): in which order the publishers are subscribed to, what each is asked for and when, what
  each is handed back for an element, whether an element without a partner is kept, and at which of
  the ends the subscriber is finished: `zip4_values` and a holdout probe.
- Beyond the documented statement (that zip with three publishers finishes when a publisher
  finishes): whether that holds at once for a publisher that never sent an element, whether the
  others are cancelled then, and what their ends do afterwards: `zip4_empty`.
- Whether zip with three publishers finishes at once when a publisher finishes while an element of
  it is still without a partner, or uses that element first; what the elements the others send
  afterwards do; and when the others are cancelled: `zip4_one_finishes_first` and a holdout probe.
- What zip with three publishers does when the last publisher finishes without ever sending an
  element while the first has sent one: whether the subscriber is finished at once, whether the
  other publishers are cancelled, and what an element the first sends afterwards is handed back:
  `zip4_last_finishes_without_element`.
- Beyond the documented statement (that zip with three publishers fails when one of its publishers
  fails): whether the failure is passed on at once, whether and in which order the other publishers
  are cancelled, and what a publisher is handed back for an element it sends after the failure:
  `zip4_upstream_failure` and a holdout probe.
- Whether zip with three publishers passes on a failure of its last publisher that comes before any
  element, whether the publishers before it are cancelled, and what the first is handed back for an
  element it sends afterwards: `zip4_failure_before_elements` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether zip with three publishers asks a publisher for
  anything before its subscriber requests, and what each publisher is asked for, and in which order,
  for a first request of 2, a second of 1, and an unlimited third: `zip4_demand_in_steps` and a
  holdout probe.
- What zip with three publishers does with a complete group of elements that arrives beyond a demand
  of one: whether it is kept and delivered at the next request or dropped, and what the publishers
  are asked for at each request: `zip4_more_than_demand` and a holdout probe.
- What zip with three publishers does with the demand of one its subscriber returns from receive(_:)
  for each value after a first request of one: whether a publisher is handed it back, is asked for
  it through its subscription, or neither, and whether the following values are delivered:
  `zip4_returned_demand` and a holdout probe.
- What zip with three publishers does with elements its publishers send although its subscriber has
  requested nothing: what each publisher is handed back, and which of the elements, if any, the
  subscriber receives once it requests one and then an unlimited number: `zip4_value_without_demand`
  and a holdout probe.
- Whether zip with three publishers passes cancel() on to every publisher and in which order, and
  what it does with an element, an end, and a failure that arrive afterwards: `zip4_cancel` and a
  holdout probe.
- Whether zip with three publishers finishes its subscriber although it requested nothing, and at
  which of the ends of its publishers: `zip4_end_without_demand`.
- What a subscriber of zip with three publishers that requested nothing receives when every
  publisher sent an element and then finished: whether the end comes at once or only after a
  request, and whether the elements sent before are delivered at that request:
  `zip4_finish_while_holding` and a holdout probe.
- Unspecified, which says only that zip with three publishers finishes when a publisher finishes:
  whether the end of a publisher whose two elements are still unused is held back until the others
  have sent their partners, and at which point the subscriber is finished and the others are
  cancelled: `zip4_finish_with_unpaired` and a holdout probe.
- What the publisher zip with three publishers returns holds, in which place it holds each
  publisher, and whether a publisher is subscribed to before a subscriber arrives: `zip4_stored`.
- What a subscriber of zip with three publishers over sequence publishers of three and of two
  elements receives before it requests, after a request of one, and after an unlimited one: which
  elements are combined with which when every publisher delivers all it has at once:
  `zip4_sequence_demand` and a holdout probe.
- What a sink on zip with three publishers over sequence publishers that cannot fail receives, and
  whether it is finished: `zip4_sequence_values`.
- What a sink on zip with three publishers over Just publishers receives: the one value of each and
  the end: `zip4_just`.
- Whether zip with three publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes: `zip4_inner_identity`.
- The labels of the children and the display style of the mirror of what zip with three publishers
  subscribes to its first publisher: `zip4_inner_mirror`.
- Whether the subscription a subscriber of zip with three publishers receives is one a publisher
  handed over or an object of the operator, and its text: `zip4_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  zip with three publishers receives: `zip4_subscription_mirror`.

`Publisher.merge(with:)` with a publisher of another type (two publishers), `Publishers.Merge`
- Beyond the documented statement (that merge(with:) with one publisher of another type republishes
  the elements of every publisher as they arrive and goes on until all publishers have finished): in
  which order the publishers are subscribed to, what each is asked for and when, what each is handed
  back for an element, and whether the subscriber is finished at the last end only: `merge_values`
  and a holdout probe.
- Beyond the documented statement (that merge(with:) with one publisher of another type finishes
  only when all publishers have finished): what the publishers that are still running see when the
  first finishes without an element, and whether any is cancelled at the last end: `merge_empty`.
- What merge(with:) with one publisher of another type does when one publisher finishes after an
  element while the others go on: whether their elements still pass, and what each is handed back:
  `merge_one_finishes_first` and a holdout probe.
- What merge(with:) with one publisher of another type does when the last publisher finishes without
  an element while the first has sent one: whether the first goes on undisturbed and what it is
  handed back for its next element: `merge_last_finishes_without_element`.
- Beyond the documented statement (that merge(with:) with one publisher of another type fails when
  one of its publishers fails): whether the failure is passed on at once, whether and in which order
  the other publishers are cancelled, and what a publisher is handed back for an element it sends
  after the failure: `merge_upstream_failure` and a holdout probe.
- Whether merge(with:) with one publisher of another type passes on a failure of its last publisher
  that comes before any element, whether the publishers before it are cancelled, and what the first
  is handed back for an element it sends afterwards: `merge_failure_before_elements` and a holdout
  probe.
- How many failures a subscriber of merge(with:) with one publisher of another type receives, and
  which, when two publishers fail one after the other with different errors: `merge_second_failure`.
- What merge(with:) with one publisher of another type does with an element and a failure its
  publishers send after all of them finished: what the publisher is handed back and whether anything
  more reaches the subscriber: `merge_after_completion` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with one publisher of another type
  asks a publisher for anything before its subscriber requests, and what each publisher is asked
  for, and in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge_demand_in_steps` and a holdout probe.
- What merge(with:) with one publisher of another type does with elements that arrive beyond a
  demand of one, from the publisher that used it and from another: whether each is kept and
  delivered at the next request, in which order, or dropped, and what the publishers are asked for
  at each request: `merge_more_than_demand` and a holdout probe.
- What merge(with:) with one publisher of another type does with the demand of one its subscriber
  returns from receive(_:) for each value after a first request of one: whether a publisher is
  handed it back, is asked for it through its subscription, or neither, and whether the following
  values are delivered: `merge_returned_demand` and a holdout probe.
- What merge(with:) with one publisher of another type does with elements its publishers send
  although its subscriber has requested nothing: what each publisher is handed back, and which of
  the elements, if any, the subscriber receives once it requests one and then an unlimited number:
  `merge_value_without_demand` and a holdout probe.
- Whether merge(with:) with one publisher of another type passes cancel() on to every publisher and
  in which order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge_cancel` and a holdout probe.
- What merge(with:) with one publisher of another type passes on for a second cancel() and for a
  request made after cancel(): `merge_cancel_twice`.
- What merge(with:) with one publisher of another type passes on for a cancel() that comes before
  any element, and whether elements and ends sent after it still reach the subscriber:
  `merge_cancel_before_elements` and a holdout probe.
- What merge(with:) with one publisher of another type does with requests its subscriber makes after
  it finished: whether anything is passed on to a publisher: `merge_request_after_result` and a
  holdout probe.
- Whether merge(with:) with one publisher of another type finishes its subscriber although it
  requested nothing, and at which of the ends of its publishers: `merge_end_without_demand`.
- Whether merge(with:) with one publisher of another type passes a failure of a publisher on at once
  although its subscriber requested nothing, and whether the other publishers are cancelled then:
  `merge_failure_without_demand` and a holdout probe.
- What a subscriber of merge(with:) with one publisher of another type that requested nothing
  receives when every publisher sent an element and then finished: whether the end comes at once or
  only after a request, and whether the elements sent before are delivered at that request:
  `merge_finish_while_holding` and a holdout probe.
- Whether a subscriber of merge(with:) with one publisher of another type receives its subscription
  before the first publisher has handed one over, whether the other publishers are asked for
  anything in the meantime, and what that publisher is asked for once it does:
  `merge_late_subscription` and a holdout probe.
- Whether a subscriber of merge(with:) with one publisher of another type receives its subscription
  before the last publisher has handed one over, whether the other publishers are asked for anything
  in the meantime, and what that publisher is asked for once it does:
  `merge_late_subscription_last`.
- What merge(with:) with one publisher of another type does with a second subscription its first
  publisher hands over: whether it requests from it, cancels it, or ignores it:
  `merge_second_subscription`.
- What merge(with:) with one publisher of another type does with an element its first publisher
  sends before it handed over a subscription: whether the element counts, what the publisher is
  handed back, and what follows once the subscription arrives: `merge_value_before_subscription`.
- What merge(with:) with one publisher of another type does with an end its first publisher sends
  before it handed over a subscription, and with the subscription that arrives afterwards:
  `merge_completion_before_subscription`.
- What merge(with:) with one publisher of another type does with a failure its first publisher sends
  before it handed over a subscription: whether the subscriber receives it, whether the other
  publishers are cancelled, and what becomes of the subscription that arrives afterwards:
  `merge_failure_before_subscription`.
- What the publisher merge(with:) with one publisher of another type returns holds, in which place
  it holds each publisher, and whether a publisher is subscribed to before a subscriber arrives:
  `merge_stored`.
- What a subscriber of merge(with:) with one publisher of another type over sequence publishers of
  three and of two elements receives before it requests, after a request of one, and after an
  unlimited one: which elements are combined with which when every publisher delivers all it has at
  once: `merge_sequence_demand` and a holdout probe.
- What a sink on merge(with:) with one publisher of another type over sequence publishers that
  cannot fail receives, and whether it is finished: `merge_sequence_values`.
- What a sink on merge(with:) with one publisher of another type over Just publishers receives: the
  one value of each and the end: `merge_just`.
- What two sinks on one publisher made by merge(with:) with one publisher of another type over
  PassthroughSubjects receive when the second subscribes after every subject sent an element:
  whether each has a state of its own that starts when it subscribes: `merge_subject_two_sinks`.
- What a sink on merge(with:) with one publisher of another type over CurrentValueSubjects receives
  at once from their current values, and for the next element of each:
  `merge_current_value_subjects`.
- What a subscriber of merge(with:) with one publisher of another type receives when one
  PassthroughSubject is given in every place: how often and with which elements each element of the
  subject is published, and how many ends arrive: `merge_same_subject`.
- What merge(with:) with one publisher of another type does when its first publisher is a Fail,
  which fails while it is being subscribed to: whether the other publishers are still subscribed to,
  asked, or cancelled, and when the subscriber receives its subscription and the failure:
  `merge_first_is_fail`.
- What merge(with:) with one publisher of another type does when its first publisher is an Empty,
  which finishes while it is being subscribed to: whether the other publishers are still subscribed
  to and asked, and whether the subscriber is finished before they end: `merge_first_is_empty`.
- Whether what merge(with:) with one publisher of another type subscribes to its first publisher has
  a text, a mirror, and a playground description, and is a subscription: `merge_inner_describable`.
- Whether merge(with:) with one publisher of another type subscribes the downstream subscriber
  itself to its first publisher or an object of its own, and the text of what it subscribes:
  `merge_inner_identity`.
- The labels of the children and the display style of the mirror of what merge(with:) with one
  publisher of another type subscribes to its first publisher: `merge_inner_mirror`.
- The playground description of what merge(with:) with one publisher of another type subscribes to
  its first publisher: `merge_inner_playground`.
- Whether merge(with:) with one publisher of another type subscribes the downstream subscriber
  itself to its last publisher or an object of its own, and the text of what it subscribes:
  `merge_inner_last_identity`.
- The labels of the children and the display style of the mirror of what merge(with:) with one
  publisher of another type subscribes to its last publisher: `merge_inner_last_mirror`.
- Whether the subscription a subscriber of merge(with:) with one publisher of another type receives
  has a text, a mirror, and a playground description of its own: `merge_subscription_describable`.
- Whether the subscription a subscriber of merge(with:) with one publisher of another type receives
  is one a publisher handed over or an object of the operator, and its text:
  `merge_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  merge(with:) with one publisher of another type receives: `merge_subscription_mirror`.
- The playground description of the subscription a subscriber of merge(with:) with one publisher of
  another type receives: `merge_subscription_playground`.
- Whether merge(with:) with one publisher of another type lets go of its subscriber on cancel(),
  while the publishers and the subscription are still referred to: `merge_releases_on_cancel`.
- Whether merge(with:) with one publisher of another type lets go of its subscriber when all its
  publishers have finished, while the publishers and the subscription are still referred to:
  `merge_releases_on_finish`.

`Publisher.merge(with:_:)` (3 publishers), `Publishers.Merge3`
- Beyond the documented statement (that merge(with:) with two publishers republishes the elements of
  every publisher as they arrive and goes on until all publishers have finished): in which order the
  publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge3_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with two publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge3_empty`.
- Beyond the documented statement (that merge(with:) with two publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge3_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with two publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge3_demand_in_steps` and a holdout probe.
- What merge(with:) with two publishers does with elements that arrive beyond a demand of one, from
  the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge3_more_than_demand` and a holdout probe.
- Whether merge(with:) with two publishers passes cancel() on to every publisher and in which order,
  and what it does with an element, an end, and a failure that arrive afterwards: `merge3_cancel`
  and a holdout probe.
- What a subscriber of merge(with:) with two publishers over sequence publishers of three and of two
  elements receives before it requests, after a request of one, and after an unlimited one: which
  elements are combined with which when every publisher delivers all it has at once:
  `merge3_sequence_demand` and a holdout probe.
- Whether merge(with:) with two publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes: `merge3_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with two publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge3_subscription_identity`.

`Publisher.merge(with:_:_:)` (4 publishers), `Publishers.Merge4`
- Beyond the documented statement (that merge(with:) with three publishers republishes the elements
  of every publisher as they arrive and goes on until all publishers have finished): in which order
  the publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge4_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with three publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge4_empty`.
- Beyond the documented statement (that merge(with:) with three publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge4_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with three publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge4_demand_in_steps` and a holdout probe.
- What merge(with:) with three publishers does with elements that arrive beyond a demand of one,
  from the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge4_more_than_demand` and a holdout probe.
- Whether merge(with:) with three publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge4_cancel` and a holdout probe.
- What a subscriber of merge(with:) with three publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `merge4_sequence_demand` and a holdout probe.
- Whether merge(with:) with three publishers subscribes the downstream subscriber itself to its
  first publisher or an object of its own, and the text of what it subscribes:
  `merge4_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with three publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge4_subscription_identity`.

`Publisher.merge(with:_:_:_:)` (5 publishers), `Publishers.Merge5`
- Beyond the documented statement (that merge(with:) with four publishers republishes the elements
  of every publisher as they arrive and goes on until all publishers have finished): in which order
  the publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge5_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with four publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge5_empty`.
- Beyond the documented statement (that merge(with:) with four publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge5_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with four publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge5_demand_in_steps` and a holdout probe.
- What merge(with:) with four publishers does with elements that arrive beyond a demand of one, from
  the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge5_more_than_demand` and a holdout probe.
- Whether merge(with:) with four publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge5_cancel` and a holdout probe.
- What a subscriber of merge(with:) with four publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `merge5_sequence_demand` and a holdout probe.
- Whether merge(with:) with four publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes: `merge5_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with four publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge5_subscription_identity`.

`Publisher.merge(with:_:_:_:_:)` (6 publishers), `Publishers.Merge6`
- Beyond the documented statement (that merge(with:) with five publishers republishes the elements
  of every publisher as they arrive and goes on until all publishers have finished): in which order
  the publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge6_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with five publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge6_empty`.
- Beyond the documented statement (that merge(with:) with five publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge6_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with five publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge6_demand_in_steps` and a holdout probe.
- What merge(with:) with five publishers does with elements that arrive beyond a demand of one, from
  the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge6_more_than_demand` and a holdout probe.
- Whether merge(with:) with five publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge6_cancel` and a holdout probe.
- What a subscriber of merge(with:) with five publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `merge6_sequence_demand` and a holdout probe.
- Whether merge(with:) with five publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes: `merge6_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with five publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge6_subscription_identity`.

`Publisher.merge(with:_:_:_:_:_:)` (7 publishers), `Publishers.Merge7`
- Beyond the documented statement (that merge(with:) with six publishers republishes the elements of
  every publisher as they arrive and goes on until all publishers have finished): in which order the
  publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge7_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with six publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge7_empty`.
- Beyond the documented statement (that merge(with:) with six publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge7_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with six publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge7_demand_in_steps` and a holdout probe.
- What merge(with:) with six publishers does with elements that arrive beyond a demand of one, from
  the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge7_more_than_demand` and a holdout probe.
- Whether merge(with:) with six publishers passes cancel() on to every publisher and in which order,
  and what it does with an element, an end, and a failure that arrive afterwards: `merge7_cancel`
  and a holdout probe.
- What a subscriber of merge(with:) with six publishers over sequence publishers of three and of two
  elements receives before it requests, after a request of one, and after an unlimited one: which
  elements are combined with which when every publisher delivers all it has at once:
  `merge7_sequence_demand` and a holdout probe.
- Whether merge(with:) with six publishers subscribes the downstream subscriber itself to its first
  publisher or an object of its own, and the text of what it subscribes: `merge7_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with six publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge7_subscription_identity`.

`Publisher.merge(with:_:_:_:_:_:_:)` (8 publishers), `Publishers.Merge8`
- Beyond the documented statement (that merge(with:) with seven publishers republishes the elements
  of every publisher as they arrive and goes on until all publishers have finished): in which order
  the publishers are subscribed to, what each is asked for and when, what each is handed back for an
  element, and whether the subscriber is finished at the last end only: `merge8_values` and a
  holdout probe.
- Beyond the documented statement (that merge(with:) with seven publishers finishes only when all
  publishers have finished): what the publishers that are still running see when the first finishes
  without an element, and whether any is cancelled at the last end: `merge8_empty`.
- Beyond the documented statement (that merge(with:) with seven publishers fails when one of its
  publishers fails): whether the failure is passed on at once, whether and in which order the other
  publishers are cancelled, and what a publisher is handed back for an element it sends after the
  failure: `merge8_upstream_failure` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with seven publishers asks a
  publisher for anything before its subscriber requests, and what each publisher is asked for, and
  in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge8_demand_in_steps` and a holdout probe.
- What merge(with:) with seven publishers does with elements that arrive beyond a demand of one,
  from the publisher that used it and from another: whether each is kept and delivered at the next
  request, in which order, or dropped, and what the publishers are asked for at each request:
  `merge8_more_than_demand` and a holdout probe.
- Whether merge(with:) with seven publishers passes cancel() on to every publisher and in which
  order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge8_cancel` and a holdout probe.
- What a subscriber of merge(with:) with seven publishers over sequence publishers of three and of
  two elements receives before it requests, after a request of one, and after an unlimited one:
  which elements are combined with which when every publisher delivers all it has at once:
  `merge8_sequence_demand` and a holdout probe.
- Whether merge(with:) with seven publishers subscribes the downstream subscriber itself to its
  first publisher or an object of its own, and the text of what it subscribes:
  `merge8_inner_identity`.
- Whether the subscription a subscriber of merge(with:) with seven publishers receives is one a
  publisher handed over or an object of the operator, and its text: `merge8_subscription_identity`.

`Publisher.merge(with:)` with a publisher of the type of the receiver, `Publishers.MergeMany`
- Beyond the documented statement (that merge(with:) with a publisher of the same type republishes
  the elements of every publisher as they arrive and goes on until all publishers have finished): in
  which order the publishers are subscribed to, what each is asked for and when, what each is handed
  back for an element, and whether the subscriber is finished at the last end only:
  `merge_many_values` and a holdout probe.
- Beyond the documented statement (that merge(with:) with a publisher of the same type finishes only
  when all publishers have finished): what the publishers that are still running see when the first
  finishes without an element, and whether any is cancelled at the last end: `merge_many_empty`.
- What merge(with:) with a publisher of the same type does when one publisher finishes after an
  element while the others go on: whether their elements still pass, and what each is handed back:
  `merge_many_one_finishes_first` and a holdout probe.
- What merge(with:) with a publisher of the same type does when the last publisher finishes without
  an element while the first has sent one: whether the first goes on undisturbed and what it is
  handed back for its next element: `merge_many_last_finishes_without_element`.
- Beyond the documented statement (that merge(with:) with a publisher of the same type fails when
  one of its publishers fails): whether the failure is passed on at once, whether and in which order
  the other publishers are cancelled, and what a publisher is handed back for an element it sends
  after the failure: `merge_many_upstream_failure` and a holdout probe.
- Whether merge(with:) with a publisher of the same type passes on a failure of its last publisher
  that comes before any element, whether the publishers before it are cancelled, and what the first
  is handed back for an element it sends afterwards: `merge_many_failure_before_elements` and a
  holdout probe.
- How many failures a subscriber of merge(with:) with a publisher of the same type receives, and
  which, when two publishers fail one after the other with different errors:
  `merge_many_second_failure`.
- What merge(with:) with a publisher of the same type does with an element and a failure its
  publishers send after all of them finished: what the publisher is handed back and whether anything
  more reaches the subscriber: `merge_many_after_completion` and a holdout probe.
- Unspecified, which says of combineLatest only that requests are passed through to all publishers
  and nothing of the kind of zip and merge: whether merge(with:) with a publisher of the same type
  asks a publisher for anything before its subscriber requests, and what each publisher is asked
  for, and in which order, for a first request of 2, a second of 1, and an unlimited third:
  `merge_many_demand_in_steps` and a holdout probe.
- What merge(with:) with a publisher of the same type does with elements that arrive beyond a demand
  of one, from the publisher that used it and from another: whether each is kept and delivered at
  the next request, in which order, or dropped, and what the publishers are asked for at each
  request: `merge_many_more_than_demand` and a holdout probe.
- What merge(with:) with a publisher of the same type does with the demand of one its subscriber
  returns from receive(_:) for each value after a first request of one: whether a publisher is
  handed it back, is asked for it through its subscription, or neither, and whether the following
  values are delivered: `merge_many_returned_demand` and a holdout probe.
- What merge(with:) with a publisher of the same type does with elements its publishers send
  although its subscriber has requested nothing: what each publisher is handed back, and which of
  the elements, if any, the subscriber receives once it requests one and then an unlimited number:
  `merge_many_value_without_demand` and a holdout probe.
- Whether merge(with:) with a publisher of the same type passes cancel() on to every publisher and
  in which order, and what it does with an element, an end, and a failure that arrive afterwards:
  `merge_many_cancel` and a holdout probe.
- What merge(with:) with a publisher of the same type passes on for a second cancel() and for a
  request made after cancel(): `merge_many_cancel_twice`.
- What merge(with:) with a publisher of the same type passes on for a cancel() that comes before any
  element, and whether elements and ends sent after it still reach the subscriber:
  `merge_many_cancel_before_elements` and a holdout probe.
- What merge(with:) with a publisher of the same type does with requests its subscriber makes after
  it finished: whether anything is passed on to a publisher: `merge_many_request_after_result` and a
  holdout probe.
- Whether merge(with:) with a publisher of the same type finishes its subscriber although it
  requested nothing, and at which of the ends of its publishers: `merge_many_end_without_demand`.
- Whether merge(with:) with a publisher of the same type passes a failure of a publisher on at once
  although its subscriber requested nothing, and whether the other publishers are cancelled then:
  `merge_many_failure_without_demand` and a holdout probe.
- What a subscriber of merge(with:) with a publisher of the same type that requested nothing
  receives when every publisher sent an element and then finished: whether the end comes at once or
  only after a request, and whether the elements sent before are delivered at that request:
  `merge_many_finish_while_holding` and a holdout probe.
- Whether a subscriber of merge(with:) with a publisher of the same type receives its subscription
  before the first publisher has handed one over, whether the other publishers are asked for
  anything in the meantime, and what that publisher is asked for once it does:
  `merge_many_late_subscription` and a holdout probe.
- Whether a subscriber of merge(with:) with a publisher of the same type receives its subscription
  before the last publisher has handed one over, whether the other publishers are asked for anything
  in the meantime, and what that publisher is asked for once it does:
  `merge_many_late_subscription_last`.
- What merge(with:) with a publisher of the same type does with a second subscription its first
  publisher hands over: whether it requests from it, cancels it, or ignores it:
  `merge_many_second_subscription`.
- What merge(with:) with a publisher of the same type does with an element its first publisher sends
  before it handed over a subscription: whether the element counts, what the publisher is handed
  back, and what follows once the subscription arrives: `merge_many_value_before_subscription`.
- What merge(with:) with a publisher of the same type does with an end its first publisher sends
  before it handed over a subscription, and with the subscription that arrives afterwards:
  `merge_many_completion_before_subscription`.
- What merge(with:) with a publisher of the same type does with a failure its first publisher sends
  before it handed over a subscription: whether the subscriber receives it, whether the other
  publishers are cancelled, and what becomes of the subscription that arrives afterwards:
  `merge_many_failure_before_subscription`.
- What the publisher merge(with:) with a publisher of the same type returns holds, in which place it
  holds each publisher, and whether a publisher is subscribed to before a subscriber arrives:
  `merge_many_stored`.
- What a subscriber of merge(with:) with a publisher of the same type over sequence publishers of
  three and of two elements receives before it requests, after a request of one, and after an
  unlimited one: which elements are combined with which when every publisher delivers all it has at
  once: `merge_many_sequence_demand` and a holdout probe.
- What a sink on merge(with:) with a publisher of the same type over sequence publishers that cannot
  fail receives, and whether it is finished: `merge_many_sequence_values`.
- What a sink on merge(with:) with a publisher of the same type over Just publishers receives: the
  one value of each and the end: `merge_many_just`.
- What two sinks on one publisher made by merge(with:) with a publisher of the same type over
  PassthroughSubjects receive when the second subscribes after every subject sent an element:
  whether each has a state of its own that starts when it subscribes:
  `merge_many_subject_two_sinks`.
- What a sink on merge(with:) with a publisher of the same type over CurrentValueSubjects receives
  at once from their current values, and for the next element of each:
  `merge_many_current_value_subjects`.
- What a subscriber of merge(with:) with a publisher of the same type receives when one
  PassthroughSubject is given in every place: how often and with which elements each element of the
  subject is published, and how many ends arrive: `merge_many_same_subject`.
- Whether what merge(with:) with a publisher of the same type subscribes to its first publisher has
  a text, a mirror, and a playground description, and is a subscription:
  `merge_many_inner_describable`.
- Whether merge(with:) with a publisher of the same type subscribes the downstream subscriber itself
  to its first publisher or an object of its own, and the text of what it subscribes:
  `merge_many_inner_identity`.
- The labels of the children and the display style of the mirror of what merge(with:) with a
  publisher of the same type subscribes to its first publisher: `merge_many_inner_mirror`.
- The playground description of what merge(with:) with a publisher of the same type subscribes to
  its first publisher: `merge_many_inner_playground`.
- Whether merge(with:) with a publisher of the same type subscribes the downstream subscriber itself
  to its last publisher or an object of its own, and the text of what it subscribes:
  `merge_many_inner_last_identity`.
- The labels of the children and the display style of the mirror of what merge(with:) with a
  publisher of the same type subscribes to its last publisher: `merge_many_inner_last_mirror`.
- Whether the subscription a subscriber of merge(with:) with a publisher of the same type receives
  has a text, a mirror, and a playground description of its own:
  `merge_many_subscription_describable`.
- Whether the subscription a subscriber of merge(with:) with a publisher of the same type receives
  is one a publisher handed over or an object of the operator, and its text:
  `merge_many_subscription_identity`.
- The labels of the children and the display style of the mirror of the subscription a subscriber of
  merge(with:) with a publisher of the same type receives: `merge_many_subscription_mirror`.
- The playground description of the subscription a subscriber of merge(with:) with a publisher of
  the same type receives: `merge_many_subscription_playground`.
- Whether merge(with:) with a publisher of the same type lets go of its subscriber on cancel(),
  while the publishers and the subscription are still referred to: `merge_many_releases_on_cancel`.
- Whether merge(with:) with a publisher of the same type lets go of its subscriber when all its
  publishers have finished, while the publishers and the subscription are still referred to:
  `merge_many_releases_on_finish`.

The form with a closure of `Publisher.combineLatest(_:_:)` (two publishers), which returns `Publishers.Map` over `Publishers.CombineLatest`
- Beyond the documented statement (that combineLatest with one publisher and a closure calls the
  closure with the most recent element of each publisher and publishes what it returns): when the
  closure runs relative to the request and the delivery, and what the publishers are handed back:
  `combine_latest_transform_values` and a holdout probe.
- Whether the closure of combineLatest with one publisher and a closure runs while only the first
  publisher has sent elements, and what its subscriber receives when that publisher then finishes:
  `combine_latest_transform_not_called_before_all`.
- Beyond the documented statement (that combineLatest with one publisher and a closure fails when
  one of its publishers fails): whether the closure still runs for an element that arrives after the
  failure: `combine_latest_transform_upstream_failure` and a holdout probe.
- Whether the closure of combineLatest with one publisher and a closure runs for elements that
  arrive beyond a demand of one, at their arrival or at the next request, or not at all:
  `combine_latest_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that combineLatest with one
  publisher and a closure returns holds the publisher the form without a closure returns for the
  same publishers, and a transform that applies the closure to the members of a tuple:
  `combine_latest_transform_map_upstream`.
- What a sink on combineLatest with one publisher and a closure over sequence publishers that cannot
  fail receives, and whether it is finished: `combine_latest_transform_sequence_values`.

The form with a closure of `Publisher.combineLatest(_:_:_:)` (three publishers), which returns `Publishers.Map` over `Publishers.CombineLatest3`
- Beyond the documented statement (that combineLatest with two publishers and a closure calls the
  closure with the most recent element of each publisher and publishes what it returns): when the
  closure runs relative to the request and the delivery, and what the publishers are handed back:
  `combine_latest3_transform_values` and a holdout probe.
- Whether the closure of combineLatest with two publishers and a closure runs while only the first
  publisher has sent elements, and what its subscriber receives when that publisher then finishes:
  `combine_latest3_transform_not_called_before_all`.
- Beyond the documented statement (that combineLatest with two publishers and a closure fails when
  one of its publishers fails): whether the closure still runs for an element that arrives after the
  failure: `combine_latest3_transform_upstream_failure` and a holdout probe.
- Whether the closure of combineLatest with two publishers and a closure runs for elements that
  arrive beyond a demand of one, at their arrival or at the next request, or not at all:
  `combine_latest3_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that combineLatest with two
  publishers and a closure returns holds the publisher the form without a closure returns for the
  same publishers, and a transform that applies the closure to the members of a tuple:
  `combine_latest3_transform_map_upstream`.
- What a sink on combineLatest with two publishers and a closure over sequence publishers that
  cannot fail receives, and whether it is finished: `combine_latest3_transform_sequence_values`.

The form with a closure of `Publisher.combineLatest(_:_:_:_:)` (four publishers), which returns `Publishers.Map` over `Publishers.CombineLatest4`
- Beyond the documented statement (that combineLatest with three publishers and a closure calls the
  closure with the most recent element of each publisher and publishes what it returns): when the
  closure runs relative to the request and the delivery, and what the publishers are handed back:
  `combine_latest4_transform_values` and a holdout probe.
- Whether the closure of combineLatest with three publishers and a closure runs while only the first
  publisher has sent elements, and what its subscriber receives when that publisher then finishes:
  `combine_latest4_transform_not_called_before_all`.
- Beyond the documented statement (that combineLatest with three publishers and a closure fails when
  one of its publishers fails): whether the closure still runs for an element that arrives after the
  failure: `combine_latest4_transform_upstream_failure` and a holdout probe.
- Whether the closure of combineLatest with three publishers and a closure runs for elements that
  arrive beyond a demand of one, at their arrival or at the next request, or not at all:
  `combine_latest4_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that combineLatest with three
  publishers and a closure returns holds the publisher the form without a closure returns for the
  same publishers, and a transform that applies the closure to the members of a tuple:
  `combine_latest4_transform_map_upstream`.
- What a sink on combineLatest with three publishers and a closure over sequence publishers that
  cannot fail receives, and whether it is finished: `combine_latest4_transform_sequence_values`.

The form with a closure of `Publisher.zip(_:_:)` (two publishers), which returns `Publishers.Map` over `Publishers.Zip`
- Beyond the documented statement (that zip with one publisher and a closure calls the closure with
  the oldest unused element of each publisher and publishes what it returns): when the closure runs
  relative to the request and the delivery, and what the publishers are handed back:
  `zip_transform_values` and a holdout probe.
- Whether the closure of zip with one publisher and a closure runs while only the first publisher
  has sent elements, and what its subscriber receives when that publisher then finishes:
  `zip_transform_not_called_before_all`.
- Beyond the documented statement (that zip with one publisher and a closure fails when one of its
  publishers fails): whether the closure still runs for an element that arrives after the failure:
  `zip_transform_upstream_failure` and a holdout probe.
- Whether the closure of zip with one publisher and a closure runs for elements that arrive beyond a
  demand of one, at their arrival or at the next request, or not at all:
  `zip_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that zip with one publisher and a
  closure returns holds the publisher the form without a closure returns for the same publishers,
  and a transform that applies the closure to the members of a tuple: `zip_transform_map_upstream`.
- What a sink on zip with one publisher and a closure over sequence publishers that cannot fail
  receives, and whether it is finished: `zip_transform_sequence_values`.

The form with a closure of `Publisher.zip(_:_:_:)` (three publishers), which returns `Publishers.Map` over `Publishers.Zip3`
- Beyond the documented statement (that zip with two publishers and a closure calls the closure with
  the oldest unused element of each publisher and publishes what it returns): when the closure runs
  relative to the request and the delivery, and what the publishers are handed back:
  `zip3_transform_values` and a holdout probe.
- Whether the closure of zip with two publishers and a closure runs while only the first publisher
  has sent elements, and what its subscriber receives when that publisher then finishes:
  `zip3_transform_not_called_before_all`.
- Beyond the documented statement (that zip with two publishers and a closure fails when one of its
  publishers fails): whether the closure still runs for an element that arrives after the failure:
  `zip3_transform_upstream_failure` and a holdout probe.
- Whether the closure of zip with two publishers and a closure runs for elements that arrive beyond
  a demand of one, at their arrival or at the next request, or not at all:
  `zip3_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that zip with two publishers and a
  closure returns holds the publisher the form without a closure returns for the same publishers,
  and a transform that applies the closure to the members of a tuple: `zip3_transform_map_upstream`.
- What a sink on zip with two publishers and a closure over sequence publishers that cannot fail
  receives, and whether it is finished: `zip3_transform_sequence_values`.

The form with a closure of `Publisher.zip(_:_:_:_:)` (four publishers), which returns `Publishers.Map` over `Publishers.Zip4`
- Beyond the documented statement (that zip with three publishers and a closure calls the closure
  with the oldest unused element of each publisher and publishes what it returns): when the closure
  runs relative to the request and the delivery, and what the publishers are handed back:
  `zip4_transform_values` and a holdout probe.
- Whether the closure of zip with three publishers and a closure runs while only the first publisher
  has sent elements, and what its subscriber receives when that publisher then finishes:
  `zip4_transform_not_called_before_all`.
- Beyond the documented statement (that zip with three publishers and a closure fails when one of
  its publishers fails): whether the closure still runs for an element that arrives after the
  failure: `zip4_transform_upstream_failure` and a holdout probe.
- Whether the closure of zip with three publishers and a closure runs for elements that arrive
  beyond a demand of one, at their arrival or at the next request, or not at all:
  `zip4_transform_more_than_demand`.
- Unspecified beyond the return type: whether the Publishers.Map that zip with three publishers and
  a closure returns holds the publisher the form without a closure returns for the same publishers,
  and a transform that applies the closure to the members of a tuple: `zip4_transform_map_upstream`.
- What a sink on zip with three publishers and a closure over sequence publishers that cannot fail
  receives, and whether it is finished: `zip4_transform_sequence_values`.

The members of `Publishers.CombineLatest`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.CombineLatest.init(_:_:) receives, and what
  the publishers given are asked for and handed back: `CombineLatest_init_values` and a holdout
  probe.
- What Publishers.CombineLatest.init(_:_:) does at the call: whether it subscribes to a publisher or
  runs anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `CombineLatest_init_boundary`.
- Whether a publisher made with Publishers.CombineLatest.init(_:_:) behaves as the one combineLatest
  with one publisher returns: the events of both for the same elements:
  `CombineLatest_init_same_as_operator`.
- Whether the publisher combineLatest with one publisher returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `combine_latest_equal_from_operator`.

The members of `Publishers.CombineLatest3`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.CombineLatest3.init(_:_:_:) receives, and
  what the publishers given are asked for and handed back: `CombineLatest3_init_values` and a
  holdout probe.
- What Publishers.CombineLatest3.init(_:_:_:) does at the call: whether it subscribes to a publisher
  or runs anything before a subscriber arrives, and what a subscriber receives when the publishers
  then finish without an element: `CombineLatest3_init_boundary`.
- Whether a publisher made with Publishers.CombineLatest3.init(_:_:_:) behaves as the one
  combineLatest with two publishers returns: the events of both for the same elements:
  `CombineLatest3_init_same_as_operator`.
- Unspecified of Publishers.CombineLatest3, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers made of equal publishers are equal:
  `combine_latest3_equal_same` and a holdout probe.
- Unspecified of Publishers.CombineLatest3, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers whose first publishers differ and whose other
  publishers are equal are unequal: `combine_latest3_equal_different_first`.
- Unspecified of Publishers.CombineLatest3, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers whose last publishers differ and whose other publishers
  are equal are unequal: `combine_latest3_equal_different_last`.
- Whether the publisher combineLatest with two publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `combine_latest3_equal_from_operator`.

The members of `Publishers.CombineLatest4`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.CombineLatest4.init(_:_:_:_:) receives, and
  what the publishers given are asked for and handed back: `CombineLatest4_init_values` and a
  holdout probe.
- What Publishers.CombineLatest4.init(_:_:_:_:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  publishers then finish without an element: `CombineLatest4_init_boundary`.
- Whether a publisher made with Publishers.CombineLatest4.init(_:_:_:_:) behaves as the one
  combineLatest with three publishers returns: the events of both for the same elements:
  `CombineLatest4_init_same_as_operator`.
- Unspecified of Publishers.CombineLatest4, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers made of equal publishers are equal:
  `combine_latest4_equal_same` and a holdout probe.
- Unspecified of Publishers.CombineLatest4, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers whose first publishers differ and whose other
  publishers are equal are unequal: `combine_latest4_equal_different_first`.
- Unspecified of Publishers.CombineLatest4, whose page lists Equatable among the conformances and
  has no page for ==: whether two publishers whose last publishers differ and whose other publishers
  are equal are unequal: `combine_latest4_equal_different_last`.
- Whether the publisher combineLatest with three publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `combine_latest4_equal_from_operator`.

The members of `Publishers.Zip`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.Zip.init(_:_:) receives, and what the
  publishers given are asked for and handed back: `Zip_init_values` and a holdout probe.
- What Publishers.Zip.init(_:_:) does at the call: whether it subscribes to a publisher or runs
  anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Zip_init_boundary`.
- Whether a publisher made with Publishers.Zip.init(_:_:) behaves as the one zip with one publisher
  returns: the events of both for the same elements: `Zip_init_same_as_operator`.
- Whether the publisher zip with one publisher returns over Just publishers is equal to one made
  with the initializer from the same publishers in the same order: `zip_equal_from_operator`.

The members of `Publishers.Zip3`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.Zip3.init(_:_:_:) receives, and what the
  publishers given are asked for and handed back: `Zip3_init_values` and a holdout probe.
- What Publishers.Zip3.init(_:_:_:) does at the call: whether it subscribes to a publisher or runs
  anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Zip3_init_boundary`.
- Whether a publisher made with Publishers.Zip3.init(_:_:_:) behaves as the one zip with two
  publishers returns: the events of both for the same elements: `Zip3_init_same_as_operator`.
- Whether the publisher zip with two publishers returns over Just publishers is equal to one made
  with the initializer from the same publishers in the same order: `zip3_equal_from_operator`.

The members of `Publishers.Zip4`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.Zip4.init(_:_:_:_:) receives, and what the
  publishers given are asked for and handed back: `Zip4_init_values` and a holdout probe.
- What Publishers.Zip4.init(_:_:_:_:) does at the call: whether it subscribes to a publisher or runs
  anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Zip4_init_boundary`.
- Whether a publisher made with Publishers.Zip4.init(_:_:_:_:) behaves as the one zip with three
  publishers returns: the events of both for the same elements: `Zip4_init_same_as_operator`.
- Whether the publisher zip with three publishers returns over Just publishers is equal to one made
  with the initializer from the same publishers in the same order: `zip4_equal_from_operator`.

The members of `Publishers.Merge`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge.init(_:_:) receives, and what the
  publishers given are asked for and handed back: `Merge_init_values` and a holdout probe.
- What Publishers.Merge.init(_:_:) does at the call: whether it subscribes to a publisher or runs
  anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Merge_init_boundary`.
- Whether a publisher made with Publishers.Merge.init(_:_:) behaves as the one merge(with:) with one
  publisher of another type returns: the events of both for the same elements:
  `Merge_init_same_as_operator`.
- Unspecified of Publishers.Merge, whose page of == breaks off in the sentence that states the
  result: whether two publishers made of equal publishers are equal: `merge_equal_same` and a
  holdout probe.
- Unspecified of Publishers.Merge, whose page of == breaks off in the sentence that states the
  result: whether two publishers whose first publishers differ and whose other publishers are equal
  are unequal: `merge_equal_different_first`.
- Unspecified of Publishers.Merge, whose page of == breaks off in the sentence that states the
  result: whether two publishers whose last publishers differ and whose other publishers are equal
  are unequal: `merge_equal_different_last`.
- Whether the publisher merge(with:) with one publisher of another type returns over Just publishers
  is equal to one made with the initializer from the same publishers in the same order:
  `merge_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of two publishers and one more receives, in
  which order the three publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the three ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge_merge_with_1_empty`.
- In which places the publisher Publishers.Merge.merge(with:) returns holds the two publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge3 made of all of them in
  that order: `Merge_merge_with_1_same_as_init`.
- Unspecified, whose page of Publishers.Merge.merge(with:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of two publishers and two more receives, in
  which order the four publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_2_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:_:) subscribes to a publisher or runs anything at the call,
  and at which of the four ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge_merge_with_2_empty`.
- In which places the publisher Publishers.Merge.merge(with:_:) returns holds the two publishers of
  the receiver and the two given: whether it is equal to a Publishers.Merge4 made of all of them in
  that order: `Merge_merge_with_2_same_as_init`.
- Unspecified, whose page of Publishers.Merge.merge(with:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of two publishers and three more receives, in
  which order the five publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_3_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:_:_:) subscribes to a publisher or runs anything at the call,
  and at which of the five ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge_merge_with_3_empty`.
- In which places the publisher Publishers.Merge.merge(with:_:_:) returns holds the two publishers
  of the receiver and the three given: whether it is equal to a Publishers.Merge5 made of all of
  them in that order: `Merge_merge_with_3_same_as_init`.
- Unspecified, whose page of Publishers.Merge.merge(with:_:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of two publishers and four more receives, in
  which order the six publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_4_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the six ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge_merge_with_4_empty`.
- In which places the publisher Publishers.Merge.merge(with:_:_:_:) returns holds the two publishers
  of the receiver and the four given: whether it is equal to a Publishers.Merge6 made of all of them
  in that order: `Merge_merge_with_4_same_as_init`.
- Unspecified, whose page of Publishers.Merge.merge(with:_:_:_:_:) gives the declaration only: what
  a subscriber of the publisher it returns for a merge of two publishers and five more receives, in
  which order the seven publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_5_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:_:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the seven ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge_merge_with_5_empty`.
- In which places the publisher Publishers.Merge.merge(with:_:_:_:_:) returns holds the two
  publishers of the receiver and the five given: whether it is equal to a Publishers.Merge7 made of
  all of them in that order: `Merge_merge_with_5_same_as_init`.
- Unspecified, whose page of Publishers.Merge.merge(with:_:_:_:_:_:) gives the declaration only:
  what a subscriber of the publisher it returns for a merge of two publishers and six more receives,
  in which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge_merge_with_6_values` and a holdout probe.
- Whether Publishers.Merge.merge(with:_:_:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the eight ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge_merge_with_6_empty`.
- In which places the publisher Publishers.Merge.merge(with:_:_:_:_:_:) returns holds the two
  publishers of the receiver and the six given: whether it is equal to a Publishers.Merge8 made of
  all of them in that order: `Merge_merge_with_6_same_as_init`.

The members of `Publishers.Merge3`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge3.init(_:_:_:) receives, and what the
  publishers given are asked for and handed back: `Merge3_init_values` and a holdout probe.
- What Publishers.Merge3.init(_:_:_:) does at the call: whether it subscribes to a publisher or runs
  anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Merge3_init_boundary`.
- Whether a publisher made with Publishers.Merge3.init(_:_:_:) behaves as the one merge(with:) with
  two publishers returns: the events of both for the same elements: `Merge3_init_same_as_operator`.
- Whether the publisher merge(with:) with two publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge3_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge3.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of three publishers and one more receives, in
  which order the four publishers are subscribed to, and what each is asked for and handed back:
  `Merge3_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge3.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the four ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge3_merge_with_1_empty`.
- In which places the publisher Publishers.Merge3.merge(with:) returns holds the three publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge4 made of all of them in
  that order: `Merge3_merge_with_1_same_as_init`.
- Unspecified, whose page of Publishers.Merge3.merge(with:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of three publishers and two more receives, in
  which order the five publishers are subscribed to, and what each is asked for and handed back:
  `Merge3_merge_with_2_values` and a holdout probe.
- Whether Publishers.Merge3.merge(with:_:) subscribes to a publisher or runs anything at the call,
  and at which of the five ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge3_merge_with_2_empty`.
- In which places the publisher Publishers.Merge3.merge(with:_:) returns holds the three publishers
  of the receiver and the two given: whether it is equal to a Publishers.Merge5 made of all of them
  in that order: `Merge3_merge_with_2_same_as_init`.
- Unspecified, whose page of Publishers.Merge3.merge(with:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of three publishers and three more receives, in
  which order the six publishers are subscribed to, and what each is asked for and handed back:
  `Merge3_merge_with_3_values` and a holdout probe.
- Whether Publishers.Merge3.merge(with:_:_:) subscribes to a publisher or runs anything at the call,
  and at which of the six ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge3_merge_with_3_empty`.
- In which places the publisher Publishers.Merge3.merge(with:_:_:) returns holds the three
  publishers of the receiver and the three given: whether it is equal to a Publishers.Merge6 made of
  all of them in that order: `Merge3_merge_with_3_same_as_init`.
- Unspecified, whose page of Publishers.Merge3.merge(with:_:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of three publishers and four more receives, in
  which order the seven publishers are subscribed to, and what each is asked for and handed back:
  `Merge3_merge_with_4_values` and a holdout probe.
- Whether Publishers.Merge3.merge(with:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the seven ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge3_merge_with_4_empty`.
- In which places the publisher Publishers.Merge3.merge(with:_:_:_:) returns holds the three
  publishers of the receiver and the four given: whether it is equal to a Publishers.Merge7 made of
  all of them in that order: `Merge3_merge_with_4_same_as_init`.
- Unspecified, whose page of Publishers.Merge3.merge(with:_:_:_:_:) gives the declaration only: what
  a subscriber of the publisher it returns for a merge of three publishers and five more receives,
  in which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge3_merge_with_5_values` and a holdout probe.
- Whether Publishers.Merge3.merge(with:_:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the eight ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge3_merge_with_5_empty`.
- In which places the publisher Publishers.Merge3.merge(with:_:_:_:_:) returns holds the three
  publishers of the receiver and the five given: whether it is equal to a Publishers.Merge8 made of
  all of them in that order: `Merge3_merge_with_5_same_as_init`.

The members of `Publishers.Merge4`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge4.init(_:_:_:_:) receives, and what the
  publishers given are asked for and handed back: `Merge4_init_values` and a holdout probe.
- What Publishers.Merge4.init(_:_:_:_:) does at the call: whether it subscribes to a publisher or
  runs anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Merge4_init_boundary`.
- Whether a publisher made with Publishers.Merge4.init(_:_:_:_:) behaves as the one merge(with:)
  with three publishers returns: the events of both for the same elements:
  `Merge4_init_same_as_operator`.
- Whether the publisher merge(with:) with three publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge4_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge4.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of four publishers and one more receives, in
  which order the five publishers are subscribed to, and what each is asked for and handed back:
  `Merge4_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge4.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the five ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge4_merge_with_1_empty`.
- In which places the publisher Publishers.Merge4.merge(with:) returns holds the four publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge5 made of all of them in
  that order: `Merge4_merge_with_1_same_as_init`.
- Unspecified, whose page of Publishers.Merge4.merge(with:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of four publishers and two more receives, in
  which order the six publishers are subscribed to, and what each is asked for and handed back:
  `Merge4_merge_with_2_values` and a holdout probe.
- Whether Publishers.Merge4.merge(with:_:) subscribes to a publisher or runs anything at the call,
  and at which of the six ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge4_merge_with_2_empty`.
- In which places the publisher Publishers.Merge4.merge(with:_:) returns holds the four publishers
  of the receiver and the two given: whether it is equal to a Publishers.Merge6 made of all of them
  in that order: `Merge4_merge_with_2_same_as_init`.
- Unspecified, whose page of Publishers.Merge4.merge(with:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of four publishers and three more receives, in
  which order the seven publishers are subscribed to, and what each is asked for and handed back:
  `Merge4_merge_with_3_values` and a holdout probe.
- Whether Publishers.Merge4.merge(with:_:_:) subscribes to a publisher or runs anything at the call,
  and at which of the seven ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge4_merge_with_3_empty`.
- In which places the publisher Publishers.Merge4.merge(with:_:_:) returns holds the four publishers
  of the receiver and the three given: whether it is equal to a Publishers.Merge7 made of all of
  them in that order: `Merge4_merge_with_3_same_as_init`.
- Unspecified, whose page of Publishers.Merge4.merge(with:_:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of four publishers and four more receives, in
  which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge4_merge_with_4_values` and a holdout probe.
- Whether Publishers.Merge4.merge(with:_:_:_:) subscribes to a publisher or runs anything at the
  call, and at which of the eight ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge4_merge_with_4_empty`.
- In which places the publisher Publishers.Merge4.merge(with:_:_:_:) returns holds the four
  publishers of the receiver and the four given: whether it is equal to a Publishers.Merge8 made of
  all of them in that order: `Merge4_merge_with_4_same_as_init`.

The members of `Publishers.Merge5`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge5.init(_:_:_:_:_:) receives, and what
  the publishers given are asked for and handed back: `Merge5_init_values` and a holdout probe.
- What Publishers.Merge5.init(_:_:_:_:_:) does at the call: whether it subscribes to a publisher or
  runs anything before a subscriber arrives, and what a subscriber receives when the publishers then
  finish without an element: `Merge5_init_boundary`.
- Whether a publisher made with Publishers.Merge5.init(_:_:_:_:_:) behaves as the one merge(with:)
  with four publishers returns: the events of both for the same elements:
  `Merge5_init_same_as_operator`.
- Whether the publisher merge(with:) with four publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge5_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge5.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of five publishers and one more receives, in
  which order the six publishers are subscribed to, and what each is asked for and handed back:
  `Merge5_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge5.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the six ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge5_merge_with_1_empty`.
- In which places the publisher Publishers.Merge5.merge(with:) returns holds the five publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge6 made of all of them in
  that order: `Merge5_merge_with_1_same_as_init`.
- Unspecified, whose page of Publishers.Merge5.merge(with:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of five publishers and two more receives, in
  which order the seven publishers are subscribed to, and what each is asked for and handed back:
  `Merge5_merge_with_2_values` and a holdout probe.
- Whether Publishers.Merge5.merge(with:_:) subscribes to a publisher or runs anything at the call,
  and at which of the seven ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge5_merge_with_2_empty`.
- In which places the publisher Publishers.Merge5.merge(with:_:) returns holds the five publishers
  of the receiver and the two given: whether it is equal to a Publishers.Merge7 made of all of them
  in that order: `Merge5_merge_with_2_same_as_init`.
- Unspecified, whose page of Publishers.Merge5.merge(with:_:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of five publishers and three more receives, in
  which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge5_merge_with_3_values` and a holdout probe.
- Whether Publishers.Merge5.merge(with:_:_:) subscribes to a publisher or runs anything at the call,
  and at which of the eight ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge5_merge_with_3_empty`.
- In which places the publisher Publishers.Merge5.merge(with:_:_:) returns holds the five publishers
  of the receiver and the three given: whether it is equal to a Publishers.Merge8 made of all of
  them in that order: `Merge5_merge_with_3_same_as_init`.

The members of `Publishers.Merge6`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge6.init(_:_:_:_:_:_:) receives, and what
  the publishers given are asked for and handed back: `Merge6_init_values` and a holdout probe.
- What Publishers.Merge6.init(_:_:_:_:_:_:) does at the call: whether it subscribes to a publisher
  or runs anything before a subscriber arrives, and what a subscriber receives when the publishers
  then finish without an element: `Merge6_init_boundary`.
- Whether a publisher made with Publishers.Merge6.init(_:_:_:_:_:_:) behaves as the one merge(with:)
  with five publishers returns: the events of both for the same elements:
  `Merge6_init_same_as_operator`.
- Whether the publisher merge(with:) with five publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge6_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge6.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of six publishers and one more receives, in
  which order the seven publishers are subscribed to, and what each is asked for and handed back:
  `Merge6_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge6.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the seven ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge6_merge_with_1_empty`.
- In which places the publisher Publishers.Merge6.merge(with:) returns holds the six publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge7 made of all of them in
  that order: `Merge6_merge_with_1_same_as_init`.
- Unspecified, whose page of Publishers.Merge6.merge(with:_:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of six publishers and two more receives, in
  which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge6_merge_with_2_values` and a holdout probe.
- Whether Publishers.Merge6.merge(with:_:) subscribes to a publisher or runs anything at the call,
  and at which of the eight ends a subscriber of the publisher it returns is finished when no
  publisher sends an element: `Merge6_merge_with_2_empty`.
- In which places the publisher Publishers.Merge6.merge(with:_:) returns holds the six publishers of
  the receiver and the two given: whether it is equal to a Publishers.Merge8 made of all of them in
  that order: `Merge6_merge_with_2_same_as_init`.

The members of `Publishers.Merge7`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.Merge7.init(_:_:_:_:_:_:_:) receives, and
  what the publishers given are asked for and handed back: `Merge7_init_values` and a holdout probe.
- What Publishers.Merge7.init(_:_:_:_:_:_:_:) does at the call: whether it subscribes to a publisher
  or runs anything before a subscriber arrives, and what a subscriber receives when the publishers
  then finish without an element: `Merge7_init_boundary`.
- Whether a publisher made with Publishers.Merge7.init(_:_:_:_:_:_:_:) behaves as the one
  merge(with:) with six publishers returns: the events of both for the same elements:
  `Merge7_init_same_as_operator`.
- Whether the publisher merge(with:) with six publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge7_equal_from_operator`.
- Unspecified, whose page of Publishers.Merge7.merge(with:) gives the declaration only: what a
  subscriber of the publisher it returns for a merge of seven publishers and one more receives, in
  which order the eight publishers are subscribed to, and what each is asked for and handed back:
  `Merge7_merge_with_1_values` and a holdout probe.
- Whether Publishers.Merge7.merge(with:) subscribes to a publisher or runs anything at the call, and
  at which of the eight ends a subscriber of the publisher it returns is finished when no publisher
  sends an element: `Merge7_merge_with_1_empty`.
- In which places the publisher Publishers.Merge7.merge(with:) returns holds the seven publishers of
  the receiver and the one given: whether it is equal to a Publishers.Merge8 made of all of them in
  that order: `Merge7_merge_with_1_same_as_init`.

The members of `Publishers.Merge8`: initializers, properties, `==`
- What a subscriber of a publisher made with Publishers.Merge8.init(_:_:_:_:_:_:_:_:) receives, and
  what the publishers given are asked for and handed back: `Merge8_init_values` and a holdout probe.
- What Publishers.Merge8.init(_:_:_:_:_:_:_:_:) does at the call: whether it subscribes to a
  publisher or runs anything before a subscriber arrives, and what a subscriber receives when the
  publishers then finish without an element: `Merge8_init_boundary`.
- Whether a publisher made with Publishers.Merge8.init(_:_:_:_:_:_:_:_:) behaves as the one
  merge(with:) with seven publishers returns: the events of both for the same elements:
  `Merge8_init_same_as_operator`.
- Whether the publisher merge(with:) with seven publishers returns over Just publishers is equal to
  one made with the initializer from the same publishers in the same order:
  `merge8_equal_from_operator`.

The members of `Publishers.MergeMany`: initializers, properties, `==`, and its own `merge(with:)`
- What a subscriber of a publisher made with Publishers.MergeMany.init(_:) from three publishers
  written out receives, in which order the publishers are subscribed to, and what each is asked for
  and handed back: `MergeMany_init_variadic_values` and a holdout probe.
- What Publishers.MergeMany.init(_:) with a single publisher written out does at the call, and
  whether a subscriber then receives exactly what that publisher sends:
  `MergeMany_init_variadic_boundary`.
- Whether a publisher made with Publishers.MergeMany.init(_:) from two publishers written out
  behaves as the one merge(with:) with a publisher of the same type returns:
  `MergeMany_init_variadic_same_as_operator`.
- Unspecified, whose parameter text allows zero publishers: what a publisher made with
  Publishers.MergeMany.init(_:) with no publisher written out holds; the probe stops after the
  publisher was made: `MergeMany_init_variadic_none_made`.
- What a subscriber of a publisher made with Publishers.MergeMany.init(_:) from an array of three
  publishers receives, in which order the publishers are subscribed to, and what each is asked for
  and handed back: `MergeMany_init_sequence_values` and a holdout probe.
- Unspecified, whose parameter text allows zero publishers: what a publisher made with
  Publishers.MergeMany.init(_:) from an empty array holds; the probe stops after the publisher was
  made: `MergeMany_init_sequence_boundary`.
- Whether a publisher made with Publishers.MergeMany.init(_:) from a sequence that is not an array
  behaves as one made from the same publishers written out:
  `MergeMany_init_sequence_same_as_variadic`.
- Unspecified, whose parameter text allows zero publishers: what a subscriber of a
  Publishers.MergeMany of no publishers receives: a subscription, an end at once, an end at its
  first request, or nothing: `merge_many_no_publishers`.
- What a Publishers.MergeMany of one publisher asks that publisher for when its subscriber requests
  2, and whether the end of that one publisher finishes the subscriber: `merge_many_one_publisher`
  and a holdout probe.
- Beyond the documented statement (that Publishers.MergeMany.publishers is the array of the
  publishers merged): that they stand in the order in which they were given:
  `prop_MergeMany_publishers`.
- Whether the publisher merge(with:) with a publisher of the same type returns is equal to a
  Publishers.MergeMany made of the receiver and the argument in that order, and in which order it
  holds them: `merge_many_equal_from_operator`.
- Unspecified beyond the summary of Publishers.MergeMany.merge(with:): what a subscriber of the
  publisher it returns for a merge of two publishers and one more receives, in which order the three
  are subscribed to, and what each is asked for and handed back: `MergeMany_merge_with_values` and a
  holdout probe.
- What Publishers.MergeMany.merge(with:) returns for a merge of no publishers: how many publishers
  the result holds, and whether anything is subscribed to at the call:
  `MergeMany_merge_with_boundary`.
- Whether Publishers.MergeMany.merge(with:) puts the publisher given after the ones the receiver
  holds: whether the result is equal to a Publishers.MergeMany made of all of them in that order:
  `MergeMany_merge_with_same_as_init`.

## Answers of the oracle run

What the goldens of the public probes show and the implementation follows. The battery of an
operator with three or more publishers shows the same as the one with two wherever both have a
probe of the name; a probe is named when one golden settles the point.

Documented statements the simulator contradicts or narrows (PROMPT.md §3):
- The pages of `combineLatest` say it never finishes when a publisher never publishes; the
  simulator finishes the subscriber once all publishers have finished, whether or not each sent an
  element (`combine_latest_empty`, `combine_latest_last_finishes_without_element`).
- The pages of `zip` say it finishes when one publisher finishes; the simulator waits until the
  elements of that publisher are all used (`zip_finish_with_unpaired`, `zip_one_finishes_first`).
- The pages of `merge(with:)` say it republishes until all publishers have finished; the simulator
  still passes on an element a publisher sends after the end, after a failure, and after
  `cancel()` (`merge_after_completion`, `merge_upstream_failure`, `merge_cancel`).

`combineLatest` (`Publishers.CombineLatest`, `CombineLatest3`, `CombineLatest4`)
- The publishers are subscribed to in their order, each with an object of the operator, and only
  then does the subscriber receive its subscription (`combine_latest_values`,
  `combine_latest_inner_identity`). Nothing is requested before the subscriber requests; each
  request is passed on, unchanged and in the order of the publishers, to every publisher that has
  handed over a subscription by then, and a subscription handed over later is asked for nothing
  (`combine_latest_demand_in_steps`, `combine_latest_late_subscription`,
  `combine_latest_late_subscription_last`).
- Every element replaces the latest element of its publisher, whether or not that publisher has
  handed over a subscription (`combine_latest_value_before_subscription`). A tuple is delivered
  only when every publisher has an element and demand is left; otherwise nothing is delivered,
  and a later request delivers nothing by itself, the next element does
  (`combine_latest_more_than_demand`, `combine_latest_value_without_demand`). The publisher is
  handed back what the subscriber returned for the tuple, which also adds to the demand, and no
  demand for an element that delivered nothing (`combine_latest_returned_demand`).
- An element that reaches `combineLatest` while its subscriber is still receiving a tuple only
  replaces the latest element of its publisher: no tuple is delivered for it, then or later, and
  it uses up no demand. Asked by the fuzzer, not by a probe: the regression case
  `conformance/regressions/Combine/s36743.json` and batches of `fuzz/Combine/Interpreter.swift`
  run through the oracle on 2026-11-29, in which the first publisher is `prepend` of 6, 4, 2 over
  a `PassthroughSubject`, the second a `PassthroughSubject`, and the subscriber
  `flatMap(maxPublishers: .max(1))`, which requests one more element from inside `receive(_:)`
  when the publisher it made of the tuple has finished. That request is passed on at once: it
  takes the next prepended element, which is not delivered, and stays as demand, so each element
  of the second subject is combined with the prepended element after the one of the tuple before
  (10 with 6, then 11 with 4, then 12 with 2), and an element sent to the first subject while
  prepended ones are left reaches nothing. The same request made after `receive(_:)` returned
  (through the subscription of a subscriber that asked for one) does deliver the tuple of the
  element it takes.
- A publisher that finished keeps its latest element (`combine_latest_one_finishes_first`). The
  subscriber is finished when the last publisher finishes, with or without demand
  (`combine_latest_end_without_demand`, `combine_latest_finish_while_holding`). A failure cancels
  the other publishers in their order, not the one that failed, and is then passed on
  (`combine_latest_upstream_failure`, `combine_latest_failure_before_elements`,
  `combine_latest4_failure_before_elements`); later events are ignored and every later element is
  handed back no demand (`combine_latest_second_failure`, `combine_latest_after_completion`).
- An end reached while the publishers are being subscribed to is passed on after the subscriber
  has its subscription, and a subscription handed over after the end is neither used nor
  cancelled (`combine_latest_first_is_fail`, `combine_latest_first_is_empty`,
  `combine_latest_failure_before_subscription`, `combine_latest_completion_before_subscription`).
  A second subscription of one publisher is cancelled (`combine_latest_second_subscription`).
- `cancel()` cancels every publisher in their order once; after it no element and no request is
  passed on, but the ends of the publishers still are: the subscriber is finished when all finish
  and fails when one fails (`combine_latest_cancel`, `combine_latest_cancel_before_elements`,
  `combine_latest_cancel_twice`). Requests after the end pass nothing on
  (`combine_latest_request_after_result`). The subscriber stays referenced after `cancel()` and
  after the end (`combine_latest_releases_on_cancel`, `combine_latest_releases_on_finish`).
- The subscription has the text and playground description `CombineLatest` and a mirror without a
  display style whose children are `downstream`, `upstreamSubscriptions`, `demand`, `buffers`; what
  is subscribed to a publisher has the text `CombineLatest` and no mirror or playground description
  of its own, and is not a subscription (`combine_latest_subscription_mirror`,
  `combine_latest_inner_describable`, `combine_latest_inner_mirror`).

`zip` (`Publishers.Zip`, `Zip3`, `Zip4`)
- The publishers are subscribed to in their order; the subscriber receives its subscription when
  the last of them has handed one over (`zip_values`, `zip_late_subscription`,
  `zip_late_subscription_last`). Requests are passed on as for `combineLatest`
  (`zip_demand_in_steps`).
- Every element is queued for its publisher; as soon as every queue has one, the oldest of each
  are delivered together, whatever the subscriber requested and even before it has a subscription
  (`zip_values`, `zip_more_than_demand`, `zip_value_without_demand`,
  `zip_value_before_subscription`). What the subscriber returns is requested from every other
  publisher in their order and then handed back to the one that sent the element; otherwise the
  element is handed back no demand (`zip_returned_demand`, `zip3_returned_demand`).
- When a publisher has finished and none of its elements is left (at its end, or after the tuple
  that used its last one), the other publishers that have not finished are cancelled in their
  order and the subscriber is finished (`zip_empty`, `zip_finish_with_unpaired`,
  `zip3_one_finishes_first`, `zip4_last_finishes_without_element`). A failure cancels every
  publisher, the failing one included, and is then passed on (`zip_upstream_failure`,
  `zip3_failure_before_elements`). After the end, and after `cancel()`, which cancels every
  publisher once, nothing more is passed on in either direction and every element is handed back
  no demand (`zip_after_completion`, `zip_cancel`, `zip_cancel_before_elements`,
  `zip_cancel_twice`, `zip_request_after_result`).
- A failure before every publisher has handed over a subscription, and an end reached while the
  publishers are being subscribed to, wait for the last subscription: the subscriber receives its
  subscription, that last subscription is cancelled, then every subscription the end cancels, and
  the end is passed on; the subscriber's request in between passes nothing on
  (`zip_failure_before_subscription`, `zip_first_is_fail`, `zip_first_is_empty`). An end of a
  publisher that never handed over a subscription, reached after the publishers were subscribed
  to, is passed on at once without the subscriber ever receiving a subscription, and a
  subscription handed over after it is ignored (`zip_completion_before_subscription`). A second
  subscription of one publisher is cancelled (`zip_second_subscription`).
- The subscriber stays referenced after `cancel()` and after the end (`zip_releases_on_cancel`,
  `zip_releases_on_finish`). The subscription and what is subscribed to a publisher have the text
  and playground description `Zip`; the mirror of the subscription has no children, that of what is
  subscribed has the one child `parentSubscription`, neither has a display style, and what is
  subscribed is not a subscription (`zip_subscription_mirror`, `zip_inner_mirror`,
  `zip_inner_describable`).

`merge(with:)` (`Publishers.Merge`, `Merge3` to `Merge8`, `MergeMany`)
- The subscriber receives its subscription first; then the publishers are subscribed to in their
  order (`merge_values`, `Merge_merge_with_1_values`, `MergeMany_merge_with_values`). Each
  subscription handed over, also one handed over late or after its publisher finished, is asked
  at once for an unlimited number when the subscriber's demand is unlimited and for one element
  otherwise, even when the subscriber has requested nothing (`merge_demand_in_steps`,
  `merge_late_subscription`, `merge_completion_before_subscription`). A request is passed on only
  when it makes the demand unlimited, as an unlimited request to every publisher in their order
  (`merge3_demand_in_steps`).
- Under unlimited demand an element is passed on and handed back no demand. Otherwise an element
  that finds demand left is passed on, what the subscriber returns adds to the demand, and the
  publisher is handed back one; an element that finds none replaces the one kept for its
  publisher and is handed back no demand (`merge_returned_demand`, `merge_more_than_demand`,
  `merge_value_without_demand`, `merge_many_one_publisher`). A request passes the kept elements
  on in the order of the publishers while demand lasts, then asks each publisher whose element it
  passed on for one more, or, when the demand became unlimited, every publisher for an unlimited
  number (`merge_more_than_demand`, `merge3_more_than_demand`, `merge_sequence_demand`). A
  demand of one that the subscriber returns for the kept element a request of one passes on does
  not let that request pass on a further kept element. Asked by the fuzzer, not by a probe: the
  regression case `conformance/regressions/Combine/s50319.json`, a subscriber that requests
  nothing and returns one for each element, the second publisher sending 14 and then the first 6,
  and a request of one, after which only 6 is delivered; a next element of the first publisher,
  -2, is then delivered and 14 is not, so the demand returned for 6 is kept and an arriving
  element goes out past an element still kept. Other returned demands (larger than one,
  `.unlimited`) and other requests are not observed; see "Not probed".
- The subscriber is finished once every publisher has finished and no element is kept, at the last
  end or at the request that passes the last kept element on; a subscription still held then is
  cancelled first (`merge_values`, `merge_finish_while_holding`, `merge_request_after_result`,
  `merge_completion_before_subscription`). A `MergeMany` of no publishers finishes its subscriber
  at its first request (`merge_many_no_publishers`). The first failure cancels every publisher, the
  failing one included, in their order, and is then passed on; a later failure is ignored
  (`merge_upstream_failure`, `merge3_upstream_failure`, `merge_second_failure`).
- `cancel()` cancels every publisher once; after it a failure is no longer passed on, but elements
  and the finish of all publishers still are (`merge_cancel`, `merge_cancel_before_elements`,
  `merge_cancel_twice`). A subscription handed over after a failure, and a second subscription
  of one publisher, are cancelled (`merge_first_is_fail`,
  `merge_failure_before_subscription`, `merge_second_subscription`).
- The subscriber stays referenced after `cancel()` and after the end (`merge_releases_on_cancel`,
  `merge_releases_on_finish`). The subscription and what is subscribed to a publisher have the text
  and playground description `Merge`; the mirror of the subscription has no children, that of what
  is subscribed has the one child `parentSubscription`, neither has a display style, and what is
  subscribed is not a subscription (`merge_subscription_mirror`, `merge_inner_mirror`,
  `merge_inner_describable`). `MergeMany` behaves as `Merge` in every probe the two share.
- `merge(with:)` of a merge publisher returns the merge type with the publishers of the receiver
  followed by the ones given, and that of `MergeMany` appends the one given
  (`Merge_merge_with_1_same_as_init`, `MergeMany_merge_with_same_as_init`,
  `merge_many_equal_from_operator`).

Initializers, properties, and `==`
- The initializers and the operators only store the publishers, in the order given, and run
  nothing until a subscriber arrives (`CombineLatest_init_boundary`, `merge_stored`,
  `prop_MergeMany_publishers`). The forms with a closure return `Publishers.Map` over the publisher
  of the form without one, whose closure applies the given one to the tuple
  (`combine_latest_transform_map_upstream`, `zip_transform_map_upstream`). Two publishers of one
  type are equal when the publishers in each place are, `MergeMany` when its arrays are
  (`merge_equal_same`, `combine_latest3_equal_different_last`, `merge_many_equal_different_order`).

## Compile probes

One per entry of `api-docs`, named there under `compileProbe`; the conformances, the aliases, and
`receive(subscriber:)` of a type share `compile_conformances_<Type>`. Each refers to the symbol with
the documented types and records one value, so that a build on the Mac confirms the signature and a
build on Linux confirms the declaration:
`compile_Publisher_combine_latest`, `compile_Publisher_combine_latest_transform`,
  `compile_Publisher_combine_latest3`, `compile_Publisher_combine_latest3_transform`,
  `compile_Publisher_combine_latest4`, `compile_Publisher_combine_latest4_transform`,
  `compile_Publisher_zip`, `compile_Publisher_zip_transform`, `compile_Publisher_zip3`,
  `compile_Publisher_zip3_transform`, `compile_Publisher_zip4`, `compile_Publisher_zip4_transform`,
  `compile_Publisher_merge`, `compile_Publisher_merge3`, `compile_Publisher_merge4`,
  `compile_Publisher_merge5`, `compile_Publisher_merge6`, `compile_Publisher_merge7`,
  `compile_Publisher_merge8`, `compile_Publisher_merge_same_type`, `compile_type_CombineLatest`,
  `compile_conformances_CombineLatest`, `compile_CombineLatest_init`, `compile_CombineLatest_a`,
  `compile_CombineLatest_b`, `compile_CombineLatest_equal`, `compile_type_CombineLatest3`,
  `compile_conformances_CombineLatest3`, `compile_CombineLatest3_init`, `compile_CombineLatest3_a`,
  `compile_CombineLatest3_b`, `compile_CombineLatest3_c`, `compile_CombineLatest3_equal`,
  `compile_type_CombineLatest4`, `compile_conformances_CombineLatest4`,
  `compile_CombineLatest4_init`, `compile_CombineLatest4_a`, `compile_CombineLatest4_b`,
  `compile_CombineLatest4_c`, `compile_CombineLatest4_d`, `compile_CombineLatest4_equal`,
  `compile_type_Zip`, `compile_conformances_Zip`, `compile_Zip_init`, `compile_Zip_a`,
  `compile_Zip_b`, `compile_Zip_equal`, `compile_type_Zip3`, `compile_conformances_Zip3`,
  `compile_Zip3_init`, `compile_Zip3_a`, `compile_Zip3_b`, `compile_Zip3_c`, `compile_Zip3_equal`,
  `compile_type_Zip4`, `compile_conformances_Zip4`, `compile_Zip4_init`, `compile_Zip4_a`,
  `compile_Zip4_b`, `compile_Zip4_c`, `compile_Zip4_d`, `compile_Zip4_equal`, `compile_type_Merge`,
  `compile_conformances_Merge`, `compile_Merge_init`, `compile_Merge_a`, `compile_Merge_b`,
  `compile_Merge_equal`, `compile_type_Merge3`, `compile_conformances_Merge3`,
  `compile_Merge3_init`, `compile_Merge3_a`, `compile_Merge3_b`, `compile_Merge3_c`,
  `compile_Merge3_equal`, `compile_type_Merge4`, `compile_conformances_Merge4`,
  `compile_Merge4_init`, `compile_Merge4_a`, `compile_Merge4_b`, `compile_Merge4_c`,
  `compile_Merge4_d`, `compile_Merge4_equal`, `compile_type_Merge5`, `compile_conformances_Merge5`,
  `compile_Merge5_init`, `compile_Merge5_a`, `compile_Merge5_b`, `compile_Merge5_c`,
  `compile_Merge5_d`, `compile_Merge5_e`, `compile_Merge5_equal`, `compile_type_Merge6`,
  `compile_conformances_Merge6`, `compile_Merge6_init`, `compile_Merge6_a`, `compile_Merge6_b`,
  `compile_Merge6_c`, `compile_Merge6_d`, `compile_Merge6_e`, `compile_Merge6_f`,
  `compile_Merge6_equal`, `compile_type_Merge7`, `compile_conformances_Merge7`,
  `compile_Merge7_init`, `compile_Merge7_a`, `compile_Merge7_b`, `compile_Merge7_c`,
  `compile_Merge7_d`, `compile_Merge7_e`, `compile_Merge7_f`, `compile_Merge7_g`,
  `compile_Merge7_equal`, `compile_type_Merge8`, `compile_conformances_Merge8`,
  `compile_Merge8_init`, `compile_Merge8_a`, `compile_Merge8_b`, `compile_Merge8_c`,
  `compile_Merge8_d`, `compile_Merge8_e`, `compile_Merge8_f`, `compile_Merge8_g`,
  `compile_Merge8_h`, `compile_Merge8_equal`, `compile_type_MergeMany`,
  `compile_conformances_MergeMany`, `compile_MergeMany_init_variadic`,
  `compile_MergeMany_init_sequence`, `compile_MergeMany_publishers`, `compile_MergeMany_equal`,
  `compile_MergeMany_merge_with`, `compile_Merge_merge_with_1`, `compile_Merge_merge_with_2`,
  `compile_Merge_merge_with_3`, `compile_Merge_merge_with_4`, `compile_Merge_merge_with_5`,
  `compile_Merge_merge_with_6`, `compile_Merge3_merge_with_1`, `compile_Merge3_merge_with_2`,
  `compile_Merge3_merge_with_3`, `compile_Merge3_merge_with_4`, `compile_Merge3_merge_with_5`,
  `compile_Merge4_merge_with_1`, `compile_Merge4_merge_with_2`, `compile_Merge4_merge_with_3`,
  `compile_Merge4_merge_with_4`, `compile_Merge5_merge_with_1`, `compile_Merge5_merge_with_2`,
  `compile_Merge5_merge_with_3`, `compile_Merge6_merge_with_1`, `compile_Merge6_merge_with_2`,
  `compile_Merge7_merge_with_1`.

## Probes and holdout

844 public probes, 153 of them compile probes, and 211 holdout probes (20.0% of the
1055). The section above has 497 Unspecified items, each with its public probe; 194 further
public probes record documented statements only. Every operator has a plain case (`_values`), the
boundaries of demand, completion, and cancellation, and uses with other APIs
(`Publishers.Sequence`, `Just`, `PassthroughSubject`, `CurrentValueSubject`, `Fail`, `Empty`,
`sink`, and for the forms with a closure `Publishers.Map`); every initializer has a plain case, a
boundary, and a comparison with its operator or with the other initializer (`<Type>_init_values`,
`_init_boundary`, `_init_same_as_operator`); every property has a plain case, a boundary, and a
use with another API (`prop_<Type>_<property>`, `_boundary`, `_subscribed_directly`); every `==`
has a case of equal publishers, two of unequal ones, and one against a publisher an operator
returned; every `merge(with:)` of a merge publisher has a plain case, a boundary, and a comparison
with the initializer of the type it returns (`<Type>_merge_with_<count>_values`, `_empty`,
`_same_as_init`).

Every holdout probe is the sibling of one public probe: the same calls in the same order with
other elements (101 onwards and other letters), the other error, and, where the probe requests in
steps, other demands (3 and 2 for 2 and 1), and its header names that public probe. The 211
public probes that have a sibling are the 200 marked "and a holdout probe" above, together
with these 11 that record documented statements only:
`combine_latest_equal_same`, `zip_equal_same`, `zip3_equal_same`, `zip4_equal_same`,
  `merge3_equal_same`, `merge4_equal_same`, `merge5_equal_same`, `merge6_equal_same`,
  `merge7_equal_same`, `merge8_equal_same`, `merge_many_equal_same`.
No behavior is observed by the holdout alone.

## Ended the process

Nothing is recorded: every public probe listed for R64 of `.claude/agents/nashi-probe-author.md`
under "Unspecified" ran to its end and has a golden (`merge_many_no_publishers` included);
`combine_latest_same_subject` did not end the process and is quarantined only because its three runs
disagreed.

## Not probed

What no probe of the area observes, with the inputs that would settle each (R62 of
`.claude/agents/nashi-implementer.md`):

- A request of `.none` through the subscription a subscriber receives. The pages state no
  precondition and none of the probes makes that call. Inputs: any `<operator>_demand_in_steps`
  with `request(.none)` as the first request.
- A call back into the operator from inside the subscriber: a `receive(_:)` that makes one of the
  publishers send a further element, or that requests or cancels, before it returns. Inputs:
  `<operator>_values` with a subscriber whose `receive(_:)` calls `a.send` once. Of this only a
  request from inside `receive(_:)` of `combineLatest` with one publisher was observed, by the
  fuzzer ("Answers of the oracle run"); the implementation treats every element that arrives
  during the delivery of a tuple alike, whatever made the publisher send it, and whichever
  thread it arrives on. Unobserved, and so only assumed to follow that one observation:
  - the same request with `combineLatest` of two and of three publishers, which share the
    subscription of the form observed. Inputs: `prepend(6, 4, 2)` over a subject, combined with
    two (three) further subjects, into `flatMap(maxPublishers: .max(1))`; send once to each
    further subject and record the values;
  - an element the subscriber itself sends from inside `receive(_:)` while demand is left.
    Inputs: two subjects, `b.send(10)`, then `a.send(1)`, with a sink that calls `a.send(2)` when
    it receives the tuple of 1; record whether the tuple of 2 and 10 arrives;
  - an element that arrives from another thread during the delivery. Inputs: two subjects that
    both sent once, a sink that waits inside `receive(_:)` for a second thread to have called
    `b.send(2)` after the first called `a.send(1)`; record whether the tuple of 1 and 2 arrives.
- Elements, ends, and requests from more than one thread at a time. Every probe runs on one
  thread.
- What is subscribed to the publishers between the first and the last (the second of three, the
  second and third of four, and so on): its text and its mirror. `_inner_identity` and
  `_inner_mirror` look at the first publisher, `_inner_last_identity` and `_inner_last_mirror`,
  which only the forms with two publishers have, at the last. Inputs: the same probes reading
  `b.inspected` for `combine_latest3`, `zip3`, and `merge3`.
- For the forms with three and four publishers of `combineLatest` and `zip`: a second failure,
  events after all publishers completed, a second cancel, a cancel before any element, requests
  after the end, a failure without demand, a publisher that hands over its subscription late or
  twice or sends before it, two sinks, subjects with a current value, one subject in every place,
  `Fail` and `Empty` in the first place, the text and playground description of what is subscribed
  and of the subscription, and the release of the subscriber. Inputs: the probes of those names of
  `combine_latest` and `zip` with one or two publishers more.
- For `merge3` to `merge8`, besides the above: an order of ends other than first to last, the last
  publisher finishing or failing first, the demand a subscriber returns from `receive(_:)`,
  elements without any demand, ends without demand, what the stored publisher holds
  (`prop_Merge3_a` and its siblings record the properties of a publisher made with the
  initializer), a sink over sequence publishers and over `Just`, and the mirrors. Inputs: the
  probes of those names of `merge` with more publishers.
- For the forms with a closure: everything but the six probes each has; they return
  `Publishers.Map` over the publisher of the form without a closure
  (`<operator>_transform_map_upstream` records that it is equal to that publisher), and nothing
  else is observed of them. Inputs: the battery of the form without a closure with the closure of
  `<operator>_transform_values`. A closure that makes a publisher send, request, or cancel while it
  runs is not probed either.
- A `MergeMany` of more than three publishers, and one that holds the same publisher object in two
  places other than through `merge_many_same_subject`. Inputs: `MergeMany_init_sequence_values`
  with an array of nine publishers, more than any `Merge` type holds.
- A publisher other than the first that completes while it is being subscribed to
  (`_first_is_fail` and `_first_is_empty` put it first). Inputs: the same probes with `Fail` or
  `Empty` in the last place.
- A second subscription handed over by a publisher other than the first, and a late subscription
  of a publisher that is neither the first nor the last.
- Demands near `Int.max` and their sums. Inputs: `<operator>_demand_in_steps` with
  `.max(Int.max - 1)` twice.
- `!=`, beyond the value `unequal` that the `_equal_same` and `_equal_different_*` probes record.
- The values of `description`, the mirror, and the playground description of the fourteen
  structures themselves; no page lists such a conformance for them.
- Choices the implementation makes where no golden decides (R62 of
  `.claude/agents/nashi-implementer.md`), each the reading that assumes the least:
  - All three operators cancel a subscription a publisher hands over after the subscriber called
    `cancel()`. Inputs that would settle it: `cancel()` and then `a.subscription?(a.link)` over
    `handsOver: false`, for each operator.
  - `combineLatest` cancels the other publishers at a failure reached while the publishers are
    still being subscribed to, before the subscriber has its subscription, and passes the failure
    on after it. Inputs that would settle it: `a.combineLatest(Fail(error: .boom))`.
  - `zip` passes on an end it held while the publishers were being subscribed to as soon as the
    last publisher was subscribed to, when that publisher has not handed over a subscription by
    then. Inputs that would settle it: `Empty().zip(b)` with `b` of `handsOver: false`.
  - `merge(with:)` ignores requests after `cancel()` and after a failure, so an element kept then
    is never passed on. Inputs that would settle it: `initial: nil`, `a.send(1)`, `cancel()`,
    `request(.max(1))`.
  - `merge(with:)` adds what the subscriber returns for the kept elements a request passes on to
    the demand once that request has passed them on, as it adds what is returned for any other
    element. The regression case s50319 shows the next element then going out against that
    demand while the element still kept stays kept, which does not tell keeping it from dropping
    it. Keeping it is taken, because no documented statement lets an element be lost; it goes out
    at the next request, and the publishers whose kept elements go out are asked for one more.
    No golden shows either. Inputs that would settle it: `initial: nil`, `returned: .max(1)`,
    `b.send(14)`, `a.send(6)`, `request(.max(1))`, `a.send(7)`, `request(.max(1))`, then `a`
    and `b` finish, with the demand each `Source` receives logged (taken here: 6, 7, 14,
    finished).
  - `merge(with:)`, when every publisher finishes while an element is kept and demand is left,
    neither passes the kept element on nor finishes the subscriber until a later request: an end
    is not taken as a reason to deliver, since no source says it is one. Inputs that would settle
    it: `initial: nil`, `returned: .max(1)`, `b.send(14)`, `a.send(6)`, `request(.max(1))`,
    `a.send(-2)`, then `a` and `b` finish, and no further request (taken here: 6, -2, and
    nothing more).
  - `merge(with:)` passes an element that a publisher sends beyond what it was asked for, while an
    earlier element of the same publisher is still kept and demand is left, on ahead of that kept
    element, as for an element of any other publisher. Inputs that would settle it: a `Source`
    that ignores demand, `initial: nil`, `returned: .max(1)`, `b.send(14)`, `a.send(6)`,
    `request(.max(1))`, `b.send(15)`, `request(.max(1))` (taken here: 6, 15, 14).
  - `merge(with:)` passes every element still kept on at once when what the subscriber returns
    for an arriving element makes the demand unlimited, and then asks the other publishers for
    `.unlimited`. Inputs that would settle it: `initial: nil`, a subscriber that returns
    `.max(1)` for its first element and `.unlimited` for its second, `b.send(14)`, `a.send(6)`,
    `request(.max(1))`, `a.send(7)`, then `a` and `b` finish (taken here: 6, 7, 14, finished).
  - `merge(with:)` passes every element still kept on, within the same request, when what the
    subscriber returns for a kept element that request passes on makes the demand unlimited, and
    then asks every publisher for `.unlimited`, as a request that makes the demand unlimited does.
    Inputs that would settle it: `initial: nil`, `returned: .unlimited`, `b.send(14)`, `a.send(6)`,
    `request(.max(1))`, `a.send(7)`, then `a` and `b` finish (taken here: 6, 14, 7, finished).
  - `merge(with:)` adds a request the subscriber makes from inside `receive(_:)` while a request
    passes kept elements on to the demand at once, so the outer request goes on passing kept
    elements on against it, unlike a demand returned from `receive(_:)`. Inputs that would settle
    it: `initial: nil`, a subscriber whose `receive(_:)` calls `request(.max(1))` and returns
    `.none`, `b.send(14)`, `a.send(6)`, `request(.max(1))` (taken here: 6 and 14 delivered).
  - `merge(with:)` treats a demand that becomes unlimited through what `receive(_:)` returns as
    it treats one that becomes unlimited through a request: the publisher that sent the element
    is handed back `.unlimited` and every other publisher is asked for `.unlimited`, so no later
    element is lost. Inputs that would settle it: a subscriber that requests `.max(1)` and returns
    `.unlimited` from `receive(_:)`, then `a.send(1)`, `a.send(2)`, `a.send(3)`, `b.send(11)`,
    `b.send(12)`, with the demand each `Source` receives logged.
