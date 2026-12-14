<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ISO8601DateFormatter

Spec memo for the class `ISO8601DateFormatter` and its nested option set `Options`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item names the public probes
that ask the oracle. Probe names are relative to
`conformance/probes/Foundation/ISO8601DateFormatter/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `B` stands for
`https://developer.apple.com/documentation/foundation/iso8601dateformatter`.

| Tag | Page |
|---|---|
| [I] | B |
| [init] | B/init() |
| [fo] | B/formatoptions |
| [tz] | B/timezone |
| [str] | B/string(from:) |
| [date] | B/date(from:) |
| [cls] | B/string(from:timezone:formatoptions:) |
| [O] | B/options |
| [Oraw] | B/options/init(rawvalue:) |
| [Oc] | the 14 constant pages B/options/`<name>`: withyear, withmonth, withweekofyear, withday, withtime, withtimezone, withspacebetweendateandtime, withdashseparatorindate, withcolonseparatorintime, withcolonseparatorintimezone, withfulldate, withfulltime, withinternetdatetime, withfractionalseconds |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |
| [sa] | https://developer.apple.com/documentation/swift/setalgebra/init() |
| [F] | https://developer.apple.com/documentation/foundation/formatter (fetched 2026-12-08: members, superclass `NSObject`, conformances, availability) |
| [Fc] | https://developer.apple.com/documentation/foundation/formatter/init(coder:) (fetched 2026-12-08) |
| [sec] | https://developer.apple.com/documentation/foundation/nssecurecoding (availability and member list) |

## Scope

In this area, 41 entries of `api-docs/Foundation.json` with
`"area": "Foundation/ISO8601DateFormatter"`:

- the class `ISO8601DateFormatter` [I] and the six members its page lists apart from the option
  set: `init()`, the properties `formatOptions` and `timeZone`, the instance methods
  `string(from:)` and `date(from:)`, and the type method `string(from:timeZone:formatOptions:)`;
- the nine conformances [I] lists: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `NSSecureCoding`;
- `ISO8601DateFormatter.Options` [O] with its 14 constants [Oc], `init(rawValue:)` [Oraw],
  `rawValue` [raw] and `init()` [sa] as requirements of `RawRepresentable` and `SetAlgebra`
  (`requirementOf`), and the conformances `BitwiseCopyable`, `Equatable`,
  `ExpressibleByArrayLiteral`, `OptionSet`, `RawRepresentable`, `Sendable`, `SetAlgebra`.

Not in this area, and not added to `api-docs` by it:

- `Formatter`, the superclass [I]: `api-docs` holds it, `Formatter.Context` and, from this
  item, `Formatter.init(coder:)` [Fc], all under the DateFormatter area. The other members of
  [F] (`string(for:)`, `attributedString(for:withDefaultAttributes:)`, `editingString(for:)`,
  `getObjectValue(_:for:errorDescription:)`, the two `isPartialStringValid` methods, and the
  nested types `Context` and `UnitStyle`) are left to Foundation/DateFormatter, whose probes use
  them; no probe of this area names one. The probes use `copy()`, `isEqual(_:)`, `hash`, and
  the keyed archiver as inputs only. See "Declarations" for what the target needs of the class.
- `SendableMetatype`, which [O] also lists: a marker protocol without members, left out as in
  the other Foundation areas.
- The other requirements of `SetAlgebra` and `OptionSet` (`contains`, `union`, `insert`, and so
  on): the standard library's. The `Options_*` probes use them as inputs.
- `Date.ISO8601FormatStyle`, which [I] recommends for Swift code: an area of its own. One probe
  sets its default output beside this class's.
- The probes take `TimeZone`, `Date`, `Calendar`, `DateFormatter`, `JSONEncoder`, `JSONDecoder`,
  `NSKeyedArchiver`, and `NSKeyedUnarchiver` as inputs, so a difference in those types shows up
  here too.

Availability as the pages state it: the class and its members from iOS 10.0; `Options` and its
`init(rawValue:)` are listed from iOS 2.0 on their own pages, earlier than the class, and
`api-docs` records what those pages state; `withFractionalSeconds` from iOS 11.0. Nothing in
the area is deprecated.

## Documented behavior

Class [I]
- A `Formatter` subclass that writes dates as ISO 8601 text and reads such text back into
  dates. Available from iOS 10.0.
- The page points Swift code to `ISO8601FormatStyle` as the alternative.

`init()` [init]
- The designated initializer. A new formatter uses the GMT time zone and the RFC 3339 format,
  given as the pattern `yyyy-MM-dd'T'HH:mm:ssZZZZZ`, and its options are
  `withInternetDateTime`, `withDashSeparatorInDate`, `withColonSeparatorInTime`, and
  `withTimeZone` (`init_default_formatOptions_members`, `init_default_timeZone`,
  `init_default_matches_documented_pattern`, `init_instances_independent`).

`formatOptions` [fo]
- Read-write, of type `Options`. The options choose which of the forms the standard allows is
  written and read (`formatOptions_set_get`, `formatOptions_change_applies_to_next_string`,
  `formatOptions_change_applies_to_next_parse`, `formatOptions_leaves_timeZone`).
- The page's table gives six combinations with the text each stands for, all for one day in
  June 2016 (taken here as the instant 2016-06-13T16:00:00Z):
  - full date with dash separator: `2016-06-13` (`formatOptions_example_date_with_dashes`);
  - internet date time: `2016-06-13T16:00:00+00:00`
    (`formatOptions_example_internet_date_time`; see U1);
  - full date, full time, space between date and time: `20160613 160000`
    (`formatOptions_example_space_between_date_and_time`; see U2);
  - year, week of year, dash separator: `2016-W24` (`formatOptions_example_week_of_year`);
  - the same with day: `2016-W24-1` (`formatOptions_example_week_with_weekday`; see U5);
  - year, day, dash separator: `2016-165` (`formatOptions_example_ordinal_day`).
- Assigning the property again may be costly, because internal state may be rebuilt.

`timeZone` [tz]
- Read-write, declared `TimeZone!`. The zone used both to write and to read; GMT when none
  has been given (`timeZone_set_get`, `timeZone_shifts_wall_clock`,
  `timeZone_used_for_parse_without_zone`, `timeZone_leaves_formatOptions`,
  `timeZone_change_applies_to_next_string`). Assigning it may be costly for the same reason.

`string(from:)` [str]
- Returns the ISO 8601 text of the date (`string_from_reference_date`,
  `string_from_before_reference_date`, `string_from_leap_day`,
  `string_from_last_second_of_year`, `string_from_same_instant_two_zones`).

`date(from:)` [date]
- Returns the date the ISO 8601 text stands for, or `nil` when no valid date is found in it
  (`date_from_z_designator`, `date_from_empty_string`, `date_from_unparsable_text`,
  `date_from_same_text_twice`, `string_from_round_trips_through_date_from`).

`string(from:timeZone:formatOptions:)` [cls]
- A type method; `formatOptions` has the default value `[]`. It gives the text a formatter set
  up with that time zone and those options would give. The page's example sets a new formatter
  beside a call with GMT and the four default options and says the two texts are the same
  (`classString_matches_configured_formatter`, `classString_time_zone_shifts_wall_clock`,
  `classString_week_date`, `classString_fractional_seconds`).

`Options` [O], [Oraw], [raw], [sa]
- An option set with the raw type `UInt`; `init(rawValue:)` is not failable
  (`Options_init_rawValue_round_trip`, `Options_init_rawValue_from_constant_equals_constant`,
  `Options_init_rawValue_zero`). A value made from a raw value has that raw value [raw]
  (`Options_rawValue_of_union`, `Options_rawValue_of_empty`). `init()` makes the empty set,
  the same as an empty array literal [sa] (`Options_init_is_empty`,
  `Options_init_then_insert_builds_default`, `Options_equality`).

The constants [Oc]
- `withYear`: the year is written. With `withWeekOfYear` it is the year of the week
  (pattern `YYYY`), otherwise the calendar year (`yyyy`) (`withYear_alone_string`,
  `withYear_with_week_is_week_year`, `withYear_without_week_is_calendar_year`).
- `withMonth`: the month, as `MM` (`withMonth_alone_string`, `withMonth_with_year_string`,
  `withMonth_with_year_without_dash`).
- `withWeekOfYear`: the week of the year as `ww`, preceded by the letter `W`
  (`withWeekOfYear_alone_string`, `withWeekOfYear_one_digit_week_is_padded`,
  `withWeekOfYear_week_53`).
- `withDay`: the day. With `withMonth` it is the day of the month (`dd`); with
  `withWeekOfYear` the day of the week (`ee`); otherwise the day of the year (`DDD`)
  (`withDay_with_month_is_day_of_month`, `withDay_with_week_is_weekday`,
  `withDay_alone_string`). The page puts the month rule first
  (`withDay_with_month_and_week`).
- `withTime`: the time, as `HH:mm:ss` (`withTime_alone_string`,
  `withTime_with_colon_separator`, `withTime_midnight`, `withTime_follows_formatter_zone`;
  see U3).
- `withTimeZone`: the time zone, as `ZZZZZ` (`withTimeZone_zero_offset_without_colon`,
  `withColonSeparatorInTime_leaves_zone`, `withTimeZone_absent_leaves_no_designator`; see U1,
  U4, and U10 for the option on its own).
- `withSpaceBetweenDateAndTime`: a space in place of the `T` between date and time
  (`withSpaceBetweenDateAndTime_string`, `withSpaceBetweenDateAndTime_round_trip`,
  `date_from_space_separator_option`).
- `withDashSeparatorInDate`: a dash between the fields of the date
  (`formatOptions_example_date_with_dashes`, `withDashSeparatorInDate_leaves_time`).
  `withDashSeparatorInDate_absent` names year, month, and day singly, because `withFullDate`
  brings the dash with it (see below).
- `withColonSeparatorInTime`: a colon between the fields of the time
  (`withTime_with_colon_separator`, `withColonSeparatorInTime_leaves_zone`).
  `withColonSeparatorInTime_absent_with_date` names `withTime` and `withTimeZone` singly,
  because `withFullTime` brings both colons with it (see below).
- `withColonSeparatorInTimeZone`: a colon inside the time zone
  (`withColonSeparatorInTimeZone_with_zone`, `withColonSeparatorInTimeZone_leaves_time`,
  `withColonSeparatorInTimeZone_zero_offset`).
- `withFullDate`: year, month, and day; said to be the same as naming those three
  (`withFullDate_string`, `withFullDate_parts`, `withFullDate_matches_listed_parts`,
  `withFullDate_parse`). Oracle observation, against the page: the golden of
  `withFullDate_parts` shows that the option also contains `withDashSeparatorInDate` and does
  not equal the three listed (see U17). A probe that needs a date without dashes therefore
  names `withYear`, `withMonth`, and `withDay` and never `withFullDate`.
- `withFullTime`: hour, minute, and second (`withFullTime_alone_string_gmt`,
  `withFullTime_parts`, `withFullTime_with_both_colon_separators`; see U2). Oracle
  observation: the golden of `withFullTime_parts` shows that the option equals `withTime`,
  `withTimeZone`, and both colon options together. A probe that needs a time or a zone without
  colons therefore names `withTime` and `withTimeZone` and never `withFullTime`.
- `withInternetDateTime`: the RFC 3339 form; said to be the same as naming `withFullDate`,
  `withFullTime`, and the three separator options for the date, the time, and the time zone
  (`withInternetDateTime_string_offset`, `withInternetDateTime_parts`,
  `withInternetDateTime_matches_listed_parts`, `withInternetDateTime_parse`).
- `withFractionalSeconds` (iOS 11.0): its page carries only the summary of
  `withColonSeparatorInTimeZone`, so nothing about fractions is documented; see U12.

## Unspecified: confirm with a probe

Each item states the answers the pages leave open and the public probes whose recorded value
tells them apart. Where a page contradicts another, the golden decides (PROMPT.md §3).

U1. How an offset of zero is written. The table of [fo] shows `+00:00` for the internet form;
  RFC 3339 also allows `Z`.
- `init_default_string_documented_instant` and `formatOptions_example_internet_date_time`
  format the table's instant in GMT: the text ends in `Z` or in `+00:00`.
- Without the zone's colon option: `withTimeZone_zero_offset_without_colon` formats in GMT
  with `withTime` and `withTimeZone` only (`160000Z` or `160000+0000`), and
  `withTimeZone_zero_offset_without_colon_after_date` and
  `withColonSeparatorInTime_absent_with_date` do so after a date. With the colon option:
  `withColonSeparatorInTimeZone_zero_offset`. `withTimeZone_alone_string_gmt` does not settle
  this: an option list of `withTimeZone` alone gives the empty string (U10).
- Whether that form belongs to the zone named GMT or to any zone whose offset is zero at the
  instant: `timeZone_zero_offset_fixed_zone` (a zone made from zero seconds),
  `timeZone_zero_offset_named_zone` (London in winter).

U2. Whether `withFullTime` writes the time zone. Its page names hour, minute, and second only
  and the table's row for it shows no zone; `withInternetDateTime`, which is said to consist
  of it, shows one.
- `formatOptions_example_space_between_date_and_time` and `withFullTime_alone_string_gmt`
  (text with or without a zone designator at the end), `withFullTime_alone_string_offset`
  (a zone nine hours east, so that a designator cannot be mistaken for anything else),
  `withFullTime_parts` (whether the set contains `withTime`, `withTimeZone`, and the colon
  options).
- Reading text that has no zone with it: `withFullTime_text_without_zone_parse`, whose text
  has the dashes and colons the options contain and lacks the zone only.

U3. Whether `withTime` alone writes colons. Its page gives the pattern with colons, yet the
  colon is an option of its own, and the table's `160000` has none.
- `withTime_after_date_has_t` formats with `withFullDate` and `withTime` (the time is
  `160000` or `16:00:00`), and `withColonSeparatorInTime_absent_with_date` adds the zone;
  `withTime_with_colon_separator` is the same time with the colon option.
  `withTime_alone_string` does not settle this: `withTime` alone gives the empty string (U10).

U4. Whether `withTimeZone` alone writes a colon in a non-zero offset. Its page gives `ZZZZZ`,
  the pattern with a colon, yet the colon is an option of its own.
- `withColonSeparatorInTime_leaves_zone` formats nine hours east of GMT with `withTime`,
  the time's colon option, and `withTimeZone` (the offset is `+0900` or `+09:00`), and
  `withTimeZone_after_date_only` does so after a date; `withColonSeparatorInTimeZone_with_zone`
  is the same with the zone's colon option, and `withColonSeparatorInTimeZone_leaves_time`
  shows whether that option touches the time. `withTimeZone_alone_string_offset` and
  `withTimeZone_alone_string_negative_offset` do not settle this: `withTimeZone` alone gives
  the empty string (U10).

U5. The width of the weekday. [Oc] gives `ee`, two digits; the table of [fo] shows `2016-W24-1`.
- `formatOptions_example_week_with_weekday` formats the table's Monday: `-1` or `-01`.
- Which of the two is read back: `date_from_week_date`, `date_from_week_date_one_digit_weekday`.

U6. Which day of the week is number 1.
- `string_from_weekday_sunday` formats a Sunday: 7 when weeks start on Monday, 1 when they
  start on Sunday. `date_from_week_date_sunday` reads day 7 of a week, which is that week's
  Sunday under the first reading and its Saturday under the second.

U7. Which rule decides the week number and the year of the week.
- `string_from_week_year_at_new_year` formats 1 January 2016, a Friday: week 53 of 2015 when
  the first week needs four days and starts on Monday, week 1 of 2016 when one day is enough.
  `string_from_week_year_at_end_of_december` formats 31 December 2018, a Monday: week 1 of
  2019 under the first rule. `withYear_with_week_is_week_year` and `withWeekOfYear_week_53`
  record the same without the weekday; `string_from_week_fields_beside_iso8601_calendar` sets
  the text beside the fields of the ISO 8601 calendar for a Sunday that is 1 January.

U8. Field widths at the edges.
- Day of the year below 100: `string_from_ordinal_day_padding`; its largest value:
  `string_from_ordinal_day_last_of_leap_year`.
- Years below 1000 and below 100 (zero padded, or as short as the number):
  `string_from_year_below_1000`, `string_from_year_below_100`; a year of five digits:
  `string_from_year_five_digits`. `string_from_distant_future` stays at four digits
  (oracle observation: "4001-01-01T00:00:00Z").

U9. Dates before the Gregorian calendar was introduced, and before year 1.
- `string_from_before_gregorian_cutover` formats the instant that is 1 March 1500 when the
  Gregorian rules are carried backwards; a calendar that switches to Julian dates prints a day
  in February. `date_from_before_gregorian_cutover` reads that text back.
- `string_from_distant_past` formats `Date.distantPast`; oracle observation: its golden is
  the first instant of year 1 (`0001-01-01T00:00:00Z`), so it is the edge and not beyond it.
- Before that edge: `string_from_day_before_year_one` formats the instant one day earlier
  (year `0000`, year `0001` of the era before, or a signed year, each with 31 December), and
  `string_from_second_year_before_year_one` the instant 400 days earlier, which lies in the
  year before that one (`-0001`, `0002`, or `-0002`), so that the two goldens together show
  how years below 1 are numbered and whether a sign is written.
- Reading such years: `date_from_year_zero`, `date_from_year_negative`.

U10. Combinations of options that no page describes.
- One date or time component alone: `withYear_alone_string`, `withMonth_alone_string`,
  `withWeekOfYear_alone_string`, `withDay_alone_string`, `withTime_alone_string`,
  `withTimeZone_alone_string_gmt`, `withTimeZone_alone_string_offset`,
  `withTimeZone_alone_string_negative_offset`: the text of that component, or the empty
  string.
- A separator option without the component it separates: `withDashSeparatorInDate_alone_string`,
  `withColonSeparatorInTime_alone_string`, `withColonSeparatorInTimeZone_alone_string`,
  `withSpaceBetweenDateAndTime_alone_string`, `withFractionalSeconds_alone_string`; a dash
  option with one date field: `withDashSeparatorInDate_single_date_field`.
- A date without its year: `withYear_omitted_from_date`.
- Month and week together: `withMonth_with_week_of_year`, `withDay_with_month_and_week`,
  `withInternetDateTime_with_week_of_year`.
- A week date without dashes (whether `W` still separates): `withWeekOfYear_without_dash`.
- A zone after a date without a time: `withTimeZone_after_date_only`.
- The space option when the date or the time is missing:
  `withSpaceBetweenDateAndTime_without_time`, `withSpaceBetweenDateAndTime_without_date`.

U11. The empty option set, which is the default argument of the type method [cls].
- `formatOptions_empty_string` and `classString_default_formatOptions_argument`: the empty
  string, or some default form. `formatOptions_empty_date_from` reads the empty string and an
  internet date time with it. `Options_init_on_formatter_matches_empty_literal` compares
  `Options()` with `[]` on a formatter.

U12. `withFractionalSeconds`.
- How many digits and which separator: `withFractionalSeconds_half_second`; whether a whole
  second gets them too: `withFractionalSeconds_whole_second`.
- Cut off or rounded: `withFractionalSeconds_digits_past_milliseconds` formats fractions of
  .1234 and .1236, which differ in the third digit only when rounded;
  `withFractionalSeconds_just_below_next_second` formats .9996, which stays in its second when
  cut off and reaches the next when rounded.
- Before the reference date, where the interval is negative:
  `withFractionalSeconds_before_reference_date`.
- With a time that has no colons: `withFractionalSeconds_time_without_colons` (`withFullDate`,
  `withTime`, `withTimeZone`, and the option, so that neither colon option is present) and
  `withFractionalSeconds_time_only_without_colons` (`withTime` and the option only). With no
  time at all: `withFractionalSeconds_without_time`.
- Whether text and date survive a round trip: `withFractionalSeconds_round_trip`.
- Without the option, whether the fraction is dropped or rounds the second:
  `string_from_fraction_dropped_without_option` formats .25 and .75 past one second (the same
  second twice, or two different ones), and
  `string_from_fraction_before_reference_date_without_option` does so on the other side of
  the reference date.

U13. Offsets that are not whole hours, and offsets that change with the date.
- `timeZone_half_hour_offset`; `timeZone_daylight_saving_northern` (one zone, a summer and a
  winter instant).
- A zone made from a number of seconds that is not a whole minute:
  `timeZone_offset_with_seconds` and `timeZone_negative_offset_with_seconds` ask for 3723
  seconds east and west and record the offset the zone then reports beside the text. Oracle
  observation: the text and its wall clock are those of a zone 3720 seconds away, so the
  seconds are lost when the zone is made and these two probes say nothing about what the
  formatter does with them.
- An offset that has seconds when the formatter gets it (written, dropped, or rounded, and
  whether the wall clock moves by the whole offset): `timeZone_named_zone_offset_with_seconds`
  uses Kolkata in 1880 and `timeZone_named_zone_negative_offset_with_seconds` Monrovia in
  1970, years in which the time zone database gives those places offsets with seconds (east
  5 h 21 min 10 s, west 44 min 30 s; the second rounds up to the minute where the first rounds
  down). Each records the zone's `secondsFromGMT(for:)` at the instant beside the text, so the
  golden shows whether the zone kept its seconds and, if so, what the formatter wrote.

U14. The time zone when none is set.
- `init_default_timeZone` records whether the property is `nil` on a new formatter, its
  identifier, and its offset. `timeZone_set_nil` assigns `nil` after another zone: the
  property reads `nil` or a zone, and the text is in GMT or in the zone assigned before.

U15. Whether the date fields are those of the formatter's zone.
- `timeZone_date_fields_follow_zone` formats a Sunday evening in GMT that is Monday morning in
  the formatter's zone, as a week date; `withFullDate_string` and
  `classString_date_only_in_zone` format an instant whose calendar day differs between GMT
  and the zone.

U16. The default options as a value. [init] lists four options, of which the first is said by
  [Oc] to include two of the others.
- `init_default_formatOptions_equals_documented_list` records whether the default equals the
  four listed, whether it equals `withInternetDateTime` alone, and its raw value;
  `init_default_formatOptions_excluded_members` records three options the list does not name.

U17. The raw values, and whether the combined options are unions of the single ones.
- `Options_raw_values_of_single_options`, `Options_raw_values_of_combined_options`,
  `Options_single_options_are_distinct_bits`.
- `withFullDate_parts`, `withFullTime_parts`, and `withInternetDateTime_parts` record whether
  each combined option equals the list its page gives and which single options it contains;
  the last also records `withTimeZone`, which [Oc] does not name for it.
  `Options_subtracting_part_of_combined_option` and
  `Options_insert_combined_option_over_one_part` take one apart and put one together.

U18. Bits that no constant names.
- `Options_init_rawValue_unlisted_bit`, `Options_init_rawValue_all_bits`: kept or dropped by
  the option set. Whether the formatter keeps such a bit is settled by oracle observation and
  stands under "Not probed": the assignment ends the process.

U19. What `date(from:)` accepts. [date] says only that the result is `nil` when no valid date
  is found. Each probe below records the instant or `nil`.
- Zone forms under the default options: `date_from_offset_with_colon`,
  `date_from_offset_without_colon_under_default`, `date_from_offset_hours_only`,
  `date_from_offset_with_seconds`, `date_from_offset_negative_zero`,
  `date_from_offset_beyond_a_day`, `date_from_missing_zone_under_default`,
  `withTimeZone_text_without_zone_parse`,
  `withColonSeparatorInTimeZone_text_without_colon_parse`. Under options without the zone's
  colon (`withYear`, `withMonth`, `withDay`, `withTime`, `withTimeZone`, and text without
  dashes or colons in date and time, so that the offset is the only thing in question):
  `date_from_offset_with_colon_when_options_have_none`,
  `date_from_offset_without_colon_matching_options`.
- A zone name in place of an offset. `date_from_zone_name_in_text` reads `GMT` and `UTC` with
  a formatter in GMT, which shows only whether such text is read at all: the instant is the
  same whether the name is honoured, any letters count as a zero offset, or the letters are
  passed over and the formatter's zone is used. `date_from_zone_name_with_offset_in_text`
  reads a January time followed by `PST` with a formatter in GMT (eight hours later when the
  name is honoured, the GMT instant otherwise), and
  `date_from_zone_name_in_text_under_other_zone` reads `GMT` with a formatter in Tokyo (the
  GMT instant when the name is honoured or stands for zero, nine hours earlier when the
  formatter's zone is used). Each also records `nil` when the text is refused.
- Whether the separators must be the ones the options name. No probe of this item uses
  `withFullDate` or `withFullTime` to stand for options without separators, because both
  contain them (see the constants).
  - Options with the separator, text without: `date_from_basic_format_under_default`,
    `withDashSeparatorInDate_text_without_dashes_parse`,
    `withColonSeparatorInTime_text_without_colons_parse`.
  - Options without the separator, text without (the form the options write):
    `date_from_basic_format_with_matching_options` (date, time, and zone),
    `date_from_basic_date_with_matching_options` (year, month, and day),
    `date_from_basic_time_and_zone_with_matching_options` (`withTime` and `withTimeZone`),
    `date_from_basic_time_and_fraction_with_matching_options` (`withTime` and
    `withFractionalSeconds`), `withTime_without_colon_parse` (a dashed date and a time
    without colons),
    `withWeekOfYear_without_dash_parse`.
  - Options without the separator, text with it: `date_from_dashes_when_options_have_none`
    (year, month, and day, dashed text), `date_from_colons_when_options_have_none`
    (`withFullDate`, `withTime`, and `withTimeZone`, text with colons in the time),
    `date_from_time_colons_with_zone_when_options_have_none` (`withTime` and `withTimeZone`,
    text with colons and `Z`), `date_from_time_colons_with_fraction_when_options_have_none`
    (`withTime` and `withFractionalSeconds`, text with colons and a fraction). Each of the
    four time-only probes of this item and the one before reads the hour 16, so a time that
    was read gives an instant 16 hours into a day and never a midnight.
  - `withTime` as the only option: `date_from_basic_time_with_matching_options` and
    `date_from_time_colons_when_options_have_none`. Oracle observation: both give the first
    instant of the year 2000 in GMT, the same value as the other one-option parses below
    (`withYear_alone_parse` and the rest), so with this option list the time in the text is
    not read at all and these two probes do not answer the separator question; `withTime`
    alone writes the empty string too (U10).
  - Options with the separator, text with it: `withFullDate_parse`, `date_from_date_only`,
    `withInternetDateTime_parse`.
  - The mark between date and time and the case of the letters:
    `date_from_space_for_t_under_default`, `date_from_t_under_space_separator_option`,
    `date_from_lowercase_designators`.
- Text with fewer or more components than the options name:
  `date_from_date_only_under_default`, `date_from_date_only_with_time_in_text`,
  `date_from_missing_seconds_under_default`.
- Fractions: with the option absent `date_from_fraction_under_default`; with the option set
  and no fraction in the text `date_from_no_fraction_under_fractional_option`; by number of
  digits `date_from_fraction_one_digit`, `date_from_fraction_three_digits`,
  `date_from_fraction_six_digits`, `date_from_fraction_nine_digits`,
  `date_from_fraction_without_digits`; digits past the third cut off or rounded
  `date_from_fraction_four_digits_cut_or_rounded` (.1236: .123 or .124) and
  `date_from_fraction_just_below_next_second` (.9996: stays in its second or reaches the
  next), which the six- and nine-digit probes cannot show because their texts give .123
  either way; a comma `date_from_fraction_comma_separator`; without a
  date `withFractionalSeconds_time_only_parse`.
- Text around the date: `date_from_leading_whitespace`, `date_from_trailing_whitespace`,
  `date_from_trailing_text`, `date_from_leading_text`.
- Field values out of range (rejected, or carried into the next unit):
  `date_from_month_thirteen`, `date_from_month_zero`, `date_from_day_zero`,
  `date_from_day_thirty_two`, `date_from_day_past_month_end`,
  `date_from_february_29_common_year` beside `date_from_february_29_leap_year`,
  `date_from_hour_twenty_four`, `date_from_hour_twenty_five`, `date_from_minute_sixty`,
  `date_from_second_sixty`, `date_from_second_sixty_one`, `date_from_week_53_of_52_week_year`
  beside `date_from_week_53_of_53_week_year`, `date_from_week_zero`,
  `date_from_weekday_eight`, `date_from_weekday_zero`,
  `date_from_ordinal_day_366_common_year` beside `date_from_ordinal_day_366_leap_year`,
  `date_from_ordinal_day_zero`.
- Field widths: `date_from_one_digit_fields`, `date_from_year_two_digits`,
  `date_from_year_below_1000`, `date_from_year_five_digits`, `date_from_ordinal_day_unpadded`,
  `date_from_week_without_w_prefix`, `date_from_non_ascii_digits`.
- What the components the text does not have are taken to be: `date_from_date_only` (the time
  of day), `timeZone_date_only_parse_is_start_of_day_in_zone` (in which zone),
  `date_from_year_and_month_only`, `withYear_alone_parse`, `withMonth_alone_parse`,
  `withDay_alone_parse`, `withWeekOfYear_alone_parse`, `date_from_week_without_weekday`,
  `date_from_time_only` and `date_from_time_only_with_zone` (which day),
  `withTimeZone_after_date_only_parse`.
- Week dates and ordinal dates: `date_from_week_date`, `date_from_week_one_of_week_year` (a
  week 1 that starts in the calendar year before), `date_from_ordinal_day`,
  `string_from_round_trips_week_date`, `string_from_round_trips_ordinal_date`.
- Text without a zone when the formatter's zone has no such wall-clock time, or has it twice:
  `date_from_daylight_gap_without_zone`, `date_from_daylight_overlap_without_zone`.
- An offset in the text against the formatter's zone: `timeZone_ignored_when_text_has_offset`.

U20. Whether the type method leaves anything behind.
- `classString_leaves_new_formatter_defaults` calls it with another zone and other options and
  then records the zone offset and the text of a new formatter.

U21. The conformances, of which [I] lists the names only.
- `NSCopying`: `copy_is_distinct_object`, `copy_keeps_settings`, `copy_is_independent`,
  `copy_original_change_leaves_copy`.
- `NSCoding` and `NSSecureCoding` [sec]: keyed archives preserve the configured options,
  the Europe/Paris zone identifier, and the week-date text
  (`coding_round_trip_formatOptions`, `coding_round_trip_timeZone`, `coding_round_trip_output`).
  The default formatter retains its options, zero offset and text
  (`coding_round_trip_default_formatter`). Secure coding is supported and restores the configured
  week-date text (`secureCoding_supportsSecureCoding`, `secureCoding_round_trip`). A secure
  archive is made successfully and yields no DateFormatter when decoded as that class
  (`secureCoding_decoding_as_other_class_fails`).
- `coding_keyed_field_types` records `NS.formatOptions` as an integer and `NS.timeZone` as an
  object reference for Europe/Paris and `[.withFullDate]`. In `coding_missing_keyed_field`, removing
  the options field decodes to raw value 0 and keeps Europe/Paris. Removing the zone field restores
  GMT and keeps raw value 275. `coding_keyed_options_replace_with_named_bit` records 275 for the
  original mask and 307 with `.withTime` added, both with Europe/Paris.
  `coding_keyed_options_bit_three` records 283 when read as a scalar by the unarchiver. Decoding
  that archive as a formatter ended the process in the oracle run described below.
- `Equatable`: by identity or by settings. `equal_fresh_formatters` and
  `equal_distinct_with_same_settings` compare two objects with the same settings,
  `equal_distinct_with_other_formatOptions` and `equal_distinct_with_other_timeZone` two that
  differ in one setting; `equal_same_instance`, `equal_copy`.
- `Hashable`: `hash_set_distinct_with_same_settings` (one member or two, and whether the hash
  values agree), `hash_set_same_instance_twice`, `hash_dictionary_key`,
  `hash_unchanged_by_setting_change`, `hash_matches_nsobject_hash`.
- `CustomStringConvertible` and `CustomDebugStringConvertible`: the shape of the text, as
  yes/no facts and not the text itself, which holds an address (`description_shape`,
  `description_matches_string_describing`, `description_differs_between_instances`,
  `description_differs_between_instances_with_same_settings`, which compares two new
  formatters so that only an address or other mark of identity can make the texts differ,
  `debugDescription_shape`, `debugDescription_matches_description`,
  `debugDescription_matches_string_reflecting`).

U22. Agreement with the neighbours that claim the same format.
- `init_default_matches_documented_pattern` and `date_from_beside_date_formatter_pattern` set
  a `DateFormatter` with the pattern of [init] beside this class, the first for writing a
  zero offset (the two differ if it is written `Z` by one and `+00:00` by the other), the
  second for reading an offset of seven hours west.
- Reading a zero offset in each of its two forms by both formatters:
  `date_from_zero_z_beside_date_formatter_pattern` (`Z`) and
  `date_from_zero_offset_beside_date_formatter_pattern` (`+00:00`).
- `string_from_matches_json_encoder_iso8601`, `date_from_beside_json_decoder_iso8601`,
  `string_from_matches_iso8601_format_style`.

## Not probed

- Dates that are not finite. If a probe for one ended the process it would get no golden
  (PROMPT.md §7.2), and no page says what should happen. The target hands such a date to ICU
  as swift-corelibs-foundation does (`CFDateFormatterCreateStringWithAbsoluteTime`) and returns
  ICU's text; the inputs that would settle it: `string(from:)` of
  `Date(timeIntervalSinceReferenceDate: .nan)`, `.infinity` and `-.infinity`, default options.
- The empty text under option sets the probes do not name. Oracle observation: `date(from: "")`
  is `nil` under `[]` (`formatOptions_empty_date_from`), the default options
  (`date_from_empty_string`), `[.withYear]` (`date_from_empty_string_year_option`), `[.withTime]`
  (`date_from_empty_string_time_option`), `[.withTimeZone]`
  (`date_from_empty_string_time_zone_option`), a separator alone
  (`date_from_empty_string_separator_only_option`), `[.withYear, .withMonth]`
  (`date_from_empty_string_year_month_option`, pattern `200101`), `[.withFullDate]`
  (`date_from_empty_string_full_date_option`, pattern `2001-01-01`) and
  `[.withInternetDateTime]` (`date_from_empty_string_internet_date_time_option`, pattern
  `2001-01-01T00:00:00Z`), whether the pattern is empty or not; the toolchain's Foundation on
  Linux reads it under `[.withYear]` as the first instant of the year 2000. The target answers
  `nil` for the empty text under every option set; the sets left unprobed (for example
  `[.withWeekOfYear, .withDay]` or `[.withFullTime]`) would settle the rest.
- The cost of assigning `formatOptions` or `timeZone` again [fo], [tz]: not a value.
- Assigning `formatOptions` a value with a bit that no constant names (see "Ended the
  process"). Oracle observation: the
  probe `formatOptions_unlisted_bit_on_formatter` (the default options with bit 20 added)
  ended the process in the simulator in oracle job `001795585648118-0ef9715b`, in the
  setter, so it got no golden and was discarded (PROMPT.md §7.2 item 5). The option set itself keeps such a bit: `Options_init_rawValue_unlisted_bit`.
- Thread safety, of which the pages say nothing.
- The text of `description` beyond the yes/no facts named under U21.
- `CVarArg`, `NSObjectProtocol`, and for `Options` `BitwiseCopyable` and `Sendable`, have a
  compile probe only: they add no behavior of this class's own.
- The members inherited from `Formatter`.

## Ended the process

- `ISO8601DateFormatter.init(coder:)` ended the simulator process in oracle job
  `001797274676967-fc88b2f3` when an `NSKeyedUnarchiver` read an archive for Europe/Paris and
  `[.withFullDate]` with bit 3 added to its options field. The initializer was constructing a new
  formatter when the options setter raised an exception, even with the decoder's failure policy
  set to `.setErrorAndReturn`. The archived mask must contain only bits covered by the named options.

- Assigning `formatOptions` a value that holds a bit outside the fourteen named options (bits
  3 and 12 and up): the simulator raised an exception in the setter (oracle job
  `001795585648118-0ef9715b`, under "Not probed"). The target ends the process there with a
  message that names the member. The option set itself keeps such a bit.

## Probes

334 public probes, and 83 holdout at the last count. Every entry of `api-docs` for the area names one
of the 35 public compile probes (`compile_*`, PROMPT.md §7.5 item 2) under `compileProbe`: one
per member, constant, type, and class conformance, and one for the conformances of `Options`.
A property's compile probe binds a `ReferenceWritableKeyPath` of the documented value type,
which checks both the type and that the property can be assigned; the implicitly unwrapped
optional of `timeZone` shows there as an optional. The type method's probe binds it with all
three arguments and calls it inside a closure without the last, which checks the default
argument. A compile probe records one value because a probe that records nothing stops the run.

Every member, every constant, `Options` with its two initializers and `rawValue`, and the
conformances `NSCopying`, `NSCoding`, `NSSecureCoding`, `Equatable`, `Hashable`,
`CustomStringConvertible`, and `CustomDebugStringConvertible` have at least three public
behavior probes (normal, boundary, interaction). Probes are named after the member or constant
they are about: `init_*`, `formatOptions_*`, `timeZone_*`, `string_from_*`, `date_from_*`,
`classString_*` for the type method, `Options_*`, and `with<Name>_*`.

Every holdout probe has a comment at its head that names one public probe. 81 of them carry
out the statements of that probe on other instants, time zones, option lists of the same
kind, or texts. The other two are compile probes, each of which binds in one function what
several public compile probes bind one by one: the first the five members of the class, its
superclass, and the conformances `NSCopying` and `NSSecureCoding` (public:
`compile_class_ISO8601DateFormatter`, the member probes, and the probes of those two
conformances), the second the 14 constants (public: one `compile_Options_*` probe per
constant). None observes a behavior that no public probe observes.

The holdout does not reach every item. It has no probe for U11 (the empty option set), U14
(the zone when none is set), U20, or U22, none for the raw values and parts of the combined
options of U16 and U17 apart from the probes that take a combined option apart or put one
together, none for years below 1000 or before year 1 (U8, U9), none for a named zone whose
offset has seconds (U13; its one probe of that item makes a zone from a number of seconds, as
`timeZone_offset_with_seconds` does, and records the text only), and of U19 none for a zone
name in the text, a time-only text under options without the time's colon, a text with
fraction digits past the third, a zero offset read beside a `DateFormatter`, minute or
second 60, week 0 or 53, weekday 0 or 8, ordinal day 0, one-digit or non-ASCII fields, or
offset forms other than with and without a colon. Of the conformances it has no probe for
`debugDescription`, the identity of a copy, the `Hashable` probes other than the set of two,
or decoding as another class, and it has none for the probes that check a change of
`formatOptions` or `timeZone` on the next call.

Every probe that formats or parses assigns the formatter a time zone by identifier or by
offset, except the `init_*` probes and the few whose question is the default itself, which
rely on the GMT default that [init] documents. The class has no locale and no calendar
property. No probe depends on the clock, the network, the file system, or the defaults of the
machine. Dates are given as seconds since the reference date and recorded the same way.

## Declarations

This section was a baseline note until 2026-12-08: the target had no `Formatter` and no
`ISO8601DateFormatter`, and the probes judged the toolchain's Foundation on Linux. The item
Foundation/ISO8601DateFormatter declares both under `Sources/Foundation/Formatter/` and
implements them. Since 2026-12-08 `Formatter` itself lies in
`Sources/Foundation/ValueTypes/Essentials/Formatter.swift`, compiled into FoundationEssentials
beneath `DateFormatter` (`docs/spec/Foundation/JSONEncoder.md`, "Implementation on the target"),
and `Sources/Foundation/Formatter/Formatter.swift` states its conformance to `NSCopying`.

How the target writes and reads the text: an ICU date format set up as Apple's
swift-corelibs-foundation sets up the one behind its ISO 8601 formatter (read at tag
swift-6.4.3-RELEASE, commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of
`toolchain/PINS.json`; recorded as the row swift-corelibs-foundation (CFDateFormatter) of
`THIRD_PARTY_NOTICES.md`) (`Sources/CoreFoundation/CFDateFormatter.c`: `__createISO8601FormatString` for the pattern of
the options, `__CreateCFDateFormatter` and `__SetCalendarProperties` for the locale
en_US_POSIX, a Gregorian calendar whose weeks start on Monday and need four days and a strict
parse, `CFDateFormatterGetAbsoluteTimeFromString` and `__CFDateFormatterHandleAmbiguousYear`
for a parse that starts from the year 12000 and maps two-digit years to 1950 to 2049), in
`ISO8601Pattern.swift` and `ICUDateFormat.swift` of
`ThirdParty/swift-corelibs-foundation/Sources/Foundation/` (ADR-0099). ICU is
the toolchain's (ADR-0041), linked by `libFoundation.so`. The answers the code itself states,
each from the golden named:

- `Options`: the raw values 1, 2, 4, 16, 32, 64, 128, 256, 512, 1024 and 2048 of the single
  options, `withFullDate` 275, `withFullTime` 1632, `withInternetDateTime` 1907
  (`Options_raw_values_of_single_options`, `Options_raw_values_of_combined_options`); the
  default options are `withInternetDateTime` (`init_default_formatOptions_equals_documented_list`,
  U16).
- A component whose bit is the highest set is not written, so one option alone is the empty
  pattern (U10; `withYear_alone_string`, `withTime_alone_string`), as the loop of
  `__createISO8601FormatString` does.
- `copy(with:)` answers the formatter itself (`copy_is_distinct_object`: `sameObject` true;
  `copy_is_independent`).
- Assigning `nil` to `timeZone` gives GMT again (`timeZone_set_nil`, U14).
- The empty text is no date under each of the nine option sets the probes name, empty
  patterns and non-empty ones alike (`formatOptions_empty_date_from`, `date_from_empty_string`,
  `date_from_empty_string_*_option`; see "Not probed").
- `supportsSecureCoding` is true (`secureCoding_supportsSecureCoding`).

The area is listed in `conformance/TARGET_AREAS.txt`. On 2026-12-14,
`make conform FILTER=Foundation/ISO8601DateFormatter` printed `public 333/334 PASS (1 FAIL)` on
the Nashi target. `coding_keyed_field_types` failed to build because its field classifier
imports CoreFoundation, which the target lacks. The target's keyed coder stores the time zone as an `NSTimeZone` and the option set
as its integer raw value. The keyed initializer uses an empty option set when the options
field is omitted and GMT when the time zone field is omitted. It applies the same option
validation as the setter and uses the coder's secure class check for the time zone.

What the pages give for the target:

- `Formatter` [F]: an abstract class that inherits from `NSObject` and conforms to `NSCoding`
  and `NSCopying` (with `CVarArg`, `CustomStringConvertible`, `CustomDebugStringConvertible`,
  `Equatable`, `Hashable`, `NSObjectProtocol` from `NSObject`); available from iOS 2.0. Its one
  listed initializer is `init?(coder:)` [Fc]. The Objective-C name of the class on [F] and [I]
  is `NSFormatter`; of this class, `NSISO8601DateFormatter`.
- [F] says nothing of what the base class's own `init()`, `copy(with:)` or `encode(with:)` do;
  none is asked by this area, since every probe makes an `ISO8601DateFormatter`.
- The Objective-C side of [I] names the selectors `stringFromDate:`, `dateFromString:`, and the
  class method `stringFromDate:timeZone:formatOptions:`. The declarations give these members no
  selector, since `Date`, `TimeZone` and `Options` are swift-foundation value types that convert
  to no Objective-C object on the target; only `initWithCoder:`, `encodeWithCoder:` and
  `supportsSecureCoding` carry one.
- `init(coder:)`, `encode(with:)` and `supportsSecureCoding` are the requirements of `NSCoding`
  and `NSSecureCoding` [sec] (`api-docs` entries `NSCoding.init(coder:)`,
  `NSCoding.encode(with:)`, `NSSecureCoding.supportsSecureCoding`, area Foundation/NSCoding);
  `copy(with:)` is `NSCopying.copy(with:)` (area Foundation/Root).

Other target APIs exercised by the public probes:

- `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)` and
  `NSKeyedUnarchiver.unarchivedObject(ofClass:from:)`, area Foundation/NSCoding:
  `coding_round_trip_default_formatter`, `coding_round_trip_formatOptions`,
  `coding_round_trip_output`, `coding_round_trip_timeZone`, `secureCoding_round_trip`,
  `secureCoding_decoding_as_other_class_fails`.
- `DateFormatter`, area Foundation/DateFormatter: `init_default_matches_documented_pattern`,
  `date_from_beside_date_formatter_pattern`, `date_from_zero_offset_beside_date_formatter_pattern`,
  `date_from_zero_z_beside_date_formatter_pattern`.
- `JSONEncoder`, `JSONDecoder`, `Date.ISO8601Format()`, `Calendar`, `TimeZone` and `Date`
  come from swift-foundation, which the target exports (ADR-0041):
  `string_from_matches_json_encoder_iso8601`, `date_from_beside_json_decoder_iso8601`,
  `string_from_matches_iso8601_format_style`, `string_from_week_fields_beside_iso8601_calendar`.
- `copy()`, `isEqual(_:)`, `hash`, `description` and `debugDescription` are `NSObject`'s,
  reached through the class's `copy(with:)`; U21 lists what of them is asked.
