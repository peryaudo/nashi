<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSUbiquitousKeyValueStore

Spec memo for the class `NSUbiquitousKeyValueStore`: the default store, the typed getters and
setters, removal, `dictionaryRepresentation`, `synchronize()`, the change notification, and the
constants for its user info. The target is what the iOS simulator shows an app that has no iCloud
account. "Documented behavior" summarizes the cited pages. "Unspecified" names the inputs whose
observed answers tell the open possibilities apart. The oracle has not run for this area, so
nothing here is an oracle answer.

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

`Sources/Foundation/UbiquitousKeyValueStore/NSUbiquitousKeyValueStore.swift` declares them all with
unimplemented bodies. The Objective-C names, from the identifiers in the page data, are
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

## Preconditions (documented; not yet observed)

- P1. A key no longer than the limit of D15. A longer one raises an exception, which ends a Swift
  process. Which length is the limit, and which methods check it, is U12.
- P2. Values given to `set(_:forKey:)` must be property-list objects (D4). What another value does is
  U11.

## Unspecified: confirm with a probe

The store may keep its content between launches. Each probe uses keys with a prefix of its own,
removes them first and last, and compares only those keys.

- U1. The exact strings of `NSUbiquitousKeyValueStoreChangeReasonKey`,
  `NSUbiquitousKeyValueStoreChangedKeysKey` and `didChangeExternallyNotification.rawValue`, and the
  integers of the four reason constants. No rule generates these seven values: record all of them.
- U2. Identity: `default === default`, and the class name of the object. `NSUbiquitousKeyValueStore()`
  made through the inherited initializer: the same object as `default` or not, and whether a value
  set on one is read through the other.
- U3. Whether the store works at all for the probe app: after each of the eight setters, does the
  getter of the same type read the value back at once, or answer the missing-key value? All later
  points depend on this. Repeat the read after `synchronize()`, and after the run loop has run for a
  second, to see whether the content is dropped later.
- U4. What `synchronize()` answers: with nothing written, after a write, after a removal, and on a
  second call in a row. D13 suggests `false` without the entitlement.
- U5. Missing key: all eight getters (`false`, 0.0, 0 and `nil` are documented), and `removeObject`
  of a missing key.
- U6. `bool(forKey:)` for stored `"true"`, `"YES"`, `"1"`, `"yes"`, `"TRUE"`, `"Y"`, `"t"`, `"no"`,
  `"0"`, `"2"`, `"abc"`, `""`, `" 1"`, the numbers 2, -1, 0, 0.5, 0.0 and NaN, a `Date`, a `Data`, an
  array and a dictionary. Record the Bool per input.
- U7. `longLong(forKey:)` for stored 2.67, -2.67 (the floor gives -3, truncation -2), 1e30, -1e30,
  NaN, infinity, `Int64.max`, `Int64.min`, `UInt64.max`, `true`, `"123"`, `" 123"`, `"123 "`,
  `"+5"`, `"123abc"`, `"12.7"`, `"1e3"`, `"0x10"`, `"9223372036854775808"`, `"abc"`, `""`, a `Date`, a
  `Data` and an array. Record the integer per input.
- U8. `double(forKey:)` for stored `"123.4"`, `"1e3"`, `" 1.5"`, `"1.5x"`, `"0x10"`, `"inf"`, `"nan"`,
  `"abc"`, `""`, `Int64.max`, `Float(0.1)`, `true`, a `Date`, a `Data` and an array. Record the bit
  patterns.
- U9. `string(forKey:)` for stored 123, -0.0, 1.5, 0.1, `Float(0.1)`, 1e30, `Int64.min`, `true`,
  `false`, a `Date`, a `Data` holding the UTF-8 bytes of `abc`, an array and a dictionary: `nil` or the exact
  string. Cross-kind reads of D6: `data` of a string, `array` of a dictionary, `dictionary` of an array.
- U10. Values through `object(forKey:)` and `dictionaryRepresentation`: the Swift casts that succeed
  after storing a `Bool`, an `Int64`, a `Double`, a `Float` and a `UInt64.max`; a `Date` with
  sub-microsecond digits (compare `timeIntervalSinceReferenceDate` exactly); nested arrays and dictionaries,
  an empty array, dictionary, string and `Data`. Copying: store an `NSMutableArray` and an
  `NSMutableString`, mutate them, read back (old or new content); are two reads of one key the same
  object; is the answer an `NSMutableArray`?
- U11. `nil` given to each of the five optional setters on a present key: is the key removed, left
  alone, or does the process end? And non-property-list values through the `Any?` setter:
  `NSObject()`, `NSNull()`, a `URL`, an array holding an `NSObject()`, a dictionary with an integer
  key. For each one: stored and read back, ignored with the previous value kept, or process ended.
  One input per probe, each with a property-list counterpart that completes.
- U12. Key length. Set ASCII keys of 64, 65, 128 and 129 characters. Failure from 65 means the limit
  of [G], failure from 129 the limit of [K], and no failure means no check in this state. Then 64
  and 65 times `é` (one UTF-16 unit, two UTF-8 bytes), and 64 and 65 times an emoji of two UTF-16 units
  (four UTF-8 bytes), to tell units from characters and bytes. For a length that fails: do
  `object(forKey:)` and `removeObject(forKey:)` fail too? One key per probe.
- U13. Other keys: `""`, a key with `.`, `/` or a space, and a key starting with `@`. Canonically equivalent
  spellings (`é` composed and decomposed): one key or two?
- U14. The quota. (a) 1024 keys, then one more; (b) one `Data` of 1,000,000 bytes, of 1,048,576
  bytes and of 1,048,577 bytes; (c) two values of 600,000 bytes. After each write, and again after
  `synchronize()` and one second of run loop: is the last value readable, is the previous value of that
  key kept, and did the notification arrive? Record its reason and changed keys. Which of the
  two byte counts is the megabyte follows from (b). Remove all keys at the end.
- U15. The notification for local changes, observed with `object: nil` over one second of run loop:
  a new value, the same value again, a removal, and `synchronize()`. Per action record the number of
  posts, and for any post whether `object` is `default`, the reason, the changed keys, and whether it was
  delivered on the main thread. No post is what D17 suggests.
- U16. `dictionaryRepresentation`: does it follow a `set` and a `removeObject` at once, without
  `synchronize()`? Is an earlier answer unchanged by a later write? Does the content of a fresh install
  hold any key the app did not write (record the count and key names on first launch)?
- U17. Separation from `UserDefaults`: is a key set here visible through
  `UserDefaults.standard.object(forKey:)`, or the reverse?
- U18. `description` of the store: is it the `NSObject` form (class name and address), or does it show
  the content? Record the text with the address replaced.

## Not probed

- Everything that needs an iCloud account or a second device: posts for server, first-download and
  account changes, conflict resolution, and upload timing.
- Persistence across a relaunch. It needs a writer run and a later reader run in the same sandbox,
  with a fresh marker each time; one launch cannot show it.
- An app signed with the entitlement [E] but without an account. Running U3, U4 and U14 in such an
  app would show which answers come from the missing entitlement and which from the missing account.
- Where the content is stored on disk.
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
