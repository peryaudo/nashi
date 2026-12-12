<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/JSONDecoder

Spec memo for the class `JSONDecoder` and its four nested strategy enumerations (PROMPT.md §7.6
step 2). Every statement is an own-words summary of the cited page; nothing is quoted.
"Unspecified" marks what the pages do not say; each such item names the public probes that ask
the oracle. Probe names are relative to `conformance/probes/Foundation/JSONDecoder/`.

The area was first written as a baseline area: this memo, the `api-docs` entries, the probes, and
their goldens, judged against the toolchain's Foundation. On the Nashi target the class is
swift-foundation's, with the changes to the vendored copy that "What Nashi declares" lists
(ADR-0091); Nashi's module declares none of the area. "Observed" states what the public
goldens recorded for the points where the target's decoder, the one of swift-foundation
(ADR-0041), differs from the oracle, and for the groups around them; an answer is given only
where a golden is named, and the simulator decides against any page (CLAUDE.md).

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time, 1.5 seconds apart. `J/` stands
for `https://developer.apple.com/documentation/foundation/jsondecoder/`.

| Tag | Page |
|---|---|
| [J] | https://developer.apple.com/documentation/foundation/jsondecoder |
| [init] | J/init() |
| [decode] | J/decode(_:from:) |
| [decP] | J/decode(_:from:configuration:)-22lge |
| [decV] | J/decode(_:from:configuration:)-xsq1 |
| [keyP] | J/keydecodingstrategy-swift.property |
| [keyE] | J/keydecodingstrategy-swift.enum |
| [keyDef] | J/keydecodingstrategy-swift.enum/usedefaultkeys |
| [keySnake] | J/keydecodingstrategy-swift.enum/convertfromsnakecase |
| [keyCus] | J/keydecodingstrategy-swift.enum/custom(_:) |
| [info] | J/userinfo |
| [J5] | J/allowsjson5 |
| [TLD] | J/assumestopleveldictionary |
| [dateP] | J/datedecodingstrategy-swift.property |
| [dateE] | J/datedecodingstrategy-swift.enum |
| [dateDef] | J/datedecodingstrategy-swift.enum/deferredtodate |
| [dateISO] | J/datedecodingstrategy-swift.enum/iso8601 |
| [dateFmt] | J/datedecodingstrategy-swift.enum/formatted(_:) |
| [dateCus] | J/datedecodingstrategy-swift.enum/custom(_:) |
| [dateMs] | J/datedecodingstrategy-swift.enum/millisecondssince1970 |
| [dateSec] | J/datedecodingstrategy-swift.enum/secondssince1970 |
| [dataP] | J/datadecodingstrategy-swift.property |
| [dataE] | J/datadecodingstrategy-swift.enum |
| [data64] | J/datadecodingstrategy-swift.enum/base64 |
| [dataCus] | J/datadecodingstrategy-swift.enum/custom(_:) |
| [dataDef] | J/datadecodingstrategy-swift.enum/deferredtodata |
| [floatP] | J/nonconformingfloatdecodingstrategy-swift.property |
| [floatE] | J/nonconformingfloatdecodingstrategy-swift.enum |
| [floatConv] | J/nonconformingfloatdecodingstrategy-swift.enum/convertfromstring(positiveinfinity:negativeinfinity:nan:) |
| [floatThrow] | J/nonconformingfloatdecodingstrategy-swift.enum/throw |
| [DE] | https://developer.apple.com/documentation/swift/decodingerror and its pages `datacorrupted(_:)`, `keynotfound(_:_:)`, `typemismatch(_:_:)`, `valuenotfound(_:_:)`, `context` |
| [DWC] | https://developer.apple.com/documentation/foundation/decodablewithconfiguration |
| [DCP] | https://developer.apple.com/documentation/foundation/decodingconfigurationproviding |
| [DF] | https://developer.apple.com/documentation/foundation/dateformatter |
| [CUK] | https://developer.apple.com/documentation/swift/codinguserinfokey |
| [TLDec] | https://developer.apple.com/documentation/combine/topleveldecoder |
| [EDC] | https://developer.apple.com/documentation/foundation/encoding-and-decoding-custom-types |
| [UJ] | https://developer.apple.com/documentation/foundation/using-json-with-custom-types |
| [SF] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/JSON/JSONDecoder.swift (Apple's official OSS; read 2026-12-07 in the pinned copy `ThirdParty/swift-foundation`, whose `VERSION` names the tag and commit `5fa10afe`) |
| [SFS] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/JSON/JSONScanner.swift (the same copy) |
| [CF] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFDateFormatter.c (Apple's official OSS; read 2026-12-08 in the toolchain's checkout at that tag, commit `8ddfb63`): the default two-digit start, `CFDateFormatterGetAbsoluteTimeFromString`, `__CFDateFormatterHandleAmbiguousYear` |
| [CFD] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/DateFormatter.swift (the same checkout): `date(from:)` gives nil when more than whitespace is left |
| [DFm] | https://developer.apple.com/documentation/foundation/formatter, https://developer.apple.com/documentation/foundation/dateformatter and its pages `dateformat`, `calendar`, `locale`, `timezone`, `date(from:)`: not fetched again; the declarations are those the entries of `Foundation/DateFormatter` in `api-docs/Foundation.json` hold from these pages |

No page of developer.apple.com was fetched on 2026-12-07: the 35 entries of the area are
unchanged, and each has a compile probe the oracle built.

## Scope

In this area, 35 entries of `api-docs/Foundation.json` with `"area": "Foundation/JSONDecoder"`:
the class, its `Sendable` conformance, `init()`, `decode(_:from:)`, the two
`decode(_:from:configuration:)` overloads, the seven properties (`keyDecodingStrategy`,
`dateDecodingStrategy`, `dataDecodingStrategy`, `nonConformingFloatDecodingStrategy`,
`userInfo`, `allowsJSON5`, `assumesTopLevelDictionary`), and the four enumerations
`KeyDecodingStrategy`, `DateDecodingStrategy`, `DataDecodingStrategy`,
`NonConformingFloatDecodingStrategy`, each with its `Sendable` conformance and its cases
(3, 6, 3, and 2).

Not in this area, and absent from `api-docs` until their own areas add them:

- The conformances to `TopLevelDecoder` [TLDec] and `NetworkDecoder` that [J] lists: they
  belong to Combine and Network, modules a probe of this area does not import. `Copyable`,
  `Escapable`, and `SendableMetatype`, which [J] lists for every type, have no member and no
  probe.
- `DateFormatter` [DF], which `formatted(_:)` takes: an area of its own
  (`Foundation/DateFormatter`). The probes here use a formatter only with a fixed pattern, the
  `en_US_POSIX` locale, the Gregorian calendar, and a named time zone, so a difference in
  `DateFormatter` shows up here too.
- `DecodingError` [DE], `Decoder` and its three containers, `CodingKey`, `CodingUserInfoKey`
  [CUK], `DecodableWithConfiguration` [DWC], `DecodingConfigurationProviding` [DCP], and the
  `Decodable` conformances of `Date`, `Data`, `URL`, `UUID`, and `Decimal`: the Swift standard
  library and other Foundation areas. The probes use them as inputs and as the means of seeing
  what the decoder did.
- `JSONEncoder` and `JSONSerialization`: areas of their own. No probe here encodes.

## What Nashi declares

Since ADR-0091 (2026-12-08) Nashi declares nothing of this area in its own module. The one
`JSONDecoder` is swift-foundation's class [SF], exported from `FoundationEssentials`
(`Sources/Foundation/ValueTypes`, ADR-0041), which carries the ABI name `Foundation`
(README `foundation-abi-name`, ADR-0087). A second class of that name in Nashi's module
`Foundation` would have the same mangled name `Foundation.JSONDecoder`: the compiler stops
("Remangling failed") and the symbols would collide when linked. Rule (ADR-0091 (c)): while
FoundationEssentials carries the ABI name `Foundation`, Nashi's module declares no type and no
global whose name a public declaration of FoundationEssentials or FoundationInternationalization
has. So `Sources/Foundation/JSON/JSONDecoder.swift`, which held a forwarding class with a second
set of the four strategy enumerations (ADR-0089 (a), now amended), is deleted, and no other file
under `Sources/` declares a `JSONDecoder`, a `JSONDecoder.*` type, or an extension that adds one
of the 35 entries.

[SF] and [SFS] hold three things only inside the condition that names Apple's framework build
(`FOUNDATION_FRAMEWORK`), which the build for the target does not set. Each is a change to the
vendored copy, recorded in `ThirdParty/swift-foundation/README.md`:

1. The case `formatted(_:)` of `DateDecodingStrategy` [dateFmt] and its branch in the decoder,
   which reads the value as a string, hands it to the formatter's `date(from:)`, and throws
   `dataCorrupted` at the path of the value when no date comes back [SF]. Both conditions in
   `FoundationEssentials/JSON/JSONDecoder.swift` read
   `(FOUNDATION_FRAMEWORK && !NO_FORMATTERS) || NASHI_DATE_FORMATTER`, the flag and the README
   entry `json-date-formatter` that `Foundation/JSONEncoder` added for the encoder's case
   (ADR-0086); the entry then names both files. The payload type is the `DateFormatter` that the
   build compiles into FoundationEssentials from `Sources/Foundation/ValueTypes/Essentials/`
   (Nashi's, Apache-2.0, ADR-0086), the one `DateFormatter` of the target. Without the case the
   enumeration has five cases and source that writes the pattern `.formatted` does not build.
2. The underlying error of the `dataCorrupted` error for data that is not valid JSON: inside the
   condition it is an `NSError` made from the scanner's error, outside it there is none [SF].
   [SFS] shows what the framework build makes: the Cocoa error domain, the code of
   `CocoaError.propertyListReadCorrupt`, and a user-info dictionary with the scanner's
   description under the debug-description key and, when the scanner knows a position, an index
   under the key `NSJSONSerializationErrorIndex`. README change `jsondecoder-framework-build`.
3. Nothing in the sources, but a consequence of the build: `Decimal` is a Swift structure of
   that name in swift-foundation, and the oracle's `typeMismatch` for a `Decimal` carries a type
   that describes itself as `NSDecimal` ("Observed", O-D). README change
   `jsondecoder-framework-build`.

Before these changes, ten public probes failed on the target, all from the three points: six
name the pattern `.formatted` (`init_default_dateDecodingStrategy`,
`date_strategy_set_get_deferredToDate`, `date_strategy_set_get_secondsSince1970`,
`date_strategy_set_get_iso8601`, `date_strategy_set_get_formatted`,
`date_strategy_set_get_custom`), one reads its payload
(`date_formatted_payload_is_same_formatter`), two ask for the underlying error
(`decode_invalid_json_underlying_error`, `json5_invalid_underlying_error`), and one records the
name of the type (`float_convert_decimal_type`).

What the forwarding class did beyond handing on, and where it now stands. ADR-0091 (a) keeps such
behavior only where a public probe observes it, as a listed change to the vendored class.

- The four strategies read back as set. [SF] stores each strategy in its options and its getter
  returns the stored value, `formatted` with the same formatter object (O-F1, O-F4,
  `date_strategy_set_get_formatted`, `date_formatted_payload_is_same_formatter`); the forwarding
  class kept them only because it handed `formatted` on as a `custom` function. Nothing to add.
- Settings changed inside a decode. [SF] reads its options once when a decode starts and builds
  the reader from that copy, so a setting changed from a `custom` function does not reach the
  running decode (`date_custom_changes_strategy_during_decode`). Nothing to add.
- `userInfo` and `assumesTopLevelDictionary`. [SF] keeps `assumesTopLevelDictionary` as an entry
  of `userInfo` under its own key, so a decoder that sets it hands one more entry to the type
  it decodes. `userInfo_count_seen_by_type` sets two entries and records two, which [SF] gives
  as well; `userInfo_after_assumesTopLevelDictionary` sets only the flag and records
  `decoder.userInfo.count` and its keys, then the count and sorted keys a decoding type sees.
  The open answers are 0 and 0 (kept apart), or 1 and 1 with a key of the decoder's own, or
  counts that differ between the two reads; the golden tells them apart.
- The lock of the forwarding class around its settings, and any check of use from several
  threads: no public probe uses a decoder from more than one thread ("Not probed"), and [SF]
  guards its options with its own lock. Dropped.

So the vendored class needs no change for this area beyond points 1 to 3. Should the
implementer's run show a public probe that the forwarding class passed and [SF] fails, the
behavior is added in [SF] under `NASHI_DATE_FORMATTER` or a condition of its own, with a README
entry, and stated here; nothing may depend on a probe's name or input (PROMPT.md §2.3.1).

`DateFormatter`. The members of `Foundation/DateFormatter` this area does not build or pass
without [DFm] are declared on the one class in `Sources/Foundation/ValueTypes/Essentials/`, each
with its `api-docs` entry (area `Foundation/DateFormatter`): the class (`NSDateFormatter`, a
subclass of the `Formatter` declared beside it; unchecked `Sendable`, which the payload of a case
of a `Sendable` enumeration needs), the four properties the public probes set (`dateFormat`,
`calendar`, `locale`, `timeZone`), and `date(from:)`, which the branch of point 1 calls.
`date(from:)` moved there from the branch's `Sources/Foundation/Formatter/DateFormatter.swift`,
which is removed, with the parse stated under "What Nashi implements" (ADR-0089 (b)), calling
ICU by the `swift_` names FoundationEssentials sees (Foundation is no longer compiled with
`ImportMacroAliases` for it, ADR-0089 as amended); a second `DateFormatter`
declared in Nashi's module would be the same clash as above. Being compiled into
FoundationEssentials, the parse may name only what that module and the modules it imports
declare (ICU's date format through `_FoundationICU`, ADR-0086), not a type of Nashi's module
`Foundation`. `DateFormatter()` is the initializer the class inherits, so
`date_strategy_set_get_formatted`, `date_formatted_payload_is_same_formatter` and
`compile_case_DateDecodingStrategy_formatted` need no member of the formatter; the eight probes
`date_formatted_basic`, `_time_zone_of_formatter`, `_mismatch`, `_partial_match`,
`_number_mismatch`, `_null_optional`, `_invalid_debug_description` and
`_formatter_changed_after_assignment` set the four properties and, all but `_number_mismatch`,
reach `date(from:)`. The probes of the two-digit year, the missing fields and the calendars
(listed under "What Nashi implements") reach it with other patterns, calendars and zones.

Not declared: the conformances to `TopLevelDecoder` and `NetworkDecoder` ("Scope"); a
conformance of `DateFormatter` other than `Sendable`; `Formatter` itself, which this area
neither declares nor extends.

## What Nashi implements

Since 2026-12-08 (ADR-0089) the area is listed in `conformance/TARGET_AREAS.txt` and judged
on the target. It has 470 public probes, each with a golden of the oracle; `make conform
FILTER=Foundation/JSONDecoder` reports which pass (470 of 470 on 2026-12-08).

- Since ADR-0091, `JSONDecoder` is [SF]'s class: the four strategies, `userInfo`, `allowsJSON5`
  and `assumesTopLevelDictionary` are its own options, read once when a decode starts, so a
  setting changed inside a decode does not reach that decode
  (`date_custom_changes_strategy_during_decode`), and a type decoded by a decoder that never set
  `assumesTopLevelDictionary` sees only the entries it was given (`userInfo_count_seen_by_type`
  records two). `formatted(_:)` is [SF]'s own case and branch, compiled under
  `NASHI_DATE_FORMATTER` (README `json-date-formatter`): the value read as a string, then the
  formatter's `date(from:)` at the time of the decode; no date is `dataCorrupted` at the value's
  path with [SF]'s text (O-F1 to O-F5). The strategy reads back as set, `formatted` with the same
  formatter object. Before ADR-0091 a forwarding class of Nashi's module did this, handing
  `formatted` on as a `custom` function (ADR-0089 (a), amended).
- Point 2: [SF]'s scanner error becomes the underlying error as a `CocoaError` with the code and
  user info [SFS] gives the framework build's `NSError`. `CocoaError` states that domain and code
  to the runtime, and Nashi's `_getErrorDefaultUserInfo` adds its user info, so the bridged
  `NSError` for `[1, 2` is `NSCocoaErrorDomain`, 3840, with the one key `NSDebugDescription`
  (`decode_invalid_json_underlying_error_nserror`). Every error of the scanner has one: no
  bytes, a lone closing brace, and bytes that are not UTF-8 (`decode_empty_data_underlying_error`,
  `decode_lone_close_brace_underlying_error`, `decode_invalid_utf8_underlying_error`).
- Point 3: `Decimal` is the C structure `NSDecimal` (`ThirdParty/swift-foundation/README.md`,
  change `jsondecoder-framework-build`), so `String(describing:)` and `String(reflecting:)`
  give `NSDecimal` and `__C.NSDecimal`, and the type the error carries is `Decimal.self`
  (`float_convert_decimal_type_identity`). A string, null, and an array in place of a `Decimal`
  give `typeMismatch NSDecimal`, `valueNotFound NSDecimal` and `typeMismatch NSDecimal` at the
  first element (`decode_decimal_from_string`, `decode_decimal_null`, `decode_decimal_from_array`).
- `DateFormatter`'s five members, as far as this area uses them. `dateFormat` is the empty
  string until set and after `nil`; `locale`, `timeZone` and `calendar` are what was set, and
  otherwise the current locale, the current time zone, and the locale's calendar (the public
  goldens `dateFormat_default`, `dateFormat_set_nil`, `locale_set_nil`, `timeZone_set_nil` and
  `calendar_set_nil` of `Foundation/DateFormatter`). `date(from:)` follows
  `CFDateFormatterGetAbsoluteTimeFromString` and `__CFDateFormatterHandleAmbiguousYear` of
  `Sources/CoreFoundation/CFDateFormatter.c` in swift-corelibs-foundation [CF], with the
  remainder rule of that repository's `DateFormatter.date(from:)` [CFD]. ICU parses with the
  pattern, the locale with the calendar's identifier, the formatter's time zone, not lenient
  (`isLenient_default` there), into a cleared calendar whose year is 12000 and whose two-digit
  years count from the fixed instant 316516204800 seconds after 1970, midnight UTC of
  1 January 12000 of the Gregorian calendar [CF], whose year the formatter's calendar and zone
  count for themselves: under UTC-5 `99-12-31 19:00` is that instant and stays in the year 11999,
  under UTC+9 `00-01-01 00:00` falls before it and is put in the year 12100, and a Buddhist year
  `00` is 12600 (`date_formatted_two_digit_year_turn_west`, `_turn_east`,
  `date_formatted_two_digit_year_calendar_buddhist`); a year outside 12000 to 12099 is not read
  against 1950 and is returned as ICU gives it. The text may leave only whitespace unread, as
  `CharacterSet.whitespaces` counts it [CFD] (`date_formatted_partial_match`,
  `date_formatted_format_set_empty`); being compiled into FoundationEssentials, the parse asks
  that module's own whitespace set of CoreFoundation's members (`BuiltInUnicodeScalarSet`, the
  tab and the space separators U+0020, U+00A0, U+1680, U+2000 to U+200B, U+202F, U+205F,
  U+3000), the set Nashi's `CharacterSet.whitespaces` also holds. A parsed year of 12000 to 12099, which a two-digit year or
  no year at all leaves, is read against the default two-digit start, midnight UTC of
  1 January 1950 [CF], taken in the formatter's calendar and zone: its last two digits in the
  century of the start year, the next century when they are smaller than the start year's, and
  on the start year itself the next century when the date falls before the start instant
  (O-FD1, O-FD2). So a field the text does not hold comes from 1 January of the year 2000 under
  the Gregorian calendar and of the year 5800 under the Hebrew one, at midnight in the
  formatter's zone (O-FD3; `defaultDate_nil_time_only_parse` and `date_from_year_only` of
  `Foundation/DateFormatter`; here `date_formatted_empty_string_in_struct`).
- The Chinese and the Japanese calendars [CF]: the calendar is cleared and given era 1
  (Chinese) or the current era (Japanese), no two-digit start is set, and no year is read
  against 1950 afterwards; ICU takes a two-digit year of those calendars literally. [CF] reads
  the current era from the clock; Nashi takes the last era ICU's Japanese calendar knows (Reiwa),
  which is the era of every clock from 1 May 2019 on, so no clock is read
  (`nashi-implementer.md` R17). `date_formatted_two_digit_year_calendar_japanese` (UTC, `yy-MM-dd`,
  years 00, 01, 49, 50, 51, 99 on 06-15) records 2018-06-15, 2019-06-15, 2067, 2068, 2069 and
  2117-06-15: Reiwa year n is Gregorian 2018 + n, the year 00 included. Why the simulator accepts
  year 0 is not explained by [CF]'s sources: ICU's strict Japanese calendar holds the year to 1 and
  up, and the toolchain's Foundation, which runs [CF] on that ICU, returns nil for year 0. The
  public probes `date_formatted_japanese_year_zero_y` (`y-MM-dd`; 0, 1, 2, 31, 32 on 06-15) and
  `..._yyyy` (`yyyy-MM-dd`; 0000, 0001, 0002, 0031, 0032) record 2018-06-15, 2019, 2020, 2049 and
  2050-06-15 for both: year 0 is accepted with every year width and is the year before the
  era's first. Nashi resolves the era and year leniently to their Gregorian year and has the
  strict calendar check that year with every other field but the day of the month, which is
  checked against the most days a month of the calendar has and counted on past the month's
  end (see the leap-day golden below).
  Explicit eras (`G y-MM-dd`, `en_US_POSIX`, UTC) are recorded by the public probes
  `date_formatted_japanese_era_ordinary` (ordinary years of several eras),
  `..._era_year_zero` (year 0 of Heisei, Reiwa, Taisho, Meiji), `..._era_past_end` (years past an
  era's end) and `..._era_leap_day` (`02-29` in years 0, 1 and 4 of Heisei and 0, 1 and 2 of Reiwa,
  where year 0 and year 1 differ in being leap years). The four goldens record:
  - `_era_ordinary`: Heisei 1 06-15 is 1989-06-15 (613872000), Heisei 30 is 2018-06-15, Reiwa 1
    is 2019-06-15, Reiwa 2 is 2020-06-15, Meiji 45 is 1912-06-15 (-1816041600); the sixth input
    is `dataCorrupted` at `[Index 0]`.
  - `_era_year_zero`: Heisei 0 is 1988-06-15 (582336000), Reiwa 0 is 2018-06-15 (1529020800),
    Taisho 0 is `dataCorrupted` at `[Index 0]`, Meiji 0 is 1867-06-15 (-3236112000).
  - `_era_past_end`: Heisei 32 is 2020-06-15 (1592179200), Heisei 40 is 2028-06-15
    (1844640000), Taisho 20 is `dataCorrupted` at `[Index 0]`, Meiji 50 is 1917-06-15
    (-1658275200). Years past an era's end are read as the Gregorian year they reach, except
    where the golden shows a refusal.
  - `_era_leap_day`: `02-29` of Heisei 0 (1988) and Heisei 4 (1992) and Reiwa 2 (2020) is 29
    February (573091200, 699321600, 1582934400); of Heisei 1 (1989), Reiwa 0 (2018) and Reiwa 1
    (2019), years without the day, it is 1 March (604713600, 1519862400, 1551398400). So the
    era form is lenient about a day the month lacks, and the earlier statement that such a day
    fails is withdrawn for `G y-MM-dd`. ICU's strict calendar, which [CF] parses into, refuses
    such a day; the simulator does not, here and under the Gregorian calendar
    (`date_from_day_past_month_end` of `Foundation/DateFormatter`: `2001-02-30` is 2 March).
    Nashi sets a parsed day from 1 to the most days a month of the calendar has to the first,
    has the strict calendar check the rest, and adds the days past the first to the instant,
    under every calendar. Public probes through `formatted(_:)` ask it under other calendars:
    `date_formatted_day_past_month_end_gregorian` (days 30 and 31 of 30-day months, 02-29 and
    02-30 in leap and common years), `_day_32_gregorian`, `_day_zero_gregorian`,
    `_day_past_month_end_hebrew`, `_day_past_month_end_chinese` and
    `_day_past_month_end_two_digit_year` (`yy`, years 49, 50, 99). Their goldens confirm the
    bound: Gregorian `2001-04-31` is 1 May (988675200), `2001-02-29`, `-30`, `-31` are 1, 2 and
    3 March (983404800, 983491200, 983577600), `2000-02-30` is 1 March 2000 (951868800), and
    day 32 of every month and day 0 are `dataCorrupted` at `[Index 0]`; Hebrew `5780-04-30` is
    accepted (1580083200) and `-31`, `-32`, `-00` are refused; Chinese `40-02-29` and `-30`
    are accepted and `-31`, `-32`, `-00` refused; under `yy`, `50-04-31`, `49-04-31`,
    `99-04-31` are 1 May 1950, 2049 and 1999, and `50-04-32`, `50-04-00` are refused. So the
    bound is the most days a month of the calendar has (31, 30, 30), as Nashi does.
  [CF]'s ambiguous-year strategy is a CoreFoundation
  property `DateFormatter` does not expose; its default leaves the parse as it is, which is all
  Nashi does.
- The Chinese calendar [CF] alone decides here; the public probes
  `date_formatted_two_digit_year_calendar_chinese_yy` (`yy-MM-dd`), `..._chinese_U`
  (`U-MM-dd`) and `..._chinese_noyear` (`MM-dd`) use `Calendar(identifier: .chinese)`,
  `en_US_POSIX` and UTC, years 01, 40, 60 on 06-15. The simulator agrees with [CF]: `yy` years
  01, 40 and 60 are years of the first sixty-year cycle, taken literally (-145333526400,
  -144103708800, -143471001600); `U` refuses a number for each (the error `dataCorrupted` at
  `[Index 0]`), as a strict ICU parse does; and `MM-dd` falls in year 1 of cycle 1
  (`06-15` -145333526400, `01-01` -145347436800).
- Not probed, left to `Foundation/DateFormatter`: the calendar's first weekday and minimum days
  in the first week, which the parse does not hand to ICU (a week-of-year pattern with a
  calendar whose first weekday was changed).

## Documented behavior

Type and initializer [J], [init]
- A class whose instances turn JSON data into values of `Decodable` types. Available from
  iOS 8.0; nothing in the area is deprecated. It is `Sendable`.
- `init()` gives a decoder with the default settings and strategies; [init] calls it reusable.
- The defaults the pages name: key strategy `useDefaultKeys` [keyDef], date strategy
  `deferredToDate` [dateP], data strategy `base64` [dataP], non-conforming float strategy
  `throw` [floatP].

`decode(_:from:)` [decode], [DE], [EDC], [UJ]
- Generic over a `Decodable` type; takes the type and a `Data`; returns a value of the type or
  throws.
- Data that is not valid JSON throws `DecodingError.dataCorrupted`. A value inside the JSON that
  cannot be decoded throws "the corresponding error".
- The four error cases [DE]: `dataCorrupted` (the data is corrupted or invalid), `keyNotFound`
  (a keyed container was asked for a key it does not hold; carries the key), `typeMismatch`
  (what was found does not match the type asked for; carries the type), `valueNotFound` (a
  non-optional value was expected and null was found; carries the type). Each carries a context
  with a coding path, a debug description, and an optional underlying error.
- A synthesized conformance uses the property names, or the raw values of a nested `CodingKeys`
  enumeration, as keys [EDC]. An optional property may be missing from the object ([J] shows one
  in its type; [UJ] uses the same type).
- A top-level array of objects decodes to an array type [UJ]. Keys the type does not ask for can
  be left unread [UJ].

`decode(_:from:configuration:)` [decP], [decV], [DWC], [DCP]
- Two overloads from iOS 17.0, both for a `DecodableWithConfiguration` type: one takes the
  configuration value itself, the other the type of a `DecodingConfigurationProviding` whose
  configuration type is the same. Neither page has any text.
- [DWC]: the protocol is for types that can be decoded only with an additional configuration
  value; its requirement is `init(from:configuration:)`. [DCP]: a conforming type supplies the
  configuration through a static property.

`keyDecodingStrategy` [keyP], [keyE], [keyDef], [keySnake], [keyCus]
- Decides how the keys of the JSON are matched with the coding keys of the type.
- `useDefaultKeys`: keys are left as they are; the default.
- `convertFromSnakeCase`: each JSON key is converted to camel case before matching. The page
  gives the steps: the word after each underscore is capitalized, underscores that are not at
  the very beginning or end are removed, and the words are joined. Word boundaries come from the
  uppercase and lowercase letter character sets and capitalization uses the system locale. A key
  that has no underscore is unchanged. Acronyms are not recognized: a lower-case acronym after
  an underscore gets only its first letter capitalized. The page's three examples are a
  four-word snake key, an already-camel key, and a two-word key ending in an acronym.
- `custom`: a `@Sendable` function from the coding path (an array of coding keys) to a coding
  key. It runs once for each key of the value being decoded and receives the keys that lead to
  the value currently being decoded; the page's example uses the last element as the JSON key at
  hand and returns the key the type should see.
- [keyE] notes that strategies other than the default may cost time, since they inspect every
  key.

`userInfo` [info], [CUK]
- A dictionary from `CodingUserInfoKey` to `any Sendable`, readable and writable, for passing
  context into decoding. Nothing more is said.

`allowsJSON5` [J5]
- A Boolean, from iOS 15.0. When true the decoder accepts JSON5, which the page describes as a
  superset of JSON that adds: strings in single or double quotes, strings that span lines,
  line and block comments, and more number forms (hexadecimal, a leading or trailing decimal
  point, an explicit plus sign, positive and negative infinity, and NaN).

`assumesTopLevelDictionary` [TLD]
- A Boolean, from iOS 15.0. When true the top level of the data is taken as a dictionary even
  without the enclosing braces. The page presents it as an addition to JSON5 used together with
  `allowsJSON5` for attribute lists inside Markdown.
- Braces, when used, must be matched: both or neither.

`dateDecodingStrategy` [dateP], [dateE] and cases
- `deferredToDate` [dateDef]: use the format `Date` itself decodes; the default.
- `secondsSince1970` [dateSec], `millisecondsSince1970` [dateMs]: a number of seconds or
  milliseconds since midnight UTC on 1 January 1970.
- `iso8601` [dateISO]: a string in the ISO 8601 format; from iOS 10.0.
- `formatted(_:)` [dateFmt]: a string read with the given `DateFormatter`.
- `custom(_:)` [dateCus]: a `@Sendable` throwing function from a `Decoder` to a `Date`.

`dataDecodingStrategy` [dataP], [dataE] and cases
- `base64` [data64]: a Base64 string; the default.
- `deferredToData` [dataDef]: the format `Data` itself uses.
- `custom(_:)` [dataCus]: a `@Sendable` throwing function from a `Decoder` to a `Data`.

`nonConformingFloatDecodingStrategy` [floatP], [floatE] and cases
- Concerns the IEEE 754 exceptional values (the infinities and NaN), which JSON cannot write.
- `throw` [floatThrow]: meeting one is an error; the default.
- `convertFromString(positiveInfinity:negativeInfinity:nan:)` [floatConv]: three strings that
  stand for the three values.

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it. Unless a probe says otherwise it
records one value under `outcome`: what was decoded, or the case of the `DecodingError`, the key
or type the case carries, and the coding path of its context as the `stringValue` of each key.

Initializer and properties
- Whether a new decoder has an empty `userInfo`, and JSON5 and the top-level assumption off:
  `init_default_userInfo`, `init_default_allowsJSON5`, `init_default_assumesTopLevelDictionary`.
  (The four strategy defaults are documented; `init_default_keyDecodingStrategy`,
  `init_default_dateDecodingStrategy`, `init_default_dataDecodingStrategy`,
  `init_default_nonConformingFloatDecodingStrategy` record them.)
- Whether two decoders share settings: `init_instances_independent`.
- What "reusable" covers: a decode after a failed one, and different types in turn:
  `init_reusable_after_error`, `init_reusable_two_types`.
- Whether a strategy that was set reads back as the same case, with its payload:
  `key_strategy_set_get_useDefaultKeys`, `key_strategy_set_get_convertFromSnakeCase`,
  `date_strategy_set_get_deferredToDate`, `date_strategy_set_get_secondsSince1970`,
  `date_strategy_set_get_iso8601`, `date_strategy_set_get_formatted`,
  `date_strategy_set_get_custom`, `date_formatted_payload_is_same_formatter`,
  `data_strategy_set_get_deferredToData`, `data_strategy_set_get_custom`,
  `float_strategy_set_get_throw`, `float_strategy_set_get_convert`, `json5_set_get`,
  `topLevel_set_get`, `userInfo_set_get`.
- Whether a setting changed between two decodes takes effect on the second:
  `key_strategy_changes_between_decodes`, `userInfo_change_between_decodes`, `json5_off_after_on`.

What counts as valid JSON (with `allowsJSON5` false)
- Which error empty or blank data gives: `decode_empty_data`, `decode_whitespace_only`.
- Whether a scalar or null may be the whole document: `decode_top_level_int`,
  `decode_top_level_string`, `decode_top_level_null_optional`,
  `decode_top_level_null_nonoptional`.
- Truncated input, a trailing comma, and text after the value: `decode_truncated_object`,
  `decode_trailing_comma_array`, `decode_trailing_garbage`, `decode_two_top_level_values`,
  `decode_nul_byte_after_value`.
- Each JSON5 form while JSON5 is off: `decode_single_quotes`, `decode_unquoted_key`,
  `decode_line_comment`, `decode_leading_zero`, `decode_plus_sign`, `decode_hex_number`,
  `decode_leading_decimal_point`, `decode_nan_token`, `decode_infinity_token`,
  `decode_uppercase_literal`.
- Control characters, unknown escapes, and bytes that are not UTF-8 inside a string:
  `decode_raw_newline_in_string`, `decode_invalid_escape`, `decode_invalid_utf8`.
- Whitespace around tokens: `decode_whitespace_around`.
- Which text encodings are accepted, with and without a byte-order mark: `decode_utf8_bom`,
  `decode_utf16_little_endian_bom`, `decode_utf16_little_endian_no_bom`,
  `decode_utf32_little_endian_bom`.
- What the context of the `dataCorrupted` error holds (an empty coding path, an underlying
  error or none) and its debug description: `decode_invalid_json_underlying_error`,
  `decode_invalid_json_debug_description`.
- A key that occurs twice in one object: `decode_duplicate_keys`,
  `decode_duplicate_keys_dictionary`.
- Size: `decode_large_array`.

Strings
- The standard escapes, `\u` escapes, surrogate pairs, and lone surrogates:
  `decode_string_escapes`, `decode_string_unicode_escape`, `decode_string_surrogate_pair`,
  `decode_string_lone_high_surrogate`, `decode_string_lone_low_surrogate`,
  `decode_string_escaped_nul`. The JSON text of these probes holds the escape itself (a
  backslash, `u`, and four hexadecimal digits), never the character it stands for.
- Whether the hexadecimal digits of an escape may be upper case:
  `decode_string_unicode_escape_upper_hex` (the other probes write them in lower case).
- Whether strings and keys are normalized: `decode_string_not_normalized`,
  `decode_string_key_not_normalized`.
- Whether a number converts to a string: `decode_string_from_number`.

Numbers
- An integer type asked of a number with a fraction, a whole fraction, an exponent, or a
  quoted number: `decode_int_from_fraction`, `decode_int_from_whole_fraction`,
  `decode_int_from_exponent`, `decode_int_from_string`, `decode_int_negative_zero`,
  `decode_int_from_large_whole_double`.
- A number outside the range of the integer type, and the error it gives: `decode_int8_overflow`,
  `decode_uint_negative`, `decode_int64_bounds`, `decode_int64_overflow`, `decode_uint64_max`.
- How a `Double` is read (correct rounding, the extremes, overflow, underflow, negative zero,
  integers too large for 64 bits): `decode_double_basic`, `decode_double_extremes`,
  `decode_double_overflow`, `decode_double_underflow`, `decode_double_negative_zero`,
  `decode_double_many_digits`, `decode_double_from_large_integer`.
- `Float`: rounding from the decimal text or through `Double`, and overflow:
  `decode_float_basic`, `decode_float_overflow`.
- `Decimal`: whether the digits of the text are kept: `decode_decimal_fraction`,
  `decode_decimal_many_digits`.
- Whether numbers, Booleans, and strings convert into one another: `decode_bool_from_number`,
  `decode_bool_from_string`, `decode_number_from_bool`, `decode_double_from_string`.

Errors for a value that does not fit ("the corresponding error")
- A missing key: the case, the key, and the path, at the top, nested, inside an array, and with
  a renamed coding key: `decode_missing_key`, `decode_missing_key_nested_path`,
  `decode_missing_key_in_array_path`, `decode_missing_key_custom_raw_value`.
- A value of the wrong JSON kind: the case, the type it names, and the path, the keys of array
  elements included: `decode_type_mismatch_string_for_int`,
  `decode_type_mismatch_array_index_path`, `decode_type_mismatch_object_for_array`,
  `decode_type_mismatch_array_for_object`, `decode_type_mismatch_scalar_for_object`,
  `decode_type_mismatch_object_for_string`, `decode_optional_wrong_type`.
- Null where a value is required, and where it is allowed: `decode_null_for_nonoptional`,
  `decode_null_in_array`, `decode_null_in_optional_array`, `decode_null_for_array`,
  `decode_null_for_struct`, `decode_optional_null`, `decode_optional_of_optional`.
- The debug descriptions: `decode_missing_key_debug_description`,
  `decode_type_mismatch_debug_description`, `decode_value_not_found_debug_description`.
- Whether an error thrown by a type's own `init(from:)` comes out unchanged:
  `decode_error_from_type_passes_through`.

Other types and shapes
- Dictionaries: string keys, integer keys, keys of another type:
  `decode_dictionary_string_int`, `decode_dictionary_int_keys`,
  `decode_dictionary_int_key_not_number`, `decode_dictionary_enum_keys`.
- Which spellings of an integer are accepted as an integer key, one spelling per probe: a
  leading zero, a plus sign, a leading space: `decode_dictionary_int_key_forms`,
  `decode_dictionary_int_key_plus_sign`, `decode_dictionary_int_key_leading_space`.
- Raw-value enumerations with an unknown raw value: `decode_enum_raw_string`,
  `decode_enum_raw_string_unknown`.
- `URL` and `UUID` from strings: `decode_url_string`, `decode_url_empty_string`,
  `decode_url_from_number`, `decode_uuid_string`, `decode_uuid_invalid_string`.
- Empty containers and a type without members: `decode_empty_array`,
  `decode_empty_object_to_struct_without_members`.

What the `Decoder` handed to a type reports
- `allKeys` of a keyed container, for a key type that takes any string, one with a fixed set of
  cases, and whether integer-like keys are offered: `container_keyed_all_keys`,
  `container_keyed_all_keys_typed_enum`.
- `contains`, `decodeNil`, and `decodeIfPresent` for a present, null, and missing key:
  `container_keyed_contains_and_decodeNil`, `container_keyed_decodeNil_missing_key`,
  `container_keyed_decodeIfPresent`.
- Asking for the wrong kind of container: `container_keyed_on_array`,
  `container_unkeyed_on_object`, `container_nested_keyed_wrong_type`,
  `container_single_value_on_object`, `container_single_value_null`.
- The unkeyed container's `count`, `currentIndex`, and `isAtEnd`; reading past the end; whether a
  failed decode or `decodeNil` moves the index: `container_unkeyed_count_and_end`,
  `container_unkeyed_past_end`, `container_unkeyed_failed_decode_keeps_index`,
  `container_unkeyed_decodeNil_advances`.
- Nested containers: `container_nested_keyed`.
- `codingPath` inside nested values, and the string and integer values of the key that stands
  for an array index: `container_coding_path`, `container_coding_path_index_key`.
- `superDecoder()`: the key it reads and what it does when the key is missing:
  `container_super_decoder_default_key`, `container_super_decoder_missing_key`,
  `container_class_inheritance`.

`keyDecodingStrategy`
- Whether the default leaves a snake-case key unmatched: `key_default_keeps_snake_keys`,
  `key_useDefaultKeys_explicit`.
- The conversion itself, seen as the keys the container lists. The documented examples and the
  cases the steps leave open (leading and trailing underscores, repeated underscores, a key of
  underscores only, the empty key, capitals already in the key, digits, letters outside ASCII,
  separators other than the underscore): `key_snake_basic`, `key_snake_keys_seen`,
  `key_snake_leading_underscore`, `key_snake_trailing_underscore`,
  `key_snake_repeated_underscore`, `key_snake_only_underscores`, `key_snake_empty_key`,
  `key_snake_uppercase_words`, `key_snake_digits`, `key_snake_non_ascii`,
  `key_snake_other_separators`.
- Whether a key already in camel case still matches: `key_snake_camel_key_still_matches`.
- Two JSON keys that convert to the same key: which value is kept, and whether the order in the
  text decides. Both probes decode a type with a keyed container, since the keys of a decoded
  `Dictionary` are not the subject of the strategy and would not collide; they differ only in
  the order of the two keys: `key_snake_collision_snake_first`,
  `key_snake_collision_camel_first`.
- A coding key whose raw value is itself snake case: `key_snake_explicit_snake_coding_key`.
- Whether the conversion applies at every depth, and to the keys of a decoded `Dictionary`:
  `key_snake_nested_levels`, `key_snake_dictionary_keys`, `key_snake_values_untouched`.
- Which key and path an error reports under the strategy, and its description:
  `key_snake_missing_key_error`, `key_snake_type_mismatch_path`,
  `key_snake_missing_key_debug_description`.
- `custom`: the result for a simple mapping and for the identity: `key_custom_basic`,
  `key_custom_identity`.
- `custom`: the paths the function receives (the distinct ones, sorted), inside objects and
  arrays, and whether the earlier elements of a path are the JSON keys or the converted ones:
  `key_custom_paths_received`, `key_custom_paths_in_array`,
  `key_custom_parent_path_is_converted`.
- `custom`: how often it runs ("once for each key"), for keys the type never asks for, and when
  no keyed container is involved: `key_custom_call_count`,
  `key_custom_not_called_without_keyed_container`.
- `custom`: several JSON keys mapped to one key, read through a keyed container, with the keys
  in ascending and in descending order in the text (which value is kept, or whether decoding
  fails): `key_custom_collision`, `key_custom_collision_reversed`.
- `custom`: dictionary keys; a returned key with an integer value; the error when no key
  matches: `key_custom_dictionary_keys`, `key_custom_int_key_result`,
  `key_custom_missing_key_error`.

`dateDecodingStrategy`
- `deferredToDate`: which number `Date` reads and what a string gives:
  `date_default_number_is_reference_interval`, `date_default_string_mismatch`,
  `date_deferred_explicit`.
- Seconds and milliseconds: fractions, negative numbers, and a quoted number or null in place of
  the number: `date_seconds_basic`, `date_seconds_fraction`, `date_seconds_negative`,
  `date_seconds_string_mismatch`, `date_seconds_null_optional`, `date_seconds_null_nonoptional`,
  `date_milliseconds_basic`, `date_milliseconds_fraction`, `date_milliseconds_string_mismatch`.
- `iso8601`: which forms of the standard are accepted (a numeric offset, fractional seconds, no
  zone, a date alone, lower-case designators, a space for the `T`, the form without separators,
  a day that does not exist, a leap second, surrounding spaces), and the error otherwise:
  `date_iso8601_basic`, `date_iso8601_offset`, `date_iso8601_fractional_seconds`,
  `date_iso8601_no_zone`, `date_iso8601_date_only`, `date_iso8601_lowercase_designators`,
  `date_iso8601_space_separator`, `date_iso8601_basic_format_without_separators`,
  `date_iso8601_invalid_day`, `date_iso8601_leap_second`, `date_iso8601_surrounding_space`,
  `date_iso8601_number_mismatch`, `date_iso8601_error_path`,
  `date_iso8601_invalid_debug_description`.
- `formatted`: the formatter's time zone, a string the pattern does not match or matches only
  at its start, a number, null, and the error: `date_formatted_basic`,
  `date_formatted_time_zone_of_formatter`, `date_formatted_mismatch`,
  `date_formatted_partial_match`, `date_formatted_number_mismatch`,
  `date_formatted_null_optional`, `date_formatted_invalid_debug_description`.
- `formatted`: what an empty string gives (a date or the error):
  `date_formatted_empty_string_in_struct`, `date_formatted_format_unset`,
  `date_formatted_format_set_empty` (O-FD3, O-FD4).
- The next five probes decode each text alone as `["<text>"]` into `[Date]` and record it
  under its two-digit index and the text, not under `outcome`.
- `formatted`: the year a two-digit year gives on either side of the century boundary
  (`yy-MM-dd` in UTC, June of the years 00, 48, 49, 50, 51 and 99):
  `date_formatted_two_digit_year_sides`.
- `formatted`: the instant where the default two-digit century starts, whether midnight of
  31 December 1949 in UTC, in the formatter's zone, or elsewhere (`yy-MM-dd HH:mm` in the fixed
  zone UTC+9, every hour of 31 December 49 and the hours either side; midnight UTC falls at
  09:00 there, midnight in the zone at 00:00): `date_formatted_two_digit_year_start_instant`.
  Answered by O-FD2: neither; the start year is 1950.
  The minutes either side of the start, which O-FD2 leaves in a window, are public:
  `date_formatted_two_digit_year_start_minutes_utc` (`49-12-31 23:58`, `23:59`, `50-01-01
  00:00`, `00:01`), `..._east` (UTC+9, `50-01-01 08:58` to `09:01`) and `..._west` (UTC-5,
  `49-12-31 18:58` to `19:01`, the branch where the start year in the zone is 1949). The
  instant is settled by where each pair turns from 2049/1949 to 1950. All three turn exactly at
  1950-01-01T00:00:00Z: the two minutes before it read as 2049-12-31 23:58 and 23:59 UTC
  (2524607880, 2524607940) and the instant itself and the minute after as -631152000 and
  -631151940, in UTC, at `09:00` in UTC+9 and at `19:00` in UTC-5.
- `formatted`: a formatter whose `dateFormat` was never set, and one set to the empty string,
  for an empty text and for others (whether a date, which one, or the error):
  `date_formatted_format_unset` (UTC; `""`, `2024-01-01`, `x`, and the `dateFormat` it reads),
  `date_formatted_format_set_empty` (`Asia/Tokyo`, `yyyy` then `""`; `""`, `2024`, a space).
  Midnight of 1 January 2000 gives 946684800 in UTC and 946652400 in `Asia/Tokyo`.
- `formatted`: a pattern ICU refuses, an unterminated quote (`yyyy-MM-dd 'T`), for texts with
  and without the letter and the quote (the error for all, or a date for some):
  `date_formatted_invalid_pattern` (O-FD5).
- `formatted`: the instant missing fields come from under the Hebrew calendar (`HH:mm` in UTC,
  `00:00` and `12:30`); 946684800 and 946729800 tell "1 January 2000, as under the Gregorian"
  from any other start: `date_formatted_missing_fields_hebrew`. Answered by O-FD3: another
  start.
- `formatted`: whether the decoder keeps the formatter object or a copy of its settings:
  `date_formatted_formatter_changed_after_assignment`,
  `date_formatted_payload_is_same_formatter`.
- `custom`: what the decoder it receives can read (a single value, an object), its coding path,
  how often it runs, whether it runs for null, and what happens to an error it throws itself or
  that a container inside it throws: `date_custom_basic`, `date_custom_reads_object`,
  `date_custom_coding_path`, `date_custom_call_count`, `date_custom_null_optional`,
  `date_custom_null_nonoptional`, `date_custom_throws_own_error`, `date_custom_inner_mismatch`.
- Where a strategy applies: every `Date` at any depth, a `Date` that is the whole document, one
  decoded by hand from a container or through `superDecoder()`, but possibly not one a type
  makes by calling `Date.init(from:)` itself, and never a `Double`:
  `date_strategy_applies_in_struct_and_collections`, `date_strategy_top_level`,
  `date_strategy_in_manual_container_decode`, `date_strategy_through_super_decoder`,
  `date_strategy_bypassed_by_direct_init`, `date_strategy_not_applied_to_double`.

`dataDecodingStrategy`
- `base64`: the empty string, characters outside the alphabet, missing or excess padding, the
  URL-safe alphabet, whitespace inside the text, a value that is not a string, and the error:
  `data_default_base64`, `data_base64_explicit`, `data_base64_empty_string`,
  `data_base64_invalid_character`, `data_base64_missing_padding`, `data_base64_url_alphabet`,
  `data_base64_embedded_newline`, `data_base64_embedded_space`, `data_base64_excess_padding`,
  `data_base64_number_mismatch`, `data_base64_array_mismatch`, `data_base64_null_optional`,
  `data_base64_top_level`, `data_base64_error_path`, `data_base64_invalid_debug_description`.
- `deferredToData`: the format (an array of byte values) and its edges: `data_deferred_array`,
  `data_deferred_empty_array`, `data_deferred_string_mismatch`, `data_deferred_out_of_range`,
  `data_deferred_fraction`, `data_deferred_null_element`.
- `custom`: as for dates: `data_custom_basic`, `data_custom_throws_own_error`,
  `data_custom_inner_mismatch`, `data_custom_coding_path`, `data_custom_null_optional`,
  `data_custom_call_count`.
- Where the strategy applies: `data_strategy_applies_in_struct_and_collections`,
  `data_strategy_bypassed_by_direct_init`, `data_strategy_not_applied_to_byte_array`.

`nonConformingFloatDecodingStrategy`
- `throw`: which error a string in place of a number gives: `float_default_string_mismatch`,
  `float_throw_explicit`.
- `convertFromString`: the three values for `Double` and `Float`, whether matching is exact in
  case, what another string or a quoted number gives, and whether ordinary numbers still decode:
  `float_convert_basic`, `float_convert_float_type`, `float_convert_case_sensitive`,
  `float_convert_unlisted_string`, `float_convert_numeric_string`,
  `float_convert_numbers_still_decode`.
- Which value wins when two or three of the strings are equal, and whether the empty string can
  be one of them: `float_convert_same_strings`, `float_convert_nan_and_negative_same`,
  `float_convert_empty_string_name`.
- Where it applies: optionals and properties; not strings; integer types, `Decimal`, and a
  `Date` read as seconds: `float_convert_in_struct_and_optional`,
  `float_convert_string_property_untouched`, `float_convert_int_type_mismatch`,
  `float_convert_decimal_type`, `float_convert_date_seconds`.
- Which NaN comes out: `float_convert_nan_sign_and_payload`.

`userInfo`
- Whether what was set is what a type's `init(from:)` sees through `Decoder.userInfo`, at any
  depth and inside a custom date function, and what an unset key gives:
  `userInfo_visible_to_type`, `userInfo_absent_key`, `userInfo_visible_in_nested_values`,
  `userInfo_visible_in_date_custom`, `userInfo_count_seen_by_type`,
  `userInfo_after_assumesTopLevelDictionary` (the flag alone).

`allowsJSON5`
- Each listed form, and the edges the list leaves open: an escaped quote inside a single-quoted
  string, a raw line break inside a string against a continued line, comments that are not
  closed: `json5_single_quoted_strings`, `json5_escaped_single_quote`, `json5_multiline_string`,
  `json5_raw_newline_in_string`, `json5_line_comment`, `json5_block_comment`,
  `json5_unterminated_block_comment`.
- Numbers: hexadecimal into integer and floating-point types, a leading or trailing decimal
  point (and whether `5.` is an integer), a plus sign, a leading zero, and infinity and NaN
  with the default float strategy and into an integer type: `json5_hex_integer`,
  `json5_hex_as_double`, `json5_leading_decimal_point`, `json5_trailing_decimal_point`,
  `json5_trailing_decimal_point_as_int`, `json5_plus_sign`, `json5_leading_zero`,
  `json5_infinity_and_nan`, `json5_nan_as_int`, `json5_nan_string_still_mismatch`.
- Parts of JSON5 the page does not list: unquoted keys, trailing commas, an unquoted string as
  a value: `json5_unquoted_keys`, `json5_unquoted_key_starting_with_digit`,
  `json5_unquoted_string_value`, `json5_trailing_comma_array`, `json5_trailing_comma_object`,
  `json5_lone_comma`, `json5_double_trailing_comma`.
- The extra escapes of JSON5, one escape per probe: the two-digit hexadecimal escape, the
  vertical tab, the NUL escape, and a backslash before a letter that names no escape (`q`, and
  `a`): `json5_hex_escape`, `json5_extra_escapes`, `json5_escape_nul`,
  `json5_escape_of_ordinary_letter`, `json5_escape_of_letter_a`.
- The extra whitespace characters of JSON5, one character per probe: U+00A0, U+000B, U+000C,
  U+2028, and U+FEFF before the document: `json5_extra_whitespace`,
  `json5_whitespace_vertical_tab`, `json5_whitespace_form_feed`,
  `json5_whitespace_line_separator`, `json5_whitespace_byte_order_mark`.
- Whether standard JSON and its errors are unchanged, a scalar document, repeated keys in the
  three spellings, the key strategy on unquoted keys (read into a type with a keyed container,
  so that the converted key is what must match), and the error context:
  `json5_standard_json_unchanged`, `json5_still_rejects_truncated`, `json5_top_level_scalar`,
  `json5_duplicate_keys`, `json5_unquoted_keys_with_snake_strategy`,
  `json5_invalid_underlying_error`.

`assumesTopLevelDictionary`
- With JSON5: members without braces, with braces, with one brace only (the documented error),
  a single member, a trailing comma, nested values, surrounding whitespace and comments:
  `topLevel_json5_bare_members`, `topLevel_json5_with_braces`,
  `topLevel_json5_unmatched_open_brace`, `topLevel_json5_unmatched_close_brace`,
  `topLevel_json5_single_member`, `topLevel_json5_trailing_comma`,
  `topLevel_json5_nested_values`, `topLevel_json5_surrounding_whitespace_and_comment`.
- Without JSON5, which the page does not cover: `topLevel_standard_bare_members`,
  `topLevel_standard_unquoted_key_rejected`.
- Empty or blank data, and empty braces: `topLevel_empty_data`, `topLevel_empty_data_json5`,
  `topLevel_whitespace_only`, `topLevel_empty_braces`.
- A document that is an array or a scalar: `topLevel_array_input`, `topLevel_scalar_input`,
  `topLevel_string_input`.
- Whether only the top level is assumed, whether the option needs to be on, and whether it
  turns JSON5 on: `topLevel_inner_value_not_assumed`, `topLevel_off_rejects_bare_members`,
  `topLevel_off_json5_rejects_bare_members`, `topLevel_does_not_change_allowsJSON5`,
  `topLevel_with_snake_strategy` (the key strategy on a bare top-level member, read into a type
  with a keyed container).

`decode(_:from:configuration:)` (both pages are empty)
- That the configuration reaches `init(from:configuration:)`, as a value and from a provider:
  `configuration_value_basic`, `configuration_provider_basic`.
- That the errors are those of `decode(_:from:)`: `configuration_value_invalid_json`,
  `configuration_provider_invalid_json`, `configuration_value_missing_key`,
  `configuration_value_type_mismatch`, `configuration_value_wrong_top_level`,
  `configuration_value_empty_data`, `configuration_value_error_from_type`.
- That the decoder's strategies and `userInfo` apply, and that the top-level coding path is
  empty: `configuration_value_uses_strategies`, `configuration_provider_uses_strategies`,
  `configuration_value_sees_userInfo`, `configuration_provider_sees_userInfo`.
- Passing the configuration on to nested values through a container:
  `configuration_value_nested_through_container`, `configuration_value_nested_keyed`.

## Observed

What the public goldens under `conformance/goldens/Foundation/JSONDecoder/` record, by probe.
Only the groups the target's decoder differs in, or that a class around it has to keep, are
written out; for every other item of "Unspecified" the golden of the probe named there is the
answer and is not repeated here. A path is written as the probes record it, the `stringValue`
of each key between brackets.

O-F: `formatted(_:)`
- O-F1. A decoder whose strategy was set to `.formatted` of a new formatter reads back as the
  case `formatted` (`date_strategy_set_get_formatted`), and the payload read back is the same
  object, by `===` (`date_formatted_payload_is_same_formatter`). The other four set-and-get
  probes of the date strategy and the default record `deferredToDate`, `secondsSince1970`,
  `iso8601`, `custom`, and `deferredToDate` for a new decoder.
- O-F2. Pattern `yyyy-MM-dd HH:mm`, text `2024-02-29 12:34`, read into `[Date]`: 1709210040
  seconds since 1970 with the formatter's zone `UTC` (`date_formatted_basic`) and 1709177640
  with `Asia/Tokyo` (`date_formatted_time_zone_of_formatter`): the formatter's zone decides.
- O-F3. A JSON number in place of the string (pattern `yyyyMMdd`, value `20240229`):
  `typeMismatch String [Index 0]` (`date_formatted_number_mismatch`). `[null, "2000-01-01"]`
  into `[Date?]`: nil, then 946684800 (`date_formatted_null_optional`).
- O-F4. A string the pattern does not match (`29 Feb 2024`), and one it matches only at its
  start (`2024-02-29 12:34 and more`): both `dataCorrupted [Index 0]`
  (`date_formatted_mismatch`, `date_formatted_partial_match`). The second is the formatter's
  answer for that string, which belongs to `Foundation/DateFormatter`. A formatter whose
  pattern was changed from `yyyy-MM-dd` to `dd.MM.yyyy` after it was assigned, text
  `2024-02-29`: `dataCorrupted [Index 0]` (`date_formatted_formatter_changed_after_assignment`),
  so the pattern at the time of the decode is the one used.
- O-F5. The debug description of that `dataCorrupted` (pattern `yyyy-MM-dd`, text `soon`) is
  the one `date_formatted_invalid_debug_description` records; it is the text of [SF]'s branch.

O-FD: the parse of `formatted(_:)`; each text decoded alone as `["<text>"]` into `[Date]`,
seconds since 1970
- O-FD1. `yy-MM-dd` in UTC, June 1 of the years 00, 48, 49, 50, 51, 99: 959817600,
  2474582400, 2506118400, -618105600, -586569600, 928195200, that is 2000, 2048, 2049, 1950,
  1951, 1999 (`date_formatted_two_digit_year_sides`).
- O-FD2. `yy-MM-dd HH:mm` in UTC+9: `49-12-30 23:00` is 2524485600, every hour of `49-12-31`
  is 2049 (2524489200 to 2524572000), and `50-01-01 00:00` is 2524575600, 1 January 2050
  (`date_formatted_two_digit_year_start_instant`). The default start is thus not 31 December
  1949, which [2d] of `Foundation/DateFormatter` states and the simulator contradicts: in a
  start year of 1949, 31 December 49 at or after the start would be 1949. It is later than
  midnight of 1 January 1950 in UTC+9 and, by O-FD1, not later than 1 June 1950 in UTC; [CF]
  gives midnight UTC of 1 January 1950, which both goldens agree with.
- O-FD3. `HH:mm` under the Hebrew calendar in UTC: `00:00` is 2200003200 and `12:30` is
  2200048200, 19 September 2039, the first day of the Hebrew year 5800
  (`date_formatted_missing_fields_hebrew`), not 1 January 2000.
- O-FD4. A `dateFormat` never set reads as `""`, and in UTC `""` is 946684800 while
  `2024-01-01` and `x` are `dataCorrupted [Index 0]` (`date_formatted_format_unset`). Set to
  `yyyy` and then `""` in `Asia/Tokyo` it reads as `""`; `""` and a single space are both
  946652400 and `2024` is `dataCorrupted [Index 0]` (`date_formatted_format_set_empty`).
- O-FD5. `yyyy-MM-dd 'T` (an unterminated quote) in UTC: `2024-01-01 T` and `2024-01-01` are
  1704067200; `2024-01-01 'T` and `2024-01-01 ` (a trailing space) are
  `dataCorrupted [Index 0]` (`date_formatted_invalid_pattern`). The pattern is not refused.

O-U: the underlying error
- O-U1. `[1, 2` with the defaults, and `[1 2]` with `allowsJSON5`, each into `[Int]`:
  `dataCorrupted`, a coding path of no element, and an underlying error that is not nil
  (`decode_invalid_json_underlying_error`, `json5_invalid_underlying_error`). The debug
  description for `decode_invalid_json_debug_description` is the text [SF] writes at that
  place.

O-D: `Decimal`
- O-D1. With `convertFromString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")`,
  `["nan"]` into `[Decimal]`: `typeMismatch NSDecimal [Index 0]`, the type written with
  `String(describing:)` (`float_convert_decimal_type`). So the strategy converts no string for
  `Decimal`, as [SF] has it, and the type the error carries describes itself as `NSDecimal`.
- O-D2. Numbers into `Decimal` keep the digits of the text: `0.1`, `3.14159`, `100`
  (`decode_decimal_fraction`); `1234567890.0987654321` and `0.30000000000000004`
  (`decode_decimal_many_digits`), each as the description of the value.

O-E: errors a class around the exported decoder must hand on unchanged
- The cases and paths: `keyNotFound count []` (`decode_missing_key`),
  `keyNotFound count [items/Index 1]` (`decode_missing_key_in_array_path`),
  `typeMismatch Int [count]` (`decode_type_mismatch_string_for_int`),
  `typeMismatch Dictionary<String, Any> []` (`decode_type_mismatch_array_for_object`),
  `typeMismatch Array<Any> []` (`decode_type_mismatch_object_for_array`),
  `valueNotFound String [name]` (`decode_null_for_nonoptional`), `dataCorrupted []` for empty
  data (`decode_empty_data`).
- An error a type's own `init(from:)` throws, or a `custom` date or data function throws, comes
  out as that error, not wrapped: `other error Refusal` (`decode_error_from_type_passes_through`,
  `date_custom_throws_own_error`, `data_custom_throws_own_error`,
  `configuration_value_error_from_type`).
- The configuration overloads give the errors of `decode(_:from:)`: `dataCorrupted []`
  (`configuration_value_invalid_json`, `configuration_provider_invalid_json`,
  `configuration_value_empty_data`), `keyNotFound amount []`
  (`configuration_value_missing_key`), `typeMismatch Int [amount]`
  (`configuration_value_type_mismatch`).

O-S: settings
- A new decoder: `useDefaultKeys`, `deferredToDate`, `base64`, `throw`, a `userInfo` of no
  entry, `allowsJSON5` false, `assumesTopLevelDictionary` false (the seven `init_default_*`
  probes). Each strategy and Boolean reads back as set (`*_strategy_set_get_*`, `json5_set_get`,
  `topLevel_set_get`, `userInfo_set_get`); `convertFromString` reads back with its three strings
  (`float_strategy_set_get_convert`).
- Two decoders do not share a setting (`init_instances_independent`); a decoder decodes again
  after a failed decode and decodes different types in turn (`init_reusable_after_error`,
  `init_reusable_two_types`); a key strategy, a `userInfo`, and `allowsJSON5` changed between
  two decodes hold for the second (`key_strategy_changes_between_decodes`,
  `userInfo_change_between_decodes`, `json5_off_after_on`).
- Setting `assumesTopLevelDictionary` leaves `allowsJSON5` false
  (`topLevel_does_not_change_allowsJSON5`).

## Not probed

Open after "Observed"; each has public probes that asked the oracle, and the goldens are the
answer. Those of the underlying error, of `Decimal` and of the empty string are stated under
"What Nashi implements"; `decode_nested_depth_300` decodes the depth of 300;
`data_base64_invalid_underlying_error` and `date_iso8601_invalid_underlying_error` record
`dataCorrupted` with no underlying error; a strategy changed inside a decode does not reach it
(`date_custom_changes_strategy_during_decode` records 20 and 40). The questions were:

- The underlying error of O-U1: whether it is an `NSError`, and its domain, code and user-info
  keys. `decode_invalid_json_underlying_error_nserror` bridges `context.underlyingError` with
  `as NSError` for `[1, 2` and records `domain`, `code`, and the sorted keys of `userInfo`.
  [SFS] gives what the framework build makes ("What Nashi declares", point 2).
  `decode_invalid_json_underlying_error_position` (`[1 2]`, `[1, 2`, `}`, `{"a" 1}`, `[1,]`) and
  `decode_empty_data_underlying_error_userinfo` record, per input, the domain, code, sorted
  user-info keys and the values under `NSDebugDescription` and `NSJSONSerializationErrorIndex`
  (or "none"). The goldens: every one is `NSCocoaErrorDomain`, 3840; `[1 2]`, `}` and
  `{"a" 1}` carry both keys, the index 3, 0 and 5, and the texts "Unexpected character '2' in
  array around line 1, column 4.", "Unexpected character '}' around line 1, column 1." and
  "Unexpected character '1' in object around line 1, column 6."; `[1, 2` and no bytes carry
  only `NSDebugDescription`, "Unexpected end of file"; `[1,]` decodes. This is [SFS]'s
  framework build: the index only where the scanner knows a position.
- Whether the underlying error is present for every input that is not valid JSON, or only where
  the scanner reports a position: `decode_empty_data_underlying_error` (no bytes),
  `decode_lone_close_brace_underlying_error` (`}`), and `decode_invalid_utf8_underlying_error`
  (`["` then the bytes FF FE then `"]`, into `[String]`) each record the case, the length of
  the path, and `underlyingError != nil`. [SF] gives it to every error of the scanner.
- Whether a `dataCorrupted` with a path has an underlying error: `data_base64_invalid_underlying_error`
  (`["***"]` into `[Data]`) and `date_iso8601_invalid_underlying_error` (`["not a date"]` into
  `[Date]` with `iso8601`) record the path and `underlyingError == nil`. [SF] builds those
  contexts without one.
- O-D1: whether the type the error carries is `Decimal` itself.
  `float_convert_decimal_type_identity` (`["inf"]` into `[Decimal]` with `convertFromString`)
  records `type == Decimal.self`, `String(describing: Decimal.self)` and
  `String(reflecting: Decimal.self)`, which tells "the type is `Decimal`, and `Decimal` is named
  `NSDecimal` everywhere" from "the decoder reports another type". Whether other inputs in place
  of a `Decimal` record the same name: `decode_decimal_from_string` (`["x"]`),
  `decode_decimal_null` (`[null]`), `decode_decimal_from_array` (`[[1]]`).
- `formatted(_:)` with an empty string: `date_formatted_empty_string_in_struct` (pattern
  `yyyyMMdd`, zone `Asia/Tokyo`, `{"day": ""}` into a structure with a `Date` member).
- Trailing whitespace other than a space, and a written-out year under `yyyyy`: the four
  `date_formatted_trailing_whitespace_*` probes (tab, U+00A0, U+200B, U+3000 after `yyyy-MM-dd`
  text: once, twice, after a space, before an `x`) and `date_formatted_year_five_digits_written_out`
  (`yyyyy-MM-dd` with 02024, 11999, 12000, 12049, 12050, 12099, 12100). The goldens are the answer.
- The two-digit year in the whole domain: `date_formatted_two_digit_year_all_years_utc` (00 to 99,
  pattern `yy-MM-dd HH:mm`, UTC), `_turn_west` (UTC-5) and `_turn_east` (UTC+9) at 99-12-31 and
  00-01-01 on both sides of the zone's midnight, and `date_formatted_two_digit_year_calendar_*`
  under the buddhist, japanese, republicOfChina, hebrew, islamicCivil and persian calendars (years
  00, 01, 49, 50, 51, 99).
- A moderate depth: `decode_nested_depth_300` (300 nested arrays read by a type that decodes
  itself from its first element) records the depth or the error.
- Changing a setting from inside a `custom` function while a decode is running:
  `date_custom_changes_strategy_during_decode` (a date function that doubles the number and
  sets `dateDecodingStrategy` to `secondsSince1970`; `[10, 20]` into `[Date]`) records whether
  the second element is read with the function or the new strategy.

These stay open; the implementation may do whatever the documentation permits (PROMPT.md §3).
A probe that ends the process gets no golden (PROMPT.md §7.2), and a probe may not depend on
defaults of the machine (PROMPT.md §7.1), which rules out a probe of these:

- The nesting depth at which decoding fails or the process ends.
- Using one decoder from several threads at once, which `Sendable` permits.
- `formatted(_:)` with a formatter left at its default locale, calendar, or time zone.

## Probes

575 probes: 470 public and 105 holdout (18.3%). Each of the 35 entries has one compile probe
(`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`). `init()`, the
three `decode` methods, the seven properties, and the fourteen cases each have at least three
behavior probes (normal, boundary, interaction); the class entry, the four enumeration entries,
and the five `Sendable` conformances have only their compile probe, since their behavior is
that of their members. The holdout repeats the groups above with other inputs; each behavior
a holdout probe observes also has a public probe with other inputs, among them
`container_super_decoder_named_key`, `decode_utf16_big_endian_bom_object`,
`decode_trailing_decimal_point_in_object`, `decode_trailing_comma_object_nested`,
`decode_float_underflow_negative`, `key_snake_collision_struct_camel_first`,
`date_formatted_empty_string_in_struct`, `date_formatted_two_digit_year_start_instant`, and
`container_nested_unkeyed_plain_decode`.

How the probes are written:

- A compile probe of a property binds a `ReferenceWritableKeyPath` from `JSONDecoder` to the
  documented type, which only a settable property of a class of that type accepts. A compile
  probe of a method or of a case with a payload binds it to a variable of the documented
  function type; one of a case without a payload matches a value against it. A compile probe
  records one value because a probe that records nothing stops the run.
- Types to decode are declared inside the probe function, since all probes are compiled into
  one module.
- An error is recorded as the name of its `DecodingError` case, the key or the type the case
  carries, and the coding path; any other error as the name of its type. The debug description
  of a context is recorded only by the probes named `*_debug_description`.
- A value that depends on the order of a dictionary or on the order of calls is sorted before
  it is recorded. `Double` values whose last digits matter are recorded as the text Swift
  prints for them, because a recorded number is rounded to six decimal places.
- A `custom` function is `@Sendable`, so a probe that counts its calls writes to a small class
  declared in the probe.

No probe depends on the clock, the file system, or the default locale or time zone: every
`DateFormatter` that formats or parses is given the `en_US_POSIX` locale, the Gregorian
calendar (the Hebrew one in `date_formatted_missing_fields_hebrew`, which asks about it), and a
named time zone or a fixed offset from GMT, and dates are recorded as seconds since 1970 or since the
reference date. Two probes, `date_strategy_set_get_formatted` and
`date_formatted_payload_is_same_formatter`, create a `DateFormatter()` with its defaults; they
only store it and compare it, so nothing they record depends on those defaults.

## Declarations

None under `Sources/Foundation/` for the 35 entries: they are swift-foundation's declarations in
`ThirdParty/swift-foundation/Sources/FoundationEssentials/JSON/JSONDecoder.swift`, with the
case `formatted(_:)` under the condition of README `json-date-formatter` (ADR-0091).
`Sources/Foundation/JSON/JSONDecoder.swift` is deleted. The `DateFormatter` members the area needs
(class, `dateFormat`, `calendar`, `locale`, `timeZone`, `date(from:)`) are the one class's in
`Sources/Foundation/ValueTypes/Essentials/DateFormatter.swift`; the branch's
`Sources/Foundation/Formatter/DateFormatter.swift` is merged into it and removed. Since
`Foundation/DateFormatter` (ADR-0092) that class is the formatter area's, and the parse stated
under "What Nashi implements" is made by its `ICUDateFormatter.swift`, in
`ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/`. The area is
listed in `conformance/TARGET_AREAS.txt` and judged on the target; that the probes failing
against the toolchain's Foundation are judged there alone is recorded in `docs/known-gaps.md`.
`make conform FILTER=Foundation/JSONDecoder` reports which pass.
