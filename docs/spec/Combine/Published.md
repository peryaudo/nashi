<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/Published

Spec memo for the property wrapper `Published`, its publisher `Published.Publisher`, the method
`assign(to:)` that `Publisher` gets for a published property, the protocol `ObservableObject`
with the `objectWillChange` a conforming class gets without declaring one, and the class
`ObservableObjectPublisher` (PROMPT.md §7.6 step 2). Every statement is an own-words summary of
the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Combine/Published/`; holdout probes are counted but never named here
(PROMPT.md §7.4).

The oracle has run every public probe of this area and each has a golden (commit 8b4e25a5). Each
Unspecified item below states the answer the goldens give and the public probe that shows it;
the implementation under `Sources/Combine/` follows those answers. No golden contradicts a
documented statement of this memo.

## Sources

Fetched 2026-11-26, one page at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Combine.json` under `url`.

| Tag | Page |
|---|---|
| [Pub] | https://developer.apple.com/documentation/combine/published and its member pages `init(initialvalue:)`, `init(wrappedvalue:)`, `projectedvalue` |
| [PubP] | https://developer.apple.com/documentation/combine/published/publisher |
| [Asg] | https://developer.apple.com/documentation/combine/publisher/assign(to:) |
| [OO] | https://developer.apple.com/documentation/combine/observableobject and its member pages `objectwillchange`, `objectwillchangepublisher`, `objectwillchange-5gopl` |
| [OOP] | https://developer.apple.com/documentation/combine/observableobjectpublisher and its member pages `init()`, `send()` |
| [Attr] | The Swift Programming Language, Attributes, `propertyWrapper`: https://docs.swift.org/swift-book/documentation/the-swift-programming-language/attributes/#propertyWrapper (read as its source in Apple's repository, https://github.com/swiftlang/swift-book/blob/main/TSPL.docc/ReferenceManual/Attributes.md) |
| [PWT] | The compiler's own test of property wrappers, in Apple's repository of the Swift compiler: https://github.com/swiftlang/swift/blob/main/test/decl/var/property_wrappers.swift (the wrapper `Observable` and the two types that use it) |

Pages that do not exist (HTTP 404 on 2026-11-26): `published/wrappedvalue`,
`published/publisher/output`, `published/publisher/receive(subscriber:)`, and
`observableobjectpublisher/receive(subscriber:)`. Statements about `Publisher`, `Subscriber`,
`Subscription`, and demand rest on `docs/spec/Combine/Protocols.md`; about `Subscribers.Assign`,
`assign(to:on:)`, `sink`, `AnyCancellable`, `Just`, and `Empty` on `docs/spec/Combine/Sink.md`;
about the subjects and `AnyPublisher` on `docs/spec/Combine/Subjects.md`.

## Scope

- In: the 23 entries `api-docs/Combine.json` lists under the area `Combine/Published`: 13
  symbols with a page of their own (`Published` with its two initializers and
  `projectedValue`, `Published.Publisher`, `assign(to:)`, `ObservableObject` with its
  associated type and `objectWillChange` twice, as the requirement and as the implementation
  the protocol gives where the publisher type is `ObservableObjectPublisher`, and
  `ObservableObjectPublisher` with `init()` and `send()`), 2 conformances to `Publisher`, 6
  members those conformances require that have no page under the type (`Output`, `Failure`,
  and `receive(subscriber:)` of `Published.Publisher` and of `ObservableObjectPublisher`,
  recorded with `requirementOf` and the protocol's page), and the 2 members of `Published`
  described under "The members of `Published` without a page".
- `assign(to:)` is available from iOS 14; everything else from iOS 13. Nothing is deprecated.
- Out: how SwiftUI uses `ObservableObject` (`ObservedObject`, `StateObject`,
  `EnvironmentObject`); the Observation framework's `Observable`.
- Out, left to M4: a published property in a class that descends from `NSObject`, and any use
  of a Foundation scheduler. No probe of this area imports Foundation.
- Not in `api-docs`: `Sendable`, `Copyable`, `Escapable`, which no page of this area lists
  under "Conforms To". [PubP] and [OOP] list `Publisher` only.

### The members of `Published` without a page

[Pub] documents `init(wrappedValue:)`, `init(initialValue:)`, `projectedValue`, and
`Publisher`, and shows `@Published var` on properties of classes. A type marked
`@propertyWrapper` does not build without an instance property named `wrappedValue` [Attr], and
[Pub] has no page for one. The declarations therefore carry two members that no
developer.apple.com page lists, recorded in `api-docs` with `requirementOf: "@propertyWrapper"`
and the URL of the source that describes them:

- `wrappedValue`, declared unavailable. [Pub] says the attribute is restricted to properties of
  classes and must not be used in structures; an unavailable `wrappedValue` is how a wrapper
  refuses every other use, as the compiler's test shows for its wrapper `Observable`, whose
  use in a structure is expected to be an error and in a class to build [PWT].
- `static subscript(_enclosingInstance:wrapped:storage:)`, which the compiler calls instead of
  `wrappedValue` for a property of a class instance, handing over the instance and the key
  paths of the property and of its storage [PWT]. Without it the unavailable `wrappedValue`
  would leave the wrapper unusable everywhere.

Decision (to be lifted into `DECISIONS.md` by the supervisor; a unit does not edit that file):
the two members are declared although R6 and PROMPT.md §3 say an API without a documentation
page is not implemented. They are not an API an app calls; they are what the official compiler
requires of any wrapper that behaves as [Pub] documents (usable on a property of a class,
refused elsewhere), both are described in Apple's official open-source repositories (§2.1.4),
and the alternative, an available `wrappedValue`, would let `@Published` build on a property of
a structure, which [Pub] excludes. `compile_Published_wrapped_property` shows on the Mac that a
published property of a class can be read, set, modified in place, and named by a
`ReferenceWritableKeyPath`, which is what the two members provide. That the attribute is
refused in a structure cannot be shown by a probe, since a probe must build.

## Documented behavior

`Published` [Pub]
- A structure, generic over `Value`, marked as a property wrapper. Marking a property with
  `@Published` creates a publisher for it, reached by prefixing the property's name with `$`.
- A subscriber of that publisher gets the property's current value when it subscribes and each
  new value afterwards (the page's example: a sink attached at 20 prints 20, then 25 after the
  property is set to 25).
- The value is published while the property is about to be set: the subscriber receives the
  new value before the property holds it, so a read of the property from inside the subscriber
  still gives the old value.
- The attribute is for properties of classes only.
- `init(wrappedValue:)` and `init(initialValue:)` both take the initial value. Both pages say
  not to call them directly and to declare a property with the attribute and a default value
  instead.
- `projectedValue` is of type `Published<Value>.Publisher`, has a getter that is `mutating`
  and a setter, and is what `$` gives.

`Published.Publisher` [PubP]
- A structure nested in `Published`; a `Publisher`. The page says no more than that it is the
  publisher of properties marked with the attribute. Its `Output` is the value type and its
  `Failure` is `Never`, as `assign(to:)` and the example of [Pub] require.

`assign(to:)` [Asg]
- Exists where the publisher's `Failure` is `Never`; takes `inout` a
  `Published<Output>.Publisher` and returns nothing.
- Each element the upstream publisher sends is assigned to the property and so republished by
  it.
- The subscription lives as long as the `Published` instance: it is cancelled automatically
  when that instance is deinitialized, which is why no `AnyCancellable` is returned.
- Unlike `assign(to:on:)`, it creates no strong reference to the object that holds the
  property, so a model that assigns into its own property is not kept alive by that.
- `inout` does not mean the publisher value passed in is replaced; the call may change members
  of the object the property belongs to. The page's examples pass `&$property` inside the
  class and `&object.$property` from outside.

`ObservableObject` [OO]
- A protocol restricted to classes. Its publisher emits before the object has changed.
- `ObjectWillChangePublisher` is an associated type that is a `Publisher` whose `Failure` is
  `Never`; it defaults to `ObservableObjectPublisher`.
- `objectWillChange` is a read-only property of that type.
- Where the type is `ObservableObjectPublisher`, the protocol supplies `objectWillChange`. That
  synthesized publisher emits before any of the object's `@Published` properties changes; in
  the page's example the subscriber, run for an increment from 24, reads 24 from the property.

`ObservableObjectPublisher` [OOP]
- A final class that is a `Publisher`; it publishes the changes of observable objects.
  `ObservableObject` uses it as a publisher that cannot fail, and `send()` takes no argument,
  so its `Output` is `Void` and its `Failure` is `Never`.
- `init()` creates one. `send()` sends the change to the downstream subscriber.

## Unspecified: confirm with a probe

Each probe either collects what a `sink` receives, or attaches a subscriber that logs every
call and requests what the probe says, or drives `assign(to:)` from a publisher written in the
probe whose subscription logs every `request(_:)` and `cancel()`. Each item states what the
golden of the named public probe records.

The published property
- A set to the value the property already has publishes again, every time:
  `published_set_same_value_republishes` and a holdout probe.
- A change of one member of a structure the property holds publishes the whole new value once,
  while the property still reads the old structure: `published_struct_modify_in_place` and a
  holdout probe. An `append` to an array publishes the whole new array once per append:
  `published_array_append_in_place`.
- The property's own observers: `willSet` runs first, then the publication, then the value is
  stored, then `didSet`; `willSet` and the subscriber read the old value, `didSet` the new one:
  `published_property_observers_order` and a holdout probe.
- A copy of a `Published` made before `projectedValue` was first read is independent of the
  original, `published_copy_before_projection`; a copy made after it shares the original's
  later values, `published_copy_after_projection`.
- No completion is sent when the object is deallocated:
  `published_object_release_no_completion` and a holdout probe.
- Neither a live subscription `published_sink_does_not_retain_object` nor a publisher kept in a
  variable `published_publisher_does_not_retain_object` keeps the object alive. Such a publisher
  gives a new subscriber the last value the property had, and no completion:
  `published_publisher_after_object_release`.

`Published.Publisher` as a publisher
- A subscriber that requests nothing receives nothing, on subscription or on a set:
  `publisher_no_demand_no_value` and a holdout probe.
- After two sets without demand, the first request delivers only the latest value:
  `publisher_later_request_delivers_latest` and a holdout probe.
- A second request with the property unchanged delivers nothing:
  `publisher_request_again_without_change`.
- Sets made while the demand was used up are dropped, except that a later request delivers the
  value the property then holds; the rest of that request serves the next set:
  `publisher_demand_exhausted_then_request` and a holdout probe.
- The demand a subscriber returns from `receive(_:)` is added to what it requested:
  `publisher_returned_demand_extends` and a holdout probe.
- A request after `cancel()` delivers nothing, at once or later:
  `publisher_request_after_cancel`.
- A subscriber that cancels while it receives the current value receives nothing more:
  `publisher_cancel_in_value` and a holdout probe.
- One subscriber object attached twice gets two subscriptions and receives every value twice:
  `publisher_same_subscriber_twice`.
- The subscription handed over is `CustomStringConvertible`, `CustomReflectable`, and
  `CustomPlaygroundDisplayConvertible`, `publisher_subscription_is_describable`; its text is
  `PublishedSubject`, `publisher_subscription_description` and a holdout probe; its mirror has
  the children `parent`, `downstream`, `demand`, `subject` and no display style,
  `publisher_subscription_mirror`; its playground description is the string
  `PublishedSubject`, `publisher_subscription_playground_description`; two subscribers get
  subscriptions with different identifiers, `publisher_subscription_identifiers_distinct`.
- The property keeps an attached subscriber alive whether its subscription is still referred to
  `publisher_keeps_subscriber_alive` or not
  `publisher_subscriber_alive_without_subscription_reference`; `cancel()` lets go of it:
  `publisher_releases_subscriber_on_cancel` and a holdout probe.

Setting the `$` property
- Assigning the publisher of another object's property to `$property` changes nothing: the
  first property keeps its value, is not linked to the other, and keeps publishing its own sets:
  `projected_set_from_other_object` and a holdout probe.
- A subscriber attached before such an assignment still receives the sets of its property:
  `projected_set_keeps_subscribers`.
- The same assignment between two `Published` values outside a class changes nothing either:
  `projected_set_direct`.

`assign(to:)`
- It requests `unlimited` from the upstream publisher before it returns: `assign_to_requests`
  and a holdout probe. It returns a demand of 0 for each value: `assign_to_returned_demand`.
- For a value that arrives after the object is gone it also returns 0, the upstream
  subscription having been cancelled with the object: `assign_to_value_after_release`.
- The upstream completion does not complete the `$` publisher, and the property still
  publishes afterwards: `assign_to_upstream_finished_keeps_publishing` and a holdout probe. A
  value sent after the completion is still assigned: `assign_to_value_after_completion`. The
  object's deallocation cancels a subscription that has completed:
  `assign_to_release_after_completion`.
- Two upstream publishers assigned to one property both stay attached and set it, and both are
  cancelled with the object: `assign_to_two_upstreams` and a holdout probe.
- An assigned value makes the object emit `objectWillChange` before the publication, and the
  property reads the old value in both: `assign_to_fires_object_will_change` and a holdout
  probe.
- Assigning into a copy of the `$` publisher held in a variable sets the property:
  `assign_to_publisher_copy`.
- An object one of whose properties is assigned into another of its own is still deallocated:
  `assign_to_between_properties_release`.
- Letting go of a `Published` value outside a class cancels the upstream subscription:
  `assign_to_struct_release_cancels`.

`ObservableObjectPublisher`
- `send()` delivers nothing to a subscriber that requested nothing:
  `object_publisher_no_demand`.
- Any positive demand lets every later `send()` through; a subscriber that requested one
  element receives three: `object_publisher_demand_one` and a holdout probe.
- Sends made before any request are not delivered by the first request; a send after it is:
  `object_publisher_later_request` and a holdout probe.
- A request after `cancel()` lets nothing through: `object_publisher_request_after_cancel`.
- A subscriber that cancels while it receives an element receives nothing more:
  `object_publisher_cancel_in_value` and a holdout probe.
- One subscriber object attached twice gets two subscriptions and receives each send twice:
  `object_publisher_same_subscriber_twice`.
- No completion is sent when the program lets go of the publisher:
  `object_publisher_release_no_completion` and a holdout probe. A live subscription does not
  keep the publisher alive: `object_publisher_subscription_keeps_publisher`.
- The publisher keeps an attached subscriber alive with `object_publisher_keeps_subscriber_alive`
  and without `object_publisher_subscriber_alive_without_subscription_reference` a reference to
  its subscription; after `cancel()` a subscription still referred to keeps it alive,
  `object_publisher_releases_subscriber_on_cancel`.
- The subscription handed over is `CustomStringConvertible`, `CustomReflectable`, and
  `CustomPlaygroundDisplayConvertible`, `object_publisher_subscription_is_describable`; its
  text is `ObservableObjectPublisher`, `object_publisher_subscription_description`; its mirror
  has the one child `downstream` and no display style, `object_publisher_subscription_mirror`;
  its playground description is the string `ObservableObjectPublisher`,
  `object_publisher_subscription_playground_description`; two subscribers get subscriptions with
  different identifiers, `object_publisher_subscription_identifiers_distinct`.

`ObservableObject` and the synthesized `objectWillChange`
- A set to the value the property already has emits, every time:
  `observable_object_same_value_emits` and a holdout probe.
- `objectWillChange` emits before the `$` publisher of the property delivers:
  `observable_object_order_with_property_publisher` and a holdout probe; also when the `$`
  publisher was subscribed before `objectWillChange` was first read:
  `observable_object_property_subscribed_first`.
- Two reads of `objectWillChange` give the same publisher object, for an object with a
  published property `observable_object_publisher_identity_with_published` and for one without
  `observable_object_publisher_identity_without_published` and a holdout probe. Without a
  published property, a `send()` on a later read reaches a subscriber of an earlier read:
  `observable_object_without_published_send_reaches_subscriber`.
- Class hierarchies. A published property a subclass adds emits on the `objectWillChange` of the
  conforming superclass: `observable_object_subclass_property_emits` and a holdout probe. A
  published property of a superclass that does not conform emits on that of the conforming
  subclass: `observable_object_conformance_in_subclass`. A published property of a subclass
  whose conforming superclass has none emits, and each read gives the same publisher:
  `observable_object_superclass_without_published`.
- A set of a published property does not emit on a publisher the class declares itself as
  `objectWillChange`, of type `ObservableObjectPublisher`
  `observable_object_custom_publisher_property` and a holdout probe, or of another type
  `observable_object_custom_publisher_type`.
- A live subscription to `objectWillChange` does not keep the object alive:
  `observable_object_subscription_does_not_retain_object` and a holdout probe.
- No completion is sent when the object is deallocated, and the publisher kept in a variable
  still delivers a `send()`: `observable_object_publisher_outlives_object` and a holdout probe.
- A change of one member of a structure the property holds emits once per change,
  `observable_object_struct_modify_in_place`, and so does each `append` to an array,
  `observable_object_array_append_in_place`.

## How the implementation follows the answers

- `Published` holds its value itself until `projectedValue` is first read (or set); that read
  moves the value into a `PublishedSubject` that holds the subscriptions, and copies made after
  it share that subject. So a copy made before is independent in its value, its publisher, and
  what a set through it does.
- A set through the property sends on the object's synthesized `objectWillChange`, if it was
  read, and only then looks at the storage, delivers, and stores. A subscriber of
  `objectWillChange` that reads `$property` for the first time during that send therefore sees
  the new value delivered, and the property keeps it.
- The synthesized `objectWillChange` is kept per object in a table that holds the object
  weakly, and a set finds it there through the object the compiler passes, so a published
  property whose storage was replaced, copied from another object, or hidden from `Mirror`
  still emits on the object's own publisher, and later reads give the same publisher.
- Each `Published` and its copies share a link that refers weakly to the object it belongs
  to and holds the upstream subscriptions of `assign(to:)`. When the last copy ends, with the
  object, the link cancels those upstreams, even while a subscriber of the `$` publisher keeps
  the subject alive, and values that arrive later are dropped. The link's end also removes the
  object's entry from the table.

## Not probed

No golden will decide the cases below. Each names the inputs that would settle it (R62 of
`.claude/agents/nashi-implementer.md`).

- Thread safety of any member; every probe runs on one thread. What can be recorded is a
  count: two threads each set one published property 1000 times while a subscriber counts, and
  the probe records the count after both have joined.
- Calls back from inside a subscriber while it receives a value: a set of the same published
  property, a `send()` on the same `ObservableObjectPublisher`, a new subscription to either.
  An implementation that locks, or the language's rule of exclusive access to the property's
  storage, may never return or may end the process, and a probe that does either gets no
  golden. Only a read of the property and `cancel()` from inside the subscriber are probed.
  Settled by a subscriber that sets the property to a second value while it receives the
  first, with a bound on the depth, and logs what it receives.
- A read of the property from a subscriber while `assign(to:)` is still inside the call that
  attaches a publisher which delivers at once: the `inout` argument holds the property's
  storage for the length of the call, so the read is an overlapping access the language ends
  the process for. The probes that record the property inside a subscriber drive `assign(to:)`
  from a publisher that sends after the call returned.
- A request for no values (`request(.none)`) on either subscription.
  `docs/spec/Combine/Sink.md` records that such a request on the subscription of `Just` ended
  the oracle host's process; no probe of this area makes one.
- The order in which several subscribers of one property or of one `ObservableObjectPublisher`
  receive one value: no page promises one, so probes with two subscribers give each its own
  log. Settled by two subscribers writing to one shared log.
- The values (not the labels) of the children of the subscriptions' mirrors, and the type name
  of the subscriptions, which are not public types.
- The texts `String(describing:)` gives for a `Published`, a `Published.Publisher`, and an
  `ObservableObjectPublisher`: no page lists them as `CustomStringConvertible`, so the text is
  the runtime's rendering of the type.
- That `@Published` does not build on a property of a structure, on a local variable, or on a
  `let`: a probe must build.
- A class isolated to a global actor, and a published property of a class that descends from
  `NSObject` (M4).
- A probe above that ends the process on the Mac gets no golden (PROMPT.md §7.2) and is
  discarded in step 5; its item then moves here. The oracle run gave every public probe a
  golden, so none moved.
- Choices of the implementation that no golden decides, each taken as the least the pages
  permit (R62 of `.claude/agents/nashi-implementer.md`):
  - The subscriber of `assign(to:)` cancels a subscription it receives after the property's
    `Published` instance is gone. Settled by a publisher that hands over its subscription only
    after the object was released, with a logging subscription.
  - A property's storage replaced after the first read of `objectWillChange` (`_x =
    Published(wrappedValue: 0)` in a method), or copied from another object (`_x = other._x`),
    emits on the object's own publisher, which stays the same. Settled by such a reset or copy,
    a counting `sink` on `objectWillChange` read before it, a set, and `===` between the reads
    of `objectWillChange` before and after.
  - A subscriber of `objectWillChange` that reads `$x` for the first time during a set sees the
    new value delivered and the property keeps it. Settled by a `sink` on `objectWillChange`
    that subscribes to `$x` while the first set runs, recording what that subscription receives
    and the property after the set.
  - The publisher of an object without a published property, and with it its subscribers,
    stays in the table after the object is gone until the table has grown past 64 entries and
    is pruned; the entry of an object with a published property goes with that property.
    Settled by a subscriber whose `deinit` is logged, attached to `objectWillChange` of an
    object without a published property, every reference to the subscriber, its subscription,
    and the object dropped, and the log recorded.
  - Neither the table of publishers for objects without a published property nor any other
    state of this area is guarded against use from several threads (see the first item).

## Probes

184 probes: 147 public and 37 holdout (20.1%).

- 16 compile probes, `compile_*`, all public, since `api-docs` names them under `compileProbe`
  (PROMPT.md §7.5 item 2). Each binds the member to a closure or function value of the
  documented type, or uses it from a local generic function with the documented constraints
  that is never called; classes with published properties are declared and never instantiated.
  So no compile probe reaches an unimplemented body. Each records one value because a probe
  that records nothing stops the run. The conformance of a type and the members it requires
  share one compile probe, and so do the two members of `Published` without a page.
- 131 public behavior probes. 71 of them settle the Unspecified items above; their header
  starts with "Unspecified in the documentation". Every symbol with a page has at least a probe
  of the plain case, one of a boundary (no demand, a late subscriber, an optional or generic
  value, a default value replaced in the initializer, a subclass, an object that is gone), and
  one that uses it with another API (`sink`, `assign(to:on:)`, `Just`, `Empty`,
  `CurrentValueSubject`, `PassthroughSubject`, `eraseToAnyPublisher()`, a key path, a
  hand-written publisher or subscriber).
- 37 holdout probes. Every one is a sibling of one public probe: the same statements with
  other inputs of the same kind (values of another type, or another number of sends and
  another demand), the same record keys, and a header that names that public probe. No public
  probe is named by two holdout probes. No behavior is observed by the holdout alone; the
  holdout has a sibling for 27 of the 71 public probes that settle an Unspecified item, as the
  list above says item by item, and for 10 other public probes.
- Types a probe needs (a model class, a logging subscriber, a subscriber that refers to its
  subscription only through a holder, a publisher driven by hand with a logging subscription)
  are declared inside the probe function, because all probes are compiled into one module. A
  demand is recorded as its `max`, or `unlimited`. A `Void` element is logged as `value ()`.
- Probes that observe deallocation hold the object under test in a variable they set to `nil`
  or in a scope that ends, and keep what must stay alive with `withExtendedLifetime` up to the
  line that records, so that the compiler's choice of the last use does not move the
  observation.
- No probe depends on the locale, the time zone, the clock, the run loop, the file system, or
  Foundation.

The files show the pairing: each holdout header ends with the name of its public sibling.

`make conform FILTER=Combine/Published` compares the public probes on Linux with their goldens;
its result for the implementation is in the commit message that brought it.

## Declarations

`Sources/Combine/Published.swift` declares and implements `Published`, its two members without
a page, `Published.Publisher`, and `assign(to:)`, with the internal `PublishedSubject` and
`PublishedSubscriber`; `Sources/Combine/ObservableObject.swift` the protocol and the
`objectWillChange` it supplies; `Sources/Combine/ObservableObjectPublisher.swift` the class. No
body of this area is `nashiUnimplemented` any longer.
