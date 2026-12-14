<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/UserDefaults

Spec memo for the class `UserDefaults`: the shared object `standard` and the two ways to make
another one, the typed getters and setters, `object(forKey:)`, `register(defaults:)`,
`removeObject(forKey:)`, the domains (argument, application, suites, global, registration; persistent
and volatile) and the order in which a lookup searches them, `dictionaryRepresentation()`, the
notifications, and where the settings are stored in the app's sandbox. Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. Items marked
"Unspecified: confirm with a probe" name the inputs whose observed answers tell the open
possibilities apart. Simulator observations are recorded under
"Oracle answers" and "Ended the process."

## Sources

(`...` stands for `https://developer.apple.com/documentation/foundation/userdefaults`; pages read
2026-12-14.)

- The class, its overview, the domain table and the sandbox notes:
  https://developer.apple.com/documentation/foundation/userdefaults
- Making objects: .../standard, .../init(), .../init(suitename:), .../init(user:),
  .../resetstandarduserdefaults()
- Registration: .../register(defaults:)
- Getters: .../bool(forkey:), .../integer(forkey:), .../float(forkey:), .../double(forkey:),
  .../url(forkey:), .../string(forkey:), .../stringarray(forkey:), .../data(forkey:),
  .../object(forkey:), .../array(forkey:), .../dictionary(forkey:),
  .../dictionaryrepresentation()
- Setters: .../set(_:forkey:)-3nn5m (Bool), .../set(_:forkey:)-3v852 (Int),
  .../set(_:forkey:)-1t5ec (Float), .../set(_:forkey:)-2w22f (Double),
  .../set(_:forkey:)-2bqjt (URL?), .../set(_:forkey:)-8ab6d (Any?)
- Removal: .../removeobject(forkey:)
- Suites: .../addsuite(named:), .../removesuite(named:)
- Domain names: .../argumentdomain, .../globaldomain, .../registrationdomain,
  .../volatiledomainnames
- Domain contents: .../persistentdomain(forname:), .../setpersistentdomain(_:forname:),
  .../volatiledomain(forname:), .../setvolatiledomain(_:forname:),
  .../removepersistentdomain(forname:), .../removevolatiledomain(forname:),
  .../persistentdomainnames()
- Managed keys: .../objectisforced(forkey:), .../objectisforced(forkey:indomain:)
- Notifications: .../didchangenotification, .../sizelimitexceedednotification,
  .../completedinitialcloudsyncnotification, .../didchangecloudaccountsnotification,
  .../nocloudaccountnotification
- Saving: .../synchronize()
- Preferences and Settings Programming Guide (archived), "About the User Defaults System" —
  the domains, their order and the location of the application domain's file:
  https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/UserDefaults/AboutPreferenceDomains/AboutPreferenceDomains.html
- File System Programming Guide (archived), "File System Basics" — the role of
  `Library/Preferences` in an iOS container:
  https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html
- [CL] Apple's official OSS swift-corelibs-foundation, `Sources/Foundation/UserDefaults.swift`
  (main, read 2026-12-14):
  https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/Foundation/UserDefaults.swift
  It is the implementation for platforms other than Apple's; it is cited only for the string
  values of the constants and as one candidate answer of open points, never as iOS behavior.

## Scope

### The declarations

`api-docs/Foundation.json` holds the area's entries: the class itself (its entry, made by
`Foundation/TypeIndex`, keeps its compile probe `Foundation/TypeIndex/compile_UserDefaults` and now
carries this area), the six conformances the class page lists (`CVarArg`,
`CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
`NSObjectProtocol`; it inherits from `NSObject`; the page lists no `Sendable` conformance even though
the overview calls the class thread-safe), and 46 members: every member under the class page's
topics except the two typed messages named below.

Availability is what each page states. Everything is from iOS 2.0, except: `init(suiteName:)` from
iOS 7.0; `url(forKey:)` and `set(_:forKey:)` taking `URL?` from iOS 4.0; `sizeLimitExceededNotification`
from iOS 9.3 (no macOS); the three iCloud notifications (`completedInitialCloudSyncNotification`,
`didChangeCloudAccountsNotification`, `noCloudAccountNotification`) introduced and deprecated in
iOS 9.3, without macOS, their pages saying they are never posted. The documentation lists
`init(user:)` and `persistentDomainNames()` as deprecated in iOS 7.0. The oracle compiler
rejects them as unavailable on iOS. `synchronize()` and
`resetStandardUserDefaults()` are listed under the page's "Deprecated" topic, but their pages carry
no deprecation version; their entries are not marked deprecated.

### What Nashi declares

`Sources/Foundation/UserDefaults/UserDefaults.swift` implements the open class with Objective-C
name `NSUserDefaults`. The two members unavailable on iOS retain unimplemented bodies.

Probes that locate the app's files read `Bundle.main.bundleIdentifier` and `NSHomeDirectory()`;
on the target they depend on the Foundation/Bundle and Foundation/SandboxDirectories areas.
The Nashi target probe host writes an Info.plist next to its executable before running probes.
Both the self-check host and the staged host supply metadata so probes obtain the application
domain through `Bundle.main.bundleIdentifier` on both platforms.

### Not in this area

- `UserDefaults.DidChangeMessage` and `UserDefaults.SizeLimitExceededMessage` (iOS 26.0, the typed
  messages of `NotificationCenter`), as in Foundation/ProcessInfo: left to the area of the typed
  messages.
- The language-dependent information constants the class page links
  (https://developer.apple.com/documentation/foundation/language-dependent-information-constants):
  macOS-era keys of the global domain, not part of the goal.
- Key-value observing of a setting through the defaults object (the overview recommends it); it
  belongs with Foundation/KVO and is not probed here.

## Documented behavior

### Objects

- D1. `standard` makes the app's shared object the first time it is read and answers that same
  object afterwards (.../standard). Writes through it go to the app's settings; suites it is given
  with `addSuite(named:)` stay in its search list until removed or until the app ends.
- D2. `init()` makes a new object over the app's own settings; it writes to the app's settings
  (.../init()).
- D3. `init(suiteName:)` makes an object that reads and writes the named suite (an app group
  identifier, for instance). With `nil` it behaves as the app's own settings. The page says not to
  pass the global domain's name or the app's own bundle identifier; it does not say what happens
  then (U4). All objects share one argument domain and one registration domain
  (.../init(suitename:)).
- D4. `init(user:)` was only ever able to answer the current user's defaults (.../init(user:)).
  `resetStandardUserDefaults()` does nothing (.../resetstandarduserdefaults()).
- D5. The class is safe to use from several threads at once; it must not be subclassed (class page).

### Values

- D6. A key is a string; a value is a property-list object: numbers (including `Bool`, `Int`,
  `Float`, `Double` as `NSNumber`), strings, `Date`, `Data`, and arrays and dictionaries made of
  these. Anything else is to be archived into `Data` first (class page, .../set(_:forkey:)-8ab6d,
  the archived guide).
- D7. `object(forKey:)` answers the value found for the key, or `nil` when no domain has it; the
  answer is immutable even when a mutable value was stored (.../object(forkey:)). `array`,
  `dictionary`, `data` and `stringArray(forKey:)` answer `nil` also when the found value is of the
  wrong kind; `stringArray` also when an element is not a string. Their answers are immutable.
- D8. `bool(forKey:)` answers `false` for a missing key and turns the numbers 1 and 1.0 and the
  strings `"true"`, `"YES"` and `"1"` into `true` (.../bool(forkey:)). Which other values give
  `true` is U6.
- D9. `integer(forKey:)` answers 0 for a missing key; `true`/`false` become 1/0; a floating-point
  value becomes the greatest integer below it (2.67 gives 2); a numeric string becomes its integer
  (.../integer(forkey:)).
- D10. `float(forKey:)` and `double(forKey:)` answer 0.0 for a missing key; `true`/`false` become
  1.0/0.0; an integer becomes the same value; a numeric string such as `"123.4"` becomes its value
  (.../float(forkey:), .../double(forkey:)).
- D11. `string(forKey:)` answers `nil` for a missing key; it turns some values into strings (the
  integer 123 becomes `"123"`), and answers `nil` when the found value cannot become one
  (.../string(forkey:)).
- D12. `url(forKey:)` builds a URL from the stored value and answers `nil` when it cannot; a tilde in
  a file URL's path is expanded to the home directory (.../url(forkey:)). `set(_:forKey:)` with a
  `URL` stores it archived as the root object of a `Data`; for a file URL inside the home directory,
  the home part of the path is replaced by a tilde first (.../set(_:forkey:)-2bqjt).
- D13. The `Bool`, `Int`, `Float` and `Double` setters wrap the value in an `NSNumber` before storing
  it. Every setter, `removeObject(forKey:)`, `setPersistentDomain`, `setVolatileDomain`,
  `removePersistentDomain` and `removeVolatileDomain` post `didChangeNotification` afterwards
  (the setter pages and the domain pages).
- D14. `set(_:forKey:)` with `Any?` stores a property-list object; arrays and dictionaries must hold
  only property-list objects (.../set(_:forkey:)-8ab6d). What a non-property-list value does is
  U13.
- D15. `removeObject(forKey:)` removes the key only from the object's target domain (the app's
  settings or the suite it writes); a value for the same key in another domain (global,
  registration) stays and becomes visible (.../removeobject(forkey:)).

### Domains and the search order

- D16. A lookup searches the domains in this order and stops at the first that has the key (class
  page, the archived guide): managed (only on administered devices), the argument domain
  (volatile), the educational managed domain (only on such devices), the app's domain (persistent),
  added suites in the order they were added (persistent), the global domain (persistent), the
  registration domain (volatile). The archived guide also places one volatile domain per preferred
  language between the global and the registration domain; the current class page does not list
  them (U17).
- D17. The argument domain holds settings given on the command line as `-<key> <value>`; it is
  rebuilt at every launch and overrides the app's settings (.../argumentdomain, the archived guide).
- D18. The global domain holds settings for every app (the current language among them); apps read
  it but should not write to it (.../globaldomain).
- D19. `register(defaults:)` puts the pairs into the registration domain, normally the last in the
  search list; that domain is not saved, so an app registers at every launch
  (.../register(defaults:), .../registrationdomain). Whether a second call merges with or replaces
  the first is U14.
- D20. `addSuite(named:)` inserts a suite's domain after the app domain and before the global
  domain; several suites are searched in the order added. It does not change where writes go
  (.../addsuite(named:)). `removeSuite(named:)` takes it out of the search list.
- D21. `persistentDomain(forName:)` answers only that domain's pairs, or `nil` when it has none or
  the name is of a volatile domain (.../persistentdomain(forname:)). `volatileDomain(forName:)`
  answers only that volatile domain's pairs; its page says it answers `nil` for an empty or
  persistent domain, but its Swift type is not optional (U16). `volatileDomainNames` lists the
  volatile domains the object searches (.../volatiledomainnames).
- D22. `setPersistentDomain(_:forName:)` and `setVolatileDomain(_:forName:)` replace the whole
  content of the named domain. `setPersistentDomain` and `removePersistentDomain` given the name of
  the argument or the registration domain raise an exception (P1).
- D23. `dictionaryRepresentation()` answers the union of all domains the object searches; for a key
  present in several, the value from the domain earliest in the search order wins. Its values are
  property-list objects (.../dictionaryrepresentation()).
- D24. `objectIsForced(forKey:)` and `objectIsForced(forKey:inDomain:)` answer whether an
  administrator set the key (the managed domain) (their pages).

### Notifications

- D25. `didChangeNotification` is posted when the current process writes or removes a setting, on the
  thread that made the change; changes by other processes do not post it (.../didchangenotification).
- D26. `sizeLimitExceededNotification` is posted only on tvOS (its page). The three iCloud
  notifications are never posted (their deprecation notes).

### Storage

- D27. Writes update the object's in-memory values at once and reach the disk asynchronously
  (class page). `synchronize()` waits for pending writes and answers whether saving succeeded; the
  page calls it unnecessary (.../synchronize()).
- D28. The app domain is saved as the property-list file `<bundle identifier>.plist` in
  `Library/Preferences` under the app's home directory (the sandbox's home for a sandboxed app)
  (the archived Preferences guide). In an iOS container, `Library/Preferences` holds the app's
  preference files, apps must not create files there themselves but use `UserDefaults`, and the
  directory is backed up (the archived File System guide). The class page warns against reading or
  editing these files directly. Where a suite's file lives is U22.

### From Apple's official OSS ([CL], non-Apple platforms)

- The constants' strings: `argumentDomain` is `"NSArgumentDomain"`, `globalDomain` is
  `"NSGlobalDomain"`, `registrationDomain` is `"NSRegistrationDomain"`, and the raw value of
  `didChangeNotification` is `"NSUserDefaultsDidChangeNotification"`. U1 confirms them on iOS.
- [CL] ends the process on a non-property-list value given to `set(_:forKey:)` and stores a URL as
  its path string; both are candidates of U10/U13 only.

## Preconditions (documented; not yet observed)

- P1. `setPersistentDomain(_:forName:)` or `removePersistentDomain(forName:)` with
  `UserDefaults.argumentDomain` or `UserDefaults.registrationDomain` raises (D22), which ends a
  Swift process. Bounding probes: the same calls with the app's bundle identifier and with a suite
  name complete. Not probed yet.
- P2. For non-nil values passed to `set(_:forKey:)`, require a property-list object (U13 and
  "Ended the process").

## Unspecified: confirm with a probe

Each item names the inputs and what the answers that differ look like. Probes should run on fresh
keys (a unique prefix per probe) and remove them at the end, since the app domain persists between
launches of the probe app.

- U1. The strings of `argumentDomain`, `globalDomain`, `registrationDomain` and the `rawValue` of
  `didChangeNotification`, `sizeLimitExceededNotification` and the three iCloud notifications.
  Record each string.
- U2. Identity: `standard === standard`; `UserDefaults() === standard` (expected false); a value
  set through `UserDefaults()` read at once through `standard` and the reverse (same app domain:
  visible or not).
- U3. `init(suiteName:)` with `nil`: is a value set through it visible through `standard`, and the
  reverse?
- U4. `init(suiteName:)` with the app's bundle identifier, with `UserDefaults.globalDomain`, with
  `""`, and with an ordinary name such as `"nashi.probe.suite"`: `nil` or an object; for each object,
  whether a value set through it is visible through `standard` and through a second object made
  with the same name.
- U5. Suites: a value set in suite S is not visible through `standard` until
  `standard.addSuite(named: S)` (expected), visible after; a value for the same key in the app
  domain wins over S; two suites S1, S2 with the same key answer the first added; after
  `removeSuite(named:)` it is gone. A write through `standard` after `addSuite` lands in the app
  domain (`persistentDomain(forName: bundleID)` has it, S's object does not).
- U6. `bool(forKey:)` for stored: `"true"`, `"YES"`, `"1"` (documented true), `"yes"`, `"TRUE"`,
  `"Y"`, `"no"`, `"NO"`, `"0"`, `"abc"`, `""`, `2`, `-1`, `0`, `0.5`, `0.0`, a `Date`, a `Data`, an
  array. Record the Bool per input.
- U7. `integer(forKey:)` for stored: `2.67`, `-2.67` (floor gives -3, truncation -2), `2.5`,
  `1e30`, `Double.nan`, `"123"`, `" 123"`, `"123abc"`, `"12.7"`, `"1e3"`, `"0x10"`, `"abc"`, a
  `Date`, `Int.max`, `Int64.min`. Record the Int per input.
- U8. `float(forKey:)` / `double(forKey:)` for stored: `"123.4"`, `"1e3"`, `" 1.5"`, `"1.5x"`,
  `"inf"`, `"nan"`, `"abc"`, a `Date`, `Int.max`; and `double(forKey:)` after
  `set(Float(0.1), forKey:)` (0.10000000149011612 versus 0.1) and `float(forKey:)` after
  `set(1e300 as Double, ...)`. Record the bit patterns.
- U9. `string(forKey:)` for stored: `123`, `-0`, `1.5`, `0.1` as `Double`, `Float(0.1)`, `true`,
  `false`, a `Date`, a `Data` holding UTF-8 `"abc"`, an array. `nil` or the exact string.
- U10. URLs: after `set(URL(string: "https://example.com/a?b=1")!, ...)`, what `object(forKey:)`
  holds (is it `Data`, its first bytes as a binary property list or not) and what `url(forKey:)`
  answers; same for a file URL inside the home directory (does the stored archive contain `~`;
  does `url(forKey:)` answer the full path) and outside it (`/tmp/x`). `url(forKey:)` for a stored
  string `"https://example.com"`, `"/tmp/x"`, `"~/x"`, `"not a url"`, and for a `Data` that is not an
  archive: `nil` or which absolute string. `set(nil as URL?, ...)` removes the key or not.
- U11. Round trips through `object(forKey:)`: the Swift types the answer casts to after storing
  `Int`, `Bool`, `Float`, `Double`, `Int8`, `UInt64.max`, `Date` (exact `timeIntervalSinceReferenceDate`
  for a value with sub-microsecond digits), `Data`, nested arrays and dictionaries; whether
  `as? Bool` succeeds on a stored `Int` 1, and `as? Int` on a stored `true`.
- U12. `set(nil as Any?, forKey:)` removes the key (`object(forKey:)` nil afterwards, the registered
  value showing through) and posts `didChangeNotification` or not.
- U13. Resolved for the invalid inputs in "Ended the process." The public boundary probes
  check property-list validity ahead of the call and store valid counterparts.
- U14. `register(defaults:)`: a second call with an overlapping key merges (the other keys stay)
  or replaces; a registered key is answered by `object(forKey:)` and the typed getters, appears in
  `dictionaryRepresentation()`, is absent from `persistentDomain(forName: bundleID)`, present in
  `volatileDomain(forName: registrationDomain)`; a set value hides it and `removeObject` brings it
  back; a registration made through `UserDefaults(suiteName: S)` is visible through `standard`
  (D3 says the domain is shared). Whether `register` posts `didChangeNotification`.
- U15. `volatileDomainNames` of `standard`, of `UserDefaults()` and of a suite object, at launch of
  the probe app: record the arrays whole, in order. After `setVolatileDomain(["k": 1], forName:
  "nashi.v")`: is `"nashi.v"` added, and does `object(forKey: "k")` see it, and at what position
  relative to the app domain and the registration domain (store the same key in both)?
- U16. `volatileDomain(forName:)` for an unknown name and for the bundle identifier: `[:]` or the
  process ends. `persistentDomain(forName:)` for an unknown name (`nil` or `[:]`), and for the
  bundle identifier after every key of the probe was removed. `removeVolatileDomain(forName:
  registrationDomain)` clears the registered values or not.
- U17. The search order: one key stored in the registration domain, the app domain, a suite added
  with `addSuite`, and a volatile domain made with `setVolatileDomain`; remove them one by one from
  the front and record the answer after each removal. Whether language domains exist
  (`volatileDomainNames` contains anything besides the argument and registration domains).
  `argument_domain_precedence` asks whether a key inserted through `setVolatileDomain` into
  the argument domain overrides a suite's persistent value until the argument domain is restored.
- U18. `dictionaryRepresentation()`: for a key in two domains the earlier value; whether keys of the
  global domain appear. The full inventory of host-supplied keys and types varied across three
  oracle runs. The inventory probe was quarantined and discarded. The controlled domain union
  remains covered.
- U19. `didChangeNotification` (observe on `NotificationCenter.default` with `object: nil`):
  for `set` of a new value, `set` of the same value again, `removeObject` of a present and of an
  absent key, `register(defaults:)`, `setPersistentDomain`, `setVolatileDomain`; record per action
  how many posts arrive, whether before the setter returns, `notification.object` identity
  (the writing object, `standard`, or nil) and `userInfo`. A write through `UserDefaults()` or a
  suite object: does an observer registered with `object: UserDefaults.standard` receive it?
- U20. `synchronize()` answer after writes (expected true), and `objectIsForced(forKey:)` /
  `objectIsForced(forKey:inDomain:)` on the unmanaged simulator (expected false).
- U21. The iOS compiler rejects `persistentDomainNames()`. Public probes use
  `persistentDomain(forName:)` to query the application domain and an explicitly named suite.
- U22. Storage: after `set` and `synchronize()`, whether
  `NSHomeDirectory()/Library/Preferences/<bundleID>.plist` exists, its first eight bytes
  (`bplist00` or XML), and whether decoding it with `PropertyListSerialization` gives a dictionary
  containing the key; whether it exists before `synchronize()`; for `UserDefaults(suiteName: S)`
  whether `Library/Preferences/S.plist` exists afterwards; after `removeObject` of every key,
  whether the file remains. Whether `Library/Preferences` exists at launch. The application probe
  records direct persistent-domain lookup for a fresh key, file read and decode success, whether
  the root is a dictionary, and the decoded key's value and type before and after synchronization.
  `storage_application_location` synchronizes a separate marker written through `standard`
  and searches regular files recursively under the sandbox's `Library/Preferences`. It records
  only relative paths of property-list dictionaries containing the marker and whether the scan
  finished within its entry, depth, and byte limits without listing or read errors. It
  represents a match at the expected application path as `<bundle identifier>.plist`.
- U23. Copy on store and on read: store an `NSMutableArray`, mutate it, read back (old or new
  content); read an array, check `is NSMutableArray`; two reads of the same key `===` or not.
- U24. The empty key `""` and a key containing `.` or `/`: stored and read back normally or not.
- U25. `resetStandardUserDefaults()` followed by reads: the values and the registration stay
  (D4 says no effect); `standard` is still the same object.

## Oracle answers

Probe names below are relative to the public Foundation/UserDefaults area.

- U1. The `value_*` probes confirm the constants listed under [CL]. The size-limit name is
  `com.apple.CFPreferences.byteCountLimitReached`. The cloud names are
  `NSUbiquitousUserDefaultsCompletedInitialSyncNotification`,
  `NSUbiquitousUserDefaultsDidChangeAccountsNotification`, and
  `NSUbiquitousUserDefaultsNoCloudAccountNotification`.
- U2–U3. `standard_identity`, `default_sharing`, and `nil_suite_sharing` show stable standard
  identity, separate objects for both initializers, and immediate shared reads in both directions.
- U4–U5. `suite_init_bundle` and `suite_init_global` return nil. `suite_init_empty` and
  `suite_init_named` succeed and share values with another object for the same suite.
  `suite_search` confirms app-first precedence, then suites in insertion order, with writes
  still going to the app domain.
- U6. `bool_conversion` gives true for the tested case variants of true and yes and the string 1.
  Y returns false. Tested nonzero numbers return true. Date, data, and array return false.
- U7. `integer_conversion` truncates fractions toward zero, contrary to D9's floor. Positive
  overflow saturates, NaN gives zero, and both signed endpoints survive. An integer string accepts
  leading space. Trailing text, decimal points, exponents, and hexadecimal notation give zero.
- U8. `float_conversion`, `double_conversion`, and `floating_setter_precision` show decimal
  prefixes with leading space, optional exponents and trailing text. The strings inf and nan
  give zero. Widening preserves the Float's binary value and the tested narrowing gives infinity.
- U9. `string_conversion` records -0 and 0.1, and 1 and 0 for Booleans. The tested date, data,
  and array give nil.
- U10. Unlike D12's rule that URLs are archived, `url_home` and `url_outside` show strings
  that read back as equivalent file URLs. `url_web` shows a binary archive and matching read.
  `url_string_conversion` gives root-relative file URLs and expands the tested tilde.
  `url_malformed_archive` returns nil and `url_nil` removes the key.
- U11. `object_round_trip` gives the exact tested numeric casts, including from 1 to true and
  from true to 1. It preserves the tested date digits, data bytes, and nested collection values.
- U12–U13. `any_nil` shows removal and registration fallback, and `notification_any_nil`
  records a post. The invalid-value precondition is described under Ended the process.
- U14. `registration_merge` and `registration_shared` show a merged, shared registration
  domain visible after removal of an overriding value. `notification_register` records a post.
- U15–U17. `volatile_names` lists registration followed by argument. `volatile_lookup` shows
  that custom domains can be listed and read by name while ordinary lookup follows app, suite,
  and registration precedence. `argument_domain_precedence` records that an inserted argument
  value wins over the suite value, which becomes visible again once the previous arguments
  are restored. `volatile_unknown` and `volatile_app` return empty
  dictionaries, where D21 describes nil. `persistent_names`, `persistent_volatile_name`, and
  `persistent_app_after_removal` show nil for the tested missing, volatile, and emptied app
  domains. `registration_removal` still finds the registered value after removal.
- U18. `dictionary_union` confirms the controlled union and overlap precedence.
- U19. The `notification_*` probes give one synchronous notification with the writer and
  nil userInfo for each tested mutation, including same-value writes and absent removals.
  The standard-only observer receives no post from a separate writer.
- U20. `forced_keys` returns false for missing and written settings. `storage_application`
  and `storage_suite` return true from synchronize.
- U21. The iOS simulator compiler rejected `init(user:)` and `persistentDomainNames()` as unavailable.
  It recommends `init()` for the former. The API entries record the compiler-reported availability.
- U22. The two storage probes record an existing preferences directory at entry, a binary plist
  at the expected path before and after synchronize, and its continued existence after removal.
  The suite plist contained the written value. Before and after synchronization,
  `storage_application` finds the new string via `persistentDomain(forName:)` and successfully
  decodes the bundle-identifier plist as a dictionary with no entry for the new key. This differs
  from the location described in D28 for the tested write. After successful synchronization,
  `storage_application_location` reads its marker from the persistent domain and completes a
  bounded scan of `Library/Preferences` with no matching property-list dictionaries. The scan
  does not establish which storage, if any, a fresh launch reads. Nashi keeps the visible
  bundle-identifier plist and saves application settings separately in its sandbox-private
  store. Suite settings go to their plists in `Library/Preferences` (ADR-0222).
- U23. `object_copy` records an immutable copy of the array and shared identity across reads.
- D22 (replacement). `persistent_replacement_synchronized` records that, after synchronizing,
  the named suite initially has no persistent domain, the first write exposes both keys, and a
  replacement exposes the new value and removes the omitted key through both direct and ordinary
  lookup. After removal and synchronization, the named persistent domain is absent.
- U24–U25. `key_spelling` stores empty, dotted and slash-containing keys. `reset_standard`
  preserves identity and written and registered settings.

## Ended the process

In the iOS simulator oracle, each call to `set(_:forKey:)` on a freshly constructed
suite-backed `UserDefaults` ended the process when given an `NSObject()`, an empty Swift struct,
`NSNull()`, a one-element array containing an `NSObject()`, or a dictionary with integer
key 7 and string value `"value"`. Each call used a fresh string key in a dedicated suite.
The non-nil value must be a property-list object, including string keys in dictionaries and
recursively valid array and dictionary elements. The public boundary probes check whether these
inputs form property lists, then separately exercise stores of archived object data, an encoded
struct, empty data, an array of data, and a dictionary with a string key.

## Holdout coverage

The holdout samples the public behaviors for shared app and suite settings, suite precedence,
typed getter conversion and floating-point setters, argument-domain precedence, copying mutable
arrays, registration merge and fallback, persistent-domain replacement, repeated writes and
notification sender filtering, and suite preference files.

## Not probed

- The managed and educational managed domains (need an administered device), the argument domain
  filled by launch arguments (the probe app's launch arguments are fixed by the harness; a probe
  passing `-key value` would settle what `object(forKey:)` answers for `-k YES`, `-k 5`,
  `-k "(a,b)"`), app groups across two apps or an extension, and other processes' writes.
- The size limit and its notification (tvOS only), the iCloud notifications (never posted),
  `init(user:)` and `persistentDomainNames()` on platforms where they are callable.
- Key-value observing of settings (left to Foundation/KVO).
- Concurrency (D5): many threads writing different keys; only the end state would be compared.
- The write-through behavior of an object initialized with the global domain's name, if initialization
  succeeds. The probe checks initialization only because the app is documented to read that domain
  without writing to it (D18).
- Numeric strings with trailing whitespace, overflow, or signed Boolean values, and getters
  on stored infinities or unsigned overflow. The implementation uses existing number and
  decimal prefix conversions, a whole integer parse, and case-folded Boolean words.
- Setting or removing built-in volatile domains across receivers, adding a suite twice,
  and persisting suite names containing path separators. The argument domain is seeded once
  from launch arguments and accepts per-object overrides.
- Persistence across relaunch and two processes sharing a suite. The oracle repeats the same
  probe plan in fresh processes to compare their records. Testing an application-domain relaunch
  needs a harness-controlled writer and then a fresh reader in the same sandbox, with cleanup
  after the reader and a fresh marker for each repetition. Otherwise the repeat begins after the
  writer probe's cleanup or depends on residue from a prior run. For suites, a second process
  could also test whether an already open reader notices a later write. Nashi uses the main
  bundle identifier for the application domain, falling back to the executable name for
  unbundled programs. It writes files atomically during mutation and retries failed writes on
  synchronize.
