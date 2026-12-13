<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/DateComponents

Spec memo for the value type `DateComponents`, its reference type `NSDateComponents`, the
constant `NSDateComponentUndefined`, and the option set `NSCalendar.Unit` that the class's generic
accessors take (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page
or source; nothing is quoted. "Unspecified: confirm with a probe" marks what the pages leave open;
each such item is numbered (U1, U2, ...) and states the inputs and the answers a probe must tell
apart. No golden of this area exists yet, so this memo states no oracle answer (R70); the section
"Not probed" lists what the first oracle run must settle.

## Sources

Fetched 2026-12-13 from developer.apple.com, one page at a time. `B` stands for
`https://developer.apple.com/documentation/foundation/datecomponents`, `N` for
`https://developer.apple.com/documentation/foundation/nsdatecomponents`, `U` for
`https://developer.apple.com/documentation/foundation/nscalendar/unit`.

| Tag | Page |
|---|---|
| [DC] | B (declaration, overview, conformance list) |
| [init] | B/init(calendar:timezone:era:year:month:day:hour:minute:second:nanosecond:weekday:weekdayordinal:quarter:weekofmonth:weekofyear:yearforweekofyear:) |
| [cal] | B/calendar |
| [tz] | B/timezone |
| [comp] | B/era, B/year, B/month, B/day, B/hour, B/minute, B/second, B/nanosecond, B/weekday, B/weekdayordinal, B/quarter, B/weekofmonth, B/weekofyear |
| [yfw] | B/yearforweekofyear |
| [doy] | B/dayofyear |
| [leap] | B/isleapmonth |
| [rep] | B/isrepeatedday |
| [date] | B/date |
| [valid] | B/isvaliddate |
| [validin] | B/isvaliddate(in:) |
| [vf] | B/value(for:) |
| [sv] | B/setvalue(_:for:) |
| [NDC] | N (declaration, overview, conformance list: `NSObject`, `NSCopying`, `NSCoding`, `NSSecureCoding`, `Equatable`, `Hashable`, `CVarArg`, the two description protocols) |
| [Ncal] | N/calendar, N/timezone |
| [Ncomp] | N/era, N/year, N/month, N/day, N/hour, N/minute, N/second, N/nanosecond, N/weekday, N/weekdayordinal, N/quarter, N/weekofmonth, N/weekofyear, N/yearforweekofyear, N/dayofyear |
| [Nleap] | N/isleapmonth, N/isrepeatedday |
| [Ndate] | N/date |
| [Nvalid] | N/isvaliddate, N/isvaliddate(in:) |
| [Nvf] | N/value(forcomponent:), N/setvalue(_:forcomponent:) |
| [Nweek] | N/week(), N/setweek(_:) |
| [Ncoder] | N/init(coder:) |
| [Und] | https://developer.apple.com/documentation/foundation/1430344-undefined-components, https://developer.apple.com/documentation/foundation/nsdatecomponentundefined, https://developer.apple.com/documentation/foundation/nsundefineddatecomponent |
| [Unit] | U, U/init(rawvalue:), and the pages of its nineteen current members U/`<member>` |
| [SF] | Apple's official OSS: https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Calendar/DateComponents.swift (the tag the toolchain is pinned to; `ThirdParty/swift-foundation/VERSION`) |
| [SFO] | Apple's official OSS: https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/Calendar/Calendar_ObjC.swift |

Not fetched, outside this area: the format styles of `DateComponents` (`HTTPFormatStyle`,
`ISO8601FormatStyle`, `formatted(_:)`, the two `init(_:strategy:)`), `init(subscriptionPeriod:)`
(StoreKit), the App Intents conformances, `Calendar.Component` (Foundation/Calendar), and the
deprecated `NS...CalendarUnit` members of `NSCalendar.Unit`.

## DateComponents

[DC] A value that holds the parts of a date (era, year, month, day, hour, ...) in some calendar,
or a quantity of such parts (a duration like five hours and sixteen minutes). None of the fields
has to be filled; a new value has every field `nil`. Availability iOS 8.0. Conforms to
`Equatable`, `Hashable`, `Sendable`, `Decodable`, `Encodable`, `CustomStringConvertible`,
`CustomDebugStringConvertible`, `CustomReflectable`, `ReferenceConvertible` (the App Intents
protocols are not Foundation's).

- [init] One initializer, every argument optional and defaulting to `nil`: `calendar`,
  `timeZone`, `era`, `year`, `month`, `day`, `hour`, `minute`, `second`, `nanosecond`, `weekday`,
  `weekdayOrdinal`, `quarter`, `weekOfMonth`, `weekOfYear`, `yearForWeekOfYear`. `dayOfYear`,
  `isLeapMonth` and `isRepeatedDay` have no parameter.
- [cal] `calendar: Calendar?`, settable: the calendar in which the other fields are meant; APIs
  that take components may assume the current calendar or ignore fields when it is `nil`.
- [tz] `timeZone: TimeZone?`, settable; interpreted by the calendar the value is used with.
- [comp] Fifteen `Int?` fields, each settable and each "a value or a count" of its unit, read in
  the context of the calendar used: `era`, `year`, `month`, `day`, `hour`, `minute`, `second`,
  `nanosecond`, `weekday`, `weekdayOrdinal` (the position of the weekday inside the next larger
  unit: 2 for the second Friday of a month), `quarter`, `weekOfMonth`, `weekOfYear`,
  `yearForWeekOfYear`, and [doy] `dayOfYear` (iOS 18.0; 1 to 365 or 366 in the Gregorian
  calendar).
- [yfw] `yearForWeekOfYear` is the week-numbering year that goes with `weekOfYear`; both depend on
  the calendar's first weekday and minimum days in the first week. The page's example: weekday 6,
  week 1, week-year 2016 is 2016-01-01 in `.gregorian` and 2016-01-08 in `.iso8601`.
- [leap] `isLeapMonth: Bool?`, settable: true when the components name a leap month.
- [rep] `isRepeatedDay: Bool?` (iOS 26.0), settable: true when the components name a repeated day.
- [date] `date: Date?`, read-only: the date the stored calendar makes of the fields.
- [valid] `isValidDate: Bool`: whether the fields name a date that exists in the stored calendar;
  the time zone field is used when set; without a calendar the answer is always false; not meant
  for components that are quantities; may be costly.
- [validin] `isValidDate(in:)`: the same against the given calendar.
- [vf] `value(for:)`: a field by `Calendar.Component`; the calendar, time zone and leap-month
  fields cannot be read this way.
- [sv] `setValue(_:for:)` (mutating, takes `Int?`): a field by `Calendar.Component`; the calendar,
  time zone and leap-month fields cannot be set this way.

What [SF] does at the pinned tag (Apple's official OSS; the vendored type on the target is this
source, `ThirdParty/swift-foundation/`):

- S1 Every `Int?` setter stores `nil` when given `nil` or `Int.max`, so `Int.max` reads back as
  `nil`; the initializer applies the same rule. `isLeapMonth` and `isRepeatedDay` store what they
  are given.
- S2 Setting `calendar` while a time zone is stored sets that calendar's time zone to it; setting
  `timeZone` to a different non-nil zone sets the stored calendar's zone to it as well (setting it
  to `nil` leaves the calendar's zone).
- S3 `date` is `nil` without a calendar; otherwise the calendar's `date(from:)` of the value, with
  the calendar's zone replaced by the stored zone when they differ.
- S4 `isValidDate` is false without a calendar, else `isValidDate(in:)` of it. `isValidDate(in:)`
  is false when `nanosecond` is at least 10^9; else it makes a date (with a non-negative
  nanosecond replaced by 0), is false when no date results, and is true only if every set field
  among era, year, quarter, month, day, hour, minute, second, weekday, weekdayOrdinal,
  weekOfMonth, weekOfYear, yearForWeekOfYear, dayOfYear equals the calendar's component of that
  date. `isLeapMonth` and `nanosecond` are not compared.
- S5 `value(for:)` answers the field for the fifteen numeric components and `nil` for
  `.calendar`, `.timeZone`, `.isLeapMonth`, `.isRepeatedDay`; `setValue(_:for:)` sets the numeric
  field through its setter (so S1 applies) and does nothing for those four.
- S6 `==` compares the fifteen numeric fields, then treats `isLeapMonth` `false` and `nil` as
  equal (any other pair must match exactly), compares `isRepeatedDay` exactly (`false` differs
  from `nil`), then `calendar` and `timeZone`. `hash(into:)` feeds all nineteen stored fields,
  `isLeapMonth` as stored, plus a private deprecated `week` field that `==` ignores.
- S7 `description` lists every non-nil field as `label: value ` (label, colon, space, value, one
  trailing space) in the order calendar, timeZone, era, year, month, day, hour, minute, second,
  nanosecond, weekday, weekdayOrdinal, quarter, weekOfMonth, weekOfYear, dayOfYear,
  yearForWeekOfYear, isLeapMonth, isRepeatedDay; calendar and time zone appear as their
  `debugDescription`. `debugDescription` is `description`. `customMirror` has those children with
  display style `.struct`.
- S8 `Codable`: a keyed container with the keys `calendar`, `timeZone`, `era`, `year`, `month`,
  `day`, `hour`, `minute`, `second`, `nanosecond`, `weekday`, `weekdayOrdinal`, `quarter`,
  `weekOfMonth`, `weekOfYear`, `yearForWeekOfYear`, `isLeapMonth`, `isRepeatedDay`, `dayOfYear`
  (integer values 0 to 18 in that order); only non-nil fields are encoded, in that order;
  decoding reads each key if present, through the initializer (S1).
- S9 The bridge (framework build only): to Objective-C, a new `NSDateComponents` with each non-nil
  field set; from Objective-C, every numeric field that is not `NSInteger.max` is copied, the
  calendar and zone when non-nil, and `isLeapMonth` and `isRepeatedDay` only when they were set on
  the object; the conditional bridge always succeeds; the unconditional bridge of `nil` gives an
  empty value. `AnyHashable` of an `NSDateComponents` is the `AnyHashable` of the bridged value.

## NSDateComponents

[NDC] The class form (iOS 2.0), a subclass of `NSObject`, bridged to `DateComponents` in Swift.
Fields that were never set hold `NSDateComponentUndefined`. An instance answers only what it was
given: one made from a calendar date has no weekday unless the weekday was set.

- [Ncal] `calendar: Calendar?` and `timeZone: TimeZone?` (iOS 4.0), settable.
- [Ncomp] The same fifteen fields as `Int` (not optional), settable: `era`, `year`, `month`,
  `day`, `hour`, `minute`, `second`, `weekday` (1 to n, n the days of the week; Sunday is 1 in the
  Gregorian calendar), `weekdayOrdinal` (iOS 2.0); `quarter` (4.0); `nanosecond`, `weekOfMonth`,
  `weekOfYear`, `yearForWeekOfYear` (5.0); `dayOfYear` (18.0).
- [Nleap] `isLeapMonth: Bool` (6.0) and `isRepeatedDay: Bool` (26.0), settable.
- [Ndate] `date: Date?` (4.0): `nil` when there is no calendar or the fields make no date.
- [Nvalid] `isValidDate` (8.0) and `isValidDate(in:)` (8.0): as for the structure; the page of
  `isValidDate` says that without a calendar the answer is `nil`, which a `Bool` cannot be (U9).
- [Nvf] `value(forComponent:)` and `setValue(_:forComponent:)` (8.0) take an `NSCalendar.Unit`;
  the pages say not to pass `.calendar` or `.timeZone`.
- [Nweek] `week()` and `setWeek(_:)`, deprecated since iOS 7.0: a count of week units.
- [Ncoder] `init?(coder:)` (2.0); the class conforms to `NSCoding`, `NSSecureCoding`, `NSCopying`.
- [Und] `NSDateComponentUndefined: Int` (iOS 2.0): the value of a field without a value, for
  example `weekOfYear` of the difference of two dates when not asked for. `NSUndefinedDateComponent`
  is its older name, deprecated since iOS 8.0.
- [SF] treats `NSInteger.max` as "not set" on the object (S9), and its comment says the
  Objective-C class does the same.

## NSCalendar.Unit

[Unit] An `OptionSet` of `UInt` (iOS 2.0) with `init(rawValue:)` and members `era`, `year`,
`month`, `day`, `hour`, `minute`, `second`, `weekday`, `weekdayOrdinal` (2.0), `quarter`,
`calendar`, `timeZone` (4.0), `weekOfMonth`, `weekOfYear`, `yearForWeekOfYear`, `nanosecond`
(5.0), `dayOfYear` (18.0), `isRepeatedDay` (26.0) and `isLeapMonth` (its page gives 26.0).
Conforms to `OptionSet`, `SetAlgebra`, `RawRepresentable`, `ExpressibleByArrayLiteral`,
`Equatable`, `Sendable`, `BitwiseCopyable`. The pages give no raw values; [SFO] names the raw
value `1 << 8` for the deprecated week unit.

## Unspecified: confirm with a probe

Each item names the inputs; every probe records its answers as plain values (integers, `nil`,
`true`/`false`, strings) in the Gregorian calendar with time zone `GMT` and locale `en_US_POSIX`
unless the item says otherwise.

- U1 `Int.max` and other extremes as a field. For each of the fifteen numeric fields of
  `DateComponents`, set by property, by the initializer, and by `setValue(_:for:)`: `Int.max`,
  `Int.max - 1`, `Int.min`, `-1`, `0`. Answers: the value read back is `nil` or the value given.
  The same values on `NSDateComponents` (the read value, an integer); then bridged to
  `DateComponents` (each field `nil` or a value).
- U2 `NSDateComponentUndefined` and `NSUndefinedDateComponent`: their values (an integer; equal
  to `Int.max` or not), and the value of every field of a fresh `NSDateComponents()` (each field
  equal to the constant or not), of `isLeapMonth` and `isRepeatedDay` (false or true), and of
  `calendar`, `timeZone`, `date` (nil or not).
- U3 Calendar and time zone coupling. Set `calendar` (zone `GMT`) then `timeZone`
  (`America/New_York`), and the other order; then `timeZone = nil`. Record
  `calendar?.timeZone.identifier` and `timeZone?.identifier` after each step, for
  `DateComponents` and for `NSDateComponents`. Answers per step: the calendar's zone changed or
  not.
- U4 `value(for:)` and `setValue(_:for:)` with `.calendar`, `.timeZone`, `.isLeapMonth`,
  `.isRepeatedDay` on a value whose four fields are set: the answer (`nil` or a number), and
  whether the setter changed anything (the value `==` before and after, and the field read). The
  same for `NSDateComponents.value(forComponent:)` with `.calendar`, `.timeZone`, `.isLeapMonth`
  and with a union of two units (`[.year, .month]`), and `setValue(_:forComponent:)` with them:
  the integer answered, which fields changed, or that the process ended (see "Process end").
- U5 `NSCalendar.Unit` raw values: `rawValue` of each of the nineteen members (an integer each),
  and `value(forComponent:)` with `NSCalendar.Unit(rawValue: 1 << 8)` after `setWeek(5)`.
- U6 Equality. Pairs of values: `isLeapMonth` false vs nil, true vs nil, true vs false;
  `isRepeatedDay` false vs nil; the same fields with and without a calendar; two calendars that
  differ only in time zone, first weekday or locale; time zone `GMT` vs `UTC` vs
  `GMT+0`; `nanosecond` 0 vs nil. Answers: `==` true or false; for `NSDateComponents`
  `isEqual(_:)` true or false for the same pairs, and against a non-`NSDateComponents` object.
- U7 Hashing. For each pair of U6 that is equal: whether `hashValue` is equal within the process
  (true or false), and the count of a `Set` holding both (1 or 2). For `NSDateComponents`: whether
  `hash` of two equal objects is equal, and whether `hash` of an empty object is the same in two
  processes (record the value only if it is stable across runs; seeds are pinned by ADR-0056).
- U8 `date` and the time zone. Components 2024-03-10 02:30 with `calendar` in zone
  `America/New_York` and no `timeZone`, with `timeZone = GMT`, and with no calendar: the
  `timeIntervalSinceReferenceDate` of `date` or `nil`. Components with only `weekday` set;
  with `month = 13`; with `day = 0`; with `hour = 25` (normalised date or `nil`). The same on
  `NSDateComponents.date`.
- U9 `isValidDate` and `isValidDate(in:)`: no calendar (false or true); 2023-02-29, 2024-02-29,
  2024-04-31, `hour` 24, `minute` 60, `second` 60, `nanosecond` 999_999_999,
  1_000_000_000, and -1; a weekday that does not match the date (2024-03-10 with weekday 2);
  `isLeapMonth = true` in Gregorian; `quarter` 2 with month 1; `dayOfYear` 366 in 2023 and 2024;
  the skipped hour 2024-03-10 02:30 in `America/New_York` with and without `timeZone`; a Chinese
  calendar leap month (year 41, month 6, `isLeapMonth` true and false, in `.chinese`). Answers
  true or false each, for the structure and the class; for the class without a calendar, false,
  true, or a process end.
- U10 `description`, `debugDescription`, and the class's `description`: of an empty value, of
  year 2024 month 3 day 10, of a value with `calendar` and `timeZone` set, with `isLeapMonth`
  false, with negative and `Int.max - 1` fields; the `customMirror` children (labels and values,
  in order) and display style. Answers: the strings, whole.
- U11 `Codable`. `JSONEncoder` with `.sortedKeys` and without, `PropertyListEncoder` (XML), of an
  empty value, of year/month/day, of every field set, with calendar and time zone: the encoded
  text whole. Decoding `{}`, `{"year": 2024}`, `{"year": 9223372036854775807}`, `{"isLeapMonth":
  false}`, `{"year": "x"}`, `{"week": 3}`, and an encoded calendar: the decoded fields, or the
  `DecodingError` case and its coding path.
- U12 `NSCoding`. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of an
  empty object, of year/month/day, of every field, with calendar and zone: the archive as an XML
  property list (`$objects` keys and values, `$classes`), whole. Round trip through
  `NSKeyedUnarchiver.unarchivedObject(ofClass:from:)`: each field after. `supportsSecureCoding`
  (true or false). `copy()`: a distinct object (`===` false), `isEqual` true, and a change to the
  copy not seen by the original.
- U13 The bridge. `DateComponents` with each single field set, `as NSDateComponents`, then the
  field and two other fields read; an `NSDateComponents` with `isLeapMonth` set to false, never
  set, and set to true, bridged back (`isLeapMonth` `nil`, false, true); `setWeek(4)` on the
  object bridged to a value and back (`week()` 4 or `NSDateComponentUndefined`); a value in an
  `NSArray` and back; `AnyHashable` of a value equal to `AnyHashable` of the bridged object (true
  or false); `type(of:)` of `value as AnyObject` (the class name).
- U14 `week()` and `setWeek(_:)`: the value of a fresh object (an integer), after `setWeek(3)`,
  and whether `setWeek` changes `weekOfYear` or `weekOfMonth`; `date` with only `week` and
  `year` set.
- U15 `isRepeatedDay` and `dayOfYear` on both types: default (`nil`/false), after setting, in
  `==` and in `Codable` output (whether the key appears when false).
- U16 Copy-on-write. Two `DateComponents` variables, one mutated: the other unchanged (true or
  false). An `NSDateComponents` bridged to a value, then the object mutated: the value unchanged
  (true or false).

## Process end

None recorded. Where a probe of U4, U9 or U12 ends the process on the simulator, the memo will
record only that it ended, the precondition and the bounding probes (R66).

## Not probed

No probe of this area has run on the oracle. Every item U1 to U16 is open and is settled by the
inputs it names; the behaviors S1 to S9 of [SF] are expectations for the probes, not answers.

## Domains recorded whole

None of this area is a domain without a rule; the raw values of `NSCalendar.Unit` (U5) are
nineteen values and are recorded each.

## Declarations

Where the area's symbols come from on the Nashi target (ADR-0041): `DateComponents` with every
member listed above under [DC] is swift-foundation at the pinned tag [SF], which Nashi's
`Foundation` exports again (`Sources/Foundation/ValueTypes`). [SF] compiles only in the framework
build the conformance to `ReferenceConvertible`, the four `_ObjectiveCBridgeable` requirements,
`NSDateComponents`, and the `AnyHashable` representation of `NSDateComponents`; [SFO] the same
for `NSCalendar.Unit`. Corrections of the vendored type to the goldens go into
`ThirdParty/swift-foundation/` as named changes of its README (ADR-0099).

Declarations of this unit (every body is `nashiUnimplemented("<Type.member>")`):

- `Sources/Foundation/DateComponents/DateComponentsBridging.swift`: `extension DateComponents:
  ReferenceConvertible` with `ReferenceType = NSDateComponents` and the four bridging
  requirements with the types of [SF].
- `Sources/Foundation/DateComponents/NSDateComponents.swift`: `NSDateComponents`,
  `@objc(NSDateComponents)`, an open subclass of `NSObject` conforming to `NSCopying` and
  `NSSecureCoding`, with `init()`, `init?(coder:)`, `encode(with:)`, `supportsSecureCoding`,
  `copy(with:)`, the overrides `isEqual(_:)` and `hash`, `calendar`, `timeZone`, the fifteen
  `Int` fields, `isLeapMonth`, `isRepeatedDay`, `date`, `isValidDate`, `isValidDate(in:)`,
  `value(forComponent:)`, `setValue(_:forComponent:)`, `week()`, `setWeek(_:)`; and the globals
  `NSDateComponentUndefined` and `NSUndefinedDateComponent`.
- `Sources/Foundation/DateComponents/CalendarUnit.swift`: `NSCalendar.Unit`, an `OptionSet` and
  `Sendable` structure with `rawValue`, `init(rawValue:)` and its nineteen current members.

Not declared: the `AnyHashable` representation of `NSDateComponents` (not public API; U13 probes
its effect, and the implementation adds it), the `description` override of `NSDateComponents`
(U10 decides whether one is needed), the deprecated `NS...CalendarUnit` members, and the format
styles. Every entry of `api-docs/Foundation.json` with area `Foundation/DateComponents` has
`compileProbe: null` until the probe author names one.
