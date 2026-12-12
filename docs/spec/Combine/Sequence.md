<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Sequence

Spec memo for the namespace `Publishers`, the publisher `Publishers.Sequence` with the property
`publisher` of every sequence, `Optional.Publisher` and `Result.Publisher` with the property
`publisher` of optionals and results, the publisher `Record` with `Record.Recording`, and the
operator overloads the first three declare for themselves (PROMPT.md §7.6 step 2). Every
statement is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks what
the pages do not say; each such item names the public probe that asks the oracle. Probe names
are relative to `conformance/probes/Combine/Sequence/`; holdout probes are counted but never
named here (PROMPT.md §7.4).

The oracle has run every public probe; each Unspecified item below is settled by the golden of
the public probe it names, and "Answers of the oracle run" states what those goldens show and
the implementation uses. Every body of this area under `Sources/Combine/` is implemented.

The regeneration of cycle 41 (R64 of `.claude/agents/nashi-probe-author.md`) asked the oracle, with
the items B1 to B12 at the end of "Unspecified", for the cases around the probe that ended the
oracle host's process. The oracle has run them: the probes of B9 and B10 have goldens, and those of
the other items ended the process too and were discarded. "Ended the process" records every such
case and the one precondition they all meet, which the implementation traps on.

## Sources

Fetched 2026-11-26, one page at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The page of `output(in:)` under [Opt]
and https://developer.apple.com/documentation/combine/publisher/output(in:) were read again on
2026-11-29 for "Ended the process"; neither states a precondition on the range. The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Pubs] | https://developer.apple.com/documentation/combine/publishers |
| [Seq] | https://developer.apple.com/documentation/combine/publishers/sequence and its member pages `init(sequence:)`, `sequence`, `==(_:_:)`, `equatable-implementations` |
| [SeqOps] | https://developer.apple.com/documentation/combine/publishers-sequence-publisher-operators and the 41 member pages it lists under `combine/publishers/sequence/` |
| [SeqP] | https://developer.apple.com/documentation/swift/sequence/publisher |
| [Opt] | https://developer.apple.com/documentation/swift/optional/publisher-swift.struct and the 35 member pages it lists (`output-swift.typealias`, `failure`, `init(_:)`, `output-swift.property`, `receive(subscriber:)`, and 30 operators) |
| [OptP] | https://developer.apple.com/documentation/swift/optional/publisher-swift.property |
| [Res] | https://developer.apple.com/documentation/swift/result/publisher-swift.struct and the 34 member pages it lists (three `init(_:)`, `result`, and 30 operators) |
| [ResP] | https://developer.apple.com/documentation/swift/result/publisher-swift.property |
| [Rec] | https://developer.apple.com/documentation/combine/record and its member pages `init(output:completion:)`, `init(record:)`, `init(recording:)`, `recording-swift.property` |
| [Recg] | https://developer.apple.com/documentation/combine/record/recording-swift.struct and its member pages `init()`, `init(output:completion:)`, `receive(_:)`, `receive(completion:)`, `encode(into:)`, `output`, `completion`, `input` |

Pages that do not exist (HTTP 404 on 2026-11-26): `output`, `failure`, and
`receive(subscriber:)` under `combine/publishers/sequence/` and under `combine/record/`;
`output`, `failure`, `receive(subscriber:)`, `==(_:_:)`, and `equatable-implementations` under
`swift/result/publisher-swift.struct/`; `==(_:_:)` and `equatable-implementations` under
`swift/optional/publisher-swift.struct/`; `init(from:)`, `encode(to:)`,
`encodable-implementations`, and `decodable-implementations` under `combine/record/` and under
`combine/record/recording-swift.struct/`; `combine/publishers/sequence/!=(_:_:)`. Statements
about `Publisher`, `Subscriber`, `Subscription`, and demand rest on
`docs/spec/Combine/Protocols.md`; about `sink`, `assign(to:on:)`, `Just`, `Empty`, and
`Subscriptions.empty` on `docs/spec/Combine/Sink.md`; about the subjects and `AnyPublisher` on
`docs/spec/Combine/Subjects.md`.

## Scope

- In: the 156 entries `api-docs/Combine.json` lists under the area `Combine/Sequence`:
  134 symbols with a page of their own, 11 conformances, and
  11 members those conformances require that have no page under the type
  (recorded with `requirementOf` and the protocol's page). 101 of the symbols with a
  page are operator overloads: 41 of `Publishers.Sequence`, 30 of `Optional.Publisher`, 30 of
  `Result.Publisher`.
- `Optional.publisher` is available from iOS 14; everything else from iOS 13. Nothing is
  deprecated.
- Overloads share a `name` (`Publishers.Sequence.count()` three times, `append(_:)` and
  `prepend(_:)` three times each, `output(at:)` and `output(in:)` twice each,
  `Result.Publisher.init(_:)` three times); an entry is identified by its name, kind,
  declaration, and `where` clause.
- Out: the other types [Pubs] lists in the namespace `Publishers`, which arrive with their
  operator areas, `Publishers.Output` among them, which [Seq] lists under its supporting types
  although no member of this area uses it. Out as well: the operators of `Publisher` with the
  names of the overloads here (`Combine/SequenceOperators` and the other operator areas), and
  the operator overloads of `Just`.
- Out, left to M4: Foundation schedulers. The only probes that import Foundation are the ones
  that encode to JSON.
- Not in `api-docs`: `Sendable`, `Copyable`, `Escapable`, which [Rec] and [Recg] list under
  "Conforms To" and [Opt] and [Res] name as conditions; `!=`, which `Equatable` supplies.

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- The conditions of the coding conformances. [Rec] and [Recg] list `Encodable` and `Decodable`
  without a condition, which cannot hold for an output that cannot be coded. The page of
  `encode(into:)` states its conditions: output and failure are each `Decodable` and
  `Encodable`. Both conformances of both types are declared under exactly those conditions,
  with the `init(from:)` and `encode(to:)` the protocols require. `compile_conformances_Record`
  and `compile_conformances_Recording` show on the Mac that the conformances hold under these
  conditions; that they do not hold under weaker ones cannot be shown by a probe, since a probe
  must build.
- The constraints of each operator overload are those its page states, also where a narrower
  one would be the only useful one: [SeqOps] gives `setFailureType(to:)` of
  `Publishers.Sequence` for every failure type. The compile probe uses it from `Never`.
- `Result.Publisher` gets no entry `Failure`: its failure type is the parameter of `Result`,
  and no page lists an alias. `compile_conformances_ResultPublisher` shows that
  `Result<S, F>.Publisher.Failure` is `F`.
- The overloads that differ only in the constraint on the sequence (`count()`, `output(at:)`,
  `output(in:)`) are declared once per page, each in an extension with the constraint of its
  page, so that the compiler picks among them as it does among Apple's.

## Documented behavior

`Publishers` [Pubs]
- An enumeration used as a namespace for the types that are publishers; the operators of
  `Publisher` are implemented by types declared in it.

`Publishers.Sequence` [Seq]
- A structure generic over `Elements`, a `Sequence`, and `Failure`, an `Error`. It publishes
  the elements of the sequence it was given.
- Once the elements are used up, the next request makes the publisher finish.
- `init(sequence:)` takes the sequence to publish, and the property `sequence` holds it.
- It is a `Publisher`, and `Equatable` where the sequence is: `==` is true exactly when the two
  `sequence` properties are equal.

`publisher` of `Sequence` [SeqP]
- A read-only property of every `Sequence`, of type `Publishers.Sequence<Self, Never>`. The
  page has no text.

The operator overloads of `Publishers.Sequence` [SeqOps]
- 41 methods, grouped as the operators of `Publisher` are. Each page gives the signature, the
  result type, and the constraints, and no text. What the result types say: `map`, `scan`,
  `filter`, `compactMap`, `removeDuplicates`, `replaceNil`, `prefix(while:)`, and `output(in:)`
  return a sequence publisher of an array; `dropFirst`, `drop(while:)`, and `prefix(_:)` one of
  the standard library's `DropFirstSequence`, `DropWhileSequence`, and `PrefixSequence`;
  `append` and `prepend` one of the same sequence type, which must be a
  `RangeReplaceableCollection`; `setFailureType(to:)` one with the new failure type; `collect`,
  `reduce`, `contains`, `allSatisfy`, and two of the three `count()` return a
  `Result.Publisher`, the `try` forms one whose failure is `any Error`; `count()` of a
  `RandomAccessCollection` that cannot fail returns `Just<Int>`; `first`, `last`, `min`, `max`,
  and `output(at:)`, which exist only where the publisher cannot fail, return an
  `Optional.Publisher`; `ignoreOutput()` returns `Empty`.

`Optional.Publisher` [Opt]
- A structure nested in `Optional`. It publishes the value of an optional to each subscriber
  exactly once, if there is one; unlike `Just` it may send no value and finish normally, which
  is what it does for `nil`.
- `Output` is the wrapped type and `Failure` is `Never`: it produces no error.
- `init(_:)` takes an optional of the output; the publisher emits its value, or finishes at
  once when it has none. The property `output` is what each subscriber is given.
- `receive(subscriber:)` accepts the subscriber and publishes the value at once if there is
  one, or finishes normally if not.
- It is a `Publisher`, and `Equatable` where the wrapped type is.
- 30 operator overloads with signatures and no text. All return an `Optional.Publisher`,
  except `replaceEmpty(with:)`, which returns `Just`, and `ignoreOutput()`, which returns
  `Empty`.

`publisher` of `Optional` [OptP]
- A read-only property of type `Optional<Wrapped>.Publisher`, from iOS 14. In the page's
  examples a sink on the publisher of an `Int?` holding 1 receives 1 and then the completion,
  and a sink on the publisher of a `nil` receives the completion at once and no value.

`Result.Publisher` [Res]
- A structure nested in `Result`. It publishes the result to each subscriber exactly once: for
  a success it waits until at least one value has been requested, sends the value, and finishes
  normally; for a failure it sends the failure immediately on subscription. The page contrasts
  this with `Just`, which always publishes one value.
- `init(_:)` exists three times: with a result, with an output (the publisher of a success),
  and with a failure (a publisher that fails on subscription). The property `result` is what
  each subscriber is given.
- It is a `Publisher`, and `Equatable` where success and failure types are.
- 30 operator overloads with signatures and no text. All return a `Result.Publisher`, the `try`
  forms with the failure `any Error`, `replaceError(with:)` with `Never`, `mapError` and
  `setFailureType(to:)` with the new failure type; `ignoreOutput()` returns `Empty`.
  `setFailureType(to:)` exists only where the failure type is `Never`.

`publisher` of `Result` [ResP]
- A read-only property of type `Result<Success, Failure>.Publisher`. In the page's examples a
  sink on the publisher of a success holding 1 receives 1 and then `finished`, and a sink on
  the publisher of a failure receives that failure at once.

`Record` [Rec]
- A structure generic over `Output` and `Failure`. It lets a series of inputs and a completion
  be recorded and plays them back to each subscriber later.
- `init(output:completion:)` takes the elements and the completion to publish after them;
  `init(recording:)` takes an existing recording; `init(record:)` takes a closure that is
  handed a recording `inout` to record into. The property `recording` is the recorded output
  and completion.
- It is a `Publisher`; the page also lists `Encodable` and `Decodable`.

`Record.Recording` [Recg]
- A structure nested in `Record`: a recorded series of outputs followed by a completion.
  `Input` is another name of the output type.
- `init()` makes a recording ready to receive output; `init(output:completion:)` a complete
  one, whose completion is `finished` when it is left out.
- `receive(_:)` adds an output and is `mutating`; adding an output after a completion was
  added stops the program with a fatal error. `receive(completion:)` adds a completion and is
  `mutating`; adding more than one stops the program with a fatal error.
- `output` and `completion` are read-only: what will be sent to a subscriber.
- `encode(into:)` takes an encoder and can throw; it exists where output and failure are
  `Encodable` and `Decodable`. The page has no text.

## Unspecified: confirm with a probe

Each probe attaches a subscriber that logs every call and requests what the probe says, or
records what the publisher an operator returned holds. Each item names the public probe whose
golden will settle it; "and a holdout probe" marks the items whose probe has a sibling in the
holdout.

The pages give `Publishers.Sequence` one sentence about demand, and `Optional.Publisher` and
`Result.Publisher` one each about when the value is sent; `Record` has none. Everything else
about demand, cancellation, the subscriptions, and what keeps a subscriber alive is open, and
so is the whole behavior of the operator overloads, whose pages have no text.

`Publishers.Sequence`
- Whether the publisher of an empty sequence finishes a subscriber that has asked for nothing,
  and what a later request does: `sequence_empty_without_demand` and a holdout probe.
- What a subscriber of a sequence publisher that asks for nothing receives:
  `sequence_no_demand_no_value`.
- What each of three requests delivers, and with which of them the completion comes, when the
  last request asks for more than is left: `sequence_demand_in_steps` and a holdout probe.
- Whether the completion comes with the last element or only with the next request, when the
  first request asks for exactly as many elements as there are: `sequence_demand_equals_count`
  and a holdout probe.
- Whether the completion comes with the last element when two requests together ask for exactly
  as many elements as there are: `sequence_demand_reaches_end_in_two_requests`.
- Whether the demand a subscriber returns from receive(_:) is added to what it requested:
  `sequence_returned_demand_adds` and a holdout probe.
- What a returned demand does when the subscriber already asked for an unlimited number:
  `sequence_returned_demand_with_unlimited`.
- Whether a subscriber that cancels while it receives an element receives anything more:
  `sequence_cancel_in_value` and a holdout probe.
- Whether a subscriber that cancels while it receives the last element still receives the
  completion: `sequence_cancel_at_last_value`.
- What a subscriber receives that cancels in receive(subscription:) and then requests:
  `sequence_cancel_in_subscription`.
- What a request after cancel() delivers when nothing was requested before:
  `sequence_cancel_before_request`.
- What a request delivers after one element was received and the subscription cancelled:
  `sequence_request_after_cancel`.
- What a request and a cancel() do after the completion: `sequence_request_after_finish`.
- What an unlimited request delivers after a request for one element:
  `sequence_request_unlimited_after_partial` and a holdout probe.
- In which order elements arrive when the subscriber requests the next one through its
  subscription while it receives one: `sequence_request_inside_receive`.
- The text of the subscription a sequence publisher hands over:
  `sequence_subscription_description` and a holdout probe.
- Whether the subscription a sequence publisher hands over has a text, a mirror, and a
  playground description of its own: `sequence_subscription_is_describable`.
- The labels of the children and the display style of the mirror of the subscription a sequence
  publisher hands over: `sequence_subscription_mirror`.
- The playground description of the subscription a sequence publisher hands over:
  `sequence_subscription_playground_description`.
- Whether a sequence publisher gives each subscriber a subscription of its own, different from
  Subscriptions.empty: `sequence_subscription_identifiers_distinct`.
- The text of the subscription of a sequence publisher after the completion:
  `sequence_subscription_description_after_finish`.
- What one subscriber object receives that is attached to a sequence publisher twice:
  `sequence_same_subscriber_twice`.
- When a sequence publisher makes the iterator of its sequence and when it asks it for elements,
  relative to the requests of the subscriber: `sequence_iterator_calls_with_demand` and a
  holdout probe.
- Whether each subscriber of a sequence publisher gets an iterator of its own:
  `sequence_iterator_per_subscriber`.
- Whether the publisher of a sequence without an end delivers exactly what was requested and
  returns: `sequence_infinite_sequence_demand` and a holdout probe.
- Whether the subscription of a sequence publisher lets go of the subscriber once it has
  finished: `sequence_releases_subscriber_on_finish`.
- What keeps a subscriber of a sequence publisher alive while elements are left: the
  subscription, and whether anything else: `sequence_keeps_subscriber_with_pending_demand`.
- Whether cancel() lets go of the subscriber of a sequence publisher while the subscription is
  still referred to: `sequence_releases_subscriber_on_cancel`.
- What output(at:) of a sequence publisher gives for an index past the end of an array (if this
  ends the process on the Mac, the probe is discarded and the case moves to Not probed):
  `sequence_output_at_random_access_past_end`.

The operator overloads of `Publishers.Sequence`. Probe names start with `sequence_op_`; the
inputs are chosen so that the open answers differ (an order of arguments shows in a
subtraction or a concatenation, the choice among equal elements in a tie, an index against an
offset in a slice, a closure that runs early in a log of its arguments read before anyone
subscribes).
- `map(_:)`: what a subscriber receives, `sequence_op_map_values` and a holdout probe; for an
  empty sequence, `sequence_op_map_boundary`; when and with what the closure runs, and what the
  publisher returned holds, `sequence_op_map_at_call`.
- `scan(_:_:)`: what a subscriber receives, `sequence_op_scan_values` and a holdout probe; for
  an empty sequence, `sequence_op_scan_boundary`; when and with what the closure runs, and what
  the publisher returned holds, `sequence_op_scan_at_call`.
- `setFailureType(to:)`: what a subscriber receives, `sequence_op_set_failure_type_values` and a
  holdout probe; for an empty sequence, `sequence_op_set_failure_type_boundary`; what the
  publisher returned holds, `sequence_op_set_failure_type_stored`.
- `replaceNil(with:)`: what a subscriber receives, `sequence_op_replace_nil_values` and a
  holdout probe; for a sequence without nil, `sequence_op_replace_nil_boundary`; what the
  publisher returned holds, `sequence_op_replace_nil_stored`.
- `filter(_:)`: what a subscriber receives, `sequence_op_filter_values` and a holdout probe; for
  a sequence in which nothing passes, `sequence_op_filter_boundary`; when and with what the
  closure runs, and what the publisher returned holds, `sequence_op_filter_at_call`.
- `compactMap(_:)`: what a subscriber receives, `sequence_op_compact_map_values` and a holdout
  probe; for a sequence in which every element maps to nil, `sequence_op_compact_map_boundary`;
  when and with what the closure runs, and what the publisher returned holds,
  `sequence_op_compact_map_at_call`.
- `removeDuplicates()`: what a subscriber receives, `sequence_op_remove_duplicates_values` and a
  holdout probe; for a sequence of equal elements, `sequence_op_remove_duplicates_boundary`;
  what the publisher returned holds, `sequence_op_remove_duplicates_stored`.
- `collect()`: what a subscriber receives, `sequence_op_collect_values` and a holdout probe; for
  an empty sequence, `sequence_op_collect_boundary`; what the publisher returned holds,
  `sequence_op_collect_stored`.
- `ignoreOutput()`: what a subscriber receives, `sequence_op_ignore_output_values` and a holdout
  probe; for an empty sequence, `sequence_op_ignore_output_boundary`; what the publisher
  returned holds, `sequence_op_ignore_output_stored`.
- `reduce(_:_:)`: what a subscriber receives, `sequence_op_reduce_values` and a holdout probe;
  for an empty sequence, `sequence_op_reduce_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `sequence_op_reduce_at_call`.
- `tryReduce(_:_:)`: what a subscriber receives, `sequence_op_try_reduce_values` and a holdout
  probe; for a closure that throws at the second element, `sequence_op_try_reduce_boundary`;
  when and with what the closure runs, and what the publisher returned holds,
  `sequence_op_try_reduce_at_call`.
- `count()` (Elements : RandomAccessCollection, Failure == Never): what a subscriber receives,
  `sequence_op_count_random_access_never_values` and a holdout probe; for an empty array,
  `sequence_op_count_random_access_never_boundary`; what the publisher returned holds,
  `sequence_op_count_random_access_never_stored`.
- `count()` (Elements : RandomAccessCollection): what a subscriber receives,
  `sequence_op_count_random_access_values` and a holdout probe; for an empty array,
  `sequence_op_count_random_access_boundary`; what the publisher returned holds,
  `sequence_op_count_random_access_stored`.
- `count()` (Elements : Collection): what a subscriber receives,
  `sequence_op_count_collection_values` and a holdout probe; for an empty set,
  `sequence_op_count_collection_boundary`; what the publisher returned holds,
  `sequence_op_count_collection_stored`.
- `max()`: what a subscriber receives, `sequence_op_max_values` and a holdout probe; for an
  empty sequence, `sequence_op_max_boundary`; what the publisher returned holds,
  `sequence_op_max_stored`.
- `max(by:)`: what a subscriber receives, `sequence_op_max_by_values` and a holdout probe; for
  an empty sequence, `sequence_op_max_by_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `sequence_op_max_by_at_call`.
- `min()`: what a subscriber receives, `sequence_op_min_values` and a holdout probe; for an
  empty sequence, `sequence_op_min_boundary`; what the publisher returned holds,
  `sequence_op_min_stored`.
- `min(by:)`: what a subscriber receives, `sequence_op_min_by_values` and a holdout probe; for
  an empty sequence, `sequence_op_min_by_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `sequence_op_min_by_at_call`.
- `contains(_:)`: what a subscriber receives, `sequence_op_contains_values` and a holdout probe;
  for an element that is absent, `sequence_op_contains_boundary`; what the publisher returned
  holds, `sequence_op_contains_stored`.
- `contains(where:)`: what a subscriber receives, `sequence_op_contains_where_values` and a
  holdout probe; for a predicate nothing satisfies, `sequence_op_contains_where_boundary`; when
  and with what the closure runs, and what the publisher returned holds,
  `sequence_op_contains_where_at_call`.
- `tryContains(where:)`: what a subscriber receives, `sequence_op_try_contains_where_values` and
  a holdout probe; for a predicate that throws before the element that satisfies it,
  `sequence_op_try_contains_where_boundary`; when and with what the closure runs, and what the
  publisher returned holds, `sequence_op_try_contains_where_at_call`.
- `allSatisfy(_:)`: what a subscriber receives, `sequence_op_all_satisfy_values` and a holdout
  probe; for a sequence whose second element fails, `sequence_op_all_satisfy_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `sequence_op_all_satisfy_at_call`.
- `tryAllSatisfy(_:)`: what a subscriber receives, `sequence_op_try_all_satisfy_values` and a
  holdout probe; for a predicate that throws before the element that fails,
  `sequence_op_try_all_satisfy_boundary`; when and with what the closure runs, and what the
  publisher returned holds, `sequence_op_try_all_satisfy_at_call`.
- `dropFirst(_:)`: what a subscriber receives, `sequence_op_drop_first_values` and a holdout
  probe; for a count above the length, `sequence_op_drop_first_boundary`; what the publisher
  returned holds, `sequence_op_drop_first_stored`.
- `drop(while:)`: what a subscriber receives, `sequence_op_drop_while_values` and a holdout
  probe; for a predicate every element satisfies, `sequence_op_drop_while_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `sequence_op_drop_while_at_call`.
- `append(_:)` (Elements : RangeReplaceableCollection): what a subscriber receives,
  `sequence_op_append_elements_values` and a holdout probe; for an empty sequence and one
  element, `sequence_op_append_elements_boundary`; what the publisher returned holds,
  `sequence_op_append_elements_stored`.
- `append(_:)` (S : Sequence, Elements.Element == S.Element, Elements :
  RangeReplaceableCollection): what a subscriber receives, `sequence_op_append_sequence_values`
  and a holdout probe; for an empty sequence to append, `sequence_op_append_sequence_boundary`;
  what the publisher returned holds, `sequence_op_append_sequence_stored`.
- `append(_:)` (Elements : RangeReplaceableCollection): what a subscriber receives,
  `sequence_op_append_publisher_values` and a holdout probe; for an empty publisher to append,
  `sequence_op_append_publisher_boundary`; what the publisher returned holds,
  `sequence_op_append_publisher_stored`.
- `prepend(_:)` (Elements : RangeReplaceableCollection): what a subscriber receives,
  `sequence_op_prepend_elements_values` and a holdout probe; for an empty sequence and one
  element, `sequence_op_prepend_elements_boundary`; what the publisher returned holds,
  `sequence_op_prepend_elements_stored`.
- `prepend(_:)` (S : Sequence, Elements.Element == S.Element, Elements :
  RangeReplaceableCollection): what a subscriber receives, `sequence_op_prepend_sequence_values`
  and a holdout probe; for an empty sequence to prepend,
  `sequence_op_prepend_sequence_boundary`; what the publisher returned holds,
  `sequence_op_prepend_sequence_stored`.
- `prepend(_:)` (Elements : RangeReplaceableCollection): what a subscriber receives,
  `sequence_op_prepend_publisher_values` and a holdout probe; for an empty publisher to prepend,
  `sequence_op_prepend_publisher_boundary`; what the publisher returned holds,
  `sequence_op_prepend_publisher_stored`.
- `prefix(_:)`: what a subscriber receives, `sequence_op_prefix_values` and a holdout probe; for
  a length of zero, `sequence_op_prefix_boundary`; what the publisher returned holds,
  `sequence_op_prefix_stored`.
- `prefix(while:)`: what a subscriber receives, `sequence_op_prefix_while_values` and a holdout
  probe; for a predicate the first element fails, `sequence_op_prefix_while_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `sequence_op_prefix_while_at_call`.
- `first()`: what a subscriber receives, `sequence_op_first_values` and a holdout probe; for an
  empty sequence, `sequence_op_first_boundary`; what the publisher returned holds,
  `sequence_op_first_stored`.
- `first(where:)`: what a subscriber receives, `sequence_op_first_where_values` and a holdout
  probe; for a predicate nothing satisfies, `sequence_op_first_where_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `sequence_op_first_where_at_call`.
- `last()`: what a subscriber receives, `sequence_op_last_values` and a holdout probe; for an
  empty sequence, `sequence_op_last_boundary`; what the publisher returned holds,
  `sequence_op_last_stored`.
- `last(where:)`: what a subscriber receives, `sequence_op_last_where_values` and a holdout
  probe; for a predicate nothing satisfies, `sequence_op_last_where_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `sequence_op_last_where_at_call`.
- `output(at:)` (Elements : Collection, Failure == Never): what a subscriber receives,
  `sequence_op_output_at_collection_values` and a holdout probe; for the last index of a string,
  `sequence_op_output_at_collection_boundary`; what the publisher returned holds,
  `sequence_op_output_at_collection_stored`.
- `output(at:)` (Elements : RandomAccessCollection, Failure == Never): what a subscriber
  receives, `sequence_op_output_at_random_access_values` and a holdout probe; for an array slice
  whose first index is not zero, `sequence_op_output_at_random_access_boundary`; what the
  publisher returned holds, `sequence_op_output_at_random_access_stored`.
- `output(in:)` (Elements : RandomAccessCollection): what a subscriber receives,
  `sequence_op_output_in_random_access_values` and a holdout probe; for an empty range,
  `sequence_op_output_in_random_access_boundary`; what the publisher returned holds,
  `sequence_op_output_in_random_access_stored`.
- `output(in:)` (Elements : Collection): what a subscriber receives,
  `sequence_op_output_in_collection_values` and a holdout probe; for an empty range,
  `sequence_op_output_in_collection_boundary`; what the publisher returned holds,
  `sequence_op_output_in_collection_stored`.

`Optional.Publisher`
- What a subscriber of an optional publisher with a value receives when it asks for nothing:
  `optional_some_no_demand`.
- Whether an optional publisher without a value finishes a subscriber that asks for nothing:
  `optional_nil_no_demand` and a holdout probe.
- Whether an optional publisher delivers its value and finishes when the demand comes after
  subscribe(_:) returned: `optional_later_request` and a holdout probe.
- What an unlimited request made after subscribe(_:) returned delivers:
  `optional_later_request_unlimited`.
- What a second request does after the value was delivered: `optional_request_twice`.
- What a request and a cancel() do after the completion: `optional_request_after_finish`.
- What a request after cancel() delivers: `optional_cancel_before_request` and a holdout probe.
- Whether an optional publisher still finishes a subscriber that cancels while it receives the
  value: `optional_cancel_in_value` and a holdout probe.
- What a subscriber receives that cancels in receive(subscription:) and then requests:
  `optional_cancel_in_subscription`.
- Whether an optional publisher without a value still finishes a subscriber that cancels in
  receive(subscription:): `optional_nil_cancel_in_subscription`.
- The text of the subscription an optional publisher with a value hands over:
  `optional_subscription_description` and a holdout probe.
- Whether the subscription an optional publisher with a value hands over has a text, a mirror,
  and a playground description of its own: `optional_subscription_is_describable`.
- The labels of the children and the display style of the mirror of the subscription an optional
  publisher with a value hands over: `optional_subscription_mirror`.
- The playground description of the subscription an optional publisher with a value hands over:
  `optional_subscription_playground_description`.
- Whether an optional publisher with a value gives each subscriber a subscription of its own,
  different from Subscriptions.empty: `optional_subscription_identifiers_distinct`.
- Whether the subscription an optional publisher without a value hands over is
  Subscriptions.empty: `optional_nil_subscription_is_empty`.
- What one subscriber object receives that is attached to an optional publisher twice:
  `optional_same_subscriber_twice`.
- Whether the subscription of an optional publisher lets go of the subscriber once it has
  finished: `optional_releases_subscriber_on_finish`.
- What keeps a subscriber of an optional publisher alive before it has asked for the value: the
  subscription, and whether anything else: `optional_keeps_subscriber_before_request`.
- Whether cancel() lets go of the subscriber of an optional publisher while the subscription is
  still referred to: `optional_releases_subscriber_on_cancel`.

The operator overloads of `Optional.Publisher`. Probe names start with `optional_op_`.
- `allSatisfy(_:)`: what a subscriber receives, `optional_op_all_satisfy_values` and a holdout
  probe; for an optional that is nil, `optional_op_all_satisfy_boundary`; when and with what the
  closure runs, and what the publisher returned holds, `optional_op_all_satisfy_at_call`.
- `collect()`: what a subscriber receives, `optional_op_collect_values` and a holdout probe; for
  an optional that is nil, `optional_op_collect_boundary`; what the publisher returned holds,
  `optional_op_collect_stored`.
- `compactMap(_:)`: what a subscriber receives, `optional_op_compact_map_values` and a holdout
  probe; for a value the closure maps to nil, `optional_op_compact_map_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `optional_op_compact_map_at_call`.
- `contains(_:)`: what a subscriber receives, `optional_op_contains_values` and a holdout probe;
  for an optional that is nil, `optional_op_contains_boundary`; what the publisher returned
  holds, `optional_op_contains_stored`.
- `contains(where:)`: what a subscriber receives, `optional_op_contains_where_values` and a
  holdout probe; for an optional that is nil, `optional_op_contains_where_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `optional_op_contains_where_at_call`.
- `count()`: what a subscriber receives, `optional_op_count_values` and a holdout probe; for an
  optional that is nil, `optional_op_count_boundary`; what the publisher returned holds,
  `optional_op_count_stored`.
- `drop(while:)`: what a subscriber receives, `optional_op_drop_while_values` and a holdout
  probe; for a predicate the value satisfies, `optional_op_drop_while_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `optional_op_drop_while_at_call`.
- `dropFirst(_:)`: what a subscriber receives, `optional_op_drop_first_values` and a holdout
  probe; for a count of zero, `optional_op_drop_first_boundary`; what the publisher returned
  holds, `optional_op_drop_first_stored`.
- `filter(_:)`: what a subscriber receives, `optional_op_filter_values` and a holdout probe; for
  a predicate the value fails, `optional_op_filter_boundary`; when and with what the closure
  runs, and what the publisher returned holds, `optional_op_filter_at_call`.
- `first()`: what a subscriber receives, `optional_op_first_values` and a holdout probe; for an
  optional that is nil, `optional_op_first_boundary`; what the publisher returned holds,
  `optional_op_first_stored`.
- `first(where:)`: what a subscriber receives, `optional_op_first_where_values` and a holdout
  probe; for a predicate the value fails, `optional_op_first_where_boundary`; when and with what
  the closure runs, and what the publisher returned holds, `optional_op_first_where_at_call`.
- `ignoreOutput()`: what a subscriber receives, `optional_op_ignore_output_values` and a holdout
  probe; for an optional that is nil, `optional_op_ignore_output_boundary`; what the publisher
  returned holds, `optional_op_ignore_output_stored`.
- `last()`: what a subscriber receives, `optional_op_last_values` and a holdout probe; for an
  optional that is nil, `optional_op_last_boundary`; what the publisher returned holds,
  `optional_op_last_stored`.
- `last(where:)`: what a subscriber receives, `optional_op_last_where_values` and a holdout
  probe; for a predicate the value fails, `optional_op_last_where_boundary`; when and with what
  the closure runs, and what the publisher returned holds, `optional_op_last_where_at_call`.
- `map(_:)`: what a subscriber receives, `optional_op_map_values` and a holdout probe; for an
  optional that is nil, `optional_op_map_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `optional_op_map_at_call`.
- `max()`: what a subscriber receives, `optional_op_max_values` and a holdout probe; for an
  optional that is nil, `optional_op_max_boundary`; what the publisher returned holds,
  `optional_op_max_stored`.
- `max(by:)`: what a subscriber receives, `optional_op_max_by_values` and a holdout probe; for
  an optional that is nil, `optional_op_max_by_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `optional_op_max_by_at_call`.
- `min()`: what a subscriber receives, `optional_op_min_values` and a holdout probe; for an
  optional that is nil, `optional_op_min_boundary`; what the publisher returned holds,
  `optional_op_min_stored`.
- `min(by:)`: what a subscriber receives, `optional_op_min_by_values` and a holdout probe; for
  an optional that is nil, `optional_op_min_by_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `optional_op_min_by_at_call`.
- `output(at:)`: what a subscriber receives, `optional_op_output_at_values` and a holdout probe;
  for an index other than zero, `optional_op_output_at_boundary`; what the publisher returned
  holds, `optional_op_output_at_stored`.
- `output(in:)`: what a subscriber receives, `optional_op_output_in_values` and a holdout probe;
  for a range that does not hold zero, `optional_op_output_in_boundary`; what the publisher
  returned holds, `optional_op_output_in_stored`.
- `prefix(_:)`: what a subscriber receives, `optional_op_prefix_values` and a holdout probe; for
  a length of zero, `optional_op_prefix_boundary`; what the publisher returned holds,
  `optional_op_prefix_stored`.
- `prefix(while:)`: what a subscriber receives, `optional_op_prefix_while_values` and a holdout
  probe; for a predicate the value fails, `optional_op_prefix_while_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `optional_op_prefix_while_at_call`.
- `reduce(_:_:)`: what a subscriber receives, `optional_op_reduce_values` and a holdout probe;
  for an optional that is nil, `optional_op_reduce_boundary`; when and with what the closure
  runs, and what the publisher returned holds, `optional_op_reduce_at_call`.
- `removeDuplicates()`: what a subscriber receives, `optional_op_remove_duplicates_values` and a
  holdout probe; for an optional that is nil, `optional_op_remove_duplicates_boundary`; what the
  publisher returned holds, `optional_op_remove_duplicates_stored`.
- `removeDuplicates(by:)`: what a subscriber receives, `optional_op_remove_duplicates_by_values`
  and a holdout probe; for an optional that is nil, `optional_op_remove_duplicates_by_boundary`;
  when and with what the closure runs, and what the publisher returned holds,
  `optional_op_remove_duplicates_by_at_call`.
- `replaceEmpty(with:)`: what a subscriber receives, `optional_op_replace_empty_values` and a
  holdout probe; for an optional that is nil, `optional_op_replace_empty_boundary`; what the
  publisher returned holds, `optional_op_replace_empty_stored`.
- `replaceError(with:)`: what a subscriber receives, `optional_op_replace_error_values` and a
  holdout probe; for an optional that is nil, `optional_op_replace_error_boundary`; what the
  publisher returned holds, `optional_op_replace_error_stored`.
- `retry(_:)`: what a subscriber receives, `optional_op_retry_values` and a holdout probe; for
  an optional that is nil, `optional_op_retry_boundary`; what the publisher returned holds,
  `optional_op_retry_stored`.
- `scan(_:_:)`: what a subscriber receives, `optional_op_scan_values` and a holdout probe; for
  an optional that is nil, `optional_op_scan_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `optional_op_scan_at_call`.

`Result.Publisher`
- What a subscriber of the publisher of a success receives when it asks for nothing:
  `result_success_no_demand`.
- Whether the publisher of a success delivers its value and finishes when the demand comes after
  subscribe(_:) returned: `result_later_request` and a holdout probe.
- What a second request does after the value was delivered: `result_request_twice`.
- What a request and a cancel() do after the completion: `result_request_after_finish`.
- What a request and a cancel() do after the failure: `result_request_after_failure`.
- What a request after cancel() delivers: `result_cancel_before_request` and a holdout probe.
- Whether the publisher of a success still finishes a subscriber that cancels while it receives
  the value: `result_cancel_in_value` and a holdout probe.
- What a subscriber of the publisher of a success receives that cancels in
  receive(subscription:) and then requests: `result_cancel_in_subscription_success`.
- Whether the publisher of a failure hands over a subscription before the failure, and whether a
  subscriber that cancels in receive(subscription:) still receives the failure:
  `result_cancel_in_subscription_failure` and a holdout probe.
- The text of the subscription the publisher of a success hands over:
  `result_subscription_description` and a holdout probe.
- Whether the subscription the publisher of a success hands over has a text, a mirror, and a
  playground description of its own: `result_subscription_is_describable`.
- The labels of the children and the display style of the mirror of the subscription the
  publisher of a success hands over: `result_subscription_mirror`.
- The playground description of the subscription the publisher of a success hands over:
  `result_subscription_playground_description`.
- Whether the publisher of a success gives each subscriber a subscription of its own, different
  from Subscriptions.empty: `result_subscription_identifiers_distinct`.
- Whether the subscription the publisher of a failure hands over is Subscriptions.empty:
  `result_failure_subscription_is_empty`.
- What one subscriber object receives that is attached to a result publisher twice:
  `result_same_subscriber_twice`.
- Whether the subscription of a result publisher lets go of the subscriber once it has finished:
  `result_releases_subscriber_on_finish`.
- What keeps a subscriber of the publisher of a success alive before it has asked for the value:
  the subscription, and whether anything else: `result_keeps_subscriber_before_request`.
- Whether cancel() lets go of the subscriber of a result publisher while the subscription is
  still referred to: `result_releases_subscriber_on_cancel`.
- What tryMap of the publisher of a failure gives: whether the closure runs and which error the
  result holds: `result_try_map_upstream_failure`.

The operator overloads of `Result.Publisher`. Probe names start with `result_op_`.
- `allSatisfy(_:)`: what a subscriber receives, `result_op_all_satisfy_values` and a holdout
  probe; for a result that is a failure, `result_op_all_satisfy_boundary`; when and with what
  the closure runs, and what the publisher returned holds, `result_op_all_satisfy_at_call`.
- `tryAllSatisfy(_:)`: what a subscriber receives, `result_op_try_all_satisfy_values` and a
  holdout probe; for a closure that throws, `result_op_try_all_satisfy_boundary`; when and with
  what the closure runs, and what the publisher returned holds,
  `result_op_try_all_satisfy_at_call`.
- `collect()`: what a subscriber receives, `result_op_collect_values` and a holdout probe; for a
  result that is a failure, `result_op_collect_boundary`; what the publisher returned holds,
  `result_op_collect_stored`.
- `contains(_:)`: what a subscriber receives, `result_op_contains_values` and a holdout probe;
  for a result that is a failure, `result_op_contains_boundary`; what the publisher returned
  holds, `result_op_contains_stored`.
- `contains(where:)`: what a subscriber receives, `result_op_contains_where_values` and a
  holdout probe; for a result that is a failure, `result_op_contains_where_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `result_op_contains_where_at_call`.
- `tryContains(where:)`: what a subscriber receives, `result_op_try_contains_where_values` and a
  holdout probe; for a closure that throws, `result_op_try_contains_where_boundary`; when and
  with what the closure runs, and what the publisher returned holds,
  `result_op_try_contains_where_at_call`.
- `count()`: what a subscriber receives, `result_op_count_values` and a holdout probe; for a
  result that is a failure, `result_op_count_boundary`; what the publisher returned holds,
  `result_op_count_stored`.
- `first()`: what a subscriber receives, `result_op_first_values` and a holdout probe; for a
  result that is a failure, `result_op_first_boundary`; what the publisher returned holds,
  `result_op_first_stored`.
- `ignoreOutput()`: what a subscriber receives, `result_op_ignore_output_values` and a holdout
  probe; for a result that is a failure, `result_op_ignore_output_boundary`; what the publisher
  returned holds, `result_op_ignore_output_stored`.
- `last()`: what a subscriber receives, `result_op_last_values` and a holdout probe; for a
  result that is a failure, `result_op_last_boundary`; what the publisher returned holds,
  `result_op_last_stored`.
- `map(_:)`: what a subscriber receives, `result_op_map_values` and a holdout probe; for a
  result that is a failure, `result_op_map_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `result_op_map_at_call`.
- `tryMap(_:)`: what a subscriber receives, `result_op_try_map_values` and a holdout probe; for
  a closure that throws, `result_op_try_map_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `result_op_try_map_at_call`.
- `mapError(_:)`: what a subscriber receives, `result_op_map_error_values` and a holdout probe;
  for a result that is a success, `result_op_map_error_boundary`; when and with what the closure
  runs, and what the publisher returned holds, `result_op_map_error_at_call`.
- `max()`: what a subscriber receives, `result_op_max_values` and a holdout probe; for a result
  that is a failure, `result_op_max_boundary`; what the publisher returned holds,
  `result_op_max_stored`.
- `max(by:)`: what a subscriber receives, `result_op_max_by_values` and a holdout probe; for a
  result that is a failure, `result_op_max_by_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `result_op_max_by_at_call`.
- `tryMax(by:)`: what a subscriber receives, `result_op_try_max_by_values` and a holdout probe;
  for a closure that throws, `result_op_try_max_by_boundary`; when and with what the closure
  runs, and what the publisher returned holds, `result_op_try_max_by_at_call`.
- `min()`: what a subscriber receives, `result_op_min_values` and a holdout probe; for a result
  that is a failure, `result_op_min_boundary`; what the publisher returned holds,
  `result_op_min_stored`.
- `min(by:)`: what a subscriber receives, `result_op_min_by_values` and a holdout probe; for a
  result that is a failure, `result_op_min_by_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `result_op_min_by_at_call`.
- `tryMin(by:)`: what a subscriber receives, `result_op_try_min_by_values` and a holdout probe;
  for a closure that throws, `result_op_try_min_by_boundary`; when and with what the closure
  runs, and what the publisher returned holds, `result_op_try_min_by_at_call`.
- `reduce(_:_:)`: what a subscriber receives, `result_op_reduce_values` and a holdout probe; for
  a result that is a failure, `result_op_reduce_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `result_op_reduce_at_call`.
- `tryReduce(_:_:)`: what a subscriber receives, `result_op_try_reduce_values` and a holdout
  probe; for a closure that throws, `result_op_try_reduce_boundary`; when and with what the
  closure runs, and what the publisher returned holds, `result_op_try_reduce_at_call`.
- `removeDuplicates()`: what a subscriber receives, `result_op_remove_duplicates_values` and a
  holdout probe; for a result that is a failure, `result_op_remove_duplicates_boundary`; what
  the publisher returned holds, `result_op_remove_duplicates_stored`.
- `removeDuplicates(by:)`: what a subscriber receives, `result_op_remove_duplicates_by_values`
  and a holdout probe; for a result that is a failure,
  `result_op_remove_duplicates_by_boundary`; when and with what the closure runs, and what the
  publisher returned holds, `result_op_remove_duplicates_by_at_call`.
- `tryRemoveDuplicates(by:)`: what a subscriber receives,
  `result_op_try_remove_duplicates_by_values` and a holdout probe; for a closure that throws,
  `result_op_try_remove_duplicates_by_boundary`; when and with what the closure runs, and what
  the publisher returned holds, `result_op_try_remove_duplicates_by_at_call`.
- `replaceEmpty(with:)`: what a subscriber receives, `result_op_replace_empty_values` and a
  holdout probe; for a result that is a failure, `result_op_replace_empty_boundary`; what the
  publisher returned holds, `result_op_replace_empty_stored`.
- `replaceError(with:)`: what a subscriber receives, `result_op_replace_error_values` and a
  holdout probe; for a result that is a success, `result_op_replace_error_boundary`; what the
  publisher returned holds, `result_op_replace_error_stored`.
- `retry(_:)`: what a subscriber receives, `result_op_retry_values` and a holdout probe; for a
  result that is a failure, `result_op_retry_boundary`; what the publisher returned holds,
  `result_op_retry_stored`.
- `scan(_:_:)`: what a subscriber receives, `result_op_scan_values` and a holdout probe; for a
  result that is a failure, `result_op_scan_boundary`; when and with what the closure runs, and
  what the publisher returned holds, `result_op_scan_at_call`.
- `tryScan(_:_:)`: what a subscriber receives, `result_op_try_scan_values` and a holdout probe;
  for a closure that throws, `result_op_try_scan_boundary`; when and with what the closure runs,
  and what the publisher returned holds, `result_op_try_scan_at_call`.
- `setFailureType(to:)`: what a subscriber receives, `result_op_set_failure_type_values` and a
  holdout probe; for a success that holds nil, `result_op_set_failure_type_boundary`; what the
  publisher returned holds, `result_op_set_failure_type_stored`.

`Record` and `Record.Recording`
- Which completion a record publisher has whose closure recorded elements and no completion:
  `record_init_record_closure_without_completion`.
- What a record publisher holds and plays back whose closure recorded nothing:
  `record_init_record_closure_empty`.
- What a recording made with init() holds: its elements and its completion:
  `record_recording_init_empty`.
- What a subscriber of a record publisher that asks for nothing receives: `record_no_demand`.
- Whether a record publisher without elements completes a subscriber that asks for nothing, and
  what a later request does: `record_empty_output_no_demand` and a holdout probe.
- Whether a record publisher without elements whose completion is a failure fails a subscriber
  that asks for nothing, and what a later request does: `record_empty_output_failure_no_demand`.
- What each of three requests delivers, and with which of them the completion comes, when the
  last request asks for more than is left: `record_demand_in_steps` and a holdout probe.
- Whether the completion comes with the last element or only with the next request, when the
  first request asks for exactly as many elements as there are: `record_demand_equals_count` and
  a holdout probe.
- Whether a recorded failure waits until the recorded elements were requested:
  `record_failure_with_partial_demand`.
- Whether the demand a subscriber returns from receive(_:) is added to what it requested:
  `record_returned_demand_adds` and a holdout probe.
- Whether a subscriber that cancels while it receives an element receives anything more:
  `record_cancel_in_value` and a holdout probe.
- Whether a subscriber that cancels while it receives the last element still receives the
  completion: `record_cancel_at_last_value`.
- What a subscriber receives that cancels in receive(subscription:) and then requests:
  `record_cancel_in_subscription`.
- What a request after cancel() delivers when nothing was requested before:
  `record_cancel_before_request`.
- What a request delivers after one element was received and the subscription cancelled:
  `record_request_after_cancel`.
- What a request and a cancel() do after the completion: `record_request_after_finish`.
- What an unlimited request delivers after a request for one element:
  `record_request_unlimited_after_partial` and a holdout probe.
- The text of the subscription a record publisher hands over: `record_subscription_description`
  and a holdout probe.
- Whether the subscription a record publisher hands over has a text, a mirror, and a playground
  description of its own: `record_subscription_is_describable`.
- The labels of the children and the display style of the mirror of the subscription a record
  publisher hands over: `record_subscription_mirror`.
- The playground description of the subscription a record publisher hands over:
  `record_subscription_playground_description`.
- Whether a record publisher gives each subscriber a subscription of its own, different from
  Subscriptions.empty: `record_subscription_identifiers_distinct`.
- What one subscriber object receives that is attached to a record publisher twice:
  `record_same_subscriber_twice`.
- Whether the subscription of a record publisher lets go of the subscriber once it has
  completed: `record_releases_subscriber_on_finish`.
- What keeps a subscriber of a record publisher alive while elements are left: the subscription,
  and whether anything else: `record_keeps_subscriber_with_pending_demand`.
- Whether cancel() lets go of the subscriber of a record publisher while the subscription is
  still referred to: `record_releases_subscriber_on_cancel`.
- The encoded form of a record publisher that finishes: `record_encode_json_finished`.
- The encoded form of a record publisher that fails: `record_encode_json_failure`.
- The encoded form of a recording that finishes: `record_recording_encode_json_finished`.
- The encoded form of a recording that fails: `record_recording_encode_json_failure`.
- What encode(into:) of a recording writes to the encoder of the value that calls it:
  `record_recording_encode_into_json`.
- Whether a record publisher and its recording have the same encoded form:
  `record_decodes_what_recording_encodes`.

`output(in:)` of `Optional.Publisher` around the case under "Ended the process". The page of
the overload ([Opt], `output(in:)`) gives the signature alone: any `RangeExpression` over `Int`,
and the result type `Optional<Wrapped>.Publisher`. It states no precondition and no behavior. Each
of the items B1 to B12 had a public probe of its own (R59 and R64 of
`.claude/agents/nashi-probe-author.md`). Each made the call with the result annotated as
`Optional<Int>.Publisher`, recorded one value right after the call returned (so that a golden shows
the call survived), and went no further than the item says. Where an item subscribed, the subscriber
logged every call it received. The oracle run answered every item: B9 and B10 got goldens, and the
probes of all other items ended the oracle host's process and were discarded; their cases are under
"Ended the process" (cases 2 to 4), and the answer stated with each item below is what the run
showed.

One step short of the recorded case (the same receiver and the same range, `Optional<Int>`
with a value and a `PartialRangeFrom<Int>` that starts at zero):
- B1. Whether the call alone returns, with nothing subscribed. Answer: it does not; the process
  ended inside `output(in:)` (case 2 under "Ended the process"). The probe
  `optional_op_output_in_from_zero_call_only` was discarded.
- B2. Whether subscribing without demand survives. Answer: the call before it ended the process,
  as in B1; `optional_op_output_in_from_zero_no_demand` was discarded.
- B3. Whether a request of one survives. Answer: the call before it ended the process, as in
  B1; `optional_op_output_in_from_zero_request_one` was discarded.

The nearest other inputs, each with a receiver that holds a value and a subscriber that
requests without limit:
- B4. A `PartialRangeFrom<Int>` that starts at one. Answer: the process ended, so position zero
  is not part of the precondition (case 3); `optional_op_output_in_from_one` was discarded.
- B5. A half-open range from zero up to the greatest `Int`. Answer: the process ended, so the
  type of the range is not part of it either (case 3);
  `optional_op_output_in_zero_up_to_int_max` was discarded.
- B6. A half-open range from zero up to the greatest `Int` less one. Answer: the process ended,
  so the bound that matters is not the greatest `Int` alone (case 3);
  `optional_op_output_in_zero_up_to_int_max_less_one` was discarded.
- B7. A closed range from zero through the greatest `Int` less one. Answer: the process ended
  (case 3); `optional_op_output_in_zero_through_int_max_less_one` was discarded.
- B8. A half-open range from one up to the greatest `Int`. Answer: the process ended (case 3);
  `optional_op_output_in_one_up_to_int_max` was discarded.
- B9. A range with an upper bound only that holds zero: through zero and up to one. Answer:
  both are taken as the range of position zero alone: the publisher returned holds the value,
  and a subscriber gets the value and the completion (`optional_op_output_in_through_zero`,
  `optional_op_output_in_up_to_one`).
- B10. A closed range of zero alone. Answer: the same as B9
  (`optional_op_output_in_zero_through_zero`).
- B11. A `PartialRangeFrom<Int>` from zero passed through a generic function's
  `RangeExpression` parameter, without a subscriber. Answer: the process ended, as in B1, so the
  answer does not depend on the range's type being known where the call is written (case 2);
  `optional_op_output_in_from_zero_generic` was discarded.

Another receiver, the same range:
- B12. An `Optional<Int>.Publisher` made from `nil`, with the `PartialRangeFrom<Int>` from zero,
  the call alone and with a subscriber. Answer: the process ended in both, so the precondition
  does not need the receiver to hold a value (case 4);
  `optional_op_output_in_nil_from_zero_call_only` and
  `optional_op_output_in_nil_from_zero_subscribed` were discarded.

A documented statement the probes also test, because the simulator decides where the two
differ (PROMPT.md §3): [Seq] says the publisher finishes with the request after the last
element. `sequence_demand_equals_count`, `sequence_demand_in_steps`, and
`sequence_demand_reaches_end_in_two_requests` record whether the completion comes with the
last element or with the next request. The simulator contradicts [Seq]: the completion comes
with the last element, before the request that delivered it returns.

## Answers of the oracle run

What the goldens of the public probes show, which the implementation follows.

`Publishers.Sequence` and `Record`
- On subscription the publisher makes the iterator and asks it for the first element before it
  hands the subscription over; each request delivers an element only after the iterator was
  asked for the one behind it (`sequence_iterator_calls_with_demand`), and each subscriber gets
  an iterator of its own (`sequence_iterator_per_subscriber`).
- So the completion comes with the last element: in the same request when it reaches the last
  element (`sequence_demand_equals_count`, `sequence_demand_reaches_end_in_two_requests`,
  `sequence_demand_in_steps`, `record_demand_equals_count`, `record_demand_in_steps`), and a
  recorded failure comes right after the last recorded element
  (`record_failure_with_partial_demand`). An empty sequence or an empty recording completes at
  subscription, without demand (`sequence_empty_without_demand`,
  `record_empty_output_no_demand`, `record_empty_output_failure_no_demand`); a later request
  does nothing.
- No demand, no element (`sequence_no_demand_no_value`, `record_no_demand`). A returned demand
  adds to the requested one (`sequence_returned_demand_adds`, `record_returned_demand_adds`),
  and changes nothing after an unlimited request (`sequence_returned_demand_with_unlimited`).
- A request from inside `receive(_:)` adds to the demand and returns before the next element is
  delivered; the outer request delivers it and the completion (`sequence_request_inside_receive`).
- `cancel()` inside `receive(_:)` stops further elements (`sequence_cancel_in_value`,
  `record_cancel_in_value`), except that the completion still comes when the element being
  received was the last one (`sequence_cancel_at_last_value`, `record_cancel_at_last_value`).
  Requests after `cancel()` or after the completion deliver nothing
  (`sequence_cancel_in_subscription`, `sequence_cancel_before_request`,
  `sequence_request_after_cancel`, `sequence_request_after_finish`, and the `record_` siblings).
  An unlimited request after a partial one delivers the rest
  (`sequence_request_unlimited_after_partial`, `record_request_unlimited_after_partial`).
- The subscription's text, and its playground description, is the text of the sequence (for a
  record, of its output array) while it has not finished, and `Sequence` after the completion
  (`sequence_subscription_description`, `sequence_subscription_description_after_finish`,
  `sequence_subscription_playground_description`, `record_subscription_description`,
  `record_subscription_playground_description`). Its mirror has the child `sequence` (for a
  record `sequence` and `completion`) and no display style (`sequence_subscription_mirror`,
  `record_subscription_mirror`). Each subscriber gets a subscription of its own, never
  `Subscriptions.empty` (`sequence_subscription_identifiers_distinct`,
  `record_subscription_identifiers_distinct`).
- The subscription keeps the subscriber alive until it finishes or is cancelled, and nothing else
  does (`sequence_keeps_subscriber_with_pending_demand`,
  `sequence_releases_subscriber_on_finish`, `sequence_releases_subscriber_on_cancel`, and the
  `record_` siblings). One subscriber attached twice is served twice
  (`sequence_same_subscriber_twice`, `record_same_subscriber_twice`).
- A sequence without an end delivers exactly the demand (`sequence_infinite_sequence_demand`).
  `output(at:)` past the end of an array gives a publisher without a value
  (`sequence_output_at_random_access_past_end`).
- Every operator overload runs its closure at the call, over the whole sequence as far as the
  standard library's algorithm of the same name reads it, and never again for a subscriber (the
  `_at_call` probes): `drop(while:)` and `prefix(while:)` stop at the first element that fails,
  `first(where:)` and `contains(where:)` at the first that passes, `last(where:)` reads from the
  end, `max(by:)` and `min(by:)` pass the arguments in the standard library's order
  (`sequence_op_max_by_at_call`, `sequence_op_min_by_at_call`), and a `try` form that throws
  holds the failure (`sequence_op_try_reduce_at_call`). `output(at:)` takes an index of the
  collection, not an offset (`sequence_op_output_at_random_access_boundary`).
- `Record(record:)` whose closure adds no completion finishes
  (`record_init_record_closure_without_completion`, `record_init_record_closure_empty`); a
  recording made with `init()` holds no output and the completion `finished`
  (`record_recording_init_empty`).
- The encoded form of a record is an object with the key `recording`; that of a recording is an
  object with the keys `output` and `completion`, the completion encoded as
  `Subscribers.Completion` is (`record_encode_json_finished`, `record_encode_json_failure`,
  `record_recording_encode_json_finished`, `record_recording_encode_json_failure`);
  `encode(into:)` writes the same as `encode(to:)` (`record_recording_encode_into_json`). So a
  record does not decode from the form of a recording (`record_decodes_what_recording_encodes`).

`Optional.Publisher` and `Result.Publisher`
- With a value: the subscription waits for the first request, delivers the value and the
  completion, and lets go of the subscriber; a subscriber that cancels while it receives the value
  still gets the completion (`optional_cancel_in_value`, `result_cancel_in_value`); requests after
  `cancel()` or the completion deliver nothing. Its text and playground description are
  `Optional` and `Once`, and its mirror has one unlabeled child and no display style
  (`optional_subscription_description`, `result_subscription_description`,
  `optional_subscription_mirror`, `result_subscription_mirror`).
- Without a value (`nil`, or a failure): `Subscriptions.empty` and the completion at once, also
  for a subscriber that cancels in `receive(subscription:)` (`optional_nil_subscription_is_empty`,
  `optional_nil_cancel_in_subscription`, `result_failure_subscription_is_empty`,
  `result_cancel_in_subscription_failure`).
- The operator overloads compute at the call. `min(by:)`, `max(by:)`, and `removeDuplicates(by:)`
  never call their closure (`optional_op_max_by_at_call`, `result_op_min_by_at_call`,
  `result_op_remove_duplicates_by_at_call`); `tryMin(by:)`, `tryMax(by:)`, and
  `tryRemoveDuplicates(by:)` of a success call it once with the value as both arguments
  (`result_op_try_max_by_at_call`, `result_op_try_min_by_at_call`,
  `result_op_try_remove_duplicates_by_at_call`). `count()`, `allSatisfy`, `contains`, and
  `reduce` of `nil` give `nil`, `collect()` of `nil` gives an empty array
  (`optional_op_count_boundary`, `optional_op_collect_boundary`). `dropFirst(_:)` with a count
  above zero, `output(at:)` with an index other than zero, `output(in:)` with a range without
  zero, and `prefix(0)` give `nil`; `output(in:)` with `...0`, `..<1`, or `0...0` gives the
  receiver (`optional_op_output_in_through_zero`, `optional_op_output_in_up_to_one`,
  `optional_op_output_in_zero_through_zero`), and with a range that ends at the greatest `Int`
  or one before it ends the process (see "Ended the process"). `ignoreOutput()` gives an `Empty` that completes at once,
  also for a failure (`result_op_ignore_output_boundary`). `tryMap` of a failure does not call
  its closure (`result_try_map_upstream_failure`).

## Ended the process

Oracle observations of public probes that ended the oracle host's process (R64 of
`.claude/agents/nashi-probe-author.md`). Such a probe gets no golden (PROMPT.md §7.2) and was
discarded. Only that the process ended is recorded, never what the host's log said (R66 of
`.claude/agents/nashi-spec-author.md`). The four cases below share one call and one precondition,
stated after them.

Call, in every case: `Optional.Publisher.output(in:)` ([Opt]) with a `RangeExpression` over
`Int`, on a publisher with no earlier subscriber.

1. A receiver that holds a value, a range from zero without an upper bound, and a subscriber.
   - Receiver and state: an `Optional<Int>.Publisher` made with `init(_:)` from an optional that
     holds the value 5.
   - Inputs: the range `0...` (`PartialRangeFrom<Int>`), once written in the call and once held
     in a constant of that type; then `subscribe(_:)` with a subscriber that requests without
     limit in `receive(subscription:)`. Both runs ended the process (cycle 23).
   - Discarded: `optional_output_in_partial_range` (cycle 23), in both forms.
2. The same receiver and range, with nothing after the call (B1, B2, B3), and the range passed
   through a generic `RangeExpression` parameter (B11). The process ended in the call itself:
   the probes recorded nothing after it (cycle 41).
3. The same receiver, other ranges, and a subscriber that requests without limit (B4 to B8):
   `1...`; the half-open ranges from zero up to the greatest `Int` and up to the greatest `Int`
   less one; the closed range from zero through the greatest `Int` less one; the half-open
   range from one up to the greatest `Int` (cycle 41).
4. A receiver made from `nil`, the range `0...`, the call alone and with a subscriber (B12)
   (cycle 41).

- Precondition: the range, resolved as a half-open range over the positions of `Int` (from the
  least `Int` up to the greatest), ends before the greatest `Int` less one. Every recorded case
  breaks it: each resolves to a range that ends at the greatest `Int` or at the greatest `Int`
  less one, and the receiver and the kind of range do not matter (cases 2 to 4). The page
  states no precondition, and no other page under Sources does. No golden contradicts it: the
  goldens of this area call the overload with ranges that end at one or at three (`0..<1`,
  `1..<3`, `...0`, `..<1`, `0...0`).
- This is the narrowest general property the recorded cases support. Between an end of three
  and an end of the greatest `Int` less one no golden decides; that is under "Not probed".
- Where the trap belongs: in `output(in:)` itself, before it returns, whatever the receiver
  holds (B1, B11, B12).
- What the implementation does: `output(in:)` ends the process with a trap for exactly the
  ranges that break the precondition, and for nothing else. It never tests for the recorded
  values themselves (R10 of `.claude/agents/nashi-implementer.md`).
- Bounded by: the goldens of `optional_op_output_in_through_zero`,
  `optional_op_output_in_up_to_one`, `optional_op_output_in_zero_through_zero`, and the
  existing goldens of the overload with ranges that have both bounds.
- Discarded in cycle 41: the public probes of B1 to B8, B11, and B12 named under
  "Unspecified".

## Not probed

No golden will decide the cases below. Each names the inputs that would settle it (R62 of
`.claude/agents/nashi-implementer.md`).

- Thread safety of any member; every probe runs on one thread. Settled by two threads that each
  request from one subscription of a sequence publisher 1000 times while the subscriber counts.
- A request for no values (`request(.none)`) on any of the four subscriptions.
  `docs/spec/Combine/Sink.md` records that such a request on the subscription of `Just` ended
  the oracle host's process; no probe of this area makes one. The fuzzer's regression cases
  (not probes of this area) reach a sequence only through `prepend(_:)`:
  `conformance/regressions/Combine/s48914.json` requests `.max(0)` after one element was
  delivered under a demand of one, and `s57879.json` makes `.max(0)` the first request,
  before any element; in both the request is taken without effect and the process goes on.
  Neither shows a request of zero made from inside `receive(_:)`, nor whether the request is
  dropped in `prepend(_:)` or in the sequence's subscription. The implementation, taking
  `prepend(_:)` to pass requests to the side that runs
  (`docs/spec/Combine/SequenceOperators.md`), drops it in the subscription of a sequence
  publisher (and of `Record`, which shares it); that choice for a direct request is inferred,
  not observed. If `prepend(_:)` drops it instead, a direct request would still trap, and a
  request of zero through `prepend(_:)` while a non-sequence side runs (`Just(9).prepend(1)`)
  would not. Settled by a subscriber of `[1, 2, 3].publisher` (and of `Record`) that requests
  `.max(1)` and then `.none`, and by `Just(9).prepend(1)` with a demand of one followed by
  `.none` after the prefix, recording what each receives.
- What [Recg] documents as a fatal error: `receive(_:)` after a completion was added, and a
  second `receive(completion:)`, also inside the closure of `init(record:)`. A probe that ends
  the process gets no golden. Not said, and not probed for the same reason: whether
  `receive(_:)` on a recording made with `init(output:completion:)`, or made with `init()` and
  never completed, counts as coming after a completion. Settled by
  `var recording = Record<Int, Never>.Recording(output: [1]); recording.receive(2)` and a
  record of `recording.output`, if the process survives.
- Arguments the standard library or a publisher may refuse by ending the process: a negative
  count for `dropFirst(_:)`, `prefix(_:)`, or `retry(_:)`, a negative index for `output(at:)`
  of `Optional.Publisher`, a range for `output(in:)` that leaves the collection, and
  `output(at:)` with the end index of a collection that is not random-access. The array case
  is asked by `sequence_output_at_random_access_past_end`; if it ends the process on the Mac
  it is discarded in step 5 and the case stays here.
- A call back into the subscription from inside `receive(_:)` for `Optional.Publisher`,
  `Result.Publisher`, and `Record`, and a `cancel()` or request from inside
  `receive(completion:)` for all four; only a request from inside `receive(_:)` of a sequence
  publisher is probed (`sequence_request_inside_receive`), and `cancel()` from inside
  `receive(_:)` and `receive(subscription:)`. Settled by a subscriber that requests one more
  element through its subscription while it receives one, with a log of the order.
- A sequence that can be iterated only once (an `AnySequence` around one shared iterator)
  under two subscribers. Settled by two logging subscribers on its publisher.
- The order in which two subscribers of one publisher are served: each subscribes and is
  served before the next one subscribes, so the probes give each its own log.
- The values (not the labels) of the children of the subscriptions' mirrors, and the type
  names of the subscriptions, which are not public types.
- The texts `String(describing:)` gives for the four publishers and for a recording: no page
  lists them as `CustomStringConvertible`, so the text is the runtime's rendering of the type.
- Which overload the compiler picks where the result type is not written. Every probe that
  calls an operator annotates the result with the type of the overload's page, so the goldens
  are about that overload; an unannotated call on the Mac may reach the operator of
  `Publisher` of the same name, which belongs to the operator areas.
- That an overload does not exist outside its constraints (`first()` of a sequence publisher
  that can fail, `setFailureType(to:)` of a result publisher that can), and that the coding
  conformances do not hold under weaker conditions: a probe must build.
- Decoding a record from JSON written by hand: its form is what `record_encode_json_finished`
  and `record_encode_json_failure` will show; the round-trip probes decode what was encoded.
- `output(in:)` of an optional publisher with a range that ends after three and before the
  greatest `Int` less one (resolved as under "Ended the process"): no golden says whether the
  process survives. The implementation does not trap there (R62 and R64 of
  `.claude/agents/nashi-implementer.md`): it returns the receiver when the range holds position zero
  and a publisher without a value otherwise. Settled by `Optional<Int>.Publisher(5).output(in:
  0..<4)`, `0..<(Int.max / 2)`, and `0..<(Int.max - 2)`, each with a record after the call, if the
  process survives. Also not probed: a range that starts below zero and ends within that span
  (settled by the half-open range from -1 up to 1), and the same ranges for `Result.Publisher`,
  which has no `output(in:)` of its own ([Res] lists none) and so reaches the operator of
  `Publisher`, where the implementation does not trap.
- Which subscription an empty sequence publisher or an empty record hands over: the
  implementation hands over `Subscriptions.empty`, as `Empty` does. Settled by a probe that
  compares the `combineIdentifier` of the subscription `[Int]().publisher` hands over with that
  of `Subscriptions.empty`.
- The text of the subscription of a record after its completion, and of any of the four
  subscriptions after `cancel()`: the implementation gives `Record` (for a sequence publisher
  `Sequence`, as after its completion). Settled by the text of the subscription of
  `Record<Int, Never>(output: [1], completion: .finished)` after an unlimited request, and of
  `[1, 2].publisher`'s after `cancel()`.
- `receive(_:)` on a recording made with `init(output:completion:)`: the implementation counts
  that recording as complete, as [Recg] calls it, and stops with a fatal error.
- A probe above that ends the process on the Mac gets no golden (PROMPT.md §7.2) and is
  discarded in step 5; its item then moves here.

## Probes

792 probes: 633 public and 159 holdout (20.1%).

- 135 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or calls it inside a local function that is never called, with the
  result annotated with the documented type. So no compile probe reaches an unimplemented
  body. Each records one value because a probe that records nothing stops the run. A
  conformance and the members it requires share one compile probe; every operator overload has
  its own, and the overloads that differ only in a constraint are told apart by the receiver
  (a set or a string for `Collection`, an array for `RandomAccessCollection`, a failure type
  other than `Never`).
- 498 public behavior probes. 407 of them settle the Unspecified items
  above; their header starts with "Unspecified in the documentation". Every operator overload
  has three: the plain case, a boundary (an empty sequence, `nil`, a failure, a closure that
  throws, a count of zero, a predicate nothing satisfies), and one that uses it with the
  properties of the publisher it returns (`sequence`, `output`, `result`, `completeImmediately`)
  and, where it takes a closure, with two subscribers after the call. Every other symbol with a
  page has at least a probe of the plain case, one of a boundary (no demand, an empty or
  one-element sequence, `nil`, a failure, a nested optional, an empty recording), and one that
  uses it with another API (`sink`, `assign(to:on:)`, `PassthroughSubject`,
  `eraseToAnyPublisher()`, `Subscriptions.empty`, `JSONEncoder`, a hand-written subscriber or
  sequence).
- 159 holdout probes. Every one is a sibling of one public probe: the same statements
  with other inputs of the same kind (elements of another type, another number of elements,
  another demand), chosen so that the same branch is taken (a predicate that holds in the
  public probe holds in its sibling, a tie is a tie, a failure a failure), the same record
  keys, and a header that names that public probe. No public probe is named by two holdout
  probes. No behavior is observed by the holdout alone: the holdout has a sibling for
  128 of the 407 public probes that settle an Unspecified
  item, as the lists above say item by item (for an operator overload it is the sibling of its
  `_values` probe), and for 31 other public probes.
- Types a probe needs (a logging subscriber, a subscriber that does not own its subscription,
  an error type, a counting sequence) are declared inside the probe function, because all
  probes are compiled into one module. A demand is passed as `max` or `unlimited`; an element
  is logged as `value` and its text, a failure as `failure` and the text of the error.
- Probes that observe deallocation hold the subscriber in a scope that ends and keep what must
  stay alive with `withExtendedLifetime` up to the line that records.
- No probe depends on the locale, the time zone, the clock, the run loop, or the file system.
  The probes of the coding conformances import Foundation for `JSONEncoder` with sorted keys
  and `JSONDecoder`.

The files show the pairing: each holdout header ends with the name of its public sibling.

`make conform FILTER=Combine/Sequence` compares the public probes on Linux with their goldens
once the oracle has written them.

## Declarations

`Sources/Combine/Publishers.swift` declares the namespace;
`Sources/Combine/PublishersSequence.swift` the sequence publisher, the property `publisher` of
`Sequence`, and the 41 overloads; `Sources/Combine/OptionalPublisher.swift` and
`Sources/Combine/ResultPublisher.swift` the two nested publishers, the property `publisher` of
`Optional` and of `Result`, and their overloads; `Sources/Combine/Record.swift` `Record` and
`Record.Recording`. The subscription of the sequence publisher and of `Record` is one internal
class in `Sources/Combine/PublishersSequence.swift`; that of `Optional.Publisher` and of
`Result.Publisher` with a value is one internal class in `Sources/Combine/OptionalPublisher.swift`.
