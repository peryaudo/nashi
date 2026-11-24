<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Date

Spec memo for the value type `Date` (PROMPT.md §7.6 step 2). Every statement is an own-words
summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each
such item names the public probes that ask the oracle. Probe names are relative to
`conformance/probes/Foundation/Date/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time.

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

## Scope

In this area, 46 entries of `api-docs/Foundation.json` with `"area": "Foundation/Date"`:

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
- The members of `NSDate`, and bridging with `as`, which needs the Objective-C layer (M4).
  `ReferenceConvertible` is checked only for the conformance and for `ReferenceType` being
  `NSDate`.
- The members of the inputs the probes use: `ComparisonResult` [CR], `Locale`, `TimeZone`,
  `NSTimeZone.default` [TZ], `JSONEncoder`, `JSONDecoder`. A difference in those shows up here
  too.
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

Each item is followed by the public probes that record it.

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

Comparison
- NaN on either side of each operator, and `!=`: `equal_nan`, `less_nan`, `greater_nan`,
  `less_or_equal_nan`, `greater_or_equal_nan`.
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

## Not probed

- `customPlaygroundQuickLook` [quick] has only its compile probe: it is deprecated, counts for
  nothing in the coverage of PROMPT.md §7.5 item 4, and its value is text formatted with the
  defaults of the locale.
- `TimeInterval`, `NSDate`, and the conformances `Sendable` and `ReferenceConvertible` have only
  their compile probes; a type alias for `Double` has no behavior of its own, and the class has
  its own area.
- `timeIntervalSince(_:)` with no date, which [since] calls undefined: the Swift signature takes
  a `Date` and cannot express it.
- The current date and time itself, by the section "The clock".

## Probes

308 probes: 248 public and 60 holdout (19.5%). Every entry of `api-docs` has one compile probe
(`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`), 46 in all, each
public. Every member, operator, and conformance other than those under "Not probed" has at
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

No probe depends on the locale default, the network, random numbers, or the file system. Nine
public and four holdout probes set `NSTimeZone.default` [TZ] to a zone they name and put the
earlier value back before they return; no other probe is affected by the default time zone
unless the goldens of `description_ignores_default_time_zone` and
`description_with_nil_default_time_zone` show otherwise.

## Declarations

`Package.swift` has no `Foundation` target, so this is a baseline area (PROMPT_AMENDMENTS
item 24, ADR-0018): nothing under `Sources/` declares this API, and the probes judge the
toolchain's Foundation on Linux.
