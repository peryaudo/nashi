<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Protocols

Spec memo for the protocols `Publisher`, `Subscriber`, `Subscription`, `Cancellable`, and
`CustomCombineIdentifierConvertible`, the value types `Subscribers.Demand`,
`Subscribers.Completion`, `CombineIdentifier`, and `AnySubscriber`, and `Subscriptions.empty`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; an item that the run of 2026-11-25
answered names the public probe that asked the oracle. Probe names are relative to
`conformance/probes/Combine/Protocols/`; holdout probes are counted but never named here
(RULEBOOK R56). The items N1 to N9 and the cases B1 to B13 were written on 2026-12-06, when the
area was sent back under RULEBOOK R64; their public probes are listed under "Probes": the calls that ended the simulator's
process are recorded under "Ended the process" with the one precondition they meet, and what
no run had tried is listed to be probed instead of being assumed.

## Sources

Fetched 2026-11-25 from developer.apple.com, one page at a time, more than one second apart,
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`. The pages of `max(_:)`, `*`, `*=`, `+` and `+=` of an
integer, the four of `-` and `-=`, `init(from:)`, and `encode(to:)` under [Dem] were read again
on 2026-12-06 in the same way; they say what they said, and the pages of `init(from:)` and
`encode(to:)` say nothing of the encoded form or of which numbers decode.

| Tag | Page |
|---|---|
| [Pub] | https://developer.apple.com/documentation/combine/publisher and its member pages `output`, `failure`, `receive(subscriber:)`, `subscribe(_:)-4u8kn` |
| [Sub] | https://developer.apple.com/documentation/combine/subscriber and its member pages `input`, `failure`, `receive(subscription:)`, `receive(_:)`, `receive(completion:)`, `receive()` |
| [Sn] | https://developer.apple.com/documentation/combine/subscription and `request(_:)` |
| [Can] | https://developer.apple.com/documentation/combine/cancellable and `cancel()` |
| [Subs] | https://developer.apple.com/documentation/combine/subscribers |
| [Dem] | https://developer.apple.com/documentation/combine/subscribers/demand and its 32 member pages (`max(_:)`, `unlimited`, `none`, `max`, `encode(to:)`, `init(from:)`, and the 26 operator pages) |
| [Com] | https://developer.apple.com/documentation/combine/subscribers/completion and `finished`, `failure(_:)` |
| [Id] | https://developer.apple.com/documentation/combine/combineidentifier and `init()`, `init(_:)`, `description` |
| [CId] | https://developer.apple.com/documentation/combine/customcombineidentifierconvertible, `combineidentifier`, and the default implementation `combineidentifier-v253` |
| [Any] | https://developer.apple.com/documentation/combine/anysubscriber, `init(_:)-2dbfs`, `init(receivesubscription:receivevalue:receivecompletion:)` |
| [Sns] | https://developer.apple.com/documentation/combine/subscriptions and `empty` |
| [Art] | https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers |

Oracle observations are cited as [Oracle]: run `001795665989052-fd55d266` of 2026-11-25 over the
whole area and the runs `001795666365483-511ed3d0`, `001795666909695-e190b165`, and `001795666943639-5cf316a5` of the same
day over the four public probes added after it and the three holdout probes whose headers
changed (`harness/oracle-request`; the environment is the one `oracle/ORACLE_ENV.json` records). The
goldens under `conformance/goldens/Combine/Protocols/` hold what the public probes recorded;
this memo repeats a recorded value only where it contradicts a page.

## Scope

- In: the 102 entries `api-docs/Combine.json` lists under the area `Combine/Protocols`: 67
  symbols with a page of their own, 21 conformances, and 14 members that a conformance requires
  and that have no page under the type (recorded with `requirementOf` and the protocol's page:
  `description`, `==`, and `hash(into:)` of `Demand`; `==`, `hash(into:)`, `encode(to:)`, and
  `init(from:)` of `Completion`; `==` and `hash(into:)` of `CombineIdentifier`; the three
  `receive` methods, `combineIdentifier`, `description`, `customMirror`, and
  `playgroundDescription` of `AnySubscriber`).
- Overloads share a `name` (`Subscribers.Demand.+(_:_:)`, ...); an entry is identified by
  `name`, `declaration`, and `where`. The two entries of
  `CustomCombineIdentifierConvertible.combineIdentifier` are the requirement and the default
  implementation; they differ in `where`.
- Out, left to `Combine/Sink`: the two `Cancellable.store(in:)` methods [Can], which need
  `AnyCancellable`.
- Out, left to `Combine/Subjects`: `Publisher.subscribe(_:)` taking a `Subject` and
  `AnySubscriber.init(_:)` taking a `Subject` (`init(_:)-3t3eh`), which need `Subject`.
- Out: every operator [Pub] lists (each has its own area), `Subscribers.Sink` and
  `Subscribers.Assign` [Subs], and `Cancellable.storeWhileEntityActive(_:)`, which [Can] lists
  but which belongs to RealityKit.
- Not in `api-docs`: `Copyable`, `Escapable`, and `SendableMetatype`, which [Dem] and [Com] list
  under "Conforms To"; they are marker protocols the compiler derives. `BitwiseCopyable` of
  `Demand` is recorded, because a generic constraint can ask for it.

## Documented behavior

`Publisher` [Pub]
- A protocol with the primary associated types `Output` and `Failure`; `Failure` is an `Error`,
  and `Never` stands for a publisher that cannot fail.
- `receive(subscriber:)` is the one requirement: it attaches a subscriber whose `Input` and
  `Failure` equal the publisher's `Output` and `Failure`.
- `subscribe(_:)` is provided by the protocol, has the same constraints, and calls
  `receive(subscriber:)`; callers are told to use `subscribe(_:)`.
- After that the publisher may call the subscriber's `receive(subscription:)`, `receive(_:)`,
  and `receive(completion:)`. That contract binds the publisher's author, not this area's code.

`Subscriber` [Sub]
- A protocol with the primary associated types `Input` and `Failure` (an `Error`) that inherits
  `CustomCombineIdentifierConvertible`.
- Three requirements: `receive(subscription:)` hands over the subscription,
  `receive(_:)` delivers one element and returns the additional demand,
  `receive(completion:)` ends the stream.
- `receive()` exists where `Input` is `Void` and returns a demand; it tells the subscriber that
  a publisher of `Void` produced an element.

`Subscription` and `Cancellable` [Sn] [Can]
- `Cancellable` requires `cancel()`.
- `Subscription` inherits `Cancellable` and `CustomCombineIdentifierConvertible` and requires
  `request(_:)`, by which a subscriber allows more elements.
- What a subscription or a `cancel()` must do (thread safety, cancel once, take effect quickly,
  drop references) is asked of whoever implements one.

Demand [Dem] [Art]
- `Subscribers.Demand` is a frozen structure that is `Comparable`, `Hashable`, `Codable`,
  `Sendable`, `BitwiseCopyable`, and `CustomStringConvertible`.
- `max(_:)` makes a demand for at most the given count; a negative count is a fatal error.
  `none` is the same as `max(0)`. `unlimited` asks for everything.
- `max` is the count, and `nil` for `unlimited`.
- Addition (`+`, `+=`, with a demand or an integer): anything plus `unlimited` is `unlimited`.
- Multiplication (`*`, `*=`, by an integer): anything times `unlimited` is `unlimited`, and a
  product that overflows is `unlimited`.
- Subtraction of a demand (`-`, `-=`): `unlimited` minus anything, `unlimited` included, stays
  `unlimited`; a finite demand minus `unlimited` is `max(0)`; a result below zero becomes
  `max(0)`.
- Subtraction of an integer: `unlimited` stays `unlimited`. The page of `-=` says a result below
  zero becomes `max(0)`; the page of `-` says a negative demand is possible.
- [Oracle] contradicts the pages on a result below zero: in six of these operator forms the
  simulator ends the process where a finite demand would go below zero. The calls, the
  precondition they share, and the cases that bound it are under "Ended the process"; by
  RULEBOOK R2 the simulator decides, and by R64 it decides for that precondition only.
- Comparison with an integer (`==`, `!=`, `<`, `<=`, `>`, `>=`, either side): `unlimited` equals
  no integer, is greater than every integer, and no integer is greater than or equal to it;
  otherwise the demand's `max` is compared with the integer.
- Comparison of two demands (`<`, `<=`, `>`, `>=`): two `unlimited` are equal (neither less nor
  greater); `unlimited` is greater than every finite demand; otherwise the `max` values are
  compared.
- Demand is additive, and delivering an element is the only thing that lowers what is still
  owed [Art]; that is the publisher's bookkeeping, done with these operators.

Completion [Com]
- `Subscribers.Completion<Failure>` is a frozen enumeration over an `Error` with the cases
  `finished` and `failure(Failure)`.
- The page lists `Equatable`, `Hashable`, `Encodable`, `Decodable`, and `Sendable` without
  conditions (see Unspecified for the conditions declared).

Identifiers [Id] [CId]
- `CombineIdentifier` is a structure that is `Hashable` and `CustomStringConvertible`.
  `init()` makes a unique identifier; `init(_:)` makes one from the bit pattern of an object.
- `CustomCombineIdentifierConvertible` requires `combineIdentifier`. A class gets an
  implementation from Combine; a structure is told to store a `CombineIdentifier()`.

`AnySubscriber` [Any]
- A frozen structure, generic over `Input` and `Failure`, that is a `Subscriber` and is
  `CustomStringConvertible`, `CustomReflectable`, and `CustomPlaygroundDisplayConvertible`.
- `init(_:)` wraps a subscriber with the same `Input` and `Failure`.
- `init(receiveSubscription:receiveValue:receiveCompletion:)` makes a subscriber of three
  optional closures, each `nil` by default, run when the subscription, a value, or the
  completion arrives.

`Subscriptions.empty` [Sns]
- A static property of the namespace `Subscriptions` whose value is a subscription that ignores
  requests and cancellation.

## Unspecified: confirm with a probe

Demand
- The sum of two finite demands, or of a demand and an integer, beyond `Int.max` (only the
  product is documented): `demand_plus_demand_overflow`, `demand_plus_demand_overflow_double`,
  `demand_plus_assign_demand_overflow`, `demand_plus_int_overflow`,
  `demand_plus_assign_int_overflow`, and a holdout probe.
- Whether `max(Int.max)` is a finite demand or `unlimited`: `demand_max_int_max`.
- Adding a negative integer that leaves a positive count: `demand_plus_int_negative`,
  `demand_plus_assign_int_negative`, and a holdout probe.
- Subtracting a negative integer: `demand_minus_int_negative`,
  `demand_minus_assign_int_negative`.
- The text of `description`: `demand_description_max`, `demand_description_none`,
  `demand_description_unlimited`, and a holdout probe.
- The encoded form: `demand_encode_json_max`, `demand_encode_json_none`,
  `demand_encode_json_unlimited`, and a holdout probe. What decodes: a bare integer
  `demand_decode_json_integer` and a holdout probe, a string `demand_decode_json_string`, an
  empty object `demand_decode_json_object`.

Demand: calls that no run has tried
- These items came out of "Not probed" and out of the cases under "Ended the process" that
  were reached by analogy only. Their probes are listed under "Probes". Each call that may end the
  process is alone in its probe: one call, then the recording of the result's `max` and of
  whether the result equals `unlimited`, so that a probe that ends the process answers for one
  call and for nothing else. Calls an item lists with "and" are separate probes. An item is
  answered either by a golden or by the fact that the process ended in every run, which is
  then recorded under "Ended the process" (R64).
- N1. `+=(_:_:)` of an integer on a finite demand with a sum below zero: a variable holding
  `max(1)` and the operand `-3`; a variable holding `none` and the operand `-1`. Answers: the
  process ends, as it does for `+` (E7); the variable holds `max(0)`; the variable holds
  something else. Run of 2026-12-06: the process ended for both (E11, E12).
- N2. `*=(_:_:)` of a positive finite demand by a negative integer whose product is not below
  `Int.min`: a variable holding `max(3)` and the factor `-1`; a variable holding `max(2)` and
  the factor `-4`. Answers: the process ends, as it does for `*` (E8); the variable holds
  `max(0)`; `unlimited`; something else. Run of 2026-12-06: the process ended for both (E13,
  E14).
- N3. `*` and `*=` of the receiver `max(0)` by a negative integer, where the exact product is
  zero and P's requirement holds: `none * (-1)`, `none * (-5)`, `none * Int.min`, and a variable
  holding `none` with `*= -1`. Answers: `max(0)`; the process ends, which would mean that the
  sign of the factor decides and not the product. Run of 2026-12-06: `max(0)` for each
  (`demand_times_int_none_by_negative_one`, `demand_times_int_none_by_negative_five`,
  `demand_times_int_none_by_int_min`, `demand_times_assign_int_none_by_negative_one`).
- N4. `*` and `*=` of the receiver `unlimited` by a negative integer: `unlimited * (-1)`,
  `unlimited * Int.min`, and a variable holding `unlimited` with `*= -1`. Answers: `unlimited`,
  as the page says of every factor; the process ends. Run of 2026-12-06: `unlimited` for each
  (`demand_times_int_unlimited_by_negative_one`, `demand_times_int_unlimited_by_int_min`,
  `demand_times_assign_int_unlimited_by_negative_one`).
- N5. `*` and `*=` of a positive finite demand by a negative integer whose exact product is
  below `Int.min`, where the page's rule for an overflow and P's observation point opposite
  ways: `max(Int.max) * (-2)`, `max(2) * Int.min`, `max(Int.max) * Int.min`, and a variable
  holding `max(Int.max)` with `*= -2`. Answers: `unlimited`; the process ends. Beside them the
  nearest products that fit, which P says end the process: `max(Int.max) * (-1)`, whose
  product is `-Int.max`, and `max(1) * Int.min` and `max(Int.max / 2 + 1) * (-2)`, whose
  product is exactly `Int.min`. Answers for each: the process ends; a value. Run of
  2026-12-06: the four products below `Int.min` are `unlimited` (the page's overflow rule
  holds); the process ended for the three products that fit (E15 to E17).
- N6. `max(_:)` with a count below zero, which [Dem] calls a fatal error: `max(-1)` and
  `max(Int.min)`. Answers: the process ends, and the case is recorded under "Ended the process"
  with the documented precondition that the count is not negative; a demand comes back, whose
  `max`, equality with `unlimited`, and `description` are recorded. The bounding case `max(0)`
  has its golden. Run of 2026-12-06: the process ended for both (E9, E10, precondition Q).
- N7. Decoding a demand from a negative integer: the JSON texts `[-1]`, `[-5]`, and
  `[-9223372036854775808]` decoded as `[Subscribers.Demand]` with `JSONDecoder`. Recorded:
  whether the call threw; when it threw, whether the error is a `DecodingError` and which of
  its four cases (`typeMismatch`, `valueNotFound`, `keyNotFound`, `dataCorrupted`); when it
  did not, the `max` of the decoded demand, whether it equals `unlimited`, and the JSON text it
  encodes to again (`.sortedKeys`, inside the array). Answers: a `DecodingError` of one of the
  cases; a demand; the process ends. Run of 2026-12-06: `DecodingError.dataCorrupted` for
  `[-1]` and `[-5]` (`demand_decode_json_negative_one`, `demand_decode_json_negative_five`).
- N8. Decoding a demand from an integer at and above the largest count, recorded as in N7:
  `[9223372036854775807]` (`Int.max`), `[9223372036854775808]` (the number the oracle encoded
  for `unlimited`), `[9223372036854775809]`, `[18446744073709551615]` (the largest unsigned
  64-bit number), and `[18446744073709551616]`. Answers for each: a finite demand; `unlimited`;
  a `DecodingError` of one of the cases; the process ends. Beside them a number that is not
  whole, `[1.5]`, and a whole number written with a fraction, `[5.0]`. Run of 2026-12-06:
  `Int.max` decodes to `max(Int.max)` (`demand_decode_json_int_max`); every number from
  `Int.max + 1` to the largest unsigned 64-bit number decodes to `unlimited`, which encodes
  again as `9223372036854775808` (`demand_decode_json_int_max_plus_one`,
  `demand_decode_json_int_max_plus_two`, `demand_decode_json_uint64_max`); one above that throws
  `DecodingError.dataCorrupted` (`demand_decode_json_uint64_max_plus_one`), as `[1.5]` does
  (`demand_decode_json_fraction`); `[5.0]` decodes to `max(5)`
  (`demand_decode_json_fraction_whole`). A demand therefore decodes as an unsigned 64-bit
  integer, and any value above `Int.max` is `unlimited`.
- N9. Subtracting a negative integer where the exact result is above `Int.max` (the pages
  speak only of an overflowing product): `max(Int.max) - (-1)`, `max(1) - Int.min`, and a
  variable holding `max(Int.max)` with `-= -1`. Answers: `unlimited`, as the goldens show for a
  sum above `Int.max`; the process ends; a wrapped value. Run of 2026-12-06: `max(0)` for all
  three (`demand_minus_int_negative_past_int_max`, `demand_minus_int_int_min_from_one`,
  `demand_minus_assign_int_negative_past_int_max`): a difference of an integer that overflows
  above `Int.max` is `max(0)`, neither `unlimited` nor a wrapped value, and does not end the
  process.

Completion
- The encoded form: `completion_encode_json_finished`, `completion_encode_json_failure`, and a
  holdout probe. What decoding another shape does: `completion_decode_json_integer`,
  `completion_decode_json_empty_object`.
- The conditions of the conformances. The declarations make `Equatable`, `Hashable`,
  `Encodable`, and `Decodable` depend on the same conformance of `Failure`, because a
  completion of an arbitrary `Error` has nothing to compare or encode, and make `Sendable`
  unconditional, because every `Error` is `Sendable`. `compile_conformances_Completion` and
  `compile_Completion_plain_failure_sendable` build on the Mac only if the real conformances
  hold under those conditions. That they do not hold without them cannot be shown by a source
  that must build.

Identifiers
- How the text of an object's identifier relates to the object's address:
  `identifier_description_object_text` compares it with the pointer's text, the unpadded
  hexadecimal address in both cases, and the decimal address. The text itself differs from run
  to run and is not recorded. The probe takes an object whose address has a hexadecimal
  letter, because the two cases give the same text for an address without one: its
  predecessor `identifier_description_object_format` took any object, its three runs did not
  agree [Oracle], and it was discarded with `tools/conform --discard`.
- The form of the text of an identifier made by `init()`:
  `identifier_description_unique_format`.
- Whether the identifier a class gets from Combine is the one `CombineIdentifier(_:)` makes of
  that object: `class_identifier_is_object_identifier`, `flow_subscription_identifier`, and a
  holdout probe.

`Publisher.subscribe(_:)`
- Whether `receive(subscriber:)` gets the subscriber itself or a wrapper around it:
  `subscribe_passes_same_subscriber`, `subscribe_struct_subscriber`, and a holdout probe.
- Whether `subscribe(_:)` calls anything on the subscriber when the publisher does not:
  `subscribe_does_not_touch_subscriber` and a holdout probe.

`Subscriber.receive()`
- Whether it calls `receive(_:)` and returns that call's demand: `receive_void_returns_demand`,
  `receive_void_returns_unlimited`, `receive_void_returns_none`, and a holdout probe; the calls
  are counted by `receive_void_calls_receive_input`.

`Subscription`
- Whether a structure can conform: the overview calls the protocol class constrained, the
  declaration has no such constraint. `compile_Subscription_struct_conformance` and
  `subscription_struct` build on the Mac only if it can.

`AnySubscriber` around a subscriber
- Its `combineIdentifier`: the wrapped subscriber's or its own `any_wrap_identifier`,
  `any_wrap_identifier_struct`, and a holdout probe; of two erasures of one subscriber
  `any_wrap_two_erasures_identifier`; of an erasure of an erasure `any_wrap_twice_identifier`.
- Its `description`: when the wrapped subscriber has one `any_wrap_description_custom` and a
  holdout probe; when it has none `any_wrap_description_plain`, which compares the text with
  the wrapped type's name, its qualified name, the instance's text, the erased type's name,
  the bare name, and the text of the closure form, and records what follows the last dot of
  the text; the whole text is not recorded, since the type is local to the probe and its
  qualified name differs between the platforms.
- Its `customMirror`: `any_wrap_mirror_custom`, `any_wrap_mirror_plain`, and a holdout probe.
- Its `playgroundDescription`: `any_wrap_playground_description` and a holdout probe.
- Whether it still forwards after it forwarded a completion: `any_wrap_value_after_completion`.
- What it does with a second subscription: `any_wrap_second_subscription`.

`AnySubscriber` made of closures
- The demand `receive(_:)` returns without a value closure: with no closure at all
  `any_closure_no_value_closure_demand`; with the two other closures, where a value might run
  the completion closure, `any_closure_no_value_closure_demand_with_others` and a holdout
  probe.
- Whether it requests from or cancels a subscription without a subscription closure: with no
  closure at all `any_closure_no_subscription_closure`; with the two other closures, where the
  subscription might run the value closure, `any_closure_no_subscription_closure_with_others`
  and a holdout probe.
- Its `combineIdentifier`: of two such subscribers `any_closure_identifier_distinct` and a
  holdout probe; of a copy `any_closure_identifier_copy`.
- Its `description` `any_closure_description` and a holdout probe, its `customMirror`
  `any_closure_mirror`, its `playgroundDescription` `any_closure_playground_description`.
- Whether the closures still run after a completion: `any_closure_value_after_completion` and a
  holdout probe.
- What it does with a second subscription: `any_closure_second_subscription` and a holdout
  probe.

`Subscriptions.empty`
- Whether every read gives the same object: `empty_same_object` and a holdout probe.
- Whether its identifier is the one made of that object:
  `empty_identifier_is_object_identifier`.

## Ended the process

Source: [Oracle], the first run of 2026-11-25 (E1 to E8) and the run of 2026-12-06 of the
probes of N1 to N9 (E9 to E17). Each of these public probes ended the oracle host's process in
every one of its runs, so none of them has a golden. The fault was not in the probes' own code:
each made the one call below and would have recorded the `max` of the result and whether the
result equals `unlimited` (the probes of `max(_:)` also its `description`). The probes were
removed. Of the failure nothing is recorded but that the process ended inside the call
(RULEBOOK R64, R66).

Every case but E9 and E10 is one call of an operator of `Subscribers.Demand`. The receiver is
the left operand; a demand has no state but its count, so "receiver and state" is that value.
E9 and E10 are calls of the static method `max(_:)`, which has no receiver; the operand is its
count.

| Case | Call | Receiver | Operand |
|---|---|---|---|
| E1 | `-(_:_:)` of two demands | `max(2)` | `max(5)` |
| E2 | `-(_:_:)` of two demands | `none` | `max(1)` |
| E3 | `-=(_:_:)` of two demands | a variable holding `max(2)` | `max(5)` |
| E4 | `-(_:_:)` of a demand and an integer | `max(2)` | `5` |
| E5 | `-(_:_:)` of a demand and an integer | `none` | `1` |
| E6 | `-=(_:_:)` of a demand and an integer | a variable holding `max(2)` | `5` |
| E7 | `+(_:_:)` of a demand and an integer | `max(1)` | `-3` |
| E8 | `*(_:_:)` of a demand and an integer | `max(3)` | `-1` |
| E9 | `max(_:)` | none | `-1` |
| E10 | `max(_:)` | none | `Int.min` |
| E11 | `+=(_:_:)` of a demand and an integer | a variable holding `max(1)` | `-3` |
| E12 | `+=(_:_:)` of a demand and an integer | a variable holding `none` | `-1` |
| E13 | `*=(_:_:)` of a demand and an integer | a variable holding `max(3)` | `-1` |
| E14 | `*=(_:_:)` of a demand and an integer | a variable holding `max(2)` | `-4` |
| E15 | `*(_:_:)` of a demand and an integer | `max(Int.max)` | `-1` |
| E16 | `*(_:_:)` of a demand and an integer | `max(1)` | `Int.min` |
| E17 | `*(_:_:)` of a demand and an integer | `max(Int.max / 2 + 1)` | `-2` |

The eight operator forms of the table are called "the recorded forms" below. For a finite
receiver with the count `n`, the exact result `v` of a recorded form is the number computed
over all the integers, without wrapping: `n - m` for a finite demand operand with the count
`m`, `n - k` and `n + k` for an integer operand `k`, and `n * k` for the factor `k`.

- Precondition P. A call of a recorded form with a finite receiver requires that `v` is not
  below zero. The process ends when the receiver is finite and `v` is below zero and, for
  `*(_:_:)` and `*=(_:_:)`, `v` is not below `Int.min`.
- Every operator case of the table fails P's requirement in that way: `v` is -3, -1, -3, -3,
  -1, -3, -2, -3 for E1 to E8, -2, -1, -3, -8 for E11 to E14, and `-Int.max`, `Int.min`, and
  `Int.min` for E15 to E17.
- Precondition Q. `max(_:)` requires a count that is not negative; the process ends for a
  negative count. [Dem] states this precondition, and E9 and E10 meet it; the golden of
  `max(0)` (`demand_max_zero`) and that of `max(Int.max)` contradict nothing.
- No golden contradicts P: in every golden of a recorded form with a finite receiver `v` is zero
  or more, and a `v` of exactly zero is recorded as `max(0)`.
- The pages do not state P; they state the opposite or nothing (RULEBOOK R2 decides for the
  simulator). The pages of `-` and `-=` of two demands and of `-=` of an integer say such a
  result becomes `max(0)`; the page of `-` of an integer says a negative demand is possible;
  the pages of `+` of an integer and of `*` say nothing of a result below zero [Dem].
- The limit "not below `Int.min`" for `*(_:_:)` and `*=(_:_:)` is there because the page of
  `*` gives a product that overflows as `unlimited`. E15 to E17 have products from `-Int.max`
  down to exactly `Int.min` and ended the process; the products below `Int.min` of N5
  (`demand_times_int_int_max_by_negative_two`, `demand_times_int_two_by_int_min`,
  `demand_times_int_int_max_by_int_min`, `demand_times_assign_int_int_max_by_negative_two`)
  have goldens, and the golden is the behavior. For the three other kinds of `v` the limit says nothing: `n - m`, `n - k`,
  and `n + k` of a count that is zero or more can be below `Int.min` in no case.
- Nashi ends the process where P or Q says so and nowhere else on the strength of these cases.
  The run of 2026-12-06 widened P by the forms `+=(_:_:)` and `*=(_:_:)` of an integer (N1, N2,
  E11 to E14), stated as generally as before and not by the inputs, and added Q (N6). P does
  not cover, and the goldens decide instead: `*` and `*=` of the receiver `max(0)` by a
  negative factor, where `v` is zero (N3); `*` and `*=` of the receiver `unlimited` by a
  negative factor (N4); a product below `Int.min` (N5); decoding (N7, N8); subtracting a
  negative integer past `Int.max` (N9). `+` and `+=` of two demands add two counts that are
  zero or more and cannot fail P's requirement.

### Cases that bound the recorded calls

Each case is public, holds P's requirement, and stands one step from a recorded case: the same
receiver with the nearest operand that leaves zero, the same operand with the receiver in its
other state, or the operand with its sign turned. Each is one call, the last statement before
the recording, and records the `max` of the result and whether the result equals `unlimited`.
Each case has a public probe. The expected values below followed from the pages and from P;
the goldens of the run of 2026-12-06 agree with every one of them.

- B1. `-` of two demands, `v` of zero: `max(2) - max(2)` and `none - none`. Expected `max(0)`.
- B2. `-` of two demands, the other state of the operand: `max(2) - unlimited` and
  `none - unlimited`. Expected `max(0)`, as the page says.
- B3. `-` of two demands, the other state of the receiver: `unlimited - max(5)`. Expected
  `unlimited`.
- B4. `-=` of two demands: the inputs of B1 to B3 with the receiver in a variable; the variable
  is recorded after the assignment.
- B5. `-` of an integer, `v` of zero: `max(2) - 2` and `none - 0`. Expected `max(0)`.
- B6. `-` of an integer, the sign turned: `max(2) - (-5)` and `none - (-1)`. Expected `max(7)`
  and `max(1)`.
- B7. `-` of an integer, the other state of the receiver: `unlimited - 5`. Expected
  `unlimited`.
- B8. `-=` of an integer: the inputs of B5 to B7 with the receiver in a variable.
- B9. `+` of an integer, `v` of zero: `max(1) + (-1)` and `max(3) + (-3)`. Expected `max(0)`.
- B10. `+` of an integer, `v` of one, the smallest result that is not zero: `max(3) + (-2)`.
  Expected `max(1)`.
- B11. `+` of an integer, the other state of the receiver: `unlimited + (-3)`. Expected
  `unlimited`.
- B12. `*`, the nearest factors that are not negative: `max(3) * 0` and `max(3) * 1`. Expected
  `max(0)` and `max(3)`.
- B13. `*`, the receiver `none` with a factor that is not negative: `none * 0` and `none * 5`.
  Expected `max(0)`.
- B14. `max(_:)`, the smallest count that is not negative, beside E9 and E10: `max(0)`,
  recording also its `description`. Expected `max(0)`.
- B15. `+=` of an integer, beside E11 and E12: a variable holding `max(1)` with `+= -1`, `v` of
  zero; a variable holding `none` with `+= 0`; a variable holding `unlimited` with `+= -3`, the
  other state of the receiver. Expected `max(0)`, `max(0)`, and `unlimited`.
- B16. `*=` of an integer, beside E13 and E14: a variable holding `max(3)` with `*= 1`, the
  nearest factor above zero (`*= 0` has its golden); a variable holding `max(2)` with `*= 4`,
  the sign turned. Expected `max(3)` and `max(8)`. The receivers `none` and `unlimited` with
  `*= -1` are probes of N3 and N4.
- B17. `*`, beside E15: `max(Int.max) * 1`, the sign turned. Expected `max(Int.max)`.
- B18. `*`, beside E17: `max(Int.max / 2 + 2) * (-2)`, the product one step below `Int.min`.
  Expected `unlimited`, as for the products below `Int.min` of N5. Beside E16 stand
  `none * Int.min` (N3) and `max(2) * Int.min` (N5), which have goldens.

Every item of N1 to N9 has been run once; each is answered by a golden or by a case of the
table above.

## Not probed

These stay open; for each the implementation takes the behavior the documentation permits that
assumes the least (RULEBOOK R62):

- The message a failure under "Ended the process" prints, which no public API returns.
- The `debugDescription` and the coding path of the error a failed decoding of a demand
  throws. Inputs that would settle it: the texts of N7 and N8 that throw, recording
  `context.debugDescription` and `context.codingPath.count`.
- The text `String(describing:)` gives for `Subscriptions.empty`: its type is not public.
- Thread safety of any member; every probe runs on one thread.

## Probes

525 probes: 413 public and 112 holdout (21.3%).

- 74 compile probes, `compile_*`, all public, since `api-docs` names them under
  `compileProbe` (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value
  of the documented type, or uses it from a local generic function with the documented
  constraints, and calls nothing of Combine, so it does not reach an unimplemented body; it
  records one value because a probe that records nothing stops the run. The conformances of a
  type and the members they require share one compile probe, except `BitwiseCopyable` of
  `Demand` and `==` of two demands, which have their own. Two compile probes belong to no
  entry: `compile_Subscription_struct_conformance` and
  `compile_Completion_plain_failure_sendable` settle the two items above.
- 339 public behavior probes. Every operator of `Demand` has a probe of finite counts, one of
  `unlimited`, one at zero or at the largest count, and one that uses it with a collection or
  in a longer expression. `Publisher`, `Subscriber`, `Subscription`, and `Cancellable` have no
  behavior of their own beyond `subscribe(_:)`, `receive()`, and the identifier of a class, so
  their probes drive a publisher, subscribers, and subscriptions written in the probe
  (`flow_*`, `subscription_*`, `cancellable_*`); those record what the hand-written types saw,
  which depends on Combine through `subscribe(_:)`, the demand operators, `AnySubscriber`, and
  the default identifier.
- Every holdout probe is a sibling of one public probe: the same statements with other inputs
  of the same kind (other counts, another element or failure type, another number of calls),
  the same record keys, and a header that names that public probe. No public probe is named
  by two holdout probes. No behavior is observed by the holdout alone; the holdout has a
  sibling for 26 of the public probes that settle an Unspecified item and for 11 of the probes
  of the cases B1 to B18, as the lists say item by item, and for 75 other public probes.
- Types a probe needs (a logging subscriber, a logging subscription, a counting publisher, an
  error) are declared inside the probe function, because all probes are compiled into one
  module. A demand is recorded as its `max` and whether it equals `unlimited`. Hash values and
  identifier texts are never recorded, only whether two of them are equal. JSON is encoded
  with `.sortedKeys` inside an array.
- No probe depends on the locale, the time zone, the clock, the run loop, or the file system.

Probes added on 2026-12-06 for N1 to N9 and B1 to B13, 58 public and 16 holdout; the oracle
ran them the same day, and the 9 public and 2 holdout probes that ended the process were
removed, so 49 public and 14 holdout remain. Each makes one call as its last statement before the recording. An operator
probe records the result's `max` and whether it equals `unlimited`; a probe of `max(_:)` adds
its `description`; a decoding probe records whether the call threw and, if it did, whether the
error is a `DecodingError` and its case, and if not, the decoded `max` values, their equality
with `unlimited`, and the JSON text they encode to again.

- N1 and N2: their four probes ended the process and were removed (E11 to E14); B15 and B16
  bound them.
- N3: `demand_times_int_none_by_negative_one`, `demand_times_int_none_by_negative_five` and a
  holdout probe, `demand_times_int_none_by_int_min`,
  `demand_times_assign_int_none_by_negative_one`.
- N4: `demand_times_int_unlimited_by_negative_one` and a holdout probe,
  `demand_times_int_unlimited_by_int_min`, `demand_times_assign_int_unlimited_by_negative_one`.
- N5: `demand_times_int_int_max_by_negative_two`, `demand_times_int_two_by_int_min`,
  `demand_times_int_int_max_by_int_min`, `demand_times_assign_int_int_max_by_negative_two`;
  the three probes of the products that fit ended the process and were removed (E15 to E17).
- N6: its two probes ended the process and were removed (E9, E10); B14 bounds them.
- N7: `demand_decode_json_negative_one`, `demand_decode_json_negative_five` and a holdout
  probe, `demand_decode_json_int_min`.
- N8: `demand_decode_json_int_max`, `demand_decode_json_int_max_plus_one`,
  `demand_decode_json_int_max_plus_two`, `demand_decode_json_uint64_max`,
  `demand_decode_json_uint64_max_plus_one`, `demand_decode_json_fraction`,
  `demand_decode_json_fraction_whole` and a holdout probe.
- N9: `demand_minus_int_negative_past_int_max`, `demand_minus_int_int_min_from_one` and a
  holdout probe, `demand_minus_assign_int_negative_past_int_max`.
- B1: `demand_minus_demand_equal_two` and a holdout probe, `demand_minus_demand_none_none`.
- B2: `demand_minus_demand_unlimited_right_from_two`; `none - unlimited` is
  `demand_minus_demand_unlimited_right_from_none`, which has its golden.
- B3: `demand_minus_demand_unlimited_left_five` and a holdout probe.
- B4: `demand_minus_assign_demand_equal_two` and a holdout probe,
  `demand_minus_assign_demand_none_none`, `demand_minus_assign_demand_unlimited_right_from_two`,
  `demand_minus_assign_demand_unlimited_right_from_none`,
  `demand_minus_assign_demand_unlimited_left_five`.
- B5: `demand_minus_int_equal_two` and a holdout probe, `demand_minus_int_none_zero`.
- B6: `demand_minus_int_negative_from_two` and a holdout probe,
  `demand_minus_int_negative_from_none`.
- B7: `demand_minus_int_unlimited_five`.
- B8: `demand_minus_assign_int_equal_two`, `demand_minus_assign_int_none_zero`,
  `demand_minus_assign_int_negative_from_two` and a holdout probe,
  `demand_minus_assign_int_negative_from_none`, `demand_minus_assign_int_unlimited_five`.
- B9: `demand_plus_int_to_zero_from_one` and a holdout probe,
  `demand_plus_int_to_zero_from_three`.
- B10: `demand_plus_int_to_one`.
- B11: `demand_plus_int_unlimited_negative_three` and a holdout probe.
- B12: `demand_times_int_three_by_one` and a holdout probe; `max(3) * 0` is
  `demand_times_int_by_zero`, which has its golden.
- B13: `demand_times_int_none_by_zero`; `none * 5` is `demand_times_int_zero_demand`, which
  has its golden.
- B14: `demand_max_zero_description` and a holdout probe.
- B15: `demand_plus_assign_int_to_zero_from_one` and a holdout probe,
  `demand_plus_assign_int_none_zero`, `demand_plus_assign_int_unlimited_negative_three`.
- B16: `demand_times_assign_int_three_by_one`, `demand_times_assign_int_two_by_four`.
- B17: `demand_times_int_int_max_by_one`.
- B18: `demand_times_int_above_half_by_negative_two`.

Probes added on 2026-12-06 after the run of N1 to N9 for B14 to B18: 8 public and 2 holdout,
none of which has a golden yet.

`tools/conform --filter Combine/Protocols --holdout --no-write` built and ran the probes on
Linux against these declarations on 2026-11-25, after the oracle runs. Every source compiles
and ends, and none is `NO_GOLDEN`. Of the 355 public probes it ran 82 passed and 273 reached an
unimplemented body: the 82 are the 74 compile probes and 8 probes that use only the protocols
`Cancellable` and `Subscription` or the cases of `Completion`, which have no body to reach.
Until the area is implemented the public pass rate is therefore above the holdout's, which
has no compile probe. `identifier_init_unique_several` was added after that run.

## Declarations

`Sources/Combine/` declares every entry of the area, one file per type, and implements each
one by the behavior above and the goldens; `make conform FILTER=Combine/Protocols` gave 356 of
356 public probes PASS on 2026-11-25. Choices that no page or probe settles follow; the first
two were brought up to date after the run of 2026-12-06 of N3 to N9 (RULEBOOK R63), when
`make conform FILTER=Combine/Protocols` gave 413 of 413 public probes PASS:

- A demand holds its count as an unsigned integer, with `unlimited` one above `Int.max`, which
  is the number the oracle encoded for it. Decoding reads an unsigned integer and takes any
  value above `Int.max` as `unlimited` (N8); what an unsigned integer cannot hold throws as
  decoding `UInt` does, `DecodingError.dataCorrupted` for the inputs of N7 and N8.
- `*` checks overflow before the sign: a product that overflows is `unlimited`, as [Dem] says,
  whatever the sign of the factor (N5); a product below zero that does not overflow ends the
  process (P); `max(0)` gives `max(0)` (N3) and `unlimited` gives `unlimited` (N4).
- `-` and `-=` of an integer give `max(0)` when the difference overflows above `Int.max` (N9),
  and otherwise end the process under P when it is below zero.
- An identifier made by `init()` takes the next value of a process-wide atomic counter.
  `Subscriptions.empty` is a structure whose values share one such identifier, because the
  oracle saw two reads give different objects and equal identifiers, neither the identifier of
  the object.
