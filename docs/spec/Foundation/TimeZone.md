<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/TimeZone

Spec memo for the value type `TimeZone`, the class `NSTimeZone`, its enumeration `NameStyle`, and
the bridge between the two types (PROMPT.md §7.6 step 2). Every statement is an own-words summary
of the cited page or source; nothing is quoted. "Unspecified" marks what the sources do not
settle; each such item is stated so that a probe's answer tells the open possibilities apart, and
names the inputs that settle it. Public probes are in `conformance/probes/Foundation/TimeZone/`;
holdout probes are counted but never named here (PROMPT.md §7.4).

## Sources

Fetched 2026-12-13 from developer.apple.com (the JSON form of each page under
`https://developer.apple.com/tutorials/data/documentation/foundation/...`), one page at a time,
more than one second apart. The exact URL of every symbol is in `api-docs/Foundation.json` under
`url`. `B` is `https://developer.apple.com/documentation/foundation/`.

| Tag | Page or source |
|---|---|
| [TZ] | B`timezone` (overview, topics, conformance list) |
| [TZ.*] | the member pages below [TZ]: `init(identifier:)`, `init(abbreviation:)`, `init(secondsfromgmt:)`, `current`, `autoupdatingcurrent`, `gmt`, `knowntimezoneidentifiers`, `abbreviationdictionary`, `timezonedataversion`, `identifier`, `abbreviation(for:)`, `secondsfromgmt(for:)`, `isdaylightsavingtime(for:)`, `daylightsavingtimeoffset(for:)`, `nextdaylightsavingtimetransition`, `nextdaylightsavingtimetransition(after:)`, `localizedname(for:locale:)`, `namestyle` |
| [NTZ] | B`nstimezone` (overview, topics, superclass and conformance list) |
| [NTZ.*] | the member pages below [NTZ]: `local`, `system`, `resetsystemtimezone()`, `default`, `init(name:)`, `init(name:data:)`, `init(abbreviation:)`, `init(forsecondsfromgmt:)`, `knowntimezonenames`, `abbreviationdictionary`, `name`, `abbreviation`, `abbreviation(for:)`, `secondsfromgmt`, `secondsfromgmt(for:)`, `data`, `timezonedataversion`, `isdaylightsavingtime`, `isdaylightsavingtime(for:)`, `daylightsavingtimeoffset`, `daylightsavingtimeoffset(for:)`, `nextdaylightsavingtimetransition`, `nextdaylightsavingtimetransition(after:)`, `isequal(to:)`, `localizedname(_:locale:)`, `description`, `init(coder:)` |
| [NS] | B`nstimezone/namestyle`, its six case pages and `init(rawvalue:)` |
| [req] | the requirement pages under `https://developer.apple.com/documentation/swift/` (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `decodable/init(from:)`, `encodable/encode(to:)`, `equatable/==(_:_:)`, `hashable/hash(into:)`, `rawrepresentable/rawvalue`) and B`referenceconvertible/referencetype`, B`nscopying/copy(with:)`, B`nscoding/encode(with:)`, B`nssecurecoding/supportssecurecoding` |
| [OSS] | Apple's official open source, swift-foundation at the tag `swift-6.4.3-RELEASE` (Apache-2.0 with the runtime library exception), vendored under `ThirdParty/swift-foundation/`: `Sources/FoundationEssentials/TimeZone/TimeZone.swift`, `TimeZone_GMT.swift`, `TimeZone_Cache.swift`, `TimeZone_Autoupdating.swift`; `Sources/FoundationInternationalization/TimeZone/TimeZone_ICU.swift`, `TimeZone_ObjC.swift`. URL form: `https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/<path>` |

## Scope

- In: `TimeZone` with the 18 members [TZ] lists (two initializers are under "Initializers", the
  alias `NameStyle` and `gmt` under their own headings), its nine conformances other than the
  marker protocols, and the eight requirement members of those conformances; `NSTimeZone` with
  the members [NTZ] lists, `NSTimeZone.NameStyle` with its six cases, `init(rawValue:)` and
  `rawValue`; the conformances [NTZ] lists and the requirement members of `NSCopying`,
  `NSCoding` and `NSSecureCoding`; the bridge (`TimeZone: ReferenceConvertible`,
  `_ObjectiveCBridgeable`, the custom `AnyHashable` form of `NSTimeZone`), which only [OSS]
  describes. `api-docs` holds 94 entries with area `Foundation/TimeZone`, among them the entry
  `struct TimeZone`, moved here from `Foundation/TypeIndex` with the compile probe
  `Foundation/TimeZone/compile_type_TimeZone` (ADR-0142).
- The entry of the class `NSTimeZone` and of `NSTimeZone.default` stay in `Foundation/Date`, and
  `NSTimeZone.init(name:)`, `NSTimeZone.name`, `NSTimeZone.secondsFromGMT(for:)` stay in
  `Foundation/DateComponents`, where their compile probes are. Their behavior is asked here too
  (probes of this area may use them).
- The bridge's members and the two protocols with a leading underscore are not public: no probe
  names them (PROMPT.md §2.3a), and their eight entries name no compile probe. The bridge is
  observed through `as`, `as?`, `as!` and `AnyHashable` only.
- Out: `TimeZone.SystemTimeZoneDidChangeMessage` (an area of its own with the other notification
  messages) and `NSNotification.Name.NSSystemTimeZoneDidChange` (Foundation/NotificationCenter);
  the conformances `Copyable`, `Escapable`, `SendableMetatype`, which no declaration states.
- `NSTimeZone.init(name:data:)` is a designated initializer in [NTZ.*]; Nashi declares it
  `convenience` because the class body is in another file (see "On the target").

## Documented behavior

### `TimeZone` [TZ], [TZ.*]

- D1. A value describing the standard-time rules of one geopolitical region. Available from
  iOS 8.0; `gmt` from iOS 16.0. Nothing in the area is deprecated.
- D2. `init(identifier:)` gives the zone of an identifier such as `America/Los_Angeles`, and nil
  for an identifier the system does not know.
- D3. `init(abbreviation:)` looks the abbreviation up in `abbreviationDictionary` and makes the
  zone of the identifier found; nil when the abbreviation is not there. Abbreviations are not
  standardized (`EST` means a US and an Australian zone), so the page discourages them except for
  unique ones like `GMT`.
- D4. `init(secondsFromGMT:)` gives a zone of a constant offset, never in daylight saving time;
  nil when no valid zone can be made from the number. Its identifier and abbreviation do not
  follow the POSIX "minutes west" sign convention.
- D5. `current` is the zone the system uses now. `autoupdatingCurrent` follows the user's
  setting as it changes, until it is mutated; it compares equal only to itself.
- D6. `knownTimeZoneIdentifiers` lists the identifiers of every zone the system knows.
  `abbreviationDictionary` maps abbreviations to identifiers and is settable.
  `timeZoneDataVersion` names the version of the zone data.
- D7. `identifier` is the zone's region identifier.
- D8. `abbreviation(for:)` gives the abbreviation at a date, which may change with the date (the
  US Eastern zone is `EDT` in summer and `EST` otherwise). `secondsFromGMT(for:)` gives the offset
  in seconds at a date. Both default to the current date, as do `isDaylightSavingTime(for:)`
  (whether daylight saving time is in effect) and `daylightSavingTimeOffset(for:)` (its offset as
  a `TimeInterval`).
- D9. `nextDaylightSavingTimeTransition(after:)` gives the next transition after the date; it
  may be a change of the standard offset, and is nil when the zone does not observe daylight
  saving time as of that date. The property form asks the same after the current instant.
- D10. `localizedName(for:locale:)` names the zone for a locale in one of the six styles.
- D11. `NameStyle` is an alias of `NSTimeZone.NameStyle`.
- D12. Conformances: `Equatable`, `Hashable`, `Encodable`, `Decodable`, the two string protocols,
  `CustomReflectable`, `Sendable`, `ReferenceConvertible` (reference type `NSTimeZone`).

### `NSTimeZone` [NTZ], [NTZ.*], [NS]

- D13. The reference counterpart of `TimeZone`; in Swift it bridges to `TimeZone`. Subclass of
  `NSObject`; conforms to `NSCopying`, `NSCoding`, `NSSecureCoding`, `Hashable`, `Equatable`,
  `CVarArg`, `NSObjectProtocol`, `Sendable` and the two string protocols. Available from iOS 2.0.
- D14. The words "name" in this class mean the identifier (`America/Los_Angeles`), not a display
  name.
- D15. `system` is the system's zone, cached at first access until `resetSystemTimeZone()`
  clears the cache; GMT when it cannot be determined. A value read before a reset does not
  change. `local` always reflects the system's zone (since iOS 11; before, it followed
  `default`). `default` is the app's zone: the system's unless set; setting it replaces what was
  set before; a value read before a set does not change.
- D16. `init(name:)` makes the zone of a known identifier (through `init(name:data:)`);
  `init(name:data:)` ignores its data and should not be used. `init(abbreviation:)` resolves the
  abbreviation through the dictionary, nil when absent. `init(forSecondsFromGMT:)` (not
  failable) makes a constant-offset zone named GMT plus or minus hours and minutes, never in
  daylight saving time.
- D17. `knownTimeZoneNames`, `abbreviationDictionary` (several zones may share an abbreviation:
  the dictionary picks one), `timeZoneDataVersion`: as for `TimeZone`.
  `abbreviationDictionary` and `timeZoneDataVersion` are available from iOS 4.0.
- D18. `abbreviation`, `secondsFromGMT`, `isDaylightSavingTime`, `daylightSavingTimeOffset`,
  `nextDaylightSavingTimeTransition` are the date-taking members at the current instant.
- D19. `data` is the zone's data, to be treated as opaque.
- D20. `isEqual(to:)` is true when the other zone has the same name and data.
- D21. `description` contains the name, abbreviation, offset and whether daylight saving time is
  in effect now.
- D22. `NameStyle`: `standard` (example "Central Standard Time"), `shortStandard` ("CST"),
  `daylightSaving` ("Central Daylight Time"), `shortDaylightSaving` ("CDT"), `generic`
  ("Central Time"), `shortGeneric` ("CT"). An `Int`-backed enumeration, `Equatable`,
  `Hashable`, `RawRepresentable`, `Sendable`, `BitwiseCopyable`. Raw values are not on the pages.

## From Apple's official OSS [OSS]

[OSS] is the source Nashi runs; the golden decides where the simulator differs (ADR-0099: the
vendored type is corrected to the goldens).

- O1. `init(identifier:)`: `GMT` gives the zero-offset zone. A name of the GMT form (O3) gives a
  fixed-offset zone whose identifier is the canonical `GMT±hhmm`. Otherwise ICU must know the
  identifier (canonical lookup); the identifier kept is the one given. The empty string gives nil.
- O2. `init(secondsFromGMT:)`: 0 gives the GMT zone; otherwise a fixed zone if the offset is
  within ±18 hours inclusive, else nil. The identifier is `GMT`, or `GMT±hhmm` with the offset
  rounded to the nearest minute (30 seconds added to the magnitude before truncating); the
  offset itself is kept unrounded. Abbreviation: `GMT` when the rounded offset is zero, else
  `GMT+h`, `GMT+hh`, or `GMT+h:mm` / `GMT+hh:mm` when there are minutes (no leading zero on the
  hour). Daylight saving: never; next transition nil; `localizedName` nil.
- O3. The GMT form: a name of 3 to 9 characters starting `GMT` or `UTC`; exactly `GMT`/`UTC`
  means 0; then a sign, one or two hour digits (at most 18) optionally followed by `:` or `.`,
  then two minute digits whose first is 0-5 (lengths 5, 6, 8, 9 are the accepted shapes); 18
  hours allow no minutes.
- O4. `init(abbreviation:)`: the dictionary first, then the GMT form (O3) converted to its
  canonical `GMT±hhmm` identifier.
- O5. The default abbreviation dictionary has 51 entries (`ADT` to `WIT`; `GMT` maps to `GMT`,
  `UTC` to `UTC`). The setter replaces the dictionary for the process.
- O6. `current` is found once and cached: the environment variable `TZ` (first as an
  abbreviation, then as an identifier), else the system's zone link, else GMT. On Apple
  platforms the framework build reads the system setting instead.
- O7. `==`: the same storage, or both autoupdating, is equal; an autoupdating zone is unequal to
  any other; otherwise the identifiers are compared (and data, when both carry it). The
  autoupdating zone hashes to a constant.
- O8. `description` and `debugDescription` are the same string: `gmt offset <n>` for a GMT-form
  zone, `autoupdating <identifier>` for the autoupdating zone. The mirror is a struct with
  children labeled `identifier`, `tz`, `abbreviation`, `secondsFromGMT`, `isDaylightSavingTime`.
- O9. `Codable`: keyed, `CodingKeys` `identifier` and `autoupdating` (Int-backed). Encoding
  writes `identifier`; an autoupdating zone also writes `autoupdating: true`. Decoding gives
  `autoupdatingCurrent` when `autoupdating` is present and true; else decodes `identifier` and
  throws `DecodingError.dataCorrupted` when `init(identifier:)` gives nil.
- O10. ICU zones: `abbreviation(for:)` is ICU's short (specific) name for the current locale,
  daylight or standard by whether the daylight offset at the date is nonzero;
  `isDaylightSavingTime` is "daylight offset is nonzero"; next transition is ICU's next
  transition, nil past the end of the valid calendar range. `localizedName` maps the six styles
  to ICU display names (short or long, generic or specific, daylight or standard) for the given
  locale, the root locale when nil.
- O11. `knownTimeZoneIdentifiers` is ICU's list without a fixed set of legacy and alias names
  (`ACT`, `AET`, `America/Buenos_Aires`, `Asia/Kolkata`, `Asia/Saigon`, and others).
- O12. On Apple platforms, `NSTimeZone`'s factory methods return a private subclass that wraps
  a `TimeZone`; the autoupdating zone is archived as a replacement object of a separate class;
  `name` is the identifier; `data` is read from the system zone file of that name and cached;
  `TimeZone.NameStyle` is the alias of `NSTimeZone.NameStyle`. The bridge wraps and unwraps
  that subclass; a custom subclass of `NSTimeZone` is adopted by reference.

## Questions for the oracle

Instants are given in UTC with their seconds since the reference date (`Date(timeIntervalSinceReferenceDate:)`):
J = 2025-01-15T12:00Z (758635200), S = 2025-06-15T12:00Z (771681600). Locales are always passed
explicitly; no probe depends on the default locale (PROMPT.md §7.1). The oracle's environment is
`oracle/ORACLE_ENV.json`: time zone `UTC`, locale `en_US_POSIX`.

### Making zones

- U1. `TimeZone(identifier:)?.identifier` (nil recorded as nil) for: `America/New_York`,
  `Asia/Tokyo`, `Asia/Calcutta`, `Asia/Kolkata`, `US/Eastern`, `Etc/UTC`, `Etc/GMT+5`, `UTC`,
  `GMT`, `Z`, `""`, ` Asia/Tokyo`, `Asia/Tokyo `, `America/Argentina/Buenos_Aires`,
  `America/Buenos_Aires`, `EST`, `EST5EDT`, `CST6CDT`, `Mars/Olympus`, `Europe/Kiev`,
  `Europe/Kyiv`. Settles: whether aliases are kept as given or canonicalized (O1 predicts kept).
- U2. The GMT form (O3): identifier, `secondsFromGMT(for: J)` for `GMT+8`, `GMT+08`, `GMT+0800`,
  `GMT+08:00`, `GMT+8:30`, `GMT+8.30`, `GMT-0`, `GMT+0`, `GMT+00:00`, `UTC+5`, `UTC-0330`,
  `GMT+18`, `GMT+1800`, `GMT+1801`, `GMT+19`, `GMT+0860`, `GMT+`, `GMT8`, `GMT+123`,
  `GMT+08:0`, `gmt+8`. Nil or a zone for each; O3 predicts which.
- U3. `TimeZone(secondsFromGMT:)`: identifier, `secondsFromGMT(for: J)`, `abbreviation(for: J)`
  for 0, 1, 29, 30, 59, 60, 90, 3599, 3600, 3630, 19800, -12600, 45900, 64799, 64800, 64801,
  -64800, -64801, `Int.max`, `Int.min`. Settles nil boundaries and minute rounding (O2 predicts
  the offset kept unrounded, the name rounded).
- U4. `TimeZone(abbreviation:)?.identifier` for every key of `TimeZone.abbreviationDictionary`
  (recorded whole with U14) and for `GMT+9`, `UTC+0530`, `gmt`, `pst`, `ZZZ`, `""`, `GMT`,
  `UTC`. Settles the GMT-form fallback of O4.
- U5. `NSTimeZone(name:)`, `NSTimeZone(name:data:)` (with nil and with 3 bytes of data),
  `NSTimeZone(abbreviation:)`, `NSTimeZone(forSecondsFromGMT:)` with the inputs of U1, U4 and U3
  (U3 only within ±64800): nil or `name`, and `secondsFromGMT(for: J)`. Settles whether the class
  answers like the struct, and whether `init(name:data:)` really ignores its data
  (`isEqual(to:)` and `==` with `init(name:)`'s zone).

### Reading zones

- U6. For `America/New_York`, `Europe/London`, `Australia/Sydney`, `Asia/Tokyo`, `Asia/Kolkata`,
  `Pacific/Chatham`, `America/St_Johns`, `Australia/Lord_Howe` (half-hour DST), `Antarctica/Troll`
  (two-hour DST), `Europe/Dublin` (negative DST in the zone data), `Africa/Casablanca`, at J and
  at S: `secondsFromGMT(for:)`, `isDaylightSavingTime(for:)`, `daylightSavingTimeOffset(for:)`,
  and `abbreviation(for:)`. Abbreviations depend on the current locale per O10; the oracle runs
  en_US_POSIX; record them and the probe's note of that dependency.
- U7. Around the 2025 US transitions of `America/New_York`: `secondsFromGMT`, `isDaylightSavingTime`
  and `abbreviation` at 763196399, 763196400 (2025-03-09T06:59:59Z, 07:00Z), 783755999,
  783756000 (2025-11-02T05:59:59Z, 06:00Z). Settles which side of the instant the change
  takes effect.
- U8. `nextDaylightSavingTimeTransition(after:)` (as seconds since the reference date, or nil):
  `America/New_York` after J, after 763196399, after 763196400 exactly, after 783756000;
  `Australia/Sydney` after J; `Asia/Tokyo` after J; `Asia/Kolkata` after J; `GMT`, `UTC` and
  `TimeZone(secondsFromGMT: 3600)` after J; `Europe/Moscow` after `2011-01-01T00:00Z`
  (the last offset change of 2011 and later: settles whether a zone with no daylight saving
  answers an offset change, D9); every zone of U6 after
  `2100-01-01T00:00Z` (3124137600) and after `1900-01-01T00:00Z` (-3187296000). Settles strictness
  ("after" exclusive or not) and the far-future limit of O10.
- U9. The property forms (`nextDaylightSavingTimeTransition`, `NSTimeZone.abbreviation`,
  `secondsFromGMT`, `isDaylightSavingTime`, `daylightSavingTimeOffset`) and the default argument
  of the `TimeZone` methods: recorded only as relations to the date-taking forms called with a
  `Date()` read just before (equal, or the next transition later than now), for
  `America/New_York`, `Asia/Tokyo`, `GMT+0100`. Values that depend on the clock are not recorded.
- U10. `localizedName(for:locale:)` for every style: `America/New_York`, `Europe/London`,
  `Asia/Tokyo`, `Asia/Kolkata`, `Australia/Lord_Howe`, `GMT`, `UTC`, `GMT+0530` (both via
  identifier and via `secondsFromGMT: 19800`), with locales `en_US`, `en_GB`, `ja_JP`, `fr_FR`,
  `de_DE`, `ar_EG`, `en_US_POSIX`, `root` (`Locale(identifier: "")`) and nil. Record the strings
  or nil (O2 predicts nil for GMT-form zones). The display names have no generating rule (R68): for
  `en_US` the six styles of every identifier of `knownTimeZoneIdentifiers` are a domain to record
  whole.
- U11. `NSTimeZone.localizedName(_:locale:)` with the inputs of U10 for `en_US` and nil: equal
  to the struct's answer or not.

### Lists and versions

- U12. `TimeZone.knownTimeZoneIdentifiers` recorded whole, in the order given (the list is data,
  R68), its count, and whether it contains `UTC`, `GMT`, `Asia/Calcutta`, `Asia/Kolkata`,
  `Europe/Kiev`, `Europe/Kyiv`, `US/Eastern`. `NSTimeZone.knownTimeZoneNames` equal to it or not.
- U13. `secondsFromGMT(for:)` at J and S and `abbreviation(for:)` at J and S of every identifier
  of U12 (data, R68; abbreviations with the locale note of U6).
- U14. `TimeZone.abbreviationDictionary` recorded whole (R68), and
  `NSTimeZone.abbreviationDictionary` equal to it or not.
- U15. Setting `TimeZone.abbreviationDictionary` to `["QQQ": "Asia/Tokyo"]`: afterwards the
  dictionary read back, `TimeZone(abbreviation: "QQQ")`, `TimeZone(abbreviation: "PST")`,
  `NSTimeZone.abbreviationDictionary`, and `NSTimeZone(abbreviation: "QQQ")`; the probe restores
  the saved dictionary. Settles whether the setter replaces, merges, or is ignored, and whether
  the two types share it.
- U16. `TimeZone.timeZoneDataVersion` and `NSTimeZone.timeZoneDataVersion`: the string, and
  whether the two are equal.

### Current, autoupdating, system, local

- U17. Under the pinned zone (`UTC`): `TimeZone.current.identifier`,
  `TimeZone.autoupdatingCurrent.identifier`, `NSTimeZone.system.identifier`,
  `NSTimeZone.local.identifier`, `NSTimeZone.default.identifier` (default not set by the probe),
  and `secondsFromGMT(for: J)` of each. Settles whether the pinned zone reads as `UTC`, `GMT`, or
  `Etc/UTC`.
- U18. Equality: `current == current`, `autoupdatingCurrent == autoupdatingCurrent`,
  `current == autoupdatingCurrent`, `autoupdatingCurrent == TimeZone(identifier:
  current.identifier)`, `NSTimeZone.local == TimeZone.autoupdatingCurrent`,
  `NSTimeZone.system == TimeZone.current`; and `hashValue` equality of each equal pair.
- U19. After `NSTimeZone.default = Asia/Tokyo` (restored after): `NSTimeZone.local`,
  `NSTimeZone.system`, `TimeZone.autoupdatingCurrent` identifiers (D15 says `local` follows the
  system, not the default).
- U20. `NSTimeZone.resetSystemTimeZone()` then `NSTimeZone.system.identifier` and
  `TimeZone.current.identifier` (unchanged under a fixed simulator setting); a `system` value
  read before the reset compared with `==` to the one after.

### Equality, hashing, text

- U21. `==` and hash equality between: `GMT` and `UTC` identifiers, `GMT` and
  `secondsFromGMT: 0`, `GMT` and `.gmt`, `GMT+0100` and `secondsFromGMT: 3600`, `GMT+0100` and
  `secondsFromGMT: 3601`, `Asia/Calcutta` and `Asia/Kolkata`, `US/Eastern` and
  `America/New_York`, `PST` and `America/Los_Angeles`. O7 predicts identifier comparison.
- U22. `description`, `debugDescription`, `String(describing:)`, `String(reflecting:)` and
  `"\(tz)"` of: `Asia/Tokyo`, `America/New_York`, `GMT`, `UTC`, `.gmt`, `secondsFromGMT: 0`,
  `secondsFromGMT: -18000`, `secondsFromGMT: 3601`, `GMT+0530` via identifier,
  `autoupdatingCurrent`, `current`, `PST`.
- U23. `Mirror(reflecting:)` of `Asia/Tokyo` and of `secondsFromGMT: 3600`: display style, child
  count and labels, and the values of the children other than `tz` (whose value is a private
  type and is not recorded). `dump` is not recorded (it prints the private child).
- U24. `NSTimeZone.description` and `debugDescription` of `NSTimeZone(name: "Asia/Tokyo")`,
  `NSTimeZone(forSecondsFromGMT: 3600)`, `NSTimeZone(name: "GMT")`: the strings. D21 puts the
  daylight-saving state at the current instant into the text; these zones observe none, so the
  strings do not depend on the clock.
- U25. `NSTimeZone.isEqual(to:)`, `isEqual(_:)`, `==` and `hash` equality: `init(name:
  "Asia/Tokyo")` against itself, a second instance, `init(name: "Japan")`, and
  `TimeZone(identifier: "Asia/Tokyo")`; `NSTimeZone(forSecondsFromGMT: 0)` against
  `init(name: "GMT")` and `init(name: "UTC")`.
- U26. `NSTimeZone.data`: `count` for `Asia/Tokyo`, `GMT`, `UTC`, `forSecondsFromGMT: 3600`,
  and whether the first four bytes are `TZif`. Not the bytes themselves.
- U27. `NameStyle`: `rawValue` of each of the six cases; `init(rawValue:)` for -1 to 7 (nil or
  a case); `TimeZone.NameStyle.self == NSTimeZone.NameStyle.self`.
- U28. `copy()` of an `NSTimeZone`: same `name`, `isEqual`, and identity (`===`) with the
  receiver.

### Coding

- U29. `JSONEncoder` with `.sortedKeys` of `Asia/Tokyo`, `GMT`, `secondsFromGMT: 3600`,
  `autoupdatingCurrent`, `current`: the JSON text. Settles whether iOS writes the `autoupdating`
  key (O9 notes that it was added in a later swift-foundation).
- U30. `JSONDecoder` into `TimeZone` of: `{"identifier":"Asia/Tokyo"}`,
  `{"identifier":"GMT+8"}`, `{"identifier":"Nowhere/City"}`, `{"identifier":""}`, `{}`,
  `{"autoupdating":true}`, `{"identifier":"Asia/Tokyo","autoupdating":true}`,
  `{"identifier":"Asia/Tokyo","autoupdating":false}`, `{"identifier":5}`: identifier and
  `== autoupdatingCurrent`, or the `DecodingError` case and its `codingPath` keys.
- U31. `PropertyListEncoder` (XML) of `Asia/Tokyo` and of `autoupdatingCurrent`: the text.
- U32. `NSKeyedArchiver` with secure coding of `NSTimeZone(name: "Asia/Tokyo")`,
  `NSTimeZone(forSecondsFromGMT: -3600)`, `NSTimeZone.local`, `NSTimeZone.system`, and of
  `TimeZone.autoupdatingCurrent as NSTimeZone`, as XML (the archive's `$objects`, class names and
  keys; for a named zone the `NS.data` bytes are the system zone file and are recorded only as a
  length); and the unarchived `name` and whether it equals `autoupdatingCurrent`.
- U33. `NSTimeZone.supportsSecureCoding` and the class `NSTimeZone` decoding an archive whose
  `NS.name` is `Nowhere/City`: nil, or an error from `unarchivedObject(ofClass:from:)` (the
  error's domain and code).

### Bridge

- U34. `TimeZone(identifier: "Asia/Tokyo")! as NSTimeZone`: `name`, `secondsFromGMT(for: J)`,
  `isKind(of: NSTimeZone.self)`; back with `as TimeZone`: `==` the original.
  `NSTimeZone(name: "Asia/Tokyo")! as TimeZone`: identifier. `(x as Any) as? NSTimeZone` and
  `as? TimeZone` for both kinds: nil or not.
- U35. `AnyHashable(TimeZone(identifier: "Asia/Tokyo")!) == AnyHashable(NSTimeZone(name:
  "Asia/Tokyo")!)` and the hashes of the two; a `Set<AnyHashable>` holding both: its count.
- U36. Bridging `autoupdatingCurrent` to `NSTimeZone` and back: `==` `autoupdatingCurrent`.
  `NSTimeZone.local as TimeZone == TimeZone.autoupdatingCurrent`.
- U40. `NSTimeZone(forSecondsFromGMT:)` with `Int.min` and, as its neighbour, `Int.min + 1`:
  a zero reference bit pattern as for the U37 inputs, a zone (its name and offset at J), or, for
  `Int.min`, the end of the process as for the value initializer (`nstz_seconds_int_min`,
  `nstz_seconds_int_min_neighbor`).
- U41. `NSTimeZone(forSecondsFromGMT: 3600)` through a subclass of `NSTimeZone` that adds no
  member and inherits the initializer: whether the object's dynamic type is the subclass,
  `NSTimeZone` itself, a further subclass of the caller's class, or the class that the same call
  on `NSTimeZone` makes (`nstz_seconds_subclass_type`). [NTZ.*] does not say; O12 describes only
  the calls on `NSTimeZone`.
- U42. The text after `time zone:` in the `description` of a Gregorian `Calendar`
  (locale `en_US_POSIX`) assigned `TimeZone(secondsFromGMT: 0)`, `.gmt`, the zones of the
  identifiers `GMT`, `UTC` and `GMT+0`, and `TimeZone(abbreviation: "GMT")`, with the
  identifier and own description of the zone read back. Settles whether the calendar prints
  `GMT` or the zone's description (`GMT (0)`), and whether that depends on the initializer
  (`calendar_description_zero_offset_zones`).
- U43. A secure keyed archive of `Asia/Tokyo` whose `NS.data` refers to the name string instead
  of data: the decoded name and offset at J, nil, or the error's domain and code. Settles whether
  a present `NS.data` of the wrong type is rejected or ignored
  (`unarchive_known_name_data_string`).
- U44. The `description` of `DateComponents` given each U42 calendar (year 2024), without a time
  zone of its own and with the same zone as its own. Settles whether the calendar field prints the
  zone identifier or the zone's description, whether that depends on the initializer, and whether
  an explicit DateComponents zone changes it
  (`datecomponents_description_zero_offset_calendar`).
- U45. `localizedName(for:locale:)` for every style, with `en_GB`, `fr_FR`, `ja_JP` and nil, of
  `Antarctica/Troll`, `Europe/Dublin`, `Europe/Guernsey`, `Europe/Isle_of_Man`, `Europe/Jersey`,
  `Europe/London`, `Europe/Belfast`, `Eire` and `GB` (nil zone recorded as not known). Settles
  which of the zones that can be in Greenwich Mean Time give a short name in the standard style
  (`names_greenwich_standard_zones`).
- U46. Whether a `switch` over `NameStyle` that lists the six cases builds without a default, and
  with only `@unknown default` (`compile_switch_NameStyle_without_default`,
  `compile_switch_NameStyle_unknown_default`). Without any further case it does not build: the
  oracle run `001797206387634-0d2cfd6b` rejected it with the error that the switch covers the
  known cases but the enumeration may have additional unknown values, and a note to handle them
  with `@unknown default`. A probe that does not build records nothing, so
  `compile_switch_NameStyle_without_default` now ends the six cases with `@unknown case _`,
  which has no `default` keyword.
- U47. `localizedName(for:locale:)` for every style, with `es_ES`, `de_DE`, `ar_EG` and
  `en_US_POSIX`, of the nine U45 zones. Settles, for each zone and locale, whether the standard
  and short standard names are an abbreviation, a localized Greenwich Mean Time name or an
  offset form, and whether the London answer holds for the other zones
  (`names_greenwich_zones_more_locales`).
- U48. `localizedName(for:locale:)` for every style, with the U45 and U47 locales, of the
  accepted alias `GB-Eire` and of `Europe/London` (nil zone recorded as not known). Settles
  whether the alias has the London names, standard and short standard included
  (`names_greenwich_alias_gb_eire`).
- U49. The six styles of every identifier of `knownTimeZoneIdentifiers` in `en_US_POSIX` and
  `en_CA`, split like the `en_US` domain of U10. Compared with the `names_en_us_` goldens,
  settles where the names in these two locales differ from US English, among them
  `Africa/Addis_Ababa` in the short generic style (the seven `names_en_us_posix_` and the
  seven `names_en_ca_` probes).

## Not probed

- C2. `NSTimeZone(name:)` and `init(name:data:)` with nil: [NTZ.*] says an invalid-argument
  exception is raised, but nil is not expressible from Swift, whose parameter is a `String`.
- C3. `abbreviation(for:)`, `localizedName` and the abbreviations of U6 and U13 under a default
  locale other than the oracle's: no public API sets the default locale; not probed.
- C4. Behavior after the system zone changes while the process runs (`autoupdatingCurrent`
  following it, the cached `system`, the change notification): the oracle cannot change the
  simulator's zone during a probe.
- C5. The stored representation when switching between equal zero-offset zones
  outside the pinned-default setup: assign the GMT identifier to a calendar
  already set to the UTC identifier and repeat in the opposite direction, then
  read `calendar.timeZone.description` after each assignment.
- C6. Display names outside the complete known-identifier sets for US English,
  US English (POSIX), and Canadian English use ICU where no other observation
  distinguishes the behavior. A full six-style sweep in `en_AU` would test that
  fallback, including `Pacific/Honolulu` and `Africa/Casablanca`, for which US
  English differs from the target's ICU data.

## Ended the process

Source: the oracle run `001797200144790-1988b3ed` of this area. One public probe ended the oracle
host's process and has no golden; it is discarded (R64 of `.claude/agents/nashi-probe-author.md`).

- Call: the initializer `TimeZone(secondsFromGMT:)`.
- Receiver: none (an initializer of the value type); no state was set up before the call.
- Input: `Int.min`.
- Precondition: the argument is the one `Int` whose magnitude is not representable as an `Int`.
  That this is the cause is an inference from the neighbouring answers, not an observation: nil
  comes back for `-64801` (golden `Foundation/TimeZone/init_seconds_limits`) and for `Int.max`
  (golden `Foundation/TimeZone/init_seconds_int_max`).
- Bounding probes: `init_seconds_int_min_neighbor` records nil for `Int.min + 1`.
  The other bounds are recorded in `init_seconds_limits` and `init_seconds_int_max`.

## Oracle answers

Only what the cited goldens record (R70); everything else is open above.

- A1. `TimeZone(secondsFromGMT: 3600)` has identifier `GMT+0100`, description `GMT (3600)` and
  offset 3600; `-7200` gives `GMT-0200`, `GMT (-7200)`, -7200. `TimeZone(identifier: "GMT+8")`
  has identifier and description `GMT+0800` and offset 28800; `GMT-0330` has identifier and
  description `GMT-0330` and offset -12600 (golden
  `Foundation/Calendar/description_nonzero_gmt_offset_timeZone`). So the description differs
  from O8 for zones made by offset, and from O8's GMT form for zones made by identifier.
- A2. `TimeZone(identifier: "UTC")` has identifier `GMT` and description `GMT`; `GMT` has
  identifier `GMT` (golden `Foundation/Calendar/description_utc_timeZone_text`).
- A3. `TimeZone(secondsFromGMT: 19800)` answers 19800 from `secondsFromGMT(for:)` (golden
  `Foundation/Calendar/timeZone_fixed_offset`).
- A4. Identifiers: `asia/tokyo`, `ASIA/TOKYO`, `utc`, `gmt` give nil; `PST` gives `PST`; `JST`
  gives `JST`; `GMT+9` and `GMT+0900` give `GMT+0900`. `TimeZone(abbreviation:)` maps `PST` to
  `America/Los_Angeles`, `JST` to `Asia/Tokyo`, and `ZZZ` to nil (golden
  `Foundation/DateComponents/timezone_case_and_abbreviation_names`).
- A5. Setting `NSTimeZone.default` to a zone of offset -36000 reads back an equal zone with
  that offset (golden `Foundation/Date/nstimezone_default_fixed_offset`); setting it does not
  change `TimeZone.current` (golden `Foundation/Date/nstimezone_default_followed_by_time_zone_current`).
- A6. A `DateFormatter`'s default zone has the identifier of `TimeZone.current` (golden
  `Foundation/DateFormatter/timeZone_default_is_current`).
- A7. Archived inside `NSDateComponents` with secure coding, a zone of offset 19800 is an object
  of class `NSTimeZone` (class chain `NSTimeZone`, `NSObject`) with the keys `NS.name`
  (`GMT+0530`) and `NS.data` (empty data) (golden
  `Foundation/DateComponents/archive_xml_fixed_offset_zone`). `autoupdatingCurrent` is an object
  of class `NSLocalTimeZone` with no keys (golden
  `Foundation/DateComponents/archive_xml_autoupdating_zone`), and comes back with the identifier
  of `TimeZone.current` (golden `Foundation/DateComponents/archive_round_trip_autoupdating_zone`).
- A8. `NSTimeZone(name: "Asia/Tokyo")` archived as a root object reads back, with and without
  secure coding, as `Asia/Tokyo` with offset 32400 at 1970-01-01 (golden
  `Foundation/DateComponents/archive_standalone_timezone_root`).

- U1–U5. The identifier preserves the supplied region alias, including `US/Eastern`;
  `UTC` and the zero GMT forms become `GMT`. Whitespace and unknown identifiers fail.
  `GMT+8.30` becomes `GMT+0830`, and `GMT+1801` fails. The seconds initializer
  retains its exact offset, rounds the identifier and abbreviation to minutes, and
  accepts ±64800 inclusively. The abbreviation initializer has the GMT-form fallback.
  This extends D3: `GMT+9` and `UTC+0530` resolve to `GMT+0900` and `GMT+0530`
  (`init_abbreviation_gmt_forms`).
  The reference initializer ignores supplied data. See `init_identifier_aliases`,
  `init_identifier_unknown_names`, `gmt_form_zero`, `gmt_form_minutes`, `gmt_form_limits`,
  `init_seconds_rounding`, `init_seconds_limits`, `init_abbreviation_gmt_forms`,
  and `nstz_name_data_ignored`.
- U6–U9 and U13. The dated probes record offsets and abbreviations for the entire known
  identifier list in `every_zone_africa_america`, `every_zone_antarctica_to_asia`, and
  `every_zone_from_australia`. New York changes offset and daylight status at the
  transition instant itself, and a search from that instant returns a later transition
  (`transition_edge_spring`, `transition_edge_autumn`, `next_transition_new_york`).
  The search includes standard-offset transitions (`next_transition_offset_change`).
  The search from 2100-01-01 returns transitions for New York, London and Sydney,
  and nil for Tokyo, Kolkata and Casablanca (`next_transition_far_future`).
  For New York, Tokyo and GMT+0100, all recorded default-date value queries and
  reference properties match their explicit-date forms (`default_date_arguments`,
  `nstz_property_forms`). The value's next-transition property matches the method
  for all three zones, and the recorded New York transition is later than the
  call time (`property_next_transition`).
- U10–U12. `known_identifiers_whole` records 443 identifiers in order. The seven
  `names_en_us_` goldens record all six styles for every identifier. Fixed offsets have
  localized names, contrary to the expectation from O2. For an explicit US English locale,
  the value initialized with `GMT` gives “Greenwich Mean Time” for the long daylight
  style and the value initialized with `UTC` gives “GMT” (`names_zero_and_offset_zones`).
  The reference uses the latter result for both names (`nstz_names_zero_zones`).
  With nil locale the named zones use root-style names (`names_root_and_nil_locale`,
  `nstz_names_nil_locale`). The reference and value identifier lists agree
  (`nstz_known_names_match`). The list excludes `US/Eastern` and `Asia/Kolkata`
  (`known_identifiers_membership`), even though the identifier initializer accepts both
  (`init_identifier_aliases`). This limits the coverage described by D6.
- U14–U16. The abbreviation dictionary has 51 default entries. Assignment replaces it
  and both types share the replacement (`abbreviation_dictionary_whole`,
  `abbreviation_dictionary_set`, `abbreviation_dictionary_set_through_class`). The data
  version has four digits followed by a letter and agrees between the types
  (`data_version_shape`, `data_version_class_match`).
- U17–U20. The pinned zone reads as `GMT` throughout. The autoupdating value compares
  equal to itself and unequal to the current snapshot. Setting the application default
  leaves local and system unchanged. A reset under the pinned zone leaves the current
  and system values equal to their old snapshots (`current_identifiers_pinned_zone`,
  `current_equality_with_autoupdating`, `default_set_leaves_local_and_system`,
  `reset_system_zone`).
- U21–U28. Equality and hashing use the identifier for fixed and named values.
  Different aliases compare unequal; offsets with the same rounded identifier compare
  equal (`equality_alias_zones`, `equality_zero_and_offset_zones`). In addition to A1,
  the value initialized with `GMT` and the static `gmt` describe themselves as
  `GMT (0)`, while the pinned current zone describes itself as `GMT`
  (`text_zero_zones`, `text_current_zones`). The DateComponents description prints
  `time zone: GMT` for its nested calendar and `timeZone: GMT (0)` for its own
  zone (`Foundation/DateComponents/description_calendar_and_time_zone`). The
  recorded mirrors have the five fields of O8 (`mirror_named_zone`, `mirror_offset_zone`, `mirror_autoupdating_zone`).
  The reference descriptions of the fixed and named standard zones include the
  identifier, parenthesized abbreviation and offset (`nstz_description_zones`).
  Reference equality accepts a matching Swift value (`nstz_is_equal_value_argument`).
  Named zone data starts with TZif and the nonzero fixed offset data is empty
  (`nstz_data_header`, `nstz_data_zero_zones`, `nstz_data_offset_zone`).
  The six raw style values are 0 through 5 in D22 order (`name_style_raw_values`).
  Raw values -1, 6 and 7 are preserved by the initializer (`name_style_init_raw_value`).
  Copying an immutable named zone returns the same instance (`nstz_copy_named`).
- U29–U36. The autoupdating value encodes the flag and identifier, and decodes with
  the flag alone. Invalid identifiers throw data corruption at the current coding
  path (`json_encode_current_zones`, `json_decode_autoupdating`, `json_decode_unknown`).
  The local and bridged autoupdating references archive as the fieldless
  `NSLocalTimeZone`. An unknown archived name yields Cocoa error 4865
  (`archive_local_zone`, `archive_bridged_autoupdating_zone`, `unarchive_unknown_name`).
  The bridge preserves the autoupdating identity and gives the same AnyHashable
  representation as the Swift value (`bridge_autoupdating_round_trip`, `bridge_any_hashable`).
  Copying the pinned local zone gives a `GMT` zone that still compares equal to
  `autoupdatingCurrent` (`nstz_copy_of_local`). The pinned system zone archives as
  `NSTimeZone` with `NS.name` and `NS.data` and decodes as `GMT`, equal to the original
  snapshot and unequal to `autoupdatingCurrent` (`archive_system_zone`). Decoding an
  empty JSON object reports `keyNotFound` for `identifier` at the root. A numeric
  identifier reports `typeMismatch` at the `identifier` key (`json_decode_wrong_shape`).

- U37. The reference initializer preserves the exact offset for 64799, 64800 and -64800
  (`nstz_seconds_limits`). For 64801, -64801 and `Int.max`, the probes observed a zero
  reference bit pattern through the nonfailable Swift signature
  (`nstz_seconds_above_limit`, `nstz_seconds_below_limit`, `nstz_seconds_int_max`).
- U38. The reference description in daylight saving time adds ` (Daylight)` after the
  offset. The debug description matches (`nstz_description_daylight`).
- U39. A secure archive with `NS.name` set to `Asia/Tokyo` and no `NS.data` key decodes
  as `Asia/Tokyo` with an offset of 32400 seconds on January 15, 2025
  (`unarchive_known_name_data_omitted`).
- U40. The reference initializer returns a zero reference bit pattern for both `Int.min`
  and `Int.min + 1` (`nstz_seconds_int_min`, `nstz_seconds_int_min_neighbor`).
- U41. In `nstz_seconds_subclass_type`, initializing the subclass gives the same
  concrete type as the call on `NSTimeZone`. The result is neither `NSTimeZone` itself
  nor the caller's subclass or any of its descendants.

- U42. After changing a calendar from Tokyo to a zero-offset zone, the calendar
  prints the stored zone's description. The seconds, static GMT, GMT identifier
  and GMT abbreviation forms print `GMT (0)`. The UTC and GMT+0 identifier forms
  print `GMT`. All six stored identifiers are `GMT`
  (`calendar_description_zero_offset_zones`).
- U43. A secure archive of Tokyo with `NS.data` referring to the name string fails
  with `NSCocoaErrorDomain` code 4864 (`unarchive_known_name_data_string`).
- U44. After the change from Tokyo, the nested calendar prints `GMT (0)` for the
  seconds, static GMT, GMT identifier and GMT abbreviation forms. It prints `GMT`
  for the UTC and GMT+0 identifier forms. Giving DateComponents an explicit zone
  leaves the calendar field as recorded without the explicit zone and adds a
  `timeZone` field with the same zone text
  (`datecomponents_description_zero_offset_calendar`).

- U45. In `names_greenwich_standard_zones`, the standard and short standard names
  agree for London, Belfast, GB, Dublin, Eire, Guernsey, Isle of Man, and Jersey:
  `GMT` in British English, Japanese, and nil locale, and `UTC` in French.
  Troll gives the full localized Greenwich Mean Time name in British English,
  French, and Japanese, and gives `GMT` with nil locale. The US English Troll row
  in `names_en_us_antarctica_arctic_atlantic` also gives `Greenwich Mean Time`.
- U46. Both revised switches compile (`compile_switch_NameStyle_without_default`
  and `compile_switch_NameStyle_unknown_default`).
- U47. In Spanish (Spain), German (Germany), Arabic (Egypt), and US English
  (POSIX), the eight UK and Irish identifiers and aliases still use the short
  standard name in both standard styles. The recorded name is `غرينتش` in
  Arabic and `GMT` in the other three locales. Troll uses the full localized
  Greenwich Mean Time name in the standard style and the same short name as
  the other zones in the short standard style (`names_greenwich_zones_more_locales`).
- U48. `GB-Eire` is accepted and gives the same six names as `Europe/London`
  in all seven explicit locales and with nil locale (`names_greenwich_alias_gb_eire`).
- U49. All six style names for each of the 443 known identifiers agree between
  `en_US` and `en_US_POSIX`. Canadian English differs, for example using
  `Pacific Time (United States)` and `PT (United States)` for Los Angeles where
  both US locales use `Pacific Time` and `PT`. Addis Ababa uses `Ethiopia Time`
  for the short generic style in all three locales (`names_en_ca_america_first`,
  `names_en_us_america_first`, `names_en_us_posix_america_first`, and the
  corresponding `africa`, `america_second`, `antarctica_arctic_atlantic`, `asia`,
  `australia_europe`, and `remaining` partitions).

## On the target

- The vendored `TimeZone` uses the oracle's whole ordered identifier list and
  all six recorded names per identifier for the three locales in U49. ICU
  supplies offsets, the data version, and names outside those tables.
- `NSTimeZone` delegates date-based queries to its Swift value. Its opaque data comes
  from the target zoneinfo files, and its secure coding preserves the local-zone
  archive representation. Fixed-offset reference objects archive under the public
  `NSTimeZone` class name (`archive_offset_zone`).
- `NSTimeZone(forSecondsFromGMT:)` keeps the nonfailable Swift declaration. Its allocating
  entry point returns a zero reference for offsets outside ±64800 seconds, including
  `Int.min` (U37, U40). Valid offsets use the value initializer and allocate a concrete
  fixed-offset class shared by base and inherited calls (U41).
  `TimeZone(secondsFromGMT:)` has its own precondition for `Int.min` as recorded above.
- On the Nashi target, both `NameStyle` spellings refer to the same imported open
  enumeration. This preserves unrecognized integer values (U27) and allows a switch
  to handle future cases with an unknown catch-all (U46).
- Named-zone abbreviations select the short standard or daylight name from
  the date's daylight-saving state (O10). For the target's unlocalized current
  locale, they use the pinned oracle's US English (POSIX) names. The January and
  June abbreviations across the identifier list (U13) and the transition edges
  in `transition_edge_spring` and `transition_edge_autumn` agree with that choice.
  For standard display names supplied by ICU, the implementation uses the short
  form when the canonical zone's latest CLDR metazone is GMT and its ICU
  daylight saving adjustment is one hour.
  U45 and U47 record the distinction between the UK and Irish zones and Troll.
- Calendar descriptions use the stored time zone's description, including in
  DateComponents (U42, U44). On the target, assigning an equal zone to a Calendar
  leaves its stored representation in place. A probe that sets the process default zone
  restores it, so a later probe in a shared process does not start with that zone's
  representation. `archive_xml_autoupdating_zone` in the DateComponents area does so,
  and `description_calendar_and_time_zone` there runs under the default it started with.
