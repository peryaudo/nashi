<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Debugging

Spec memo for the four operators the `Publisher` page groups under "Debugging"
(`handleEvents(receiveSubscription:receiveOutput:receiveCompletion:receiveCancel:receiveRequest:)`,
`print(_:to:)`, `breakpoint(receiveSubscription:receiveOutput:receiveCompletion:)`,
`breakpointOnError()`) and for the three structures they return (`Publishers.HandleEvents`,
`Publishers.Print`, `Publishers.Breakpoint`) with their initializers, type aliases, and properties
(PROMPT.md §7.6 step 2). Every statement under "Documented behavior" is an own-words summary of
the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
states the inputs that make the open answers differ and the value that tells them apart. The
oracle has run the public probes of this area; what their goldens answer is under "Answers of
the oracle run", each with the public probe that shows it.

The area is taken as far as its calls do not stop the process (`BACKLOG.md`): a breakpoint
closure that returns `true` and a failure that reaches `breakpointOnError()` are documented and
listed under "Not probed", and nothing under "Unspecified" makes either happen.

## Sources

Fetched 2026-11-29, one page at a time, 1.5 seconds apart. The developer.apple.com pages were read
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Publisher] | https://developer.apple.com/documentation/combine/publisher (the topic group "Debugging", which lists the four operators and nothing else) |
| [handleEvents] | https://developer.apple.com/documentation/combine/publisher/handleevents(receivesubscription:receiveoutput:receivecompletion:receivecancel:receiverequest:) |
| [print] | https://developer.apple.com/documentation/combine/publisher/print(_:to:) |
| [breakpoint] | https://developer.apple.com/documentation/combine/publisher/breakpoint(receivesubscription:receiveoutput:receivecompletion:) |
| [onError] | https://developer.apple.com/documentation/combine/publisher/breakpointonerror() |
| [HE] | https://developer.apple.com/documentation/combine/publishers/handleevents |
| [HEinit] | https://developer.apple.com/documentation/combine/publishers/handleevents/init(upstream:receivesubscription:receiveoutput:receivecompletion:receivecancel:receiverequest:) |
| [HEmembers] | the pages `output`, `failure`, `upstream`, `receivesubscription`, `receiveoutput`, `receivecompletion`, `receivecancel`, `receiverequest` under https://developer.apple.com/documentation/combine/publishers/handleevents/ |
| [PR] | https://developer.apple.com/documentation/combine/publishers/print |
| [PRinit] | https://developer.apple.com/documentation/combine/publishers/print/init(upstream:prefix:to:) |
| [PRmembers] | the pages `output`, `failure`, `upstream`, `prefix`, `stream` under https://developer.apple.com/documentation/combine/publishers/print/ |
| [BP] | https://developer.apple.com/documentation/combine/publishers/breakpoint |
| [BPinit] | https://developer.apple.com/documentation/combine/publishers/breakpoint/init(upstream:receivesubscription:receiveoutput:receivecompletion:) |
| [BPmembers] | the pages `output`, `failure`, `upstream`, `receivesubscription`, `receiveoutput`, `receivecompletion` under https://developer.apple.com/documentation/combine/publishers/breakpoint/ |

Requests that answered 404, so that no page exists for the name: `receive(subscriber:)` under
each of `publishers/handleevents`, `publishers/print`, and `publishers/breakpoint`.

The article https://developer.apple.com/documentation/combine/processing-published-elements-with-subscribers
was read for a mention of these operators and has none.

Statements about `Publisher`, `Subscriber`, `Subscription`, `Subscribers.Demand` and its
`description`, `Subscribers.Completion`, and `CombineIdentifier` rest on
`docs/spec/Combine/Protocols.md`; about `sink`, `AnyCancellable`, `Just`, `Empty`, and `Fail` on
`docs/spec/Combine/Sink.md`; about subjects and `eraseToAnyPublisher()` on
`docs/spec/Combine/Subjects.md`; about sequence publishers on `docs/spec/Combine/Sequence.md`;
about `map` on `docs/spec/Combine/Mapping.md`; about `catch` on
`docs/spec/Combine/ErrorHandling.md`; about `share()` on `docs/spec/Combine/Connectable.md`; about
`Future` on `docs/spec/Combine/Future.md`. What earlier oracle runs recorded of calls that end the
process (a request for no elements, an element before the subscription or beyond the demand, a
second subscription to one subscriber) is in the sections "Ended the process" and "Not probed" of
those memos; the items below that come near such a call say so.

`TextOutputStream` is a protocol of the Swift standard library, which the official toolchain
supplies; its one requirement is the mutating method `write(_:)` that takes a `String`, and
`String` itself conforms to it (https://developer.apple.com/documentation/swift/textoutputstream).
Nothing of it is declared by this area.

## Scope

- In: the 35 entries `api-docs/Combine.json` lists under the area `Combine/Debugging`: 4 methods
  of `Publisher`, 3 structures, 3 conformances, 6 type aliases, 3 initializers, 13 properties, and
  3 methods (`receive(subscriber:)` of each structure).
- Availability: everything from iOS 13 (iPadOS 13, Mac Catalyst 13, macOS 10.15, tvOS 13,
  watchOS 6, visionOS 1). Nothing is deprecated and nothing is marked beta.
- Out: what the console shows (the standard output of the process is never recorded); the
  debugger, the signal `SIGTRAP`, and what a process does when it receives it; `Swift.print`;
  `CustomStringConvertible` and the other description protocols of the standard library, which
  are used only as inputs.

### The declarations

`Publishers.HandleEvents` [HE] is a structure with one generic parameter, `Upstream`, which is a
`Publisher`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output`, `Failure` | type aliases for `Upstream.Output` and `Upstream.Failure` | [HEmembers] |
| `init(upstream:receiveSubscription:receiveOutput:receiveCompletion:receiveCancel:receiveRequest:)` | `upstream` of type `Upstream`, then five optional closures; the first four are shown with the default `nil`, the last, `receiveRequest`, is shown without a default | [HEinit] |
| `upstream` | a `let` of type `Upstream` | [HEmembers] |
| `receiveSubscription` | a `var`, an optional closure that takes `any Subscription` and returns nothing | [HEmembers] |
| `receiveOutput` | a `var`, an optional closure that takes an `Output` and returns nothing | [HEmembers] |
| `receiveCompletion` | a `var`, an optional closure that takes a `Subscribers.Completion<Failure>` and returns nothing | [HEmembers] |
| `receiveCancel` | a `var`, an optional closure without parameters that returns nothing | [HEmembers] |
| `receiveRequest` | a `var`, an optional closure that takes a `Subscribers.Demand` and returns nothing | [HEmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, for a subscriber whose `Input` is `Upstream.Output` and whose `Failure` is `Upstream.Failure` | [HE] ("Conforms To") |

`Publishers.Print` [PR] is a structure with one generic parameter, `Upstream`, which is a
`Publisher`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output`, `Failure` | type aliases for `Upstream.Output` and `Upstream.Failure` | [PRmembers] |
| `init(upstream:prefix:to:)` | `upstream` of type `Upstream`; `prefix`, a `String` without a default; the label `to` with the inner name `stream`, an optional `any TextOutputStream` with the default `nil` | [PRinit] |
| `upstream` | a `let` of type `Upstream` | [PRmembers] |
| `prefix` | a `let` of type `String` | [PRmembers] |
| `stream` | a `let` of type `(any TextOutputStream)?` | [PRmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, as above | [PR] ("Conforms To") |

`Publishers.Breakpoint` [BP] is a structure with one generic parameter, `Upstream`, which is a
`Publisher`. The only protocol its page lists under "Conforms To" is `Publisher`.

| Member | Declaration as the page shows it | Source |
|---|---|---|
| `Output`, `Failure` | type aliases for `Upstream.Output` and `Upstream.Failure` | [BPmembers] |
| `init(upstream:receiveSubscription:receiveOutput:receiveCompletion:)` | `upstream` of type `Upstream`, then three optional closures that return `Bool`, each with the default `nil` | [BPinit] |
| `upstream` | a `let` of type `Upstream` | [BPmembers] |
| `receiveSubscription` | a `let`, an optional closure that takes `any Subscription` and returns `Bool` | [BPmembers] |
| `receiveOutput` | a `let`, an optional closure that takes an `Upstream.Output` and returns `Bool` | [BPmembers] |
| `receiveCompletion` | a `let`, an optional closure that takes a `Subscribers.Completion<Failure>` and returns `Bool` | [BPmembers] |
| `receive(subscriber:)` | no page; the requirement of `Publisher`, as above | [BP] ("Conforms To") |

The four methods of `Publisher`:

| Method | Declaration as the page shows it | Source |
|---|---|---|
| `handleEvents(...)` | five optional closures with the labels and types of the properties of `HandleEvents` (over `Self.Output` and `Self.Failure`), every one with the default `nil`; returns `Publishers.HandleEvents<Self>` | [handleEvents] |
| `print(_:to:)` | an unlabeled `String` with the inner name `prefix` and the default `""`; the label `to` with the inner name `stream`, an optional `any TextOutputStream` with the default `nil`; returns `Publishers.Print<Self>` | [print] |
| `breakpoint(...)` | three optional closures with the labels and types of the properties of `Breakpoint` (over `Self.Output` and `Self.Failure`), every one with the default `nil`; returns `Publishers.Breakpoint<Self>` | [breakpoint] |
| `breakpointOnError()` | no parameters; returns `Publishers.Breakpoint<Self>` | [onError] |

### Decisions taken from the pages

To be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file.

- `receive(subscriber:)` of the three structures has no page; the entries cite the requirement of
  `Publisher`, with a `where` clause written from the two type aliases.
- The initializer of `HandleEvents` is entered and declared as [HEinit] shows it, with no default
  for `receiveRequest`, although the operator and the four parameters before it have one. The
  oracle's build settled K4 (see "Answers of the oracle run"): the declaration and `api-docs`
  keep no default there (R28).
- The five closures of `HandleEvents` are declared `var` and those of `Breakpoint` `let`, as the
  pages show them.
- No conformance other than `Publisher` is declared for any of the three structures (no
  `Equatable`, no `Sendable`), and no member the pages do not list.
- No closure parameter is marked `@escaping`: each is an optional of a function type, which is
  escaping already, and the pages show none marked.
- Declared in `Sources/Combine/PublishersHandleEvents.swift`, `PublishersPrint.swift`, and
  `PublishersBreakpoint.swift`, and implemented there from the answers of the oracle run; no
  member of the three structures or their operators is left as `nashiUnimplemented`.

## Documented behavior

### handleEvents and Publishers.HandleEvents

- The operator returns a publisher that runs the closures it was given when the events of
  publishing occur; it is meant for looking at elements as they pass through the stages of a
  publisher's life [handleEvents] [HE].
- Each of the five closures is optional and is `nil` when the argument is left out
  [handleEvents].
- `receiveSubscription` runs when the publisher receives the subscription from its upstream
  [handleEvents] [HEinit] [HEmembers]. The example reads the `combineIdentifier` of the
  subscription the closure is handed [handleEvents].
- `receiveOutput` runs when the publisher receives a value from its upstream [handleEvents]
  [HEinit] [HEmembers].
- `receiveCompletion` runs when the upstream ends, normally or with an error [handleEvents]
  [HEmembers]; [HEinit] words it as the publisher receiving the completion from its upstream.
- `receiveCancel` runs when the downstream cancels publishing [handleEvents] [HEinit]
  [HEmembers].
- `receiveRequest` runs when the publisher receives a request for more elements [handleEvents]
  [HEinit] [HEmembers].
- `upstream` is the publisher the elements come from [HEinit] [HEmembers]; the five properties
  are the five closures, each described by its page as the parameter of the same name is
  [HEmembers]. `Output` and `Failure` are those of the upstream [HEmembers].
- The example [handleEvents] attaches all five closures to the sequence publisher of the range
  0 through 2 and subscribes with `sink(receiveValue:)`. The output it shows, in order: the
  request closure once, with a demand whose `description` is `unlimited`; then the subscription
  closure once; then the output closure three times, with 0, 1, and 2; then the completion
  closure once. The cancel closure does not appear. So as documented the request of the sink is
  seen before the subscription closure runs, and a stream that ends by itself does not run the
  cancel closure. The identifier the example prints for the subscription differs from run to run
  and is not a value to compare.
- No page says in so many words that elements, completions, requests, and cancellation pass
  through unchanged; the summaries describe a publisher that only runs closures beside the
  events. The items under H record it.

### print and Publishers.Print

- The operator returns a publisher that writes a log message for every publishing event
  [print]. [PR] lists the events as: a subscription, a value, a normal completion, a failure, and
  a cancellation. Requests are not in that list, but the example of [print] shows a line for one.
- `prefix` is a string put before every message; in the operator it defaults to the empty string
  [print] [PRinit] [PRmembers]. The initializer has no default for it [PRinit].
- `stream` receives the messages; when it is `nil`, which is the default, they go to the console;
  a stream of the caller sends them elsewhere [print]. The page of the property has no text
  [PRmembers], and [PRinit] does not describe the parameter.
- `upstream` is the publisher the elements come from; `Output` and `Failure` are those of the
  upstream [PRinit] [PRmembers].
- The example [print] logs the sequence publisher of a closed range of two integers with the
  prefix `Logged a message`, a `nil` stream, and `sink(receiveValue:)`. Each line it shows is the
  prefix, a colon, a space, and then one of these, in this order:
  - `receive subscription: (` + a text for the subscription + `)`
  - `request unlimited`
  - `receive value: (` + the text of the element + `)`
  - `receive finished`
- That example cannot be the literal output of its code: it shows one value line for a range of
  two elements, and the text it shows for the subscription is a half-open range that ends before
  the second element. The shapes of the lines are taken as documented; the texts between the
  parentheses and the number of lines are for the simulator to decide (PROMPT.md §3; items P2, P4,
  P22).
- The pages show no line for a failure, a cancellation, a finite demand, or an empty prefix.

### breakpoint, breakpointOnError, and Publishers.Breakpoint

- `breakpoint` returns a publisher that raises a debugger signal when a closure it was given
  says that the process should stop in the debugger [breakpoint] [BP].
- `receiveSubscription` runs when the publisher receives a subscription, `receiveOutput` when it
  receives a value (from the upstream [BPinit]), `receiveCompletion` when it receives a
  completion. Each returns `true` to have `SIGTRAP` raised and `false` to continue [breakpoint]
  [BPinit] [BPmembers].
- When any of the closures returns `true`, the publisher raises `SIGTRAP`, which stops the
  process in the debugger; otherwise it passes values and completions through as they are
  [breakpoint] [BP].
- The three closures are optional and default to `nil`, in the operator and in the initializer
  [breakpoint] [BPinit].
- The example [breakpoint] puts a breakpoint with only an output closure behind a passthrough
  subject of optional strings and a sink; the closure returns `true` for one particular string,
  and sending that string stops the app in the debugger. What the example shows as printed is the
  debugger's report of the signal, with the remark that the console may show a stack trace too;
  it shows nothing printed by the sink.
- `breakpointOnError()` returns a publisher that raises `SIGTRAP` when the upstream fails with an
  error, which stops the process in the debugger; otherwise it passes values and completions
  through as they are [onError]. Its result is a `Publishers.Breakpoint<Self>` [onError]; no page
  says what the three properties of that publisher hold.
- The example [onError] puts `breakpointOnError()` behind a `tryMap` whose closure always throws,
  behind a passthrough subject; sending one string makes the `tryMap` send a failure, and the
  operator stops the app in the debugger on receiving it.
- `upstream` is the publisher the elements come from; `Output` and `Failure` are those of the
  upstream [BPinit] [BPmembers].
- Nothing is said of requests and cancellation: the publisher has no closure for either.

## Means of observation

Everything runs on the thread of the probe; no time passes, and nothing of Dispatch, Foundation's
timers, or the network is used. Nothing recorded is read from the console.

- "The manual upstream": a publisher of the probe, a class, that logs every
  `receive(subscriber:)` it gets and keeps each subscriber without handing it anything; when the
  probe tells it to, it hands a kept subscriber a "link"; the probe calls a kept subscriber's
  three methods directly and records what `receive(_:)` returns (as the `description` of the
  `Subscribers.Demand`). Its output is `Int` and its failure "the error" unless stated.
- "The link": a subscription of the probe, a class, that logs `request(_:)` (with the
  `description` of the demand) and `cancel()` and does nothing else. It is
  `CustomStringConvertible` with the description `LINK` (a second link of one probe: `LINK2`), so
  that no text recorded for it holds a module name or an address.
- "The downstream": a subscriber of the probe, a class, that logs its three methods, keeps the
  subscription, requests only when the probe tells it to, and returns from `receive(_:)` the
  demand the probe set (`.none` unless an item says otherwise). "With demand" means that it
  requests `.unlimited` inside `receive(subscription:)`; "without demand" that it requests
  nothing until the item says so. Where more than one downstream is attached, each has its own
  log and is recorded under its own key, and nothing recorded depends on which of them was served
  first (R65).
- "The shared log": one array of texts of the probe to which the manual upstream, the link, the
  downstream, every closure given to an operator of this area, and the text stream each append a
  short text when called (`up.receive`, `link.request max(2)`, `link.cancel`, `down.subscription`,
  `down.value 7`, `down.finished`, `closure.output 7`, `write`, and the like). An item that asks
  for "the order" records this array.
- "The closures": closures given to `handleEvents` or `breakpoint` that append to the shared log
  and count their calls; those of `breakpoint` always return `false`. A closure handed a
  subscription records, where an item asks, that subscription's `combineIdentifier` compared with
  that of the link and `String(describing:)` of it.
- "The text stream": a final class of the probe that conforms to `TextOutputStream`; its
  `write(_:)` appends the string it is given to an array of the object, as one piece, and appends
  `write` to the shared log. "The text" of an item is the pieces joined; "the lines" are the text
  split at line feeds, recorded as an array together with whether the text ends with a line feed;
  "the pieces" are the array itself.
- "The value stream": a structure of the probe that conforms to `TextOutputStream`; its
  `write(_:)` appends the string to an array stored in the structure and, to a box (a class) that
  all copies share, appends the string and the number of pieces the copy written to held before
  the call.
- "The error": an enumeration of the probe that conforms to `Error`, with the cases `first` and
  `second`, without a description of its own. "The described error": a structure of the probe
  that conforms to `Error`, `CustomStringConvertible` (description `E-DESC`), and
  `CustomDebugStringConvertible` (debug description `E-DEBUG`).
- "The described value": a structure of the probe that is `CustomStringConvertible` (description
  `V-DESC`) and `CustomDebugStringConvertible` (debug description `V-DEBUG`). No element, error,
  or subscription whose text is recorded is of a type of the probe without a description of its
  own: the text of such a value can hold the name of the module the probe was built into.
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
and 9; the prefix of a print publisher is `P` and its stream one text stream; the publisher under
test, the manual upstream, the link, and every downstream are held in variables until the end of
the probe.

A call that came near an end of the process in another area (a request of `.none`, a second
subscription to one subscriber, an element before the subscription or beyond the demand) is,
where an item asks for it, the last statement of a probe that observes nothing else after it and
that has recorded everything before it; such items say "last step, alone" (R64).

No item calls a breakpoint closure that returns `true`, lets a failure reach
`breakpointOnError()`, installs a signal handler, or redirects the standard output.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `p.handleEvents()` builds with no argument; whether a call with each one of the
  five labels alone builds; whether a call with all five builds; whether the result can be
  assigned to a variable of the type `Publishers.HandleEvents<Just<Int>>` for a `Just<Int>`;
  whether the operator with all five arguments can be assigned to a variable of the function type
  that takes the five optional closures in order and returns that structure. The build decides;
  `api-docs` is corrected from a diagnostic (R28).
- K2. Which parameter a single trailing closure of `handleEvents` binds to: `p.handleEvents { _
  in }` over a `Just<Int>` subscribed with a sink that receives the element. If it builds, the
  counters of a closure written so that it can stand for any of the one-parameter closures
  (`{ _ in counter += 1 }`) cannot tell them apart, so the probe instead records, through
  `Publishers.HandleEvents`'s five properties, which of them is not `nil`. If it does not build
  on the oracle, there is nothing to record and the item is closed by the diagnostic.
- K3. Whether `Publishers.HandleEvents<Just<Int>>.Output` is `Int` and `.Failure` is `Never` (a
  value of each assigned to a variable of the alias); the same for `Publishers.Print` and
  `Publishers.Breakpoint`. The build decides.
- K4. Whether the initializer of `HandleEvents` can be called with `upstream:` alone, without
  `receiveRequest:` (the page shows no default for that one parameter), and with `upstream:` and
  `receiveRequest:` only. The second must build by [HEinit]; whether the first builds on the
  oracle decides whether the declaration has a default there (R28). The properties of the
  publisher so made (which are `nil`) are recorded where it builds.
- K5. Whether the five closure properties of a `HandleEvents` held in a `var` can be assigned
  (each is a `var` by its page), and whether each can be read into a variable of its optional
  function type; whether `upstream` can be read into a variable of the upstream's type. The build
  decides.
- K6. Whether `p.print()`, `p.print("P")`, `p.print(to: s)`, and `p.print("P", to: s)` build and
  give a `Publishers.Print<Just<Int>>` for a `Just<Int>`; whether
  `Publishers.Print(upstream: p, prefix: "P")` builds without `to:` and
  `Publishers.Print(upstream: p, prefix: "P", to: s)` with it; whether the operator can be
  assigned to a variable of the function type `(String, (any TextOutputStream)?) ->
  Publishers.Print<Just<Int>>`. The build decides.
- K7. Whether the stream argument accepts, without a written conversion, an instance of a class
  that conforms to `TextOutputStream`, an instance of a structure that conforms, a `String`, and
  `nil`; whether `stream` of the publisher can be read into a variable of the type
  `(any TextOutputStream)?` and `prefix` into a `String`. The build decides.
- K8. Whether `p.breakpoint()` builds with no argument, with each one of the three labels alone,
  and with all three; whether `Publishers.Breakpoint(upstream: p)` builds with the upstream
  alone; whether the three properties can be read into variables of their optional function
  types, with `receiveOutput` as `((Int) -> Bool)?` for a `Just<Int>`; whether
  `p.breakpointOnError()` can be assigned to a variable of the type
  `Publishers.Breakpoint<Just<Int>>`, also though the failure of `Just` is `Never`. The build
  decides.
- K9. Whether `eraseToAnyPublisher()` of each of the three structures over a
  `PassthroughSubject<Int, TheError>` is an `AnyPublisher<Int, TheError>`; whether the four
  operators can be chained in one expression in any order. The build decides.

### H: handleEvents

Publisher under test: `handleEvents` over the manual upstream with all five closures, unless
stated.

Before a subscriber
- H1. Whether anything happens when the operator is called and until a subscriber arrives: the
  counters of the five closures and the manual upstream's log, read after the operator returned
  (nothing; or a subscription to the upstream already).
- H2. What the properties of the publisher the operator returned hold: for a call with all five
  closures, whether each property is not `nil` and whether calling each one runs the closure
  given (its counter, and for `receiveOutput` and `receiveRequest` the argument it logged); for a
  call with no argument, whether all five are `nil`; for a call with only `receiveCancel`, which
  are `nil`; whether `upstream` is the publisher the operator was called on (for the manual
  upstream, by identity).
- H3. Whether a publisher made with the initializer behaves as the one the operator returns: the
  order for one subscription, one request, one element, and a normal end, with each.
- H4. Whether a closure assigned to a property after the publisher was made is the one that runs:
  `receiveOutput` of a copy held in a `var` is replaced before a subscriber is attached, and the
  element then runs the old closure, the new one, or both (two counters). And whether a
  replacement made after a subscriber was attached reaches that subscriber: the same two counters
  for an element sent after the assignment to the variable the subscriber was attached from.
- H5. Whether a publisher whose five closures are all `nil` still passes everything on: the order
  for a subscription, a request of `.max(2)`, two elements, and a normal end.

At the subscription
- H6. What the operator subscribes to the upstream: the downstream itself or an object of its
  own; everything listed under "Means of observation" for the inner.
- H7. What the downstream receives as its subscription: the link itself or an object of the
  operator, and whether that object is the inner; everything listed for a subscription.
- H8. What the subscription closure is handed: the link itself (its identifier equals the
  link's, its text is `LINK`) or an object of the operator (then its text and whether its
  identifier equals that of the subscription the downstream receives).
- H9. The order of the subscription closure and the downstream's `receive(subscription:)`, with a
  downstream without demand.
- H10. Whether the downstream is handed anything between `subscribe(_:)` and the moment the
  manual upstream hands over the link: the downstream's log and the counters read in between
  (nothing; or a subscription of the operator's own, and then whether the subscription closure
  has run).
- H11. The order of the request closure and the subscription closure when the downstream
  requests inside `receive(subscription:)` (a downstream with demand): the order. The example of
  [handleEvents] has the request closure first.
- H12. The documented example with fixed texts: the sequence publisher of the array `[0, 1, 2]`,
  all five closures, `sink(receiveValue:)`; the subscription closure logs a fixed text and not
  the identifier. The order of the closure calls, with the demand's `description` and the
  elements. Decides whether the order of the page (request, subscription, three outputs,
  completion, no cancel) holds.
- H13. An element sent by the manual upstream before it handed over the link, to a downstream
  that so far received nothing: whether the output closure runs and whether the downstream
  receives the element. Last step, alone.
- H14. A second link handed over by the manual upstream after the first: whether the subscription
  closure runs again, whether the second link is cancelled, and whether the downstream is handed
  a second subscription. Last step, alone.

Requests
- H15. The order of the request closure and the link's `request(_:)` for one request of
  `.max(2)` by the downstream, and the demand each of them saw.
- H16. Requests in steps: `.max(1)`, `.max(3)`, `.unlimited`, and `.max(1)` again; the demands
  the closure saw and the demands the link saw (each as made; or summed; or none after
  `.unlimited`).
- H17. The demand the downstream returns from `receive(_:)`: with the downstream set to return
  `.max(2)`, what the manual upstream gets back from `receive(_:)` for an element (`max(2)`
  unchanged, or something else), and whether the request closure runs for it (its counter before
  and after the element).
- H18. A request of `.none` by the downstream: whether the request closure runs (its counter is
  recorded by the closure into the shared log before anything else happens) and whether the link
  sees it. Last step, alone.

Elements
- H19. The order of the output closure and the downstream's `receive(_:)` for one element, and
  whether the element the closure saw and the one delivered are the one sent.
- H20. An element sent without any request by the downstream: whether the output closure runs
  and whether the element is delivered.
- H21. Over the sequence publisher of `[1, 2, 3]` with a downstream that requests `.max(2)`: the
  elements the output closure saw, the demands the request closure saw, and whether the
  completion closure ran (the sequence still owes an element).

Completion
- H22. The order of the completion closure and the downstream's `receive(completion:)`, for a
  normal end and for a failure with `first`; what the closure was handed (the case, and for a
  failure the error).
- H23. Whether the cancel closure runs when the stream ends by itself: its counter after a normal
  end and after a failure (the example of [handleEvents] shows none for a normal end).
- H24. What happens after a normal end: an element and then a second completion sent by the
  manual upstream (whether the output and completion closures run again and whether the
  downstream receives them); then a request of `.max(1)` and a cancel by the downstream (whether
  the request and cancel closures run and whether the link sees the calls). The order.
- H25. A normal end without any element (the manual upstream completes at once after the link;
  and separately `Empty<Int, Never>` with a sink): which closures ran, in which order.

Cancellation
- H26. The order of the cancel closure and the link's `cancel()` when the downstream cancels the
  subscription it received.
- H27. Two cancels in a row and then a request of `.max(1)`: how often the cancel closure ran,
  how often the link saw `cancel()`, and whether the request closure ran and the link saw the
  request.
- H28. What happens after a cancel: an element and then a normal end sent by the manual upstream;
  whether the output and completion closures run and whether the downstream receives them.
- H29. Cancellation through `sink`: a passthrough subject, all five closures, `sink`; the
  `AnyCancellable` is cancelled with `cancel()`, and in a second probe released without a call;
  the order of the closure calls, and how often the cancel closure ran.

Lifetimes and several subscribers
- H30. Whether the downstream and an object only the output closure captures are released: weak
  references read after a cancel, and after a normal end, with the manual upstream still holding
  the inner; and read again after the manual upstream dropped it.
- H31. Two downstreams attached to one `handleEvents` publisher over one manual upstream, each
  handed its own link, each sent its own elements (7 to the first, 8 to the second) and
  completed: the counters of the closures, and each downstream's log under its own key.
- H32. A closure that uses the subscription it was handed: the subscription closure stores what
  it is handed; the output closure, on the element 8, calls `cancel()` on it. Whether the cancel
  closure runs, whether the link sees the cancel, whether the element 8 is still delivered, and
  whether 9 is. In a second probe the stored subscription is asked for `.max(1)` after the
  subscription was handed on, and the request closure's counter and the link's log are recorded.

With other publishers
- H33. A `PassthroughSubject<Int, TheError>` with all five closures and a sink: two elements and
  a failure with `second`; the order of the closure calls and of what the sink received.
- H34. A `CurrentValueSubject<Int, Never>` holding 7 with all five closures and a sink: whether
  the output closure runs for the current value, and its place in the order against the
  subscription and request closures.
- H35. Two `handleEvents` in a chain over the manual upstream, the one nearer the upstream
  logging `a.` and the other `b.` before each text: the order for a subscription, a request, an
  element, a normal end, and, in a second probe, a cancel.
- H36. `Just(7)`, `Fail<Int, TheError>(error: .first)`, and a `Future` fulfilled inside its
  closure with a success of 7, each with all five closures and a sink: the order of the closure
  calls for each.
- H37. `handleEvents` above `map { $0 * 2 }` and below it: the element the output closure sees in
  each place.
- H38. `handleEvents` above `share()` with two sinks attached to the share: how often the
  subscription closure and the output closure run for one element of a passthrough subject (only
  counters are recorded, R65).

### P: print

Publisher under test: `print("P", to:)` over the manual upstream with one text stream, unless
stated.

The lines
- P1. Whether anything is written when the operator is called and until a subscriber arrives: the
  pieces after the operator returned.
- P2. The line for a subscription: the lines after the manual upstream handed over the link. By
  the shape of [print] it is `P: receive subscription: (LINK)`.
- P3. The lines for requests: `.unlimited` (by [print]: `P: request unlimited`), `.max(1)`, and
  `.max(3)`; no page shows a finite one.
- P4. The line for an element, for each of these outputs: the integer 7 (by the shape of
  [print]: `P: receive value: (7)`); the string `a b`; the empty string; a string that holds a
  line feed; `Optional<Int>` holding 1 and holding nothing; the empty tuple; the described value
  (which of `V-DESC` and `V-DEBUG` appears); an array of two strings.
- P5. The line for a normal end (by [print]: `P: receive finished`).
- P6. The line for a failure, which no page shows: with the error `first`, and with the described
  error (which of `E-DESC` and `E-DEBUG` appears).
- P7. The line for a cancel by the downstream, which no page shows.
- P8. Whether a line is written for the demand the downstream returns from `receive(_:)`: the
  lines for one element with the downstream set to return `.max(2)`, against the lines with it
  set to return `.none`.
- P9. A request of `.none`: the line, and whether the link sees the request. Last step, alone.
- P10. Whether every line ends with a line feed and nothing else is written: whether the text
  after a subscription, a request, an element, and a normal end ends with a line feed, and the
  lines.
- P11. How a line reaches the stream: the pieces of one subscription line and one value line (one
  `write(_:)` with the whole line and its line feed; or the prefix, the message, and the line
  feed apart; or some other split).

The prefix
- P12. The empty prefix: the lines for a subscription, a request, an element, and a normal end
  with `print("", to:)`, and with `print(to:)`, where the prefix is the default (whether the
  colon and the space remain, or the line starts with the message).
- P13. Prefixes at the edges: a single space; `P:` (ending with a colon); a prefix with a line
  feed inside; a prefix with a character outside ASCII; the value line for each.
- P14. What `prefix`, `stream`, and `upstream` of the publisher hold: the prefix given, also the
  empty one from the default; the stream given, by identity for the text stream, and `nil` when
  none was given; the upstream by identity. From the operator and from the initializer.

The stream
- P15. The order of writing and passing on: the order for a subscription, a request of `.max(1)`,
  an element, a normal end, and, in a second probe, a cancel (whether `write` comes before the
  downstream or the link is called, for each event).
- P16. A stream that is a value: with the value stream, what the shared box holds after a
  subscription, an element, and a normal end (whether `write(_:)` is called at all, and whether
  the counts rise, so that one copy collects every line, or stay at zero, so that each line goes
  to a fresh copy); and the pieces stored in `stream` of the publisher, cast back to the
  structure, read afterwards.
- P17. A `String` as the stream: an empty string is given; after a subscription and an element,
  whether the downstream received both, and what `stream` of the publisher, cast to `String`,
  holds.
- P18. No stream: `print("P")` and `print()` over the manual upstream; only what the downstream
  and the link saw is recorded (a subscription, a request, an element, a normal end pass
  through). What the console received is not recorded.
- P19. Whether the stream is kept alive: a text stream that only the publisher holds; the weak
  reference to it read after the publisher's variable was dropped with a subscription still
  open, then after a cancel, and in a second probe after a normal end; each time with the manual
  upstream still holding the inner, and again after it dropped it.
- P20. Two downstreams attached to one print publisher over one manual upstream, each handed its
  own link and sent its own element (7 and 8), one after the other: the lines of the one stream,
  and each downstream's log under its own key.

Passing on
- P21. What the operator subscribes to the upstream, and what the downstream receives as its
  subscription (the link itself, or an object of the operator, and whether that is the inner):
  everything listed under "Means of observation" for both.
- P22. The documented example with a text stream:
  `(1...2).publisher.print("Logged a message", to: s).sink { _ in }`; the lines. Decides the two
  points on which the example of [print] cannot be literal (the text of the subscription, the
  number of value lines).
- P23. Requests in steps (`.max(1)`, `.max(3)`, `.unlimited`): the demands the link saw; and what
  the manual upstream gets back from `receive(_:)` when the downstream returns `.max(2)`.
- P24. An element sent without any request by the downstream: the lines, and whether the element
  is delivered.
- P25. Whether the downstream is handed anything between `subscribe(_:)` and the link, and
  whether anything is written in between: the downstream's log and the pieces read in between.
- P26. An element sent before the link was handed over: the lines, and whether the downstream
  receives it. Last step, alone.
- P27. A second link handed over after the first: the lines, whether the second link is
  cancelled, and whether the downstream is handed a second subscription. Last step, alone.
- P28. After a normal end: an element, a second completion, a request of `.max(1)`, and a cancel,
  in this order; the lines, what the downstream received, and what the link saw.
- P29. After a cancel: a second cancel, a request of `.max(1)`, an element, and a normal end, in
  this order; the lines, what the downstream received, and what the link saw.
- P30. Whether the downstream is released: a weak reference to it read after a cancel and, in a
  second probe, after a normal end, with the manual upstream still holding the inner, and again
  after it dropped it.

With other publishers
- P31. A `PassthroughSubject<Int, TheError>` with `print("P", to:)` and a sink: two elements, and
  then a failure with `second`; the lines (the text of the subscription is the subject's).
- P32. The same subject and sink, with the `AnyCancellable` cancelled after one element: the
  lines.
- P33. `Just(7)`, `Empty<Int, Never>()`, and `Fail<Int, TheError>(error: .first)`, each with
  `print("P", to:)` and a sink: the lines of each.
- P34. Two `print` in a chain over the manual upstream into one text stream, the one nearer the
  upstream with the prefix `a` and the other with `b`: the lines for a subscription, a request of
  `.max(1)`, an element, a normal end, and, in a second probe, a cancel.
- P35. `print` above `map { $0 * 2 }` and below it, into one stream with the prefixes `a` and
  `b`: the value lines for the element 7.
- P36. A `CurrentValueSubject<Int, Never>` holding 7 with `print("P", to:)` and a sink: the
  lines.

### B: breakpoint and breakpointOnError

Publisher under test: `breakpoint` over the manual upstream with the three closures, each
returning `false`, unless stated. No closure of any item returns `true`, and no failure is sent
through `breakpointOnError()`.

- B1. Whether anything happens when the operator is called and until a subscriber arrives: the
  counters of the closures and the manual upstream's log.
- B2. What the properties of the publisher hold: for a call with all three closures, whether each
  is not `nil` and whether calling it runs the closure given and gives its result (`false`; and,
  for a closure of the probe that returns `true` when called directly by the probe, `true`:
  calling a stored closure is not an event of a subscription); for a call with no argument,
  whether all three are `nil`; `upstream` by identity. From the operator and from the
  initializer.
- B3. What the properties of the publisher `breakpointOnError()` returns hold: whether
  `receiveSubscription`, `receiveOutput`, and `receiveCompletion` are `nil`; and, where
  `receiveCompletion` is not `nil`, what calling it with `.finished` gives. Calling it with a
  failure is not asked for.
- B4. What the operator subscribes to the upstream, and what the downstream receives as its
  subscription (the link itself, or an object of the operator, and whether that is the inner):
  everything listed under "Means of observation" for both; and what the subscription closure is
  handed (the link itself, or that object).
- B5. The order of each closure and the downstream's method for the same event: a subscription,
  an element, a normal end; and, in a second probe, a failure with `first` in place of the normal
  end (the completion closure returns `false`, so the failure is passed on).
- B6. Whether each closure is consulted exactly once for an event: the counters after one
  subscription, three elements, and a normal end.
- B7. Whether what passes is unchanged when the closures return `false`: the elements and the
  completion the downstream received; what the manual upstream gets back from `receive(_:)` when
  the downstream returns `.max(2)`.
- B8. Requests and cancellation, for which the publisher has no closure: requests in steps
  (`.max(1)`, `.max(3)`, `.unlimited`) as the link saw them; then two cancels and a request of
  `.max(1)`, as the link saw them.
- B9. A publisher whose three closures are all `nil` (`breakpoint()`): the order for a
  subscription, a request of `.max(2)`, two elements, and a normal end.
- B10. An element sent without any request by the downstream: whether the output closure runs and
  whether the element is delivered.
- B11. Whether the downstream is handed anything between `subscribe(_:)` and the link: the
  downstream's log and the counters read in between.
- B12. An element sent before the link was handed over: whether the output closure runs and
  whether the downstream receives it. Last step, alone.
- B13. A second link handed over after the first: whether the subscription closure runs again,
  whether the second link is cancelled, and whether the downstream is handed a second
  subscription. Last step, alone.
- B14. After a normal end: an element and a second completion (whether the closures run and
  whether the downstream receives them). After a cancel, in a second probe: an element and a
  normal end, likewise.
- B15. `breakpointOnError()` over an upstream that does not fail: the manual upstream with three
  elements and a normal end; what the downstream received, what the manual upstream got back from
  `receive(_:)`, and what the link saw of a request of `.max(3)` and, in a second probe, of a
  cancel after one element.
- B16. `breakpointOnError()` over publishers that cannot fail or do not: `Just(7)` with a sink;
  `Empty<Int, TheError>()` with a sink; a `PassthroughSubject<Int, TheError>` that sends two
  elements and finishes; what each sink received.
- B17. `breakpointOnError()` below a `catch` that replaces the failure of a
  `Fail<Int, TheError>(error: .first)` with `Just(7)`: what the sink received (no failure reaches
  the operator).
- B18. Two downstreams attached to one breakpoint publisher over one manual upstream, each handed
  its own link and sent its own element (7 and 8): the counters of the closures, and each
  downstream's log under its own key.
- B19. Whether the downstream and an object only the output closure captures are released: weak
  references read after a cancel and, in a second probe, after a normal end, with the manual
  upstream still holding the inner, and again after it dropped it.
- B20. A `PassthroughSubject<Int, TheError>` with the three closures and a sink: two elements,
  and then a normal end; the order of the closure calls and of what the sink received; and, in a
  second probe, a failure with `second` in place of the normal end.

### X: together

- X1. `handleEvents`, then `print`, then `breakpoint` in one chain over the manual upstream (the
  first nearest the upstream), with the closures and one text stream: the order for a
  subscription, a request of `.max(1)`, an element, and a normal end; and, in a second probe, the
  same chain in the opposite order.
- X2. The same three behind `eraseToAnyPublisher()`, with a sink over a passthrough subject: the
  order of closure calls, the lines, and what the sink received for one element and a normal end.
- X3. `print` on both sides of a `handleEvents` whose output closure cancels the subscription it
  was handed on the element 8 (prefixes `a` nearer the upstream and `b`): the lines, which show
  whether either print publisher learns of that cancel.
- X4. A `Future<Int, Never>` fulfilled inside its closure with a success of 7, with
  `print("P", to:)` and a sink: the lines.

## Boundaries and interactions of each symbol

For each public symbol: the items that are its ordinary use, its boundaries, and its interaction
with other APIs. A type, its conformance, and its `receive(subscriber:)` share the items of the
operator that returns the type.

| Symbol | Ordinary use | Boundary | Interaction |
|---|---|---|---|
| `Publisher.handleEvents(...)`, `Publishers.HandleEvents`, its conformance and `receive(subscriber:)` | K1, H9, H15, H19, H22, H26 | H1, H5, H10, H13, H14, H18, H20, H24, H25, H27, H28 | H12, H21, H29, H33 to H38, X1 to X3 |
| `HandleEvents.init(...)` | H3 | K4 | X2 (the initializer in place of the operator) |
| `HandleEvents.Output`, `.Failure` | K3 | K3 with an upstream whose failure is `Never` and one whose failure is the error | K9, H37 |
| `HandleEvents.upstream` | H2 | H2 for a publisher made with the initializer | K5, H38 |
| `HandleEvents.receiveSubscription` | H2, H8 | H2 with no argument, H14 | H4 (assignment), H32, H35 |
| `HandleEvents.receiveOutput` | H2, H19 | H4, H20, H28 | H21, H34, H37 |
| `HandleEvents.receiveCompletion` | H2, H22 | H24, H25 | H33, H36 |
| `HandleEvents.receiveCancel` | H2, H26 | H23, H27 | H29, H32 |
| `HandleEvents.receiveRequest` | H2, H15, H16 | H17, H18, K4 | H11, H12, H21 |
| `Publisher.print(_:to:)`, `Publishers.Print`, its conformance and `receive(subscriber:)` | K6, P2 to P7, P15 | P1, P8 to P13, P24 to P29 | P22, P31 to P36, X1 to X4 |
| `Print.init(upstream:prefix:to:)` | K6, P14 | the empty prefix and no stream through the initializer (P12, P18) | P31 with the initializer in place of the operator |
| `Print.Output`, `.Failure` | K3 | as for `HandleEvents` | K9, P35 |
| `Print.upstream` | P14 | P14 from the initializer | P34 |
| `Print.prefix` | P14 | P12, P13 | P34 |
| `Print.stream` | P14 | P16, P17, P18 | P19, P20 |
| `Publisher.breakpoint(...)`, `Publishers.Breakpoint`, its conformance and `receive(subscriber:)` | K8, B5, B6, B7 | B1, B9 to B14 | B18, B20, X1, X2 |
| `Publisher.breakpointOnError()` | K8, B15 | B3, B16 (`Just`, `Empty`) | B16 (subject), B17 |
| `Breakpoint.init(...)` | B2 | K8 with the upstream alone | B20 with the initializer in place of the operator |
| `Breakpoint.Output`, `.Failure` | K3 | as for `HandleEvents` | K9 |
| `Breakpoint.upstream` | B2 | B2 from the initializer | B3 |
| `Breakpoint.receiveSubscription` | B2, B5 | B3, B13 | B4, B20 |
| `Breakpoint.receiveOutput` | B2, B5 | B3, B10, B14 | B18, B20 |
| `Breakpoint.receiveCompletion` | B2, B5 | B3, B14 | B5 (failure), B20 |

## Answers of the oracle run

Each answer names the public probe (under `conformance/probes/Combine/Debugging/`) whose golden
shows it; the implementation follows these answers.

K: the compiler
- K2: a single trailing closure of `handleEvents` binds to `receiveSubscription`
  (`compile_handle_events_trailing_closure`).
- K4: the oracle's build rejected a call of the initializer with `upstream` alone (the probe
  `compile_handle_events_init_upstream_only`, which failed to build and so never had a golden;
  commit 063860c1 records the rejection and replaces it). So `receiveRequest` has no default, as
  [HEinit] shows. The call builds with `receiveRequest:` given, also as an explicit `nil`
  (`compile_handle_events_init_upstream_request_nil`, `compile_handle_events_init_upstream_and_request`).
  The text of the diagnostic is not kept in the repository; a new compile probe calling
  `Publishers.HandleEvents(upstream: Just(7))` would put it on record again.

H: handleEvents
- Nothing happens before a subscriber, and nothing is handed to the downstream before the
  upstream's subscription (`handle_events_before_subscriber`, `handle_events_before_link`).
- The properties hold the closures given, `nil` for those left out, and `upstream` is the
  publisher (`handle_events_properties_all`, `_none`, `_cancel_only`). The closures are taken when
  a subscriber is attached: a replacement before `subscribe(_:)` runs, one after it does not
  (`handle_events_replace_before_subscribe`, `handle_events_replace_after_subscribe`).
- The operator subscribes an object of its own, which is also the subscription the downstream
  receives: a `Subscription`, text `HandleEvents` (also as the playground description), a mirror
  with no display style and no children (`handle_events_inner`, `handle_events_downstream_subscription`).
- The subscription closure is handed the upstream's subscription itself and runs before the
  downstream's `receive(subscription:)` (`handle_events_subscription_closure_argument`,
  `handle_events_order_subscription`); so the order of the page's example does not hold: the
  subscription closure comes before the request closure (`handle_events_documented_example`,
  `handle_events_request_in_receive_subscription`).
- A request runs the request closure and then reaches the upstream unchanged, every time, `.none`
  included (`handle_events_request_order`, `handle_events_requests_in_steps`,
  `handle_events_request_none`). A demand above `.none` returned by the downstream for an element
  runs the request closure too and is returned to the upstream unchanged
  (`handle_events_returned_demand`).
- An element runs the output closure and then is delivered, with or without demand and also
  before the upstream's subscription (`handle_events_order_element`,
  `handle_events_element_without_request`, `handle_events_element_before_link`).
- A completion runs the completion closure and then is delivered; the cancel closure does not run
  for it (`handle_events_order_finished`, `handle_events_order_failure`,
  `handle_events_no_cancel_after_finished`, `handle_events_no_cancel_after_failure`).
- A cancel by the downstream runs the cancel closure and then cancels the upstream; a second
  cancel and later requests go nowhere (`handle_events_cancel_order`,
  `handle_events_cancel_twice_then_request`).
- After a cancel or a completion no closure runs again, the closures are released, and later
  elements and completions are still delivered to the downstream, which the object keeps until
  the upstream drops it (`handle_events_after_cancel`, `handle_events_after_finished`,
  `handle_events_lifetime_after_cancel`, `handle_events_lifetime_after_finished`).
- A second subscription from the upstream runs the subscription closure, is cancelled, and is
  not handed on (`handle_events_second_link`).
- Calls made directly on the subscription the closure was handed bypass the closures
  (`handle_events_closure_cancels_subscription`, `handle_events_closure_requests_subscription`).

P: print
- Each line is written with three calls of `write(_:)`: an empty string, the line, and a line
  feed, which is what `Swift.print(_:to:)` of one item does (`print_pieces`); each line goes to a
  fresh copy of the stored stream, so a value stream in `stream` keeps nothing
  (`print_value_stream`).
- A line is the prefix, a colon and a space, and the message; with an empty prefix only the
  message (`print_empty_prefix`, `print_default_prefix`, `print_prefix_colon`,
  `print_prefix_line_feed`).
- The messages: `receive subscription: (<text>)`, `request unlimited`, `request max: (<n>)`,
  `receive value: (<text>)`, `receive finished`, `receive error: (<text>)`, `receive cancel`, and,
  for a demand above `.none` the downstream returns, `request max: (<n>) (synchronous)`
  (`print_subscription_line`, `print_request_lines`, `print_value_int`, `print_finished_line`,
  `print_failure_line`, `print_cancel_line`, `print_returned_demand_lines`). Texts are
  `String(describing:)`: the description of a `CustomStringConvertible` value or error, not the
  debug description (`print_value_described`, `print_failure_described`, `print_value_optional`).
- The texts of the subscriptions of other publishers: `Just`, `Empty` (also for `Empty` and
  `Fail`), `PassthroughSubject`, `CurrentValueSubject`, `Future`, the closed range for a range's
  sequence publisher, `Print` and `HandleEvents` for those operators (`print_just`, `print_empty`,
  `print_fail`, `print_passthrough_failure`, `print_current_value`, `together_future_print`,
  `print_documented_example`, `print_chain`, `together_chain`). The page's example is not literal:
  both values get a line (`print_documented_example`).
- The operator subscribes an object of its own, which is also the downstream's subscription, text
  `Print` (`print_inner`, `print_downstream_subscription`). Every event is written before it is
  passed on (`print_order`, `print_order_cancel`), and is written also after a cancel or a
  completion, when requests and cancels no longer reach the upstream but elements and completions
  are still delivered (`print_after_cancel`, `print_after_finished`). A second subscription is
  written, cancelled, and not handed on (`print_second_link`). The stream and the downstream are
  kept until the upstream drops the object (`print_stream_lifetime_cancel`,
  `print_stream_lifetime_finished`, `print_downstream_lifetime_cancel`).

B: breakpoint
- The operator subscribes a value, not an object: not a `Subscription`, text `Breakpoint`, a
  mirror with no display style and no children; the downstream receives the upstream's
  subscription itself, also a second one (`breakpoint_inner`, `breakpoint_downstream_subscription`,
  `breakpoint_second_link`).
- Each closure is asked once per event, before the event is passed on, also after a cancel or a
  completion; requests and cancels go straight to the upstream (`breakpoint_order_finished`,
  `breakpoint_after_cancel`, `breakpoint_after_finished`, `breakpoint_requests_and_cancels`). The
  closures are kept until the upstream drops the value (`breakpoint_lifetime_after_cancel`).
- The publisher of `breakpointOnError()` has only `receiveCompletion`, which answers `false` for
  `.finished` (`breakpoint_on_error_properties`).

## Not probed

Each of these would end or stop the oracle host's process, or cannot be compared between two
runs. Where code must do something for them, it takes the behavior the pages state, or the one
they permit that assumes the least, as written beside each (R62); the inputs that would settle
the case are named.

- A closure of `breakpoint` that returns `true`, for a subscription, an element, or a completion:
  by [breakpoint] and [BP] the publisher raises `SIGTRAP`. Without a debugger the signal ends the
  process, so no golden can exist. Taken: the signal is raised when the closure has returned
  `true`, before the event is passed on, and if the process goes on, the event is passed on as
  after `false` (the pages say only "otherwise" for passing on, and a debugger that continues
  must leave the stream usable). Inputs that would settle it: the examples of [breakpoint] and
  [onError] run under a debugger that continues, with a downstream log.
- A failure that reaches `breakpointOnError()`: by [onError] `SIGTRAP` is raised. Taken as above,
  with the failure passed on afterwards. Whether a normal end or an element can raise it is
  answered by B15 and B16 as far as the process goes on in them.
- Calling the `receiveCompletion` closure of the publisher `breakpointOnError()` returned with a
  failure, directly: whether the closure only answers `true` or raises the signal itself is not
  documented, and the second would end the process. Taken: it returns `true` and raises nothing.
- Observing the signal with a handler of the probe: a handler changes the state of the whole host
  process, and whether the process can go on after it returns depends on how the signal was
  raised, which no page says.
- What a print publisher without a stream writes to the console: the standard output of the host
  is not recorded and is not redirected by a probe. Taken: the same lines that a stream would
  receive (P2 to P13), written to the standard output, as [print] says the console is the
  default.
- The text of a value, an error, or a subscription whose type has no description of its own, in a
  line of `print`: it can hold the name of the module of the probe. Taken: whatever P4 and P6
  show for the described value and the described error decides which standard conversion to text
  is used, and the same conversion is applied to every type.
- The texts `String(describing:)` gives for the three publisher structures themselves: no page
  lists them, and they hold closures.
- Events from several threads at once (whether lines of two threads can interleave inside a line,
  whether a closure can run twice at the same time): every probe runs on one thread. Taken: one
  line is written without another event of the same subscription in between.
- The line `print` writes when the downstream returns `.unlimited` from `receive(_:)`: no golden
  shows it. Taken: `request unlimited (synchronous)`, the request text of P3 with the suffix of
  `print_returned_demand_lines`. Inputs that would settle it: a downstream that returns
  `.unlimited` for one element under `print("P", to:)`.
- A cancel of a `HandleEvents` or `Print` subscription before the upstream handed over its own:
  the downstream cannot reach it. Taken: it does nothing.
- The initializer of `HandleEvents` called without `receiveRequest:`: the oracle's build rejected
  it (K4), so there is nothing to run.
- A subscription the upstream hands over after a completion or after a cancel of a `HandleEvents`
  subscription: no golden shows it (`handle_events_second_link` covers a second subscription only
  while the first is live). Taken: the closures are released by then, so no closure runs, the
  subscription is cancelled, and it is not handed on. Inputs that would settle it: a manual
  upstream that hands over `link`, sends `.finished` (or the downstream cancels), then hands over
  `link2`, recording the closure calls and whether `link2` is cancelled.
- A completion a `HandleEvents` subscription receives before any subscription, followed by a first
  subscription: no golden shows it. Taken: the completion runs the completion closure and is
  delivered, and the later subscription is cancelled without running the subscription closure and
  is not handed downstream. Inputs that would settle it: a manual upstream that sends `.finished`
  and then hands over `link`.
- The same two cases under `print`: no golden shows them (`print_second_link` covers a second
  subscription only while the first is live). Taken: the `receive subscription` line is written,
  the subscription is cancelled, and it is not handed on. Inputs that would settle it: a manual
  upstream that hands over `link`, sends `.finished`, then hands over `link2` under
  `print("P", to: s)`, and one that sends `.finished` before any subscription.
- The text of `Subscriptions.empty`: `print_empty` and `print_fail` show `Empty` only for the
  subscriptions that `Empty` and `Fail` hand over, which in Nashi are the same value as
  `Subscriptions.empty`; no golden shows `String(describing: Subscriptions.empty)`. Taken:
  `Empty`, the text those goldens show. Inputs that would settle it: recording
  `String(describing: Subscriptions.empty)`.
