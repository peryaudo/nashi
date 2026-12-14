<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSUserActivity

Spec memo for the class `NSUserActivity` (creation with an activity type, the descriptive
properties, the user-info dictionary and its required keys, the web URLs, the keywords, the
eligibility flags, the content and persistent identifiers, becoming and resigning current and
invalidation, `needsSave`, the delegate), for the protocol `NSUserActivityDelegate`, the type
alias `NSUserActivityPersistentIdentifier` and the constant `NSUserActivityTypeBrowsingWeb`
(BACKLOG.md `## M4`, ADR-0142 Decision 2). Every statement under "Documented behavior" is an
own-words summary of the cited page; nothing is quoted. "Questions posed to the oracle" lists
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

The implementation is in `Sources/Foundation/UserActivity/NSUserActivity.swift`.
The conformances come from `NSObject`. The delegate is weak and its three Objective-C
requirements are optional. The deprecated zero-argument initializer remains an unimplemented
declaration until the target has main-bundle metadata lookup. The area is registered in
`conformance/TARGET_AREAS.txt`.

The target judge (`make conform FILTER=Foundation/NSUserActivity`) reports 234 of 235
public probes passing. The sole failure is `c3_info_types_absent`, whose oracle golden records
`absent: true`.
The target judge reports `build_error` with `cannot find 'Bundle' in scope` at
`Bundle.main.object(forInfoDictionaryKey:)`.
The probe checks the app bundle used for the deprecated initializer's precondition.
The golden establishes the absence of the key in that bundle. It records no call to
the initializer itself.
The API inventory lists `Bundle` under `Foundation/TypeIndex` with its members pending
transcription. The queued `Foundation/Bundle` area covers both `main` and
`object(forInfoDictionaryKey:)`.
The queued Bundle work must expose both members before the target can compile this
probe and compare its result with the existing oracle golden.
The probe stays as it is: the oracle built it and wrote its golden, so the build error is the
target's alone and calls for no repair and no new oracle request. Reading the key some other way
would fit the probe to the implementation, and a probe that has a golden cannot be discarded.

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

## Questions posed to the oracle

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
- U-E5. After `needsSave = false`, the read following one assignment (`title`, `userInfo`,
  `addUserInfoEntries(from:)`, `webpageURL`, `keywords`, `requiredUserInfoKeys`,
  `targetContentIdentifier`, `persistentIdentifier`, `referrerURL`, `expirationDate`, the five
  flags): `false` (the write does not dirty) or `true`. The same for `title` and `userInfo` on a
  current activity whose save has cleared the flag, with the calls after a further spin: one
  `willSave` or two.
- U-E6. `becomeCurrent()`, then before the run loop spins `needsSave = false`, `invalidate()` or
  `resignCurrent()`, then a spin: the calls are empty (the pending save is cancelled) or
  `[willSave]`, and `needsSave` is `true` or `false`.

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
- U-G4. After a spin in which a current activity is saved: `resignCurrent()` then
  `becomeCurrent()`, `becomeCurrent()` alone, or another activity becoming current and then the
  first again, each followed by a spin: the first activity has one `willSave` in all (no new
  save without a change) or two.
- U-G5. Save edges, each with a recording delegate. After the first save: becoming current again
  after resigning, `needsSave` read before the spin (`false`, or `true`). `needsSave = false` then
  the first `becomeCurrent()`: no call, or one. After the first save, `needsSave = true` on an
  activity that is still current, has resigned, was invalidated, or was replaced by another current
  one: the calls after a spin (one `willSave` in all, or two) and the flag. After the first save,
  resign, `needsSave = true`, `becomeCurrent()`: two calls in all, or three. Before the first spin,
  `becomeCurrent()` twice, or with `resignCurrent()` between: one call, or two.
  With a delegate, `needsSave` read immediately after the first `becomeCurrent()` of a new
  activity, in the default state and after `needsSave = true`: `false`, or `true`
  (`g4_first_activation_default_read`, `g4_first_activation_dirty_read`).
  Before the first spin, `needsSave` read immediately after `resignCurrent()`, `invalidate()` or
  another activity becoming current, each following a default first activation: `false`, or
  `true`; the same read after `resignCurrent()` or replacement following an explicit
  `needsSave = true` (`g4_pending_resign_*_read`, `g4_pending_invalidate_default_read`,
  `g4_pending_replace_*_read`). After `invalidate()` follows an explicit request, and after two
  `becomeCurrent()` calls with an explicit request or without a delegate, only the calls and the
  flag after the spin are asked (`g4_invalidate_requested_save_settled`,
  `g4_twice_requested_save_settled`, `g4_twice_no_delegate_settled`); see "Not probed" for the
  immediate reads.
  With a delegate, `needsSave = true` written after `becomeCurrent()` and before the first spin,
  followed by nothing else, another activity becoming current, `invalidate()`,
  `resignCurrent()` or a second `becomeCurrent()`: the immediate read is `true` (the new write
  is kept) or `false` (it is cleared like the flag the activation left)
  (`g4_rewrite_*_read`); after the spin there is one call or two, and the flag is `false` (the
  save clears the later write too) or `true` (`g4_rewrite_*_settled`). The same write with no
  delegate, read after the spin (`g4_rewrite_no_delegate_settled`). Each immediate read is a
  probe apart from the reads after the spin.
  With a delegate, `needsSave = false`, the first `becomeCurrent()`, `needsSave = true`, then
  another activity becoming current before the first spin, so that the save queued with the flag
  false has not run when the write is made: the immediate read is `true` (the write is kept) or
  `false` (replacement clears it as after a default activation)
  (`g4_rewrite_replace_clean_read`); after the spin there is no call, one or two, and the flag is
  `false` (the queued save takes the later write) or `true`
  (`g4_rewrite_replace_clean_settled`).

### S: description

- U-S1. `String(describing: type(of: activity))` reads `NSUserActivity` or another class name
  (record it); whether `description` contains the activity type (record only the truth of that
  relation, never the description, which holds an address).

## Ended the process

Each call below ended the process on the oracle host, an app whose `Info.plist` has no
`NSUserActivityTypes` (`c3_info_types_absent`). For `init()` with the key absent, the probes
`c3_init_no_argument`, `c3_init_no_argument_current` and `c3_init_no_argument_title` each ended
the process and were discarded (commit 331995877), so that answer has no golden and cannot get
one. The precondition in its row comes from [Init0]; no call with the key present has been
observed.

| Call | Receiver and state | Inputs | Precondition | Bounding probes |
|---|---|---|---|---|
| `init(activityType:)` | initializer, no receiver | `""` | without `NSUserActivityTypes` in `Info.plist`, the type is not empty | `c1_type_one_character`, `c1_type_single_space` |
| `init()` (deprecated) | initializer, no receiver | none | the app's `Info.plist` lists `NSUserActivityTypes` | `c3_info_types_absent` |
| `userInfo` setter | new activity, type `com.example.view`, `userInfo` never set | `["o": NSObject()]`; `["p": Point(x: 4)]` (a Swift struct) | each direct value is of a kind [UI] lists | `i5_user_info_nested_object`, `i5_invalid_value_unassigned`, `i1_user_info_scalar_kinds` |
| `addUserInfoEntries(from:)` | the same | `["o": NSObject(), "k": "v"]` | the same | `i5_add_null_url_values` |
| `webpageURL` setter | new activity, type `com.example.view` | `myapp://x`, `file:///tmp/x`, `ftp://example.com/x`, `mailto:someone@example.com`, `example.com/x` (no scheme) | the scheme is `http` or `https`, in any letter case | `w1_webpage_upper_http`, `w1_webpage_mixed_https`, `w1_webpage_http_opaque`, `w1_webpage_rejected_unassigned` |

## Oracle answers

- U-C1–C4: The tested nonempty strings are preserved (`c1_type_*`). An unlisted
  type can become current (`c2_become_current_unlisted`). The oracle app has no
  `NSUserActivityTypes` entry (`c3_info_types_absent`). Equality is identity-based.
  Self hashes stably and the tested same-type pair has distinct hashes (`c4_equality_*`).
  See "Ended the process" for the empty type and deprecated initializer.
- U-D0–D1: User info and keywords start empty, every other optional starts nil,
  Handoff and needsSave start true, and the other flags start false (`d0_defaults_*`).
  The delegate getter preserves identity, replacement takes effect immediately, and assigning
  `nil` or releasing the delegate clears the getter (`d1_delegate_identity`,
  `d1_delegate_replace`, `d1_delegate_set_nil`, `d1_delegate_weak`). Becoming current after
  the delegate is released returns normally (`d1_delegate_released_then_current`). Direct
  optional calls through the getter reach all three implemented methods with the original
  activity. A delegate implementing none exposes none of those methods, including by selector
  (`d1_call_through_delegate`, `d1_call_through_silent_delegate`, `d1_delegate_selectors`).
- U-K1–K4: The Swift keywords default is an empty set, where the keyword page
  describes nil. Assignment replaces the set (`d0_defaults_collections`, `k1_keywords_*`).
  Empty titles and identifiers are preserved, nil clears them, and identifiers are independent
  (`k2_title_*`, `k3_*`). The epoch, past and future dates tested are preserved
  and nil clears the date (`k4_expiration_*`).
- U-E1–E2: Public indexing can be set without a webpage or required keys.
  The tested assignments to the eligibility and stream flags are independent
  (`e1_public_indexing_*`, `e2_*`).
- U-E3–E4: The immediate reads in `e3_needs_save_after_*` are all true, as is
  the initial value. They do not show which properties dirty a clean activity.
  Explicit writes read back immediately. A spin clears the flag when current with or
  without a delegate, and leaves it true on a never-current activity (`e4_needs_save_*`).
- U-E5: All tested property writes and the user-info merge leave a clean activity clean
  (`e5_needs_save_clean_*`). On a current activity whose first save cleared the flag,
  assigning title or user info leaves it false and produces no further callback during
  the spin (`e5_needs_save_after_save_title`, `e5_needs_save_after_save_user_info`).
- U-E6: A save queued by becoming current still delivers one will-save callback and
  leaves `needsSave` false if the activity is invalidated, resigns, or is explicitly
  marked clean before the spin (`e6_pending_save_invalidate`, `e6_pending_save_resign`,
  `e6_pending_save_needs_save_false`).
- U-W1–W4: HTTP and HTTPS work across the tested casing, including opaque HTTP.
  The tested spellings, relative/base components and nil assignments are preserved
  (`w1_webpage_*`, `w2_webpage_*`). All tested referrer schemes and the referrer with
  no scheme are retained (`w3_referrer_*`). The constant is
  `NSUserActivityTypeBrowsingWeb` and is usable as an activity type (`w4_browsing_web_*`).
- U-I1–I3: The tested scalars and containers round-trip. Assignment replaces the
  dictionary, nil reads as empty, and merging uses the incoming values for duplicate keys
  (`i1_user_info_*`, `i2_user_info_*`, `i3_add_*`).
- U-I4–I7: Integer lookup succeeds after either assignment method. The key is
  classified as integer after direct assignment and as neither integer nor string after
  merge (`i4_user_info_int_key`, `i4_add_int_key`). The tested nested object is
  retained and null and URL values can be merged (`i5_user_info_nested_object`,
  `i5_add_null_url_values`). Mutations to retained strings and arrays are visible
  (`i6_mutable_*`). Required keys can be absent from user info, and nil differs from
  an empty set (`i7_required_*`). See "Ended the process" for unsupported direct values.
- U-L1–L4: The tested lifecycle sequences return. Invalidation preserves the
  tested properties and permits further edits. Becoming current after invalidation produces
  no callback in the tested sequence (`l1_*`, `l2_*`, `l3_become_after_invalidate_delegate`).
  When A then B become current before the spin, both receive one `willSave`
  (`l4_two_activities`, `l4_two_activities_needs_save`). When A becomes current
  again before the spin, A receives two calls and B receives one (`l4_first_current_again`).
- U-G1–G3: The tested activations deliver one will-save call, including without
  an explicit dirty assignment, with Handoff disabled, and with streams enabled (`g1_*`).
  A never-current activity receives no call (`g1_needs_save_not_current`). Activating,
  resigning, and setting `needsSave = true` before the spin delivers one call on that
  activity (`g1_needs_save_resigned`). Resignation alone before the spin also delivers
  one call (`e6_pending_save_resign`). The observed callback runs off the main thread
  (`g2_call_thread`). A delegate with no optional members is accepted and the save
  clears the flag (`g3_silent_delegate`).
- U-G4: After a save clears the flag, becoming current again after resigning or after
  another activity takes over produces a second will-save callback and ends with the
  flag false (`g4_current_again_after_resign`, `g4_current_again_after_other`).
  Calling `becomeCurrent()` while still current leaves the call count at one and the
  flag false (`g4_current_again_without_resign`).
- U-G5: Activating an activity with `needsSave = false` queues one save and leaves the
  immediate flag false on first activation and on reactivation after resignation
  (`g4_first_activation_clean`, `g4_reactivate_clean_immediate_read`). After a save,
  writing `needsSave = true` leaves it true through the spin with no additional callback,
  whether the activity is current, resigned, invalidated, or replaced
  (`g4_needs_save_after_save_*`). These local observations concern the save callback in
  the probe app. [Save] describes the callback before sending an activity to another device.
  Writing true while resigned and then becoming current leaves the immediate flag true,
  delivers one additional callback, and clears the flag (`g4_needs_save_resigned_then_current`). Before the first spin,
  calling `becomeCurrent()` twice delivers one callback, and resigning between the calls
  delivers two (`g4_pending_current_twice`, `g4_pending_current_after_resign`). Both sequences
  read the flag as false before the spin. On first activation with a delegate, the
  immediate read is true in both the default state and after an explicit true assignment.
  Both deliver one callback and read false after the spin
  (`g4_first_activation_default_read`, `g4_first_activation_dirty_read`). Resigning before
  the spin leaves `needsSave` true with the default flag or an explicit true assignment
  (`g4_pending_resign_default_read`, `g4_pending_resign_dirty_read`). Replacement clears
  it in both cases (`g4_pending_replace_default_read`, `g4_pending_replace_dirty_read`).
  Invalidation clears it in the default case (`g4_pending_invalidate_default_read`). All
  five probes record one callback and a false flag after the spin.
  The settled probes also record one callback and a false flag after invalidation
  or a duplicate activation following an explicit save request
  (`g4_invalidate_requested_save_settled`, `g4_twice_requested_save_settled`).
  With no delegate, a duplicate activation leaves the flag false after the spin
  (`g4_twice_no_delegate_settled`).
  Writing true after activation and before the first delivery leaves the flag true
  immediately, including after resignation (`g4_rewrite_current_read`,
  `g4_rewrite_resign_read`). Replacement, invalidation, and duplicate activation clear
  it immediately (`g4_rewrite_replace_read`, `g4_rewrite_invalidate_read`,
  `g4_rewrite_twice_read`). Each of these five sequences delivers one callback and
  ends with the flag false (the `_settled` probe of each of these five). The flag also
  clears by the end of the spin without a delegate (`g4_rewrite_no_delegate_settled`).
  When activation starts with `needsSave = false`, writing true and then replacing the
  activity before the queued save clears the flag immediately
  (`g4_rewrite_replace_clean_read`). The queued save delivers one will-save callback
  and leaves the flag false (`g4_rewrite_replace_clean_settled`).
- U-S1: The class name is `NSUserActivity`. The tested descriptions omit the
  activity type, title and user-info contents (`s1_*`). The instance reports the
  expected class membership and answers the tested selectors (`s2_object_protocol`).

## Not probed

- The immediate `needsSave` read after `invalidate()` follows an explicit pre-activation
  `needsSave = true`, and after two `becomeCurrent()` calls before the first save with an
  explicit request or without a delegate. The probes that recorded it together with the
  later reads got no golden because three oracle runs did not agree
  (`conformance/quarantine.txt` at commit 8e11ef45b), so they were discarded; the reads after
  the spin are asked under new names (U-G5).
- Set an expiration date with NaN or infinite reference intervals to test readback.
- The deprecated `init()` in an app whose `NSUserActivityTypes` holds two distinct types
  (expected from [Init0]: `activityType` reads the first), and `init(activityType: "")` in that
  app. The key is read from the running app's `Info.plist`, where `c3_info_types_absent`
  records it missing. A probe has no public API to add the key. Settling those cases requires the
  harness to use an oracle host app that lists the two types. With the key absent, the answer is
  under "Ended the process"; a further probe of that call would get no golden either.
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
  `l4_`, `g1_` to `g4_`, `s1_` (with `e5_` and `e6_` for U-E5 and U-E6, and `g4_` also for U-G5); `s2_` covers the `NSObject` membership of the class.
- Each URL scheme of U-W1 and U-W3, each input of U-I5 and each lifecycle sequence of U-L1 is a
  probe of its own, so one that ends the process costs no other answer. `w3_*_no_scheme` adds a
  URL without a scheme.
- The inputs of "Ended the process" have no probe of their own. Beside them are
  `c3_info_types_absent`, `c1_type_one_character`, `c1_type_single_space`,
  `i5_invalid_value_unassigned`, `i5_add_null_url_values`, `w1_webpage_mixed_https`,
  `w1_webpage_http_opaque` and `w1_webpage_rejected_unassigned`; `init()` itself has only its
  compile probe, short of the three of R26, for the reasons under "Ended the process" and
  "Not probed".
- A wait for delegate calls spins the main run loop for 0.8 s, not the 1 s of U-G1, so that the
  probe ends within one second.
- No probe can trigger `userActivityWasContinued(_:)` or the stream method from the system; the
  `d1_` probes call them through the `delegate` property.
- A probe of U-E5, U-G4 or U-G5 that needs a save before its next step spins 0.45 s twice.
