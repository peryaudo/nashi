<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NotificationCenter

Spec memo for the class `NotificationCenter` (the default center and centers of one's own,
registering a block with `addObserver(forName:object:queue:using:)`, the three `post` methods,
the two `removeObserver` methods, which observers a post reaches, in what order, and what
happens when observers are added, removed, or notifications posted during a delivery), for the
structure `Notification`, the class `NSNotification`, the bridging between the two, and the
structure `NSNotification.Name` with its alias `Notification.Name` (PROMPT.md §7.6 step 2).
Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs
that make the open answers differ and the value that tells them apart. No statement of this memo
rests on an observation.

This is a baseline area (PROMPT.md §7.6): `Foundation` has no target in
`Package.swift`, so the unit is this memo, the `api-docs` entries, the probes, and their goldens,
and nothing under `Sources/`.

The reference pages are short. They give the parameters of each method, that a `nil` name or a
`nil` object places no restriction on matching, that a block registered without a queue runs on the posting
thread, and that the center keeps the block and the returned object until the registration is
removed. That delivery is synchronous, and what an observer registered by name only or by object
only receives, is said only by an archived guide of 2009, written before the block-based method
existed. No source gives the order of delivery, the effect of changing the registrations while a
notification is being delivered, or how two notifications compare. The value type `Notification`
has pages without descriptions: its equality, hash, description, mirror, and bridging are known
only from the overlay Apple published, which describes an implementation and not a contract, so
every such statement is repeated as an Unspecified item for the oracle.

## Sources

Fetched 2026-11-30, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named; the file of Apple's open-source repository was read at the URL named. The exact URL
of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [C] | https://developer.apple.com/documentation/foundation/notificationcenter (overview, the lists of members and conformances) |
| [Cdef] | https://developer.apple.com/documentation/foundation/notificationcenter/default |
| [Cblk] | https://developer.apple.com/documentation/foundation/notificationcenter/addobserver(forname:object:queue:using:) |
| [Csel] | https://developer.apple.com/documentation/foundation/notificationcenter/addobserver(_:selector:name:object:) |
| [Crm] | https://developer.apple.com/documentation/foundation/notificationcenter/removeobserver(_:)-2yciv and https://developer.apple.com/documentation/foundation/notificationcenter/removeobserver(_:name:object:) |
| [Cpost] | the three pages under [C] `post(_:)-3x2st`, `post(name:object:userinfo:)`, `post(name:object:)` |
| [Msg] | https://developer.apple.com/documentation/foundation/notification-center-messages (read to decide the scope) |
| [N] | https://developer.apple.com/documentation/foundation/notification and its six member pages `init(name:object:userinfo:)`, `name-swift.property`, `object`, `userinfo`, `==(_:_:)`, `name-swift.typealias` |
| [NS] | https://developer.apple.com/documentation/foundation/nsnotification (overview, "Object Comparison", "Creating Subclasses") and its seven member pages `init(coder:)`, `init(name:object:)`, `init(name:object:userinfo:)`, `name-swift.property`, `object`, `userinfo`, `init` |
| [Name] | https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct and its two member pages `init(_:)`, `init(rawvalue:)` |
| [RC] | https://developer.apple.com/documentation/foundation/referenceconvertible |
| [OQ] | https://developer.apple.com/documentation/foundation/operationqueue/main |
| [G-N] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Notifications/Articles/Notifications.html (archived "Notification Programming Topics", 2009: notifications) |
| [G-C] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Notifications/Articles/NotificationCenters.html (the same guide: notification centers) |
| [G-R] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Notifications/Articles/Registering.html (the same guide: registering and unregistering) |
| [G-P] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Notifications/Articles/Posting.html (the same guide: posting) |
| [G-T] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Notifications/Articles/Threading.html (the same guide: delivery to a particular thread; its first paragraph only) |
| [Ovl] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Notification.swift (the Foundation overlay for `Notification` as Apple published it in the Swift repository) |

[Ovl] is one of Apple's official open-source repositories (PROMPT.md §2.1 item 4). It is the last
published state of an overlay that has since left that repository: the simulator's Foundation
may have changed since. Every statement taken from it is therefore repeated under "Unspecified"
as an item for the oracle, and where the simulator disagrees the simulator decides (PROMPT.md §3).
The guide [G-*] predates the block-based method, Swift, and the value type; what it says of
observers registered with a selector is taken to hold for blocks only where an Unspecified item says
so.

The pages `description`, `debugdescription`, `custommirror`, `hash(into:)`, `hashvalue`, and
`referencetype` under [N], and `rawvalue` under [Name], do not exist (the site answers 404).

## Scope

### The declarations

59 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NotificationCenter"`:

- `NotificationCenter`, kind `class` [C]; 8 members: `default`,
  `addObserver(forName:object:queue:using:)`, `addObserver(_:selector:name:object:)`,
  `removeObserver(_:name:object:)`, `removeObserver(_:)`, `post(_:)`,
  `post(name:object:userInfo:)`, `post(name:object:)`; and the 8 conformances [C] lists:
  `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSObjectProtocol`, `Sendable`, `SendableMetatype`.
- `Notification`, kind `struct` [N]; the 6 members that have pages:
  `init(name:object:userInfo:)`, `name`, `object`, `userInfo`, `==(_:_:)`, and the type alias
  `Notification.Name`; 5 members that have no page and are recorded as requirements of the
  protocols the type conforms to (`requirementOf`): `description`, `debugDescription`,
  `customMirror`, `hash(into:)`, and the type alias `ReferenceType`; and 6 conformances:
  `CustomDebugStringConvertible`, `CustomReflectable`, `CustomStringConvertible`, `Equatable`,
  `Hashable`, `ReferenceConvertible`.
- `NSNotification`, kind `class` [NS]; 6 members: `init(coder:)`, `init(name:object:)`,
  `init(name:object:userInfo:)`, `name`, `object`, `userInfo`; and 8 conformances: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSCoding`, `NSCopying`, `NSObjectProtocol`.
- `NSNotification.Name`, kind `struct` [Name]; `init(_:)`, `init(rawValue:)`, the property
  `rawValue` recorded as the requirement of `RawRepresentable`; and 5 conformances: `Equatable`,
  `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype`.

### Decisions taken from the pages

- [C] gives `NSObject` as the superclass of `NotificationCenter` and [NS] of `NSNotification`.
  No page of [C] declares an initializer: a center of one's own (D2) is created with the
  initializer inherited from `NSObject`, whose entry is `NSObject.init()` of `Foundation/Root`
  (K1).
- Availability is from iOS 2.0 for the two classes, their members, and `NSNotification.Name`,
  except `addObserver(forName:object:queue:using:)` and
  `NSNotification.init(name:object:userInfo:)`, from iOS 4.0. `Notification` and its members are
  listed from iOS 8.0. Nothing of the area is deprecated.
- The declarations are kept as the pages spell them: `default` is `class var` with a getter
  only; the block of `addObserver(forName:object:queue:using:)` is `@escaping @Sendable
  (Notification) -> Void` and the result is `any NSObjectProtocol`;
  `post(name:object:userInfo:)` and `NSNotification.init(name:object:userInfo:)` give `userInfo`
  the default `nil`, and `Notification.init(name:object:userInfo:)` gives both `object` and
  `userInfo` the default `nil`; `NSNotification.init(name:object:)` is a `convenience`
  initializer; `NSNotification.Name.init(_:)` has the internal parameter name `rawValue`.
- The three properties of `Notification` are declared `var` without accessors, so they can be
  set; those of `NSNotification` are declared with a getter only [N], [NS].
- `Notification.Name` is an alias of `NSNotification.Name` [N]; the structure itself is declared
  inside `NSNotification`. The methods of the center spell the type `NSNotification.Name`, the
  initializer of `Notification` spells it `Notification.Name`.
- The declaration of `rawValue` is on no page. The entry records `var rawValue: String { get }`
  with `requirementOf: RawRepresentable`; whether the compiler accepts a read of it as `String`
  is K4.
- [N] also lists the conformances `Copyable` and `Escapable`, and [NS] lists them too. As in the
  other areas of this module they are not entries: every type has them unless it says otherwise.
- [N] lists no conformance to `Sendable` for `Notification`, and [NS] none for `NSNotification`,
  while `NotificationCenter` and the name are `Sendable`.
- [NS] has a page `init` with an Objective-C declaration only. In Swift the class declares the
  designated initializers above, so `NSNotification()` is not expected to build; no entry.
- [Msg] names a second `removeObserver(_:)` (page `removeobserver(_:)-2gmm0`), which takes the
  token of the message API. It is not in this area, but it shares its name with the method of
  this area: see "Means of observation".

### Not in this area

- The selector-based registration as behavior: `addObserver(_:selector:name:object:)` is an
  entry here and its page is summarized (D17, D18), but what it does is under "Not probed" (X1):
  BACKLOG.md leaves it for the stage in which the module has its target.
- `notifications(named:object:)` and `NotificationCenter.Notifications` (the asynchronous
  sequence), and `publisher(for:object:)` and `NotificationCenter.Publisher`
  (`Combine/FoundationIntegration`).
- The message API of [Msg]: `MainActorMessage`, `AsyncMessage`, `MessageIdentifier`,
  `ObservationToken`, `post(_:subject:)`, `addObserver(of:for:using:)`,
  `messages(of:for:bufferSize:)`.
- `NotificationQueue`, `DistributedNotificationCenter`, and the suspension behaviors [G-R].
- The constants of `NSNotification.Name` that [Name] lists (several hundred, 32 of them under
  "Foundation"): each belongs to the area of the class that posts it. This area uses only names
  it makes itself.
- `init(coder:)` as behavior and the members of `NSCoding`: `Foundation/NSCoding`. Here the
  conformance and the initializer are entries and nothing is archived.
- `OperationQueue` and `Thread`: areas of their own. This area uses `OperationQueue.main`, a
  queue made with `OperationQueue()`, `waitUntilAllOperationsAreFinished()`,
  `Thread.isMainThread`, and `Thread.current` only as tools (group Q).
- `NSObject` and `NSObjectProtocol` (`Foundation/Root`): `isEqual(_:)`, `hash`, `description`,
  `copy()` are used on the objects of this area, not specified here.

## Documented behavior

### NotificationCenter: the centers

- D1. `NotificationCenter.default` is the default center of the running app. Every notification
  the system sends to the app is posted there, and an app may post its own there too [Cdef],
  [C].
- D2. More centers can be created, to keep the communication of one context apart; the reason
  given is cost, since a post makes the center go through its list of registered observers
  [C], [Cdef]. Nothing says in so many words that a post to one center does not reach the
  observers of another (P10).
- D3. A center delivers only within one program [C].

### NotificationCenter: registering a block

- D4. `addObserver(forName:object:queue:using:)` adds an entry to the center so that the block
  receives notifications [Cblk].
  - `name`: with a name, only notifications of that name are delivered to the block; with
    `nil`, the name is not a criterion.
  - `obj`: with an object, only notifications sent by that object are delivered; with `nil`,
    the sender is not a criterion.
  - `queue`: the operation queue on which the block runs; with `nil`, the block runs
    synchronously on the thread that posts.
  - `block`: takes the notification as its one argument. The center copies it and holds the
    copy strongly until the registration is removed.
- D5. The result is an opaque object that stands for the observer. The center holds it strongly
  until the registration is removed [Cblk]. Its declared type is `any NSObjectProtocol`; its
  class is not public.
- D6. When one notification reaches several blocks, the page allows them to run concurrently,
  each on its queue or on the current thread [Cblk]. It gives no order (O1).
- D7. The registration is ended with `removeObserver(_:)` or `removeObserver(_:name:object:)`,
  given the returned object, and the page says this must happen before any object the
  registration names is deallocated [Cblk], [Crm].
- D8. The page shows, as a common practice, a block that removes its own registration when it
  is first called, so that it receives one notification only [Cblk] (M1).

### NotificationCenter: posting and matching

- D9. `post(name:object:userInfo:)` makes a notification of the name, the sender, and the
  dictionary and posts it; the dictionary is optional information and its declared default is
  `nil`. `post(name:object:)` is the same call with no dictionary. `post(_:)` posts the
  notification given [Cpost].
- D10. A post is synchronous: the center notifies every registered observer whose criteria the
  notification meets, and control returns to the poster only when all of them have received
  and handled it [G-C], [G-N].
- D11. A notification is delivered on the thread on which it was posted, whichever thread the
  observer registered on [G-C], [G-T]; for a block that is the case of `queue: nil` (D4).
- D12. An observer need not give both a name and an object. With an object only, it receives
  every notification that carries that object; with a name only, every notification of that
  name whatever its object [G-R]. [Cblk] says the same: a `nil` argument does not restrict matching. What an observer
  with neither receives is not said in words (P4).
- D13. The objects of notifications are compared by pointer identity in a center of this kind
  (as opposed to the distributed one, which compares strings by content) [NS].
- D14. The poster, the object in the notification, and the observer may be the same object or
  different ones; the poster knows nothing of the observers [G-N]. The object is normally the
  poster, but can be any object the poster wants to hand to the observers [NS], [N].
- D15. One observer may be registered more than once for the same notification; it then
  receives every message it is registered for, in an order that cannot be told beforehand
  [G-R] (written of selector registrations; for blocks O3).

### NotificationCenter: removing

- D16. `removeObserver(_:)` removes every entry of the center that names the observer.
  `removeObserver(_:name:object:)` removes the entries that match: with a name, only entries
  with that name; with `nil`, the name is not a criterion; with an object, only entries with
  that sender; with `nil`, the sender is not a criterion. Removed entries receive nothing more
  [Crm]. The pages recommend removing with the same name and object the registration was made
  with. What "an entry with this name" means for an entry registered with `nil` is not said
  (R5, R6).

### NotificationCenter: the selector-based registration

- D17. `addObserver(_:selector:name:object:)` registers an object and a selector; the method
  the selector names takes exactly one argument, the notification, as an `NSNotification`.
  Name and object filter as in D4 [Csel].
- D18. From iOS 9 on such an observer need not be removed: if it is gone, the center cleans the
  entry up at the next post that would have reached it [Csel], [Crm]. The guide, older, says an
  observer must be removed before it is deallocated [G-R].

### Notification, the value type

- D19. A `Notification` holds a name (the tag that identifies it), an optional object (what the
  poster hands the observers, typically the poster), and an optional dictionary `userInfo` of
  further values [N]. All three can be set (see "Decisions").
- D20. `init(name:object:userInfo:)` makes one; `object` and `userInfo` default to `nil` [N].
- D21. `==` compares two notifications; the page gives no rule [N]. By [Ovl] two notifications
  are equal when: the raw values of their names are equal; both have no object, or both have
  one and the two, each converted to `AnyObject`, are the same object; and both have no
  `userInfo`, or both have one and the two notifications, each bridged to `NSNotification`
  (D27), are equal as objects. (V3 to V7)
- D22. By [Ovl] the hash is made from the name and from the keys of `userInfo`, in a way that
  does not depend on the order of the keys; the object and the values of `userInfo` do not
  enter it. (V8)
- D23. By [Ovl] `description` is one line of three parts in the order name, object, userInfo,
  each of the form `<label> = <text>` and joined by a comma and a space, where the text of the
  name is its raw value and the texts of the other two are what `String(describing:)` gives for
  the optional values; `debugDescription` is the same string. (V9)
- D24. By [Ovl] the mirror has the display style of a class and the children `name` (the raw
  value, a `String`), then `object` only when there is one, then `userInfo` only when there is
  one. (V10)
- D25. `Notification` is `ReferenceConvertible` and its reference type is `NSNotification` [N],
  [RC], [NS].

### NSNotification, the reference type, and bridging

- D26. An `NSNotification` holds a name, an object, and an optional dictionary, and cannot be
  changed once made. `init(name:object:userInfo:)` makes one; `init(name:object:)` makes one
  without a dictionary. The name must be given; object and dictionary may be `nil` [NS],
  [G-P]. Normally a notification is not made by hand: the center's `post(name:…)` methods make
  it [NS], [G-P].
- D27. In Swift the class bridges to `Notification` [NS]. By [Ovl] converting the value to the
  class makes a new `NSNotification` from the three properties, and converting an object to the
  value copies its three properties; a conversion from an object never fails. (B1 to B3)
- D28. By [Ovl] an `NSNotification` placed in an `AnyHashable` is represented by the
  `AnyHashable` of the `Notification` it bridges to. (B7)
- D29. `NSNotification` can be subclassed to carry more data; a subclass overrides `name`,
  `object`, and `userInfo` and must not call the class's plain `init`, which raises an
  exception [NS]. (X4)
- D30. How two `NSNotification` objects compare, what their hash and description are, and what
  `copy()` gives is on no page (B4 to B6).

### NSNotification.Name

- D31. A name is a structure around a string: `init(_:)` and `init(rawValue:)` each take a
  `String` and neither can fail; the type is `RawRepresentable`, `Equatable`, `Hashable`, and
  `Sendable` [Name]. The two initializer pages have no description.
- D32. A name can be any string; a prefix of one's own avoids collisions [NS]. Code is advised
  to use the constant a framework declares and not the string behind it [G-N].

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- Record Swift values only: `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand a `Notification`, an `NSNotification`, a name, a token, a center, or a
  `userInfo` dictionary to the recorder. Record a name as its `rawValue`, an object as a `Bool`
  (`===` with the object the probe posted, after `as AnyObject`) or after a cast to the Swift
  type the probe put in, a `userInfo` as a `Bool` for `nil`, its count, and each value after a
  cast (`as? String`, `as? Int`) with a separate `Bool` for "the cast succeeded".
- Every probe uses a center it makes itself with `NotificationCenter()` and names that hold the
  probe's name (`"probe.NotificationCenter.<probe>.<n>"`), unless the item names the default
  center. A probe that registers on `NotificationCenter.default` uses names no other probe
  uses, an object filter of its own where the item allows, and removes every registration it
  made before it returns: the default center lives as long as the process, and the system and
  other probes post to it.
- A block is `@Sendable`. Whatever it writes to (a log of strings, counters, the token it
  removes, a reference to the center) is held by a final class of the probe marked `@unchecked
  Sendable`, and the block captures only that. `Notification`, the token, and most objects are
  not `Sendable` and cannot be captured directly in the Swift 6 language mode.
- The token is a value of type `any NSObjectProtocol`. Pass it to `removeObserver` typed so, or
  as `Any`; [Msg] gives the center a second `removeObserver(_:)` for another token type, and the
  argument's static type selects between them.
- Identity is observed with `===` on values typed `AnyObject`. Objects used as senders are
  instances of a final class of the probe, or of `NSObject`, held in constants for the whole
  probe so that they are not deallocated and their addresses not reused. Never record a class
  name of a token: the class is not public (D5).
- To record what a delivery did, give each block its own tag and append the tag to the shared
  log; record the log as it is where the item asks for the order, and sorted where it does
  not. Where an item says the order of several observers is open, the record of every other
  item must not depend on it (`nashi-probe-author.md` R65): record counts, or sorted logs, or one
  log per block.
- A text of `description` that holds an address (an object that is a class instance, an
  `NSNotification`, a center) is never recorded whole: record whether it contains the name's
  raw value. Objects whose description is recorded are `Int`, `String`, or `nil`; a
  `userInfo` whose description is recorded has at most one entry, so that no order of entries
  enters the text.
- Hash values are recorded as equalities between two hashes of one process, never as numbers.
- For a cast the compiler knows always succeeds, route the value through `Any` only where the
  item is about the run-time cast; the conversions of group B are written `n as NSNotification`
  and `ns as Notification`.
- Items marked "may not return" can block the thread that posts. Each is alone in its probe,
  records every other value first, and follows the guard its item states. The thread a probe
  runs on is not known to this memo: an item whose answer depends on it records
  `Thread.isMainThread` beside the answer.
- A flag a block sets on another thread (group Q) is read and written under an `NSLock` held by
  the probe's class. No probe sleeps or reads a clock; waiting for a queue of the probe's own
  is done with `waitUntilAllOperationsAreFinished()`.
- Weak references (R9) are observed after the last strong reference of the probe is gone, by
  holding the object only in a scope (`do { }`) that has ended. Whether an object is released
  at once can depend on an autorelease pool the probe cannot drain on both platforms; an item
  that reads a weak reference after a release says which answer that makes unreliable.
- Statements that may not build on Linux against the toolchain's Foundation, which is what a
  baseline probe sees there: `@Sendable` in the block's type, a member the toolchain's module
  lacks, the bridging casts of group B. Whether each builds is found with
  `harness/build-request`, not from this memo.
- Items marked "may end the process" can raise an Objective-C exception or trap on iOS: each is
  alone in its probe, records every other value before the call in question, and is handled by
  `nashi-probe-author.md` R64 if it does end the process.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NotificationCenter()` builds and gives a center that is not the default one:
  record `c === NotificationCenter.default` for a new center, and `===` of two new centers.
- K2. Whether `post(name:object:)` written with two arguments builds, given that
  `post(name:object:userInfo:)` with its default also accepts that call (D9): build
  `c.post(name: n, object: nil)` and record that an observer was called once.
- K3. Whether `Notification(name: n)` and `Notification(name: n, object: o)` build (the
  defaults of D20), and whether `NSNotification(name: n, object: nil)` and
  `NSNotification(name: n, object: nil, userInfo: nil)` and the latter without `userInfo`
  build (D26): record `name.rawValue`, whether `object` is `nil`, whether `userInfo` is `nil`
  of each.
- K4. Whether `Notification.Name` and `NSNotification.Name` are one type: bind a value made
  with `NSNotification.Name("x")` to a constant of type `Notification.Name` and pass it where
  the other spelling is declared. Whether `rawValue` reads as a `String`, and whether
  `Notification.Name(rawValue: "x")` builds without unwrapping (D31).
- K5. Whether the three properties of a `Notification` held in a `var` can be assigned (D19):
  assign a new name, an object, and a dictionary, and record the three after.
- K6. Whether a static constant declared in an extension of `Notification.Name` can be passed
  as `.constant` to `post(name:object:)`, to `addObserver(forName:…)`, and to
  `Notification(name:)`: record that the observer was called.
- K7. Whether the result of `addObserver(forName:object:queue:using:)` may be discarded without
  a diagnostic that stops the build (`_ =` is always accepted; the bare call is the question),
  and whether a value of the result's type is accepted by `removeObserver(_:)` and by
  `removeObserver(_:name:object:)`.
- K8. Whether `ns as Notification` and `n as NSNotification` build for a constant `ns:
  NSNotification` and `n: Notification` (D27), and whether `Notification.ReferenceType.self ==
  NSNotification.self` (D25).

### N: names

- N1. `rawValue` gives back the string a name was made from, for: `"a"`, the empty string, a
  string with a space and punctuation, a non-ASCII string, a string of 1,000 characters.
  Record each `rawValue` (the long one as its count and equality with the input).
- N2. `Name("x") == Name(rawValue: "x")` and the equality of their `hashValue`s; `Name("x") ==
  Name("X")` (case); `Name("x") == Name("y")`; a set of the three names `"x"`, `"x"`, `"y"`
  has how many elements.
- N3. Two names whose strings are canonically equivalent but differ in code units: `"\u{E9}"`
  and `"e\u{301}"`. Swift's `String` compares them equal; an object comparison of the two
  strings does not. Record `==` of the two names, the equality of their hashes, and whether a
  block registered for the first on a center is called by a post of the second (count 0 or
  1). The three answers need not agree with each other.
- N4. The empty name: a block registered for `Name("")` and a post of `Name("")`: called or
  not; whether a post of `Name("")` reaches a block registered for another name (it must
  not act as "no name"); and whether a post of the other name reaches the block registered for
  `Name("")` (it would if the empty name registered as "no name").

### P: posting and matching

- P1. The plain case (D4, D9, D10): one block for name `A`, `queue: nil`; `post(name: A,
  object: o, userInfo: ["k": "v"])`. Record the count of calls, the received `name.rawValue`,
  `object === o`, the `userInfo` count and its value for `"k"`.
- P2. Synchrony (D10): append `"before"`, post, append `"after"`, the block appends `"block"`:
  record the log.
- P3. What the block receives for each way of posting: `post(name:object:)` with `nil` and with
  an object; `post(name:object:userInfo:)` with `nil`, with `[:]`, and with one entry;
  `post(_:)` with a `Notification` made with each of those. Record for each whether the
  received `object` is `nil`, whether `userInfo` is `nil`, and its count. The open answer is
  whether an empty dictionary arrives as empty or as `nil`, and whether `post(_:)` differs from
  the other two.
- P4. The filter (D4, D12, D13). Four blocks on one center: (name `A`, object `nil`), (`nil`,
  object `o1`), (`A`, `o1`), (`nil`, `nil`). Six posts: (`A`, `nil`), (`A`, `o1`), (`A`,
  `o2`), (`B`, `nil`), (`B`, `o1`), (`B`, `o2`). Record for each block the list of posts it
  received, in the order of the posts (one log per block). D12 gives the first three blocks;
  the fourth, with no criterion at all, is the open one: whether it receives all six.
- P5. A post with no observer registered at all, and a post whose name no block is registered
  for while blocks for other names exist: nothing is called, the post returns. Record the
  counts.
- P6. Identity against equality of the sender (D13): a block registered with object `s1`, an
  `NSMutableString` holding `"x"`; posts with `s1`, with `s2`, another `NSMutableString`
  holding `"x"` (`s1.isEqual(s2)` is true, `s1 === s2` false; record both), and with an
  instance of a probe class. Record the count of calls for each post.
- P7. A sender that is not a class instance. The parameters are `Any?`, so a Swift value is
  accepted, and the center can only see what the value converts to as an object. For each of
  an `Int` (7), a `String` (`"sender"`), a structure of the probe with one `Int` field, and an
  enumeration case without payload: register a block with the value as `object`, then post
  three times: with the same constant, with a second value built equal to it, and with a
  different value. A converted object made at the call is released when the call returns, so
  a later conversion may take its address and match by identity by chance: for the structure
  and the enumeration, and for an `Int` (`Int.max`) and a `String` (40 non-ASCII characters)
  whose conversions are not shared objects, register instead with the object the value
  converts to (`value as AnyObject`), held for the whole probe, and post with that object
  first, then the three values. Record the three counts per kind (one key per kind), and whether the
  received `object` casts back to the Swift type with the value posted. The open answers are
  "matched by value", "matched only when the conversion happens to give the same object", and
  "never matched", and they may differ per kind.
- P8. The object the block receives when the block has no object filter: post with `o`; record
  `received.object as AnyObject === o`. And with a Swift structure as the object: record that
  the cast back succeeds and the field's value.
- P9. `userInfo` as delivered (D9): keys of type `String` and of type `Int` in one dictionary
  (`["s": 1, 2: "two"]`), a value that is a structure of the probe, a value that is an array.
  Record the count, each value after the cast by its key, and the success of each cast.
- P10. Centers are separate (D2): a block on center `c1` and a block on center `c2`, both for
  name `A`; a block on `NotificationCenter.default` for the same name (probe-unique). Post `A`
  to `c1`, then to `c2`, then to the default center. Record, per block, the count after each
  post.
- P11. `NotificationCenter.default` read twice gives the same object (`===`), and `==` and
  `isEqual(_:)` between the default center and a new one, and between a center and itself.
  And `hash` of the default center read twice, `hashValue == hash`, and the count of a `Set`
  of the default center twice and a new one.
- P12. The notification of a nested scope: whether the `Notification` a block received can be
  kept after the block returns and still read (the log class keeps `name.rawValue` taken
  inside, and the whole value; after `post` returns, record the kept value's `name.rawValue`,
  `userInfo` count, and `object ===`).
- P13. `post(_:)` of a `Notification` whose fields were changed after it was made (K5): make
  it with name `A`, set the name to `B`, post: which of the blocks for `A` and for `B` is
  called. And the same notification posted twice: the count.
- P14. The thread of a block without a queue (D11): record `Thread.current === t` inside the
  block, where `t` is `Thread.current` taken before the post, and whether
  `Thread.isMainThread` inside the block equals its value before the post (never the value
  itself, which is a property of the probe host).

### O: order and multiplicity

- O1. The order in which blocks registered for the same name and object are called (D6 allows
  any). Five blocks registered one after another for name `A`, `queue: nil`, tags `1` to `5`;
  one post. Record the log as it is. Then post again and record the second log. The answers:
  registration order, the reverse, or one that is not stable; if the oracle's repeated runs
  disagree, that is the answer "no order" and R65 applies to every other probe.
- O2. The order across kinds of registration: blocks registered in this order: (`nil`, `nil`),
  (`A`, `nil`), (`nil`, `o`), (`A`, `o`), and then the same four kinds again; one post of
  (`A`, `o`). Record the log. The answers are "registration order overall" or "grouped by kind
  of criterion", with the order of the groups.
- O3. The same block value registered twice with the same name and object (D15 for selectors):
  record whether the two results are the same object (`===`), and the count of calls for one
  post (1 or 2); then remove the first result and post again: the count (0 or 1).
- O4. The order after a removal in the middle: tags `1` to `5` as in O1, remove the
  registration of `3`, add a block `6`, post. Record the log.
- O5. Many observers: 200 blocks for one name, one post: record the count of calls, and whether
  the log equals the registration order (a `Bool`; this is O1 at a size where a table that is
  not kept in order would show).

### R: removing

- R1. `removeObserver(_:)` with the result of the registration ends it (D7, D16): post, remove,
  post. Record the count after each post.
- R2. Removing twice, and removing with an object that was never registered on that center (an
  `NSObject`, and a token of another center): no effect and the call returns. Record the counts
  of the blocks that remain registered, before and after. May end the process.
- R3. A token of center `c1` handed to `c2.removeObserver(_:)`: whether the registration on
  `c1` stays (count after a post to `c1`).
- R4. `removeObserver(_:name:object:)` on a registration made with (`A`, `o`) (D16), one
  registration per case, then one post of (`A`, `o`) and the count: with (`A`, `o`); with
  (`A`, `nil`); with (`nil`, `o`); with (`nil`, `nil`); with (`B`, `o`); with (`A`, `o2`);
  with (`B`, `nil`). The first four are documented to remove, the last three to leave it.
- R5. The same call on a registration made with (`nil`, `nil`), which D16 leaves open: with
  (`A`, `nil`); with (`nil`, `o`); with (`A`, `o`); with (`nil`, `nil`). After each, post
  (`A`, `o`) and (`B`, `o2`) and record both counts. The answers: a name given removes only
  entries registered with that very name (the entry stays), or it removes every entry that
  would receive that name (the entry goes for all names), or it narrows the entry.
- R6. The same call on registrations made with (`A`, `nil`) and with (`nil`, `o`): remove with
  (`A`, `o`), then post (`A`, `o`), (`A`, `o2`), and for the second (`B`, `o`); record the
  counts. The question is whether a removal more specific than the registration removes it,
  leaves it, or narrows it.
- R7. `removeObserver(_:)` when the same block was registered several times with different
  names: three registrations, three tokens; remove one token; post all three names; record the
  three counts (a token stands for one registration only, or not).
- R8. The center keeps the token (D5): register, discard the result at once (`_ =`), post.
  Record the count (1 if the registration lives without the caller holding the token).
- R9. The center keeps the block (D4): the block captures an object of the probe held nowhere
  else; a weak reference to that object is read while the registration exists (after the scope
  that made it has ended and after a post), and again after `removeObserver`. Record both as
  `Bool`s. The first is documented (`false` for "is nil"); the second is open, and the answer
  "still alive" can also come from a pending autorelease (Means of observation).
- R10. The token as an object: `token.isEqual(token)`, `isEqual` between two tokens of two
  registrations of the same block, and whether a token stays usable for removal after the
  center delivered to it several times (post three times, remove, post: the counts).

### M: changing the registrations and posting during a delivery

- M1. The one-time block (D8): the block removes its own token when called (the token is put
  in the probe's class after `addObserver` returns). Three posts. Record the count after each
  (1, 1, 1 expected by the page).
- M2. A block removes another that has not yet been called. Two blocks `x` and `y` for the
  same name; each, when called, removes the other's token. One post, then a second. Record the
  number of blocks called by the first post (1: a removal takes effect within the delivery; 2:
  the delivery goes to the observers present when the post began) and by the second (0, or 1
  or 2 if a removal during delivery is lost). The design is symmetric so that the answer does
  not depend on O1.
- M3. A block adds a block. Block `x` for name `A`, when first called, registers a new block
  `z` for `A`. Post twice. Record the count of `z` after the first post (0: not part of the
  delivery under way; 1: it is) and after the second (1 or 2).
- M4. A nested post of another name (D10): block `x` for `A` appends `"A-begin"`, posts `B`,
  appends `"A-end"`; block `y` for `B` appends `"B"`. Post `A`; record the log. Synchrony
  predicts `A-begin`, `B`, `A-end`.
- M5. A nested post of the same name, bounded: block `x` for `A` appends `"begin<d>"`, and
  while a depth counter is below 3 posts `A` again, then appends `"end<d>"`. Record the log
  (properly nested, or flattened if a center defers a post made during a delivery) and the
  final count.
- M6. A nested post while other observers of the outer notification are waiting: blocks `x`
  and `y` for `A`, each of which, the first time either is called, posts `B` once (guarded by
  a flag in the probe's class); block `w` for `B` records how many of `x` and `y` had been
  called when it ran. Record that number (1: the inner delivery runs before the outer one goes
  on; 2: it is put off until the outer one ends) and the total counts.
- M7. A block removes itself and posts the same name from inside: count of its calls (1 if the
  removal already holds for the nested post).
- M8. A block removes every registration of the center it knows (all tokens of the probe) in
  the middle of a delivery to five blocks: record how many of the five were called by that
  post (between 1 and 5) and by the next (0). With M2 this tells a snapshot of the observers
  from a walk of the live table; if O1 shows no stable order the number is recorded only as
  "1" or "more than 1".

### Q: a queue

Each item of this group may not return, and is written under the guard it states.

- Q1. `queue: OperationQueue.main`, posted from the main thread [OQ]. Guard: the probe first
  records `Thread.isMainThread`; when it is `false` the probe records nothing more and makes no
  post (posting from another thread to the main queue could wait for a main thread that is
  waiting for the probe). When it is `true`: record whether the block had been called when
  `post` returned (a `Bool`), and `Thread.isMainThread` inside the block if it was called. The
  answers: the block runs within the post, or it is left on the main queue for later (then the
  probe removes the registration and records only that `Bool`).
- Q2. A queue of the probe's own (`OperationQueue()` with `maxConcurrentOperationCount` 1),
  posted from the probe's thread. Record whether the block had been called when `post`
  returned (read under the lock); then call `waitUntilAllOperationsAreFinished()` and record
  the count (1), and whether the block ran on the probe's thread (`Thread.current ===`). The
  first `Bool` answers whether D10 holds with a queue (the post waits for the queue) or the
  post only hands the block over; if the oracle's runs disagree on it, the post does not wait.
- Q3. Two registrations for one name, one with `queue: nil` and one with the probe's queue; one
  post, then wait for the queue. Record both counts, and that the one without a queue had been
  called when `post` returned.
- Q4. Removal with a queue: register with the probe's queue, remove, post, wait for the queue:
  the count (0).

### V: Notification, the value type

- V1. The initializer and the defaults (D20): `Notification(name: A)`: `name.rawValue`,
  `object == nil`, `userInfo == nil`; with an object and a dictionary of one entry: `object
  ===`, the count, the value.
- V2. A copy is independent (a structure): copy a notification to a second variable, change
  the name and the dictionary of the copy, record the fields of both.
- V3. `==` by name (D21): same name, no object, no dictionary: equal; names `"x"` and `"y"`:
  not equal; names made with the two initializers from one string: equal.
- V4. `==` by object when the objects are class instances: the same instance on both sides;
  two instances of a probe class; two `NSMutableString`s with equal content (equal by
  `isEqual`, not identical); an object on one side and `nil` on the other. Record the four
  results. [Ovl] predicts identity decides.
- V5. `==` by object when the object is a Swift value, where [Ovl]'s conversion to `AnyObject`
  on each side decides and the answer for one notification compared with itself is open. For
  each of an `Int` (7, and `Int.max`), a `String` (`"obj"`, and 40 non-ASCII characters), and
  a structure of the probe: `n == n`; `n ==
  m` where `m` is a copy of `n`; `n == k` where `k` was built separately with an equal value;
  and against a different value. Record the four results per kind, one key per kind.
- V6. `==` by `userInfo` (D21): `nil` against `nil`; `nil` against `[:]`; `[:]` against
  `[:]`; `["k": 1]` against `["k": 1]`; against `["k": 2]`; against `["j": 1]`; against
  `["k": 1, "j": 2]`. Record the seven results. [Ovl] sends the cases with two dictionaries to
  the comparison of two `NSNotification` objects (B4), which no page describes, so equal
  dictionaries may compare unequal.
- V7. `==` by `userInfo` when a value is a class instance without a notion of equality (an
  instance of a probe class): the same instance on both sides; two instances.
- V8. Hash (D22): the equality of `hashValue` for: two equal notifications of V3; two that
  differ only in the object; two that differ only in the value of one `userInfo` key; two
  with the same eight keys inserted in opposite orders into dictionaries of very different
  capacities (two dictionaries of one capacity present equal keys in one order whatever the
  order of insertion); two that differ in name; two that differ
  in the keys. [Ovl] predicts equal, equal, equal, equal, unequal, unequal. And whether every
  pair that V3 to V6 found equal has equal hashes (a `Bool` per pair).
- V9. `description` and `debugDescription` (D23), recorded whole for: name `"n1"` alone; with
  the object `7`; with the object `"s"`; with `userInfo` `["k": 1]`; with `userInfo` `[:]`;
  with all three. And `description == debugDescription` for each. And `"\(n)"` and
  `String(reflecting: n)` for the first, which need not be those two strings.
- V10. The mirror (D24): `Mirror(reflecting: n)` for a notification with name only, with an
  object, with a dictionary, with both. Record the labels of the children in order, the
  display style as a string (`String(describing:)` of the optional style), the type of the
  first child's value as `value is String`, and that value.
- V11. A notification as a key: `Set` of four notifications of which two are equal by V3:
  the count; a dictionary lookup with an equal notification built separately.

### B: NSNotification and bridging

- B1. A `Notification` to the class (D27): `(n as NSNotification)`: `name.rawValue`, `object
  ===`, the `userInfo` count and value, for `n` with all three fields; and for `n` with name
  only: whether `object` and `userInfo` are `nil`.
- B2. The class to a `Notification`: `NSNotification(name: A, object: o, userInfo: ["k":
  "v"]) as Notification`: the three fields; and with `nil` for both.
- B3. Identity across the bridge: `(n as NSNotification) === (n as NSNotification)` (a new
  object each time by [Ovl]); `ns` to the value and back: `===` with `ns`; and whether the
  block of a registration receives, for `post(_:)` of `ns as Notification`, a value whose
  conversion to the class is `ns` itself (`===`).
- B4. Equality of two `NSNotification` objects (D30): `isEqual(_:)` and `==` for: one object
  with itself; two made with the same name, the same object instance, and no dictionary; the
  same with equal dictionaries `["k": 1]`; with different names; with different object
  instances; with dictionaries that differ in a value; with `nil` against `[:]`. Record the
  seven results of each operator. The answers range from identity only to a comparison field
  by field.
- B5. The hash of an `NSNotification`: equality of `hash` for each pair of B4 that compared
  equal (a `Bool` per pair), and for the first two pairs whatever B4 says.
- B6. `copy()` of an `NSNotification` (`NSCopying`): `===` with the original (an immutable
  object may return itself), `isEqual`, and the three fields of the copy. `description` of an
  `NSNotification` made with name `"n1"`, no object, no dictionary: whether it contains
  `"n1"`, and the same with a `userInfo` key `"probeUserInfoKeyQ7"`: whether it contains that
  key, and whether the description without `userInfo` contains it (the control); never the
  whole text.
- B7. `AnyHashable` (D28): `AnyHashable(ns) == AnyHashable(ns as Notification)`;
  `AnyHashable(ns).base is Notification`; and a `Set<AnyHashable>` holding `ns` and the equal
  value: the count.
- B8. The fields of an `NSNotification` as made (D26): `userInfo` given as `nil`, as `[:]`,
  as one entry: `nil` or not, and the count; `object` given as a Swift structure: the cast
  back and the field; `object` given as an `Int`: the cast back to `Int`.
- B9. Posting an `NSNotification` through `post(_:)` (`c.post(ns as Notification)`): the block
  for its name is called once and receives the three fields. And a subclass-free check that
  the convenience initializer and the designated one give objects with the same three fields.

### L: lifetime of the registration

- L1. A center of the probe's own that is released while registrations exist: make a center in
  a scope inside `autoreleasepool`, register a block that captures an object of the probe, let
  the scope end without removing, so that no pending autorelease is left when the weak
  references are read. Record the weak reference to the center (released or not) and to the
  captured object. Open: whether the center's end releases its blocks. May end the process.
- L2. A registration whose object filter has been released: register with `object: o` where
  `o` is held only in a scope, let the scope end, then post with a new object and with `nil`.
  Record the two counts (0 and 0 expected by D13) and the weak reference to `o` (whether the
  center kept the sender alive). The new object is made before `o` is released, so the two
  never share an address and the count for it is not an effect of address reuse; record it
  under a key of its own.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NotificationCenter` (the class, `NSObject.init()`) | K1, P1 | P5, L1 | P10, P11 |
| `NotificationCenter.default` | D1, P11 | P11 (read twice) | P10, K1 |
| `addObserver(forName:object:queue:using:)` | D4, P1, P4 | P4 (`nil`, `nil`), N4, O3, O5, P7 | O1, O2, M3, Q1 to Q3, R8, R9 |
| `addObserver(_:selector:name:object:)` | D17 | none probed (X1) | none probed (X1) |
| `removeObserver(_:)` | D16, R1 | R2, R3, R7 | M1, M2, M7, M8, O4, Q4 |
| `removeObserver(_:name:object:)` | D16, R4 | R4 (`nil`, `nil`), R5, R6 | K7, R10 |
| `post(_:)` | D9, P3 | P13 (changed, posted twice) | B3, B9, P12 |
| `post(name:object:userInfo:)` | D9, P1 | P3 (`nil`, `[:]`), P5, P9 | P4, M4 to M6, Q2 |
| `post(name:object:)` | D9, K2 | P3 (`nil` object) | P4, P8, M4 |
| conformances `Equatable`, `Hashable`, `NSObjectProtocol` of the center | P11 | P11 (itself) | K1 |
| conformances `CVarArg`, `CustomStringConvertible`, `CustomDebugStringConvertible`, `Sendable`, `SendableMetatype` of the center | the conformance builds | none | none (X6, X7) |
| `Notification`, `init(name:object:userInfo:)` | D20, V1 | K3 (defaults), V1 (name only) | B1, P3, P13 |
| `Notification.name`, `object`, `userInfo` | V1, K5 | V2, P3 (`nil` against `[:]`) | P1, P8, P9, P12 |
| `Notification.==(_:_:)` | D21, V3 | V4, V5, V6 (`nil` against `[:]`), V7 | V11, B4, B7 |
| `Notification.hash(into:)` | D22, V8 | V8 (key order) | V11, B7 |
| `Notification.description`, `debugDescription` | D23, V9 | V9 (`[:]`, name only) | V9 (interpolation) |
| `Notification.customMirror` | D24, V10 | V10 (name only) | V10 (with both) |
| `Notification.ReferenceType`, conformance `ReferenceConvertible` | D25, K8 | none (an alias) | B1, B2 |
| `Notification.Name` (alias) | K4 | none (an alias) | K6 |
| `NSNotification`, `init(name:object:userInfo:)`, `init(name:object:)` | D26, K3, B8 | B8 (`nil`, `[:]`) | B2, B9 |
| `NSNotification.name`, `object`, `userInfo` | B1, B8 | B8 (Swift values) | B2, B3 |
| `NSNotification.init(coder:)`, conformance `NSCoding` | the declaration builds | none | none (X5) |
| conformances `Equatable`, `Hashable`, `NSObjectProtocol` of `NSNotification` | B4 | B4 (itself, `nil` against `[:]`) | B5, B7, V6 |
| conformance `NSCopying` of `NSNotification` | B6 | none | B6 (`isEqual` of the copy) |
| conformances `CustomStringConvertible`, `CustomDebugStringConvertible`, `CVarArg` of `NSNotification` | B6 | none | none (X6, X7) |
| `NSNotification.Name`, `init(_:)`, `init(rawValue:)`, `rawValue` | D31, N1, N2 | N1 (empty, long), N3, N4 | K4, K6, P4 |
| conformances `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype` of the name | N2 | N3 | N2 (set), K6 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- X1. Everything `addObserver(_:selector:name:object:)` does (D17, D18): BACKLOG.md leaves it
  for the stage in which Foundation has its target, since a probe needs an `@objc` method and
  `#selector`, which the toolchain's Foundation on Linux cannot build. It would be settled by a
  class of the probe that derives from `NSObject` with an `@objc` method taking a
  `Notification`, registered with each of the four kinds of P4; by the items P1 to P6, O1 to
  O4, R1 to R7, and M1 to M8 repeated with it; by the order between selector and block
  registrations for one post; by the observer registered twice with two selectors (D15); and,
  for D18, by an observer released without removal followed by a post (no call, no crash) and
  a weak reference showing the center did not keep it.
- X2. More than one thread: posts from two threads at once, a registration or removal on one
  thread during a delivery on another, and the concurrency D6 allows between blocks on a queue
  that runs several operations at a time. It would be settled by a queue with
  `maxConcurrentOperationCount` above 1, several blocks that record overlapping intervals under
  a lock, and many repetitions. Probes run on one thread and may not depend on timing.
- X3. A post from a thread other than the main one to a block registered with
  `OperationQueue.main` (the guard of Q1): it would be settled by a probe run on a secondary
  thread while the main run loop is being served, recording whether `post` returned before the
  block ran.
- X4. A subclass of `NSNotification` (D29) and the plain `init` that raises: `NSNotification()`
  is not expected to build in Swift, and a probe that does not build records nothing. It would
  be settled by a subclass that overrides the three properties, posted through `post(_:)`
  after `as Notification`, recording what the block receives and whether the extra state
  survives the bridge.
- X5. Archiving an `NSNotification` (`init(coder:)`, `NSCoding`): `Foundation/NSCoding`, with a
  keyed archiver and a round trip of a notification with and without `userInfo`.
- X6. `description` and `debugDescription` of a center, and the whole text of the description
  of an `NSNotification`: they hold addresses. They would be settled by a comparison after the
  addresses are replaced by a fixed text.
- X7. A center or an `NSNotification` passed as a `CVarArg` (formatting with `%@`): the area of
  `NSString`, with `String(format: "%@", ns)` compared with `ns.description`.
- X8. The notifications the system posts to the default center and their names ([Name]'s
  constants): the areas of the posting classes. A block with no name and no object on the
  default center would receive them, which is why no probe registers one there.
- X9. A block that throws an Objective-C exception or traps: the process ends in the probe's
  own code. It would be settled outside the probe host.
- X10. A delivery to a very large number of observers or a deep recursion of posts (beyond the
  200 of O5 and the depth 3 of M5), where the cost D2 mentions or the stack would decide.
- X11. A `userInfo` whose values are mutable objects changed after the post or inside a block,
  and whether a later block sees the change: the areas of those classes. It would be settled by
  an `NSMutableArray` as a value, changed by the first of two blocks, with the two blocks made
  independent of O1 by each recording what it saw and then appending.
- X12. Registering with an `object` that is released and whose address a later object reuses
  (the unreliable count of L2): it cannot be forced from a probe.
- X13. What the build rejects: a block that captures a value that is not `Sendable`, a call of
  `NSNotification()`, an assignment to a property of an `NSNotification`. A probe that does not
  build records nothing; the compile probes show only what builds.

## Probes

189 probes: 151 public and 38 holdout (20.1%). The oracle ran the first 181; the eight added
after the review and the probes changed then wait for its next run.

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  entry of the area, 59 in all, named `compile_class_<type>`, `compile_struct_<type>`,
  `compile_center_<member>`, `compile_notification_<member>`, `compile_nsnotification_<member>`,
  `compile_name_<member>`, `compile_typealias_<name>`, and `compile_<type>_conforms_<protocol>`.
  A method or initializer is bound to a constant of its function type (an instance method of a
  center through the unapplied reference, so that `removeObserver(_:)` is chosen by the
  parameter type `Any` and not the message API's overload), a property to a `KeyPath` of its
  type (`WritableKeyPath` for the three of `Notification`), a type alias to the metatype of the
  type it names, a member that is a protocol requirement to a generic function over the
  protocol and, where it is a property, also to a `KeyPath`, and a conformance to a generic
  function that requires the protocol. `compile_name_rawValue` is the check of K4's reading of
  `rawValue` as `String`.
- Behavior probes: each name starts with the item it answers (`k3_`, `n2_`, `p7_`, `o1_`,
  `r5_`, `m6_`, `q2_`, `v9_`, `b4_`, `l1_`, ...), and every item of "Unspecified" has at least
  one public probe with the inputs the item names that records the value telling its open
  answers apart (R59). Items with separate cases have a probe each: K3 for the value and the
  class, P7 per kind of sender (`int`, `string`, `struct`, `enum`, and `int_large` and
  `string_long` for values whose conversions are not shared objects), R2 for removing twice,
  an object never registered, and a token of another center, V5 per kind of object (with
  `int_large` and `string_long` as for P7), P11 for identity and equality and for the hash,
  K7 for the bare call, `removeObserver(_:)`, and `removeObserver(_:name:object:)`, B9 for
  the post and for the two initializers, and B6 for `copy()` and for the description.
- Means of observation as applied: every probe that registers or posts makes its own center,
  except P10, which also registers on `NotificationCenter.default` for a name no other probe
  uses and removes that registration before it returns; K1 and P11 only read the default
  center. Every name is
  `"probe.NotificationCenter.<probe>.<n>"`, except where the item names the string (N1 to N3,
  V3, V9, B6). Blocks write to a local final class marked `@unchecked Sendable`, and every probe
  that registers removes its registrations, except K7's bare call, R8, and L1, which are about
  a registration whose token is not kept. Probes with more than one block for one post record a
  counter or a log per block, or a count, except the order items O1, O2, O4, and O5 (R65).
- No probe compares a sender with an object that was released earlier in the probe: the
  object P7 registers for the structure, the enumeration, `int_large`, and `string_long` is
  the converted object held for the whole probe, and the new object of L2 is made before the
  registered one is released, so no match can come from a reused address (X12).
- M8 is written so that its count does not depend on O1: the block that is called first,
  whichever it is, removes all five registrations, so the count of the first post is 1 when a
  removal takes effect within the delivery and 5 when the delivery goes to the observers present
  when the post began. M2 and M6 are symmetric for the same reason, as their items say.
- The items that may not return (group Q) are alone in their probes and follow the guard each
  item states; Q1 records only `Thread.isMainThread` when the probe does not run on the main
  thread. P14 records the thread of the block only relative to the poster's (`===` and the
  equality of `Thread.isMainThread` inside and outside), never which thread the host runs the
  probe on. The items that may end the process (R2, L1) are alone in their probes, each case of R2
  in its own, and each records a value before the call in question.
- The holdout repeats, with other names, senders, dictionaries, strings, counts, or orders of
  posts, the items K5, N1 to N3, P1 to P9 (P7 for the `Int` and the `String` sender), P12, P13,
  O3, R1, R4 to R7, M1, M4, M5, V1 to V4, V6, V8 to V11, B1, B2, B4, and B8. Each holdout probe
  was checked against the public probe of its item: it observes the same behavior with other
  inputs and records nothing that no public probe records (R60). No compile probe is in the
  holdout.
- Nothing is written under `Sources/` (R61). Whether a probe builds on Linux against the
  toolchain's Foundation was not checked and did not shape any probe; the oracle's build decides
  the names and types.
