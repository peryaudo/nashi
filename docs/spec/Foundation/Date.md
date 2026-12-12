<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Date

Spec memo for the value type `Date` (PROMPT.md §7.6 step 2). Every statement is an own-words
summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each
such item names the public probes that ask the oracle. Probe names are relative to
`conformance/probes/Foundation/Date/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. On 2026-12-07, for the
declarations of the target, [NSDate], [TZ] and [quick] were read again and [NSTZ] and [RC] for
the first time, through `https://developer.apple.com/tutorials/data/documentation/<path>.json`,
five requests more than a second apart. [OSS] is Apple's official open source, read in the copy
under `ThirdParty/swift-foundation` (tag `swift-6.4.3-RELEASE`, `ThirdParty/swift-foundation/VERSION`).

| Tag | Page |
|---|---|
| [D] | https://developer.apple.com/documentation/foundation/date |
| [init] | https://developer.apple.com/documentation/foundation/date/init() |
| [initNow] | https://developer.apple.com/documentation/foundation/date/init(timeintervalsincenow:) |
| [initSince] | https://developer.apple.com/documentation/foundation/date/init(timeinterval:since:) |
| [initRef] | https://developer.apple.com/documentation/foundation/date/init(timeintervalsincereferencedate:) |
| [init1970] | https://developer.apple.com/documentation/foundation/date/init(timeintervalsince1970:) |
| [now] | https://developer.apple.com/documentation/foundation/date/now |
| [future] | https://developer.apple.com/documentation/foundation/date/distantfuture |
| [past] | https://developer.apple.com/documentation/foundation/date/distantpast |
| [==] | https://developer.apple.com/documentation/foundation/date/==(_:_:) |
| [>] | https://developer.apple.com/documentation/foundation/date/_(_:_:)-880ns |
| [>=] | https://developer.apple.com/documentation/foundation/date/_=(_:_:)-9dues |
| [<] | https://developer.apple.com/documentation/foundation/date/_(_:_:)-42kro |
| [<=] | https://developer.apple.com/documentation/foundation/date/_=(_:_:)-9co12 |
| [compare] | https://developer.apple.com/documentation/foundation/date/compare(_:) |
| [distance] | https://developer.apple.com/documentation/foundation/date/distance(to:) |
| [since] | https://developer.apple.com/documentation/foundation/date/timeintervalsince(_:) |
| [sinceNow] | https://developer.apple.com/documentation/foundation/date/timeintervalsincenow |
| [sinceRef] | https://developer.apple.com/documentation/foundation/date/timeintervalsincereferencedate-swift.property |
| [since1970] | https://developer.apple.com/documentation/foundation/date/timeintervalsince1970 |
| [typeRef] | https://developer.apple.com/documentation/foundation/date/timeintervalsincereferencedate-swift.type.property |
| [between] | https://developer.apple.com/documentation/foundation/date/timeintervalbetween1970andreferencedate |
| [Stride] | https://developer.apple.com/documentation/foundation/date/stride |
| [add] | https://developer.apple.com/documentation/foundation/date/addtimeinterval(_:) |
| [adding] | https://developer.apple.com/documentation/foundation/date/addingtimeinterval(_:) |
| [advanced] | https://developer.apple.com/documentation/foundation/date/advanced(by:) |
| [+] | https://developer.apple.com/documentation/foundation/date/+(_:_:) |
| [+=] | https://developer.apple.com/documentation/foundation/date/+=(_:_:) |
| [-] | https://developer.apple.com/documentation/foundation/date/-(_:_:) |
| [-=] | https://developer.apple.com/documentation/foundation/date/-=(_:_:) |
| [desc] | https://developer.apple.com/documentation/foundation/date/description |
| [descWith] | https://developer.apple.com/documentation/foundation/date/description(with:) |
| [quick] | https://developer.apple.com/documentation/foundation/date/customplaygroundquicklook |
| [CSC] | https://developer.apple.com/documentation/foundation/date/customstringconvertible-implementations |
| [Str] | https://developer.apple.com/documentation/foundation/date/strideable-implementations |
| [TI] | https://developer.apple.com/documentation/foundation/timeinterval |
| [NSDate] | https://developer.apple.com/documentation/foundation/nsdate |
| [CR] | https://developer.apple.com/documentation/foundation/comparisonresult |
| [TZ] | https://developer.apple.com/documentation/foundation/nstimezone/default |
| [enc] | https://developer.apple.com/documentation/foundation/jsonencoder/dateencodingstrategy-swift.enum/deferredtodate |
| [dec] | https://developer.apple.com/documentation/foundation/jsondecoder/datedecodingstrategy-swift.enum/deferredtodate |
| [NSTZ] | https://developer.apple.com/documentation/foundation/nstimezone |
| [RC] | https://developer.apple.com/documentation/foundation/referenceconvertible |
| [copy] | https://developer.apple.com/documentation/foundation/nscopying/copy(with:) (as `api-docs` already cites it for `NSCopying.copy(with:)`; not fetched again) |
| [OSS] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Date.swift |
| [OSS-L] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Calendar/Date+Locale.swift |
| [OSS-TZ] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/TimeZone/TimeZone.swift |

## Scope

In this area, 55 entries of `api-docs/Foundation.json` with `"area": "Foundation/Date"`: the 46
of the baseline, listed first, and the nine the target needs (2026-12-07), listed last:

- The struct, its five initializers, `now`, `distantFuture`, `distantPast`, the five comparison
  operators, `compare(_:)`, `distance(to:)`, `timeIntervalSince(_:)`, `timeIntervalSinceNow`, the
  instance and the type property `timeIntervalSinceReferenceDate`, `timeIntervalSince1970`,
  `timeIntervalBetween1970AndReferenceDate`, `Stride`, `addTimeInterval(_:)`,
  `addingTimeInterval(_:)`, `advanced(by:)`, `+`, `+=`, `-`, `-=`, `description`,
  `description(with:)`, and `customPlaygroundQuickLook` (33 entries).
- The conformances [D] lists that need nothing outside the Swift standard library and
  Foundation's coders: `Comparable`, `Equatable`, `Hashable`, `Encodable`, `Decodable`,
  `CustomStringConvertible`, `CustomDebugStringConvertible`, `CustomReflectable`, `Strideable`,
  `Sendable`, `ReferenceConvertible` (11 entries).
- `TimeInterval` [TI], the type alias every signature here uses, and the class `NSDate` [NSDate],
  by type only (`membersTranscribed` is false): it is `Date.ReferenceType`.
- Added for the target; the first four have compile and behavior probes ("Probes", added
  2026-12-07), the five bridging entries none:
  - `NSDate:NSCopying` and its one requirement `NSDate.copy(with:)` [NSDate], [copy]. [RC]
    constrains `ReferenceType` to a subclass of `NSObject` that is `NSCopying`, so the class
    cannot be `Date.ReferenceType` without them.
  - `NSTimeZone` [NSTZ], by type only, and `NSTimeZone.default` [TZ], a settable class property
    of type `TimeZone`. Nine public probes of the area set it, and the target declared neither
    (`docs/known-gaps.md`, "Foundation on the target").
  - `Date:_ObjectiveCBridgeable` and its four requirements `_bridgeToObjectiveC()`,
    `_forceBridgeFromObjectiveC(_:result:)`, `_conditionallyBridgeFromObjectiveC(_:result:)`,
    `_unconditionallyBridgeFromObjectiveC(_:)`. They have no page; [RC] shows that the protocol
    inherits `_ObjectiveCBridgeable`, and [OSS] gives their signatures and bodies whole in the
    part it compiles for Apple's framework only (PROMPT §2.3a: all that is known of them is in
    official OSS). No probe calls them.

Not in this area, and absent from `api-docs` until their own areas add them:

- `formatted()`, `formatted(date:time:)`, `formatted(_:)`, `ISO8601Format(_:)`, the two
  `init(_:strategy:)`, and the nested format and parse types (`FormatStyle`,
  `RelativeFormatStyle`, `IntervalFormatStyle`, `ISO8601FormatStyle`,
  `AnchoredRelativeFormatStyle`, `AttributedStyle`, `ComponentsFormatStyle`, `FormatString`,
  `HTTPFormatStyle`, `ParseStrategy`, `VerbatimFormatStyle`) [D]: formatting areas of their own.
- `SystemClockDidChangeMessage` [D]: notifications.
- `Specification`, `UnwrappedType`, `ValueType`, `defaultResolverSpecification`, and the
  conformances `IntentValueConvertible`, `IntentValueExpressing`, `CKRecordValueProtocol`,
  `CVAttachmentValueRepresentable`, `Plottable`, `PrimitivePlottableProtocol` [D]: they belong to
  AppIntents, CloudKit, CoreVideo, and Charts.
- `Copyable`, `Escapable`, `SendableMetatype` [D]: marker protocols every such struct has; no
  entry and no probe.
- The members of `NSDate` other than `copy(with:)`. Bridging with `as` is probed (added
  2026-12-08, "Unspecified") only by converting back to `Date` and reading `Date`'s own members.
  `ReferenceConvertible` is checked only for the conformance and for `ReferenceType` being
  `NSDate`.
- The members of `NSTimeZone` other than `default`, and its conformances [NSTZ].
- The members of the inputs the probes use: `ComparisonResult` [CR], `Locale`, `TimeZone`,
  `JSONEncoder`, `JSONDecoder`. A difference in those shows up here too.
- `Hashable`, `Encodable`, `Decodable`, `CustomDebugStringConvertible`, and `CustomReflectable`
  have no member pages under [D]; only the conformance is documented. Their members are the
  requirements of those protocols, and all their behavior is "Unspecified" below.
- No page documents an operator that subtracts one date from another, so no probe uses one.

## Documented behavior

Type [D], [TI]
- A date is one point in time, held as an interval relative to a fixed reference date, and has
  nothing to do with a calendar or a time zone.
- It offers comparison, the interval between two dates, and a new date at an interval from
  another one; calendar arithmetic and localized text belong to `Calendar` and the formatters.
- It bridges to `NSDate`.
- `TimeInterval` is `Double`, always in seconds, with better than millisecond precision over a
  span of ten thousand years [TI].
- Available from iOS 8.0; `advanced(by:)`, `distance(to:)`, and `Stride` from iOS 13.0; `now`,
  `<=`, and `>=` are declared back-deployed and listed from iOS 8.0.

Creation [init], [initNow], [initSince], [initRef], [init1970]
- `init()` gives the current date and time.
- `init(timeIntervalSinceNow:)` gives the current date and time moved by the given seconds.
- `init(timeInterval:since:)` gives the given date moved by the given seconds; a negative amount
  gives an earlier date.
- `init(timeIntervalSinceReferenceDate:)` counts the seconds from 00:00:00 UTC on 1 January 2001.
- `init(timeIntervalSince1970:)` counts the seconds from 00:00:00 UTC on 1 January 1970.

`now` [now]
- The current date and time at the moment the property is read; the same as `init()`. A value
  taken from it does not change as time passes.

`distantFuture`, `distantPast` [future], [past]
- Constants (`static let`) that lie centuries after and centuries before the present. No value is
  given.

Comparison [==], [<], [>], [<=], [>=], [compare], [CR]
- `==` is true when both dates are the same point in time.
- `<` is true when the left date is earlier, `>` when it is later; `<=` and `>=` also accept the
  same point in time.
- `compare(_:)` compares the receiver with another date and gives a `ComparisonResult`; the page
  says no more. [CR] says the constants describe the order from the first item to the second, so
  an earlier receiver is ascending.

Intervals [since], [sinceNow], [sinceRef], [since1970], [typeRef], [between], [distance]
- `timeIntervalSince(_:)` is the receiver minus the argument: negative when the receiver is the
  earlier one.
- `timeIntervalSinceNow` is the receiver relative to the current date and time: negative for a
  date already past.
- The instance property `timeIntervalSinceReferenceDate` is the receiver relative to the 2001
  reference date, negative before it; `timeIntervalSince1970` the same for 1970.
- The type property `timeIntervalSinceReferenceDate` is the current date and time relative to
  the 2001 reference date.
- `timeIntervalBetween1970AndReferenceDate` is the number of seconds from the 1970 date to the
  2001 date, a `Double` constant. No value is given.
- `distance(to:)` is the interval from the receiver to the other date.

Moving a date [add], [adding], [advanced], [+], [+=], [-], [-=], [Stride], [Str]
- `addingTimeInterval(_:)`, `advanced(by:)`, and `+` give a new date the given seconds later;
  `-` gives one the given seconds earlier.
- `addTimeInterval(_:)`, `+=`, and `-=` change the date in place.
- All of them move the absolute value only; they know nothing of days, months, or daylight
  saving time.
- `Stride` is `TimeInterval`; `advanced(by:)`, `distance(to:)`, and `Stride` are how `Date`
  meets `Strideable` [Str].

Text [desc], [descWith], [CSC], [quick]
- `description` is meant for debugging only. Its page names no format.
- `description(with:)` takes an optional `Locale`. With `nil` the text is what `description`
  gives, in the form year-month-day, hour:minute:second, and an offset from UTC in hours and
  minutes with its sign. With a locale the text is a representation "using" that locale; no
  format is given.
- [desc] refers the reader to a `description(locale:)`; the method documented is
  `description(with:)`.
- `customPlaygroundQuickLook` is deprecated and announced for removal from Swift.

## The clock

`init()`, `now`, the type property `timeIntervalSinceReferenceDate`, `timeIntervalSinceNow`, and
`init(timeIntervalSinceNow:)` read the wall clock, and a probe may not depend on the current
time (PROMPT.md §7.1, R20). Their probes record no time. Each reads the clock several times and
records only relations between the readings that hold for every clock that does not run
backwards: a value lies between the reading before it and the reading after it, a later reading
is not earlier, a value once taken does not change. Two more record signs that hold for any
present within centuries of today (`since_now_distant`) and what non-finite inputs give.
A clock that the system sets back in the middle of such a probe would change its record; the
oracle then sees three runs disagree and quarantines the probe (PROMPT.md §7.2).

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it. What their goldens answered is under
"Answered by the oracle run"; the list is kept as the questions were asked.

Stored value
- Whether the interval is stored as given, with no rounding, and against which of the two epochs
  (a value given relative to 1970 comes back exact only if it is stored that way):
  `init_reference_zero`, `init_reference_extremes`, `init_1970_fraction_round_trip`,
  `init_1970_extremes`, `since_1970_precision`, `since_1970_equals_constant_sum`.
- NaN, the infinities, and negative zero as intervals: `init_reference_nonfinite`,
  `init_reference_negative_zero`, `init_1970_nonfinite`, `init_interval_since_nonfinite`,
  `since_1970_nonfinite`.
- Whether the instance properties can be assigned (the pages show only a getter):
  `compile_timeIntervalSinceReferenceDate`, `compile_timeIntervalSince1970`,
  `compile_timeIntervalSinceNow`, `compile_description`.
- Whether `init(timeInterval:since:)` is the same arithmetic as `addingTimeInterval(_:)`:
  `init_interval_since_matches_adding`.

Constants
- The values of `distantFuture` and `distantPast`, their text, and what lies beyond them:
  `distant_future_value`, `distant_past_value`, `distant_future_since_1970`, `distant_span`,
  `distant_future_description`, `distant_past_description`, `init_interval_since_distant`.
- The value of `timeIntervalBetween1970AndReferenceDate`: `between_1970_value`,
  `between_1970_days`, `between_1970_matches_dates`.

The clock
- Whether `now`, `init()`, and the type property read the same clock: `now_bracketed`,
  `init_current_bracketed`, `static_reference_interval_bracketed`,
  `static_reference_interval_builds_date`.
- Whether `timeIntervalSinceNow` is the receiver minus the present and
  `init(timeIntervalSinceNow:)` the present plus the argument, as plain `Double` arithmetic:
  `since_now_bracketed`, `init_since_now_zero_bracketed`, `init_since_now_offset_bracketed`.
- Non-finite values through the clock members: `since_now_nonfinite`, `init_since_now_nonfinite`.

Bridging to `NSDate` ([D] says only that it bridges; [OSS] gives the conversions as one
`NSDate` of the same interval from 2001 and back)
- Whether the interval survives `as NSDate` and `as Date` exactly: `bridge_nsdate_round_trip`
  (12.5), `bridge_nsdate_equal_after_round_trip` (`==` and the hash against the original),
  `bridge_nsdate_round_trip_extremes` (negative zero's sign, infinity, the largest finite and
  the least nonzero `Double`, `distantPast`), `bridge_nsdate_round_trip_nan` (whether NaN comes
  back NaN or is replaced).
- The conditional conversion from `Any` holding an `NSDate` (`as? Date`, which succeeds under
  [OSS]): `bridge_nsdate_conditional_from_any`; `nil` and a value through `NSDate?` to
  `Date?`: `bridge_nsdate_optional_nil`; an array `[Date]` to `[NSDate]` and back:
  `bridge_nsdate_array`. The unconditional member with `nil` has no Swift spelling a probe
  may write (it is reached when Objective-C hands Swift a `nil` it declared non-optional), so
  no probe reaches it; `bridge_nsdate_optional_nil` is the nearest input. Answered: A28.

Comparison
- NaN on either side of each operator, and `!=`: `equal_nan`, `less_nan`, `greater_nan`,
  `less_or_equal_nan`, `greater_or_equal_nan`.
- Whether `<=` and `>=` reached through `Comparable` (the protocol witness, in a generic
  function) give what the operators give on the concrete type, with NaN on either side:
  `less_or_equal_nan_generic`, `greater_or_equal_nan_generic`; and the standard library's
  ranges, which compare through that witness: `ClosedRange<Date>` from 0 to 10 and `contains`
  and `~=` with a NaN date (`closed_range_contains_nan`: true under "not (right < left)", false
  under the `Double` comparison), and the same for `Range<Date>` (`range_contains_nan`: false
  under both, recorded as the interaction with `<`).
- A range whose bound is a NaN date, built by the client: `Range` and `ClosedRange` check
  `lowerBound <= upperBound` through the witness when they are made, so under the `Double`
  comparison the construction ends the process and under "not (right < left)" it does not.
  `range_nan_lower_bound` (NaN to 10: `isEmpty`, `contains` of 5) and
  `closed_range_nan_upper_bound` (0 to NaN: `contains` of 5 and of -1). Both are one step past
  the readings `less_or_equal_nan_generic` records true, which say the check passes on the
  oracle; `closed_range_contains_nan` and `range_contains_nan` are the same ranges with finite
  bounds. Answered: A29.
- Negative zero against zero, the infinities, and neighbouring `Double` values (whether equality
  is exact or has a tolerance): `equal_negative_zero`, `less_negative_zero`,
  `less_or_equal_equal_values`, `greater_or_equal_equal_values`, `equal_infinities`,
  `less_infinities`, `equal_adjacent_doubles`.
- The raw values `compare(_:)` gives, and what it gives for NaN, where "same" and "neither less
  nor greater" part ways: `compare_ascending`, `compare_descending`, `compare_same`,
  `compare_nan`, `compare_infinities`, `compare_negative_zero`, `compare_matches_operators`.

Intervals and arithmetic
- The sign and the exact value of `timeIntervalSince(_:)` and `distance(to:)`, the sign of a zero
  result, and the non-finite cases: `interval_since_precision`, `interval_since_self`,
  `interval_since_nonfinite`, `interval_since_antisymmetric`, `distance_basic`, `distance_self`,
  `distance_nonfinite`, `distance_matches_interval_since`.
- Whether the six ways of moving a date are one `Double` addition (bit for bit), including when
  it rounds, overflows, or meets NaN and the infinities: `adding_time_interval_precision`,
  `adding_time_interval_overflow`, `adding_time_interval_nonfinite`, `advanced_matches_adding`,
  `advanced_nonfinite`, `add_time_interval_matches_adding`, `add_time_interval_nonfinite`,
  `plus_matches_adding`, `plus_nonfinite`, `plus_grouping`, `plus_assign_matches_plus`,
  `plus_assign_nonfinite`, `minus_matches_plus_negated`, `minus_undoes_plus`, `minus_nonfinite`,
  `minus_assign_matches_minus`, `minus_assign_nonfinite`.
- Whether mutating a copy leaves the original alone: `since_reference_copy_independent`,
  `add_time_interval_copy_independent`, `plus_assign_copy_independent`,
  `minus_assign_copy_independent`.
- How a stride over dates steps (repeated addition of the step or start plus a multiple, which
  differ in the seventh element and in the element count for a step of 0.1), and strides that
  are empty: `stride_fractional_step`, `stride_empty`, `stride_negative_step`.

Descriptions
- The exact text of `description`, which [desc] leaves open: the reference date, the 1970 date,
  a leap day, the last seconds of a year: `description_reference`, `description_1970`,
  `description_leap_day`, `description_year_boundary`.
- Whether a fraction of a second is cut off or rounded, on both sides of the reference date:
  `description_fraction`, `description_negative_zero`.
- Dates before the Gregorian calendar was introduced (proleptic Gregorian or Julian), years of
  five digits, and dates beyond `distantPast` and `distantFuture`: `description_before_gregorian`,
  `description_five_digit_year`, `description_beyond_distant`, `description_huge`.
- If old dates are written in the Julian calendar, the instant at which the text changes
  calendars. [desc] names no date. `description_gregorian_cutover` records the second before and
  the first second of 15 October 1582 (proleptic Gregorian), which read 4 and 15 October under a
  switch there, 14 and 15 October under no switch, and 4 and 5 October under a later one;
  `description_after_cutover` records dates in 1700, 1752 (inside the days a switch in
  September 1752 would skip), and 1900, which a later switch would write in the Julian calendar.
- How a year before year 0 is written (a minus sign, the width of the digits, or an era
  counted backwards): `description_negative_year`, with years of one, three, and four digits.
- NaN and the infinities: `description_nan`, `description_infinite`.
- Whether `description` follows the default time zone or is always in UTC:
  `description_ignores_default_time_zone`.
- Whether string interpolation and `String(describing:)` give `description`:
  `description_interpolation`.
- `description(with: nil)`: [descWith] says both that it is what `description` gives and that it
  carries a time zone offset. Whether the offset follows the default time zone, with the default
  set to a zone nine hours from UTC so that the two readings differ:
  `description_with_nil_default_time_zone`; otherwise `description_with_nil_reference`,
  `description_with_nil_fraction`, `description_with_nil_nan`.
- `description(with:)` with a locale: the format, the language, the name of the time zone, and
  which time zone it is in. Each probe sets `NSTimeZone.default` to a named zone, records, and
  puts the earlier value back: `description_with_locale_en_us_utc`,
  `description_with_locale_ja_tokyo`, `description_with_locale_en_gb_1970`,
  `description_with_locale_daylight_time`, `description_with_locale_fraction`,
  `description_with_locale_differs_from_plain`. Whether the text follows `NSTimeZone.default` at
  all is itself open: `description_with_locale_zone_changes_text` records whether the same date
  and locale give the same text under two defaults. If its golden says the text is the same and
  the other goldens do not show UTC, the text follows the system time zone of the simulator,
  those probes depend on a default no probe can set (R20), and they are to be discarded at the
  oracle step.
- Whether `description` floors an instant to the millisecond, rounds it to the nearest one, or
  truncates it toward zero before it formats it: `description_millisecond_below_second`
  records -0.0004 and 59.9996 seconds from 2001, which read 2000-12-31 23:59:59 and 00:00:59
  under flooring, 2001-01-01 00:00:00 and 00:01:00 under rounding, and 00:00:00 and 00:00:59
  under truncation.
- What `description(with:)` does with a keyword of the locale identifier other than `calendar`,
  one probe per keyword under a UTC default at 13:45:30 on 1 January 2001, each recording the
  `en_US` text beside the keyword's: `@rg=gbzzzz` (a region override, whose British data would
  change the date order and the hour cycle), `description_with_locale_keyword_rg`;
  `@numbers=arab` (other digits if it is honoured), `description_with_locale_keyword_numbers`;
  `@hours=h23` (13:45:30 instead of 1:45:30 PM if honoured),
  `description_with_locale_keyword_hours`. Equal texts say the keyword is ignored.
- Whether a `DateFormatter` follows `NSTimeZone.default` set after the formatter was made, and
  what `timeZone = nil` reads while a default is set: each probe makes the formatter first,
  then sets two named zones in turn and records only whether both were followed, which is
  false whatever the system zone is when they are not (R20):
  `nstimezone_default_followed_by_earlier_date_formatter` (a zone taken at creation fails it),
  `nstimezone_default_followed_by_date_formatter_nil_zone` (after each set the probe assigns
  Europe/Lisbon, then `nil`; `TimeZone.current`, which A18 records does not follow the default,
  fails it).
- Whether `debugDescription` differs from `description`: `debug_description_basic`,
  `debug_description_reflecting`, `debug_description_fraction_and_nan`.

Reflection (no member pages)
- The mirror's children, their labels and values, and the display style: `mirror_child_labels`,
  `mirror_child_values`, `mirror_display_style`. The value of the first child is recorded as a
  number if it is a `Double` and as text if it is a `String`, never as a type name.

Hashing (no member pages)
- Whether dates that compare equal hash alike, across initializers and for the two zeros:
  `hash_equal_dates`, `hash_negative_zero`, and through `Set` and `Dictionary`: `hash_set_dedup`,
  `hash_dictionary_key`.
- Whether `hash(into:)` and `Hasher.combine` agree: `hash_into_matches`.
- A NaN date, which is not equal to itself, as a set member: `hash_nan_in_set`.
- Only equality of hash values is recorded, never a hash value, which differs from run to run.

Coding (no member pages; [enc] and [dec] say only that the default strategy leaves the form to
`Date`)
- What `Date` writes to an encoder: a number or something else, relative to which epoch, and how
  a fraction is written: `encode_json_reference`, `encode_json_whole_number`,
  `encode_json_fraction`, `encode_json_negative`, `encode_json_epoch`, `encode_json_top_level`,
  `encode_json_property`.
- Whether naming the deferred strategy is the same as the default:
  `encode_json_explicit_deferred`, `decode_json_explicit_deferred`.
- NaN and infinity, which JSON cannot hold: `encode_json_nonfinite`.
- What a decoder accepts and relative to which epoch it reads a number (978307200 is the
  reference date under one reading and twice the offset under the other): `decode_json_number`,
  `decode_json_integer`, `decode_json_negative`, `decode_json_exponent`, `decode_json_property`.
- Which error a string and a null give: `decode_json_string_mismatch`, `decode_json_null`.
- Whether a JSON value of another kind is refused or read as a number: a boolean, which a
  decoder that reads numbers loosely takes as 0 or 1: `decode_json_bool_mismatch`; a string
  holding a number: `decode_json_numeric_string_mismatch`; an object and an array where the
  number is expected: `decode_json_object_mismatch`, `decode_json_array_mismatch`.
- Whether a decoded date equals the encoded one, for fractions too: `decode_round_trip`.

## Answered by the oracle run

Each item states only what the named public golden (`conformance/goldens/Foundation/Date/<name>.json`)
records; where a rule is drawn from several goldens, the rule is marked as a reading and the
inputs that would refute it are under "Not probed". The 22 public probes the toolchain's
Foundation fails (`docs/known-gaps.md`) are among those of A7 and A10 to A17, with the two
compile probes of "Declarations".

Stored value and constants
- A1. The value is the `Double` relative to 2001, kept bit for bit: zero, the largest and
  smallest magnitudes, negative zero with its sign, NaN and both infinities come back as given
  (`init_reference_zero`, `init_reference_extremes`, `init_reference_negative_zero`,
  `init_reference_nonfinite`). A value given relative to 1970 is stored as that value minus
  978307200 in `Double` arithmetic and read back as the stored value plus 978307200, so it need
  not come back exact (`init_1970_fraction_round_trip` records an error of 24 ns for its input;
  `since_1970_precision`, `since_1970_equals_constant_sum`, `init_1970_extremes`,
  `init_1970_nonfinite`, `since_1970_nonfinite`).
- A2. `timeIntervalBetween1970AndReferenceDate` is 978307200.0, 11323 whole days
  (`between_1970_value`, `between_1970_days`, `between_1970_matches_dates`).
- A3. `distantFuture` is 63113904000.0 and `distantPast` is -63114076800.0 relative to 2001;
  they are finite, equal on every read, 1460972 days apart, and a date can lie beyond either
  (`distant_future_value`, `distant_past_value`, `distant_future_since_1970`, `distant_span`,
  `distant_stable`, `distant_order`, `init_interval_since_distant`).
- A4. The four instance properties are get-only (the four key-path compile probes).

Arithmetic
- A5. `init(timeInterval:since:)`, `addingTimeInterval(_:)`, `advanced(by:)`, `+`, `+=` and
  `addTimeInterval(_:)` are one `Double` addition to the stored value, `-` and `-=` one
  subtraction; `timeIntervalSince(_:)` is one subtraction, receiver minus argument, and
  `distance(to:)` the same with the operands exchanged. Rounding, overflow to infinity, NaN and
  the difference of two equal infinities are those of `Double`; the interval of a date to itself
  is positive zero (`init_interval_since_matches_adding`, `adding_time_interval_precision`,
  `adding_time_interval_overflow`, the `*_nonfinite` probes of each member, `plus_grouping`,
  `minus_undoes_plus`, `interval_since_precision`, `interval_since_self`, `distance_self`,
  `distance_matches_interval_since`). A mutation changes only the mutated copy (the four
  `*_copy_independent` probes).
- A6. A stride over dates gives start plus a multiple of the step, not a repeated sum: with a
  step of 0.1 from 0 through 1 it has 11 elements, the last is 1 and the seventh is the product
  (`stride_fractional_step`); a stride against the direction of its step is empty, `to` with
  equal bounds is empty and `through` with equal bounds has one element (`stride_empty`); a
  negative step from 10 gives 10, 2.5, -5 (`stride_negative_step`).

Comparison
- A7. `==`, `<` and `>` are those of the stored `Double`: every one is false with NaN on either
  side, `!=` is true for NaN against itself, the two zeros are equal and neither is less, equal
  infinities are equal, neighbouring `Double` values differ (`equal_nan`, `less_nan`,
  `greater_nan`, `equal_negative_zero`, `less_negative_zero`, `equal_infinities`,
  `less_infinities`, `equal_adjacent_doubles`). `<=` and `>=` are NOT those of the `Double`:
  with NaN on the left, on the right, or on both sides each of them is true
  (`less_or_equal_nan`, `greater_or_equal_nan`), which is what "not (right < left)" and
  "not (left < right)" give and what the `Double` comparison does not. [OSS] declares the two
  operators with the `Double` comparison, back-deployed, and says in a comment that a client
  built against an SDK without them gets the default of `Comparable`; the goldens are that
  default.
- A8. `compare(_:)` gives raw values -1, 0, 1 for earlier, same, later; with NaN on either side
  or both it gives 0, and it gives 0 between the two zeros (`compare_ascending`,
  `compare_descending`, `compare_same`, `compare_nan`, `compare_infinities`,
  `compare_negative_zero`, `compare_matches_operators`).

Hashing, reflection, coding
- A9. Dates that are equal hash alike, across initializers and for the two zeros, and
  `hash(into:)` agrees with `Hasher.combine`; a NaN date hashes like itself, a set takes it
  twice and does not contain it (`hash_equal_dates`, `hash_negative_zero`, `hash_into_matches`,
  `hash_set_dedup`, `hash_dictionary_key`, `hash_nan_in_set`). The mirror has one child, labelled
  `timeIntervalSinceReferenceDate`, a `Double`, and the display style of a struct
  (`mirror_child_labels`, `mirror_child_values`, `mirror_display_style`). A date encodes as one
  number, the stored value, and decodes from one number read the same way; JSON writes a whole
  value without a fraction; NaN and infinity are refused with `invalidValue`; a string, a string
  of digits, a boolean, an object and an array give `typeMismatch` and null gives `valueNotFound`
  (the `encode_json_*` and `decode_json_*` probes, `decode_round_trip`).

`description`
- A10. The text is `<year>-MM-dd HH:mm:ss +0000`, always in UTC whatever the default time zone
  is (`description_reference`, `description_1970`, `description_leap_day`,
  `description_year_boundary`, `description_ignores_default_time_zone`). The second is the floor
  of the value, on both sides of the reference date: 0.999 and 59.5 read :00 and :59, and -0.5
  and -0.001 both read 23:59:59 of the day before (`description_fraction`); negative zero reads
  as zero (`description_negative_zero`). String interpolation and `String(describing:)` give the
  same text (`description_interpolation`).
- A11. The calendar changes at 15 October 1582: the instant -13197600000 reads 1582-10-15
  00:00:00 and the second before it reads 1582-10-04 23:59:59 (`description_gregorian_cutover`).
  After it the text is Gregorian (`description_after_cutover`: 1700-03-01, 1752-09-03,
  1900-03-01). Before it the text is the Julian calendar's: -15804979200, the first of March
  1500 in the proleptic Gregorian calendar, reads 1500-02-20 (`description_before_gregorian`).
- A12. `distantPast` reads 0001-01-01 00:00:00 and the day before it 0000-12-31
  (`distant_past_description`, `description_beyond_distant`): there is a year 0, and the date
  is the Julian one (the proleptic Gregorian reading would be 0000-12-30 and 0000-12-29).
  Years before year 0 are written with a minus sign and the magnitude padded to four digits:
  -63240134400 reads -0003-01-03 00:00:00, -70000000000 reads -0218-10-19 19:33:20,
  -200000000000 reads -4337-05-08 04:26:40 (`description_negative_year`). Reading, computed
  for every instant of A11 and A12 and equal to each golden: the Julian calendar with astronomical year
  numbering before the change, which is what the pattern letters [OSS] quotes for the framework
  (an extended year, not a year of an era) give in a Gregorian calendar with the usual change
  date.
- A13. A year of five digits is written with five: 252423993599 reads 9999-12-31 23:59:59 and
  the next second 10000-01-01 00:00:00 (`description_five_digit_year`); `distantFuture` reads
  4001-01-01 and the day after 4001-01-02 (`distant_future_description`,
  `description_beyond_distant`).
- A14. NaN, both infinities, 1e18 and -1e18 give the empty string (`description_nan`,
  `description_infinite`, `description_huge`).
- A15. `debugDescription` and `String(reflecting:)` are `description`, for a fraction and for
  NaN (empty) too (`debug_description_basic`, `debug_description_reflecting`,
  `debug_description_fraction_and_nan`).

`description(with:)`
- A16. With `nil` the text is `description`: in UTC with `+0000` under a default time zone nine
  hours away, with the floor of a fraction, and empty for NaN
  (`description_with_nil_default_time_zone`, `description_with_nil_reference`,
  `description_with_nil_fraction`, `description_with_nil_nan`).
- A17. With a locale the text is neither `description` nor the `nil` text
  (`description_with_locale_differs_from_plain`), and it is in `NSTimeZone.default`: the same
  date and locale give other texts under two defaults (`description_with_locale_zone_changes_text`).
  The recorded texts, each for the default zone the probe sets:

  | Probe | Locale, zone, seconds from 2001 | Text |
  |---|---|---|
  | `description_with_locale_en_us_utc` | en_US, UTC, 0 | Monday, January 1, 2001 at 12:00:00 AM Greenwich Mean Time |
  | `description_with_locale_fraction` | en_US, UTC, 59.5 | Monday, January 1, 2001 at 12:00:59 AM Greenwich Mean Time |
  | `description_with_locale_zone_changes_text` | en_US, Asia/Tokyo, 0 | Monday, January 1, 2001 at 9:00:00 AM Japan Standard Time |
  | `description_with_locale_daylight_time` | en_US, America/New_York, 647107200 | Sunday, July 4, 2021 at 12:00:00 PM Eastern Daylight Time |
  | `description_with_locale_daylight_time` | en_US, America/New_York, 632395800 | Friday, January 15, 2021 at 4:30:00 AM Eastern Standard Time |
  | `description_with_locale_en_gb_1970` | en_GB, Europe/London, -978307200 | Thursday, 1 January 1970 at 01:00:00 GMT+01:00 |
  | `description_with_locale_ja_tokyo` | ja_JP, Asia/Tokyo, 613917296 | 2020年6月15日 月曜日 21時34分56秒 日本標準時 |

  Reading, not an oracle answer: every row is the locale's longest date form (weekday, day,
  month by name, year) joined to its longest time form (hour, minute, second, the zone by its
  long name for that instant, or an offset from GMT where the locale data has no name), as a
  date formatter gives for the full date style and the full time style with that locale and
  that zone. The six rows of three locales fit it; nothing else is known of the format. The
  words, the order, the joining word, the hour cycle and the zone names are data of the locale
  and the zone (CLDR, through ICU), one text per locale, zone and instant, which no rule in
  this memo generates and which no set of probes can record whole (R68): an implementation
  takes them from the locale data of its ICU and is judged on the rows above, and a row that
  differs because the ICU release differs from the simulator's is a difference of that data,
  to be listed in `docs/known-gaps.md`, not patched per locale.

Added 2026-12-08, from the goldens of the probes added 2026-12-07
- A18. `NSTimeZone.default`: a zone set is the zone read, the last of several sets wins, a
  fixed-offset zone is kept, and the value read first can be set again and then compares equal
  to it (`nstimezone_default_set_then_read`, `nstimezone_default_last_set_wins`,
  `nstimezone_default_fixed_offset`, `nstimezone_default_restore`). `TimeZone.current` does not
  follow it (`nstimezone_default_followed_by_time_zone_current` records false); a
  `DateFormatter` made after a set has the zone set (`nstimezone_default_followed_by_date_formatter`
  records true).
- A19. `NSDate.copy(with:)`, `copy()` and the copy through an `NSCopying` existential give the
  receiver itself (`nsdate_copy_is_nsdate`, `nsdate_copy_same_object`, `nsdate_copy_default_zone`,
  `nsdate_copy_through_nscopying`).
- A20. `description` in the Julian calendar has the leap day of 1500: -15804288000,
  -15804201600 and -15804115200 read 1500-02-28, 1500-02-29 and 1500-03-01
  (`description_julian_leap_day`).
- A21. Where the text turns empty: the first seconds of the years 100000 and 1000000 and of
  -10000, -100000 and -1000000, and the seconds before them, have text with the year's digits
  unpadded beyond four (`description_year_digit_limit`); 1e12, 1e13, 1e14 and their negatives
  have text and 1e15, 1e16, 1e17 and their negatives are empty (`description_powers_of_ten`);
  every value next to 2^53, 2^62 and 2^63 is empty (`description_integer_limit`). Reading, not an
  oracle answer: the range of ICU's calendar, whose limits (`MIN_MILLIS`, `MAX_MILLIS` of ICU's
  `gregoimp.h`, about -1.843e14 and 1.839e14 seconds from 1970) lie between 1e14 and 1e15, and a
  formatter that is not lenient, which writes nothing for an instant outside them; Nashi formats
  through ICU that way (`ThirdParty/swift-foundation/README.md`, item 6) and so takes the limits
  from ICU, not from a table.
- A22. `description(with:)` with `en_US` under a UTC default: NaN and both infinities give the
  empty string (`description_with_locale_nonfinite`); 1500-02-20, 1582-10-04 23:59:59 and
  1582-10-15 are Julian then Gregorian with the zone written "GMT"
  (`description_with_locale_before_gregorian`); distantPast reads "Saturday, January 1, 1", the
  day before it "Friday, December 31, 1" and -63240134400 "Wednesday, January 3, 4", years of an
  era without the era's name (`description_with_locale_before_year_one`); 9999-12-31 and
  10000-01-01 read with their years (`description_with_locale_five_digit_year`); with
  `ja_JP@calendar=japanese` 30 April 2019 reads 平成31年 and 1 May 2019 令和元年
  (`description_with_locale_japanese_calendar`).

Added 2026-12-08, from the goldens of the 11 probes added the same day
- A23. `<=` and `>=` through the `Comparable` witness give true with NaN on either side and on
  both, as A7 records for the concrete operators (`less_or_equal_nan_generic`,
  `greater_or_equal_nan_generic`). `ClosedRange<Date>` from 0 to 10 contains a NaN date and
  matches it with `~=` (`closed_range_contains_nan` records true twice); `Range<Date>` over the
  same bounds does neither (`range_contains_nan` records false twice).
- A24. `description` of -15805065600 reads 1500-02-19, and -63140688000, -63140601600 and
  -63140515200 read 0000-02-28, 0000-02-29 and 0000-03-01 (`description_julian_year_zero`): the
  Julian year 0 has a leap day, as the reading of A12 gives.
- A25. `description` rounds the instant to the nearest millisecond before it takes the floor of
  the second: -0.0004 reads 2001-01-01 00:00:00 and 59.9996 reads 2001-01-01 00:01:00
  (`description_millisecond_below_second`), the readings the probe names for rounding. Nashi
  rounds the millisecond value it hands ICU, which floors it; it does so for `description(with:)`
  too, which shares the formatter (see "Not probed").
- A26. The locale keywords are honoured by `description(with:)` under a UTC default at 13:45:30
  on 1 January 2001: `en_US@rg=gbzzzz` reads "Monday, 1 January 2001 at 13:45:30 Greenwich Mean
  Time" (`description_with_locale_keyword_rg`), `en_US@numbers=arab` "Monday, January ١, ٢٠٠١ at
  ١:٤٥:٣٠ PM Greenwich Mean Time" (`description_with_locale_keyword_numbers`), and
  `en_US@hours=h23` "Monday, January 1, 2001 at 13:45:30 Greenwich Mean Time"
  (`description_with_locale_keyword_hours`), each beside the `en_US` text "Monday, January 1,
  2001 at 1:45:30 PM Greenwich Mean Time". These come from ICU's locale data, as A17 says.
- A27. A `DateFormatter` made before `NSTimeZone.default` is set reads each zone set later
  (`nstimezone_default_followed_by_earlier_date_formatter` records true), and after
  `timeZone = nil` it reads the default as it is then
  (`nstimezone_default_followed_by_date_formatter_nil_zone` records true): the formatter holds
  no zone until one is set and reads the default at each read while it holds none.

Added 2026-12-08, from the goldens of the 9 public probes on bridging and NaN bounds
- A28. `as NSDate` then `as Date` keeps the interval: 12.5 comes back 12.5
  (`bridge_nsdate_round_trip`); the result is `==` to the original and hashes alike
  (`bridge_nsdate_equal_after_round_trip`); negative zero keeps its minus sign, infinity comes
  back `+Infinity`, the largest finite and the least nonzero `Double` come back equal, and
  `distantPast` comes back equal (`bridge_nsdate_round_trip_extremes`); NaN comes back NaN
  (`bridge_nsdate_round_trip_nan`). An `Any` holding an `NSDate` of -3.75 converts with
  `as? Date`, which succeeds and reads -3.75 (`bridge_nsdate_conditional_from_any`); `nil`
  through `NSDate?` gives a `nil` `Date?` and 7.0 comes back 7.0 (`bridge_nsdate_optional_nil`);
  `[Date]` of 1.0 and -2.5 to `[NSDate]` and back has 2 elements reading 1.0 and -2.5
  (`bridge_nsdate_array`).
- A29. A range the client makes with a NaN bound does not end the process: NaN..<10 is not
  empty and contains 5 (`range_nan_lower_bound`); 0...NaN contains 5 and does not contain -1
  (`closed_range_nan_upper_bound`). Reading, not an oracle answer: these are the values the
  witness of A23 gives, true for `<=` with NaN on either side, in the standard library's bound
  check and `contains`.

Added 2026-12-08, from the goldens of the 3 public probes added the same day
- A30. The edges of A21: with `upper` = 183882168921600 - 978307200 and `lower` =
  -184303902528000 - 978307200 seconds from 2001, `upper - 1` reads
  5828963-12-19 23:59:59 +0000 and `upper + 1` is empty; `lower + 1` reads
  -5838269-09-20 00:00:00 +0000 and `lower - 1` is empty; 1.8388e14 and -1.8430e14 seconds from
  1970 have text and 1.8389e14 and -1.8431e14 are empty (`description_text_limit_neighbours`).
  The instants at `upper` and `lower` themselves are not probed.
- A31. `description(with:)` rounds to the millisecond as `description` does: 59.9996 seconds
  from 2001 with `en_US` under a UTC default reads "Monday, January 1, 2001 at 12:01:00 AM
  Greenwich Mean Time" (`description_with_locale_rounds_to_millisecond`).
- A32. Two `NSDate` objects bridged from the same `Date` are `isEqual`, have equal `hash`, and
  one is found by `contains` in an array holding the other; dates a second apart are not
  `isEqual` (`bridge_nsdate_objects_equal`). `docs/spec/Foundation/ValueClasses.md` (T7, H5) has
  what the simulator answers of NaN and of the hash, which Nashi follows.

## Where the goldens contradict the pages

- [descWith] says the `nil` text carries the offset of a time zone; A16 records `+0000` under a
  default zone of +0900: the offset is the constant text, not a zone's.
- [<=] and [>=] describe an order of points in time; A7 records both true for a NaN date on
  either side, where `<`, `>` and `==` are all false.
- [desc] names no calendar; A11 and A12 record two.

## Not probed

- `customPlaygroundQuickLook` [quick] has only its compile probe: it is deprecated and counts
  for nothing in the coverage of PROMPT.md §7.5 item 4. [OSS] gives its body for the framework:
  the text case of `PlaygroundQuickLook` holding what a `DateFormatter` of medium date style and
  short time style gives for the date, so in the defaults of locale and time zone, which no
  probe may depend on (R20). Its declaration on the target is a trap.
- The four bridging members of "Scope" are not called by name (they are underscored, §2.3a);
  `as` between `Date` and `NSDate`, which goes through them, is probed since 2026-12-08 (the
  `bridge_nsdate_*` probes of "Unspecified"). Still not probed: the unconditional member with
  `nil`, which [OSS] has end the process and which no Swift spelling reaches, and the interval
  read from the `NSDate` itself, which waits for `NSDate`'s own area.
- `NSTimeZone.default` itself (until 2026-12-07; the probes added then are under "Probes"): no probe of this area records what it reads before anything is
  set (the system's zone, by [TZ], which R20 forbids recording) or whether a value set is the
  value read. The probes of A17 only show that a value set changes the text and that the value
  read first can be set again. Whether setting it changes `Calendar.current` belongs to the
  Calendar area; inputs: set a named zone, record whether `Calendar.current.timeZone` has its
  identifier, put the earlier value back. `TimeZone.current` and a `DateFormatter` made later
  are probed here since 2026-12-07 (A18, and "Probes" for why the formatter probe stays here).
- Where `description` turns from text to the empty string between 1e14 and 1e15 and between
  -1e14 and -1e15 is answered by A30 to the second on each side of ICU's limits; the instants
  exactly at the limits are not probed. Inputs that would settle them:
  183882168921600 - 978307200 and -184303902528000 - 978307200 seconds from 2001.
- What [OSS]'s own code does with a NaN date: the precondition of `DateInterval(start:end:)`,
  `DateInterval.range`, `Calendar.compare(_:to:toGranularity:)`, the search range of
  `Calendar.nextDate(after:matching:matchingPolicy:)` and of `Calendar.RecurrenceRule`, the
  calendar's range of valid dates, the Gregorian cutover, and the rules of `TimeZone`. Every one
  is a member of `DateInterval`, `Calendar` or `TimeZone`, whose memos and `api-docs` entries
  this item does not write (a probe may call only members its area's `api-docs` lists), so the
  probes belong to those areas. What this area can reach is probed: the witness
  (`less_or_equal_nan_generic`, `greater_or_equal_nan_generic`), the standard library's ranges
  made and searched with a NaN bound or value (`closed_range_contains_nan`, `range_contains_nan`,
  `range_nan_lower_bound`, `closed_range_nan_upper_bound`), and the calendar and zone rules as
  `description` and `description(with:)` meet NaN (`description_nan`,
  `description_with_nil_nan`, `description_with_locale_nonfinite`). Inputs for those areas:
  `DateInterval(start: Date(timeIntervalSinceReferenceDate: .nan), duration: 10)` and its
  `range` (one step short of `init(start:end:)`, whose precondition may end the process, R64),
  then `init(start:end:)` with NaN start and end 10; `Calendar(identifier: .gregorian)` in UTC,
  `compare` of NaN against 0 at `.day`; `nextDate(after:)` from NaN for hour 0;
  `TimeZone(identifier: "Europe/Berlin")!.secondsFromGMT(for:)` and `isDaylightSavingTime(for:)`
  of NaN.
- `description(with:)` with a locale beyond the rows of A17 and A22 (which answer dates before
  the cutover, years before 1, five-digit years, NaN and the infinities, and
  `ja_JP@calendar=japanese`): another calendar (`th_TH`, `fa_IR`), another numbering system
  (`ar_EG`), an empty or unknown identifier, a year before 1 in a locale other than `en_US`,
  and a zone without a long name in the locale's data other than the one row. Each is one probe
  with the default zone set to UTC and the input named here.
- `TimeInterval`, `NSDate`, and the conformances `Sendable` and `ReferenceConvertible` have only
  their compile probes; a type alias for `Double` has no behavior of its own, and the class has
  its own area.
- `timeIntervalSince(_:)` with no date, which [since] calls undefined: the Swift signature takes
  a `Date` and cannot express it.
- The current date and time itself, by the section "The clock".
- The tie of A25, an instant exactly half a millisecond below a second's end, which a binary
  `Double` from 2001 rarely holds: Nashi rounds half away from zero. Inputs that would settle it:
  -0.0005 and 0.0005 seconds from 1970 (`Date(timeIntervalSince1970:)`), the `Double` values
  nearest to half a millisecond on each side of 1970.
- `NSDate` equality of 0.0 against -0.0 (Nashi answers equal, with equal hashes). Two NaN dates
  are equal: `docs/spec/Foundation/ValueClasses.md`, T7.

## Probes

361 probes: 294 public and 67 holdout (18.6%). Every entry of `api-docs` has one compile probe
(`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`), 50 in all, each
public, except the five bridging entries of "Scope": their names are underscored, not public
API, and a probe may not call them (PROMPT.md §2.3a), so they stay without one. Every member, operator, and conformance other than those under "Not probed" has at
least three public behavior probes (normal, boundary, interaction with another API).

A compile probe records one value because a probe that records nothing stops the run. The four
that bind a key path to an instance property record whether the key path is writable, which is
how a probe tells a getter from a stored `var`. `compile_now` and
`compile_static_timeIntervalSinceReferenceDate` name the clock members inside a function they
never call, so that they record no time.

The holdout holds three combined compile probes and 57 behavior probes. Each observes a
behavior that a public probe also observes, with other inputs: the two fixed-epoch initializers
and `init(timeInterval:since:)`, the clock members (brackets and signs), the distant dates, the
instance intervals and the 1970 constant, `timeIntervalSince(_:)`, `distance(to:)`,
`advanced(by:)`, strides, the six ways of moving a date, the five comparison operators and
`compare(_:)`, `description` (ordinary dates, fractions, old and out-of-range dates, a default
time zone), `description(with:)` (nil, a locale, two defaults), `debugDescription`, the mirror,
hashing, and JSON encoding and decoding.

Added 2026-12-07, 23 public and 6 holdout:
- Compile: `compile_conforms_nsdate_nscopying`, `compile_nsdate_copy_with`,
  `compile_class_nstimezone`, `compile_nstimezone_default` (the last names the getter and the
  setter inside closures it never calls, so it reads no system zone).
- `NSTimeZone.default`, each setting named zones and putting the earlier value back: a value
  set is the value read (`nstimezone_default_set_then_read`), the last of several sets wins
  (`nstimezone_default_last_set_wins`), a fixed-offset zone (`nstimezone_default_fixed_offset`),
  the value read first can be set again (`nstimezone_default_restore`), and whether
  `TimeZone.current` and a `DateFormatter` made later follow it
  (`nstimezone_default_followed_by_time_zone_current`,
  `nstimezone_default_followed_by_date_formatter`). The last two set two zones in turn and
  record only whether both were followed, which is false whatever the system zone is when they
  are not (R20).
  `nstimezone_default_followed_by_date_formatter` was the first probe of this area that names a
  class of another area (`Foundation/DateFormatter`, a later item of `BACKLOG.md`). It stays
  here, not moved: the behavior it observes is what setting `NSTimeZone.default` does, the
  setter this area declares, and the interaction probe its three public behavior probes need
  besides the direct reads. It touches only `DateFormatter()` and the `timeZone` getter, so the
  target needs no more of that class than the declaration under "Declarations"; everything else
  of `Formatter` and `DateFormatter` waits for their area, whose probes
  (`timeZone_default_is_current`, `timeZone_set_nil` and the rest) judge it. That area's item
  must keep `DateFormatter.timeZone` at creation equal to `NSTimeZone.default` (A18) when it
  replaces the partial declaration, or this probe regresses.
- `NSDate.copy(with:)`, on an `NSDate()` whose value is never recorded: the copy is an `NSDate`
  (`nsdate_copy_is_nsdate`), whether it is the receiver itself (`nsdate_copy_same_object`),
  `copy()` against `copy(with: nil)` (`nsdate_copy_default_zone`), and through an `NSCopying`
  existential (`nsdate_copy_through_nscopying`).
- The open questions of "Not probed" on `description`: the Julian leap day of 1500
  (`description_julian_leap_day`), and where the text turns empty, with the inputs named there
  (`description_year_digit_limit`, `description_integer_limit`, `description_powers_of_ten`).
- `description(with:)` with `en_US` under a UTC default for NaN and the infinities, dates before
  the cutover, years before 1, five-digit years, and `ja_JP@calendar=japanese` across the era
  change of 1 May 2019 (`description_with_locale_nonfinite`,
  `description_with_locale_before_gregorian`, `description_with_locale_before_year_one`,
  `description_with_locale_five_digit_year`, `description_with_locale_japanese_calendar`).

The holdout adds six behavior probes; each observes, with other inputs, a behavior that a
public probe listed above observes.

Added 2026-12-08, 11 public, for the open questions of the review (each listed under
"Unspecified: confirm with a probe" with the readings it tells apart):
- `<=` and `>=` through the `Comparable` witness with NaN (`less_or_equal_nan_generic`,
  `greater_or_equal_nan_generic`), `ClosedRange` and `Range` `contains` and `~=` with a NaN date
  (`closed_range_contains_nan`, `range_contains_nan`).
- `description` of 1500-02-19 and of the Julian 28 and 29 February and 1 March of year 0
  (`description_julian_year_zero`), and within half a millisecond below a second's end on
  both sides of 2001 (`description_millisecond_below_second`).
- `description(with:)` with the keywords `rg`, `numbers` and `hours`
  (`description_with_locale_keyword_rg`, `description_with_locale_keyword_numbers`,
  `description_with_locale_keyword_hours`).
- A `DateFormatter` made before `NSTimeZone.default` is set, and `timeZone = nil` while a
  default is set (`nstimezone_default_followed_by_earlier_date_formatter`,
  `nstimezone_default_followed_by_date_formatter_nil_zone`); like
  `nstimezone_default_followed_by_date_formatter` they touch only `DateFormatter()` and the
  `timeZone` getter and setter, and they stay here for the reason given for it.

Added 2026-12-08, 9 public and 1 holdout, for the review's findings on bridging and on NaN
bounds (each listed under "Unspecified: confirm with a probe"):
- `as` between `Date` and `NSDate`, `Any`, `NSDate?` and `[NSDate]`, always read back as `Date`
  (`bridge_nsdate_round_trip`, `bridge_nsdate_round_trip_nan`,
  `bridge_nsdate_round_trip_extremes`, `bridge_nsdate_equal_after_round_trip`,
  `bridge_nsdate_conditional_from_any`, `bridge_nsdate_optional_nil`, `bridge_nsdate_array`).
- `Range` and `ClosedRange` made with a NaN bound (`range_nan_lower_bound`,
  `closed_range_nan_upper_bound`).
- The holdout probe observes the round trip and the conversion from `Any` with other inputs.

Added 2026-12-08, 3 public, for the inputs "Not probed" named: the neighbours of ICU's text
limits (`description_text_limit_neighbours`), rounding in `description(with:)`
(`description_with_locale_rounds_to_millisecond`), and `isEqual` and `hash` of bridged `NSDate`
objects (`bridge_nsdate_objects_equal`). Answered: A30, A31, A32.

No probe depends on the locale default, the network, random numbers, or the file system. Twenty-five
public and seven holdout probes set `NSTimeZone.default` [TZ] to a zone they name and put the
earlier value back before they return (`compile_nstimezone_default` names the setter and never
calls it); no other probe is affected by the default time zone
unless the goldens of `description_ignores_default_time_zone` and
`description_with_nil_default_time_zone` show otherwise.

## Declarations

Since `M4/foundation-value-types` (ADR-0041) the target's `Foundation` exports swift-foundation,
whose `Date` is [OSS] compiled without the framework parts. This item lists the area in
`conformance/TARGET_AREAS.txt`; what [OSS] leaves to the framework build is declared under
`Sources/Foundation/Date/`; `NSDate.copy(with:)`, `NSTimeZone.default` (A18, A19) and the
bridging members (as [OSS] states them, "Not probed") are implemented, `customPlaygroundQuickLook`
stays a trap:

| File | Declares | Needed by |
|---|---|---|
| `NSDate.swift` | `NSDate`, a subclass of `NSObject` that is `NSCopying`; `copy(with:)`; the other members are of the area `Foundation/ValueClasses` [NSDate] | `compile_class_nsdate`, `compile_conforms_reference_convertible` |
| `NSTimeZone.swift` | `NSTimeZone`, a subclass of `NSObject`; `class var default: TimeZone { get set }` | the twenty-five public probes that set the default zone |
| `../ValueTypes/Essentials/DateFormatter.swift`, `../ValueTypes/Essentials/Formatter.swift` (in FoundationEssentials, where `Foundation/JSONEncoder` puts them) | `Formatter` and `DateFormatter`; `DateFormatter.timeZone` reads `NSTimeZone.default` while no zone is set (A18, A27); the members those files leave undeclared belong to the area `Foundation/DateFormatter` | `nstimezone_default_followed_by_date_formatter`, `nstimezone_default_followed_by_earlier_date_formatter`, `nstimezone_default_followed_by_date_formatter_nil_zone` (the cross-area probes; see "Probes"); the last needs the `timeZone` setter with `nil` |
| `ThirdParty/swift-foundation/Sources/Foundation/DateBridging.swift`, adapted from [OSS] | `extension Date: ReferenceConvertible` with `ReferenceType = NSDate` and the four bridging members; what an `NSDate` is inside `AnyHashable` | `compile_conforms_reference_convertible` |
| `DatePlayground.swift` | `customPlaygroundQuickLook`, deprecated with a message of Nashi's own | `compile_customPlaygroundQuickLook` |

Not declared: the conformance of `Date` to the standard library's deprecated
`_CustomPlaygroundQuickLookable`, which [OSS] states for the framework (`docs/known-gaps.md`);
the other members of `NSTimeZone`.

## For the implementer

What the public probes of the area need beyond the declarations, each from the item above it
names. The first three change behavior of [OSS] as it is built for the target, whose own text
says where it parts from the framework:

- A7: `<=` and `>=` must answer as the default of `Comparable` does. [OSS] declares both with
  the `Double` comparison. Taking them out also changes the comparisons [OSS]'s own code makes
  on dates: the concrete `<=` and `>=`, and `max`, `ClosedRange.contains` and the like, which go
  through the witness that A23 records. No golden says what the framework's own code does with
  a NaN date (the precondition of `DateInterval(start:end:)`, the validity of a date for the
  calendar, the Gregorian cutover, the time-zone rules), so the code of the package keeps
  upstream's `Double` comparison through helpers of its own; only the client sees the defaults.
  The construction of a `Range` or `ClosedRange` from dates inside [OSS] (`DateInterval.range`,
  the search range of a recurrence) checks its bounds with the witness and so no longer ends
  the process for a NaN bound; no public path of this area hands it one (they are members of
  `DateInterval` and `Calendar`; "Not probed" gives the inputs for those areas). A range the
  client makes with a NaN bound goes through the same witness (`range_nan_lower_bound`,
  `closed_range_nan_upper_bound`).
- A10 to A15: `description`. [OSS] says in a comment that the framework's text comes from a
  fixed pattern of extended year, month, day, hour, minute and second with the literal `+0000`,
  and outside the framework it formats with the C library instead, answers a fixed
  placeholder text outside the two distant dates, and converts the interval to the C
  library's integer time. The goldens ask for the Julian calendar before 15 October 1582
  (A11, A12), a signed year padded to four digits (A12), text beyond both distant dates (A12,
  A13), the floor of a negative fraction (A10) and the empty string for A14.
  `debugDescription` follows `description` in [OSS] already.
- A16, A17: `description(with:)`. [OSS-L] returns `description` for every argument outside the
  framework; that is A16, and A17 asks for the locale's text in `NSTimeZone.default`.
- `NSTimeZone.default`: [TZ] says a value set replaces any set before, and that with none set
  it is the system's zone, or GMT when that cannot be found. [OSS-TZ] keeps a default time zone
  for exactly this property (its own comment names the Objective-C setter) and offers it to a
  sister library through an underscored SPI property; whether the target's build can reach it
  is for the implementer to find, and the probes only need a value set to be the zone A17
  formats in and the value read first to be settable again.
- The two compile probes need only the declarations; `customPlaygroundQuickLook` may stay a
  trap (it is deprecated and does not count in the coverage). The bridging members may not:
  with the conformance, every `Date` that crosses to Objective-C (into an `NSDictionary`, as
  `Dictionary.fileCreationDate()` reads it back) goes through them, so they have the bodies
  [OSS] gives, and `NSDate` keeps the instant they carry.
- Nothing may branch on the probed instants (§2.3.1): the calendar of A11 and A12 is one rule,
  and the texts of A17 come from locale data.
- A new directory under `Sources/Foundation/` may need naming where the framework's sources
  are listed for the build; this memo's author ran no build.
