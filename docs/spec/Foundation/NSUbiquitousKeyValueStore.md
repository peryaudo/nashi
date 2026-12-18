<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSUbiquitousKeyValueStore

Spec memo for the class `NSUbiquitousKeyValueStore`: the default store, the typed getters and
setters, removal, `dictionaryRepresentation`, `synchronize()`, the change notification, and the
constants for its user info. The target is a real store in memory whose writes are accepted only in
an app that carries the iCloud key-value entitlement (ADR-0244). "Documented behavior" summarizes
the cited pages. "Target model" says what Nashi implements. The oracle observations describe the
public probes run in an app without the entitlement or an iCloud account; nothing has been observed
of an app that has the entitlement.

## Sources

(`...` stands for `https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore`;
pages read 2026-12-18.)

- [K] The class, its overview and its limits:
  https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore
- The store: .../default
- Getters: .../bool(forkey:), .../double(forkey:), .../longlong(forkey:), .../string(forkey:),
  .../data(forkey:), .../object(forkey:), .../array(forkey:), .../dictionary(forkey:),
  .../dictionaryrepresentation
- Setters: .../set(_:forkey:)-8o8mq (Bool), .../set(_:forkey:)-1xml0 (Double),
  .../set(_:forkey:)-7tt20 (Int64), .../set(_:forkey:)-2rlp (String?),
  .../set(_:forkey:)-3ga7z (Data?), .../set(_:forkey:)-9e3de (Any?),
  .../set(_:forkey:)-40a8f ([Any]?), .../set(_:forkey:)-9vmlm ([String : Any]?)
- Removal and saving: .../removeobject(forkey:), .../synchronize()
- Notification: .../didchangeexternallynotification
- Constants, whose URLs continue the class URL without a slash: ...changereasonkey,
  ...changedkeyskey, ...serverchange, ...initialsyncchange, ...quotaviolationchange,
  ...accountchange
- [S] Sample article, "Synchronizing App Preferences with iCloud":
  https://developer.apple.com/documentation/foundation/synchronizing-app-preferences-with-icloud
- [E] The entitlement `com.apple.developer.ubiquity-kvstore-identifier`:
  https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.ubiquity-kvstore-identifier
- [N] The entitlements overview: an app's entitlements are key-value pairs in the code signature of
  its binary; Xcode keeps a target's own in a property list with the extension `.entitlements`:
  https://developer.apple.com/documentation/bundleresources/entitlements
- [G] iCloud Design Guide (archived, 2015), "Designing for Key-Value Data in iCloud":
  https://developer.apple.com/library/archive/documentation/General/Conceptual/iCloudDesignGuide/Chapters/DesigningForKey-ValueDataIniCloud.html

## Scope

`api-docs/Foundation.json` holds 34 entries of this area: the class (moved from
`Foundation/TypeIndex`; it keeps the compile probe
`Foundation/TypeIndex/compile_NSUbiquitousKeyValueStore`), the six conformances [K] lists, 21
members and six global constants. These are all the symbols in the topics of [K]. The class inherits
from `NSObject`; [K] lists no initializer of its own and no `Sendable` conformance.

Everything is from iOS 5.0, except `NSUbiquitousKeyValueStoreAccountChange`, from iOS 6.0. Nothing
is deprecated.

The public declarations are in
`Sources/Foundation/UbiquitousKeyValueStore/NSUbiquitousKeyValueStore.swift`, one for each entry.
What their bodies must do is "Target model". The Objective-C names, from the identifiers in the page
data, are
`defaultStore` for `default`; `boolForKey:`, `doubleForKey:`, `longLongForKey:` and so on for the
getters; and `setBool:forKey:`, `setDouble:forKey:`, `setLongLong:forKey:`, `setString:forKey:`,
`setData:forKey:`, `setObject:forKey:`, `setArray:forKey:` and `setDictionary:forKey:` for the
eight `set(_:forKey:)` overloads.

Not in this area: the iCloud members of `FileManager` (Foundation/FileManager) and the iCloud
notifications of `UserDefaults` (Foundation/UserDefaults).

## Documented behavior

### The store

- D1. An app has one store, read from `default`; all reads and writes go through that object. The
  class is not to be subclassed ([K], .../default).
- D2. Using the store needs the entitlement [E] and distribution through an app store ([K]). The
  pages name one effect of a missing entitlement: `synchronize()` answers `false`
  (.../synchronize()).
- D3. A write changes the in-memory content first and reaches the disk later, asynchronously.
  Without an active Apple account the changes stay on the device; they are sent once the person
  signs in ([K]).

### Values

- D4. Values are property-list objects: numbers, strings, `Date`, `Data`, and arrays and
  dictionaries of these. Other objects are to be archived into `Data` ([K], .../set(_:forkey:)-9e3de).
- D5. The `Bool`, `Double` and `Int64` setters wrap the value in an `NSNumber` (their pages).
- D6. `object(forKey:)` answers the stored object, or `nil` for a missing key.
  `array`, `dictionary` and `data(forKey:)` also answer `nil` when the value is of another kind
  (their pages).
- D7. `bool(forKey:)` answers `false` for a missing key. The numbers 1 and 1.0 and the strings
  `"true"`, `"YES"` and `"1"` give `true` (.../bool(forkey:)).
- D8. `double(forKey:)` answers 0.0 for a missing key. `true` and `false` give 1.0 and 0.0, an
  integer gives the same value, and a numeric string such as `"123.4"` gives its value
  (.../double(forkey:)).
- D9. `longLong(forKey:)` answers 0 for a missing key. `true` and `false` give 1 and 0, a fraction
  gives the greatest integer below it (2.67 gives 2), and a numeric string such as `"123"` gives its
  integer (.../longlong(forkey:)).
- D10. `string(forKey:)` answers `nil` for a missing key and for a value that cannot become a string.
  Some values are converted: the integer 123 gives `"123"` (.../string(forkey:)).
- D11. `removeObject(forKey:)` takes the key out of the in-memory content, and out of the disk and
  the server at the next synchronization. For a missing key it does nothing
  (.../removeobject(forkey:)).
- D12. `dictionaryRepresentation` answers all pairs of the in-memory content, after taking in
  changes pending from iCloud. Its values are property-list objects (.../dictionaryrepresentation).

### Synchronization

- D13. `synchronize()` brings memory and the stored copy into agreement and tells iCloud that there
  is new data; it does not force an upload. It answers `true` on success and `false` on an error,
  such as the missing entitlement. The system also does this by itself, shortly after a change and
  when the app goes to the background (.../synchronize()).

### Limits

- D14. At most 1024 keys; at most 1 megabyte for all values together and for one value; key strings
  do not count toward it ([K]).
- D15. [K] puts the longest key at 128 characters in UTF-16; the older [G] says 64 bytes in UTF-8.
  U12 tells them apart.
- D16. A write over a limit fails and stores nothing. A key that is too long raises an exception
  (P1). A write over the quota posts the notification with the quota reason ([K]). The page of the
  quota reason counts all three limits of D14, the number of keys among them, as quota limits
  (...quotaviolationchange).

### The notification

- D17. `didChangeExternallyNotification` reports that values changed because of data from iCloud.
  Observers name the default store as the object (.../didchangeexternallynotification, [S]). The
  pages list no post for the app's own successful writes.
- D18. Its user info may hold `NSUbiquitousKeyValueStoreChangeReasonKey`, an `NSNumber` equal to one
  of the four reason constants, and `NSUbiquitousKeyValueStoreChangedKeysKey`, an array of the names
  of the keys that changed (the two constants' pages).
- D19. The reasons are: `ServerChange`, another device changed a value; `InitialSyncChange`, the
  first download is in progress or has happened (a write during it posts the notification);
  `QuotaViolationChange`, a write went over the limits of D14; `AccountChange`, the Apple account of
  the device changed and the content was replaced (the constants' pages, [S]).
- D20. No page gives the strings of the two keys and of the notification's name, or the integers of
  the four reasons (U1).

## Documented preconditions

- P1. A key no longer than the limit of D15. A longer one raises an exception, which ends a Swift
  process. Which length is the limit, and which methods check it, is U12.
- P2. Values given to `set(_:forKey:)` must be property-list objects (D4). What another value does is
  U11.

## Target model

A *choice* below is Nashi's answer to a point that neither a page nor an observation settles; it is
not a statement about Apple's behavior. The matching question is under "Unspecified".

### The entitlement

- T1. An app is entitled when its entitlements hold the key
  `com.apple.developer.ubiquity-kvstore-identifier` [E] with a nonempty string as the value. A
  missing key, an empty string or a value of another type is not entitled (choice: no page gives
  the form of the value's check). The content of the string does not matter, since no other app
  shares the store.
- T2. An app that is not entitled has an empty store that takes no writes: every setter and
  `removeObject(forKey:)` returns without effect, for any value, key length and size, with no post
  and no exception; `synchronize()` answers `false`. The getters have no branch for this case: they
  look the key up in the empty content and answer as for any missing key (U3–U17).
- T3. Where entitlements are found (choice). On Apple's systems they are in the code signature [N],
  which an app of Nashi does not have. Nashi reads a property list, XML or binary, whose root is a
  dictionary, named `<executable>.entitlements` and lying directly in the app bundle's
  `bundlePath`. `<executable>` is the last path component of the bundle's `executablePath`. This
  is the file Xcode keeps for a target [N], copied into the bundle. A missing or unreadable file,
  or one that is not such a list, means no entitlements; it is not an error.
- T4. The lookup is a function from a `Bundle` to its entitlements, kept apart from this class so
  that other areas can ask for other keys. The store asks it about `Bundle.main`, once, at first
  use: a signature cannot change while the app runs. No environment variable, no launch argument
  and no constant decides the answer.

### The store of an entitled app

- T5. The content is a dictionary in memory, empty at launch. All instances of the class in the
  process share it (choice; D1 gives an app one store, and U2 shows that `init()` makes a distinct
  object). Nothing is written to disk or sent, which falls short of D3; see `docs/known-gaps.md`.
- T6. A setter checks in this order, and the first that applies decides (the order is a choice):
  1. the app is not entitled: T2;
  2. the key is longer than 128 UTF-16 code units: P1's exception, which ends the process. [K] is
     the newer page and the one the API belongs to, so D15's 64 bytes are not used;
  3. the value is `nil`: the key is removed, as by `removeObject(forKey:)` (choice; the pages give
     the parameter as optional and say nothing of `nil`. `UserDefaults` was observed to remove,
     `docs/spec/Foundation/UserDefaults.md` U12);
  4. the value is not a property-list object: the process ends (choice, as observed for
     `UserDefaults`, its memo, "Ended the process");
  5. the write would break a limit (T8): T9;
  6. otherwise the value replaces the old one.
- T7. The stored value is an immutable deep copy; a mutable object changed after the write does not
  change the store (choice). The getters and `dictionaryRepresentation` hand out immutable values,
  and a dictionary already returned does not follow later writes. Numbers keep their `NSNumber`
  kind, so `object(forKey:)` after `set(true, ...)` is a Boolean number (D5). The store retains
  immutable date and number objects; when an entry is replaced or removed, its old value
  is released after updating the content and leaving the lock so its deinitializer can
  reenter safely.
- T8. Limits of D14, judged on the content as it would be after the write, so that replacing a value
  frees the old one's size and needs no new key. At most 1024 keys. At most 1,048,576 bytes for all
  values together, which also bounds each value. Exactly the limit is accepted: [K] speaks of one
  key holding a full megabyte. Choice of how a value is measured: `Data`, its byte count; a string,
  its UTF-8 bytes; a Boolean, 1; any other number, 8; a `Date`, 8; an array, the sum of its
  elements; a dictionary, the sum of its values and of the UTF-8 bytes of its keys. The keys of the
  store itself do not count (D14).
- T9. A write over a limit of T8 leaves the content as it was, the old value of that key included,
  and posts `didChangeExternallyNotification` once, with the store that was written to as the
  object and `NSUbiquitousKeyValueStoreChangeReasonKey` holding the quota reason, 2 (U1). Choices:
  the post is synchronous, on the writing thread; the changed-keys entry is left out, because D18
  says it names keys that changed, and none did.
- T10. No other call posts (D17): not a successful write, a removal or `synchronize()`. The server,
  first-download and account reasons exist as constants only, as Nashi has no iCloud.
- T11. `removeObject(forKey:)` takes the pair out and does nothing for a missing key, whatever the
  length of the key (choice; [K] speaks of length only for writes). The getters do not check the
  length either.
- T12. `synchronize()` answers `true` in an entitled app: there is no pending change and no error.

### Conversions in the getters

The documented results of D6-D10 hold. The rest is a choice: the conversions that the goldens of
`UserDefaults` record for its getters, whose pages describe the same conversions in the same terms
(`docs/spec/Foundation/UserDefaults.md`, U6, U8, U9 and U7), with the rounding and whitespace
choices specified below.

- T13. `bool`: a number is `true` when it is not zero; a string is `true` for `true` and `yes` in
  any case and for `1`; surrounding whitespace is not ignored, and every other value gives `false`.
- T14. `longLong`: a fraction is rounded down, so 2.67 gives 2 and -2.67 gives -3, as the page
  says. (`UserDefaults` was observed to truncate against the same sentence on its own page; that is
  no observation of this class.) A whole number gives itself. Beyond the range of `Int64` the
  nearest end is given, and NaN gives 0. An `NSDecimalNumber` is rounded and clamped in its
  original decimal precision, including whole integers beyond the exact range of binary64.
  A string is read as a whole signed decimal integer after
  optional leading whitespace and within the Int64 range; trailing whitespace or any other
  string gives 0.
- T15. `double`: a string is read by its longest decimal prefix after optional leading space, with
  an optional exponent; without one, the answer is 0. `inf` and `nan` give 0.
- T16. `string`: a number gives its `stringValue`, so a Boolean gives `"1"` or `"0"`; a date, data,
  array or dictionary gives `nil`.
- T17. `data`, `array` and `dictionary` convert nothing (D6).

### What can judge the entitled store

The probe app has no entitlement, so the oracle and `make conform` judge only T2 and the constants.
T1 and T3-T17 are judged by unit tests of the implementer. They need two ways in that are not
public: the lookup of T4 called with a fixture bundle made in a temporary directory, and a store
created with a given answer of that lookup and a content of its own. No probe, test or environment
name may appear in either (PROMPT.md 2.3.1). At least one test must go through a running app bundle
with the file of T3 and `NSUbiquitousKeyValueStore.default`, and one through the same bundle without
the file, so that the gate itself is shown to decide.

## Unspecified: confirm with a probe

These need an app signed with the entitlement, which the probe app is not; until then T5-T17 stand.
Each names the open answers.

- V1. Entitled, no account: after `set("v", forKey:)` is the value readable at once, and is
  `synchronize()` `true` or `false`? D3 suggests readable.
- V2. `set(nil, ...)` for a stored key, for each optional setter: removed, kept, or process ended.
- V3. `NSObject()`, `NSNull()`, a URL, an array holding an `NSObject()`, a dictionary with an integer
  key: ignored, stored, or process ended.
- V4. A key of 128 and of 129 ASCII characters, of 64 and 65 emoji (128 and 130 UTF-16 units), of 65
  ASCII characters (over [G]'s limit), for write, read and removal: which end the process.
- V5. One `Data` of 1,000,000, 1,000,001, 1,048,576 and 1,048,577 bytes: which is the largest stored.
  Then a string, an array of data and a dictionary near that limit: what counts as size.
- V6. The 1025th key, and replacing a value while 1024 keys exist: refused or stored; a post or none.
- V7. The quota post: synchronous or after a run-loop turn, on which thread, its object, and whether
  the changed keys are missing, empty, or name the refused key.
- V8. `longLong` for stored -2.67, 1e30, NaN, `"12abc"`, `"1.5"`, `" 7"`: -3 or -2, and so on;
  `bool` for `"y"`, `"TRUE"`, `"on"`, 2, -1, 0.5; `double` for `"1e3"`, `"0x10"`, `"12abc"`;
  `string` for `true`, 0.1, a `Date`.
- V9. A value written through `default` and read through an instance from `init()`: visible or `nil`.
- V10. A mutable array changed after the write: the stored value follows it or not.

## Oracle observations

The public goldens establish that the unentitled app has no writable store. All writes
are ineffective, and reads always return the missing-key result, including after
synchronization and the observed run-loop interval. This differs from D3's description
of local storage without an active account. T2 of "Target model" is this configuration.

- U1. The notification raw name is `NSUbiquitousKeyValueStoreDidChangeExternallyNotification`
  (`notification_name`). The user-info keys are `NSUbiquitousKeyValueStoreChangeReasonKey`
  and `NSUbiquitousKeyValueStoreChangedKeysKey` (`value_ChangeReasonKey`,
  `value_ChangedKeysKey`). Server, initial sync, quota violation, and account change
  reasons are respectively 0, 1, 2, 3 (the four corresponding `value_*` probes).
- U2. `default_identity` records a singleton of Objective-C class
  `NSUbiquitousKeyValueStore`; `inherited_initializer` records a distinct instance,
  with no values readable from either instance.
- U3–U5. All eight `*_round_trip` probes record missing-key values immediately,
  after synchronization and later. `synchronize_states` records false in all four
  states, consistent with D2 and D13. All eight `*_missing` and `*_removal` probes
  record absence: nil for object and optional typed getters, false for Bool, integer
  zero for Int64, and positive floating-point zero for Double.
- U6–U9. `bool_conversion`, `longLong_conversion`, `double_conversion` and
  `string_conversion` record only missing-key values, including after storing
  numeric strings, booleans, NaN, infinity and large numbers in the conversion probes.
  Thus the stored-value conversions of D7–D10 cannot be observed. The three
  `*_wrong_kind` probes return nil. Direct Double writes of NaN, both infinities
  and both signs of the greatest finite magnitude complete, leave no object, and
  return positive zero (bit pattern 0) in `double_nan`, `double_positive_infinity`,
  `double_negative_infinity`, `double_greatest_finite` and `double_least_finite`.
  `longLong_decimal_text_boundaries` records zero for all nine decimal text inputs,
  including both Int64 endpoints, both overflowing values and whitespace variants.
  `bool_padded_text` records false for all eight padded and unpadded spellings.
- U10. `object_number_types`, `object_date_precision`, `object_nested`,
  `object_empty_data`, `object_boundary`, `object_array_copy` and
  `object_string_copy` record no stored objects. For every number input,
  `object_number_types` records nil encodings and values and false identity
  with both Boolean singletons, through both lookup paths. The mutable-array probe records
  neither a mutable array nor a shared returned object. No copying rule is established
  for a writable store.
- U11. All five `nil_*` probes return nil. The five `invalid_*` probes (NSObject,
  NSNull, URL, unsupported array element, non-string dictionary key) complete with
  no readable value, as do their five `valid_*` counterparts. P2 does not cause a
  process-ending failure for these inputs in this configuration.
- U12. All 24 `key_*` length probes complete for ASCII lengths 64, 65, 128 and 129,
  and accented and emoji lengths of 64 and 65 characters, for write, read and
  removal. No written value appears. P1/D16's documented exception is not observed
  even beyond both documented limits, and the probes do not distinguish the limits
  of a writable store.
- U13. `key_spelling` records zero for every spelling, including both canonical
  spellings. `key_canonical_equivalence` records zero for the three reads after
  writes and zero matching dictionary entries. Neither probe establishes equivalence
  of stored keys.
- U14. `quota_key_count`, the four `quota_data_*` probes, and `quota_combined`
  show no retained values, false synchronization, and no posts where observed. D16's quota
  notification does not occur for these attempts; they do not establish the byte
  limit of a writable store. `quota_data_1000001` records nil length and false
  synchronization; `quota_array_bytes`, `quota_dictionary_bytes` and `quota_string_bytes`
  record nil at the attempted limit and after the excess write. `quota_replace_at_capacity`
  records zero before replacement, for the replacement and after it.
- U15. `notification_write`, `notification_repeat`, `notification_remove`, and
  `notification_sync` each record no posts. The four `notification_payload_*`
  probes demonstrate the constants in manually constructed notifications only.
- U16. `dictionary_initial` records zero keys and `dictionary_snapshot` records
  absence before and after writes and removal.
- U17. `defaults_separation` records nil in each direction.
- U18. `description_shape` records the inherited NSObject-style description,
  `<NSUbiquitousKeyValueStore: <address>>`.

## Not probed

- Everything that needs an iCloud account or a second device: posts for server, first-download and
  account changes, conflict resolution, and upload timing.
- Persistence across a relaunch. It needs a writer run and a later reader run in the same sandbox,
  with a fresh marker each time; one launch cannot show it.
- An app signed with the entitlement [E] but without an account. Running V1-V10 in such an app would
  show which answers come from the missing entitlement and which from the missing account.
- Where the content is stored on disk.
- Numeric and string conversion, copying, key length and quotas in a writable store: the public
  probes of U6–U14 ask for them, and an app with a working entitlement would have to run them.
- Concurrent use from several threads. No page calls the class thread-safe.
- Canonically equivalent keys in a writable store, such as `é` and `e\u{301}`.
  The public `key_canonical_equivalence` probe reads both spellings after writing distinct
  integers and counts matching entries in the dictionary representation. A shared entry
  gives 42 for both reads and one entry; independent entries give 17 and 42. The target
  uses Swift string equality (T5).
- Conversion of decimal text at and beyond both Int64 limits, and with leading or trailing
  whitespace, is asked by `longLong_decimal_text_boundaries`. The open answers include
  zero, saturation at an endpoint, and acceptance of an integer followed by whitespace.
  `bool_padded_text` compares unpadded true spellings with the same spellings surrounded by
  whitespace. The target requires the whole integer after leading whitespace, returns zero
  for an overflowing text integer, and uses only the case-insensitive Boolean spellings of T13.

These three public goldens record the missing-key results (U6–U9 and U13). Their inputs
distinguish the open answers only when writes are accepted, so the current unentitled
oracle app cannot settle the writable-store choices. Establishing those
choices requires a separate oracle configuration with the entitlement from [E] in the
app's code signature. A property list of the form T3 describes is a target fixture and does
not grant that entitlement on the simulator.

## Probe coverage

The public probes exercise the documented signatures and constants, typed storage and
conversion, removal, synchronization, singleton and inherited initialization, snapshot
and object copying, property-list and non-property-list inputs, key spelling and length,
bounded quota writes, notification payload and local-change observations, and separation
from standard defaults.

The holdout samples the same behaviors with alternate values for typed storage and
conversion, optional setters, snapshot and object copying, initialization, synchronization,
key spelling, separation from defaults, local notifications and combined quota writes.

The run-loop observations use bounded intervals below one second so that setup and
cleanup have time to complete. Local-notification probes record sender, reason, and
changed keys, with changed keys sorted because no ordering is specified. They do not
record delivery thread, as the probe host decides its execution context. The initial
dictionary observation is under the process's standing store state, since probes share
one process and the harness does not establish a fresh installation for that individual
probe. The independent exact-length keys necessarily omit the ordinary probe prefix
when the prefix would change the tested length.

The number-object probes record the Objective-C encoding and numeric string, plus
identity with the two live Boolean singleton objects. The public NSNumber oracle
goldens `t5_bool_true_same_object` and `t5_bool_false_same_object` establish
that each Boolean initializer returns the same object on the simulator. These
identity observations are separate from the number encoding and do not classify
a number for serialization.

Direct Double setter probes isolate NaN, positive and negative infinity, and
both signs of the greatest finite magnitude. Each records that the setter
returned, object presence, and the exact getter bit pattern as a string.

Additional public probes ask for the decimal-megabyte boundary just above
1,000,000 bytes, UTF-8 string size, aggregate array and dictionary value size
(including nested dictionary keys), and replacement when 1024 keys have been
attempted. The holdout also samples nested dictionary quota accounting. The additional
public goldens establish that the attempted writes remain ineffective without the
entitlement (U14). With the entitlement they would distinguish the quota accounting
and replacement choices in T8.
