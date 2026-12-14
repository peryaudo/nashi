<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/KVO

This memo covers key-value observing as the root class `NSObject` supplies it, and the Swift
layer over it. The topics are registering and removing an observer
(`addObserver(_:forKeyPath:options:context:)`, the two `removeObserver` members), the callback
`observeValue(forKeyPath:of:change:context:)` and its change dictionary, the manual notification
pairs (`willChangeValue(forKey:)`/`didChangeValue(forKey:)` and the indexed and set-mutation
variants), automatic notification and its switch (`automaticallyNotifiesObservers(forKey:)`),
dependent keys (`keyPathsForValuesAffectingValue(forKey:)`), `observationInfo`, and the Swift
key-path API (`observe(_:options:changeHandler:)`, `NSKeyValueObservation`,
`NSKeyValueObservedChange`, `NSKeyValueObservingCustomization` and the key-path
`willChange…`/`didChange…` members).

Everything under "Documented behavior" is my own summary of the cited source. Nothing is quoted.
"Unspecified: confirm with a probe" marks what the sources leave open; each such item names the
inputs that distinguish the possible answers (R59). The recorded results are under “Oracle
answers”. When the oracle disagrees with a documented statement, the oracle decides (PROMPT.md §3).

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart. Reference pages were read as
the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). `api-docs/Foundation.json` gives each
symbol's exact URL under `url`.

| Tag | Source |
|---|---|
| [KVO] | https://developer.apple.com/documentation/objectivec/nskeyvalueobserving (overview, topic lists) |
| [add] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/addobserver(_:forkeypath:options:context:) |
| [rm] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/removeobserver(_:forkeypath:) |
| [rmc] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/removeobserver(_:forkeypath:context:) |
| [obs] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/observevalue(forkeypath:of:change:context:) |
| [will] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/willchangevalue(forkey:) and `didchangevalue(forkey:)` |
| [idx] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/willchange(_:valuesat:forkey:) and `didchange(_:valuesat:forkey:)` |
| [setm] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/willchangevalue(forkey:withsetmutation:using:) and `didchangevalue(forkey:withsetmutation:using:)` |
| [auto] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/automaticallynotifiesobservers(forkey:) |
| [dep] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/keypathsforvaluesaffectingvalue(forkey:) |
| [info] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/observationinfo |
| [observe] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/observe(_:options:changehandler:) |
| [kp] | the key-path pages under the same path: `willchangevalue(for:)`, `didchangevalue(for:)`, `willchange(_:valuesat:for:)`, `didchange(_:valuesat:for:)`, `willchangevalue(for:withsetmutation:using:)`, `didchangevalue(for:withsetmutation:using:)` |
| [chg] | https://developer.apple.com/documentation/foundation/nskeyvaluechange and the case page `setting` |
| [opt] | https://developer.apple.com/documentation/foundation/nskeyvalueobservingoptions and its page `prior` |
| [key] | https://developer.apple.com/documentation/foundation/nskeyvaluechangekey and its page `kindkey` |
| [setk] | https://developer.apple.com/documentation/foundation/nskeyvaluesetmutationkind and the case page `union` |
| [kvoo] | https://developer.apple.com/documentation/foundation/nskeyvalueobservation and its page `invalidate()` |
| [ochg] | https://developer.apple.com/documentation/foundation/nskeyvalueobservedchange and its page `indexes` |
| [cust] | https://developer.apple.com/documentation/foundation/nskeyvalueobservingcustomization |
| [swift] | Article "Using Key-Value Observing in Swift": https://developer.apple.com/documentation/swift/using-key-value-observing-in-swift |
| [G-basic] | Key-Value Observing Programming Guide, "Registering for Key-Value Observing": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueObserving/Articles/KVOBasics.html |
| [G-comp] | the Guide, "KVO Compliance": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueObserving/Articles/KVOCompliance.html |
| [G-dep] | the Guide, "Registering Dependent Keys": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueObserving/Articles/KVODependentKeys.html |
| [G-impl] | the Guide, "Key-Value Observing Implementation Details": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueObserving/Articles/KVOImplementation.html |
| [OSS] | Apple's official Swift overlay of Foundation as last published in the Swift repository (Apache-2.0 with Runtime Library Exception): https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/NSObject.swift |

[OSS] is an old release of the overlay; the SDK's current overlay is not published. It is cited
for the shape of the Swift layer and as a hint for the probes, never as an answer about the
current simulator: every behavior taken from it below is also listed as Unspecified.

The pages of the Objective-C members of [KVO] give no introduction versions, except [rmc]
(iOS 5.0) and [dep] (iOS 2.0). Their `api-docs` entries carry `{}` where the page gives none,
as the KVC entries do. The key-path members give iOS 8.0 and no visionOS version; their entries
say `null` for visionOS.

## Scope

### The declarations

88 entries of `api-docs/Foundation.json` have `"area": "Foundation/KVO"`:

- The seven types moved here from `Foundation/TypeIndex`, with their members now transcribed:
  `NSKeyValueChange`, `NSKeyValueObservingOptions`, `NSKeyValueSetMutationKind`,
  `NSKeyValueChangeKey`, `NSKeyValueObservation`, `NSKeyValueObservedChange`,
  `NSKeyValueObservingCustomization`. Their compile probes stay the TypeIndex ones.
- 13 members of `NSObject` [KVO]: `addObserver(_:forKeyPath:options:context:)`,
  `removeObserver(_:forKeyPath:)`, `removeObserver(_:forKeyPath:context:)`,
  `observeValue(forKeyPath:of:change:context:)`, `willChangeValue(forKey:)`,
  `didChangeValue(forKey:)`, `willChange(_:valuesAt:forKey:)`, `didChange(_:valuesAt:forKey:)`,
  `willChangeValue(forKey:withSetMutation:using:)`, `didChangeValue(forKey:withSetMutation:using:)`,
  the class methods `automaticallyNotifiesObservers(forKey:)` and
  `keyPathsForValuesAffectingValue(forKey:)`, and the property `observationInfo`.
- The marker protocol `_KeyValueCodingAndObserving` and the conformance of `NSObject` to it.
  No reference page exists for the protocol (its path under `foundation/` answers 404); [OSS]
  gives all there is of it: an empty public protocol, adopted by `NSObject`, that exists so the
  key-path members can name `Self` (R6 exception: official OSS gives everything known).
- The seven key-path members, which the documentation lists under `NSObject` ([observe], [kp])
  and [OSS] declares in an extension of `_KeyValueCodingAndObserving`. Their `api-docs` names
  are `_KeyValueCodingAndObserving.<member>` because that is where they are declared;
  `observe(_:options:changeHandler:)`, `willChangeValue(for:)`, `didChangeValue(for:)`,
  `willChange(_:valuesAt:for:)`, `didChange(_:valuesAt:for:)`,
  `willChangeValue(for:withSetMutation:using:)`, `didChangeValue(for:withSetMutation:using:)`.
- Cases and initializers: `NSKeyValueChange.setting/insertion/removal/replacement` and
  `init(rawValue:)`; `NSKeyValueSetMutationKind.union/minus/intersect/set` and
  `init(rawValue:)`; `NSKeyValueObservingOptions.new/old/initial/prior` and `init(rawValue:)`;
  `NSKeyValueChangeKey.indexesKey/kindKey/newKey/notificationIsPriorKey/oldKey` and
  `init(rawValue:)`.
- `NSKeyValueObservedChange.Kind` (alias of `NSKeyValueChange`), `kind`, `newValue`,
  `oldValue`, `indexes`, `isPrior`; `NSKeyValueObservation.invalidate()`; the two requirements
  of `NSKeyValueObservingCustomization`, `automaticallyNotifiesObservers(for:)` and
  `keyPathsAffectingValue(for:)`.
- The conformances each type page lists (`BitwiseCopyable`, `Equatable`, `Hashable`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`; `OptionSet`, `SetAlgebra`,
  `ExpressibleByArrayLiteral` for the options; `Sendable` and `SendableMetatype` for
  `NSKeyValueObservedChange` and `NSKeyValueObservation`).

### What Nashi declares

- `Sources/Foundation/Root/include/Foundation/NSKeyValueObserving.h` declares the three integer
  enumerations, the string-backed `NSKeyValueChangeKey` as `swift_newtype(enum)` (so Swift sees
  `init(rawValue:)` and no unlabeled initializer, as [key] shows), and the categories of
  `NSObject` with the eleven members that Objective-C can express. Swift's importer gives
  `options` of `addObserver` its `= []` default because the type is an option set.
- The integer values in that header match the U1 goldens.
- `Sources/Foundation/Root/KeyValueObserving.m` holds the Objective-C entry points and notifying subclass accessors.
  `KeyValueObservationState.swift` manages registrations, dependencies and pending deliveries.
- `Sources/Foundation/Root/KeyValueObserving.swift` declares the five change-key constants (as read-only static properties), the two `IndexSet` members of
  `NSObject`, `_KeyValueCodingAndObserving`, `NSKeyValueObservedChange`,
  `NSKeyValueObservingCustomization`, `NSKeyValueObservation` (runtime name
  `_NSKeyValueObservation`, as its page's declaration shows) and the key-path members.
- `willChange(_:valuesAt:forKey:)` and `didChange(_:valuesAt:forKey:)` are plain Swift members
  of an `NSObject` extension, because `IndexSet` has no Objective-C bridge here yet; as such a
  subclass cannot override them. The implementer may move them to Objective-C once the bridge
  exists; the declared signatures must not change.

### Not in this area

- The overrides of the observer members on `NSArray`, `NSOrderedSet` and `NSSet`
  (`addObserver(_:toObjectsAt:forKeyPath:options:context:)` and the like) belong to those
  collection areas; they are recorded in `docs/known-gaps.md`.
- `NSKeyValueSharedObservers` and `NSKeyValueSharedObserversSnapshot` (iOS 18) stay in
  `Foundation/TypeIndex`.
- `KeyValueObservingPublisher` (Combine's `publisher(for:)`): `Combine/FoundationIntegration`.
- Key-value coding itself: `docs/spec/Foundation/KVC.md`. Observation reuses its key and key
  path rules (KVC B1–B3) for what a key path names.

## Documented behavior

### Registration [add] [rm] [rmc] [G-basic]

- B1. `addObserver(_:forKeyPath:options:context:)`, sent to the observed object, registers
  `observer` for the key path, which is read relative to the receiver. The observer gets
  `observeValue(forKeyPath:of:change:context:)` messages afterwards [add].
- B2. Registration retains neither the observed object, nor the observer, nor the context [add]
  [G-basic].
- B3. `context` is an arbitrary pointer handed back unchanged in every notification of that
  registration [add] [obs]. The guide recommends the address of a static variable per class so
  that a superclass's registrations can be told apart [G-basic].
- B4. One observer may be registered more than once for the same key path with different
  contexts; `removeObserver(_:forKeyPath:context:)` removes the registration with that context
  [rmc].
- B5. Removing a registration that does not exist is an error [rm] [rmc]; the guide names the
  exception it raises as a range exception [G-basic]. See "Ended the process".
- B6. After removal, the observer gets no more notifications for that key path and object
  [G-basic].
- B7. An observer is not removed automatically when it is deallocated; the observed object keeps
  sending to it [G-basic]. A program must remove registrations before either object goes away
  [rm] [rmc].

### Options [opt] [G-basic]

- O1. `.new` asks for the new value in the change dictionary, `.old` for the value before the
  change; both may be combined. An empty set gives neither.
- O2. `.initial` sends one notification at once, before `addObserver` returns.
- O3. `.prior` sends an extra notification before each change, in addition to the one after.
  The prior notification's dictionary carries `notificationIsPriorKey` with a boolean true
  `NSNumber` and never carries `newKey`; that key is absent from every other notification. The
  notification after the change has the same entries it would have without `.prior` [opt]
  [G-basic].

### The callback and the change dictionary [obs] [key] [chg] [G-basic]

- N1. The observer receives the key path as registered, the observed object, the change
  dictionary and the context [obs] [G-basic].
- N2. `kindKey` maps to an `NSNumber` holding a `NSKeyValueChange` raw value [key].
  `.setting` is used for a `setValue(_:forKey:)`, a call of the KVC setter, or a plain
  `willChangeValue(forKey:)`/`didChangeValue(forKey:)` pair. `.insertion`, `.removal` and
  `.replacement` are used for mutations through a collection proxy, the KVC collection mutation
  methods, or the indexed/set pairs [key] [chg].
- N3. With `.new`/`.old`, an object value is given as is; a scalar or structure is wrapped as
  KVC wraps it (an `NSNumber` or `NSValue`) [G-basic].
- N4. For an ordered to-many change, `indexesKey` maps to an index set of the affected indexes,
  and the old/new entries are arrays of the affected elements [G-basic] [key].
- N5. A notification that reaches `NSObject`'s own `observeValue` is treated as a programming
  error: the guide says `NSObject` raises an internal-inconsistency exception there [G-basic].
  An observer should pass contexts it does not recognize to `super` [G-basic].

### Automatic and manual notification [G-comp] [auto] [will] [idx] [setm]

- A1. By default every KVC-compliant property notifies automatically when changed through its
  accessor, `setValue(_:forKey:)`, `setValue(_:forKeyPath:)` on an object up the path, or a
  mutable collection proxy [G-comp] [auto].
- A2. `automaticallyNotifiesObservers(forKey:)` returns true by default; the default looks for a
  class method `automaticallyNotifiesObserversOf<Key>` and returns its result when present
  [auto]. A subclass that returns false for a key takes over notification for it [G-comp].
- A3. Manual notification brackets the change with `willChangeValue(forKey:)` and
  `didChangeValue(forKey:)`, always paired with the same key [will]. The change kind is
  `.setting` [will]. Manual and automatic notifications may coexist [G-comp].
- A4. Several keys changed by one operation are notified by nesting the pairs [G-comp].
- A5. `willChange(_:valuesAt:forKey:)`/`didChange(_:valuesAt:forKey:)` bracket a change to an
  ordered to-many property at the given indexes with the given kind [idx] [G-comp].
- A6. `willChangeValue(forKey:withSetMutation:using:)`/`didChangeValue(...)` bracket a change to
  an unordered to-many property; the kind of set mutation and the objects involved are given
  [setm].
- A7. An override of any of these must call `super` [will] [idx] [setm].
- A8. The isa of an observed object may change to a generated intermediate class; `class`
  (Swift `type(of:)` through the Objective-C method) is the right way to ask the class [G-impl].

### Dependent keys [dep] [G-dep]

- D1. `keyPathsForValuesAffectingValue(forKey:)` gives the key paths whose changes also count as
  changes of `key`. Once an observer registers for `key`, KVO itself observes those paths on the
  same instance and notifies the `key` observer when any of them changes [dep].
- D2. The default looks for a class method `keyPathsForValuesAffecting<Key>` (key with an
  uppercase initial) and returns its set when present [dep] [G-dep].
- D3. Overrides should union `super`'s answer [dep] [G-dep].
- D4. Key paths through a to-many relationship are not supported as dependencies [G-dep].

### `observationInfo` [info]

- I1. An opaque pointer describing all registrations on the object; by default kept in a global
  table keyed by address. A class may store it itself by overriding the property but must not
  send messages to the stored data.

### The Swift key-path API [observe] [kvoo] [ochg] [cust] [swift] [OSS]

- S1. `observe(_:options:changeHandler:)` starts observing the property the key path names and
  returns an `NSKeyValueObservation`; observation stops when that object is invalidated or
  deallocated [observe] [kvoo].
- S2. Observed properties must be `@objc dynamic` members of an `NSObject` subclass [swift].
- S3. With no options, `oldValue` and `newValue` of the change are nil [swift] [ochg].
- S4. `indexes` is nil unless the key path names an ordered to-many property [ochg]. `isPrior`
  is true only for the notification sent before a change because `.prior` was given [ochg].
- S5. `invalidate()` is called by the observation's deinitialization [kvoo].
- S6. `NSKeyValueObservingCustomization` is optional; a class that adopts it answers the two
  questions (automatic notification, affecting key paths) in terms of `AnyKeyPath` [cust].
- S7. In [OSS] the observation registers a private helper object as an ordinary observer with
  context nil and the key path's KVC string, keeps the observed object weakly, and on
  invalidation removes that registration; a second `invalidate()` or one after the object is gone
  does nothing. Its change gives `nil` new/old values when the dictionary lacks them and, for an
  optional `Value`, maps `NSNull` to `.some(nil)`. Only a probe tells whether the current SDK
  does the same (U12–U15).
- S8. The key-path `willChange…`/`didChange…` members convert the key path to its KVC string and
  call the string members [OSS].

## Means of observation

- Test classes are Swift `NSObject` subclasses written in the probe, with `@objc dynamic`
  properties; observers are `NSObject` subclasses overriding `observeValue` and appending one
  record per call to a log (key path, whether `object` is the observed instance, the context
  pointer compared with the probe's static pointers, and each dictionary entry).
- Dictionary entries are recorded by key raw string, then by value: `(v as? NSNumber)?.intValue`
  for the kind, `is NSNull`, `as? Int`, `as? String`, `as? [Int]`, and for indexes
  `(v as? IndexSet).map(Array.init)` or `(v as? NSIndexSet)` element lists.
- Order is recorded as the sequence of log records, interleaved with markers the probe appends
  before and after each mutation.
- Swift change handlers append `kind.rawValue`, `oldValue`, `newValue`, `indexes`, `isPrior`.
- Calls expected to end the process get their own probe each (see "Ended the process").

## Unspecified: confirm with a probe

- U1. The raw values. Record `rawValue` of the four `NSKeyValueChange` cases, of the four
  `NSKeyValueSetMutationKind` cases, and of the four options. These twelve points have no rule
  that generates them and must be recorded whole (R68).
- U2. The raw strings of the five `NSKeyValueChangeKey` constants: record each `rawValue`
  whole (R68). Also record whether `NSKeyValueChange(rawValue: 0)` and `(rawValue: 5)` are nil.
- U3. Which entries a `.setting` notification carries for each option set: register with `[]`,
  `.old`, `.new`, `[.old, .new]` and set an `Int` property 1 → 2; record the key set of the
  dictionary and the values. Tells apart: kind always present or not; old/new present only when
  asked.
- U4. Setting a property to the value it already has: does an automatic notification still
  happen? Set 2 → 2 and count notifications (0 or 1).
- U5. The `.initial` notification: its kind, whether it carries `newKey` when `.new` is given and
  `oldKey` when `.old` is given, and its position relative to the return of `addObserver`
  (marker before/after).
- U6. The `.prior` pair: record both dictionaries for `[.old, .new, .prior]` and 1 → 2; tells
  whether the prior one carries `oldKey`, and what `notificationIsPriorKey` holds
  (`NSNumber` true / absent in the second).
- U7. Values of an optional object property going nil → "a" → nil with `[.old, .new]`: is the
  nil value given as `NSNull` or as an absent key?
- U8. Relative order of several observers of one key is unspecified by the documentation.
  The two-observer probe records each observer’s deliveries in its own log under R65.
  See the fuzzer's simulator records under “Oracle answers” for KVC assignment order.
- U9. Registering the same observer twice with the same key path and context: one or two
  notifications per change; then one `removeObserver(_:forKeyPath:context:)`: does one remain?
- U10. `removeObserver(_:forKeyPath:)` with two registrations of different contexts: which one
  goes (first or last registered)? Record the context of the remaining notifications.
- U11. Nested manual pairs: `willChange(a)`, `willChange(b)`, change, `didChange(b)`,
  `didChange(a)` — order of the two notifications, and with `.prior`, the order of all four.
  Also a manual pair with automatic notification on: one or two notifications.
- U12. Indexed changes: `willChange(.insertion, valuesAt: [1], forKey: "items")`, insert, then
  `didChange`; record kind, indexes and old/new arrays for options `[.old, .new]`; repeat for
  removal and replacement. Same through `mutableArrayValue(forKey:)` `insert`, `remove`,
  `replaceObject`, and `append`.
- U13. Set mutations: for each `NSKeyValueSetMutationKind` with objects `{x}` on a set property
  `{a}`, record kind (insertion/removal/replacement/setting), and the old/new entries.
- U14. Dependent keys: `fullName` affected by `first` and `last` through a
  `keyPathsForValuesAffectingFullName` class method and through an override; record the key path
  in the notification (`fullName`), the old/new values, and the count of notifications when both
  change within one `willChange`/`didChange` of each.
- U15. A key path `a.b` observed on `x`: changing `x.a.b` and replacing `x.a` both notify? Record
  counts and the new value; then change the old `a`'s `b` after the replacement and record
  the count (0 or 1; no page says).
- U16. `automaticallyNotifiesObserversOf<Key>` returning false: no automatic notification, and
  manual pairs still deliver.
- U17. The default answers: `NSObject.automaticallyNotifiesObservers(forKey: "x")` and
  `keyPathsForValuesAffectingValue(forKey: "x")` (empty set or not) on a class with no
  customization; `observationInfo` nil before registration, non-nil after, nil after removal.
- U18. `type(of:)` and `object_getClass` difference after registration (A8): record
  `NSStringFromClass(type(of: o))` before and after, and `o.isKind(of:)`.
- U19. The Swift API: for `observe(\.value, options: [.old, .new])` record each change's
  `kind.rawValue`, `oldValue`, `newValue`, `isPrior`, `indexes` for 1 → 2; with `[]`; with
  `.initial` (the first change's old value); with `.prior`.
- U20. Optional values through `observe` (S7): for an `@objc dynamic var s: String?` going
  nil → "a" → nil with `[.old, .new]`, record whether `oldValue` is `nil` or `.some(nil)`.
- U21. `invalidate()` twice, and after the observed object is gone: does the process continue?
  After `invalidate()`, a change gives no call. Dropping the last reference to the observation
  stops calls.
- U22. Whether the change handler runs synchronously on the mutating thread before the mutation
  call returns (markers).
- U23. Key-path members: `willChangeValue(for: \.value)`/`didChangeValue(for:)` deliver a
  `.setting` notification to a string-registered observer of `value`.
- U24. `NSKeyValueObservingCustomization` adopted by a class: is
  `automaticallyNotifiesObservers(for:)` consulted for an `observe(_:)` registration and for a
  string registration (count of calls and resulting notifications)?

- U25. Replace the only registration from its prior callback. Record each observer's
  notification phases separately for the in-flight assignment and the next assignment.
  The first set of logs tells whether the closing notification reaches the original
  observer, the replacement, or neither. The second checks that the replacement took effect.
- U26. Register a string observer first, then observe the same property through a key
  path whose customization returns false. Assign once and record the new values in
  separate logs to tell whether either or both registrations receive the automatic change.
  Repeat with the typed registration first.
  For each registration order, remove the first registration before assigning and record
  the surviving observer's new values. The two logs tell whether automatic delivery
  follows the surviving registration's setting or the original setting
  (`u26_remove_string_first`, `u26_remove_typed_first`).
  Also register a string observer for a two-component path before adding a typed
  observer of its intermediate property whose customization returns false. Replace the
  intermediate and record the new leaf numbers separately for both observers to see
  whether each receives the automatic change (`u26_path_registration_first`).
- U27. Assign through a dynamic setter on a class that overrides both public string
  notification methods and calls super. Record the hook calls and the observer's new
  values to tell whether automatic delivery goes through the overrides.

## Ended the process

From oracle run `001797222915500-39bf4a78`. Each entry gives only that the process ended, the
precondition, and the public probes that bound it (R66). No golden records an exception name.
The documented exception kinds stay in B5 and N5 as documentation statements and are not oracle
answers.

- E1. The process ended when `removeObserver(_:forKeyPath:)` was sent to a fresh
  `Model: NSObject` for an observer that had never been registered for key `value`. It also
  ended when a `Model` with one registration for `value` at context A was sent
  `removeObserver(_:forKeyPath:context:)` with context B. Precondition: removal needs a
  registration with a matching observer and key, and the context overload also needs a
  matching context (B5). Bounding probes: `e1_remove_unregistered` and
  `e1_remove_unregistered_context` remove registrations that exist and survive, and
  `b4_remove_with_context` removes one of two registrations with distinct contexts.
- E2. The process ended when a model changed from 1 to 2 while a plain `NSObject` was
  registered for `Model.value` with empty options and a nil context. That observer did not
  override `observeValue(forKeyPath:of:change:context:)`. Precondition: an observer that gets a
  delivery must handle it (N5). Bounding probes: `e2_observer_without_override` stops after
  registration, before any delivery, and survives. `u3_setting_none` makes the same change with
  an observer that handles the callback.
- E4. The process ended on a `Tagged: NSObject` whose scalar `String` property `tag` (value
  `"t"`) was observed with old and new values. The call was
  `willChangeValue(for:withSetMutation:using:)` with that key path, `.union` and `["x"]`.
  Precondition: with old values requested, a set mutation needs a property that holds a set.
  Bounding probes: `u23_key_path_set_mutation` makes the union on an `NSSet` property with the
  same options. `u23_key_path_set_mutation_minus` uses a scalar property with `.minus` and only
  `.prior`, and survives.

E3 survived. An unmatched `didChangeValue(forKey:)` with an active observer delivered no
callback (`e3_did_without_will`).

## Oracle answers

Probe IDs below refer to public goldens under `conformance/goldens/Foundation/KVO/`.

| Item | Recorded behavior | Public probes |
|---|---|---|
| U1 | Change kinds setting, insertion, removal, replacement and set mutations union, minus, intersect, set each use 1 through 4 in that order. Options new, old, initial, prior use 1, 2, 4, 8 respectively. Unnamed mutation raw values round-trip at 0, 5 and 6. | `u1_change_raw_values`, `u1_mutation_raw_values`, `u1_option_raw_values`, `u1_mutation_init_raw`, `u1_option_set_algebra` |
| U2 | Change key strings are `indexes`, `kind`, `new`, `notificationIsPrior` and `old`. Unnamed change raw values round-trip at 0, 5 and 6. The empty change-key string is distinct from the kind key. | `u2_change_key_raw_values`, `u2_change_init_raw`, `u2_change_key_init_raw` |
| U3–U4 | A setting carries kind 1 and the requested old and new values. Assigning the same value delivers a change. | `u3_setting_none`, `u3_setting_old`, `u3_setting_new`, `u3_setting_old_new`, `u4_same_value` |
| U5–U7 | Initial delivery precedes the return from registration, carries kind 1 and includes only the requested new value. Setting prior delivery includes a true prior flag and the requested old value. It omits the new value. The later delivery has no prior flag. Requested nil values are `NSNull`. | `u5_initial_none`, `u5_initial_old`, `u5_initial_new_old`, `u6_prior_old_new`, `u6_prior_only`, `u6_prior_initial`, `u7_optional_nil`, `u7_optional_initial_nil` |
| U8–U10 | Both observers receive their own option payloads. Duplicate registration delivers twice and one removal leaves one registration. Contextless removal picked the last of two and of three registrations. The two-observer probe records separate logs and leaves relative order between observers open. | `u8_two_observers`, `u9_duplicate_registration`, `u10_remove_without_context_two`, `u10_remove_without_context_three` |
| U11 | Distinct manual pairs can close in either order. Prior deliveries occur at opening and ordinary deliveries at closing. Same-key nesting produces two deliveries. The manual pair around an automatic setter produces one delivery at the setter and a second at manual close. | `a4_u11_nested_two_keys`, `u11_nested_prior`, `u11_nested_same_key`, `u11_manual_pairs_closed_in_opening_order`, `u11_manual_with_automatic` |
| U12 | Indexed edits carry the edit kind and indexes even without options. Insertions give new elements only, removals old elements only, and replacements both when requested. Whole-array assignment gives a setting. Proxy and direct collection accessor edits use indexed changes. | `u12_manual_insert`, `u12_manual_removal`, `u12_manual_replacement`, `u12_manual_two_indexes`, `u12_manual_no_values`, `u12_manual_prior`, `u12_proxy_add`, `u12_proxy_insert`, `u12_proxy_remove`, `u12_proxy_replace`, `u12_whole_array_set`, `n2_collection_accessor_insert`, `n2_collection_accessor_remove` |
| U13 | Union reports inserted members and stays an insertion when that set is empty. Minus and intersect report removed members. Set replacement reports removed and added members. Replacing `{a, b}` with `{b, c}` reports old `{a}` and new `{c}` in both prior and final deliveries. A union prior delivery already contains the inserted set, an exception to O3. | `u13_union`, `u13_union_present`, `u13_minus`, `u13_minus_absent`, `u13_intersect`, `u13_set`, `u13_set_overlap`, `u13_union_prior`, `u13_proxy_add_remove` |
| U14 | Class-method dependencies and overrides deliver the dependent key's old and new values. Prior delivery includes the dependent old value. The two paired dependency changes with automatic setters produced four deliveries. Dependencies can be transitive and can name a key path. | `u14_dependent_class_method`, `u14_dependent_override`, `u14_dependent_prior`, `u14_dependent_both_in_pair`, `d1_dependent_transitive`, `d1_dependent_on_path` |
| U15 | Leaf changes and intermediate replacement notify on the original root and path. Replaced intermediates stop notifying. A nil intermediate contributes `NSNull`, and paths with three components are observed. | `b1_u15_path_change_leaf`, `u15_path_replace_middle`, `u15_path_old_middle_after_replace`, `u15_path_middle_nil`, `u15_path_prior`, `u15_three_component_path` |
| U16–U18 | Class-method and override switches suppress automatic delivery only when false. Defaults are automatic and no dependencies. Observation info is per object, becomes non-nil during registration and clears after removal. An override receives the pointer to store. The runtime class changes during observation and is restored after removal. The reported class name, kind and membership are preserved. | `u16_class_method_false`, `u16_class_method_true`, `u16_override_false`, `u17_default_answers`, `u17_observation_info`, `u17_observation_info_other_instance`, `i1_observation_info_stored_by_class`, `u18_class_after_observe` |
| U19–U20 | Swift delivery gives the setting kind, requested values, and the prior flag. Initial delivery is synchronous. A missing or null old or new value maps to `.some(nil)` for an optional property in the tested cases, including with empty options. S3 is therefore limited to nonoptional values. Indexed changes carry the changed slice and indexes. | `u19_observe_initial`, `u19_observe_no_options`, `u19_observe_old_new`, `u19_observe_prior`, `u19_observe_set_value`, `u20_observe_optional_none`, `u20_observe_optional_initial`, `u20_observe_optional_old_new`, `s4_observe_array_insert`, `s4_observe_array_remove`, `s4_observe_array_replace_prior` |
| U21–U22 | Invalidating or dropping the token stops delivery. Repeated invalidation and invalidation after the root is gone survive. Registration and change delivery are synchronous, with the handler running on the mutating thread. | `u21_discarded_observation`, `u21_invalidate_twice`, `u21_invalidate_then_change`, `u21_invalidate_after_object_gone`, `u21_release_observation`, `u22_add_observer_synchronous`, `u22_handler_synchronous` |
| U23 | Key-path pairs notify string registrations. Indexed pairs carry the edit kind and slice. Set union on a set property reports the inserted set, and scalar minus with only prior requested delivers removal kind before and after without reading the scalar as a set. | `u23_key_path_pair`, `u23_key_path_pair_no_change`, `u23_key_path_to_string_pair`, `u23_key_path_indexed`, `u23_key_path_indexed_removal`, `u23_key_path_set_mutation`, `u23_key_path_set_mutation_minus` |
| U24 | Swift observation consults key-path customization for the automatic switch and dependencies. String registration does not consult the Swift automatic customization. | `u24_customization_direct`, `u24_customization_observe`, `u24_customization_affecting`, `u24_customization_string` |
| U25 | Removing the original registration and adding its replacement during the prior callback gives neither observer the final notification for that assignment. The next assignment gives the replacement both phases. | `u25_replace_registration_during_prior` |
| U26 | With the string registration first, both observers receive the automatic setting even though the typed customization returns false. With the typed registration first, neither observer receives the automatic setting. | `u26_mixed_automatic_customization`, `u26_typed_registration_first` |
| U26 | Removing the first registration preserves its automatic setting for the surviving observer in both tested orders. When the string registration is removed, the typed observer records the new value `2`. When the typed registration is invalidated, the string observer records no delivery. | `u26_remove_string_first`, `u26_remove_typed_first` |
| U26 | Registering a two-component string path first enables automatic delivery for the intermediate property in the tested case. Replacing the intermediate object delivers the new leaf number `2` to both observers even though the typed customization for the intermediate property returns false. | `u26_path_registration_first` |
| U27 | A dynamic setter calls each override of the string notification pair once, and the observer receives the assigned value when the overrides call super. | `a7_automatic_setter_overrides` |
| B2 | With one registration left in place, both the observer and the observed object were deallocated once the scope that held them ended. | `b2_observer_not_retained` |
| B3 | Each registration's own context pointer came back with its notification (two keys, two contexts). A nil context came back as nil, and the context overload of removal accepted nil for that registration. | `b3_context_returned`, `b3_nil_context` |
| B4, B6 | Removing a registration and adding the same one again gave exactly one delivery per change. After removal of one key's registration, that key gave no more calls while the other key still did; after both were removed, nothing was delivered. | `b4_add_again_after_removal`, `b6_no_calls_after_removal` |
| N1–N3 | A delivery names the registered key path and the observed object. A `String` property gives `String` old and new values. `setValue(_:forKey:)` notifies with kind 1 and the old and new `NSNumber`s. `Bool` and `Double` new values arrive as `NSNumber` (true, 2.25), an `NSRange` as `NSValue` (location 3, length 4). | `n1_string_value`, `n2_set_value_for_key`, `n3_wrapped_scalars` |
| A1 | `setValue(_:forKeyPath:)` sent to the root with `leaf.n` notified an observer registered for `n` on the leaf, with the leaf as object, kind 1, old 1 and new 5. | `a1_set_value_for_key_path` |
| A2, D2 | The default class answers read `automaticallyNotifiesObserversOf<Key>` (false for that key, true for another) and `keyPathsForValuesAffecting<Key>` (its set for that key, empty for another). | `a2_default_reads_class_methods` |
| A3 | A manual pair on a computed, non-dynamic property delivers one kind-1 notification at `didChangeValue`, after the code between the two calls, with the values read before and after. A pair with no change still delivers once with equal old and new values. A pair for a key nobody observes delivers nothing to an observer of another key, and a pair with no observer at all leaves the change in place. | `a3_manual_pair`, `a3_manual_no_change`, `a3_manual_unobserved_key`, `a3_manual_no_observer` |
| A7 | Overrides of `willChangeValue(forKey:)`/`didChangeValue(forKey:)` that call `super` were each called once for an explicit pair, and the observer got its one delivery. | `a7_override_calls_super` |
| S1, S3 | Two `observe` tokens on one property each get their own handler calls; invalidating one stops only its calls. With `.new` only, a nonoptional `oldValue` is nil and the handler gets the observed object. Assigning a whole `NSArray` property through `observe` gives kind 1, the old and new arrays and nil indexes. | `s1_two_observations`, `s4_observe_new_only`, `s4_observe_array_set` |

The Foundation fuzzer's simulator records in `conformance/regressions/Foundation/s0.json`
and `s1.json` supplement U8. For two string registrations on the same key, a KVC assignment
delivered the final notifications newest registration first. In `s1.json`, both registrations
requested prior delivery and received the prior notifications oldest registration first.

## Not probed

- Automatic notification when a dependency introduces the first registration for a key.
  Observe a computed property that declares a dynamic property as a dependency, then add
  a typed observer of the dynamic property whose automatic customization returns false.
  Assign to the dynamic property and record each observer's new values separately. The
  implementation applies the same automatic setting to both links.

- Relative order across observers of different key paths affected by one change. For example,
  register one observer of a computed property and another of its dependency, then assign to
  the dependency. The public two-observer probe uses separate logs, and the fuzzer records above
  cover two registrations on the same key.
- Delivery after a string observer has deallocated with a registration still active. B7
  requires removing it first. A process probe would distinguish delivery failure from survival.
- Indexed changes with an unnamed change kind or indexes outside the relationship bounds.
  Pair an unnamed kind with a valid index, then repeat with a known kind and an index equal to
  the relationship count for removal.
