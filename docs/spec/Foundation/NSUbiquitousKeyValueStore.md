<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSUbiquitousKeyValueStore

Spec memo for the class `NSUbiquitousKeyValueStore`: the default store, the typed getters and
setters, removal, `dictionaryRepresentation`, `synchronize()`, the change notification, and the
constants for its user info. The target is what the iOS simulator shows an app that has no iCloud
account. "Documented behavior" summarizes the cited pages. The oracle observations below
describe the public probes run in an app without the entitlement or an iCloud account.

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

`Sources/Foundation/UbiquitousKeyValueStore/NSUbiquitousKeyValueStore.swift` implements the
unentitled, account-less configuration. The Objective-C names, from the identifiers in the page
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
  (P1). A write over the quota posts the notification with the quota reason ([K]).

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

## Oracle observations

The public goldens establish that the unentitled app has no writable store. All writes
are ineffective, and reads always return the missing-key result, including after
synchronization and the observed run-loop interval. This differs from D3's description
of local storage without an active account. The target models the observed configuration.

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
  spellings. It cannot establish equivalence of stored keys.
- U14. `quota_key_count`, the three `quota_data_*` probes, and `quota_combined`
  show no retained values, false synchronization, and no posts. D16's quota
  notification does not occur for these attempts; they do not establish the byte
  limit of a writable store.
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
- An app signed with the entitlement [E] but without an account. Running U3, U4 and U14 in such an
  app would show which answers come from the missing entitlement and which from the missing account.
- Where the content is stored on disk.
- Numeric and key conversion behavior, copying and quotas in a writable store. The U6–U14
  probes above would need to run with a working entitlement and account.
- Concurrent use from several threads. No page calls the class thread-safe.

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
