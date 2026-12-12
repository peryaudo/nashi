<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Buffering

Spec memo for the operator the `Publisher` page groups under "Buffering elements"
(`buffer(size:prefetch:whenFull:)`, with `Publishers.Buffer`, `Publishers.PrefetchStrategy`, and
`Publishers.BufferingStrategy`), for the two operators it groups under "Encoding and decoding"
(`encode(encoder:)` and `decode(type:decoder:)`, with `Publishers.Encode` and
`Publishers.Decode`), and for the two protocols those operators take their coders through
(`TopLevelEncoder`, `TopLevelDecoder`) (PROMPT.md §7.6 step 2). Every statement under "Documented
behavior" is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks what
the pages do not say; each such item states the inputs that make the open answers differ and the
value that tells them apart. The oracle has run the public probes of this area; what their goldens
answered is under "Answers from the oracle", each answer with the probe whose golden shows it. One
statement under "Documented behavior" is contradicted by the simulator, and its line says so (the
requests of `byRequest`). The calls that ended the oracle host's process are under "Ended the
process", each with its precondition (R64); the items B50 to B65 were added on 2026-12-06 to bound
those calls and to settle what the first run left under "Not probed"; the oracle ran their probes
on 2026-12-06, and the sends of B52 to B54 and the subscription of B62 with `removeDuplicates`
ended the process (E1 and E2), so that those items have bounding probes and no probe of the
fatal call. The items B66 to B68 were added later on 2026-12-06 for three entries of "Not
probed" that no probe reached; the oracle ran the probes of B66 to B68, whose answers are under
"Answers from the oracle", and the send of its state (a),
behind a waiting finish, ended the process (E1), so that state has a bounding probe (B50) and no
probe of the fatal call.

The coders of this area are types of the probe (`BACKLOG.md`): the conformances of Foundation's
`JSONEncoder`, `JSONDecoder`, `PropertyListEncoder`, and `PropertyListDecoder` to the two
protocols are not part of it, and nothing under "Unspecified" uses them.

## Sources

Fetched 2026-11-29, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the topic groups "Buffering elements", which lists the operator and the two strategy enumerations, and "Encoding and decoding", which lists the two operators) |
| [Publishers] | https://developer.apple.com/documentation/combine/publishers (the topic groups "Buffering elements" and "Encoding and decoding") |
| [buffer] | https://developer.apple.com/documentation/combine/publisher/buffer(size:prefetch:whenfull:) |
| [BU] | https://developer.apple.com/documentation/combine/publishers/buffer |
| [BUinit] | https://developer.apple.com/documentation/combine/publishers/buffer/init(upstream:size:prefetch:whenfull:) |
| [BUmembers] | the pages `output`, `failure`, `upstream`, `size`, `prefetch`, `whenfull` under https://developer.apple.com/documentation/combine/publishers/buffer/ |
| [PS] | https://developer.apple.com/documentation/combine/publishers/prefetchstrategy |
| [keepFull] | https://developer.apple.com/documentation/combine/publishers/prefetchstrategy/keepfull |
| [byRequest] | https://developer.apple.com/documentation/combine/publishers/prefetchstrategy/byrequest |
| [BS] | https://developer.apple.com/documentation/combine/publishers/bufferingstrategy |
| [BScases] | the pages `dropnewest`, `dropoldest`, `customerror(_:)` under https://developer.apple.com/documentation/combine/publishers/bufferingstrategy/ |
| [encode] | https://developer.apple.com/documentation/combine/publisher/encode(encoder:) |
| [EN] | https://developer.apple.com/documentation/combine/publishers/encode |
| [ENinit] | https://developer.apple.com/documentation/combine/publishers/encode/init(upstream:encoder:) |
| [ENmembers] | the pages `output`, `failure`, `upstream` under https://developer.apple.com/documentation/combine/publishers/encode/ |
| [decode] | https://developer.apple.com/documentation/combine/publisher/decode(type:decoder:) |
| [DE] | https://developer.apple.com/documentation/combine/publishers/decode |
| [DEinit] | https://developer.apple.com/documentation/combine/publishers/decode/init(upstream:decoder:) |
| [DEmembers] | the pages `failure`, `upstream` under https://developer.apple.com/documentation/combine/publishers/decode/ |
| [TLE] | https://developer.apple.com/documentation/combine/toplevelencoder and, under it, `output` and `encode(_:)` |
| [TLD] | https://developer.apple.com/documentation/combine/topleveldecoder and, under it, `input` and `decode(_:from:)` |
| [article] | https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers (the section on back pressure, which names `buffer`) |
| [JSON] | https://developer.apple.com/documentation/foundation/jsonencoder and https://developer.apple.com/documentation/foundation/jsondecoder (read only for the list "Conforms To") |

Requests that answered 404, so that no page exists for the name: `receive(subscriber:)` under each
of `publishers/buffer`, `publishers/encode`, and `publishers/decode`; `encoder` under
`publishers/encode`; `decoder` and `output` under `publishers/decode`; `==(_:_:)`, `!=(_:_:)`,
`hash(into:)`, and `hashvalue` under `publishers/prefetchstrategy`.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Subscribers.Demand` (its
`description`, and that `max(_:)` with a negative count is a fatal error by its page),
`Subscribers.Completion`, and `CombineIdentifier` rest on `docs/spec/Combine/Protocols.md`; about
`sink`, `AnyCancellable`, `Just`, `Empty`, and `Fail` on `docs/spec/Combine/Sink.md`; about
subjects and `eraseToAnyPublisher()` on `docs/spec/Combine/Subjects.md`; about sequence
publishers on `docs/spec/Combine/Sequence.md`; about `map`, `tryMap`, and `mapError` on
`docs/spec/Combine/Mapping.md`; about `catch` and `replaceError` on
`docs/spec/Combine/ErrorHandling.md` and `docs/spec/Combine/Filtering.md`; about `collect` on
`docs/spec/Combine/Reducing.md`; about `flatMap` on `docs/spec/Combine/Flattening.md`. What
earlier oracle runs recorded of calls that end the process (a request for no elements, an element
before the subscription or beyond the demand, a second subscription to one subscriber) is in the
sections "Ended the process" and "Not probed" of those memos; the items below that come near such
a call say so.

Read again on 2026-12-06 for the section "Ended the process": the page `dropoldest` of [BScases],
which says of the case only that the oldest element in the buffer is discarded when the buffer is
full, and nothing of a buffer that holds no element. The records of oracle runs used there: the
first oracle run of this area (2026-11-29; the commit 7819dd85 removed the probe whose call ended
the process) and the fuzz runs of the seeds 0 to 39999 as `fuzz/Combine/README.md` records them
under "A failure before the subscription" (the cases s14256, s8200, s949, and s37339). What
`removeDuplicates` and its four siblings do with a completion before their subscription is E1 of
"Ended the process" in `docs/spec/Combine/Filtering.md`.

`Encodable`, `Decodable`, `Equatable`, `Hashable`, and `Error` are protocols of the Swift standard
library, which the official toolchain supplies. Nothing of them is declared by this area.

## Scope

- In: the 43 entries `api-docs/Combine.json` lists under the area `Combine/Buffering`: 3 methods
  of `Publisher`; 3 structures with their 3 conformances to `Publisher`, 5 type aliases, 3
  initializers, 6 properties, and 3 methods (`receive(subscriber:)` of each structure); 2
  enumerations with 5 cases, the 2 conformances of `PrefetchStrategy`, and its `==` and
  `hash(into:)`; 2 protocols with 2 associated types and 2 methods.
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: the conformances of Foundation's coders to `TopLevelEncoder` and `TopLevelDecoder`, which
  [JSON] lists on Foundation's pages (see "Decisions taken from the pages"); `Data`, `Date`, and
  the JSON text the examples of [encode] and [decode] show; `Encodable`, `Decodable`, `Encoder`,
  and `Decoder` of the standard library, which are used only as inputs; events delivered from more
  than one thread.

### The declarations

`Publishers.Buffer` [BU] is a structure with one generic parameter, `Upstream`, which is a
`Publisher`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output`, `Failure` | type aliases for `Upstream.Output` and `Upstream.Failure` | [BUmembers] |
| `init(upstream:size:prefetch:whenFull:)` | `upstream` of type `Upstream`; `size`, an `Int`; `prefetch`, a `Publishers.PrefetchStrategy`; `whenFull`, a `Publishers.BufferingStrategy` over the structure's `Failure`; no parameter has a default | [BUinit] |
| `upstream` | a `let` of type `Upstream` | [BUmembers] |
| `size` | a `let` of type `Int` | [BUmembers] |
| `prefetch` | a `let` of type `Publishers.PrefetchStrategy` | [BUmembers] |
| `whenFull` | a `let` of type `Publishers.BufferingStrategy` over the structure's `Failure` | [BUmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `Upstream.Output` and whose `Failure` is `Upstream.Failure` | [BU] ("Conforms To") |

`Publishers.PrefetchStrategy` [PS] is an enumeration without generic parameters. Its page lists
`Equatable` and `Hashable` under "Conforms To" and two cases without payload, `byRequest` and
`keepFull`. The page shows no `@frozen` attribute and lists no other member.

`Publishers.BufferingStrategy` [BS] is an enumeration with one generic parameter, `Failure`, which
is an `Error`. Its page lists no conformance. It has three cases [BScases]: `dropNewest` and
`dropOldest` without payload, and `customError`, whose payload is one unlabeled closure without
parameters that returns a `Failure`. The page shows no `@frozen` attribute.

`Publishers.Encode` [EN] is a structure with two generic parameters, `Upstream`, a `Publisher`
whose `Output` is `Encodable`, and `Coder`, a `TopLevelEncoder`. The only protocol its page lists
under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output` | type alias for `Coder.Output` | [ENmembers] |
| `Failure` | type alias for `Error` | [ENmembers] |
| `init(upstream:encoder:)` | `upstream` of type `Upstream`, `encoder` of type `Coder` | [ENinit] |
| `upstream` | a `let` of type `Upstream` | [ENmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `Coder.Output` and whose `Failure` is `any Error` | [EN] ("Conforms To") |

`Publishers.Decode` [DE] is a structure with three generic parameters: `Upstream`, a `Publisher`;
`Output`, which is `Decodable`; and `Coder`, a `TopLevelDecoder` whose `Input` is
`Upstream.Output`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output` | the generic parameter itself; no type alias and no page | [DE] |
| `Failure` | type alias for `Error` | [DEmembers] |
| `init(upstream:decoder:)` | `upstream` of type `Upstream`, `decoder` of type `Coder`; no parameter names the type to decode | [DEinit] |
| `upstream` | a `let` of type `Upstream` | [DEmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `Output` and whose `Failure` is `any Error` | [DE] ("Conforms To") |

The two protocols [TLE] [TLD]; neither page lists an inherited protocol, a primary associated
type, or a conforming type:

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `TopLevelEncoder.Output` | an associated type without a constraint; required | [TLE] |
| `TopLevelEncoder.encode(_:)` | generic over `T`, an `Encodable`; one unlabeled parameter with the inner name `value` of type `T`; throws; returns `Self.Output`; required | [TLE] |
| `TopLevelDecoder.Input` | an associated type without a constraint; required | [TLD] |
| `TopLevelDecoder.decode(_:from:)` | generic over `T`, a `Decodable`; an unlabeled parameter with the inner name `type` of type `T.Type`, then a parameter with the label `from` and no inner name, of type `Self.Input`; throws; returns `T`; required | [TLD] |

The three methods of `Publisher`:

| Method | Declaration as the page shows it | Source |
|---|---|---|
| `buffer(size:prefetch:whenFull:)` | `size`, an `Int`; `prefetch`, a `Publishers.PrefetchStrategy`; `whenFull`, a `Publishers.BufferingStrategy<Self.Failure>`; no defaults; returns `Publishers.Buffer<Self>` | [buffer] |
| `encode(encoder:)` | generic over `Coder`, a `TopLevelEncoder`; `encoder` of type `Coder`; returns `Publishers.Encode<Self, Coder>`; the page marks the method as available when `Output` conforms to `Encodable` | [encode] |
| `decode(type:decoder:)` | generic over `Item`, a `Decodable`, and `Coder`, a `TopLevelDecoder` whose `Input` is `Self.Output`; `type` of type `Item.Type` and `decoder` of type `Coder`; returns `Publishers.Decode<Self, Item, Coder>` | [decode] |

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `receive(subscriber:)` of the three structures has no page; the entries cite the requirement of
  `Publisher`, with a `where` clause written from each structure's `Output` and `Failure`.
- `Publishers.Encode` and `Publishers.Decode` have no page for a property that holds the coder
  (`encoder` and `decoder` answered 404), so no such property is public: the structures keep the
  coder in storage that is not public, and `upstream` is their only public property.
- `Publishers.Decode` has no entry for `Output`: it is the generic parameter. The topic group of
  [DE] that names supporting types links, beside `Failure`, to the page of the unrelated structure
  `Publishers.Output`; that is taken for a wrong link of the page, not for a member.
- `encode(encoder:)` is declared in an extension of `Publisher` constrained to an `Encodable`
  `Output`, from the availability note of [encode]; the entry carries the constraint under
  `where`.
- `PrefetchStrategy` gets entries for `==(_:_:)` and `hash(into:)` as requirements of `Equatable`
  and `Hashable`, citing the standard library's pages, as `Subscribers.Demand` has them; as there,
  `hashValue` and `!=` get no entry. The compiler synthesizes both members.
- Neither enumeration is declared `@frozen` and neither is given a conformance its page does not
  list (`BufferingStrategy` none at all; no `Sendable` anywhere).
- The cases of `PrefetchStrategy` are declared in the order its page lists them (`byRequest`,
  `keepFull`), those of `BufferingStrategy` in the order of [BS]. No page states an order of
  declaration, and nothing documented depends on one.
- The second parameter of `TopLevelDecoder.decode(_:from:)` is declared with the label `from` and
  no inner name, as [TLD] shows it.
- The conformances of `JSONEncoder` and `PropertyListEncoder` to `TopLevelEncoder`, and of
  `JSONDecoder` and `PropertyListDecoder` to `TopLevelDecoder`, are listed on Foundation's pages
  ([JSON]) and are extensions of Foundation's classes. They get no entry in
  `api-docs/Combine.json` and no declaration here; they need an area of their own once it is
  decided which module declares them (`Combine/FoundationIntegration` in `BACKLOG.md` is the
  nearest, and its line does not name them yet).
- Declared in `Sources/Combine/PublishersBuffer.swift` (the two enumerations, `Buffer`, and the
  operator), `PublishersEncode.swift`, `PublishersDecode.swift`, `TopLevelEncoder.swift`, and
  `TopLevelDecoder.swift`. The declarations were written with the body
  `nashiUnimplemented("<Type.member>")` for every initializer and method of a structure and every
  operator, and have been implemented since (cycle 37).

## Documented behavior

### buffer and Publishers.Buffer

- The operator stores elements it receives from the upstream, up to `size` of them, and publishes
  them again to the downstream subscriber, in the way the prefetch strategy and the buffering
  strategy say [buffer] [BU].
- `size` is the largest number of elements stored; `prefetch` is how the buffer is filled at the
  start; `whenFull` is what is done once the buffer is full [buffer] [BUinit] [BUmembers].
- When the upstream finishes before the buffer holds `size` elements, the stored elements are
  published to the downstream before the completion [buffer].
- `keepFull`: when the subscriber first connects, the buffer asks the upstream for a number of
  elements equal to its size; after that it goes on asking, so as to try to keep the buffer full
  [keepFull].
- `byRequest`: nothing is fetched ahead; requests are made on demand, and the strategy only
  passes the downstream's requests on to the upstream [byRequest]. The simulator contradicts this:
  the buffer asks the upstream for `unlimited` when the subscription arrives and passes none of the
  downstream's requests on (`buffer_by_request_initial_request`, `buffer_requests_empty_by_request`);
  the implementation does what the simulator does (PROMPT.md §3).
- `dropNewest`: with the buffer full, the element that has just arrived is discarded [BScases].
- `dropOldest`: with the buffer full, the oldest element in the buffer is discarded [BScases].
- `customError`: with the buffer full, the closure is run to supply an error [BScases]. [article]
  puts it as the buffer throwing an error when it is full, as the alternative to dropping
  elements.
- [article] names `buffer` as an operator that applies back pressure without a subscriber of
  one's own: it holds a fixed number of items of the upstream.
- The output and failure types are the upstream's [BUmembers].
- No page has an example of `buffer`, and none shows a sequence of events.

### encode and Publishers.Encode

- The operator encodes each element of the upstream with the given encoder and publishes what the
  encoder produced [encode] [EN]. The published type is the encoder's `Output`, and the failure
  type is `Error` [ENmembers].
- When an encoding fails, the stream ends and the error is handed to the downstream subscriber
  [encode].
- The example of [encode] encodes one structure sent through a passthrough subject with a
  `JSONEncoder` and prints, in a sink, the bytes as text; it shows one element in and one element
  out, and no completion.
- Oddities of the pages, recorded so that they are not taken for facts: the discussion of [encode]
  names decoders where it means encoders, and the summary and the parameter text of [ENinit] speak
  of decoding; the `upstream` pages of [ENmembers] and [DEmembers] have no summary.

### decode and Publishers.Decode

- The operator decodes each element of the upstream with the given decoder, into the type given
  as `type`, and publishes the decoded value [decode] [DE]. The failure type is `Error`
  [DEmembers].
- When a decoding fails (the page names missing or malformed data), the stream ends and the error
  is handed to the downstream subscriber [decode].
- The example of [decode] decodes one JSON text sent through a passthrough subject with a
  `JSONDecoder` into a structure and prints it in a sink: one element in, one element out, no
  completion. The line the example's comment says is printed does not have the form of the
  `print` call in the same example; it is not taken for a fact.

### TopLevelEncoder and TopLevelDecoder

- `TopLevelEncoder` is a type that can encode: `Output` is what it produces, and `encode(_:)`
  encodes one instance of an `Encodable` type and may throw [TLE].
- `TopLevelDecoder` is a type that can decode: `Input` is what it accepts, and `decode(_:from:)`
  decodes an instance of the type it is given from one input and may throw [TLD].
- Both members of each protocol are requirements; the pages list no default implementation.

## Means of observation

Everything runs on the thread of the probe; no time passes, and nothing of Dispatch, Foundation,
or the network is used. The terms are those of `docs/spec/Combine/Debugging.md`, restated here so
that this memo can be read alone.

- "The manual upstream": a publisher of the probe, a class, that logs every
  `receive(subscriber:)` it gets and keeps each subscriber without handing it anything; when the
  probe tells it to, it hands a kept subscriber a "link"; the probe calls a kept subscriber's
  three methods directly, whatever was requested, and records what `receive(_:)` returns (as the
  `description` of the `Subscribers.Demand`). Its output is `Int` and its failure "the error"
  unless stated.
- "The link": a subscription of the probe, a class, that logs `request(_:)` (with the
  `description` of the demand) and `cancel()` and does nothing else. It is
  `CustomStringConvertible` with the description `LINK` (a second link of one probe: `LINK2`).
- "The answering link": a link that, inside its first `request(_:)` and after logging it, calls
  one method of the inner once, as the item says: `receive(_:)` with an element (the entry
  `link.answer value 7`, and the returned demand recorded), or `receive(completion:)` with a
  finish (`link.answer finished`) or with a failure of `first` (`link.answer failure first`). It
  does nothing in later requests but log them. The manual upstream hands it over as it hands over
  the link.
- "The downstream": a subscriber of the probe, a class, that logs its three methods, keeps the
  subscription, requests only when the probe tells it to, and returns from `receive(_:)` the
  demand the probe set (`.none` unless an item says otherwise). "With demand" means that it
  requests `.unlimited` inside `receive(subscription:)`; "without demand" that it requests nothing
  until the item says so. Where more than one downstream is attached, each has its own log and is
  recorded under its own key, and nothing recorded depends on which of them was served first
  (R65).
- "The shared log": one array of texts of the probe to which the manual upstream, the link, the
  downstream, the closure of `customError`, and the coders each append a short text when called
  (`up.receive`, `link.request max(2)`, `link.cancel`, `down.subscription`, `down.value 7`,
  `down.finished`, `down.failure first`, `closure`, `enc 7`, `dec 7`, and the like). An item that
  asks for "the order" records this array; "the link's log" and "the downstream's log" are its
  entries of that one object.
- "The error": an enumeration of the probe that conforms to `Error`, with the cases `first` and
  `second`. "The overflow error": the case `second`, returned by "the closure", a closure given to
  `customError` that appends `closure` to the shared log and counts its calls.
- "The coder error": a second enumeration of the probe that conforms to `Error`, with the cases
  `refused` and `other`, so that `as?` tells an error a coder threw from one the upstream sent.
  What is recorded of a failure the downstream of `encode` or `decode` received is which of the
  two enumerations it casts to and which case it is, as a text the probe writes.
- "The text encoder": a final class of the probe that conforms to `TopLevelEncoder` with the
  `Output` `String`. Its `encode(_:)` takes `String(describing:)` of the value as "the text",
  appends `enc <text>` to the shared log, counts the call, appends `String(describing: T.self)` to
  a list of the object, and returns the text between angle brackets (`<7>` for 7); when the text
  equals the object's `refuse` (a `String?` the probe sets), it throws the coder error `refused`
  instead of returning. Elements given to it are of types of the standard library (`Int`,
  `String`, `Int?`, `[Int]`), so that no recorded text holds the name of a module of the probe.
- "The text decoder": a final class of the probe that conforms to `TopLevelDecoder` with the
  `Input` `String`. Its `decode(_:from:)` appends `dec <input>` to the shared log, counts the
  call, and appends `String(describing: type)` to a list of the object; asked for `Int`, it
  returns the integer the input spells and throws the coder error `refused` when the input spells
  none; asked for `String`, it returns the input; asked for any other type, it throws the coder
  error `other`, unless an item gives it another rule.
- "The value coder": a structure of the probe with the same behavior as the text encoder (or the
  text decoder) whose counter and lists are in a box (a class) that all copies of the structure
  share.
- What is recorded of an object an operator subscribes to the manual upstream ("the inner") and
  of the subscription a downstream receives: whether it is an object (`type(of:) is AnyClass`),
  its `combineIdentifier` compared with those of the downstream and of the link, whether it is a
  `Subscription`, `CustomStringConvertible`, `CustomReflectable`, and
  `CustomPlaygroundDisplayConvertible` (`is`), `String(describing:)` of it, the playground
  description (as `String(describing:)` of it) where it has one, and the display style and the
  labels of the children of `Mirror(reflecting:)`.
- Lifetimes are observed with weak references and deinitialization flags of objects of the probe,
  read after the strong references the probe holds were dropped inside a nested scope.

Unless an item says otherwise: the upstream is one manual upstream; one downstream is attached
with `subscribe(_:)`, and the manual upstream then hands it the link; the elements sent are 7, 8,
9, and 10, in that order; the publisher under test, the manual upstream, the link, and every
downstream are held in variables until the end of the probe.

"Beyond the demand" marks an item in which the manual upstream sends the inner more elements than
the link was asked for. A call that came near an end of the process in another area (a request of
`.none`, a second subscription to one subscriber, an element before the subscription or beyond
the demand) and a call an item marks as possibly fatal is the last statement of a probe that
observes nothing else after it and that has recorded everything before it; such items say "last
step, alone" (R64). An item that needs elements beyond the demand to reach its state at all (an
overflow under `keepFull`) says so, and has beside it an item that reaches the nearest state
without them.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `p.buffer(size: 2, prefetch: .keepFull, whenFull: .dropNewest)` builds for a
  `Just<Int>` (failure `Never`) and for a `PassthroughSubject<Int, TheError>`; whether the result
  can be assigned to a variable of the type `Publishers.Buffer<Just<Int>>`; whether the operator
  can be assigned to a variable of the function type `(Int, Publishers.PrefetchStrategy,
  Publishers.BufferingStrategy<Never>) -> Publishers.Buffer<Just<Int>>`. The build decides;
  `api-docs` is corrected from a diagnostic (R28).
- K2. Whether `Publishers.Buffer<Just<Int>>.Output` is `Int` and `.Failure` is `Never`; whether
  `Publishers.Encode<Just<Int>, TextEncoder>.Output` is `String` and its `.Failure` is `any
  Error`; whether `Publishers.Decode<Just<String>, Int, TextDecoder>.Output` names `Int` (the
  generic parameter reached as a member) and its `.Failure` is `any Error`. A value of each
  assigned to a variable of the alias; the build decides.
- K3. Whether `Publishers.Buffer(upstream:size:prefetch:whenFull:)` builds with the four labels in
  that order, and whether the `whenFull` argument can be written `.customError { TheError.second
  }` for an upstream whose failure is the error.
- K4. Whether a `switch` over a `Publishers.PrefetchStrategy` with the two cases and no `default`
  builds, and one over a `Publishers.BufferingStrategy<TheError>` with the three cases, binding
  the closure of `customError`, and no `default`. The build decides (a warning is not a failure).
  The oracle's build rejected both switches: neither enumeration is frozen, so a switch must also
  handle unknown values. The two probes of K4 therefore add `@unknown default` and show that the
  listed cases (and the binding of the closure) build beside it.
- K5. Whether `Publishers.BufferingStrategy<Never>.customError` can be written (its closure can
  only be one that does not return, such as `{ fatalError() }`) and given to `buffer` over a
  `Just<Int>`; the closure is never called. The build decides.
- K6. Whether `Just(7).encode(encoder: textEncoder)` builds and has the type
  `Publishers.Encode<Just<Int>, TextEncoder>`; whether
  `Publishers.Encode(upstream:encoder:)` builds with the same two values.
- K7. Whether `Just("7").decode(type: Int.self, decoder: textDecoder)` builds and has the type
  `Publishers.Decode<Just<String>, Int, TextDecoder>`; whether
  `Publishers.Decode<Just<String>, Int, TextDecoder>(upstream:decoder:)` builds, and whether the
  same initializer builds without the generic arguments written when the result is assigned to a
  variable of that type.
- K8. Whether a class of the probe conforms to `TopLevelEncoder` by declaring only
  `func encode<T: Encodable>(_ value: T) throws -> String` (the `Output` inferred), and to
  `TopLevelDecoder` by declaring only `func decode<T: Decodable>(_ type: T.Type, from input:
  String) throws -> T` (the `Input` inferred, an inner name of the probe's own beside the label
  `from`); whether `TextEncoder.Output` and `TextDecoder.Input` then name `String`.
- K9. Whether the two protocols can be used as existential types: a variable of the type `any
  TopLevelEncoder` holding the text encoder, on which `encode(7)` is called and the result
  (statically `Any`) is cast to `String`; a variable of the type `any TopLevelDecoder` holding the
  text decoder (no call: its `Input` is erased). The build decides; the cast value is recorded.
- K10. Whether a generic function of the probe `func run<C: TopLevelEncoder>(_ c: C) throws ->
  C.Output` that calls `c.encode(7)`, and its counterpart over `TopLevelDecoder` with `where
  C.Input == String`, build and return what the coder returns.
- K11. Whether the three operators chain with operators of other areas without a type written:
  `Just(7).encode(encoder: textEncoder).decode(type: Int.self, decoder: bracketDecoder)
  .buffer(size: 1, prefetch: .byRequest, whenFull: .dropOldest).eraseToAnyPublisher()` assigned to
  a variable of the type `AnyPublisher<Int, any Error>` (the bracket decoder is described under
  X1).

### S: the two strategies as values

- S1. `==` and `!=` of `PrefetchStrategy` for the four ordered pairs of its two cases.
- S2. Hashing of `PrefetchStrategy`: the count of a `Set` built from `[.keepFull, .byRequest,
  .keepFull]`, whether the set contains each case, and whether the `hashValue` of two values of
  the same case are equal and those of the two cases differ (only the comparisons are recorded:
  a hash value differs between runs).
- S3. The texts of the cases, which no page gives: `String(describing:)` and
  `String(reflecting:)` of `.keepFull` and `.byRequest`; `String(describing:)` of
  `Publishers.BufferingStrategy<TheError>.dropNewest` and `.dropOldest` (the case name alone is
  expected of the standard library's default; a text that holds the name of the error's type would
  hold the probe's module, so `String(reflecting:)` is not recorded for this enumeration); the
  display style and the number of children of `Mirror(reflecting:)` of each case of both
  enumerations, `customError` among them.
- S4. That a `customError` case keeps the very closure it was made with and that making the case
  does not call it: the closure's counter after the case was made, after it was stored in a
  buffer publisher and read back through `whenFull` with a `switch`, and after the probe called
  the closure it read back once, with the error that call returned.
- S5. `PrefetchStrategy` as a key of a dictionary and in an array compared with `==`:
  `[.keepFull: 1, .byRequest: 2]` read back under each key, and `[.keepFull, .byRequest] ==
  [.keepFull, .byRequest]`.

### B: buffer

Publisher under test: `buffer(size: 2, prefetch:whenFull:)` over the manual upstream, unless
stated. "Under each prefetch" means the item is observed once with `.keepFull` and once with
`.byRequest`, recorded apart; "under each strategy" the same for `.dropNewest`, `.dropOldest`,
and `.customError` with the closure.

Making the publisher and subscribing
- B1. The properties after the operator: `size`, `prefetch` (compared with each case), `whenFull`
  (which case, by a `switch`), and that `upstream` is the manual upstream (its identity); the
  same for a publisher made with the initializer.
- B2. Whether anything happens before a subscriber arrives: the manual upstream's log and the
  closure's counter after the operator returned, with `whenFull` `.customError`.
- B3. What is subscribed to the upstream and when the downstream gets its subscription: the order
  from `subscribe(_:)` to the end of the hand-over of the link, under each prefetch (whether the
  downstream receives its subscription inside `subscribe(_:)` already or only once the link has
  arrived, and whether a request reaches the link before or after `down.subscription`).
- B4. What the inner is and what the downstream is handed: the record of the inner and of the
  downstream's subscription described under "Means of observation" (whether they are one object,
  whether either is the link, their texts and mirrors).
- B5. `keepFull`, the request at subscription time: the link's log after the hand-over, without
  demand, for the sizes 1, 2, and 3 ([keepFull] says a demand equal to the size).
- B6. `byRequest`, the request at subscription time: the link's log after the hand-over, without
  demand ([byRequest] says requests are only passed on, which leaves open whether the link is
  asked for nothing yet or for an unlimited number at once).

Requests
- B7. What a request of the downstream asks of the link, under each prefetch, with the buffer
  empty: the link's log after `.max(1)`, then `.max(2)`, then `.unlimited`, each step recorded.
- B8. The same with the buffer holding two elements that arrived without demand (under
  `keepFull` within the demand the link was asked for; under `byRequest` beyond the demand unless
  B6 shows an unlimited request): the order for a request of `.max(1)` (whether `down.value 7`
  comes before or after a new `link.request`, and for how many), and then for `.max(1)` again.
- B9. `keepFull` "thereafter": with size 2 and the downstream with demand, the link's log and
  what the inner returned from `receive(_:)` for each of four elements (whether the buffer asks
  again through the link, through the value it returns, or not at all once the downstream's
  demand is unlimited).
- B10. What the inner returns from `receive(_:)` under each prefetch without demand: for the
  first element (room left), the second (the buffer becomes full), and, beyond the demand, the
  third (the buffer was full), with `.dropNewest`.
- B11. The demand the downstream returns from `receive(_:)`: with the downstream requesting
  `.max(1)` and set to return `.max(1)` for every element, how many of four elements that arrive
  afterwards, one at a time, reach it, and the link's log, under each prefetch.
- B12. A request of `.none` by the downstream, with the buffer empty: the link's log. Last step,
  alone.
- B13. A request made by the downstream from inside its `receive(_:)` (`.max(1)` on the first
  element, the buffer holding two more): the order of `down.value` entries, which shows whether
  the second delivery starts inside the first.

Delivery
- B14. An element that arrives while the downstream has unmet demand, under each prefetch:
  whether it is delivered inside the upstream's call (the order) and what that call returned.
- B15. Elements that arrive without demand and a later request: 7 and 8 sent, then a request of
  `.max(1)` (which element arrives: the oldest by the name of the operator), then `.max(5)` (the
  rest, and nothing more), then 9 sent (whether it is delivered at once against the demand left
  over).
- B16. Demand left over across an empty buffer: a request of `.max(3)` with the buffer empty,
  then four elements one at a time; how many are delivered and what happens to the fourth (stored
  or dropped is told by a further request of `.max(1)`).

Overflow
- B17. The boundary of "full": without demand, under `byRequest` and each strategy, exactly two
  elements sent and then `.unlimited` requested (nothing may be dropped and the closure not
  called), against three elements sent (one over). Recorded: the values delivered, the closure's
  counter, the downstream's log.
- B18. `dropNewest` over several: without demand, 7, 8, 9, 10 sent, then `.unlimited`; the values
  delivered (7 and 8 by [BScases]); under each prefetch (beyond the demand under `keepFull`).
- B19. `dropOldest` over several: the same inputs; the values delivered (9 and 10 by [BScases])
  and their order.
- B20. `customError`, the moment of the error: without demand, 7, 8, 9 sent. The order from the
  third send on: whether the closure runs inside that send, how often, whether the link is
  cancelled and whether before or after the closure, and whether the downstream receives the
  failure inside that send although it has requested nothing, or nothing yet.
- B21. `customError`, the stored elements: after B20, a request of `.unlimited`; whether 7 and 8
  are delivered before the failure, or the failure alone, or nothing more because it was already
  delivered; the failure's case.
- B22. `customError`, after the error: a fourth and a fifth element sent after B20 (the closure's
  counter, the downstream's log: whether the closure runs once per overflowing element or once
  in all), and then a finish from the upstream (whether a second completion can reach the
  downstream).
- B23. Whether an overflow that drops asks the upstream for more or cancels it: the link's log
  across B18 and B19.
- B24. Room made by a delivery: without demand, 7 and 8 sent, `.max(1)` requested (7 delivered),
  then 9 sent (it must fit), then 10 sent (one over); `.unlimited` requested; the values under
  `dropNewest` and under `dropOldest`.

Completion
- B25. A finish with elements stored and no demand: 7 sent, then the finish. Whether the
  downstream receives anything inside the finish; then `.max(1)` requested: whether 7 and the
  finish both arrive, and in which order ([buffer] says the elements are published before the
  completion; it does not say whether they wait for demand).
- B26. A finish with two elements stored and a request for one: after the finish, `.max(1)`
  (whether the finish is held back while 8 is still stored), then `.max(1)` again.
- B27. A finish with the buffer empty: with demand and without (whether a finish needs demand).
- B28. A failure with elements stored and no demand: 7 sent, then a failure with `first`. Whether
  the failure reaches the downstream at once and discards 7, or waits behind it as a finish does
  in B25; then `.unlimited` requested.
- B29. A failure with the buffer empty, with demand and without.
- B30. Events after an end: after a finish (and, apart, after a failure) that reached the
  downstream, an element, a second completion, and a request by the downstream; the downstream's
  and the link's logs.
- B31. A finish before the link was handed over, and an element before the link was handed over:
  the downstream's log. Each last step, alone.
- B32. A second link handed to the inner after the first: whether it is cancelled and whether the
  first stays in use (the logs of both links after a request). Last step, alone.

Cancellation
- B33. `cancel()` by the downstream with two elements stored: the link's log (whether and how
  often it is cancelled, also for a second `cancel()`); then a request and an element: whether
  anything is delivered.
- B34. `cancel()` before the link was handed over, then the hand-over: whether the link is
  cancelled at once and whether it is asked for anything, under each prefetch.
- B35. `cancel()` from inside `receive(_:)` on the first of three elements that a request of
  `.unlimited` releases: how many are delivered.
- B36. Lifetimes: whether the downstream and an object only the closure of `customError` captures
  are released after a cancel, after a finish that reached the downstream, and after the
  overflow error, with the manual upstream still holding the inner, and again after it dropped
  it.

Sizes at the edge
- B37. Size 1 under each prefetch and each strategy: two elements without demand, then
  `.unlimited`; the values, the closure's counter, the link's log.
- B38. Size 0 under `byRequest`: the properties; then, with demand, one element (delivered, or
  taken for an overflow); and, without demand, one element under `dropNewest` and under
  `customError` (under `dropOldest` that send ended the oracle host's process: E1 of "Ended the
  process", bounded by B50 to B54). The subscription and each send are a last step, alone.
- B39. Size 0 under `keepFull`: the publisher made and its properties read, nothing subscribed;
  and, apart, the subscription and hand-over of the link (by [keepFull] a request for no
  elements; the link's log). The hand-over is a last step, alone.
- B40. A negative size (-1) under `byRequest`: the publisher made and its properties read,
  nothing subscribed; and, apart, the subscription, the hand-over, and one element without
  demand under `dropNewest`. Each of the three a last step, alone. (Under `keepFull` see "Not
  probed".)
- B41. `Int.max` as the size under `keepFull`: the link's log after the hand-over (`max` of that
  number or `unlimited`), and four elements with demand.

With other publishers and subscribers
- B42. A sequence publisher of 1 to 5 with `buffer(size: 2, ...)` under each prefetch and
  `dropNewest`, and a sink: the values and the completion (the sink asks for everything, so
  nothing should be stored for long).
- B43. The same sequence with the downstream of the probe without demand, then `.max(1)` three
  times: what arrives each time and when the finish arrives. Under `byRequest` this tells whether
  the sequence was drained into a buffer of 2 (elements lost) or asked one element at a time.
- B44. A `PassthroughSubject<Int, TheError>` with the buffer and the downstream without demand:
  five elements sent through the subject, then `.unlimited`; the values under each prefetch and
  under `dropNewest` and `dropOldest` (a subject drops elements nobody asked for, so the result
  shows what the buffer asked of it).
- B45. `Just(7)`, `Empty<Int, Never>()`, and `Fail<Int, TheError>(error: .first)` with the buffer
  and a sink: what the sink received.
- B46. Two downstreams attached to one buffer publisher over one manual upstream, each handed
  its own link and sent its own elements (7, 8 and 9, 10) without demand, then each requesting
  `.unlimited`: each downstream's log under its own key (whether each subscription has a buffer
  of its own).
- B47. The buffer behind `eraseToAnyPublisher()` and below `map { $0 * 2 }`, over a passthrough
  subject, with the downstream requesting `.max(1)` twice after three elements: the values.
- B48. The buffer below `flatMap(maxPublishers: .max(1))` whose closure returns a
  `PassthroughSubject` the probe keeps: three elements sent upstream while the first inner
  subject is unfinished, then that subject finished; which elements reached the closure, under
  `byRequest` with size 2 and `dropOldest`.
- B49. The overflow error and `catch`: `buffer(size: 1, prefetch: .byRequest, whenFull:
  .customError)` over a passthrough subject, then `catch { _ in Just(-1) }`, and the downstream
  without demand; two elements sent, then `.unlimited`: what arrives.

`dropOldest` with nothing stored (the bounds of E1 under "Ended the process")
- B50. One step short of E1: `buffer(size: 0, prefetch: .byRequest, whenFull: .dropOldest)`, the
  properties read; then the subscription and the hand-over of the link, without demand, and no
  element sent: the order. Apart, the same with demand. Apart, without demand, a finish sent
  instead of an element and then a request of `.max(1)`: the downstream's log (a buffer of size 0
  under `dropOldest` that is sent no element behaves as under the other strategies, or not).
- B51. Nothing stored, and no overflow: `buffer(size: 1, prefetch: .byRequest, whenFull:
  .dropOldest)` without demand; 7 sent (stored), 8 sent (an overflow with one element stored: 7 is
  discarded), `.max(1)` requested (8 arrives, and nothing is stored any more), 9 sent (nothing is
  stored and there is room: no overflow), `.max(1)` requested. Recorded: what each send returned
  and the downstream's log. This is the nearest state to E1 in which an element arrives under
  `dropOldest` with nothing stored.
- B52. The state of E1 with demand: `buffer(size: 0, prefetch: .byRequest, whenFull: .dropOldest)`
  with demand, one element sent. Open: the element is delivered (demand comes before the test for
  an overflow), it is dropped without a trace as under `dropNewest`, or the process ends as in E1.
  Answered by the run of 2026-12-06: the send ended the process (E1). The state one step short is
  B50 with demand.
- B53. The state of E1 under the other prefetch: `buffer(size: 0, prefetch: .keepFull, whenFull:
  .dropOldest)` without demand, the link handed over (asked for `max(0)` by B39), one element sent
  beyond the demand. Answered by the run of 2026-12-06: the send ended the process (E1). Recorded
  in its place: the same publisher subscribed and handed its link, and no element sent (the log,
  the link's requests and cancels, the closure's counter).
- B54. The state of E1 with a negative size: `buffer(size: -1, prefetch: .byRequest, whenFull:
  .dropOldest)`, the link handed over, one element sent without demand; and, apart, the same with
  demand. Answered by the run of 2026-12-06: each send ended the process (E1). Recorded in their
  place: the same publisher subscribed and handed its link, without and, apart, with demand, and
  no element sent, as in B53.
- B55. The other strategy that the first run did not record in the state of B52:
  `buffer(size: 0, prefetch: .byRequest, whenFull: .customError)` with the closure, with demand,
  one element sent. The order from the send on: whether the closure runs, whether the link is
  cancelled, and whether `down.failure second` arrives inside the send (as a finish does with
  the buffer empty and demand, B27) or never. Last step, alone.

Events inside the buffer's first request (the bounds of E2 under "Ended the process")
- B56. A failure inside the first request under `byRequest`: the manual upstream hands over an
  answering link that sends a failure of `first`; the downstream without demand. The order:
  whether `down.failure first` comes before `down.subscription`, after it, or without any
  `down.subscription` at all, and whether the link is cancelled. Then, if the downstream holds a
  subscription, a request of `.max(1)` through it: the logs after it. (In the fuzz case s8200 the
  simulator's subscriber logged the failure and then the subscription, behind other operators.)
- B57. The same under `keepFull` (the first request is `max(2)`): the same record. (In the fuzz
  cases s949 and s37339 the subscription came first.)
- B58. An element inside the first request, under each prefetch: the answering link sends 7; the
  downstream without demand. The order (whether the element is stored before the downstream has
  its subscription, and what the send returned), then a request of `.max(1)`: whether 7 arrives.
- B59. A finish inside the first request, under each prefetch, without demand: whether
  `down.finished` comes before `down.subscription` as the failure of B56 may, or waits for demand
  as in B27; then a request of `.max(1)`.
- B60. The same three events with demand (the downstream requests `.unlimited` inside
  `receive(subscription:)`), under `byRequest`: the order for an element, for a finish, and for a
  failure, each apart.
- B61. The chain of the fuzz case s14256 one step short, with the downstream of the probe in
  place of the operators after the buffer: a `CurrentValueSubject<Int, Never>` with the value 6,
  `tryMap` whose closure throws the error `first` for an even element and returns the element
  otherwise, `buffer(size: 2, prefetch: .byRequest, whenFull: .dropOldest)`, the downstream
  without demand, attached with `subscribe(_:)`. Recorded: the downstream's log (which of
  `down.failure` and `down.subscription` comes first, or which is missing) and the case of the
  failure. Apart: the same with `dropNewest`; the same with `keepFull`; and the same with the
  value 5, for which nothing throws, followed by a request of `.max(1)` (5 arrives).
- B62. The chain of s14256 with one of its two last operators at a time between the buffer and
  the downstream of the probe, the downstream with demand: with `removeDuplicates()` alone, and,
  apart, with `filter { _ in true }` alone. Recorded before the subscription: that the chain was
  built; after it, the downstream's log. If B56 shows the failure before the subscription,
  `removeDuplicates` receives a completion before its subscription, which is the precondition of
  E1 in `docs/spec/Combine/Filtering.md`; whether `filter` ends the process in that state no
  record shows. The `subscribe(_:)` is a last step, alone; possibly fatal in both. Answered by the
  run of 2026-12-06: with `removeDuplicates` the subscription ended the process (E2); with
  `filter` it did not, and the probe of `filter` has a golden.

Left open by the first run
- B63. A completion that waits while the downstream cancels from inside `receive(_:)`: without
  demand, 7 and 8 sent and then a finish; `.unlimited` requested; the downstream calls `cancel()`
  inside its `receive(_:)` of 7. Whether 8 arrives (as B35 shows for stored elements) and whether
  `down.finished` arrives after it. Apart, with `customError` and 7, 8, 9 sent in place of the
  finish: whether `down.failure second` arrives after the cancel.
- B64. Events after the buffer itself ended the upstream or was told its end, with elements still
  stored. (a) After B20 (the overflow error waits behind 7 and 8), `cancel()` by the downstream:
  the link's log (cancelled once in all, or again), and then `.unlimited`: whether anything
  arrives. (b) Without demand, 7 sent, a finish, then a failure of `first`, then `.unlimited`:
  whether the downstream gets 7 and the finish, or the failure. (c) After B20, a failure of
  `first` from the upstream, then `.unlimited`: which failure arrives, and whether 7 and 8 do.
  Each recorded apart.
- B65. An element that arrives from inside the downstream's `receive(_:)` while stored elements
  are being delivered: `buffer(size: 2, prefetch: .byRequest, whenFull: .dropNewest)` over a
  `PassthroughSubject<Int, TheError>`, the downstream without demand; 7 and 8 sent through the
  subject; `.max(3)` requested; inside its `receive(_:)` of 7 the downstream sends 9 through the
  subject. Recorded: the downstream's log (the values and their order: whether 9 is stored and
  delivered after 8 by the delivery in progress, delivered inside the delivery of 7, or lost).

Left open by the run of 2026-12-06 (the entries of "Not probed" that name these items)
- B66. The overflow error of B55 after the send that set it: the state of B55
  (`buffer(size: 0, prefetch: .byRequest, whenFull: .customError)`, the downstream with demand of
  `unlimited`, 7 sent: the closure ran, the link was cancelled, nothing reached the downstream),
  then `request(.max(1))` by the downstream. Recorded: the order from the request on, and the
  downstream's values and completions (whether `down.failure second` arrives inside the request
  or never). Apart, the same state followed by a finish of the upstream in place of the request,
  and apart by a failure of `first`: whether the overflow error, the upstream's completion, or
  nothing reaches the downstream inside that call. Each call is the last step.
- B67. B65 under `keepFull` and over the manual upstream: `buffer(size: 2, prefetch: .keepFull,
  whenFull: .dropNewest)`, the downstream without demand, the link handed over (asked for
  `max(2)`), 7 and 8 sent (stored), then `request(.max(3))`; inside its `receive(_:)` of 7 the
  downstream has the manual upstream send 9. Recorded: the order (where 9 arrives), the demand
  each send returned (that of the nested send among them), and every request of the link. Apart,
  under `byRequest` with the same size, strategy, and elements, the manual upstream sends a finish
  in place of 9 from inside the `receive(_:)` of 7: whether `down.finished` comes at once, after
  8, or not inside that request.
- B68. An element under `dropOldest` at size 0 in the states E1's recorded calls do not include:
  `buffer(size: 0, prefetch: .byRequest, whenFull: .dropOldest)` over the manual upstream, the
  downstream without demand. (a) The link handed over, a finish (which waits for demand, B50),
  then 7. (b) The link handed over, `cancel()` by the downstream, then 7. (c) Subscribed, 7 sent to
  the inner before the link is handed over. Recorded in each: the log before the send; then what
  the send returned and the order. Whether the element is ignored or the process ends as in E1.
  Each send is a last step, alone; possibly fatal. The send of (a) ended the process (recorded
  under E1, its probe removed; B50 stops one step short of it).

### E: encode

Publisher under test: `encode(encoder:)` with the text encoder over the manual upstream, unless
stated.

- E1. `upstream` after the operator and after the initializer (its identity), and whether
  anything is subscribed or encoded before a subscriber arrives (the manual upstream's log, the
  encoder's counter).
- E2. The order at subscription: from `subscribe(_:)` to the end of the hand-over of the link,
  with demand and without (when the downstream gets its subscription, and what reaches the link).
- E3. What the inner is and what the downstream is handed: the record described under "Means of
  observation".
- E4. One element with demand: the order (`enc 7` before `down.value <7>`), the value, the
  encoder's counter, and what the inner returned from `receive(_:)` with the downstream returning
  `.none` and, apart, `.max(2)`.
- E5. The type the encoder is called with: the encoder's list of types for an upstream of `Int`,
  of `Int?` (an element holding 1 and one holding nothing), and of `[Int]`.
- E6. Requests: the link's log for `.max(2)`, then `.max(1)`, then `.unlimited` by the downstream
  (passed on unchanged, summed, or replaced); and a request of `.none` (last step, alone).
- E7. An element beyond the demand (the downstream requested `.max(1)`, two elements sent):
  whether the encoder is called for the second and whether it reaches the downstream. The second
  send is a last step, alone.
- E8. The encoder throws on the second of three elements (`refuse` set to `8`), with demand: the
  order from the second send on (`enc 8`, then whether `link.cancel` comes before or after
  `down.failure`), the failure the downstream received (the coder error `refused`), what the
  inner returned from that `receive(_:)`, and what a third element does (the encoder's counter,
  the downstream's log).
- E9. After the thrown error: a finish and, apart, a failure from the upstream (whether a second
  completion reaches the downstream), and a request by the downstream (whether the link sees it).
- E10. The encoder throws on the first element the downstream ever gets (`refuse` set to `7`):
  the downstream's log (a failure without any value).
- E11. A finish from the upstream: passed on; with demand, without demand, and before any
  element.
- E12. A failure from the upstream with `first`: what the downstream received (the error cast to
  the upstream's error type, and that it is not the coder error); with and without demand.
- E13. An upstream whose failure is `Never` (a `PassthroughSubject<Int, Never>`): that the
  publisher's failure is still `any Error` (K2), the values and the finish in a sink with a
  completion closure.
- E14. `cancel()` by the downstream: the link's log (also for a second `cancel()`), then an
  element (the encoder's counter and the downstream's log), a finish, and a request.
- E15. `cancel()` before the link was handed over, then the hand-over: whether the link is
  cancelled at once.
- E16. An element and, apart, a finish before the link was handed over: whether the encoder runs
  and what the downstream receives. Each last step, alone.
- E17. A second link handed to the inner: the logs of both links. Last step, alone.
- E18. An encoder whose `Output` is not text: a coder of the probe with the `Output` `Int?` that
  returns `nil` for the element 8 and the element itself otherwise; whether `nil` is published as
  an element (the downstream's log for 7, 8, 9).
- E19. The value coder in place of the class: the shared counter after three elements, and with
  two downstreams attached to one publisher, each handed its own link and sent its own element
  (7 and 8): the counter and each downstream's log under its own key.
- E20. Lifetimes: whether the downstream and the text encoder (held by nothing but the publisher
  and what it made) are released after a cancel, after a finish, and after a thrown error, with
  the manual upstream still holding the inner, and again after it dropped it, and with the
  publisher structure itself dropped.
- E21. With publishers of other areas: `[7, 8, 9].publisher.encode(encoder:)` in a sink (values
  and completion); the same with `refuse` set to `8` (values, then the failure; the encoder's
  counter shows whether 9 was encoded); `Just(7)`; `Empty<Int, Never>()`; `Fail<Int,
  TheError>(error: .first)`.
- E22. With operators after it: `encode` with `refuse` set to `8`, then `replaceError(with:
  "none")`, over a sequence of 7, 8, 9, in a sink; and then `catch { _ in Just("caught") }` in
  its place; and `mapError` to the coder error's case as text through a cast.
- E23. A downstream that requests from inside `receive(_:)` and one that sends the next element
  through a passthrough subject from inside `receive(_:)`: the order of `enc` and `down.value`
  entries.

### D: decode

Publisher under test: `decode(type: Int.self, decoder:)` with the text decoder over a manual
upstream whose output is `String`, unless stated; the elements sent are the texts `7`, `8`, `x`,
and `10`.

- D1. `upstream` after the operator and after the initializer, and whether anything is subscribed
  or decoded before a subscriber arrives.
- D2. The order at subscription, with demand and without, as E2.
- D3. What the inner is and what the downstream is handed, as E3.
- D4. One element with demand: the order (`dec 7` before `down.value 7`), the value, the
  decoder's counter, and what the inner returned with the downstream returning `.none` and, apart,
  `.max(2)`.
- D5. The type the decoder is asked for: the decoder's list of types with `type: Int.self` and
  with `type: String.self`.
- D6. Whether the value given as `type` or the generic parameter decides what the decoder is
  asked for ([DEinit] takes no type, which leaves it open). Two classes of the probe, a
  `Decodable` base class with a required initializer without parameters and a subclass; a decoder
  of the probe that records whether the `type` it is called with is identical to the base class
  or to the subclass (compared as `Any.Type`), and the same for `T.self`, and returns an instance
  made from `type`; the operator called with `type: Sub.self as Base.Type`. Recorded: the four
  comparisons and which class the element the downstream received is an instance of.
- D7. Requests: as E6.
- D8. An element beyond the demand: as E7.
- D9. The decoder throws on the third element (`x`), with demand: the order from that send on,
  the failure the downstream received (the coder error `refused`), what the inner returned, and
  what a fourth element does.
- D10. After the thrown error: a finish and, apart, a failure from the upstream, and a request by
  the downstream, as E9.
- D11. The decoder throws on the first element: the downstream's log.
- D12. A finish from the upstream, as E11; a failure from the upstream with `first`, as E12; an
  upstream whose failure is `Never`, as E13.
- D13. `cancel()` by the downstream, as E14; `cancel()` before the hand-over, as E15.
- D14. An element and, apart, a finish before the link was handed over; a second link. Each last
  step, alone.
- D15. A decoder whose `Input` is not text: a coder of the probe with the `Input` `[Int]` that
  returns the sum when asked for `Int`, over an upstream of `[Int]`; the values for `[1, 2]`, the
  empty array, and `[3]`.
- D16. Decoding into an optional: `type: Int?.self` with a decoder of the probe that returns
  `Optional<Int>.none` (cast to the type asked for) for the text `nil` and the integer otherwise;
  whether the element holding nothing is published (the downstream's log for `7`, `nil`, `9`).
- D17. The value coder in place of the class, and two downstreams, as E19.
- D18. Lifetimes, as E20.
- D19. With publishers of other areas: `["7", "8", "9"].publisher.decode(type: Int.self,
  decoder:)` in a sink; `["7", "x", "9"].publisher` likewise (values, the failure, and the
  decoder's counter); `Just("7")`; `Empty<String, Never>()`; `Fail<String, TheError>(error:
  .first)`.
- D20. With operators after it: `replaceError(with: -1)`, and `catch { _ in Just(-2) }`, after a
  decode that throws on `x`, in a sink.

### T: the two protocols

- T1. The text encoder called directly, without a publisher: the value `encode(7)` returns, the
  error it throws for a refused value (caught and recorded), and the same through the generic
  function of K10.
- T2. The text decoder called directly: `decode(Int.self, from: "7")`, `decode(String.self, from:
  "7")`, and the error for `decode(Int.self, from: "x")`; the same through the generic function
  of K10.
- T3. A structure and an enumeration of the probe as coders (the protocols do not ask for a
  class): each given to the operator, one element, the value in a sink.
- T4. One type of the probe that conforms to both protocols (the `Output` and the `Input` both
  `String`), used for `encode` and `decode` in one chain: the values in a sink.
- T5. A coder with a generic parameter of its own (`Wrapping<Tag>` whose `Output` is `[Tag:
  String]` for a `Hashable` tag, with the tag `Int`): the type of the publisher builds and the
  value arrives.

### X: together

- X1. Round trip: "the bracket decoder", a text decoder that first removes the angle brackets the
  text encoder adds; `[7, 8, 9].publisher.encode(encoder:).decode(type: Int.self, decoder:)` in a
  sink: the values, the completion, and the order of `enc` and `dec` entries (element by element
  or all encodings first).
- X2. Round trip with an error in the second half: the same with the plain text decoder (which
  finds no integer in `<7>`): the failure, and how many elements were encoded before it.
- X3. `buffer` between the two: `encode`, then `buffer(size: 2, prefetch: .byRequest, whenFull:
  .dropOldest)`, then `decode` with the bracket decoder, over the manual upstream, the downstream
  without demand; four elements sent, then `.unlimited`: the encoder's and the decoder's
  counters before the request (the encoder has run for all four or for none; the decoder for
  none) and after it, and the values.
- X4. `buffer` after a failing `decode`: `decode` that throws on `x`, then `buffer(size: 2,
  prefetch: .keepFull, whenFull: .dropNewest)`, over a passthrough subject of texts, the
  downstream without demand; `7`, `x` sent, then `.unlimited`: whether 7 arrives before the
  failure (B28 across an operator).
- X5. `encode` below `buffer` with `customError` whose closure returns the coder error `other`
  (the failure type is `any Error` there): the overflow error the downstream receives, told apart
  from an error the encoder threw (`refused`), with the encoder refusing nothing.

## Answers from the oracle

What the goldens of the public probes answered for the items above; each answer names the probes
whose goldens show it. The implementation in `Sources/Combine/PublishersBuffer.swift`,
`PublishersEncode.swift`, and `PublishersDecode.swift` follows these answers.

K: every compile probe built (`compile_*`), with the change to K4 recorded there. K9 and K10:
the existential encoder returns `<7>` as a `String` (`coder_existential_encoder`), and the generic
functions return `<7>` and 7 (`coder_generic_functions`).

S: `==` and `!=` of `PrefetchStrategy` are true exactly for equal cases
(`strategy_prefetch_equality`); a set of the three values holds 2 and both cases, equal cases hash
equal and the two cases differ (`strategy_prefetch_hashing`); as a dictionary key and in arrays it
behaves as any equatable value (`strategy_prefetch_collections`). The texts are the case names
(`keepFull`, `byRequest`, `dropNewest`, `dropOldest`), `String(reflecting:)` of a prefetch case is
`Combine.Publishers.PrefetchStrategy.<case>`, every case mirrors with the display style `enum`, and
only `customError` has a child (`strategy_prefetch_texts`, `strategy_buffering_texts`). Making a
`customError` case, storing it in a publisher, and reading it back never calls the closure; the
closure read back is the one stored (`strategy_custom_error_closure`).

B, the subscription:
- Nothing happens before a subscriber arrives (B2, `buffer_before_subscriber`); the properties
  hold what was given, from the operator and the initializer alike, also for the sizes 0 and -1
  (B1, B38 to B40: `buffer_properties_operator`, `buffer_properties_init`,
  `buffer_size_zero_properties`, `buffer_size_zero_keep_full_properties`,
  `buffer_negative_size_properties`).
- The buffer subscribes one object of its own to the upstream, and that object is also the
  subscription the downstream receives: a class, `Subscription`, `CustomStringConvertible`,
  `CustomReflectable`, and `CustomPlaygroundDisplayConvertible`, with the text and playground text
  `Buffer`, no display style, and the mirror labels `values`, `state`, `downstreamDemand`, and
  `terminal` (B4, `buffer_inner`). Each subscriber gets one of its own (B46,
  `buffer_two_downstreams`).
- When the upstream's subscription arrives, the buffer first asks it for `max(size)` under
  `keepFull` (`max(0)` for size 0, `max(Int.max)` for `Int.max`) or for `unlimited` under
  `byRequest`, whatever the size, and only then hands itself to the downstream (B3, B5, B6, B39,
  B40, B41: `buffer_subscribe_order_keep_full`, `buffer_subscribe_order_by_request`,
  `buffer_keep_full_initial_request`, `buffer_by_request_initial_request`,
  `buffer_size_zero_keep_full_subscribe`, `buffer_negative_size_hand_over`,
  `buffer_size_max_keep_full`). A second subscription is cancelled and the first stays in use (B32,
  `buffer_second_link`). An element or a finish before the subscription reaches nobody; the element
  gets `max(0)` (B31, `buffer_element_before_link`, `buffer_finish_before_link`). A cancel before
  the subscription cannot be made: the downstream has no subscription yet (B34,
  `buffer_cancel_before_link_keep_full`, `buffer_cancel_before_link_by_request`).

B, requests and delivery:
- A request of the downstream never reaches the upstream by itself, under either strategy, and a
  request of `.none` does nothing (B7, B12: `buffer_requests_empty_keep_full`,
  `buffer_requests_empty_by_request`, `buffer_request_none_keep_full`,
  `buffer_request_none_by_request`).
- An element is stored when fewer than `size` elements are stored; then, while the downstream has
  demand, the oldest stored elements are delivered inside the same call (B14, B15, B16:
  `buffer_delivery_with_demand`, `buffer_stored_then_request_keep_full`,
  `buffer_stored_then_request_by_request`, `buffer_demand_left_over_keep_full`,
  `buffer_demand_left_over_by_request`). The demand the downstream returns from `receive(_:)` adds
  to its demand (B11, `buffer_downstream_returned_demand_keep_full`,
  `buffer_downstream_returned_demand_by_request`).
- What the buffer returns to the upstream: under `byRequest` always `max(0)`; under `keepFull`
  `max(1)` when the element was delivered inside the call, `max(0)` when it stayed stored or was
  dropped (B9, B10: `buffer_keep_full_thereafter`, `buffer_returned_demand_keep_full`,
  `buffer_returned_demand_by_request`).
- Under `keepFull`, a request of the downstream that delivers stored elements asks the upstream
  afterwards for `max` of the number delivered, after the deliveries; under `byRequest` it asks
  nothing (B8, B23: `buffer_request_with_stored_keep_full`, `buffer_request_with_stored_by_request`,
  `buffer_drop_newest_keep_full`, `buffer_drop_oldest_keep_full`).
- A request made from inside `receive(_:)` adds its demand and delivers nothing by itself; the
  delivery in progress goes on with it, and the request to the upstream counts every element that
  delivery handed out (B13, `buffer_request_inside_receive`).

B, overflow:
- An element is an overflow when `size` or more elements are stored, also with demand left (size 0
  with demand drops the element: `buffer_size_zero_element_with_demand`), and with a negative size
  every element is one (`buffer_negative_size_element`). Exactly `size` elements are no overflow
  (B17, `buffer_full_exact`).
- `dropNewest` discards the arriving element; `dropOldest` discards the oldest stored one and
  stores the arriving one; neither asks or cancels the upstream (B17, B18, B19, B23, B24, B37, B44:
  `buffer_full_one_over_drop_newest`, `buffer_full_one_over_drop_oldest`,
  `buffer_drop_newest_by_request`, `buffer_drop_oldest_by_request`,
  `buffer_room_by_delivery_drop_newest`, `buffer_room_by_delivery_drop_oldest`,
  `buffer_size_one_keep_full`, `buffer_size_one_by_request`, `buffer_subject_keep_full`,
  `buffer_subject_by_request`).
- `customError`: inside the overflowing call the closure runs once, then the upstream is cancelled;
  the error waits behind the stored elements and reaches the downstream only on demand, after
  them; unlike a finish (B27), it does not go out inside the overflowing call even with demand
  left and nothing stored (B55) (B20, B21, B37, B38: `buffer_custom_error_moment_keep_full`,
  `buffer_custom_error_moment_by_request`, `buffer_custom_error_stored`,
  `buffer_full_one_over_custom_error`, `buffer_size_zero_element_custom_error`). Later elements and
  completions are ignored and the closure does not run again (B22, `buffer_custom_error_after`).

B, completion and cancellation:
- A finish waits behind the stored elements and goes out once nothing is stored and the downstream
  has demand left; with the buffer empty and no demand it waits for a request (B25, B26, B27:
  `buffer_finish_with_stored`, `buffer_finish_with_two_stored`, `buffer_finish_empty`). Under
  `keepFull` the upstream is still asked for the elements a request delivered after the finish, and
  after the overflow error (`buffer_finish_with_stored`, `buffer_size_one_keep_full`).
- A failure of the upstream reaches the downstream at once, with or without demand, and the stored
  elements are discarded (B28, B29, X4: `buffer_failure_with_stored`, `buffer_failure_empty`,
  `together_buffer_after_decode`).
- After a completion reached the downstream, elements, completions, and requests do nothing (B30,
  `buffer_events_after_finish`, `buffer_events_after_failure`).
- `cancel()` cancels the upstream once; later cancels, requests, and elements do nothing (B33,
  `buffer_cancel_with_stored`). A cancel from inside `receive(_:)` does not stop the delivery in
  progress: the rest of what the request released is still delivered, and under `keepFull` the
  upstream is still asked for it (B35, `buffer_cancel_inside_receive`).
- Neither a cancel, a finish, nor the overflow error releases the downstream or the closure while
  the upstream holds the buffer's object (B36, `buffer_lifetime_after_cancel`,
  `buffer_lifetime_after_finish`, `buffer_lifetime_after_overflow`).

B, the items of 2026-12-06 (B50 to B65):
- One step short of E1 nothing ends: subscribed and handed the link with nothing sent, with and
  without demand, and a finish at size 0 that waits for a request (B50, B53, B54:
  `buffer_drop_oldest_size_zero_no_element`, `buffer_drop_oldest_size_zero_no_element_with_demand`,
  `buffer_drop_oldest_size_zero_finish`, `buffer_drop_oldest_size_zero_keep_full`,
  `buffer_drop_oldest_negative_size`, `buffer_drop_oldest_negative_size_with_demand`). With size 1
  and nothing stored after a delivery, the next element is stored and is no overflow (B51,
  `buffer_drop_oldest_size_one_after_delivery`).
- The overflow error of `customError` with demand left and nothing stored: the closure runs and the
  upstream is cancelled inside the send, which returns `max(0)`, but the error does not reach the
  downstream inside that call, unlike a finish (B27) (B55,
  `buffer_custom_error_size_zero_with_demand`). A later request of `.max(1)` delivers it inside
  that request; a finish or a failure of the upstream in its place is ignored, and nothing
  reaches the downstream (B66, `buffer_custom_error_size_zero_request_after`,
  `buffer_custom_error_size_zero_finish_after`, `buffer_custom_error_size_zero_failure_after`).
- A failure inside the buffer's first request reaches the downstream before its subscription,
  under either prefetch and with demand; a later request does nothing. An element there is stored
  and arrives on a request; a finish there waits for a request (B56 to B60:
  `buffer_failure_inside_first_request_*`, `buffer_element_inside_first_request_*`,
  `buffer_finish_inside_first_request_*`). The chain of s14256 with the probe's downstream or
  `filter` after the buffer shows the failure, then the subscription (B61, B62:
  `buffer_throwing_subject_drop_newest`, `buffer_throwing_subject_drop_oldest`,
  `buffer_throwing_subject_keep_full`, `buffer_throwing_subject_no_throw`,
  `buffer_throwing_subject_filter`).
- After the downstream cancels from inside `receive(_:)`, the stored elements the request
  released still arrive, and a waiting finish or overflow error does not (B63,
  `buffer_finish_waiting_cancel_inside_receive`, `buffer_custom_error_waiting_cancel_inside_receive`).
- After the overflow error cancelled the upstream, a cancel by the downstream cancels it again; a
  failure of the upstream behind a waiting finish or overflow error is ignored, and the stored
  elements and the waiting completion arrive on a request (B64, `buffer_cancel_after_overflow_error`,
  `buffer_failure_after_finish_with_stored`, `buffer_failure_after_overflow_error`).
- An element sent from inside the downstream's `receive(_:)` while there is room and demand left
  goes to the downstream at once, ahead of the elements still stored (7, 9, 8), and the delivery
  in progress then goes on (B65, `buffer_send_inside_receive_subject`, of `byRequest`). An element
  that finds room and demand is therefore handed on directly, not stored first. Under `keepFull`
  the nested send returns `max(1)`, and after the delivery the link is asked for the two elements
  the request delivered from the buffer (7, 8), not for 9 (B67,
  `buffer_send_inside_receive_keep_full`). A finish sent from inside the `receive(_:)` of 7, with
  demand left and 8 still stored, reaches the downstream at once, inside the upstream's call, and
  the delivery in progress then still hands 8 on after it (B67, `buffer_finish_inside_receive`).
- An element under `dropOldest` at size 0 under `byRequest`, without demand, after the downstream
  cancelled or before the upstream's subscription, is ignored: the send returns `max(0)`, nothing
  reaches the downstream, and the process does not end (B68,
  `buffer_drop_oldest_size_zero_after_cancel`, `buffer_drop_oldest_size_zero_before_link`).

B, with other publishers: `byRequest` over a sequence takes the whole sequence while the
subscription is handed over, keeps `size` elements, and drops the rest; `keepFull` takes it `size`
at a time (B42, B43: `buffer_sequence_sink`, `buffer_sequence_stepwise_by_request`,
`buffer_sequence_stepwise_keep_full`). `Just`, `Empty`, and `Fail` pass through unchanged (B45,
`buffer_just_empty_fail`); B47 to B49 behave as the items above predict (`buffer_erased_mapped`,
`buffer_erased_mapped_init`, `buffer_flat_map`, `buffer_custom_error_catch`).

E and D (the two operators behave alike):
- Nothing happens before a subscriber arrives, and `upstream` is the given publisher (E1, D1:
  `encode_upstream_operator`, `encode_upstream_init`, `decode_upstream_operator`,
  `decode_upstream_init`).
- One object of the operator is subscribed to the upstream and is the downstream's subscription,
  with the text `Encode` or `Decode`, no display style, and the mirror labels `downstream`,
  `finished`, and `upstreamSubscription` (E3, D3: `encode_inner`, `decode_inner`). It is handed to
  the downstream at once when the upstream's subscription arrives, and every request, `.none`
  among them, is passed on unchanged (E2, E6, D2, D7: `encode_subscribe_order`, `encode_requests`,
  `encode_request_none`, `decode_subscribe_order`, `decode_requests`, `decode_request_none`).
- Each element is coded before it is delivered, and what the downstream returns is returned to the
  upstream; an element beyond the demand, or before the subscription, is coded and delivered all
  the same (E4, E7, E16, D4, D8, D14: `encode_one_element`, `encode_beyond_demand`,
  `encode_element_before_link`, `decode_one_element`, `decode_beyond_demand`,
  `decode_element_before_link`). Requests and sends from inside `receive(_:)` are served at once,
  nested in the delivery (E23, `encode_request_inside_receive`, `encode_send_inside_receive`).
- The encoder is called with the upstream's output type (E5, `encode_types`); the decoder is asked
  for the generic parameter `Output`, not for the value given as `type` (D5, D6: `decode_types`,
  `decode_type_value_or_parameter`). An `Output` or a decoded value that is `nil` is delivered as an
  element (E18, D16: `encode_optional_output`, `decode_optional`).
- When the coder throws, the upstream is cancelled first and then the downstream receives the
  coder's error; `max(0)` is returned, and later elements, completions, and requests do nothing
  (E8, E9, E10, D9, D10, D11: `encode_throws`, `encode_after_throw_finish`,
  `encode_after_throw_failure`, `encode_throws_first`, `decode_throws`,
  `decode_after_throw_finish`, `decode_after_throw_failure`, `decode_throws_first`).
- A finish or a failure of the upstream is passed on at once, with or without demand and before the
  subscription (E11, E12, E16, D12, D14: `encode_finish`, `encode_upstream_failure`,
  `encode_finish_before_link`, `decode_finish`, `decode_upstream_failure`,
  `decode_finish_before_link`).
- `cancel()` cancels the upstream once; afterwards nothing is coded or passed on (E14, D13:
  `encode_cancel`, `decode_cancel`); a cancel before the subscription cannot be made (E15,
  D13: `encode_cancel_before_link`, `decode_cancel_before_link`). A second subscription is cancelled
  (E17, `encode_second_link`, `decode_second_link`).
- The downstream and the coder stay alive while the upstream holds the operator's object, after a
  cancel, a finish, or a throw (E20, D18: `encode_lifetime_after_*`, `decode_lifetime_after_*`).
- A structure as the coder shares its box across subscriptions (E19, D17: `encode_value_coder`,
  `encode_value_coder_two_downstreams`, `decode_value_coder`, `decode_value_coder_two_downstreams`).
  The combinations of E13, E21, E22, D15, D19, D20, T1 to T5, X1, X2, and X5 behave as the items
  above predict: elements are coded one at a time, interleaved in a chain (`together_round_trip`),
  and the overflow error passes through `encode`'s failure type as itself
  (`together_custom_error_encode`). X3: with `buffer` between them, the encoder runs for every
  element as it arrives and the decoder only as stored elements are delivered
  (`together_buffer_between`).

## Boundaries and interactions of each symbol

For each public symbol: the items that are its ordinary use, its boundaries, and its interaction
with other APIs. A type, its conformance, and its `receive(subscriber:)` share the items of the
operator that returns the type.

| Symbol | Ordinary use | Boundary | Interaction |
|---|---|---|---|
| `Publisher.buffer(size:prefetch:whenFull:)`, `Publishers.Buffer`, its conformance and `receive(subscriber:)` | K1, B3, B7, B14, B15, B25 | B2, B12, B16, B17, B26 to B35, B37 to B41, B56 to B60, B63, B64, B66, B68 | B42 to B49, B61, B62, B65, B67, X3, X4, X5 |
| `Buffer.init(upstream:size:prefetch:whenFull:)` | K3, B1 | B39, B40 (made, not subscribed) | B47 with the initializer in place of the operator |
| `Buffer.Output`, `.Failure` | K2 | K2 with an upstream whose failure is `Never` and one whose failure is the error | K11, B47 |
| `Buffer.upstream` | B1 | B1 from the initializer | B46 |
| `Buffer.size` | B1, B5 | B37 to B41, B50 to B55, B66, B68 | B43, B44 |
| `Buffer.prefetch` | B1, B5, B6 | B34, B41 | B42, B43, B44 |
| `Buffer.whenFull` | B1, B18, B19, B20 | B17, B24, S4 | B48, B49, X5 |
| `Publishers.PrefetchStrategy`, its two conformances, `==`, `hash(into:)` | S1, S2 | S3 | S5, B1 |
| `PrefetchStrategy.keepFull` | B5, B9 | B39, B41, B34, B53, B57 | B42, B44, B61, B67, X4 |
| `PrefetchStrategy.byRequest` | B6, B7 | B38, B40, B34, B50, B56 | B43, B44, B61, B62, X3 |
| `Publishers.BufferingStrategy` | K4, B17 | K5, S3 | S4, X5 |
| `BufferingStrategy.dropNewest` | B18 | B17, B24, B37 | B42, B44, X4 |
| `BufferingStrategy.dropOldest` | B19 | B17, B24, B37, B50 to B54, B68 | B44, B48, B61, B62, X3 |
| `BufferingStrategy.customError(_:)` | B20, B21 | B17, B22, B36, B37, B55, B63, B64, B66, S4, K5 | B49, X5 |
| `Publisher.encode(encoder:)`, `Publishers.Encode`, its conformance and `receive(subscriber:)` | K6, E2, E4, E11 | E7 to E10, E14 to E18 | E21, E22, E23, X1, X3 |
| `Encode.init(upstream:encoder:)` | K6, E1 | E19 (a value coder) | E21 with the initializer in place of the operator |
| `Encode.Output`, `.Failure` | K2 | E13, E18 | K11, E22 |
| `Encode.upstream` | E1 | E1 from the initializer | E19 |
| `Publisher.decode(type:decoder:)`, `Publishers.Decode`, its conformance and `receive(subscriber:)` | K7, D2, D4, D12 | D6, D8 to D11, D13 to D16 | D19, D20, X1, X2, X4 |
| `Decode.init(upstream:decoder:)` | K7, D1 | K7 (the output type from the context alone) | D19 with the initializer in place of the operator |
| `Decode.Failure` | K2 | D12 (an upstream that cannot fail) | K11, D20 |
| `Decode.upstream` | D1 | D1 from the initializer | D17 |
| `TopLevelEncoder`, `.Output`, `.encode(_:)` | K8, T1 | K9, E5, E18, T3 | K10, T4, T5, X1 |
| `TopLevelDecoder`, `.Input`, `.decode(_:from:)` | K8, T2 | K9, D5, D6, D15, D16, T3 | K10, T4, X1, X2 |

## Ended the process

Calls that ended the oracle host's process, so that the oracle kept no golden of them. Nothing
here is taken from the host's log (R66). A precondition is written as a property of the receiver
and of the call, never as the recorded values, and an implementation ends the process on exactly
that precondition, by a check of its own that names it, and on nothing narrower or wider (R64).

E1. An overflow under `dropOldest` with nothing stored.
- Recorded call (the first oracle run of this area, 2026-11-29; the probe that made it was
  removed): the manual upstream calls `receive(_:)` with the element 7 on the inner of
  `buffer(size: 0, prefetch: .byRequest, whenFull: .dropOldest)`. State of the receiver: one
  downstream attached, without demand; the link handed over and asked for `unlimited`; the
  downstream holds its subscription and has requested nothing; no element was sent before, so
  nothing is stored. The same probe had recorded the subscription and the hand-over before the
  send, and those did not end the process.
- Precondition: the buffering strategy is `dropOldest`, and an element arrives that is an
  overflow (the number of stored elements is `size` or more, as "Answers from the oracle" has it)
  while no element is stored, after its upstream's subscription arrived and before the downstream
  cancelled or received a completion, as in every recorded call; a finish that waits for demand
  does not keep the element from it (the call of B68 (a)). With the answers of the first run this is the same as: the strategy
  is `dropOldest`, the size is zero or below, and an element arrives in that state. The other
  states are under "Not probed".
- Where it comes from: no page states it. [BScases] says that `dropOldest` discards the oldest
  element in the buffer and says nothing of a buffer that holds none. The recorded call meets the
  precondition, and no golden contradicts it: in every golden in which an element overflows under
  `dropOldest` (B17, B19, B24, B37, B44, B48, X3) at least one element is stored, and the goldens
  of an overflow with nothing stored (B38, B40) are of `dropNewest` and `customError`, which
  drop the element or run the closure.
- What the recorded call does not show: the precondition does not mention the prefetch strategy,
  the downstream's demand, or whether the size is zero or negative, while the one recorded call
  is of `byRequest`, no demand, and size 0. The other states meet the precondition as it is
  written; they were reached only by analogy with the recorded one until they became the inputs
  of B52 (with demand), B53 (`keepFull`), and B54 (a negative size); the calls below
  record that each of them ended the process too.
- Recorded calls of the run of 2026-12-06, each the last step of its probe (the probes were then
  changed to stop one step short, or removed where an existing probe already stops there):
  B52, the same publisher and call with the downstream holding demand of `unlimited`; B53,
  `buffer(size: 0, prefetch: .keepFull, whenFull: .dropOldest)`, the link handed over, the
  downstream without demand, the element 7 sent; B54, `buffer(size: -1, prefetch: .byRequest,
  whenFull: .dropOldest)`, the link handed over, the element 7 sent, once without and once with
  demand of `unlimited`. In each, nothing was stored. All meet the precondition as written, so
  the precondition now rests on records of both prefetch strategies, of demand and no demand,
  and of a size of zero and a negative size, and it does not mention any of them.
- Recorded call of a later run of 2026-12-06 (B68 (a), the probe removed): the same publisher,
  the downstream without demand, the link handed over, a finish sent by the manual upstream and
  held for want of demand (as B50 records), then the element 7 sent. Nothing was stored. Until
  then the precondition had excluded a waiting completion; it now covers a waiting finish, and
  still not a completion that went out, which no call reached. The sends of B68 (b), after the
  downstream cancelled, and (c), before the upstream's subscription, did not end the process.
- Bounds: one step short of the call, with `dropOldest` itself, B50 (the same publisher
  subscribed, handed its link, sent a finish or nothing); the nearest state in which the same
  call is no overflow, B51 (size 1, nothing stored after a delivery); the nearest other inputs in
  the same state, B38 (`dropNewest` and `customError` at size 0, without demand and, for
  `dropNewest`, with demand), B55 (`customError` at size 0 with demand), B40 (`dropNewest` at
  size -1), and B37 (`dropOldest` at size 1, one element stored at the overflow); one step short
  in the states of the calls of 2026-12-06, B50 with demand (for B52), B53 (`keepFull` at size 0,
  subscribed and handed its link), and B54 (size -1, subscribed and handed its link, without and
  with demand); one step short of the call behind a waiting finish, B50; the same call in the
  states the precondition leaves out (after a cancel, before the upstream's subscription), B68
  (b) and (c).

E2. A subscription to operators after a `byRequest` buffer whose upstream fails inside the
buffer's first request.
- Recorded call (the fuzz case s14256 of the run of the seeds 10000 to 39999,
  `fuzz/Combine/README.md`): `subscribe(_:)` of the case's subscriber to the chain
  `CurrentValueSubject` with the value 6, `tryMap` whose closure throws for an even element,
  `buffer(size: 2, prefetch: .byRequest, whenFull: .dropOldest)`, `removeDuplicates`, `filter`.
  The process ended as the subscriber was attached; nothing was sent through the subject
  afterwards.
- Precondition: none is stated of the buffer. What the other cases of the same runs show is that
  the buffer does not end the process in this state: in s8200 (the same subject and `tryMap`,
  `prefix`, a `byRequest` buffer with `dropNewest` as the last operator) the subscriber logged
  the failure and then its subscription and the run went on. The buffer asks its upstream for
  `unlimited` before it hands the downstream a subscription (B3, B6), the subject answers that
  request with its value, `tryMap` throws, and the failure passes the buffer at once (B28, B29),
  so that what follows the buffer receives a completion before a subscription. For
  `removeDuplicates`, which stands right after the buffer in s14256, that is the precondition of
  E1 in `docs/spec/Combine/Filtering.md`, and the end of the process is taken to be that
  operator's, on that precondition. Nothing a public API returned in s14256 tells
  `removeDuplicates` from `filter`; B62 runs each alone.
- Recorded call of the run of 2026-12-06 (B62): `subscribe(_:)` of the probe's downstream, with
  demand of `unlimited`, to the same subject, `tryMap`, and buffer followed by
  `removeDuplicates()` alone. The process ended as the downstream was attached. The same chain
  with `filter { _ in true }` alone in place of `removeDuplicates()` did not end it, and its
  golden shows the failure reaching the downstream before its subscription. This is consistent
  with the end of s14256 being `removeDuplicates`'s, on E1 of
  `docs/spec/Combine/Filtering.md`, and not the buffer's.
- What an implementation of this area does: the buffer ends the process on nothing here. It
  hands the failure on in the order B56 and B61 record: the failure, then the subscription, as
  in s8200.
- Bounds: the event alone, over the manual upstream, B56 (and B57 under `keepFull`, B58 and B59
  for an element and a finish, B60 with demand); the chain of the case one step short, with the
  downstream of the probe after the buffer, B61, with both dropping strategies, with `keepFull`,
  and with a value for which nothing throws; the chain with `filter` alone after the buffer, B62
  (the probe with `removeDuplicates` alone was removed after the call above).

## Not probed

Each of these would end the oracle host's process by what the pages say, cannot be compared
between two runs, or cannot be shown by a build that succeeds; or it is the inputs of an item
of a later run that would settle it, named in the entry. Where code must do something for
them, it takes the behavior the pages state, or the one they permit that assumes the least, as
written beside each (R62); the inputs that would settle the case are named.

- A buffer with a negative size under `keepFull`, subscribed and handed a subscription: by
  [keepFull] the buffer then asks the upstream for a number of elements equal to its size, and a
  demand of a negative number is a fatal error by the page of `Subscribers.Demand.max(_:)`
  (`docs/spec/Combine/Protocols.md`). Taken: the precondition "the prefetch strategy is
  `keepFull` and the size is below zero, at the moment the buffer would make its first request
  of the upstream" ends the process; making the publisher and reading its properties does not
  (B40 bounds the case with `byRequest`, B39 with size 0, B5 with size 1). Inputs that would
  settle it: `buffer(size: -1, prefetch: .keepFull, whenFull: .dropNewest)` over the manual
  upstream, subscribed, the link handed over.
- The closure of `customError` for a failure type of `Never` being called (K5): it cannot
  return. Taken: it is called where B20 shows the closure is called, whatever the failure type.
- Events from several threads at once (whether two deliveries can interleave, whether the closure
  or a coder can run twice at the same time): every probe runs on one thread. Taken: the stored
  elements and the demand are guarded so that one event of a subscription is handled at a time,
  and one thread at a time delivers to the downstream: an element that arrives while another
  thread delivers is stored (or handled by `whenFull`) and handed on by that thread; only an
  element sent from inside the downstream on the delivering thread goes on at once, as B65 shows.
- The overflow error of `customError` with demand left and nothing stored, after the send that
  set it (B55): whether a later request delivers it or it never goes out. Taken: a request made
  after the overflow releases the error, which then goes out once nothing is stored and the
  downstream has demand, as [BScases] says the strategy fails the publisher; a completion of the
  upstream or a later element does not release it (B22, B64). Settled by B66: a request
  delivers it, and a finish or a failure of the upstream in its place does not.
- What an element sent from inside the downstream's `receive(_:)` during a delivery (B65) makes
  the buffer return under `keepFull`, and a completion sent from there. Taken: under `keepFull`
  the nested send returns `max(1)` for the element it handed on and the request in progress asks
  for the elements it delivered itself; a finish sent from there waits behind what is stored, as
  at any other time. Settled by B67, except the finish: the nested send returns `max(1)` as
  taken, but a finish sent from there with demand left goes out at once, ahead of what is
  stored, and the delivery then goes on. Still open is such a finish when the downstream has no
  demand left. Taken: it waits behind what is stored, as at any other time. Inputs that would
  settle it: B67's finish with the downstream's request of `.max(1)` in place of `.max(3)`.
  Also open is the case where the request does not cover everything stored (B67 asks `.max(3)`
  with two stored, so it cannot tell the demand left after the element in delivery from the
  demand left after everything stored). Taken: what counts is the demand left after the element
  in delivery; the finish then goes out at once, and stored elements beyond the demand are never
  delivered. Inputs that would settle it: B67's finish with `.max(2)` and 7, 8 stored, and with
  `.max(2)` and 7, 8, 9 stored at size 3, each followed by a request of `.max(1)`.
- An element sent from inside the downstream's `receive(_:)` when the request equals the number
  stored (B65 and B67 ask `.max(3)` with two stored). Taken: as with demand left, the nested
  element is handed on at once whenever demand is left after the element in delivery, and a
  stored element the demand no longer covers stays stored. Inputs that would settle it: B65 and
  B67 with a request of `.max(2)` in place of `.max(3)`.
- An element behind a waiting finish that is no overflow of E1 (room left, or an overflow with
  elements stored under any strategy at a size of 1 or more): B68 (a) shows only the E1 case.
  Taken: the element is ignored, the closure of `customError` does not run, and the send returns
  `max(0)`. Inputs that would settle it: `buffer(size: 1, prefetch: .byRequest, whenFull:
  .customError)` without demand, 7 sent, a finish sent, then 8 sent; the same at size 2 with
  `dropNewest`, 7 sent, a finish, then 8 sent and a request of `.max(2)`.
- A request while the overflow error waits that leaves no demand after the stored elements,
  followed by demand returned from `receive(_:)` (B66 asks `.max(1)` with nothing stored; B20 and
  B21 have elements stored). Taken: any request made after the overflow releases the error, so
  the demand returned from `receive(_:)` delivers it in the same request. Inputs that would
  settle it: size 1, `byRequest`, `customError`, 7 stored, 8 overflows, a request of `.max(1)`,
  and the downstream returning `.max(1)` from its `receive(_:)` of 7.
- An element under `dropOldest` at a size of zero or below after the downstream received a
  completion: no call reached it (a finish waiting behind nothing goes out on the first request,
  B50). Taken: the element is ignored, as every element is after a completion went out (B22,
  B33), and the process does not end. Inputs that would settle it: the state of B50 after its
  request of `.max(1)`, then the element 7 sent.
- The conformances of Foundation's coders and everything the examples of [encode] and [decode]
  print (JSON text, a count of bytes, a date): outside this area. Nothing is taken; no
  declaration exists.
- What does not build: that `encode(encoder:)` is unavailable for an output that is not
  `Encodable`, that `BufferingStrategy` is not `Equatable`, that the two protocols have no primary
  associated type (`any TopLevelEncoder<String>`), and that `Publishers.Encode` and
  `Publishers.Decode` have no public property for the coder. A compile probe shows only that a
  use builds. Taken: the declarations are as the pages show them, with nothing the pages do not
  list.
- The texts `String(describing:)` gives for the three publisher structures and for a
  `customError` case: no page lists them, and they hold closures or types of the probe.
- A coder that calls back into the stream from inside `encode(_:)` or `decode(_:from:)` (cancels
  the subscription or sends the next element): no page speaks of it. Taken: the coder is called
  without a lock of the operator held, so that such a call behaves as the same call made from the
  downstream's `receive(_:)` (E23).
- The hash value of a `PrefetchStrategy` as a number: it differs between runs; only S2's
  comparisons are recorded.
- For `encode` and `decode`: a request after the upstream completed, and a subscription that
  arrives after a completion passed on before any subscription (E16). Taken: the request is not
  passed on, and the subscription is cancelled. Inputs that would settle them: E11 followed by a
  request and the link's log; E16's finish followed by the hand-over of the link.
