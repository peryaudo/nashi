<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Calendar

Spec memo for the value type `Calendar` and its nested enumerations (PROMPT.md §7.6 step 2).
Every statement is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks
what the pages do not say; each such item names the public probes that ask the oracle. Probe
names are relative to `conformance/probes/Foundation/Calendar/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `B` stands for
`https://developer.apple.com/documentation/foundation/calendar`.

| Tag | Page |
|---|---|
| [C] | B |
| [Id] | B/identifier-swift.enum and its 27 case pages B/identifier-swift.enum/`<case>` |
| [Co] | B/component and its 19 case pages B/component/`<case>` |
| [MP] | B/matchingpolicy and its 4 case pages |
| [RP] | B/repeatedtimepolicy and its 2 case pages |
| [SD] | B/searchdirection and its 2 case pages |
| [init] | B/init(identifier:) |
| [cur] | B/current, B/autoupdatingcurrent |
| [id] | B/identifier-swift.property |
| [loc] | B/locale |
| [tz] | B/timezone |
| [fw] | B/firstweekday |
| [md] | B/minimumdaysinfirstweek |
| [sym] | B/amsymbol, B/pmsymbol, B/weekdaysymbols, B/shortweekdaysymbols, B/veryshortweekdaysymbols, B/standaloneweekdaysymbols, B/shortstandaloneweekdaysymbols, B/veryshortstandaloneweekdaysymbols, B/monthsymbols, B/shortmonthsymbols, B/veryshortmonthsymbols, B/standalonemonthsymbols, B/shortstandalonemonthsymbols, B/veryshortstandalonemonthsymbols, B/quartersymbols, B/shortquartersymbols, B/standalonequartersymbols, B/shortstandalonequartersymbols, B/erasymbols, B/longerasymbols |
| [min] | B/minimumrange(of:) |
| [max] | B/maximumrange(of:) |
| [rng] | B/range(of:in:for:) |
| [ord] | B/ordinality(of:in:for:) |
| [di] | B/dateinterval(of:for:) |
| [di2] | B/dateinterval(of:start:interval:for:) |
| [addc] | B/date(byadding:to:wrappingcomponents:) |
| [addv] | B/date(byadding:value:to:wrappingcomponents:) |
| [from] | B/date(from:) |
| [dc] | B/datecomponents(_:from:) |
| [dcin] | B/datecomponents(in:from:) |
| [dcd] | B/datecomponents(_:from:to:)-2kcg (two dates) |
| [dcc] | B/datecomponents(_:from:to:)-5g20t (two `DateComponents`) |
| [comp] | B/component(_:from:) |
| [sod] | B/startofday(for:) |
| [cmp] | B/compare(_:to:togranularity:) |
| [eq] | B/isdate(_:equalto:togranularity:) |
| [sd] | B/isdate(_:insamedayas:) |
| [rel] | B/isdateintoday(_:), B/isdateinyesterday(_:), B/isdateintomorrow(_:) |
| [we] | B/isdateinweekend(_:) |
| [wi] | B/dateintervalofweekend(containing:) |
| [wi2] | B/dateintervalofweekend(containing:start:interval:) |
| [nw] | B/nextweekend(startingafter:direction:) |
| [nw2] | B/nextweekend(startingafter:start:interval:direction:) |
| [enum] | B/enumeratedates(startingafter:matching:matchingpolicy:repeatedtimepolicy:direction:using:) |
| [next] | B/nextdate(after:matching:matchingpolicy:repeatedtimepolicy:direction:) |
| [set] | B/date(bysetting:value:of:) |
| [seth] | B/date(bysettinghour:minute:second:of:matchingpolicy:repeatedtimepolicy:direction:) |
| [mat] | B/date(_:matchescomponents:) |
| [sqc] | B/dates(byadding:startingat:in:wrappingcomponents:) |
| [sqv] | B/dates(byadding:value:startingat:in:wrappingcomponents:) |
| [sqm] | B/dates(bymatching:startingat:in:matchingpolicy:repeatedtimepolicy:direction:) |
| [NSC] | https://developer.apple.com/documentation/foundation/nscalendar (declaration, availability, and the conformance list; fetched again 2026-12-08) |
| [NCo] | https://developer.apple.com/documentation/foundation/nscopying/copy(with:) |
| [SF] | Apple's official OSS: https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Calendar/Calendar.swift (the tag the toolchain is pinned to) |
| [SFI] | Apple's official OSS: https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift |
| [ICU] | Apple's official OSS: https://github.com/swiftlang/swift-foundation-icu/tree/swift-6.4.3-RELEASE/icuSources/i18n (`calendar.cpp`, `hinducal.cpp`) |
| [AICU] | Apple's official OSS: https://github.com/apple-oss-distributions/ICU at the tag ICU-76142.2, `icu/icu4c/source/i18n/` (`hinducal.cpp`, `hinducal.h`, `astro.cpp`, `astro.h`, `calendar.cpp`, `unicode/calendar.h`, `vietnamesecal.cpp`, `chnsecal.cpp`, `gregoimp.cpp`); the tags ICU-76133 and ICU-76142.3.1 hold the same `hinducal.cpp` and `astro.cpp` (fetched 2026-12-08, Vietnamese sources and `gregoimp.cpp` checked 2026-12-13) |
| [DC] | https://developer.apple.com/documentation/foundation/datecomponents (member list only) |
| [DI] | https://developer.apple.com/documentation/foundation/dateinterval (member list only) |

## Scope

In this area, 161 entries of `api-docs/Foundation.json` with `"area": "Foundation/Calendar"`:

- the struct `Calendar` and its 62 members [C]: the initializer, the two type properties, 25
  instance properties, and 34 methods;
- the five nested enumerations with their 54 cases: `Identifier` (27), `Component` (19),
  `MatchingPolicy` (4), `RepeatedTimePolicy` (2), `SearchDirection` (2);
- the conformances the type pages list: for `Calendar`, `Equatable`, `Hashable`, `Encodable`,
  `Decodable`, `CustomStringConvertible`, `CustomDebugStringConvertible`, `CustomReflectable`,
  `Sendable`, `ReferenceConvertible`; for `Identifier`, `Equatable`, `Hashable`, `Encodable`,
  `Decodable`, `CustomDebugStringConvertible`, `Sendable`; for `MatchingPolicy` and
  `RepeatedTimePolicy`, `Equatable`, `Hashable`, `Encodable`, `Decodable`, `Sendable`; for
  `Component` and `SearchDirection`, `Equatable`, `Hashable`, `Sendable`;
- `NSCalendar` [NSC] as kind `class`, by type only (`membersTranscribed: false`), because
  `Calendar.ReferenceType` names it.
- For the Nashi target (see "On the target"): `NSCalendar:NSCopying` and
  `NSCalendar.copy(with:)` [NSC], [NCo], which `ReferenceConvertible` asks of a reference type,
  and `Calendar:_ObjectiveCBridgeable` with its four requirements, whose names and types are
  those of [SF] (no developer.apple.com page documents them).

Not in this area, and absent from `api-docs` until their own areas add them:

- `Calendar.RecurrenceRule` and `Calendar.CalendarDayChangedMessage` [C]: areas of their own.
- The members of `NSCalendar` other than `copy(with:)`, and the behavior of bridging with `as`
  (declared as traps on the target, see "On the target").
- `DateComponents`, `DateInterval`, `Date`, `TimeZone`, `Locale`: the probes use them as inputs
  and to read results (the memberwise initializer and the fields of `DateComponents` that [DC]
  lists, `start` and `duration` of `DateInterval` [DI], `timeIntervalSinceReferenceDate`,
  `TimeZone(identifier:)`, `Locale(identifier:)`), so a difference in those types shows up here
  too.
- `Copyable`, `Escapable`, and `SendableMetatype`, which the type pages also list: every struct
  and enum has them and no declaration states them.
- The conformances have no member pages under [C]; only the conformance is documented. Their
  members are the requirements of those protocols, and all their behavior is "Unspecified" below.

## Documented behavior

Type [C]
- A calendar relates calendar units (eras, years, months, weeks, days, ...) to absolute points
  in time and offers calculation and comparison of dates. Available from iOS 8.0; nothing in the
  area is deprecated. Later additions: `dateInterval(of:for:)`,
  `dateIntervalOfWeekend(containing:)`, `nextWeekend(startingAfter:direction:)` iOS 10.0;
  `Component.isLeapMonth` iOS 17.0; `Component.dayOfYear` and the three `dates(...)` methods
  iOS 18.0; `Component.isRepeatedDay` and eleven `Identifier` cases (`bangla`, `dangi`,
  `gujarati`, `kannada`, `malayalam`, `marathi`, `odia`, `tamil`, `telugu`, `vietnamese`,
  `vikram`) iOS 26.0.

`init(identifier:)`, `identifier` [init], [id], [Id]
- The initializer makes a calendar of the given kind; `identifier` is read-only and gives it back.
- [Id] names sixteen long-standing systems. Notes on single cases: Gregorian is the common civil
  calendar; `islamicTabular` is computed arithmetically from the astronomical epoch;
  `islamicUmmAlQura` follows the astronomical calculation used in Saudi Arabia. The eleven
  iOS 26 cases have no description.

`current`, `autoupdatingCurrent` [cur]
- `current` is the user's calendar as it is when read and does not follow later changes of the
  settings. `autoupdatingCurrent` follows them until it is mutated. An autoupdating calendar
  compares equal only to another autoupdating calendar.

`locale`, `timeZone`, `firstWeekday`, `minimumDaysInFirstWeek` [loc], [tz], [fw], [md]
- All four are read-write. `locale` is optional, and a calendar made with the initializer has no
  locale ([sym], note on every symbol page).
- `firstWeekday` is one-based with 1 meaning Sunday in the Gregorian and ISO 8601 calendars; its
  default depends on calendar and locale, and an app may assign it.
- `minimumDaysInFirstWeek` is described only as the minimum number of days in the first week.

Symbols [sym]
- Twenty read-only properties give names localized to the calendar's `locale`: AM and PM;
  weekdays and months in full, short, and very short forms, each also as a stand-alone form;
  quarters in full and short forms, each also stand-alone; eras in short and long forms.
- Stand-alone forms are for use on their own (a header); the others are for use inside a date.
- For English and the Gregorian calendar the pages give: AM/PM; Sunday first among seven
  weekdays (full, three-letter, one-letter); January first among twelve months (full,
  three-letter, one-letter); "1st quarter".."4th quarter" and Q1..Q4; BC/AD and their long names.

`minimumRange(of:)`, `maximumRange(of:)` [min], [max]
- The smallest and the largest range of values a component can take in this calendar, as a
  half-open `Range<Int>`, or nil when it cannot be computed. For the Gregorian day the minimum
  range covers 1 through 28 and the maximum 1 through 31.

`range(of:in:for:)`, `ordinality(of:in:for:)` [rng], [ord]
- `range` gives the values a smaller component takes within the larger component that contains
  the date (days of that month, for example). `ordinality` gives the one-based position of the
  smaller component within the larger one at that date.
- Both give nil when the larger component is not logically larger than the smaller one, or the
  pair makes no sense or is undefined.
- Ordinality is usually not the decomposed value: a time in the first hour of a day has hour
  ordinality 1 within the day. Week-of-month ordinality is 0 for days before the first week of
  the month.

`dateInterval(of:for:)`, `dateInterval(of:start:interval:for:)` [di], [di2]
- The start and length of the component that contains the date. The first form gives an optional
  `DateInterval`; the second writes start and length through two `inout` arguments and tells by
  its result whether they could be computed.

`date(byAdding:to:wrappingComponents:)`, `date(byAdding:value:to:wrappingComponents:)` [addc], [addv]
- Add a set of component amounts, or an amount of one component, to a date; nil when no date can
  be computed. `wrappingComponents` defaults to false; when true a component that overflows
  wraps around within its range and does not carry into larger components.

`date(from:)` [from]
- Finds the date the components describe; nil when none matches.

`dateComponents(_:from:)`, `dateComponents(in:from:)`, `component(_:from:)` [dc], [dcin], [comp]
- `dateComponents(_:from:)` gives the requested components of a date in the calendar's time
  zone. `dateComponents(in:from:)` gives all components as seen in the given time zone, which
  replaces the calendar's own for that call. `component(_:from:)` gives one component's value.

`dateComponents(_:from:to:)` [dcd], [dcc]
- The difference between two points, expressed in the requested components.
- In the `DateComponents` form, a field that is missing but needed to fix a date takes its base
  value (day 1, time 0); a `timeZone` set on either operand is used for that operand; a
  `calendar` set on it replaces the receiver for that operand; when both are set the time zone
  wins over the calendar's. Missing years or years before the calendar's start are discouraged.

`startOfDay(for:)` [sod]
- The first moment of the date's day. With two midnights it is the first; with none it is the
  first moment that exists.

`compare(_:to:toGranularity:)`, `isDate(_:equalTo:toGranularity:)`, `isDate(_:inSameDayAs:)` [cmp], [eq], [sd]
- Two dates are the same at a granularity when they agree in that component and in every larger
  one; otherwise `compare` gives ascending or descending. `inSameDayAs` is the day case.

`isDateInToday(_:)`, `isDateInYesterday(_:)`, `isDateInTomorrow(_:)` [rel]
- Whether the date lies in the current day, the one before, or the one after, by this calendar.

`isDateInWeekend(_:)`, `dateIntervalOfWeekend(containing:)` and its `inout` form, `nextWeekend(startingAfter:direction:)` and its `inout` form [we], [wi], [wi2], [nw], [nw2]
- Weekends are defined by calendar and locale, and need not begin or end at a day boundary.
- `dateIntervalOfWeekend` gives the weekend that contains the date, or nil (`false` in the
  `inout` form) when the date is not in a weekend.
- `nextWeekend` gives the first weekend that starts strictly after the date, or with `.backward`
  the last one strictly before it; nil (`false`) when the calendar and locale have no weekend.
  `direction` defaults to `.forward`.

`enumerateDates(...)`, `nextDate(...)`, `dates(byMatching:...)` [enum], [next], [sqm], [MP], [RP], [SD]
- Search from a date for dates that match the given components. `matchingPolicy` has no default
  in `enumerateDates` and `nextDate` and defaults to `.nextTime` in `dates(byMatching:)`;
  `repeatedTimePolicy` defaults to `.first` and `direction` to `.forward` everywhere.
- A result never is the start date itself: between the start and a result lies at least one date
  that does not match, or the start does not match.
- A backward search finds the same matches a forward search would: unspecified smaller
  components are at their start (minute 27 gives second 0 in both directions; an hour match
  gives minute 0, not 59), and "first" of a repeated time is first in forward time order.
- Results have whole seconds unless `nanosecond` was given, which is then kept as closely as a
  floating-point date allows.
- When the wanted time does not exist (a daylight-saving gap, a short month): `.nextTime` gives
  the next instant that exists (no 2:37 gives 3:00); `.nextTimePreservingSmallerComponents`
  moves the missing component forward and keeps the smaller ones (3:37);
  `.previousTimePreservingSmallerComponents` moves it backward (1:37); `.strict` keeps searching
  for an exact match as far as needed, within implementation limits (the next real February 29
  and never March 1).
- When the wanted time occurs twice, `.first` or `.last` picks the occurrence.
- `enumerateDates` calls the block with the date, a flag telling whether the match is exact, and
  an `inout` stop flag; setting it ends the enumeration. With `.strict` and no possible match the
  block gets nil and the enumeration ends. `nextDate` gives one result or nil and follows the
  same rules. `dates(byMatching:)` gives a sequence that ends instead of yielding nil.

`date(bySetting:value:of:)` [set]
- Sets one component and tries to keep the smaller ones. Larger or coupled components may change.
  When the component already has the value the result may be the given date. When the time does
  not exist the next one that does is returned. The page calls the exact behavior
  implementation-defined: the result is looked for within the next larger component (a weekday is
  looked for within the week of the date, forward or backward).

`date(bySettingHour:minute:second:of:matchingPolicy:repeatedTimePolicy:direction:)` [seth]
- A date on the same day with the given time of day, which may lie before the given date; when
  that time does not exist, the next one that does, possibly on another day. Defaults:
  `.nextTime`, `.first`, `.forward`.

`date(_:matchesComponents:)` [mat]
- True when the date has every component the argument sets. Suggested for checking whether a
  search result is an exact match.

`dates(byAdding:startingAt:in:wrappingComponents:)`, `dates(byAdding:value:startingAt:in:wrappingComponents:)` [sqc], [sqv]
- A sequence made by adding the components, or `value` (default 1, may be negative) of one
  component, to the start again and again. With a range the sequence ends at the first result
  outside it; the start need not lie in the range, but when the first result lies outside, the
  sequence is empty. The result type is opaque: a `Sendable` sequence of `Date`.

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it. `<id>` stands for each of the 27
identifiers and `<c>` for each component case except `calendar` and `timeZone`.

Identifiers and the enumerations
- What each identifier's calendar reports for one fixed instant, and its month and day ranges
  there (the eleven iOS 26 cases have no description at all): `identifier_<id>_round_trip`,
  `identifier_<id>_components`, `identifier_<id>_ranges`.
- The text of `Identifier.debugDescription`: `identifier_debug_description_common`,
  `identifier_debug_description_islamic`, `identifier_debug_description_reflecting`.
- The coded form of `Identifier`, `MatchingPolicy`, and `RepeatedTimePolicy`, and the error for
  a value that is unknown or of the wrong type: `identifier_encode_json_common`,
  `identifier_encode_json_islamic`, `identifier_encode_decode_round_trip`,
  `identifier_decode_unknown_string`, `identifier_decode_unknown_number`,
  `identifier_decode_nested_array`, `MatchingPolicy_encode_json`,
  `MatchingPolicy_encode_decode_round_trip`, `MatchingPolicy_decode_unknown_number`,
  `MatchingPolicy_decode_string`, `RepeatedTimePolicy_encode_json`,
  `RepeatedTimePolicy_encode_decode_round_trip`, `RepeatedTimePolicy_decode_unknown_number`,
  `RepeatedTimePolicy_decode_string`.
- Equality and hashing of the five enumerations: `identifier_hash_set_dedup`,
  `identifier_dictionary_key`, `identifier_gregorian_iso8601_differ`,
  `MatchingPolicy_hash_set_dedup`, `RepeatedTimePolicy_hash_set_dedup`,
  `SearchDirection_equality`, `SearchDirection_hash_set_dedup`, `SearchDirection_dictionary_key`,
  `Component_equality`, `Component_hash_set_dedup`, `Component_dictionary_key`.

Components
- The value of every component for a mid-year instant and for an instant at a week-year
  boundary, and what adding one of it does (the quarter is called largely unimplemented [Co];
  `isLeapMonth`, `isRepeatedDay`, `dayOfYear` have no description): `component_<c>_value`,
  `component_<c>_boundary`, `component_<c>_add_one`.
- What requesting `.calendar` and `.timeZone` puts into the result, and whether they are set
  when not requested: `component_calendar_requested`, `component_calendar_not_requested`,
  `component_calendar_date_round_trip`, `component_timeZone_requested`,
  `component_timeZone_not_requested`, `component_timeZone_only`.
- Fields that were not requested, an empty request, every unit at once:
  `dateComponents_from_unrequested_are_nil`, `dateComponents_from_empty_set`,
  `dateComponents_from_every_unit`, `dateComponents_from_is_leap_month_requested_gregorian`.
- Fractions of a second, dates before the common era, in the days the Gregorian reform skipped,
  and far away: `dateComponents_from_nanosecond_half`, `component_nanosecond_fraction`,
  `dateComponents_from_before_common_era`, `dateComponents_from_before_gregorian_reform`,
  `dateComponents_from_distant_future`.
- A repeated hour seen from both of its occurrences: `dateComponents_from_repeated_hour_first`,
  `dateComponents_from_repeated_hour_second`.
- Which fields `dateComponents(in:from:)` fills, and whether the result carries the zone and a
  calendar with that zone: `dateComponents_in_every_field`,
  `dateComponents_in_result_carries_zone_and_calendar`, `dateComponents_in_date_round_trip`,
  `dateComponents_in_receiver_zone_unchanged`.

Settings
- The identifier after other settings change, and with a locale that names another calendar:
  `identifier_kept_after_mutation`,
  `identifier_kept_after_locale_with_japanese_calendar_keyword`.
- Assigning nil to `locale`; whether assigning a locale resets a `firstWeekday` or
  `minimumDaysInFirstWeek` assigned before: `locale_set_nil`, `locale_set_after_first_weekday`,
  `locale_set_after_minimum_days`. Observed: assigning nil to a calendar that has a locale
  keeps that locale, so `locale` still reads as non-nil afterwards (oracle observation, job
  001795520620882-b82ffcb8, `locale_set_nil`). `encode_json_nil_locale` and
  `equal_locale_nil_versus_set` therefore observe a calendar that still has the en_US locale,
  not one without a locale.
- The default `firstWeekday` and `minimumDaysInFirstWeek` per locale and for ISO 8601:
  `firstWeekday_locale_en_US`, `firstWeekday_locale_en_GB`, `firstWeekday_locale_ar_SA`,
  `firstWeekday_iso8601`, `minimumDaysInFirstWeek_locale_en_US`,
  `minimumDaysInFirstWeek_locale_en_GB`, `minimumDaysInFirstWeek_locale_de_DE`,
  `minimumDaysInFirstWeek_iso8601`.
- Values outside 1...7: `firstWeekday_set_out_of_range` (8),
  `firstWeekday_set_zero_after_valid`, `firstWeekday_set_negative_after_valid`,
  `minimumDaysInFirstWeek_set_out_of_range`. The three `firstWeekday` probes first assign a
  valid value that is neither the locale's default nor what wrapping or clamping would give, so
  that "ignored", "reset to the default", "wrapped", and "clamped" each record another number.
- What the two week settings change (week intervals, week numbers, the week-numbering year,
  week of month) and what they leave alone: `firstWeekday_changes_week_interval`,
  `firstWeekday_changes_week_of_year`, `firstWeekday_does_not_change_weekday`,
  `minimumDaysInFirstWeek_changes_week_of_year`, `minimumDaysInFirstWeek_changes_week_of_month`,
  `weekdaySymbols_independent_of_firstWeekday`, `isDateInWeekend_independent_of_firstWeekday`.
- Value semantics of every setting: `locale_copy_independent`, `timeZone_copy_independent`,
  `firstWeekday_copy_independent`, `minimumDaysInFirstWeek_copy_independent`,
  `copy_keeps_all_settings`.
- `current` and `autoupdatingCurrent`, as far as the answer does not depend on the user's
  settings: `autoupdatingCurrent_equals_itself`, `autoupdatingCurrent_not_equal_to_current`,
  `autoupdatingCurrent_mutated_copy`, `current_equals_itself`,
  `current_mutated_copy_keeps_assignment`. `autoupdatingCurrent_mutated_copy` assigns a
  `firstWeekday` computed to differ from the one the calendar has, so the assignment cannot
  coincide with the device's setting, and records only whether it was kept and whether the copy
  still equals an autoupdating calendar.

Symbols
- The symbols for locales other than English, where the pages give no values:
  `<property>_en_US`, `<property>_fr_FR`, `<property>_ja_JP` for each of the twenty properties.
- Whether stand-alone forms differ from the in-date forms where the language distinguishes them:
  `symbols_standalone_differ_from_format`.
- Month and era lists of calendars with other month and era counts:
  `monthSymbols_hebrew_calendar`, `monthSymbols_islamic_calendar`,
  `eraSymbols_japanese_calendar`, `eraSymbols_buddhist_calendar`.

Ranges, ordinality, intervals
- The ranges of every component, of `.calendar`, `.timeZone`, `.isLeapMonth`, and of calendars
  with leap months and many eras: the eight `minimumRange_*` and eight `maximumRange_*` probes.
- Which pairs `range` and `ordinality` call invalid, and what the same unit on both sides gives:
  `range_month_in_day_is_invalid`, `range_day_in_day_same_unit`, `range_calendar_in_year`,
  `ordinality_month_in_day_is_invalid`, `ordinality_day_in_day_same_unit`,
  `ordinality_calendar_in_year`.
- Hours of a day with a daylight-saving gap: `range_hour_in_day_spring_forward`,
  `ordinality_hour_in_day_after_spring_forward`.
- Week and quarter pairs, weekday ordinals, eras: `range_weekOfYear_in_month`,
  `range_day_in_weekOfMonth_at_month_start`, `range_day_in_quarter`, `range_month_in_quarter`,
  `range_day_in_era`, `range_year_in_era`, `range_weekdayOrdinal_in_month`,
  `ordinality_day_in_quarter`, `ordinality_quarter_in_year`, `ordinality_day_in_era`,
  `ordinality_weekdayOrdinal_in_month`, `ordinality_nanosecond_in_second`.
- The week-of-month ordinality 0 that [ord] mentions, and when it appears:
  `ordinality_weekOfMonth_in_month_before_first_week`,
  `ordinality_weekOfMonth_in_month_first_week`.
- The interval of each component, including those that are not spans of time, and days and hours
  at daylight-saving changes: `dateInterval_weekday`, `dateInterval_weekdayOrdinal`,
  `dateInterval_quarter`, `dateInterval_era`, `dateInterval_nanosecond`,
  `dateInterval_calendar_unit`, `dateInterval_timeZone_unit`,
  `dateInterval_isLeapMonth_unit_chinese_leap_month`, `dateInterval_isRepeatedDay_unit`,
  `dateInterval_dayOfYear`,
  `dateInterval_yearForWeekOfYear`, `dateInterval_day_spring_forward`,
  `dateInterval_day_fall_back`, `dateInterval_hour_repeated_first`.
- Whether the `inout` forms leave their arguments alone when they fail:
  `dateInterval_inout_calendar_unit_leaves_arguments`,
  `dateIntervalOfWeekend_inout_weekday_leaves_arguments`.

Arithmetic
- A day of month the target month lacks; the order in which several components are applied;
  February 29 plus a year: `date_byAdding_components_month_end_clamps`,
  `date_byAdding_components_month_and_day_order`,
  `date_byAdding_components_negative_month_and_day`, `date_byAdding_components_year_from_leap_day`,
  `date_byAdding_value_negative_months_clamp`, `date_byAdding_value_twelve_months`.
  The Foundation regressions `s100627`, `s102537` and `s103645` record February 28 when
  subtracting 48 months from February 29, 2000. `s103507` records March 1, 2002 when
  subtracting 24 months from February 29, 2004, and `s104800` records March 1, 1990 when
  subtracting 47 months from January 29, 1994. `date_byAdding_value_months_across_century`
  records March 1 of 2098 and 2102 when subtracting 72 and 24 months respectively from
  February 29, 2104 in UTC. The two-year offset previously inferred for the month-length
  check would have clamped the 2098 result to February 28. All the observations are
  consistent with subtracting the truncated quotient of the negative month divided by 12
  from the starting year, then subtracting one more year for the day clamp. Date
  construction continues to carry the month quotient into the year by addition.
- Days against hours across a daylight-saving change, and a sum that lands in the gap:
  `date_byAdding_components_day_across_spring_forward`,
  `date_byAdding_components_hours_across_spring_forward`, `date_byAdding_components_day_into_gap`,
  `date_byAdding_value_day_across_spring_forward`,
  `date_byAdding_value_seconds_across_spring_forward`, `date_byAdding_value_hour_across_fall_back`.
- What wrapping does per component: `date_byAdding_components_day_wrapping`,
  `date_byAdding_components_month_wrapping`, `date_byAdding_components_hour_wrapping`,
  `date_byAdding_value_day_wrapping`, `date_byAdding_value_weekday_wrapping`,
  `date_byAdding_value_month_wrapping_negative`.
- Empty components, zero, components that are no amounts, a time zone inside the components,
  very large amounts: `date_byAdding_components_empty_components`, `date_byAdding_value_zero`,
  `date_byAdding_components_weekday`, `date_byAdding_components_weekday_ordinal`,
  `date_byAdding_components_era`, `date_byAdding_components_quarter`,
  `date_byAdding_value_calendar_unit`, `date_byAdding_value_time_zone_unit`,
  `date_byAdding_components_components_with_other_time_zone`,
  `date_byAdding_components_large_day_count`, `date_byAdding_value_huge_year`.
- `date(from:)` with missing, empty, zero, negative, or overflowing fields:
  `date_from_year_only`, `date_from_missing_year`, `date_from_empty`, `date_from_month_overflow`,
  `date_from_day_overflow`, `date_from_day_zero`, `date_from_month_zero`,
  `date_from_negative_hour`, `date_from_minute_overflow`, `date_from_year_zero`.
- `date(from:)` with a time zone or another calendar inside the components, week-based fields,
  conflicting fields, a time in a gap, a repeated time, eras, a leap month, a quarter, a day of
  year: `date_from_components_time_zone_overrides`, `date_from_components_calendar_is_other`,
  `date_from_week_based`, `date_from_weekday_ordinal`, `date_from_weekday_conflicts_with_day`,
  `date_from_time_in_spring_gap`, `date_from_time_repeated_at_fall_back`,
  `date_from_era_zero_gregorian`, `date_from_era_japanese`, `date_from_chinese_leap_month`,
  `date_from_quarter_only`, `date_from_day_of_year`.
- How a difference is split among the requested components, its sign, and its behavior at month
  ends and daylight-saving changes: `dateComponents_between_dates_months_and_days`,
  `dateComponents_between_dates_negative`, `dateComponents_between_dates_months_from_month_end`,
  `dateComponents_between_dates_days_across_spring_forward`,
  `dateComponents_between_dates_hours_across_spring_forward`,
  `dateComponents_between_dates_weeks_and_days`,
  `dateComponents_between_dates_week_of_month_and_weekday`,
  `dateComponents_between_dates_nanoseconds`, `dateComponents_between_dates_era_and_quarter`,
  `dateComponents_between_dates_add_back`, `dateComponents_between_dates_unrequested_are_nil`.
- The `DateComponents` form with a missing year, empty operands, and the zone and calendar rules
  of [dcc]: `dateComponents_between_components_missing_fields_take_base_values`,
  `dateComponents_between_components_missing_year`,
  `dateComponents_between_components_empty_components`,
  `dateComponents_between_components_own_time_zones`,
  `dateComponents_between_components_one_time_zone_only`,
  `dateComponents_between_components_own_calendar`,
  `dateComponents_between_components_calendar_and_time_zone_both_set`.

Days and comparison
- Days without a midnight and with two: `startOfDay_no_midnight`, `startOfDay_two_midnights`,
  `startOfDay_spring_forward_day`, `startOfDay_matches_day_interval`.
- Granularities that are not nested spans (`weekday`, `weekOfMonth`, `calendar`, `quarter`,
  `dayOfYear`), sub-second granularity, the two occurrences of a repeated hour, weeks across a
  new year: `compare_same_weekday_other_week_by_weekday`, `compare_by_weekOfMonth`,
  `compare_by_calendar_unit`, `compare_same_quarter_by_quarter`, `compare_by_dayOfYear`,
  `compare_subsecond_by_second`, `compare_subsecond_by_nanosecond`,
  `compare_repeated_hour_by_hour`, `compare_week_across_new_year_by_weekOfYear`, and the
  `isDate_equalTo_*` probes of the same names.
- Whether "same month" needs the same year: `compare_same_month_number_other_year_by_month`,
  `isDate_inSameDayAs_same_day_number_other_month`.
- `isDateInToday`, `isDateInYesterday`, `isDateInTomorrow` for dates the clock cannot reach:
  the `*_distant_past`, `*_distant_future`, `*_reference_date` probes of each.

Weekends
- Which days are the weekend per locale, and its exact bounds: the fifteen public
  `isDateInWeekend_*` probes, `dateIntervalOfWeekend_saturday`,
  `dateIntervalOfWeekend_at_exact_start`, `dateIntervalOfWeekend_at_exact_end`,
  `dateIntervalOfWeekend_friday_he_IL`, `dateIntervalOfWeekend_sunday_en_IN`,
  `dateIntervalOfWeekend_friday_ar_SA`, `dateIntervalOfWeekend_spring_forward_weekend`.
- "Strictly after" and "strictly before" at the bounds and from inside a weekend:
  `nextWeekend_from_inside_weekend`, `nextWeekend_from_exact_weekend_start`,
  `nextWeekend_from_last_second_before_weekend`, `nextWeekend_backward_from_inside_weekend`,
  `nextWeekend_backward_from_exact_weekend_end`.

Searching
- A start that already matches, or lies inside the matching span: `nextDate_start_already_matches`,
  `nextDate_start_inside_matching_hour`, `nextDate_backward_start_already_matches`,
  `enumerateDates_start_matches_is_skipped`, `dates_byMatching_start_already_matches`.
- Each matching policy at a daylight-saving gap, forward and backward, and at a short month:
  `nextDate_gap_nextTime`, `nextDate_gap_nextTimePreservingSmallerComponents`,
  `nextDate_gap_previousTimePreservingSmallerComponents`, `nextDate_gap_strict`,
  `nextDate_gap_backward_nextTimePreservingSmallerComponents`,
  `nextDate_gap_backward_previousTimePreservingSmallerComponents`,
  `nextDate_gap_backward_strict_paris`, `nextDate_gap_backward_nextTime_paris`,
  `nextDate_day_31_next_time`,
  `nextDate_day_31_strict`, `nextDate_february_29_next_time`, `nextDate_february_29_strict`,
  `nextDate_february_29_backward_strict_from_2023`,
  `nextDate_february_29_previous_preserving`, `nextDate_february_29_next_preserving`,
  `enumerateDates_day_31_next_time`, `enumerateDates_day_31_strict`,
  `enumerateDates_day_31_previous_preserving`, `enumerateDates_day_31_next_preserving`.
- The exact-match flag for adjusted results: `enumerateDates_february_29_next_time_exact_flags`,
  `enumerateDates_daily_across_gap_next_time`.
- Each repeated-time policy in both directions, and a start between the two occurrences:
  `nextDate_repeated_default`, `nextDate_repeated_first`, `nextDate_repeated_last`,
  `nextDate_repeated_backward_first`, `nextDate_repeated_backward_last`,
  `nextDate_repeated_start_between_occurrences`, `enumerateDates_daily_across_repeat_first`,
  `enumerateDates_daily_across_repeat_last`.
- A search that cannot succeed, a year already past, what follows the only match:
  `nextDate_february_30_strict`, `nextDate_year_in_past_strict`,
  `enumerateDates_impossible_strict_passes_nil`, `enumerateDates_year_in_past`,
  `enumerateDates_never_stopping_block_on_single_match`, `dates_byMatching_impossible_strict_is_empty`.
- Nanoseconds in the request and a fraction in the start: `nextDate_nanosecond_requested`,
  `nextDate_start_fraction_dropped`, `enumerateDates_nanosecond_requested`,
  `dates_byMatching_nanosecond_requested`.
- Components that carry a time zone, a leap-month flag, a day of year, an era, or week fields:
  `nextDate_components_with_time_zone`, `nextDate_chinese_leap_month`, `nextDate_day_of_year`,
  `nextDate_era_and_year`, `nextDate_week_of_year`, `nextDate_weekday_ordinal`.
- `date(bySetting:value:of:)`, which [set] calls implementation-defined: direction of the move
  for each component, a value the component already has, values out of range, a day the month
  lacks, an hour in a gap, components that are no settable amount: the twenty-two public
  `date_bySetting_*` probes.
- `date(bySettingHour:...)`: times out of range, a time in a gap or repeated under each policy,
  the meaning of `direction`, a fraction in the given date: the nineteen public
  `date_bySettingHour_*` probes.
- `date(_:matchesComponents:)` with no component set, a fraction of a second, a time zone or a
  calendar inside the components, a value out of range: `date_matchesComponents_empty_components`,
  `date_matchesComponents_nanosecond_zero_against_fraction`,
  `date_matchesComponents_second_ignores_fraction`, `date_matchesComponents_components_time_zone`,
  `date_matchesComponents_components_calendar_is_other`,
  `date_matchesComponents_out_of_range_value`, `date_matchesComponents_is_leap_month_false`.

Sequences
- Whether the start itself is an element, and whether each step adds to the previous result or
  to the start (a month end tells them apart): `dates_byAdding_components_daily_first_three`,
  `dates_byAdding_components_month_end_does_not_drift`,
  `dates_byAdding_value_month_end_does_not_drift`, `dates_byAdding_value_year_from_leap_day`.
- The range's bounds, a start before, just before, and after the range:
  `dates_byAdding_components_range_ends_sequence`,
  `dates_byAdding_components_range_upper_bound_is_excluded`,
  `dates_byAdding_components_start_before_range`,
  `dates_byAdding_components_start_just_before_range`, `dates_byAdding_value_start_after_range`,
  `dates_byAdding_value_negative_value_leaves_range`, `dates_byMatching_range_ends_sequence`,
  `dates_byMatching_first_result_outside_range`.
- Nothing to add: `dates_byAdding_components_empty_components`, `dates_byAdding_value_zero_value`.
- Iterating one sequence twice: `dates_byAdding_value_can_be_iterated_twice`.

Conformances of `Calendar` (no member pages)
- What equality compares: `equal_same_settings`, `equal_different_time_zone`,
  `equal_different_locale`, `equal_different_first_weekday`, `equal_different_minimum_days`,
  `equal_first_weekday_set_to_default`, `equal_locale_nil_versus_set`,
  `equal_gregorian_iso8601`, `equal_utc_versus_gmt_identifier`, `equal_copy`.
  `equal_locale_nil_versus_set` compares two en_US calendars, since assigning nil keeps the
  locale (see Settings).
- Whether equal calendars hash alike: `hash_equal_same_settings`, `hash_set_dedup`,
  `hash_dictionary_key`, `hash_equal_after_same_mutations`. Only equality of hash values is
  recorded, never a hash value.
- The text of `description` and `debugDescription`: `description_gregorian`,
  `description_interpolation`, `description_changes_with_identifier`,
  `debugDescription_gregorian`, `debugDescription_versus_description`,
  `debugDescription_reflecting`.
- The mirror's children and display style: `mirror_child_labels`, `mirror_child_values`,
  `mirror_display_style`. For a child the probe records its label, the kind of its value, and
  its integer value, never a type name or an object description.
- The coded form and what a decoder needs: `encode_json_gregorian`,
  `encode_json_custom_week_settings`, `encode_json_nil_locale`, `decode_round_trip`,
  `decode_round_trip_custom_week_settings`, `decode_empty_object`, `decode_wrong_shape`,
  `decode_identifier_only`. `encode_json_nil_locale` codes the en_US locale, since assigning nil
  keeps it (see Settings).

## Not probed

- The contents of `current` and `autoupdatingCurrent`, and true answers of `isDateInToday`,
  `isDateInYesterday`, `isDateInTomorrow`: they depend on the user's settings and on the clock
  (PROMPT.md §7.1), and the type has no way to inject either.
- Everything a calendar without a locale answers for symbols, the first weekday, the minimum
  days of the first week, and weekends: the pages say only that no locale is set, and a probe
  could not tell a fixed fallback from the device's locale. Every probe that reads such a value
  assigns a locale first. Assigning nil does not remove a locale (see Settings), so no probe
  reaches a calendar without a locale by that route, and none observes how such a calendar is
  coded or compared.
- The time zone of a calendar that was never given one (the device's).
- `component(_:from:)` for `.calendar` and `.timeZone`, whose result type `Int` has no value for
  them, and `enumerateDates` with empty components: no outcome is documented and a probe that
  ends the process gets no golden (PROMPT.md §7.2).
- `dates(byAdding:value:startingAt:in:wrappingComponents:)` with `.calendar` as the component:
  no outcome is documented, and the oracle run ended the process in a probe that took the first
  three elements of that sequence (oracle observation, job 001795520620882-b82ffcb8), so the
  probe was withdrawn. The single addition `date(byAdding:value:to:wrappingComponents:)` with
  the same component answers nil (`date_byAdding_value_calendar_unit`).
- How far a `.strict` search goes before it gives up, beyond the two cases above.
- `TimeZone(secondsFromGMT:)` with an offset other than zero, and `TimeZone(identifier: "GMT+8")`:
  settled by the oracle (`description_nonzero_gmt_offset_timeZone`, `..._calendar`). The identifier
  of a zone made from an offset is `GMT+0100` / `GMT-0200`, and its description is
  `GMT (3600)` / `GMT (-7200)`; a zone made from the identifier `GMT+8` or `GMT-0330` has the
  identifier and the description `GMT+0800` / `GMT-0330` (so description is not always the
  identifier). The calendar's description embeds the zone's description. On the target a zone
  made from an identifier, and the zone of offset 0, describes itself as its identifier, any
  other as `GMT (<offset>)` (change 4 of `ThirdParty/swift-foundation/README.md`). Not probed:
  the description of `TimeZone(secondsFromGMT: 0)`, which the target gives as `GMT` (the same
  object as the zone of the identifier `GMT`); a golden of it would settle the case.
- `isRepeatedDay` of ICU calendars other than `.chinese`: settled for the nine identifiers of
  `component_isRepeatedDay_other_icu_calendars` (false for all but `.gregorian`, nil) and for
  `.hebrew`, `.islamic`, `.dangi` over 400 days (never true, never nil)
  (`..._other_icu_calendars_scan`). The thirteen other identifiers (coptic, both ethiopic, indian,
  buddhist, republicOfChina, islamicTabular, iso8601, vietnamese, bangla, malayalam, odia, tamil)
  are probed at one instant in `component_isRepeatedDay_more_icu_calendars`: all answer false
  but `.iso8601`, which answers nil (as `.gregorian`).
- Intercalary months of `.gujarati`, `.kannada`, `.marathi`, `.telugu`, `.vikram`: 2025 has none.
  `identifier_<id>_leap_month_2023` records era, year, month, day and `isLeapMonth` over 100 days
  from 2023-07-01 (the Hindu lunisolar leap month of 2023 falls in them) and the `date(from:)`
  round trip of each. The goldens record `isLeapMonth` false at every one of the 100 days for
  all five identifiers (the adhik month of 2023 is not flagged), and round trips that land a day
  off at repeated days (e.g. `.vikram` +1 at index 3, -1 at index 59); [AICU] computes both.
- The Hindu calendars beyond what the goldens cover, all as [AICU] computes them: the month
  starts of `.vikram` outside the table of 1956 to 2156 (and an index the table does not hold,
  which the C source reads out of bounds; the target computes the month start as outside the
  table), the solar calendars outside their tables of month starts, `minimumRange` and
  `maximumRange` of `.isRepeatedDay` (nil on the target, whose ICU field code for it is nil),
  and dates formatted by `DateFormatter` in these calendars (the toolchain's ICU formats them).
  Goldens of `date(byAdding:)`, `dateInterval(of:)` and `ordinality` of these identifiers at the
  table edges would settle them.
- Bridging to and from `NSCalendar`: no golden. Inputs that would settle it: a Gregorian
  calendar (UTC, en_US, `firstWeekday` 2) through `as NSCalendar` and back with `as Calendar`,
  recording equality with the original and the three settings; the same calendar as
  `AnyHashable` compared with the `AnyHashable` of its `NSCalendar`; and `as? Calendar` of the
  bridged object held in an `Any`.

## Probes

1151 probes: 943 public and 208 holdout (18.1%).

- 129 compile probes (`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names each under
  `compileProbe`): one per type, case, and member, and one per type for its conformances. A
  method is bound to a variable of its full function type, with every defaulted parameter
  spelled out; a read-write property to a `WritableKeyPath`; a read-only property to a `KeyPath`
  whose probe records that it is not writable. The three `dates(...)` methods return an opaque
  type, so their probes pass the result to a function that requires a `Sendable` sequence of
  `Date`. `compile_class_NSCalendar` also records that `Calendar.ReferenceType` is `NSCalendar`.
  A compile probe records one value because a probe that records nothing stops the run.
- Every member and every case has at least three public behavior probes (normal, boundary,
  interaction). Defaulted parameters are left out in at least one behavior probe of each method
  that has them, since a function type cannot show a default.
- The holdout repeats the public groups with other inputs (other identifiers, locales, time
  zones, dates, components, and coded shapes). The review of this unit found three holdout
  behaviors without a public probe (a backward `.strict` search, a backward `.nextTime` search
  at a gap, and `dateInterval(of:for:)` for `.isLeapMonth`); the public probes
  `nextDate_gap_backward_strict_paris`, `nextDate_gap_backward_nextTime_paris`,
  `nextDate_february_29_backward_strict_from_2023`,
  `dateInterval_isLeapMonth_unit_chinese_leap_month`, and
  `firstWeekday_set_negative_after_valid` now observe them with other inputs. No file-by-file
  proof exists that nothing else is observed only in the holdout.

Conventions: every probe names its calendar; every probe that reads a value the time zone or
locale decides names them explicitly (the `identifier_*_round_trip` and `init_identifier_basic`
probes read only `identifier`, and the `current` and `autoupdatingCurrent` probes use the
device's calendar). Instants are
written as seconds since the reference date with the UTC time in a comment, and recorded the
same way; a `DateInterval` is recorded as start and duration, a range as lower and upper bound,
`DateComponents` field by field. Daylight-saving cases use America/New_York in 2025 (gap on
March 9, repeat on November 2) and Europe/Paris in 2025; the day without a midnight is
2018-11-04 in America/Sao_Paulo and the day with two is 2025-11-02 in America/Havana. No probe
depends on the file system or the network; the only reads of the clock are the
`isDateInToday`, `isDateInYesterday`, and `isDateInTomorrow` probes, whose dates the clock
cannot reach, and the `current` and `autoupdatingCurrent` probes, which record nothing the
user's settings decide.

## On the target

Where the area's symbols come from on the Nashi target (ADR-0041): `Calendar`, its five nested
enumerations, `DateComponents`, `DateInterval`, `TimeZone`, and `Locale` are swift-foundation at
the pinned tag [SF], which Nashi's `Foundation` exports again (`Sources/Foundation/ValueTypes`).
Non-Gregorian identifiers are computed by swift-foundation's ICU calendar [SFI] over the
toolchain's ICU library (`docs/known-gaps.md`, "Foundation on the target": not built from the
pinned sources). Everything that [SF] declares for `Calendar` is therefore present, with these
exceptions:

- [SF] compiles the conformance to `ReferenceConvertible` (with `ReferenceType = NSCalendar`),
  the four `_ObjectiveCBridgeable` requirements, and `NSCalendar`'s
  `_HasCustomAnyHashableRepresentation` only in the framework build, so on the target neither the
  name `NSCalendar` nor the conformance exists. Without them `compile_class_NSCalendar` and
  `compile_conformances_Calendar` do not compile; both pass against the toolchain's Foundation on
  Linux, whose swift-corelibs-foundation adds them.
- Per [NSC], `NSCalendar` is a subclass of `NSObject` and conforms to `NSCopying`, `NSCoding`,
  `NSSecureCoding`, `CVarArg`, `Equatable`, `Hashable`, `CustomStringConvertible`, and
  `CustomDebugStringConvertible`; only `NSCopying` is needed by the protocol `ReferenceConvertible`
  that Nashi declares (`ReferenceType: NSObject, NSCopying`).

The target declares `NSCalendar` as an open `NSObject` subclass with `NSCopying`
and `NSSecureCoding`. See Foundation/DateComponents for its keyed coding and
identifier API. `Calendar` conforms to `ReferenceConvertible` with
`ReferenceType = NSCalendar` and the four bridging requirements from [SF].

The target bridge wraps the calendar value in an `NSCalendar` and reads the
stored calendar value on conversion back. Following [SF], the conditional
conversion succeeds for a reference and the unconditional conversion requires
a non-nil reference. The DateComponents probe
`calendar_identifier_raw_in_date_components` records the result of converting
a Gregorian reference and of casting a nil optional to `Calendar?`.

The bridge has no public probe for a round trip with a customized locale, time
zone and week settings or for unconditional conversion of a nil reference.

## Answered by the oracle: probes that fail against the toolchain's Foundation

Of the 943 public probes, 920 are listed in `conformance/PASSING.txt` (judged against the
toolchain's Foundation on Linux). The other 23, with what their goldens record (each
golden is `conformance/goldens/Foundation/Calendar/<probe>.json`):

Description text (`description_gregorian`, `debugDescription_gregorian`)
- A Gregorian calendar with time zone `TimeZone(identifier: "UTC")` and locale en_US describes
  itself, in both properties, as the identifier, the identifier again in parentheses, then
  `locale: en_US`, `time zone: GMT`, `firstWeekday: 1`, `minDaysInFirstWeek: 1`, separated by
  single spaces: the zone made from the identifier "UTC" is printed as `GMT`.
- [SF] builds the same shape from the identifier, the inner calendar's text, the locale
  identifier, the time zone's own `description`, and the two week settings. The probes that use
  other zones (`description_interpolation` with Asia/Jerusalem, `description_changes_with_identifier`,
  `debugDescription_versus_description`) pass on Linux, so the difference lies in the time-zone
  part of the text for the "UTC" zone.
- Answered (`description_utc_timeZone_text`): `TimeZone(identifier: "UTC")` and
  `TimeZone(identifier: "GMT")` both have the identifier `GMT`, the first describes itself as
  `GMT`, and a Gregorian calendar (en_US) in the second describes itself with `time zone: GMT`,
  the same text as in the "UTC" zone. Upstream outside the framework build writes such a zone
  (a fixed offset from GMT, ICU's) as `GMT (0)`; on the target it describes itself as its
  identifier, as every other zone does (`ThirdParty/swift-foundation/README.md`, change 4).

`isRepeatedDay` from a Chinese calendar (`component_isRepeatedDay_boundary`)
- A Chinese calendar in UTC at 2025-08-01T12:00:00Z (775742400) answers month 6, day 8, and
  `isRepeatedDay` false: the flag is set (to false), not nil, when it is asked of a non-Gregorian
  calendar. The Gregorian probe `component_isRepeatedDay_value` records nil for both the flag and
  `value(for: .isRepeatedDay)`.
- [SFI] fills the flag from ICU's repeated-day field when the component set contains it, but
  only in the framework build: the open ICU has no such field (the FIXME naming
  swift-foundation-icu issue 62), and outside that build the flag stays nil.
- Answered (`identifier_gujarati_isRepeatedDay_scan`): `.gujarati` (UTC, en_US) answers a flag,
  never nil, at each of the 62 noons from 2025-05-15, and true at two of them, whose days are 20
  and 12 in that order. Answered (`component_isRepeatedDay_chinese_without_month_day`): `.chinese`
  asked for `[.year, .isRepeatedDay]` at 2025-08-01T12:00:00Z answers year 42 and the flag false.
- On the target the code the framework build runs for the flag runs too (change 4 of
  `ThirdParty/swift-foundation/README.md`): a calendar of the toolchain's ICU answers false, as
  the ICU of iOS does for its calendars without repeated days, and the nine Hindu identifiers
  answer the flag of [AICU] (true at the repeated days of the five lunisolar ones, false for
  the four solar ones; `identifier_<id>_year_2025_repeated_days` records no nil).

The eleven iOS 26 identifiers (`identifier_<id>_components`, `identifier_<id>_ranges` for `bangla`,
`gujarati`, `kannada`, `malayalam`, `marathi`, `odia`, `tamil`, `telugu`, `vietnamese`, `vikram`;
`dangi` passes on Linux)
- All at 2025-06-15T12:00:00Z (771681600) in UTC with locale en_US; the components probe reads
  era, year, month, day, weekday, the ranges probe `range(of: .month, in: .year)` and
  `range(of: .day, in: .month)` (bounds as lower and upper, the upper excluded):

  | Identifier | era | year | month | day | weekday | months | days |
  |---|---|---|---|---|---|---|---|
  | bangla | 0 | 1432 | 2 | 31 | 1 | 1..<13 | 1..<32 |
  | gujarati | 0 | 2081 | 8 | 19 | 1 | 1..<13 | 2..<31 |
  | kannada | 0 | 1947 | 3 | 19 | 1 | 1..<12 | 2..<31 |
  | malayalam | 0 | 1200 | 11 | 1 | 1 | 1..<13 | 1..<33 |
  | marathi | 0 | 1947 | 3 | 19 | 1 | 1..<12 | 2..<31 |
  | odia | 0 | 1432 | 10 | 1 | 1 | 1..<13 | 1..<32 |
  | tamil | 0 | 1947 | 3 | 1 | 1 | 1..<13 | 1..<32 |
  | telugu | 0 | 1947 | 3 | 19 | 1 | 1..<12 | 2..<31 |
  | vietnamese | 78 | 42 | 5 | 20 | 1 | 1..<13 | 1..<30 |
  | vikram | 0 | 2082 | 4 | 4 | 1 | 1..<13 | 1..<31 |

- Readings of the table, from the goldens alone: `bangla`, `malayalam`, `odia`, `tamil` give
  day ranges starting at 1 and ending at 32 or 33 (exclusive); `kannada`, `marathi`, `telugu`
  agree with one another in every value, their month range ends at 12 (exclusive) where every
  other calendar's ends at 13, and like `gujarati` their day range starts at 2 (`gujarati`
  differs from them in year, month, and month range);
  `vietnamese` gives the same seven values as `chinese` and `dangi` at this instant (era 78,
  year 42 of the cycle, month 5, day 20).
- [ICU] at the pinned tag names `vikram`, `gujarati`, `kannada`, `marathi`, `telugu`, `bangla`,
  `malayalam`, `odia`, and `tamil` among ICU's calendar types and computes them in
  `hinducal.cpp`; it has no `vietnamese` type. [SFI] maps each identifier to the ICU keyword of
  the same name. The target selects the [AICU] engine for these identifiers as described below.
- Answered (`identifier_vietnamese_versus_chinese_1985`): at 1985-02-01T12:00:00Z (UTC)
  `.vietnamese` and `.chinese` answer the same: era 78, year 1, month 12, day 12, not a leap
  month. The two calendars also agree on the components and ranges at noon UTC on
  2025-06-15 (`identifier_vietnamese_components`, `identifier_vietnamese_ranges`).
- Answered (`identifier_vietnamese_lunar_new_years`): for 1968 through 1985, the first day
  of month 1 falls on different dates from `.chinese` in 1968 and 1969 only. Counting from
  January 1 as zero, the Vietnamese indices are 28 and 46 and the Chinese ones are 29 and 47.
- Answered (`identifier_vietnamese_date_from_components`): in era 78 at noon UTC, year 42,
  month 5, day 20 gives 771681600 seconds from the reference date and year 1, month 1, day 1
  gives -533736000 for both calendars.
- Answered (`identifier_vietnamese_leap_scan_2025`, `identifier_vietnamese_leap_scan_1967`,
  `identifier_vietnamese_scan_1800`, `identifier_vietnamese_scan_2200`): the goldens record
  400 days of year, month, day and leap-month fields per scan. Reconstruction supplies
  those fields and noon UTC with the era omitted. The first recorded offsets are 0,
  +21912, +87677 and -65766 days, respectively, consistent with resolving the supplied
  year in cycle 78 at the time of the oracle run. In [AICU], the Apple-specific
  code in `calendar.cpp` (`Calendar::clear`, rdar://14271954) sets the era of a
  Chinese-calendar subclass to the era at the current instant. The Vietnamese
  engine follows that rule in the calendar's time zone. An explicitly supplied
  era overrides the value set on clear.
- Answered (`identifier_vietnamese_date_from_month_day_only`): with both era and year
  omitted (UTC, en_US), month 1, day 1 at midnight gives -533779200 seconds from the
  reference date in both calendars. Month 5, day 20 at noon gives -521899200 for
  Vietnamese and -521812800 for Chinese. The Vietnamese results agree with
  construction in cycle 78, year 1.
- Answered (`identifier_vietnamese_symbols`): Vietnamese and Chinese month and era arrays
  agree in en_US (`First Month` through `Twelfth Month`, `BC`, `AD`) and vi_VN (`tháng 1`
  through `tháng 12`, `TCN`, `SCN`).
- Answered (`identifier_gujarati_days_of_june_2025`): the day of `.gujarati` (UTC, en_US) at
  the noons from 2025-06-01 to 2025-06-30 reads 6 to 12, 12 again, 13 to 24, then 26 (25 does not
  occur), 27 to 30, then 1 to 5: a day number may repeat or be skipped, and day 1 occurs on
  2025-06-26 although the day range at 2025-06-15 starts at 2 (that range belongs to the month
  that holds 2025-06-15, and its own day 1 is skipped).
- Answered (`identifier_kannada_month_range_by_instant`): `range(of: .month, in: .year)` of
  `.kannada` (UTC, en_US) is 1..<13 at noon of 2025-01-15 and 1..<12 at noon of 2025-09-15 and
  of 2026-03-15: the bound depends on the year that holds the instant.

## Left open on the target

The nine Hindu identifiers (`bangla`, `gujarati`, `kannada`, `malayalam`, `marathi`, `odia`,
`tamil`, `telugu`, `vikram`) are computed on the target as [AICU] computes them (ADR-0083): the
astronomy of `astro.cpp` (the Surya Siddhanta model, the modern solar longitude of the Tamil
calendar, the table of Vikram month starts 1956 to 2156 and the table of day corrections with
their repeated-day updates), the rules of `hinducal.cpp` (amanta for gujarati, kannada, marathi
and telugu, purnimanta for vikram, the eras Vikram and Saka, the month offset -7 of gujarati,
the solar day transitions of Bengal (midday), Kerala (13:12 by the sundial), Odisha (sunrise)
and Tamil Nadu (astronomical sunset), their year offsets, and the solar tables of month starts),
and the machinery of `calendar.cpp` that turns them into fields, ranges and dates. Every public
probe of the nine identifiers passes, among them a whole year (2025) of components, repeated
days and ranges for each (`identifier_<id>_year_2025_components`,
`identifier_<id>_year_2025_repeated_days`, `identifier_<id>_ranges_by_month_2025`) and the leap
months of 2023 with their round trips (`identifier_<id>_leap_month_2023`). The toolchain's ICU
holds an older `hinducal.cpp` with one lunisolar and one solar class whose regional subclasses
differ by name only; it is no longer used for these identifiers.

The target computes `.vietnamese` through the same engine (ADR-0083). [AICU]
`vietnamesecal.cpp` gives the astronomy a zone of UTC+8 before the 1968 transition and
UTC+7 afterward. The caller's zone still selects the civil day. In `chnsecal.cpp` the
Vietnamese setting bypasses the Chinese New Year adjustment table. It retains the common
winter solstice calculation, including the 1900–2100 corrections. The new moons between
solstices and the months without a major solar term determine New Year and leap months.
`astro.cpp` supplies the new moons, solstices and solar longitude corrections and computes
the events outside its tables. The toolchain's Chinese calendar supplies Vietnamese symbols
(change 4 of `ThirdParty/swift-foundation/README.md`). The target conformance run passed all
997 public Calendar probes, including `identifier_vietnamese_lunar_new_years`.

## Declarations

This area's declarations on the target are those of "On the target": `NSCalendar` with
`copy(with:)`, and the conformance of `Calendar` to `ReferenceConvertible` with its four bridging
requirements, every body a trap. The rest of the area's API is swift-foundation's [SF].
