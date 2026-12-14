<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/DateFormatter

Spec memo for the class `DateFormatter` and its nested enumerations `Style` and `Behavior`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item names the public probes
that ask the oracle. Probe names are relative to `conformance/probes/Foundation/DateFormatter/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `B` stands for
`https://developer.apple.com/documentation/foundation/dateformatter`.

| Tag | Page |
|---|---|
| [DF] | B |
| [str] | B/string(from:) |
| [date] | B/date(from:) |
| [ls] | B/localizedstring(from:datestyle:timestyle:) |
| [gov] | B/getobjectvalue(_:for:range:) |
| [ds] | B/datestyle |
| [ts] | B/timestyle |
| [df] | B/dateformat |
| [set] | B/setlocalizeddateformatfromtemplate(_:) |
| [tmpl] | B/dateformat(fromtemplate:options:locale:) |
| [ctx] | B/formattingcontext |
| [cal] | B/calendar |
| [dd] | B/defaultdate |
| [loc] | B/locale |
| [tz] | B/timezone |
| [2d] | B/twodigitstartdate |
| [gs] | B/gregorianstartdate |
| [fb] | B/formatterbehavior |
| [dfb] | B/defaultformatterbehavior |
| [len] | B/islenient |
| [rel] | B/doesrelativedateformatting |
| [gcd] | B/generatescalendardates |
| [sym] | B/amsymbol, B/pmsymbol, B/weekdaysymbols, B/shortweekdaysymbols, B/veryshortweekdaysymbols, B/standaloneweekdaysymbols, B/shortstandaloneweekdaysymbols, B/veryshortstandaloneweekdaysymbols, B/monthsymbols, B/shortmonthsymbols, B/veryshortmonthsymbols, B/standalonemonthsymbols, B/shortstandalonemonthsymbols, B/veryshortstandalonemonthsymbols, B/quartersymbols, B/shortquartersymbols, B/standalonequartersymbols, B/shortstandalonequartersymbols, B/erasymbols, B/longerasymbols |
| [St] | B/style, its 5 case pages B/style/`<case>`, and B/style/init(rawvalue:) |
| [Be] | B/behavior, its 3 case pages B/behavior/`<case>`, and B/behavior/init(rawvalue:) |
| [F] | https://developer.apple.com/documentation/foundation/formatter (declaration, superclass, member list) |
| [FC] | https://developer.apple.com/documentation/foundation/formatter/context (declaration and case list; fetched again 2026-12-08 for its conformances and availability) |
| [FCc] | the six case pages https://developer.apple.com/documentation/foundation/formatter/context/`<case>` (unknown, dynamic, standalone, listitem, beginningofsentence, middleofsentence) and https://developer.apple.com/documentation/foundation/formatter/context/init(rawvalue:), fetched 2026-12-08 |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |
| [DFG] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/DataFormatting/Articles/dfDateFormatting10_4.html (the archived guide [df] and [DF] point to) |

## Scope

In this area, 90 entries of `api-docs/Foundation.json` with `"area": "Foundation/DateFormatter"`:

- the class `DateFormatter` [DF] and the 41 members its page lists apart from the two
  enumerations: 4 instance methods, 2 type methods, 1 type property, and 34 instance properties;
- the nine conformances [DF] lists that are protocols with a documentation page of their own:
  `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSCoding`, `NSCopying`, `NSObjectProtocol`, `Sendable`;
- `DateFormatter.Style` [St] with its 5 cases, `init(rawValue:)`, `rawValue` [raw], and the
  conformances `BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`;
- `DateFormatter.Behavior` [Be] with the 2 cases that exist on iOS, `init(rawValue:)`, `rawValue`
  [raw], and the same five conformances;
- `Formatter` [F] as kind `class`, by type only (`membersTranscribed: false`), with its
  initializer `init(coder:)` (added by Foundation/ISO8601DateFormatter): the superclass;
- `Formatter.Context` [FC] as kind `enum`, the type of `formattingContext`, with its 6 cases,
  `init(rawValue:)` [FCc], `rawValue` [raw], and the conformances `BitwiseCopyable`,
  `Equatable`, `Hashable`, `RawRepresentable`, `Sendable` [FC] (added 2026-12-08, when the
  target got a declaration of the enumeration; the 13 new entries name 9 compile probes: one per case, one for
  `init(rawValue:)`, one for `rawValue`, and `compile_conformances_Formatter_Context` for the five
  conformances). The
  oracle host takes the classes that have a documentation page from `api-docs`.

Not in this area, and absent from `api-docs`:

- `DateFormatter.Behavior.behavior10_0` [Be]: its page lists macOS as the only platform, so it
  does not exist on iOS and a probe naming it could not build on the oracle.
- `SendableMetatype`, which [DF], [St], and [Be] also list. It meets the criterion above and
  `Foundation/NumberFormatter` records it; it is not recorded here yet because each entry names
  a compile probe and none of this area's compile probes binds it. Open: the entries
  `DateFormatter:SendableMetatype`, `DateFormatter.Style:SendableMetatype`, and
  `DateFormatter.Behavior:SendableMetatype` with a compile probe.
- The availability of each conformance entry copies the availability of its type; the pages do
  not state one per conformance.
- The members `DateFormatter` inherits: `init()` from `NSObject`, and `string(for:)`,
  `attributedString(for:withDefaultAttributes:)`, `editingString(for:)`,
  `getObjectValue(_:for:errorDescription:)`, the two `isPartialStringValid` methods, and
  `init(coder:)` from `Formatter` [F]. They belong to the areas of those classes. The probes use
  `DateFormatter()` and nothing else of them.
- `SendableMetatype` on `Formatter.Context`, which [FC] lists, for the same reason as above.
- `allowsNaturalLanguage` and `init(dateFormat:allowNaturalLanguage:)`, which [DF]'s data marks
  as deprecated Objective-C members of `NSDateFormatter` and which have no Swift declaration on
  the page.
- `ISO8601DateFormatter`, `DateIntervalFormatter`, `DateComponentsFormatter`, and the
  `FormatStyle` types, which [DF] names as the tools for other jobs: areas of their own.
- The probes take `Locale`, `TimeZone`, `Calendar`, `Date`, `DateComponents`, `NSRange`,
  `NSDate`, `NSError`, `NSKeyedArchiver`, and `NSKeyedUnarchiver` as inputs, so a difference in
  those types shows up here too.

`generatesCalendarDates` is recorded with `deprecated: false`: [DF] files it under a heading for
deprecated members, but [gcd] gives no deprecation version for any platform, and `api-docs`
records what the member's own page states.

## Documented behavior

Class [DF], [F]
- A `Formatter` subclass (`Formatter` is an `NSObject` subclass [F]) that turns dates into text
  and text into dates. Available from iOS 2.0.
- There are two ways to say what the text looks like: the date and time styles, which give a
  presentation suited to the formatter's locale and are meant for text shown to people, and a
  format string, meant for fixed formats.
- The page's style example: medium date style, no time style, the instant 118800 seconds after
  the reference date gives "Jan 2, 2001" for `en_US`, "2 janv. 2001" for `fr_FR`, and
  "2001/01/02" for `ja_JP` (`string_from_medium_date_en_US`, `string_from_medium_date_fr_FR`,
  `string_from_medium_date_ja_JP`).
- The page's template example: the template "MMMMd" and the instant 410220000 give
  "December 31" for `en_US` and "31 December" for `en_GB`
  (`setLocalizedDateFormatFromTemplate_month_day_en_US`,
  `setLocalizedDateFormatFromTemplate_month_day_en_GB`).
- For a fixed format the advice is to set `dateFormat`, and for most such formats also the
  locale `en_US_POSIX` and the UTC time zone. The page's example parses an RFC 3339 text with an
  offset of minus eight hours using a pattern whose zone field is `ZZZZZ`
  (`date_from_rfc3339_example`).
- The class is thread safe from iOS 7. No probe exercises that.

Patterns [DFG]
- A format string uses the pattern syntax of Unicode Technical Standard #35. The guide names the
  revision per system up to iOS 7 and says nothing about later systems. The standard itself is
  not one of this project's sources, so what each pattern letter produces is listed under
  "Unspecified" below.
- Literal text in a pattern goes between apostrophes.
- `yyyy` is the calendar year and `YYYY` the year of the week-of-year calendar; the two usually
  agree and sometimes do not.
- By default a formatter uses the user's locale with the user's own settings applied on top, and
  reads the numbers of a parsed text in the user's calendar: under the Buddhist calendar the
  year 2010 in a text lies in the Gregorian year 1467.
- On iOS the user's 12-hour or 24-hour setting can make a formatter rewrite the format string it
  was given. `en_US_POSIX` is the locale under which a fixed format gives the same result for
  every user, over time, and across platforms.

`string(from:)` [str]
- Returns the text for a date under the receiver's current settings. Not optional.

`date(from:)` [date]
- Returns the date the text stands for under the receiver's current settings, or `nil` when the
  text cannot be parsed.

`getObjectValue(_:for:range:)` [gov], [DFG]
- Parses a text and gives back, through the two pointers, the date and the range of the text
  that was used. In Swift it returns nothing and throws when the text cannot be parsed.
- The range parameter also goes in: it names the part of the text to parse. After a failure it
  says where the failure occurred, and the error carries more than the message of the inherited
  `getObjectValue(_:for:errorDescription:)` [DFG].

`localizedString(from:dateStyle:timeStyle:)` [ls]
- A type method that formats a date for the current locale with the two styles. The result is
  what a newly made formatter gives after its behavior is set to `behavior10_4` and its two
  styles are set to the arguments.

`dateStyle`, `timeStyle` [ds], [ts], [St]
- The style of the date part and of the time part, each a `DateFormatter.Style`, read-write.
- `none` leaves the part out. `short` is usually numbers only, `medium` usually abbreviated
  text, `long` usually full text, `full` everything, with the weekday and era for a date and the
  zone name for a time [St]. The case pages give sample shapes and [St] warns that the exact
  text depends on the locale, the user's settings, and the system version, so the styles are
  not for exact formats.
- Each case is said to equal a Core Foundation constant of the same name; the numbers are not
  given.

`dateFormat` [df]
- The format string the receiver uses, read-write, declared as an implicitly unwrapped optional
  string. It is meant for fixed formats only; text for people should come from the styles or
  from a template.

`setLocalizedDateFormatFromTemplate(_:)` [set]
- Sets the format from a template of pattern letters, arranged for the receiver's locale. It
  has the effect of assigning `dateFormat` the result of
  `dateFormat(fromTemplate:options:locale:)` with no options and the receiver's `locale`,
  without having to be implemented that way.
- It is to be called after the locale has been set.

`dateFormat(fromTemplate:options:locale:)` [tmpl], [DFG]
- A type method that returns a format string holding the template's components in the order and
  with the punctuation the locale uses. The result need not hold exactly the template's
  components: locale-specific adjustments may be applied. Optional result.
- No options are defined.
- Examples: "yMMMMd" gives "MMMM d, y" for `en_US` and "d MMMM y" for `en_GB` [tmpl]; "EdMMM"
  gives "EEE, MMM d" for `en_US` and "EEE d MMM" for `en_GB` [DFG]
  (`dateFormatFromTemplate_year_month_day_en_US`, `dateFormatFromTemplate_year_month_day_en_GB`,
  `dateFormatFromTemplate_weekday_day_month_en_US`,
  `dateFormatFromTemplate_weekday_day_month_en_GB`).

`formattingContext` [ctx], [FC]
- The capitalization context, a `Formatter.Context`, read-write, from iOS 8.0. It lets the
  formatter capitalize for the place the text will appear in, where the locale makes a
  difference: a French month name is capitalized at the start of a sentence and not inside one
  [FC]. `dynamic` asks the system to work the context out [FC].

`calendar`, `locale`, `timeZone` [cal], [loc], [tz]
- Read-write, each declared as an implicitly unwrapped optional of the value type.
- Without an assignment the calendar is the user's logical calendar [cal] and the time zone is
  the system's [tz]. [loc] says nothing about the default; [DFG] says it is the user's locale.

`defaultDate` [dd]
- Read-write optional date, `nil` by default. The page does not say what it is for.

`twoDigitStartDate` [2d]
- The earliest date a two-digit year can stand for, read-write optional date. With a start of
  6 January 1976, "January 1, 76" means 2076 and "February 14, 76" means 1976
  (`twoDigitStartDate_custom_before_start_day`, `twoDigitStartDate_custom_after_start_day`).
- The default is 31 December 1949.

`gregorianStartDate` [gs]
- The date at which the receiver's Gregorian calendar takes over from the Julian one, read-write
  optional date. Locales switched at different times, and the locale's default is normally the
  one to keep.

`formatterBehavior`, `defaultFormatterBehavior` [fb], [dfb], [Be]
- The behavior of one formatter, and the type property holding the behavior new instances get;
  both read-write, both a `DateFormatter.Behavior`.
- On iOS the default of the type property is `behavior10_4` [dfb].
- `default` stands for the default behavior and `behavior10_4` for that of Mac OS X 10.4 [Be].

`isLenient` [len]
- Read-write Boolean. When set, parsing uses heuristics to guess the date that was meant, and
  the guess can be wrong.

`doesRelativeDateFormatting` [rel]
- Read-write Boolean, from iOS 4.0. When set, the date part of the output is replaced, where
  possible, by a phrase for a day near today; which phrases exist depends on the locale. The
  page's example formats the day after tomorrow in French.

`generatesCalendarDates` [gcd]
- Read-write Boolean saying whether the formatter produces the deprecated calendar-date type
  instead of a date.

Symbols [sym]
- `amSymbol` and `pmSymbol` are read-write implicitly unwrapped optional strings; the other
  eighteen are read-write implicitly unwrapped optional arrays of strings.
- They hold the receiver's names for AM and PM, weekdays (full, short, very short, and the
  standalone form of each), months (the same six), quarters (full, short, and the standalone
  form of each), and eras (`eraSymbols`, `longEraSymbols`).
- The only values given: era symbols such as "B.C.E." and "C.E.", and long era symbols such as
  "Before Common Era" and "Common Era", both as examples.

`Formatter.Context` [FC], [FCc]
- An enumeration with `init?(rawValue: Int)`, from iOS 8.0 like each of its six cases. The case
  pages say only what each case names: a context nobody knows (`unknown`), one the system works
  out when the text is made (`dynamic`), text standing on its own (`standalone`), an entry of a
  list or menu (`listItem`), and the start and the middle of a sentence. No page gives a raw
  value.
- Oracle answer (golden `formattingContext_default`): a new formatter's context is `unknown`
  and its raw value is 0.
- Oracle answer (golden `Context_raw_values`): the six cases have the raw values 0 through 5 in
  the order of [FC].
- Oracle answer (golden `Context_init_rawValue_range`): `init(rawValue:)` gives a value, not
  `nil`, for each of -1 through 6, and that value reads back the raw value it was made from.

`Style`, `Behavior` [St], [Be], [raw]
- Enumerations with `init?(rawValue: UInt)`; `rawValue` is the requirement of
  `RawRepresentable` [raw].

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it.

Pattern letters in `string(from:)` (the standard [DFG] refers to is not a source here)
- Year fields of each width, for a four-digit year and the year 9999: `string_from_year_widths`,
  `string_from_year_9999`, and the fixed pattern of `string_from_fixed_format`.
- Where `YYYY` and `yyyy` part at a new year, and the week and weekday numbers that go with it:
  `string_from_week_year_at_new_year`, `string_from_week_numbers`. The first formats the Sunday
  three days before a 1 January, a day whose week-based year is the new year under Sunday-first
  weeks that need one day and the old year under Monday-first weeks that need four.
- Month, standalone month, day, day-of-year, weekday, and quarter fields of each width:
  `string_from_month_widths`, `string_from_standalone_month_widths`, `string_from_day_widths`,
  `string_from_weekday_widths`, `string_from_quarter_widths`.
- Whether the numeric weekday follows the locale's first weekday:
  `string_from_weekday_numbers`, `string_from_weekday_numbers_monday_first_locale`.
- The four hour cycles and the AM/PM field at midnight and at noon:
  `string_from_hour_cycles_at_midnight`, `string_from_hour_cycles_at_noon`; the same fields in
  the afternoon: `string_from_hour_cycles_in_afternoon`; minutes and seconds:
  `string_from_minute_second_widths`.
- Whether fractional seconds are cut off, rounded to the millisecond and then cut to the field's
  width, or rounded at each width: `string_from_fraction_rounding_per_width` formats a fraction
  of .5678 with one, two, and three `S`, for which the three answers are 5/56/567, 5/56/568,
  and 6/57/568. Whether a fraction just below a whole second carries into the seconds:
  `string_from_fraction_truncates_or_rounds`.
- What is written past the millisecond, the instant's own digits or zeros:
  `string_from_fraction_beyond_milliseconds` formats a fraction of .140625, which a `Double`
  holds exactly, with four, six, and nine `S`. The milliseconds-in-day field:
  `string_from_milliseconds_in_day`.
- Quoting: a quoted word, a doubled apostrophe inside and outside quotes, and characters that
  are not letters: `string_from_quoted_literals`, `string_from_punctuation_passthrough`,
  `dateFormat_non_ascii_literals`, `dateFormat_unterminated_quote`.
- Zone fields, as offsets and as names, in standard and daylight time and at UTC:
  `string_from_zone_offsets`, `string_from_zone_offsets_utc`, `string_from_zone_names`,
  `string_from_zone_names_daylight`, `timeZone_fixed_offset_names`. Whether the one-letter `X`
  and `x` fields, which write hours alone for a whole-hour offset, write the minutes of an
  offset that has them: `string_from_zone_offsets_minutes` (an offset of +05:45).
- Era fields for a year before the common era and for a leap day in 1600:
  `string_from_era_before_common_era`, `string_from_year_1600_leap_day`.
- Digits in a locale with its own numerals: `string_from_native_digits`,
  `locale_numbering_keyword`.
- Other calendars: `string_from_buddhist_calendar`, `string_from_japanese_calendar`,
  `string_from_hebrew_calendar`.

`string(from:)`, other
- The output with neither a style nor a format, and with an empty format:
  `string_from_no_format_and_no_style`, `string_from_empty_format`.
- That one formatter gives each setting's result after the setting changes:
  `string_from_same_instant_two_zones`, `string_from_reused_after_format_change`.

`date(from:)`
- The instant for a fixed format, with the formatter's zone applied when the text has none:
  `date_from_fixed_format`, `date_from_formatter_zone`.
- Whether an offset or a zone name in the text wins over the formatter's zone, and what a
  quoted "Z" does compared with a zone field: `date_from_offset_in_text_beats_formatter_zone`,
  `date_from_zone_abbreviation_in_text`, `date_from_literal_z_suffix`,
  `date_from_iso_z_designator`.
- Which texts are refused: no date at all, an empty text, text after the date, space before it,
  another separator than the pattern's: `date_from_unparsable_text`, `date_from_empty_string`,
  `date_from_trailing_text`, `date_from_leading_whitespace`, `date_from_literal_mismatch`.
- Fields narrower than the pattern: `date_from_single_digit_fields`.
- Values out of range without leniency (day 30 of February, month 13, hour 24):
  `date_from_day_past_month_end`, `date_from_month_thirteen`, `date_from_hour_twenty_four`.
- What the missing fields become when the text holds only a year: `date_from_year_only`.
- A wall-clock time that does not exist or exists twice at a daylight-saving change:
  `date_from_daylight_gap`, `date_from_daylight_overlap`.
- Month names: the locale's, in another letter case, in another language, and the full name
  where the pattern asks for the short one: `date_from_month_name`,
  `date_from_month_name_other_case`, `date_from_month_name_french`,
  `date_from_month_name_wrong_locale`, `date_from_full_name_for_short_pattern`.
- A weekday name that contradicts the date: `date_from_weekday_contradicts_date`.
- AM/PM text and its letter case: `date_from_am_pm`, `date_from_am_pm_lowercase`. What hour 12
  means with each marker: `date_from_hour_twelve_am`, `date_from_hour_twelve_pm`.
- Fractional seconds, with three and with two fraction letters: `date_from_fraction`,
  `date_from_fraction_two_digits`. More digits in the text than letters in the pattern, whether
  they are kept, cut off, or rounded: `date_from_fraction_more_digits_than_pattern` parses
  ".1239" against three letters, for which the answers are .1239, .123, and .124.
- A digit more than the last field of the pattern needs, with nothing in between:
  `date_from_extra_digit_after_last_field`.
- Native and ASCII digits in a locale with its own numerals: `date_from_native_digits`,
  `date_from_ascii_digits_in_native_digit_locale`.
- Years read in the formatter's calendar ([DFG] gives the Buddhist case), era text, and a
  negative year: `date_from_buddhist_calendar_year`, `calendar_used_for_parsing`,
  `date_from_era_before_common_era`, `date_from_negative_year`. An era name with a year counted
  from that era, in a calendar with many eras: `date_from_japanese_era_text`.
- Week-based fields as input: `date_from_week_based_fields`.
- Parsing with neither style nor format, with a style, and with text in another style than the
  one set: `date_from_no_format_and_no_style`, `date_from_medium_style_text`,
  `date_from_other_style_text`.
- Whether the output of a style parses back, and what is lost:
  `date_from_round_trip_of_full_styles`, `date_from_round_trip_of_short_styles`.

`getObjectValue(_:for:range:)`
- The kind of object stored and its value: `getObjectValue_object_is_a_date`,
  `getObjectValue_parses_whole_string`, `getObjectValue_agrees_with_date_from`.
- The range reported after success, with and without text after the date:
  `getObjectValue_range_after_success`, `getObjectValue_range_with_trailing_text`.
- Whether a range that covers part of the text limits the parse, and a range that ends inside a
  field: `getObjectValue_subrange_in`, `getObjectValue_subrange_cuts_field`.
- The error's domain and code, the object after a failure, and the range after a failure:
  `getObjectValue_failure_throws`, `getObjectValue_failure_leaves_object`,
  `getObjectValue_failure_range`. The second puts a marker object in the out-parameter before
  the call and records whether it is still there, so that an untouched object and one set to
  nil are told apart.
- Null pointers for either out-parameter: `getObjectValue_nil_range_pointer`,
  `getObjectValue_nil_object_pointer`.

`localizedString(from:dateStyle:timeStyle:)`
- The text depends on the current locale and time zone, which a probe may not depend on
  (PROMPT.md §7.1). The probes record only whether the result equals that of the formatter [ls]
  describes, for three style pairs: `localizedString_matches_default_formatter_medium_short`,
  `localizedString_matches_default_formatter_full_none`,
  `localizedString_matches_default_formatter_none_long`.
- Both styles `none`: `localizedString_none_none` (whether the text is empty).
- Whether the settings of another formatter leak into it:
  `localizedString_ignores_other_formatters`.

`dateStyle`, `timeStyle`
- The defaults: `dateStyle_default`, `timeStyle_default`.
- Reading back each case, and whether setting one style disturbs the other: `dateStyle_set_get`,
  `timeStyle_set_get`, `dateStyle_leaves_timeStyle`, `timeStyle_leaves_dateStyle`.
- The text of each style in `en_US` ([St] gives shapes, not text): `dateStyle_short_en_US`,
  `dateStyle_medium_en_US`, `dateStyle_long_en_US`, `dateStyle_full_en_US`,
  `timeStyle_short_en_US`, `timeStyle_medium_en_US`, `timeStyle_long_en_US`,
  `timeStyle_full_en_US`.
- How the two parts are joined, per locale: `dateStyle_full_with_timeStyle_full_en_US`,
  `dateStyle_long_with_timeStyle_long_fr_FR`, `dateStyle_medium_with_timeStyle_short_ja_JP`,
  `dateStyle_short_with_timeStyle_short_de_DE`, `dateStyle_long_with_timeStyle_short_en_US`.
- Whether `dateFormat` reads as the pattern the styles stand for: `dateStyle_sets_dateFormat`,
  `timeStyle_sets_dateFormat`, `dateStyle_and_timeStyle_set_dateFormat`.
- Which wins when a style is set after a format, and whether the style properties keep their
  values once a format is set: `dateStyle_after_dateFormat_replaces_it`,
  `timeStyle_after_dateFormat_replaces_it`, `dateStyle_kept_after_dateFormat`,
  `timeStyle_kept_after_dateFormat`.
- Whether a style follows a later change of locale: `dateStyle_follows_locale_change`,
  `timeStyle_follows_locale_change`, `dateFormat_from_styles_changes_with_locale`.

`dateFormat`
- The value before anything is set: `dateFormat_default`.
- Reading back what was set, also a long pattern, and that a later change of the assigned
  string variable does not reach the formatter: `dateFormat_set_get`, `dateFormat_long_pattern`,
  `dateFormat_copy_of_string`.
- Assigning `nil`, with and without styles set before: `dateFormat_set_nil`,
  `dateFormat_set_nil_returns_to_styles`.
- Whether a format survives a change of locale, and is then filled with the new locale's names:
  `dateFormat_kept_after_locale_change`. Whether it survives the assignment of another
  calendar, and is then filled with that calendar's fields:
  `dateFormat_kept_after_calendar_replaced`.
- A 24-hour pattern under `en_US_POSIX` reads back and formats as given with the simulator's
  settings: `locale_posix_keeps_24_hour_pattern`. This settles nothing about the rewriting
  [DFG] describes, which is listed under "Not probed": with these settings no locale rewrites
  the pattern, so the record would be the same for any other locale.

`setLocalizedDateFormatFromTemplate(_:)`
- The resulting `dateFormat`: `setLocalizedDateFormatFromTemplate_sets_dateFormat`.
- Whether it equals the type method's result, as [set] says without promising it:
  `setLocalizedDateFormatFromTemplate_matches_class_method`.
- Whether the format is worked out again when the locale changes afterwards (the reason [set]
  gives for setting the locale first is not stated):
  `setLocalizedDateFormatFromTemplate_not_redone_on_locale_change`.
- An empty template: `setLocalizedDateFormatFromTemplate_empty`.
- The template letter that asks for the locale's hour cycle:
  `setLocalizedDateFormatFromTemplate_hour_cycle_letter`.
- Whether it replaces styles set before: `setLocalizedDateFormatFromTemplate_overrides_styles`.
- Whether the order of the template's letters matters:
  `setLocalizedDateFormatFromTemplate_template_order_ignored`.

`dateFormat(fromTemplate:options:locale:)`
- Whether today's results still equal the documented examples is settled by the four example
  probes named above; another locale: `dateFormatFromTemplate_year_month_day_ja_JP`.
- When the result is `nil` or empty: `dateFormatFromTemplate_empty_template`,
  `dateFormatFromTemplate_not_pattern_letters`.
- Single fields: `dateFormatFromTemplate_single_field`,
  `dateFormatFromTemplate_single_hour_field`.
- The locale's hour cycle, and a template that asks for the other cycle than the locale's:
  `dateFormatFromTemplate_hour_cycle_letter_en_US`,
  `dateFormatFromTemplate_hour_cycle_letter_fr_FR`,
  `dateFormatFromTemplate_twelve_hour_in_24_hour_locale`,
  `dateFormatFromTemplate_24_hour_in_twelve_hour_locale`.
- Quoted text in a template: `dateFormatFromTemplate_literal_text_in_template`.
- An options value other than zero: `dateFormatFromTemplate_nonzero_options`.
- Whether field widths are kept: `dateFormatFromTemplate_field_width_kept`.
- A locale that names a calendar: `dateFormatFromTemplate_locale_calendar_keyword`.
- Whether the order of the template's letters matters:
  `dateFormatFromTemplate_template_order_ignored`.
- A `nil` locale: [tmpl] does not say which locale stands in for it.
  `dateFormatFromTemplate_nil_locale` records whether the result is `nil`, the pattern itself,
  and whether it equals the result for the root locale (the empty identifier) and for
  `en_US_POSIX`. The first oracle run showed that the result is neither `nil` nor the pattern
  of the current locale; the probe no longer compares with the current locale, because that
  comparison depends on the machine (PROMPT.md §7.1).
- That the result works as a `dateFormat`: `dateFormatFromTemplate_result_formats_date`.

`formattingContext`
- The default: `formattingContext_default`. Reading back each case:
  `formattingContext_set_get`.
- What each context does to a French month name at the start of the output:
  `formattingContext_beginningOfSentence_fr_FR`, `formattingContext_middleOfSentence_fr_FR`,
  `formattingContext_standalone_fr_FR`, `formattingContext_listItem_fr_FR`,
  `formattingContext_dynamic_fr_FR`, `formattingContext_unknown_fr_FR`.
- Output that starts with a digit, a locale that already capitalizes, and a style in place of a
  format: `formattingContext_beginningOfSentence_digit_first`,
  `formattingContext_beginningOfSentence_en_US`,
  `formattingContext_beginningOfSentence_with_style`. A weekday name in place of a month name
  at the start: `formattingContext_beginningOfSentence_weekday_fr_FR`.
- Whether the context changes the symbol arrays. `formattingContext_leaves_symbols` records the
  first French month name of a formatter without a context next to that of one set to
  `beginningOfSentence`; the oracle shows that the context does change the array ("Janvier"
  where the plain array has "janvier"), so the probe's name states the question, not the
  answer. Each of the six contexts, for month, short month, standalone month, weekday, short
  weekday, and quarter names: `formattingContext_symbol_arrays_per_context`.

`calendar`
- Reading back an assigned calendar: `calendar_set_get`.
- Whether a calendar named by the locale identifier is used when none is assigned, whether an
  assigned calendar wins over it, and whether a locale set later replaces an assigned calendar:
  `calendar_from_locale_keyword`, `calendar_explicit_beats_locale_keyword`,
  `calendar_locale_set_after_calendar`.
- Which time zone applies when the assigned calendar's zone and the formatter's differ, by
  order of assignment, and what each property then reads:
  `calendar_time_zone_set_after_formatter_zone`, `calendar_time_zone_set_before_formatter_zone`,
  `timeZone_updates_calendar_zone`.
- Whether the calendar's first weekday and minimum days in the first week drive the week
  fields: `calendar_first_weekday_used_for_week_fields`.
- Assigning `nil`: `calendar_set_nil`.
- That the value read is a copy: `calendar_copy_is_independent`.
- Whether month and weekday names come from the formatter's locale or from the assigned
  calendar's: `symbols_follow_calendar_locale_or_formatter_locale`.

`defaultDate`
- Reading back, and resetting to `nil`: `defaultDate_default`, `defaultDate_set_get`.
- What a text with only a time parses to without a default date:
  `defaultDate_nil_time_only_parse`.
- Which fields a default date supplies: the day for a time-only text, the time for a date-only
  text, the year for a text without one: `defaultDate_supplies_day_for_time_only_parse`,
  `defaultDate_time_for_date_only_parse`, `defaultDate_year_for_month_day_parse`.
- That it plays no part in formatting and is not returned for unparsable text:
  `defaultDate_not_used_for_formatting`, `defaultDate_not_returned_on_failure`.

`locale`
- Reading back an identifier, also one with keywords: `locale_set_get`,
  `locale_set_get_with_keywords`.
- The default and the value after assigning `nil`, recorded only as comparisons with the current
  locale: `locale_default_is_current`, `locale_set_nil`.
- Names following the locale: `locale_changes_names`, `locale_resets_default_symbols`.
- An identifier no locale data exists for: `locale_unknown_identifier`.

`timeZone`
- Reading back an identifier and a fixed offset: `timeZone_set_get`,
  `timeZone_set_get_fixed_offset`.
- The default and the value after assigning `nil`, recorded only as comparisons with the current
  time zone: `timeZone_default_is_current`, `timeZone_set_nil`.
- The wall-clock shift, daylight-saving time in summer and winter, and a zone whose rules
  changed between two years: `timeZone_shifts_wall_clock`, `timeZone_daylight_saving_summer`,
  `timeZone_daylight_saving_winter`, `timeZone_historical_offset`.

`twoDigitStartDate`
- The default is not recorded as an instant, because [2d] gives a day without a time or zone
  and the instant may follow the default time zone; the probes record that it is set and where
  the boundary falls: `twoDigitStartDate_default_is_set`, `twoDigitStartDate_default_year_49`,
  `twoDigitStartDate_default_year_50`.
- Reading back: `twoDigitStartDate_set_get`.
- A text dated exactly on the start day: `twoDigitStartDate_custom_on_start_day`.
- Whether it applies to a four-digit pattern with a two-digit year in the text, to a two-digit
  pattern with four digits in the text, and to a single `y`:
  `twoDigitStartDate_four_digit_pattern_unaffected`,
  `twoDigitStartDate_two_digit_pattern_four_digit_text`,
  `twoDigitStartDate_single_y_pattern_two_digit_text`.
- Assigning `nil`: `twoDigitStartDate_set_nil`, and `twoDigitStartDate_set_nil_then_year_50`, which parses `50-02-14` after assigning 1976-01-06 and then `nil`: 1950 means the default came back, 2050 means the assigned start was kept.
- That it plays no part in formatting: `twoDigitStartDate_not_used_for_formatting`.

`gregorianStartDate`
- The default instant, and under a calendar that is not Gregorian: `gregorianStartDate_default`,
  `gregorianStartDate_with_non_gregorian_calendar`. Whether the default differs by locale, as
  [gs] suggests when it says locales switched at different times:
  `gregorianStartDate_default_de_DE` against the `en_US_POSIX` value of the first probe.
- Reading back: `gregorianStartDate_set_get`.
- The dates written just before and at the switch, by default and after assigning another
  switch date: `gregorianStartDate_default_days_before_cutover`,
  `gregorianStartDate_custom_days_before_cutover`.
- Parsing a day the default switch skips: `gregorianStartDate_parse_skipped_day`.
- Assigning `nil`: `gregorianStartDate_set_nil`.

`formatterBehavior`, `defaultFormatterBehavior`
- Whether a new formatter reads `default` or `behavior10_4`, and what reads back after `default`
  is assigned: `formatterBehavior_default`, `formatterBehavior_set_10_4`,
  `formatterBehavior_set_default_case`.
- Whether setting `behavior10_4` changes the output: `formatterBehavior_10_4_formats_like_unset`.
- The type property's value and its relation to a new formatter's:
  `defaultFormatterBehavior_value`, `defaultFormatterBehavior_matches_new_formatter`.
- Assigning the type property the value it holds: `defaultFormatterBehavior_set_to_own_value`.
  Assigning it the other case, whether that reads back, and what a formatter made afterwards
  reads: `defaultFormatterBehavior_set_other_value`, which puts the old value back before it
  returns so that the probes that run after it in the same process see no change.

`isLenient`
- The default and reading back: `isLenient_default`, `isLenient_set_get`.
- What the heuristics accept and what they make of it: `isLenient_day_past_month_end`,
  `isLenient_month_thirteen`, `isLenient_hour_twenty_five`, `isLenient_other_separator`,
  `isLenient_missing_separator_space`, `isLenient_trailing_text`,
  `isLenient_month_name_for_numeric_month`, `isLenient_unparsable_text`. A value below a
  field's range (day 0): `isLenient_day_below_range`.
- That it does not change formatting: `isLenient_does_not_change_formatting`.

`doesRelativeDateFormatting`
- The default and reading back: `doesRelativeDateFormatting_default`,
  `doesRelativeDateFormatting_set_get`.
- A phrase depends on today's date, which a probe may not depend on (PROMPT.md §7.1). The probes
  use dates decades away from any run, for which no phrase can apply, and record what the flag
  does to them: with styles, with a format string, with neither:
  `doesRelativeDateFormatting_distant_date_with_styles`,
  `doesRelativeDateFormatting_distant_date_with_dateFormat`,
  `doesRelativeDateFormatting_distant_date_without_styles`. With a time style next to the date
  style: `doesRelativeDateFormatting_distant_date_with_both_styles`.
  The reverse order, relative formatting set before `dateFormat`:
  `doesRelativeDateFormatting_set_before_dateFormat`. A date style whose raw value (5) is
  above `.full`, formatted: `Style_unlisted_value_as_dateStyle_text`.
- Whether the flag changes the style properties or parsing:
  `doesRelativeDateFormatting_keeps_styles`, `doesRelativeDateFormatting_parses_distant_date`.

`generatesCalendarDates`
- The default and reading back: `generatesCalendarDates_default`,
  `generatesCalendarDates_set_get`.
- What `date(from:)` and `string(from:)` do once it is set (the type [gcd] names does not exist
  on iOS): `generatesCalendarDates_parse_still_gives_date`,
  `generatesCalendarDates_format_unchanged`.

Symbols
- The values for `en_US` and one other locale per property, with the Gregorian calendar. For
  each property `P` of the eighteen arrays: `P_en_US` and `P_<locale>`, where the locale is
  `fr_FR` for `weekdaySymbols`, `shortMonthSymbols`, `quarterSymbols`, `eraSymbols`; `ja_JP` for
  `shortWeekdaySymbols`, `veryShortMonthSymbols`, `shortStandaloneQuarterSymbols`; `es_ES` for
  `veryShortWeekdaySymbols`, `standaloneQuarterSymbols`; `ru_RU` for `standaloneWeekdaySymbols`,
  `monthSymbols`, `standaloneMonthSymbols`; `de_DE` for `shortStandaloneWeekdaySymbols`,
  `veryShortStandaloneMonthSymbols`, `shortQuarterSymbols`, `longEraSymbols`; `zh_Hans_CN` for
  `veryShortStandaloneWeekdaySymbols`; `fi_FI` for `shortStandaloneMonthSymbols`. For the two
  strings: `amSymbol_en_US`, `amSymbol_ja_JP`, `pmSymbol_en_US`, `pmSymbol_es_ES`.
- Whether an assigned value reads back and is what the matching pattern field writes: for each
  of the twenty properties, `P_custom_used_in_format`.
- Whether assigned names are also what parsing accepts, and whether the locale's names still
  parse: `amSymbol_custom_used_in_parse`, `pmSymbol_custom_replaces_default_in_parse`,
  `monthSymbols_custom_used_in_parse`, `shortWeekdaySymbols_custom_used_in_parse`.
- Whether assigning one property changes its neighbours: `amSymbol_custom_leaves_pmSymbol`,
  `pmSymbol_custom_leaves_amSymbol`, `monthSymbols_custom_leaves_other_arrays`,
  `quarterSymbols_custom_leaves_standalone`, `eraSymbols_custom_leaves_long`.
- Whether assigned symbols survive a change of locale or of calendar:
  `monthSymbols_custom_after_locale_change`, `eraSymbols_custom_after_calendar_change`.
- Assigning `nil`, an empty string, an empty array, and an array shorter than the calendar's
  number of months: `amSymbol_set_nil`, `monthSymbols_set_nil`, `amSymbol_empty_string`,
  `monthSymbols_set_empty`, `monthSymbols_set_fewer_than_twelve`.
- Symbols under other calendars: `monthSymbols_hebrew_calendar`,
  `eraSymbols_japanese_calendar`, `longEraSymbols_buddhist_calendar`.
- Whether the weekday array starts on the same day in a locale whose week starts on Monday:
  `weekdaySymbols_order_in_monday_first_locale`.
- Where the standalone form differs from the format form:
  `standaloneMonthSymbols_differ_from_format_form`.

`Style`, `Behavior`
- The raw values: `Style_raw_values`, `Behavior_raw_values`.
- Which raw values `init(rawValue:)` accepts, and what it returns for one no case has:
  `Style_init_rawValue_small_values`, `Style_init_rawValue_unlisted`,
  `Style_init_rawValue_large`, `Behavior_init_rawValue_round_trip`,
  `Behavior_init_rawValue_unlisted`, `Behavior_init_rawValue_large`.
- What `dateStyle` stores when given a value no case has: `Style_unlisted_value_as_dateStyle`.
- Equality and hashing: `Style_equality`, `Style_hash_set_dedup`, `Behavior_equality`,
  `Behavior_hash_set_dedup`.

Conformances of the class (no member pages under [DF])
- `NSCopying`: whether a copy carries the settings, is another object, and is independent:
  `copy_keeps_settings`, `copy_is_distinct_object`, `copy_is_independent`; styles and assigned
  symbols on the copy: `copy_keeps_styles`, `copy_keeps_custom_symbols`.
- `Equatable`: whether two formatters with the same settings are equal, or only one object with
  itself: `equal_same_instance`, `equal_distinct_with_same_settings`,
  `equal_distinct_with_other_format`, `equal_copy`, `equal_fresh_formatters`.
- `Hashable`: whether the hash follows the settings; only comparisons of hash values are
  recorded, never a hash value: `hash_unchanged_by_setting_change`,
  `hash_set_distinct_with_same_settings`, `hash_set_same_instance_twice`, `hash_dictionary_key`,
  and for a formatter and its copy `hash_copy`.
- `NSCoding`: a non-secure keyed round trip decodes a formatter with its explicit pattern
  (`coding_round_trip_dateFormat`), French locale, Paris time zone and Gregorian calendar
  identifier (`coding_round_trip_locale_and_zone`), and the same output at the recorded instant
  (`coding_round_trip_output`). It retains a long date style, short time style and true leniency
  (`coding_round_trip_styles`), the assigned AM symbol and first month name
  (`coding_round_trip_custom_symbols`), and the Buddhist calendar identifier and its output at
  the recorded instant (`coding_round_trip_non_gregorian_calendar`).
- `CustomStringConvertible`, `CustomDebugStringConvertible`: the text holds an address, so the
  probes record its shape, the class name that follows the opening bracket (the text up to
  the first colon or space), and how the two relate, never the whole text: `description_shape`,
  `description_matches_string_describing`, `description_differs_between_instances`,
  `debugDescription_matches_description`, `debugDescription_matches_string_reflecting`,
  `debugDescription_shape`.

## Coding observations

- `coding_keyed_archive_layout` follows references in XML keyed archives for a fresh
  formatter and two configurations with assigned settings. All three oracle archives
  have `NSDateFormatter` as the root class and store settings through `NS.attributes`.
  The probe pairs each dictionary's `NS.keys` and `NS.objects` before sorting by key.
  It preserves scalar kinds, object references, and the order of symbol arrays.
  The attributes are a mutable dictionary. The fresh archive's only attribute is
  `formatterBehavior` (integer 1040). The configured archive also stores `dateStyle`,
  `timeStyle`, `dateFormat`, `locale`, `calendar`, `timeZone`, `lenient`,
  `monthSymbols`, `AMSymbol`, and `PMSymbol`. Locale, calendar, and time zone are
  archived as their Foundation reference classes. The extended archive additionally records
  `formattingContext` as integer 260 for `.standalone`, `doesRelativeDateFormatting` and
  `generatesCalendarDates` as booleans, and `defaultDate`, `twoDigitStartDate`, and
  `gregorianStartDate` as `NSDate` references with real `NS.time` values. Each other
  assigned symbol group is an `NSArray` reference stored under its property name. Nashi
  uses these fields and delegates the nested objects to their keyed coders.
- `coding_round_trip_formatting_context` distinguishes an explicit context assignment from a
  fresh formatter's omitted field in `coding_keyed_archive_layout`. The oracle wrote 256 for
  `.unknown`, -1 for `.dynamic`, 259 for `.listItem`, 258 for `.beginningOfSentence`, and 257
  for `.middleOfSentence`. These assignments decoded to their original public raw values.
  The unnamed raw value 6 wrote 0 and decoded as `.unknown`.
- `coding_decode_unrecognized_context` supplies `NS.attributes` directly to
  `DateFormatter.init(coder:)` and records initialization success and the public
  context raw value. The oracle initialized successfully for 260, 265, and `Int.max`,
  returning raw values 2, 0, and 1 respectively. The probe also supplies 65,796 and
  4,294,967,556 to distinguish 16-bit and 32-bit narrowing. These are 260 plus
  2¹⁶ and 260 plus 2³² respectively. Both new inputs await the oracle.
- `coding_round_trip_settings` compares a decoded fresh formatter's environment-dependent
  settings to the original. It also records decoded behavior, context, styles, pattern,
  leniency, calendar and week rules, date overrides, relative formatting, calendar-date
  generation, all month entries, and AM and PM for a configured formatter. It then formats
  a fixed instant after changing locale, with relative formatting disabled. The oracle
  retained the assigned settings, including both week rules and all date overrides,
  and used the custom January and PM symbols after the locale change.
- `coding_round_trip_nonfinite_overrides` assigns NaN and both infinities to each of
  `defaultDate`, `twoDigitStartDate`, and `gregorianStartDate` separately. It records
  the encoding or decoding outcome and any interval read back. The oracle decoded
  all nine archives and preserved the NaN or the sign of infinity in each case.
- `coding_secure_keyed_encode` attempts to write a secure archive.
  `coding_secure_keyed_decode` enables secure decoding on an ordinary keyed archive so
  it can attempt the read independently of secure encoding. Both probes caught Swift
  errors on the oracle.

### Ended the process

- `DateFormatter.encode(with:)` on a fresh formatter with an `NSCoder` subclass whose
  `allowsKeyedCoding` was false ended the oracle process with an uncaught
  `NSInvalidArgumentException` (`coding_unkeyed_encode`, discarded).
  `coding_before_unkeyed_encode` makes the formatter and coder before the call.
- `DateFormatter.init(coder:)` with an empty `NSCoder` subclass whose
  `allowsKeyedCoding` was false ended the oracle process with an uncaught
  `NSInvalidArgumentException` (`coding_unkeyed_decode`, discarded).
  `coding_before_unkeyed_decode` makes the empty coder before the call.

The exception reasons identify the coder precondition for both members.
Use a coder whose `allowsKeyedCoding` is true. The nearest input is an ordinary keyed
coder, exercised with direct calls in `coding_direct_keyed_round_trip` and through
a fresh formatter's object archive in `coding_round_trip_settings`.

## Not probed

- The full integer conversion rule for the archived `formattingContext` in `init(coder:)`.
  Supply 65,796 and 4,294,967,556, which have the same low 16 bits as 260 and differ in
  their low 32 bits. Record initialization success and the decoded context's public raw
  value. The current implementation narrows to 32 bits before looking up the context.
- The text of `localizedString(from:dateStyle:timeStyle:)` and of a relative phrase such as the
  one for tomorrow: they depend on the current locale, time zone, and date (PROMPT.md §7.1).
- The defaults of `locale`, `timeZone`, and `calendar` as values, for the same reason; only the
  comparisons named above are recorded.
- The rewriting of a format string under the user's 12-hour or 24-hour setting [DFG], and with
  it whether `en_US_POSIX` is exempt from it: a probe cannot change a user setting.
- The instant of the default `twoDigitStartDate`.
- Thread safety [DF].
- Dates that are not finite (a NaN or infinite `timeIntervalSinceReferenceDate`), formatted or
  received from parsing. No page says what should happen and no probe has been written or run
  for it yet, so the item is open: it needs a public probe per value (NaN, +infinity,
  -infinity) queued to the oracle, discarded only if the oracle reports a crash (§7.2).
- `CVarArg`, `NSObjectProtocol`, `Sendable`, and for the enumerations `BitwiseCopyable` and
  `Sendable`, have a compile probe only: they add no behavior of this class's own.

## Probes

590 probes: 486 public and 104 holdout (17.6%). Every entry of `api-docs` for the area names one
of the 77 public compile probes (`compile_*`, PROMPT.md §7.5 item 2) under `compileProbe`: one
per member, case, type, and class conformance, and one per enumeration for its conformances. A
property's compile probe binds a `ReferenceWritableKeyPath` of the documented value type, which
checks both the type and that the property can be assigned. An implicitly unwrapped optional
shows there as an optional, so the compile probe of each of the 24 properties `api-docs`
records as implicitly unwrapped (`dateFormat`, `amSymbol`, `pmSymbol`, `calendar`, `locale`,
`timeZone`, and the eighteen arrays) also returns the property from a closure whose result
type is not optional, which builds only for the implicitly unwrapped form; the closure is
never called. The type property's probe reads and assigns it inside closures of
the expected types. A compile probe records one value because a probe that records nothing
stops the run.

Every member, the two enumerations, and the conformances `NSCopying`, `NSCoding`, `Equatable`,
`Hashable`, `CustomStringConvertible`, and `CustomDebugStringConvertible` have at least three
public behavior probes. Not every member has a boundary probe among them: nil, empty, and
wrong-count assignment are probed only for `monthSymbols` and `amSymbol`, so `pmSymbol` and the
weekday, quarter, and era arrays have none, and eleven arrays (`veryShortWeekdaySymbols`, the
three standalone weekday arrays, `shortMonthSymbols`, `veryShortMonthSymbols`, the short and
very short standalone month arrays, `shortQuarterSymbols`, `standaloneQuarterSymbols`,
`shortStandaloneQuarterSymbols`) have only `P_en_US`, `P_<locale>`, and
`P_custom_used_in_format`. The second-locale goldens of `shortQuarterSymbols_de_DE` and
`shortStandaloneQuarterSymbols_ja_JP` equal the en_US values. Open: boundary probes for those
properties (for example `weekdaySymbols = nil`, `eraSymbols = []`, `pmSymbol = nil`, a
one-element `shortWeekdaySymbols` with `EEE`) and second locales whose quarter names differ. The cases of `Style` are covered by the
style probes and the `Style_*` probes, the cases of `Behavior` by the `formatterBehavior_*` and
`Behavior_*` probes. `Formatter` and `Formatter.Context` have only their compile probe.

The holdout repeats some public probes with other locales, time zones, calendars, instants, and
texts, and holds four compile probes that bind the same members through other expressions.
It does not cover every public group: it has no probe that assigns nil to a property, parses
with custom symbols, parses zone text, passes a null out-pointer to `getObjectValue` or reads
its results after a failure, reads a default other than `gregorianStartDate` and
`defaultFormatterBehavior`, decides between a style and a format or follows a locale change,
or uses an empty, non-letter, literal-text, or nonzero-options template. Open: holdout probes
for those groups.
It was read probe by probe against the public set (`nashi-probe-author.md` R60). The behaviors that
only the holdout observed got a public probe with other inputs: minutes in the short `X`/`x` fields
(`string_from_zone_offsets_minutes`), era text of the Japanese calendar as input
(`date_from_japanese_era_text`), hour 12 with AM and PM as input (`date_from_hour_twelve_am`,
`date_from_hour_twelve_pm`), a lenient value below its range (`isLenient_day_below_range`), a
format after the calendar is replaced (`dateFormat_kept_after_calendar_replaced`), the default
`gregorianStartDate` of a second locale (`gregorianStartDate_default_de_DE`), the hour fields
after noon (`string_from_hour_cycles_in_afternoon`), a fraction field narrower than three
letters as input (`date_from_fraction_two_digits`), digits right after the last field
(`date_from_extra_digit_after_last_field`), styles and symbols on a copy (`copy_keeps_styles`,
`copy_keeps_custom_symbols`), the hash of a copy (`hash_copy`), an archive of a formatter with
a calendar that is not Gregorian (`coding_round_trip_non_gregorian_calendar`), a relative
formatter with a time style (`doesRelativeDateFormatting_distant_date_with_both_styles`), and
a weekday name under a capitalization context
(`formattingContext_beginningOfSentence_weekday_fr_FR`).
The keyed coding coverage also includes calendar week rules with different inputs from
`coding_round_trip_settings`.

Every probe that formats or parses assigns the formatter a locale, a Gregorian (or other named)
calendar carrying that locale and time zone, and the time zone, in that order, so that no result
depends on the defaults of the machine. The exceptions are the `localizedString_*` probes and
those `calendar_*` probes whose question is what happens without an assigned calendar or with
another order of assignment; the latter still assign a locale and a time zone. The probes on
defaults and on `nil` assignment record comparisons whose answer does not depend on what the
default is. No probe depends on the clock, the network, or the file system. Dates are
given as seconds since the reference date and recorded the same way.

## Declarations

This section was a baseline note until 2026-12-08, when the probes judged the toolchain's
Foundation on Linux. The item Foundation/DateFormatter declares the API for the target, every
body `nashiUnimplemented("<Type.member>")`, for the implementer to fill in. The first file now
lies in `Sources/Foundation/ValueTypes/Essentials/`, the second in
`ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/` ("Implementation", ADR-0092):

- `DateFormatter.swift`: `DateFormatter` (Objective-C name
  `NSDateFormatter` [DF]) as an open subclass of `Formatter` that is `@unchecked Sendable`
  ([DF] lists `Sendable` for a class with mutable state), with every member of "Scope", the
  enumerations `Style` and `Behavior` nested in it, and the overrides `init()`, `init?(coder:)`,
  `encode(with:)` and `copy(with:)` of the inherited `Formatter` members, which the coding and
  copy probes reach.
- `FormatterContext.swift`: `Formatter.Context` in an extension of
  `Formatter`, since `NumberFormatter` uses it too.
- No page gives the raw value of any case of the three enumerations, so each is declared
  without a raw type, with a hand-written `RawRepresentable` conformance whose `init(rawValue:)`
  and `rawValue` are unimplemented; the raw values come from the goldens named under
  "Unspecified" (`Style_raw_values`, `Behavior_raw_values`, `formattingContext_default`). With
  no payload the enumerations get `Equatable` and `Hashable` from the compiler; whether hashing
  goes through `rawValue` is left to the implementer, who may add a raw type once the numbers
  are known.
- Only `initWithCoder:` and `encodeWithCoder:` carry a selector: `Date`, `Locale`, `TimeZone`
  and `Calendar` are swift-foundation value types that convert to no Objective-C object on the
  target, as in the ISO8601DateFormatter memo.
- `Behavior.behavior10_0` is not declared (macOS only, see "Scope").

What the public probes need beside this area's API on the target (a probe whose input type the
target lacks cannot pass until that type is there):

- `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)` and
  `NSKeyedUnarchiver` (BACKLOG item Foundation/NSCodingSources): `coding_round_trip_styles`,
  `coding_round_trip_non_gregorian_calendar`, `coding_round_trip_custom_symbols`,
  `coding_round_trip_dateFormat`, `coding_round_trip_output`,
  `coding_round_trip_locale_and_zone`.
- `NSDate` and the bridge `Date as NSDate` (BACKLOG item Foundation/ValueClassesSources): the
  `getObjectValue` probes that cast the object out of the pointer,
  `getObjectValue_parses_whole_string`, `getObjectValue_range_with_trailing_text`,
  `getObjectValue_subrange_cuts_field`, `getObjectValue_agrees_with_date_from`,
  `getObjectValue_object_is_a_date`, `getObjectValue_nil_range_pointer`,
  `getObjectValue_subrange_in`. The `generatesCalendarDates` probes name no calendar-date class.
- `NSString` (`(text as NSString).length`), `NSRange`, and the cast of a thrown error to
  `NSError` for `domain` and `code`: the getObjectValue probes.
- `NSObject`'s `isEqual(_:)`, `hash`, `description`, `debugDescription` and `copy()`, reached
  through the class's `copy(with:)`, for the `equal_*`, `hash_*`, `copy_*` and description
  probes; `CVarArg` and `NSObjectProtocol` come from `NSObject` on the target.

## Implementation

The item Foundation/DateFormatter implements the area for the target and lists it in
`conformance/TARGET_AREAS.txt`. The formatter keeps what was assigned and makes an ICU date
format from all of it when a text is next asked for, set up as Apple's
swiftlang/swift-corelibs-foundation sets up a `CFDateFormatter` (`Sources/CoreFoundation/CFDateFormatter.c`
and `Sources/Foundation/DateFormatter.swift` at swift-6.4.3-RELEASE; THIRD_PARTY_NOTICES.md, row
CFDateFormatter). What is adapted from it lies in
`ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/` (ADR-0099):
`DateFormatterState.swift`, `ICUDateFormatter.swift` and `FormatterContext.swift`. Nashi's own are
`DateFormatter.swift` (the class), `CalendarICUName.swift` (the calendars ICU has) and
`FormatterCapitalization.swift` (what ICU is given for a context) of
`Sources/Foundation/ValueTypes/Essentials/`. All are compiled into FoundationEssentials, whose `JSONEncoder` and `JSONDecoder` take the class as the payload
of `formatted(_:)` (ADR-0092): it is the one `DateFormatter` of the target. The two
enumerations, `Formatter.Context` and the `NSRange` that `getObjectValue(_:for:range:)` takes
are the C types of `ThirdParty/swift-foundation/Sources/_FoundationCShims/include/NashiFormatterTypes.h`
(README `date-formatter-types`), which Foundation's `NSRange.h` includes. The error of a failed
`getObjectValue(_:for:range:)` is `CocoaError(.formatting)`, which converts to the `NSError` of
domain `NSCocoaErrorDomain` and code 2048.

Oracle answers the implementation uses, each with the public probe that records it:

- `Style` and `Behavior` keep a raw value no case has (`Style_init_rawValue_large`,
  `Style_init_rawValue_unlisted`, `Style_unlisted_value_as_dateStyle`,
  `Behavior_init_rawValue_unlisted`, `Behavior_init_rawValue_large`): they are enumerations of
  the header that Swift imports as open.
- A date style whose raw value (5) no case has reads back 5 and formats as `medium`: `dateFormat`
  reads "MMM d, y" and the text is "Jan 2, 2001" (`Style_unlisted_value_as_dateStyle_text`).
  This contradicts the comment of CFDateFormatter.c's `__ResetUDateFormat`, which makes `full`
  the style of an unknown value, and agrees with its `__CreateCFDateFormatter`, which makes
  such a value `medium`; the implementation takes `medium` for both styles.
- Assigning `Behavior.default`, to a formatter or to the type property, reads back
  `behavior10_4` (`formatterBehavior_set_default_case`, `defaultFormatterBehavior_set_other_value`).
- `Formatter.Context` has the raw values 0 through 5 in the order of [FC]
  (`Context_raw_values`) and keeps a raw value no case has, -1 and 6 among them
  (`Context_init_rawValue_range`): an enumeration of the header that Swift imports as open.
  `dynamic` capitalizes as `unknown` does (`formattingContext_dynamic_fr_FR`).
- The week fields follow the locale's week rules, not the assigned calendar's first weekday and
  minimum days in the first week (`calendar_first_weekday_used_for_week_fields`).
- An assigned format and relative formatting together leave an empty pattern, whichever was set
  first: the text is empty and `dateFormat` still reads the format
  (`doesRelativeDateFormatting_distant_date_with_dateFormat`,
  `doesRelativeDateFormatting_set_before_dateFormat`). This contradicts CFDateFormatter.c,
  where a format assigned after the flag is used.
- Assigning `nil` to `twoDigitStartDate` gives the default again: after 1976-01-06 and then
  `nil`, the property reads non-nil and `50-02-14` parses as 14 February 1950
  (`twoDigitStartDate_set_nil_then_year_50`); `twoDigitStartDate_set_nil` records the same
  read-back and a parse of `76-02-14`, which alone does not separate the two readings.
- Answers of the goldens of `Foundation/JSONEncoder` and `Foundation/JSONDecoder`, whose
  `formatted(_:)` strategies call this class: `string(from:)` rounds to the nearest
  millisecond with a tie toward +infinity after adding the 1970 offset in seconds, so that
  -1.0625 s is `23:59:58.938` and -1.9995 s `23:59:58.000` (`date_formatted_fraction_tie_before_1970`,
  as stated in `docs/spec/Foundation/JSONEncoder.md`); `date(from:)` may leave U+200B unread,
  which `CharacterSet.whitespaces` holds (`date_formatted_trailing_whitespace_zwsp`), and asks
  FoundationEssentials' own whitespace set of CoreFoundation's members for it.
- `getObjectValue(_:for:range:)` throws an error of domain `NSCocoaErrorDomain` and code 2048
  and leaves the object and the range as they were when the text holds no date
  (`getObjectValue_failure_throws`, `getObjectValue_failure_leaves_object`,
  `getObjectValue_failure_range`); after a success the range keeps its location and its length
  is the part of the text that was read, text after the date included
  (`getObjectValue_subrange_in`, `getObjectValue_range_with_trailing_text`).

- On a formatter whose calendar nobody assigned, an `isLenient` nobody assigned parses as
  `false` does: day 30 of February, hour 24 and month 13 give nil both unassigned and with
  `false` (`date_from_no_calendar_{day_past_month_end,hour_twenty_four,month_thirteen}` with
  the suffixes `_lenient_unassigned` and `_lenient_false`). With `true` they roll over to the
  instants 5184000 (2001-03-02), 172800 (2001-01-03 00:00) and 31536000 (2002-01-01), in
  seconds since the reference date, UTC (the same probes with `_lenient_true`). A formatter
  with an assigned calendar takes day 30 of February and hour 24 without leniency
  (`date_from_day_past_month_end`, `date_from_hour_twenty_four`): the implementation makes
  the format strict unless `true` was assigned, and leaves the calendar ICU opens for an
  assigned calendar as ICU opens it unless `isLenient` was assigned.

Ended the process:

- `getObjectValue(_:for:range:)` with a range that does not lie inside the text.
- A calendar the toolchain's ICU does not list among its calendar types (`.vietnamese`):
  `nashiUnimplemented("DateFormatter.calendar")` when a text is made with it.

Not probed (R62):

- A time style whose raw value no case has, used to format: the implementation takes `medium`,
  as for the date style. A probe that sets `timeStyle` to `Style(rawValue: 5)!` with
  `dateStyle = .none` and records the text and `dateFormat` settles it.
- A `Formatter.Context` whose raw value no case has (-1 or 6), assigned to `formattingContext`:
  the implementation capitalizes as for `unknown`. A probe that assigns
  `Formatter.Context(rawValue: 6)!` to a `fr_FR` formatter with the pattern "MMMM" and records
  the text and the read-back raw value settles it.
- An assigned format, relative formatting and a style together, and relative formatting
  switched off again after a format: the implementation leaves the format out while the flag
  is on and uses it once it is off. Probes that set `dateStyle = .medium`, `dateFormat`, and the
  flag, and one that sets the format, the flag, then `false`, each recording the text, settle
  them.

On 2026-12-14, `make conform FILTER=Foundation/DateFormatter` reported 496 of 496 public
probes passing on the Nashi target, including all six original coding round trips and the
normalized archive layout. The object `getObjectValue(_:for:range:)` stores is the `Date`
bridged to the target's `NSDate`.
