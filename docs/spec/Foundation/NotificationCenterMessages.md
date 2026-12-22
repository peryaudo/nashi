<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NotificationCenterMessages

The typed messages of a notification center (iOS 26.0): the protocols
`NotificationCenter.MainActorMessage` and `NotificationCenter.AsyncMessage`, the identifiers
`MessageIdentifier` and `BaseMessageIdentifier`, `ObservationToken`, the methods of
`NotificationCenter` that observe, post and iterate messages, and the three messages of
Foundation that other areas declare: `FileManager.UbiquityIdentityDidChangeMessage`,
`ProcessInfo.PowerStateDidChangeMessage` and `ProcessInfo.ThermalStateDidChangeMessage`.
Statements are own-words summaries. Matching of names and senders, and the delivery of a
`Notification`, are those of `docs/spec/Foundation/NotificationCenter.md`. The oracle has not
been asked anything for this area yet.

## Sources

Read on 2026-12-21.

- [Guide] https://developer.apple.com/documentation/foundation/notification-center-messages
- [MA] https://developer.apple.com/documentation/foundation/notificationcenter/mainactormessage and
  its pages `name`, `subject`, `makemessage(_:)`, `makenotification(_:)`
- [As] https://developer.apple.com/documentation/foundation/notificationcenter/asyncmessage and the
  same four member pages
- [Id] …/notificationcenter/messageidentifier, its pages `messagetype`,
  `ubiquityidentitydidchange`, `powerstatedidchange`, `thermalstatedidchange`, and
  …/notificationcenter/basemessageidentifier
- [Tok] …/notificationcenter/observationtoken and …/notificationcenter/removeobserver(_:)-2gmm0
- [Add] …/notificationcenter/addobserver(of:for:using:) with the suffixes `-4d19x`, `-90os`,
  `-56bn4`, `-twm3`, `-t1wr`, `-64uw3`
- [Post] …/notificationcenter/post(_:subject:)-87dbk, post(_:)-19s7b, post(_:subject:)-5271w,
  post(_:)-7ia4j
- [Seq] …/notificationcenter/messages(of:for:buffersize:) with `-4tof0`, `-1ub69`, `-623kg`
- [Msg] …/filemanager/ubiquityidentitydidchangemessage,
  …/processinfo/powerstatedidchangemessage, …/processinfo/thermalstatedidchangemessage
- [Prop] Apple's proposal SF-0011,
  https://github.com/swiftlang/swift-foundation/blob/main/Proposals/0011-concurrency-safe-notifications.md
- [OSS] swift-foundation at commit 5fa10afe2b806f979c8a888e8bdeef0b321bf33c (the pinned
  toolchain's), https://github.com/swiftlang/swift-foundation/tree/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/NotificationCenter :
  `NotificationCenterMessage.swift`, `MainActorMessage.swift`, `AsyncMessage.swift`,
  `AsyncMessage+AsyncSequence.swift`, `ActorQueueManager.swift`. Its branches for Apple's
  framework build call an Objective-C registration that is not published. It is newer than iOS
  26.2, so where a golden differs, the golden is right.

## Scope

All declarations of [MA], [As], [Add], [Post], [Seq], [Tok] carry iOS 26.0, so the oracle's iOS
26.2 has them. `api-docs/Foundation.json` files the new types here, the methods of the class
under `Foundation/NotificationCenter`, and the witnesses of the three messages under the areas
of their types.

Outside: every other message type and identifier ([Id] lists many; each belongs to the area of
its message), and the constant `NSNotification.Name.NSUbiquityIdentityDidChange`, which Nashi
does not declare (a probe reads the name from the message type instead).

## Documented behavior

### The protocols

- `MainActorMessage` refines `SendableMetatype`; its messages are delivered on the main actor,
  synchronously with the post ([MA]). `AsyncMessage` refines `Sendable`; its messages are
  delivered asynchronously in an arbitrary isolation ([As]).
- Each has `associatedtype Subject` without constraint, `name`, `makeMessage(_:)` returning an
  optional, and `makeNotification(_:)`; the last three have default implementations ([MA], [As];
  on the main actor protocol the two functions are `@MainActor`).
- The defaults: `name` is the fully qualified name of the message type; `makeMessage` returns
  nil; `makeNotification` returns a notification holding only the name ([Prop], [OSS]).

### Identifiers

- `MessageIdentifier` has `associatedtype MessageType`. `BaseMessageIdentifier<MessageType>` is
  its one documented conforming type, with an `init()` for each of the two protocols. A static
  member on the protocol, constrained by `Self`, gives the call site `for: .someName` ([Id]).
- The three identifiers of this area name the three messages of Foundation ([Id]).

### Observing and ending

- `addObserver(of:for:using:)` takes a subject instance or the subject's metatype; the metatype
  means every subject. With a message type instead of an identifier the subject defaults to nil,
  again every subject. The observer gets the message only, not the subject. A subject instance
  requires `Subject: AnyObject` ([Add], [Prop]).
- Each call returns an `ObservationToken` (`Hashable`, `Sendable`). The observation ends when
  the token is discarded, or by `removeObserver(_:)` ([Tok], [MA]). The result is not marked
  discardable [OSS].
- [OSS]: copies of a token share one registration, which ends when the last copy is released.
  The token holds its center weakly. `removeObserver(_:)` on a center other than the token's
  does nothing and leaves the observation in place; a second removal does nothing.

### Posting and the bridge to `Notification`

- `post(_:subject:)` posts for a subject instance, `post(_:)` with no subject. The main actor
  forms are `@MainActor` ([Post]).
- Message and `Notification` of the same name reach each other's observers ([Guide], [Prop]).
- [OSS], a posted message: the center posts `makeNotification(message)` after setting its name
  to `Message.name` and its object to the subject (nil without one), whatever the function had
  set, and after adding to its `userInfo` (made empty if nil) one entry under a private key that
  holds the message. So `makeNotification` runs on every post. [Prop] says that a type without
  `makeNotification` reaches notification observers with a nil `userInfo`; [OSS] disagrees (U1).
- [OSS], a delivery to a message observer: if the private entry holds a value of the
  observer's message type, the observer gets that value and `makeMessage` is not called;
  otherwise it gets `makeMessage(notification)`, and nil means no delivery (the runtime logs a
  fault). This also serves two message types that share a name.
- [OSS], main actor: the typed registration is a block registration without a queue whose block
  assumes main actor isolation. So a message observer runs inside the post on the posting
  thread. A post of the name that does not run on the main actor, reaching such an observer,
  violates that assumption (see "Not probed").
- [OSS], asynchronous: the same kind of registration converts on the posting thread and hands
  the message to a queue of the center; a task runs each delivery as a child task of a group. So
  `post` returns without waiting for the observer, and no order between deliveries is promised.

### The asynchronous sequence

- `messages(of:for:bufferSize:)` exists for `AsyncMessage` only, with the three ways of naming
  subject and message; `bufferSize` defaults to 10; the elements never fail ([Seq]).
- [OSS]: the registration is made when an iterator is made, not when `messages` is called. A
  message arriving while no `next()` waits is buffered; when the buffer already holds
  `bufferSize` messages, the oldest is dropped. Cancelling the task that waits in `next()`
  makes it return nil and removes the registration. Releasing the iterator removes it too. The
  sequence holds its subject weakly.

### The three messages of Foundation

- Each has a public `init()` and no other documented property. `Subject` is `FileManager` for the
  identity message and `ProcessInfo` for the two others ([Msg]).
- Each interoperates with one notification, in both directions ([Msg]):
  `NSUbiquityIdentityDidChange`, `NSNotification.Name.NSProcessInfoPowerStateDidChange`
  (`NSProcessInfoPowerStateDidChangeNotification` in Nashi), and
  `ProcessInfo.thermalStateDidChangeNotification`. Therefore `name` is that notification's name
  and `makeMessage` of such a notification gives a message.
- The identity message is a `MainActorMessage`, the other two are `AsyncMessage`s ([Msg]).

## Oracle answers

None yet.

## Unspecified: confirm with a probe

A probe records booleans, counts and names, never a private key's value. Messages of the probe's
own are declared at file scope.

- U1. What a `Notification` block observer sees of a posted message whose type keeps both default
  functions: name equal to `Message.name`, object identical to the subject, `userInfo` nil or not,
  and its `count` (0, 1). The same with a `makeNotification` returning one string key (count 1 or
  2), and with one that sets another name and object (which of the two survive).
- U2. The default `name` of a message type at file scope: is it `String(reflecting:)` of the type
  (record the comparison), and of a type nested in another and of a generic type.
- U3. The default `makeNotification(_:)`: its name, a nil or non-nil object and `userInfo`; the
  default `makeMessage(_:)` on a notification of that name: nil or not.
- U4. Post message, observe message: is the received value the posted one (a stored property the
  notification never carries), and how often `makeMessage` and `makeNotification` run with 0, 1
  and 2 message observers (counted).
- U5. Post `Notification`, observe message: `makeMessage` returning a value delivers it; returning
  nil delivers nothing and leaves other observers served. Two message types with one name: what
  the observer of the second gets when the first is posted.
- U6. Subject matching, for each protocol: observers of instance `a`, of instance `b`, of the
  metatype and of the message type with nil; counts after a post for `a`, a post without subject,
  and a `Notification` post with object `a`, with nil, and with an object of another class.
- U7. A message whose `Subject` is not a class: observers by metatype and `post(_:)` receive.
- U8. Main actor timing: is the observer done when `post` returns, and the order between a
  message observer and a `Notification` block observer of the same name registered in either
  order (record the sequence of both registrations).
- U9. Asynchronous timing: has the observer run when `post` returns (hold it until after the
  return is recorded), is it on the main thread for a post from the main thread, and is a
  `Notification` observer of the same name done at the return.
- U10. Token: discarded result (`_ =`) then post: 0 or 1 delivery; token kept, copy kept and
  original dropped, both dropped; `removeObserver` once and twice; removal on another center,
  then post on the first: still delivered or not; removal from inside the observer.
- U11. Token values: a copy equals its original and hashes alike; tokens of two registrations on
  one center differ. Tokens of the first registration on two new centers: equal or not (record;
  [OSS] compares a number that each center may count by itself).
- U12. Lifetimes: after the token is dropped or removed, is the observer closure released (a weak
  reference to a captured object); does a live token keep a center of one's own alive; does the
  registration keep its subject alive.
- U13. Sequence: messages posted after `messages(...)` and before `makeAsyncIterator()` are seen
  or not; with `bufferSize` 1 and 2 and three posts before the first `next()`, which arrive; the
  default size with 11 posts; `next()` of a waiting task after cancellation returns nil.
- U14. The three messages: `name.rawValue`; `makeMessage` of a notification of that name with no
  object and `userInfo`, and with an object of the wrong class: nil or not (main actor for the
  identity message); `makeNotification(Type())`: name, object, `userInfo`.
- U15. The three messages end to end on a center of one's own: a `Notification` of the name reaches
  the identifier's observer and the type's observer; a posted message reaches a `Notification`
  observer, with the object equal to the subject.
- U16. The identifiers: `addObserver(of: ProcessInfo.self, for: .powerStateDidChange)` and the
  like receive what the type form receives (covered by U15). `BaseMessageIdentifier()` of a
  probe's own message used with each identifier overload.

## Boundaries and interactions of each symbol

| Symbol | Boundaries | Meets |
|---|---|---|
| `name` | default, overridden, shared by two types | U1, U2, U5 |
| `makeMessage` | value, nil, default | U3 to U5, U14 |
| `makeNotification` | default, sets name, object, `userInfo` | U1, U3, U4 |
| identifiers | each of the three, one of the probe's own | U15, U16 |
| `addObserver` | instance, metatype, nil, discarded token | U6, U7, U10 |
| `post` | with and without subject, both protocols | U6 to U9 |
| `messages` | `bufferSize` 1, 2, default; cancel | U13 |
| `removeObserver` | twice, other center, during delivery | U10 |
| `ObservationToken` | copy, two registrations, two centers | U10 to U12 |

## Means of observation

- A center of one's own for each probe, so that nothing of the system arrives.
- Main actor members are called inside `MainActor.assumeIsolated` from a probe that runs on the
  main thread. Asynchronous deliveries are awaited with a bounded wait (a semaphore with a time
  limit, never an unbounded `await` or `next()`), and a count of zero is read after a second
  message that is known to arrive, or after the bounded wait.
- A probe of a cancelled or released sequence asks no `next()` after the cancellation.

## Not probed

- A post off the main actor that reaches a `MainActorMessage` observer (from [OSS] the process is
  expected to end). To settle: one `Notification` post from a background thread with one such
  observer; the bounding probe is the same post from the main thread.
- `bufferSize` 0 or negative with an arriving message (from [OSS] the drop of the oldest has
  nothing to remove). To settle: size 0 and one post; the bounding probe is size 1.
- `next()` begun in a task that is already cancelled: [OSS] suggests it may not return. To settle:
  that call behind a bounded wait.
- The fault logged when `makeMessage` returns nil; subclasses of `NotificationCenter`.

## Probes

At most forty besides the compile probes, one compile probe a symbol, named by the
`compileProbe` fields of `api-docs/Foundation.json`. U1 to U16 are the list; the pairs that share
a setup go in one probe only where the recorded keys keep the behaviors apart.
The probes of U1 to U16 are named `u<n>_…`. U8 is recorded without the order between the two
registrations: each subscriber has its own log, and no probe records which of them was served
first (R65); the probe registers them in either order and records that each ran before `post`
returned.

## What Nashi declares

`Sources/Foundation/Notification/NotificationCenterMessages.swift`, all trapping. The implementer
removes the three entries of `docs/known-gaps.md` (under `Foundation/ProcessInfo` and
`Foundation/FileManager`) once their compile probes pass.
