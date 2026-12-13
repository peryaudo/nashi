<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSUserActivity

Spec memo for the class `NSUserActivity` (creation with an activity type, the descriptive
properties, the user-info dictionary and its required keys, the web URLs, the keywords, the
eligibility flags, the content and persistent identifiers, becoming and resigning current and
invalidation, `needsSave`, the delegate), for the protocol `NSUserActivityDelegate`, the type
alias `NSUserActivityPersistentIdentifier` and the constant `NSUserActivityTypeBrowsingWeb`
(BACKLOG.md `## M4`, ADR-0142 Decision 2). Every statement under "Documented behavior" is an
own-words summary of the cited page; nothing is quoted. "Unspecified: confirm with a probe" lists
what the pages leave open, each item with the inputs that tell the possible answers apart. The
calls that ended the oracle process are under "Ended the process".

The reference pages describe what the system does with an activity (Handoff, Spotlight, Siri
suggestions, scene selection), which a headless process without those services cannot show. What
a probe can observe is the object itself: the value each property reads back after creation and
after assignments, whether an assignment or a call ends the process, the effect of
`becomeCurrent()`, `resignCurrent()` and `invalidate()` on the readable state, and which delegate
methods are called within a bounded wait. The pages give three defaults and one rejection (a web
URL whose scheme is not `http` or `https`); nothing else about the readable state is documented.

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is
in `api-docs/Foundation.json` under `url`. The Objective-C selectors named in the declarations come
from the Objective-C variant those same pages carry.

| Tag | Source |
|---|---|
| [UA] | https://developer.apple.com/documentation/foundation/nsuseractivity (overview, topic list, inheritance and conformances) |
| [Init] | https://developer.apple.com/documentation/foundation/nsuseractivity/init(activitytype:) |
| [Init0] | https://developer.apple.com/documentation/foundation/nsuseractivity/init() |
| [Type] | https://developer.apple.com/documentation/foundation/nsuseractivity/activitytype |
| [Title] | https://developer.apple.com/documentation/foundation/nsuseractivity/title |
| [Kw] | https://developer.apple.com/documentation/foundation/nsuseractivity/keywords |
| [PId] | https://developer.apple.com/documentation/foundation/nsuseractivity/persistentidentifier and https://developer.apple.com/documentation/foundation/nsuseractivitypersistentidentifier |
| [Hand] | https://developer.apple.com/documentation/foundation/nsuseractivity/iseligibleforhandoff |
| [Search] | https://developer.apple.com/documentation/foundation/nsuseractivity/iseligibleforsearch |
| [Pub] | https://developer.apple.com/documentation/foundation/nsuseractivity/iseligibleforpublicindexing |
| [Pred] | https://developer.apple.com/documentation/foundation/nsuseractivity/iseligibleforprediction |
| [Exp] | https://developer.apple.com/documentation/foundation/nsuseractivity/expirationdate |
| [TCI] | https://developer.apple.com/documentation/foundation/nsuseractivity/targetcontentidentifier |
| [Web] | https://developer.apple.com/documentation/foundation/nsuseractivity/webpageurl |
| [Ref] | https://developer.apple.com/documentation/foundation/nsuseractivity/referrerurl |
| [BW] | https://developer.apple.com/documentation/foundation/nsuseractivitytypebrowsingweb |
| [UI] | https://developer.apple.com/documentation/foundation/nsuseractivity/userinfo |
| [Add] | https://developer.apple.com/documentation/foundation/nsuseractivity/adduserinfoentries(from:) |
| [Req] | https://developer.apple.com/documentation/foundation/nsuseractivity/requireduserinfokeys |
| [Cur] | https://developer.apple.com/documentation/foundation/nsuseractivity/becomecurrent() |
| [Res] | https://developer.apple.com/documentation/foundation/nsuseractivity/resigncurrent() |
| [Inv] | https://developer.apple.com/documentation/foundation/nsuseractivity/invalidate() |
| [Save] | https://developer.apple.com/documentation/foundation/nsuseractivity/needssave |
| [Str] | https://developer.apple.com/documentation/foundation/nsuseractivity/supportscontinuationstreams |
| [Del] | https://developer.apple.com/documentation/foundation/nsuseractivity/delegate |
| [DP] | https://developer.apple.com/documentation/foundation/nsuseractivitydelegate and its three member pages `useractivitywillsave(_:)`, `useractivitywascontinued(_:)`, `useractivity(_:didreceive:outputstream:)` |

No Apple open-source repository holds `NSUserActivity`; nothing in this memo rests on one.

## Scope

### The declarations

36 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSUserActivity"`: the class
and the protocol (moved here from `Foundation/TypeIndex`, as ADR-0131 Decision 1 asks; their
compile probes are now this area's, and those of TypeIndex stay in place), 23 members of the class
and the two top-level names, the three optional requirements of the protocol, and the six
conformances [UA] lists that the class has through `NSObject` (`CVarArg`,
`CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
`NSObjectProtocol`).

### What Nashi declares

`Sources/Foundation/UserActivity/NSUserActivity.swift` declares every entry above that needs a
declaration, each body `nashiUnimplemented("<Type.member>")`: the class as an `open` subclass of
`NSObject` exported to Objective-C as `NSUserActivity`, the `@objc` protocol with its three
`optional` requirements and their Objective-C selectors, the type alias, and the constant as a
read-only global. `delegate` is declared as a computed property; the page declares it `weak`, and
the implementation must keep it weak (U-D1 checks that). The conformances come from `NSObject`.

### Not in this area

Left out, each with its reason; none has an entry here:

- Members that need another framework's types: `contentAttributeSet` (Core Spotlight),
  `appEntityIdentifier`, the `AppEntityAnnotatable` conformance and `widgetConfigurationIntent(of:)`
  (App Intents), `externalMediaContentIdentifier`, `mapItem` (MapKit), `interaction`,
  `suggestedInvocationPhrase`, `shortcutAvailability` (Intents), `appClipActivationPayload`,
  `detectedBarcodeDescriptor`, `ndefMessagePayload`, `isClassKitDeepLink`,
  `contextIdentifierPath`, and `TVUserActivityTypeBrowsingChannelGuide` (TV Services). Each belongs
  with its framework.
- The conformances to `NSItemProviderReading` and `NSItemProviderWriting`: they belong with the
  queued area of `NSItemProvider`.
- `deleteSavedUserActivities(withPersistentIdentifiers:completionHandler:)`,
  `deleteAllSavedUserActivities(completionHandler:)`, `getContinuationStreams(completionHandler:)`,
  `setTypedPayload(_:)`, `typedPayload(_:)` with `NSUserActivity.TypedPayloadError`, and the six
  `NSUserActivity…Error` code constants: not named by the goal of the item and not among the rows
  ADR-0142 counted; a later item may add them.

## Documented behavior

### Creation and type

- `init(activityType:)` makes an activity of the given type [Init]. The type is fixed at creation
  and read back through `activityType`, which has no setter [Type]. The pages suggest a reverse-DNS
  string but state no check of the format [Type][UA].
- The deprecated `init()` takes the first entry of the `NSUserActivityTypes` array of the app's
  `Info.plist` as the type [Init0]. The page does not say what happens when that key is missing.
- An app lists the types it handles under `NSUserActivityTypes` in its `Info.plist` [UA]; the
  pages do not say that creating an activity of an unlisted type fails.
- The class inherits from `NSObject` and lists the conformances of the declarations section [UA].

### Descriptive properties

- `title` is an optional string shown to the user, for example in search results [Title].
- `keywords` is a set of strings the system indexes [Kw]. The page says its default is `nil`,
  while the Swift declaration is a non-optional `Set<String>` (U-K1).
- `persistentIdentifier` is an optional string (the type alias `NSUserActivityPersistentIdentifier`
  is `String`) that names the activity so that the saved activity can be deleted later [PId].
- `targetContentIdentifier` is an optional string the app defines to name the content; the system
  uses it to pick a scene. Setting it does not set `needsSave` to `true` [TCI].
- `expirationDate` is an optional date after which the activity is no longer offered; without one
  the system lets the activity expire after some time [Exp].

### Eligibility

- `isEligibleForHandoff` defaults to `true` [Hand].
- `isEligibleForSearch` defaults to `false` [Search].
- `isEligibleForPublicIndexing` defaults to `false`; when it is `true`, the app must give a
  `webpageURL` or `requiredUserInfoKeys` [Pub]. The page states no check of that requirement.
- `isEligibleForPrediction` defaults to `false` [Pred].
- `supportsContinuationStreams` defaults to `false` and may be changed at any time [Str].

### Web URLs

- `webpageURL` is an optional URL a browser loads when no app can continue the activity [Web].
  Its scheme must be `http` or `https`; the page says any other scheme raises an exception, which
  for a Swift caller ends the process (U-W1). The page also says the URL is not modified.
- `referrerURL` is an optional URL of the page that linked to `webpageURL` [Ref]; no rule on its
  scheme is given.
- `NSUserActivityTypeBrowsingWeb` is the activity type of an activity continued from a browser or
  through a universal link; such an activity carries its `http` or `https` URL in `webpageURL`
  [BW]. Its string value is not given.

### User info

- `userInfo` is an optional dictionary of state for continuing the activity [UI]. Keys and values
  are to be of the property-list kinds plus `NSURL` and `NSNull` (arrays, data, dates,
  dictionaries, null, numbers, sets, strings, URLs) [UI]. The page does not say what happens to
  another kind.
- `addUserInfoEntries(from:)` merges a dictionary into `userInfo`; on a common key the argument's
  value wins [Add].
- `requiredUserInfoKeys` is an optional set of the `userInfo` keys that must be kept when the
  activity is stored for later [Req]. When an activity eligible for search has a `webpageURL` and
  no required keys, its `userInfo` comes back empty on restoration [Web].

### Current activity, invalidation, saving

- `becomeCurrent()` makes the activity the current one; another activity that was current stops
  being so [Cur]. After `invalidate()`, `becomeCurrent()` has no effect [Cur][Inv].
- `resignCurrent()` makes the activity no longer current without invalidating it;
  `becomeCurrent()` may make it current again [Res].
- `invalidate()` ends the activity for good [Inv].
- `needsSave` set to `true` makes the delegate receive `userActivityWillSave(_:)` before the
  activity is sent to another device [Save].
- No public API reads which activity is current, or whether an activity is valid; the only
  readable traces are the properties and the delegate calls.

### Delegate

- `delegate` is a weak reference to an object adopting `NSUserActivityDelegate` [Del], which
  inherits `NSObjectProtocol` [DP].
- The protocol has three optional methods [DP]: `userActivityWillSave(_:)` (the activity is about
  to be saved; the delegate brings it up to date), `userActivityWasContinued(_:)` (it was continued
  on another device), and `userActivity(_:didReceive:outputStream:)` (a continuing app asked for
  streams; they arrive unopened and the delegate opens them; only when
  `supportsContinuationStreams` is `true`).

## Means of observation

A probe creates activities on the main thread of the test app and records what members read back
as literals: strings, Booleans, `nil`, sorted key lists, URL absolute strings, counts. It never
records an object address or a description that holds one. A probe that may end the process is a
probe of its own, with a sibling that differs only in the input and returns normally. A wait for a
delegate call spins the main run loop for a fixed, bounded time (at most 2 s) and records the
ordered list of calls seen.

## Unspecified: confirm with a probe

### C: creation

- U-C1. `NSUserActivity(activityType: "com.example.view").activityType` reads back the same
  string (expected), and with `""`: reads `""`, or the process ends. Also a type with spaces and
  non-ASCII (`"a b é"`): read back unchanged or changed.
- U-C2. An activity whose type is not in the probe app's `Info.plist` `NSUserActivityTypes`: does
  `becomeCurrent()` return normally (answers: returns, ends the process).
- U-C3. `NSUserActivity()` (deprecated) in a probe app without `NSUserActivityTypes`: the process
  ends, or `activityType` reads some string (record it). The compiler's deprecation warning text is
  the second datum.
- U-C4. Two activities made with the same type: `a == b` and `a.isEqual(b)` (answers: identity
  only, or equal by type), and `a.hash == b.hash`.

### D: defaults of a new activity

- U-D0. For a new activity: `title`, `userInfo`, `requiredUserInfoKeys`, `webpageURL`,
  `referrerURL`, `persistentIdentifier`, `targetContentIdentifier`, `expirationDate`, `delegate`:
  each is `nil`, or a value (an empty string, dictionary or set: record which).
  `keywords.count`; `needsSave`; and the five Booleans (documented: Handoff `true`, the other four
  `false`).
- U-D1. `delegate` set to an object the probe then releases (inside an `autoreleasepool` and a
  scope): reads `nil` afterwards (weak, as declared) or not.

### K: keywords, title, identifiers

- U-K1. `keywords` of a new activity is an empty set (the page's "nil" mapped to the Swift type)
  or not; after assigning `["b", "a"]` the sorted read is `["a", "b"]`; after assigning `[]`, an
  empty set.
- U-K2. `title` set to `""` reads `""` or `nil`; set to `nil` after a value reads `nil`.
- U-K3. `persistentIdentifier` and `targetContentIdentifier` set to `""` read `""` or `nil`.
- U-K4. `expirationDate` set to a date in the past and to `Date(timeIntervalSince1970: 0)`: read
  back unchanged, or `nil`, or the process ends.

### E: eligibility and saving

- U-E1. Setting `isEligibleForPublicIndexing = true` on a new activity: does
  `isEligibleForSearch` change (answers: stays `false`, becomes `true`); does the process end when
  neither `webpageURL` nor `requiredUserInfoKeys` is set.
- U-E2. Setting `isEligibleForSearch = true`: does `isEligibleForPublicIndexing` or
  `isEligibleForHandoff` change.
- U-E3. `needsSave` after each of: setting `title`, `userInfo`, `addUserInfoEntries(from:)`,
  `webpageURL`, `keywords`, `targetContentIdentifier` (documented: unchanged by this one),
  `becomeCurrent()`. Each read is `true` or `false`; each is a probe of its own on a new activity.
- U-E4. `needsSave = true` then read: `true`; after `becomeCurrent()` and a bounded run-loop spin:
  still `true` or reset to `false`.

### W: web URLs

- U-W1. `webpageURL` set to URLs of the schemes `http`, `https`, `HTTP` (upper case), `ftp`,
  `file`, `mailto`, and a custom scheme (`myapp://x`): for each, the URL reads back unchanged
  (record `absoluteString`), reads `nil`, or the process ends. `http` and `https` are the bounding
  probes expected to return normally.
- U-W2. `webpageURL` set to `https://example.com/a?b=1#c`: `absoluteString` reads back unchanged
  (the page says the URL is not modified), or another string.
- U-W3. `referrerURL` set to the same scheme list as U-W1: read back unchanged, `nil`, or the
  process ends.
- U-W4. The string value of `NSUserActivityTypeBrowsingWeb` (record it), and whether
  `NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)` can be made and read back.

### I: user info

- U-I1. `userInfo = ["k": "v", "n": 1]` then read: the sorted keys and, for each, the value's
  dynamic kind (`String`, `NSNumber`/`Int`) and value. Whether reading twice gives equal
  dictionaries.
- U-I2. `userInfo = [:]` reads `[:]` or `nil`; `userInfo = nil` after a value reads `nil` or
  `[:]`.
- U-I3. `addUserInfoEntries(from: ["a": 1])` on a new activity whose `userInfo` was never set:
  `userInfo` becomes `["a": 1]`, or stays `nil`/empty. Then `addUserInfoEntries(from: ["a": 2,
  "b": 3])`: documented `a` = 2 and `b` = 3.
- U-I4. A key that is not a `String` (`1 as AnyHashable`): kept with the same key, or the process
  ends.
- U-I5. A value that is not a property-list kind (`NSObject()` and a Swift struct): the
  assignment returns and the value reads back (record its kind), reads back without that key, or
  the process ends. Each input is a probe of its own.
- U-I6. A mutable value (`NSMutableString("x")`) mutated to `"y"` after the assignment: the read
  value is `"x"` (copied) or `"y"` (kept by reference).
- U-I7. `requiredUserInfoKeys = ["missing"]` with no such key in `userInfo`: kept unchanged,
  dropped, or the process ends; `requiredUserInfoKeys = []` reads `[]` or `nil`.

### L: lifecycle

- U-L1. `becomeCurrent()`, `resignCurrent()`, `invalidate()` each on a new activity, each twice in
  a row, and `resignCurrent()` without a prior `becomeCurrent()`: return normally, or the process
  ends. Each sequence is a probe of its own.
- U-L2. After `invalidate()`: every property of U-D0 reads what it read before (record the reads),
  and setting `title` and `userInfo` afterwards is kept, ignored, or ends the process.
- U-L3. After `invalidate()`, `becomeCurrent()` returns normally (documented: no effect) or the
  process ends.
- U-L4. Two activities `a` and `b`: `a.becomeCurrent()` then `b.becomeCurrent()`: any delegate
  call `a` receives within a bounded spin (answers: none, `userActivityWillSave`).

### G: delegate calls

- U-G1. With a delegate that records calls, `needsSave = true` and `becomeCurrent()`, then a
  bounded main-run-loop spin of 1 s: the ordered list of delegate calls (answers: empty,
  `[willSave]`, more than one `willSave`). The same without `becomeCurrent()`, and with
  `isEligibleForHandoff = false`.
- U-G2. Whether any delegate method is called on the main thread (record `Thread.isMainThread`
  inside the call) when U-G1 shows a call.
- U-G3. A delegate that implements none of the three optional methods: the sequence of U-G1
  returns normally.

### S: description

- U-S1. `String(describing: type(of: activity))` reads `NSUserActivity` or another class name
  (record it); whether `description` contains the activity type (record only the truth of that
  relation, never the description, which holds an address).

## Ended the process

Observed on the oracle host, an app whose `Info.plist` has no `NSUserActivityTypes` array
(the exception of the initializers says so). Each call raised `NSInvalidArgumentException`. The inputs that do not
end the process are in the goldens under `conformance/goldens/Foundation/NSUserActivity/`.

| Call | Receiver and state | Inputs | Reason the exception gave | Precondition |
|---|---|---|---|---|
| `init(activityType:)` | none (initializer); host as above | `""` | no activity type given and no `NSUserActivityTypes` in `Info.plist` | in such an app the type must not be empty |
| `init()` (deprecated) | none (initializer); host as above | none | the same | the app's `Info.plist` must list `NSUserActivityTypes` |
| `userInfo` setter | new activity, type `com.example.view`, `userInfo` never set | `["o": NSObject()]`; `["p": Point(x: 4)]` (a Swift struct) | `userInfo` contained an invalid object type | each direct value is of a kind [UI] lists |
| `addUserInfoEntries(from:)` | the same | `["o": NSObject(), "k": "v"]` | the same | the same |
| `webpageURL` setter | new activity, type `com.example.view` | `myapp://x`, `file:///tmp/x`, `ftp://example.com/x`, `mailto:someone@example.com`, `example.com/x` (no scheme) | the URL's scheme is not allowed | the scheme is `http` or `https`, in any letter case |

An `NSObject` inside an array value (`["list": [NSObject()]]`) did not end the process
(`i5_user_info_nested_object`), so the check observed does not reach that element.

## Oracle answers

U-C1 (empty string), U-C3, U-I5 (direct values) and the rejected schemes of U-W1 are answered
under "Ended the process". No other golden is summarized here; an item stays open until a cited
golden records its answer.

## Not probed

- Handoff, Spotlight indexing, Siri suggestions, scene selection by `targetContentIdentifier`,
  expiry by the system, `userActivityWasContinued(_:)` and the continuation streams: each needs a
  second device or a system service; settled only by an activity continued from another device,
  which no probe can produce.
- The current activity of another app, and restoration of `userInfo` through
  `requiredUserInfoKeys`: settled only by a stored and restored activity, which needs the system's
  services.
- Concurrent use from several threads: the pages say nothing, and no answer would be stable.

## Probes

Public probes are under `conformance/probes/Foundation/NSUserActivity/`; holdout probes, under
`conformance/holdout/Foundation/NSUserActivity/`, take behaviors of the public set with other
inputs.

- `compile_*`: one compile probe per entry of the area in `api-docs/Foundation.json`.
- The other public names start with the group letter and number of the item they answer: `c1_` to
  `c4_`, `d0_`, `d1_`, `k1_` to `k4_`, `e1_` to `e4_`, `w1_` to `w4_`, `i1_` to `i7_`, `l1_` to
  `l4_`, `g1_` to `g3_`, `s1_`; `s2_` covers the `NSObject` membership of the class.
- Each URL scheme of U-W1 and U-W3, each input of U-I5 and each lifecycle sequence of U-L1 is a
  probe of its own, so one that ends the process costs no other answer. `w3_*_no_scheme` adds a
  URL without a scheme.
- The inputs of "Ended the process" have no probe of their own. Beside them are
  `c3_info_types_absent`, `c1_type_one_character`, `c1_type_single_space`,
  `i5_invalid_value_unassigned`, `i5_add_null_url_values`, `w1_webpage_mixed_https`,
  `w1_webpage_http_opaque` and `w1_webpage_rejected_unassigned`; `init()` itself has only its
  compile probe.
- A wait for delegate calls spins the main run loop for 0.8 s, not the 1 s of U-G1, so that the
  probe ends within one second.
- No probe can trigger `userActivityWasContinued(_:)` or the stream method from the system; the
  `d1_` probes call them through the `delegate` property.
