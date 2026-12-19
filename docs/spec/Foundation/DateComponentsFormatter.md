<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/DateComponentsFormatter

Spec memo for the class and its nested types (PROMPT.md §7.6 step 2, ADR-0142). The
documentation summaries below are separate from the simulator observations. Probe names in
the observations refer to public goldens in `conformance/goldens/Foundation/DateComponentsFormatter/`.

## Sources

Fetched 2026-12-13 from developer.apple.com, one page at a time, at least 1.1 s apart, as the
page data the site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for `https://developer.apple.com/documentation/<path>`). `B` stands for
`https://developer.apple.com/documentation/foundation/datecomponentsformatter`.

| Tag | Page |
|---|---|
| [C] | B |
| [sc] | B/string(from:)-9exxn (date components) |
| [sfor] | B/string(for:) |
| [sft] | B/string(from:to:) |
| [sti] | B/string(from:)-7sj4j (time interval) |
| [loc] | B/localizedstring(from:unitsstyle:) |
| [au] | B/allowedunits |
| [afu] | B/allowsfractionalunits |
| [cal] | B/calendar |
| [clu] | B/collapseslargestunit |
| [iap] | B/includesapproximationphrase |
| [itr] | B/includestimeremainingphrase |
| [muc] | B/maximumunitcount |
| [us] | B/unitsstyle-swift.property |
| [zfb] | B/zeroformattingbehavior-swift.property |
| [fc] | B/formattingcontext |
| [rd] | B/referencedate |
| [gov] | B/getobjectvalue(_:for:errordescription:) |
| [U] | B/unitsstyle-swift.enum, with its case pages B/unitsstyle-swift.enum/`<case>` (spellout, full, short, brief, abbreviated, positional) and B/unitsstyle-swift.enum/init(rawvalue:) |
| [Z] | B/zeroformattingbehavior-swift.struct, with its constant pages B/zeroformattingbehavior-swift.struct/`<name>` (default, dropleading, dropmiddle, droptrailing, dropall, pad) and B/zeroformattingbehavior-swift.struct/init(rawvalue:) |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |
| [sa] | https://developer.apple.com/documentation/swift/setalgebra/init() |

B/init() and B/init(coder:) have no page (the site answers with its HTML shell); the class lists
no initializer of its own. A new instance is made with the `init()` it inherits through
`Formatter` from `NSObject`, which is not an entry of this area.

Oracle observations cited (goldens of another area):

- `conformance/goldens/Foundation/TypeIndex/compile_DateComponentsFormatter.json`: the class
  compiles in the simulator (`compiled` true).
- `conformance/goldens/Foundation/TypeIndex/compile_DateComponentsFormatter_name.json`:
  `String(describing: DateComponentsFormatter.self)` is `NSDateComponentsFormatter`. The
  declaration gives the class that Objective-C name.

## Scope

In this area, 61 entries of `api-docs/Foundation.json` with
`"area": "Foundation/DateComponentsFormatter"`; the entry of the class replaces the one
Foundation/TypeIndex held (with `"membersTranscribed": false`):

- the class [C] and its ten listed conformances `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `Sendable`, `SendableMetatype`;
- the 16 members [C] lists: `string(from:)` for `DateComponents` [sc], `string(for:)` [sfor],
  `string(from:to:)` [sft], `string(from:)` for `TimeInterval` [sti], the type method
  `localizedString(from:unitsStyle:)` [loc], the properties `allowedUnits`,
  `allowsFractionalUnits`, `calendar`, `collapsesLargestUnit`, `includesApproximationPhrase`,
  `includesTimeRemainingPhrase`, `maximumUnitCount`, `unitsStyle`, `zeroFormattingBehavior`,
  `formattingContext`, `referenceDate`, and the method `getObjectValue(_:for:errorDescription:)`;
- `UnitsStyle` [U]: its six cases, `init?(rawValue: Int)`, `rawValue` (`requirementOf`
  `RawRepresentable` [raw]), and the conformances `BitwiseCopyable`, `Equatable`, `Hashable`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`;
- `ZeroFormattingBehavior` [Z]: its six constants, `init(rawValue: UInt)` (not failable),
  `rawValue` [raw] and `init()` [sa] as requirements, and the conformances `BitwiseCopyable`,
  `Equatable`, `ExpressibleByArrayLiteral`, `OptionSet`, `RawRepresentable`, `Sendable`,
  `SendableMetatype`, `SetAlgebra`.

Not in this area: `Formatter` and `Formatter.Context` (Foundation/DateFormatter), `NSCalendar.Unit`
(Foundation/DateComponents), `Calendar`, `DateComponents`, `Date`, `TimeInterval`, `Locale`
(swift-foundation, exported by the target), and `Date.ComponentsFormatStyle`, which [C] names
as the Swift alternative. The other requirements of `OptionSet` and `SetAlgebra` are the
standard library's.

Availability as the pages state it: everything from iOS 8.0 (iPadOS 8.0, Mac Catalyst 13.1,
macOS 10.10, tvOS 9.0, visionOS 1.0, watchOS 2.0), except `referenceDate` from iOS 11.0 (macOS
10.13, tvOS 11.0, watchOS 4.0) and the case `brief` from iOS 10.0 (macOS 10.12, tvOS 10.0,
watchOS 3.0). Nothing in the area is deprecated.

## Documented behavior

Class [C]
- Formats an amount of time as text for display. It has abbreviated and spelled-out forms and
  follows the user's locale and language.
- Use: make one, set its properties, call a `string` method. The page's example sets
  `unitsStyle` to `full`, both phrase flags to true, `allowedUnits` to minutes only, formats 300
  seconds, and says the text is "About 5 minutes remaining" (example, not a golden).
- Its methods may be called from any thread and one instance may be shared, as long as no
  thread changes its settings while another formats.

`string(from:)` with `DateComponents` [sc]
- Formats components that are already split into units. Only the units in `allowedUnits` are
  used; every other component is ignored. Returns an optional text.

`string(for:)` [sfor]
- Same as [sc] for an object that must be an `NSDateComponents`; any other object raises an
  exception. `nil` is not allowed.

`string(from:to:)` [sft]
- Formats the time elapsed from the first date to the second. Page's example: a difference of
  one hour ten minutes in the abbreviated style gives "1h 10m".

`string(from:)` with `TimeInterval` [sti]
- The interval is in seconds and must be finite. A negative interval is formatted as if it were
  positive. Page's example: 70 seconds, minutes and seconds allowed, abbreviated style: "1m 10s".

`localizedString(from:unitsStyle:)` [loc]
- A type method: formats the components with a formatter whose settings are all the defaults
  except the given units style.

`allowedUnits` [au]
- An `NSCalendar.Unit` bit set of the units that may appear. Only year, month, weekOfMonth, day,
  hour, minute and second are allowed; assigning any other unit raises an exception. The page
  states no default.

`allowsFractionalUnits` [afu]
- When a value cannot be written exactly with the allowed units, a fraction may be used. Page's
  example: with minutes not allowed, an hour and a half may become "1.5h". Default false.

`calendar` [cal]
- The calendar used for values that carry none of their own, such as a `TimeInterval`. Default:
  the autoupdating current calendar. Setting `nil` makes the formatter use the Gregorian
  calendar with the `en_US_POSIX` locale.

`collapsesLargestUnit` [clu]
- When true, the largest unit may be folded into the next smaller one past some threshold the
  page does not give. Page's example: 63 seconds is "63s" when true, "1m 3s" when false. Default
  false.

`includesApproximationPhrase` [iap]
- When true, the text says the amount is approximate, worded per language rather than by
  prefixing a fixed word. Default false.

`includesTimeRemainingPhrase` [itr]
- When true, the text says the amount is the time remaining (page's example: "30 minutes
  remaining"). Default false.

`maximumUnitCount` [muc]
- The largest number of units written. Page's example: with 2, "1h 10m, 30s" becomes "1h 10m"
  (the page's own text has a comma there that the abbreviated style elsewhere does not). The page
  suggests it for rounding up to the larger unit. Default 0, which limits nothing.

`unitsStyle` [us], `UnitsStyle` [U]
- Chooses how unit names are written. Default `positional`.
- [U]'s table for 9 h 41 min 30 s in U.S. English: spellOut "nine hours, forty-one minutes,
  thirty seconds"; full "9 hours, 41 minutes, 30 seconds"; short "9 hr, 41 min, 30 sec"; brief
  "9hr 41min 30sec"; abbreviated "9h 41m 30s"; positional "9:31:30" (the minutes there disagree
  with the input; a probe decides, see U5).
- The case pages give, for 3 years 9 months 26 days 19 hours 17 seconds in U.S. English:
  spellOut "three years, nine months, twenty-six days, nineteen hours, seventeen seconds"; full
  "3 years, 9 months, 26 days, 19 hours, 17 seconds"; short "3 yrs, 9 mths, 26 days, 19 hr,
  17 sec"; brief "3yrs 9mths 26days 19hr 17sec"; abbreviated "3y 9mo 26d 19h 17s".
- `positional`: units told apart by position, hours, minutes and seconds joined by colons; one
  hour ten minutes is "1:10:00" in the page's example. The zero behaviors change it. For large
  amounts it may fall back to the abbreviated style.
- `brief` is shorter than `short` (iOS 10.0).

`zeroFormattingBehavior` [zfb], `ZeroFormattingBehavior` [Z]
- An option set (`UInt`) deciding whether units whose value is 0 are written. Default `default`.
  Page's example: with `dropTrailing`, one hour ten minutes zero seconds omits the seconds.
- `default`: in the positional style, leading zero units dropped, middle and trailing ones kept
  and padded (1 h 10 s with hours, minutes, seconds allowed: "1:00:10"); in every other style,
  every zero unit dropped (the same amount, days to seconds allowed, abbreviated: "1h 10s").
- `dropLeading`: zero units dropped from the start until the first non-zero one (ten minutes,
  days to seconds allowed, abbreviated: "10m 0s").
- `dropMiddle`: zero units between non-zero ones dropped (1 h 0 min 5 s, days to seconds,
  abbreviated: "0d 1h 5s").
- `dropTrailing`: zero units dropped from the end (one hour, days to seconds, abbreviated:
  "0d 1h").
- `dropAll`: every zero unit dropped (one hour: "1h").
- `pad`: zeros kept and padded (one hour, days to seconds: positional "0d 1:00:00",
  abbreviated "0d 1h 0m 0s").

`formattingContext` [fc]
- Of type `Formatter.Context`; the page says only that it is not yet supported.

`referenceDate` [rd] (iOS 11.0)
- Where a unit's length varies (days in a month, hours in a day), lengths are counted from this
  date in the formatter's calendar. When unset, the start of the reference date (2001-01-01
  00:00:00 UTC) is used at the time of formatting. Setting `nil` restores that.

`getObjectValue(_:for:errorDescription:)` [gov]
- Parsing is not implemented; the method always answers false.

## Oracle answers

| Item | Recorded behavior | Public probes |
|---|---|---|
| U1 | The six styles in declaration order have raw values 0 through 5 and round-trip. The sampled unknown raw values -1, 6 and 100 all produce a value. | `unitsStyle_raw_values`, `unitsStyle_init_rawValue_range`, `unitsStyle_init_rawValue_round_trip` |
| U2 | Default is 1; leading, middle and trailing are 2, 4 and 8; drop-all is their union (14); pad is 65536. The empty set is 0; unnamed bits and assigned combinations are preserved. | `zeroBehavior_raw_values`, `zeroBehavior_init_rawValue_unnamed_bit`, `zeroBehavior_getter_keeps_assigned` |
| U3 | Allowed mask is empty, style positional, zero behavior default, count 0, context raw value 0, flags false, reference date nil. The calendar is autoupdating current. Explicit nil reads back as nil. | `defaults_properties`, `defaults_calendar`, `calendar_set_nil_read_back` |
| U4 | For intervals, the empty and default masks both format using all seven duration units. | `allowedUnits_default_abbreviated`, `allowedUnits_empty_abbreviated`, `allowedUnits_empty_positional` |
| U5 | The documented table's positional example has the minutes wrong: 9 h 41 min 30 s is `9:41:30`. A single remaining clock unit is numeric without a suffix. Larger fields can precede the clock with unit names; values in the first clock field can group. | `positional_hms_table_time`, `positional_hms_five`, `positional_ms_over_hour`, `positional_dhms_one_day`, `positional_year_fallback`, `positional_hms_two_digit_hours` |
| U6 | Interval fractions are truncated in the recorded cases. The count limit rounds omitted smaller fields at a half-unit, with carry; units outside the allowed mask do not round the smallest allowed unit. | `rounding_seconds_halves`, `rounding_hm_truncation`, `maximumUnitCount_one_boundary`, `maximumUnitCount_two_of_three`, `maximumUnitCount_full_components` |
| U7 | Negative amounts have a leading minus sign, contrary to [sti]. Components combine before determining the sign. | `negative_interval_abbreviated`, `negative_interval_positional`, `negative_from_to`, `negative_components` |
| U8 | Dropping zeros leaves one smallest unit for an all-zero amount. Empty behavior keeps every zero; padding also makes positional numbers two digits. Drop-middle removes zeros before the last field, including leading zeros, contrary to [Z]. Gaps in the filtered output use labeled clock fields. | `zero_amount_default`, `zero_amount_empty_behavior`, `zero_amount_pad`, `zeroPattern_dropMiddle_abbreviated`, `zeroPattern_dropMiddle_positional` |
| U9 | The fractional flag round-trips. The recorded outputs remain integral even with the flag set, contrary to the example in [afu]. | `fractional_hour_on`, `fractional_smallest_of_two`, `fractional_positional`, `fractional_spellOut` |
| U10 | With minutes and seconds, 63 and 119 seconds collapse while 90, 99, 100, 120 and 125 do not. With hours and minutes, 60 and 61 minutes collapse, 90 does not, 119 does, and 120 does not. Whole weeks with days do not collapse in the tested cases. | `collapses_minutes_threshold`, `collapses_hours_threshold`, `collapses_days_threshold`, `collapses_weeks_days`, `collapses_maximumUnitCount_one` |
| U11 | The recorded wrappers are `About …` and `… remaining` even with non-English calendar locales. Positional uses unit labels when phrases are requested. The unit text follows the calendar locale where the recorded examples distinguish it, such as Japanese full style. | `phrases_300s_full_fr_FR`, `phrases_300s_full_ja_JP`, `phrases_300s_positional`, `phraseNames_fr_FR_full` |
| U12 | January 31 to March 1 gives one month and one day in either direction, with the sign reversed for the backward direction. A DST spring-forward day gives 23 hours or one day according to the selected units. | `fromTo_month_end`, `fromTo_month_end_backward`, `fromTo_dst_spring_days`, `fromTo_dst_spring_hours`, `fromTo_equal` |
| U13 | Components are converted to the allowed units, contrary to [sc]. 90 minutes becomes 1 h 30 min when both fields are allowed; 1 h 30 min becomes 90 min when only minutes are allowed. The nanosecond field in the recorded case does not contribute; weekday and week-of-year can contribute. | `components_overflow_kept`, `components_converted_up`, `components_extra_fields`, `components_weekOfYear_ignored` |
| U14 | 31 days from January gives one month; from February it gives one month and three days. Components also use the reference date. The date-pair overload uses the dates supplied. | `referenceDate_january`, `referenceDate_february`, `referenceDate_components`, `referenceDate_from_to`, `referenceDate_set_get` |
| U15 | Unit names and digits follow the calendar locale in the recorded plain strings. Nil calendar formats the recorded full-style text in English and Arabic-Egypt uses Arabic-Indic digits. | `calendar_nil_full_text`, `language_one_hour_fr_FR`, `language_one_hour_ja_JP`, `language_one_hour_de_DE`, `language_arabic_positional` |
| U16 | The week slot counts whole seven-day weeks in the recorded cases after larger units. | `week_eight_days_abbreviated`, `week_eight_days_full`, `week_month_thirtyfive_days`, `week_only` |
| U17 | Spell-out uses words for integral amounts, including compound numbers and zero values retained by pad. | `spellOut_large_hours`, `spellOut_compound_numbers`, `spellOut_pad` |
| U18 | Negative count values are stored and impose no limit. A count larger than the available fields does not change output. | `maximumUnitCount_edges` |
| U19 | Both Swift and Objective-C components format through `string(for:)`. Nil returns nil, contrary to [sfor]. | `stringFor_swift_components`, `stringFor_nsdatecomponents`, `stringFor_nil` |
| U20 | The class method agrees with a default instance set to the given style in the recorded comparisons, including nil for empty components. Its positional results differ from an explicit all-units mask. | `localizedString_hour_ten`, `localizedString_day_hour`, `localizedString_year_month`, `localizedString_empty_components` |
| U21 | Parsing returns false and leaves output pointers unchanged. | `getObjectValue_empty`, `getObjectValue_formatted_text`, `getObjectValue_nil_pointers`, `getObjectValue_untouched_object` |
| U22 | All context cases round-trip. The recorded approximation and spell-out text is unchanged by the context. | `formattingContext_set_get`, `formattingContext_approximation_text`, `formattingContext_spellOut_text` |
| U23 | Copy and keyed round trip retain the mask, style, zero flags, count, calendar locale and other flags. Reference date and context reset, and the default zero behavior decodes as raw 0. Copy is independent; separate instances compare unequal. | `copy_keeps_properties`, `copy_change_is_independent`, `coding_round_trip_settings`, `coding_round_trip_defaults`, `equality_two_new` |

## Localized data

The `names_*` and `phraseNames_*` goldens cover all seven units and six styles for
`en_US`, `en_US_POSIX`, `fr_FR`, `de_DE`, and `ja_JP`. The language list probes record
the four-unit lists in French, German and Japanese.

Source of the localized data (ADR-0197, ADR-0199). Two data sets are in play:

- Apple's ICU, apple-oss-distributions/ICU at tag ICU-76142.2
  (https://github.com/apple-oss-distributions/ICU/tree/ICU-76142.2/icu/icu4c/source/data),
  official OSS under the Unicode license. Its `unit/` directory (unit patterns per width and
  plural category, plus positional clock patterns) and its `rbnf/` directory (spell-out rules)
  are vendored unmodified as `ThirdParty/icu/LocaleData/unit/` and
  `ThirdParty/icu/LocaleData/rbnf/` and embedded in `libFoundation.so` as ICU resource
  bundles (`ThirdParty/icu/README.md`).
- The toolchain's ICU (ADR-0041), for everything those two directories do not hold: number
  symbols and grouping, plural rules, and list patterns, including units lists.

Rule for the implementation: the unit pattern of each units style and the words of a
spelled-out number come from the vendored Apple data wherever it has an entry for the locale
(after ICU's own alias and parent fallback inside that data); where it holds nothing
different, the toolchain's ICU answers. The formatter uses long unit patterns for
`full` and `spellOut`, short patterns for `short`, and narrow patterns for abbreviated
and labeled positional fields. Brief compacts the short label as described below and
uses the narrow units list. Spell-out writes the number with the locale's spell-out
rules. The remaining public differences are listed with probe, locale, and style in
`docs/known-gaps.md`.

The `lists_locale_inventory_spellOut_*` goldens show that counts one through three
use Apple's `%spellout-tithi-amanta` rule set in Bengali, Kannada, Malayalam, Odia,
Telugu, Punjabi (Gurmukhi), and the base Urdu locale and its `ur_Aran` variants.
For example, shards 16, 21, 22, 10, 24, 17, and 00 respectively distinguish those
words from the corresponding `%spellout-tithi` variants. Those Apple bundles
contain neither `%spellout-numbering` nor `%spellout-cardinal`. The Marathi words
in shards 01 and 02 match `%spellout-cardinal`; Apple's `%spellout-numbering` in
that bundle delegates to that same rule set at these counts. The formatter uses
ICU's default rule-set selection on the loaded Apple rule text and uses the
toolchain's spell-out formatter when Apple has no locale-specific words.
Script variants have separate spell-out fallback from the unit-label locale.
The following inventory comparisons record English words or decimal digits
for counts one through three in place of the base language's words. The
formatter applies the observed language/script policy across regions.

| Language/script | Number rendering | Inventory shards (`lists_locale_inventory_spellOut_`) |
| --- | --- | --- |
| `ur_Arab` | English words | 01–03 |
| `hi_Latn` | English words | 06–07 |
| `pa_Aran` | English words | 20 |
| `ms_Arab` | Decimal digits | 04–06 |
| `ff_Adlm` | Adlam decimal digits | 15–27 |
| `pa_Arab` | Arabic-script decimal digits | 18–19 |
| `az_Cyrl` | Decimal digits | 19–20 |
| `bs_Cyrl` | Decimal digits | 27–28 |

The decimal cases correspond to explicit root parents in Apple's ICU
`locales/LOCALE_DEPS.json`. The Latin Hindi locale has the English India
parent in that data. The Urdu and Punjabi script-name variants distinguish
spell-out behavior even where the general locale data aliases them.

The four `spellOut_script_fallback_*_hours` goldens extend the observed
amounts to zero, 21 and 1234 in the listed locales and regional variants.
The `english_hours` shard records English words for `ur_Arab`, `hi_Latn`
and `pa_Aran_PK`, independent of the sampled numbering-system overrides.
Base Urdu, its `ur_Aran` variants and Gurmukhi Punjabi retain the lunar-day
words (empty number text for zero); base Hindi retains Hindi number words.
The `adlam_hours` shard records Fulah words for the Latin-script controls
and decimal digits for the Adlam variants. The latter use U+2E41 grouping
for Adlam and Latin digits and U+066C for Arabic digits. The `arabic_hours`
and `cyrillic_hours` shards likewise retain the base-language words in
their controls and record decimal digits in the script fallback locales.
For 1234 with Latin digits, Malay Arabic script uses a comma except in
Brunei, where it uses a period; Punjabi Arabic script uses a comma, and
Azerbaijani and Bosnian Cyrillic use a period. The sampled Arabic and
extended Arabic digit overrides use U+066C grouping. The decimal cases
retain the locale's numeric formatting, including the numbering-system
override, whereas the word cases retain their selected spell-out rules.
In particular `cyrillic_hours` records Azerbaijani words with Arabic
numbering without the literal decimal-pattern prefix present in Apple's
`locales/az.txt`. Insert the spelled number into the unit pattern itself,
using the numeric amount to choose the plural category.

Positional formatting uses the narrow ICU units list for calendar labels and
appends any clock with a space. Clock fields use Apple's ICU duration patterns,
with the toolchain's ICU as fallback. The `lists_locale_inventory_positional_*` goldens
record a period separator in Danish and Finnish and a two-digit leading field in Afrikaans.
For two calendar labels followed by a clock, the formatter uses the final
separator from the multi-item list. The Bulgarian goldens record a comma
between weeks and days before the clock, while the same two units without the
clock use a conjunction. `positional_bulgarian_dropped_week` records the
same distinction for months and days after a zero week is removed. The
calendar labels are `1 мес., 2 д` before `3:04` and `1 мес. и 2 д` when
only the calendar labels remain.

The toolchain's ICU emits ` ו-` before a numeric final label in Hebrew, including
in the narrow units list. The oracle omits the
hyphen in the styles and list lengths recorded by U38 and U40.
`phrases_flags_he_IL` also records the unhyphenated pair inside a phrase.
The renderer uses the requested locale's ICU list formatter in all styles.

Short uses the short ICU units list, as illustrated by the Spanish and Ukrainian
three-field lists in `names_brief_languages_2` and `names_brief_languages_5`.
Brief uses the short ICU unit labels and the narrow units list. For example,
`names_brief_languages_1` records Catalan `1setm.` in brief and `1 setm.`
in short, while Apple's narrow week pattern yields `1setm`. For all 1,040
identifiers in the paired brief and short inventories, each brief label equals
its short counterpart or that counterpart with ASCII spaces removed outside
the printed number. Every observable choice is consistent for a given locale
and unit across all recorded quantities, including numberless labels. The
formatter uses the Apple short unit pattern for the requested cardinal plural
category. The spacing rule below removes ASCII spaces from that pattern before
substituting the localized integer, including spaces in numberless forms.
Non-ASCII spaces and number grouping are preserved. Narrow patterns serve the
abbreviated style; their spacing is not a reliable guide to brief.

Comparing every paired inventory record gives 2,066 locale/unit pairs with
observable compaction, 4,706 retaining ordinary spaces and 508 with no
ordinary space to distinguish the choices. No pair has conflicting choices
across its observed plural forms. Grouping by language, script and region
produces the following rule (year, month, week, day, hour, minute, second):

| Locale | Units whose short pattern is compacted |
| --- | --- |
| ar, ast, br, chr, de, en, fo, gaa, gd, ia, ku, mr, pcm, sc, se, te, th, tk, vec, vi, nqo | All |
| hi_Latn, ms except Arab | All |
| kok_Latn | All |
| kok otherwise | All except minute |
| kn | All except second |
| ha | Year through hour |
| so | All except hour |
| cy | All except hour and second |
| sd except Deva | Year through day, second |
| es_AR | Year through day, second |
| es_419 and es_AG, BB, BM, BO, BQ, BR, BS, BZ, CA, CL, CR, CU, CW, DM, DO, EC, GD, GT, GY, HN, HT, KN, KY, LC, MX, NI, PA, PE, PR, PY, SV, TC, TT, US, UY, VC, VE, VG, VI | Year through day |
| uk | Year through week |
| or | All except week |
| mn | Year and month |
| fil | Year, week, minute, second |
| ca | Year and week |
| ff_Adlm | All except month and week |
| is, ti | Year |
| nn | Month and week |
| hy | Month, hour, minute |
| ceb, ro | Week |
| ksh | Day through second |
| jv | Day and hour |
| ps | Day and minute |
| fa, ka, pl, pt, ug | Hour through second |
| id, yo | Minute |
| fr_CA | All (month has no ordinary space to remove) |
| Remaining inventory locales | None |

The rules apply to the selected short plural pattern, rather than the count
that witnessed the choice. For unsupported locale variants the formatter
uses the language's rule where specified and otherwise keeps the short
spacing. The inventories establish the listed identifiers, and the additional
`names_brief_spacing_inherited_locales` probe confirms the same rule for
`es_AU` and `en_Latn_US`.

In the short and brief inventories, `cst`, `hch`, `ht`, `isc`, `nez` and `shp`
match pinned ICU's root unit labels, number grouping and list patterns. The
Montenegrin Cyrillic locale `sr_Cyrl_ME` has the same brief and short list
separators as `sr_Latn_ME`. In both styles, the grouping for `fr_CH`
matches `de_CH` and grouping for `kok_Deva_IN` matches `en_IN`. The Fulah
inventory uses French grouping for `ff_Latn_BF` and root grouping for
`ff_Latn_GH`, `ff_Latn_GM`, `ff_Latn_LR`, `ff_Latn_NE`, `ff_Latn_NG` and
`ff_Latn_SL`. Nashi uses ICU number and list data for the requested locale.

| Item | Recorded behavior | Public probes |
|---|---|---|
| U24 | With a leading value of one, minute/second and hour/minute collapse at remainders 0–5 and 55–59. A gapped hour/second mask collapses at 0–5 and 55–60. Day/hour collapses at 0–2 and 22–23. From the default reference date, month/day collapses at remainders 1–3 and 27, and year/month collapses at 1–2. Exact months and years in those sweeps keep their unit names. The sweeps record no collapses with leading values of two or ten. | `collapses_sweep_minute_second`, `collapses_sweep_minute_second_ten`, `collapses_sweep_hour_minute`, `collapses_sweep_day_hour`, `collapses_sweep_month_day`, `collapses_sweep_hour_second`, `collapses_sweep_year_month`, `collapses_sweep_components_minute_second` |
| U25 | With the implicit mask, explicitly setting a trailing field to zero adds that field in positional and padded output. Setting a leading hour to zero leaves the default positional output unchanged. An explicit mask already containing seconds produces the same positional text for omitted and zero seconds. An implicit hour/second gap formats with labels in abbreviated style. Setting the missing minute to zero produces a positional clock. | `positional_implicit_omitted_second`, `positional_implicit_omitted_minute`, `positional_implicit_omitted_leading`, `positional_implicit_gap_minute_zero`, `abbreviated_implicit_gap_components`, `positional_explicit_omitted_second`, `abbreviated_implicit_omitted_zero`, `pad_implicit_omitted_zero`, `pad_positional_omitted_zero` |
| U26 | The interval, date-pair and components overloads use English wrappers with French, Arabic and Chinese unit text. Arabic text is enclosed by U+2068 and U+2069. A calendar without a locale produces English unit text in this run. The components' German calendar supplies the unit text when the formatter's calendar is Japanese. | `phrases_overloads_fr_FR`, `phrases_overloads_ar_SA`, `phrases_overloads_zh_Hans_CN`, `phrases_calendar_locale_unset`, `phrases_components_calendar_locale` |
| U28 | The interval 10¹² seconds produces `31,688y 8mo 26d 1h 46m 40s`. Its negative produces `-6,712y 11mo 30d 12h`. With days and hours allowed, 10¹⁸ seconds gives `184,342,309d`, the greatest finite positive value gives `0h`, and its negative gives `-2,451,910d 12h`. Distant past to distant future gives `4,000y`. Large second and year components produce `11,574,074d 1h 46m 40s` and `504,712y 1mo` respectively. | `interval_large_1e12`, `interval_large_negative_1e12`, `interval_large_1e18`, `interval_greatest_finite`, `interval_negative_greatest_finite`, `fromTo_distant_past_future`, `components_large_seconds`, `components_large_years` |
| U30 | The default keyed object has the integer keys `NS.allowedUnits` and `NS.unitsStyle` and a reference at `NS.calendar`. The configured archive also has integer keys for `NS.maximumUnitCount` and `NS.zeroFormattingBehavior` and separate Boolean keys prefixed with `NS.` for the four flags. | `archive_keys_defaults`, `archive_keys_configured` |

## Follow-up oracle observations

| Item | Observation | Public probes |
|---|---|---|
| U31 | With month/day from February 1 in both common and leap years, the exact first month is retained. The next four days and the last two days before the second month are expressed in days. Across spring-forward, 24–26 and 46 elapsed hours are expressed in hours, and 47 hours gives `2d`. The Hebrew sweep goes from `12mo` to `1y` to `14mo` and `15mo`. In the year/day sweep, 365 days gives `1y` and 366–380 give days. In the month/hour sweep, 744–746 hours give hours and 747 gives `1mo 3h`. The three-unit sweeps keep hours and minutes at 24 and 25 hours, and minutes and seconds at 60 and 61 minutes. | `collapses_sweep_month_day_february`, `collapses_sweep_month_day_leap_february`, `collapses_sweep_day_hour_dst`, `collapses_sweep_hebrew_year_month`, `collapses_sweep_year_day`, `collapses_sweep_month_hour`, `collapses_sweep_day_hour_minute`, `collapses_sweep_hour_minute_second` |
| U32 | The positive intervals near the largest finite value divided by 1000 and the sampled powers from 10¹⁹ through 10³⁰⁰ give `0h`. The three negative boundary inputs give `-2,451,910d 12h`. Very large positive date endpoints give `184,342,309d` from the reference epoch. Spanning both extremes gives `186,794,219d 12h`. | `interval_overflow_boundary_positive`, `interval_overflow_boundary_negative`, `interval_huge_powers`, `fromTo_huge_end`, `fromTo_huge_both_sides`, `fromTo_greatest_finite_end` |
| U33 | Sampled year and month offsets at and beyond either Int32 limit give `504,712y 1mo` in the positive direction and `-6,712y 11mo` in the negative direction. Moderate opposing offsets give four `1mo` results and one `0mo`. Large opposing fields can be constructed and read back. | `components_year_int32_boundary`, `components_month_int32_boundary`, `components_beyond_int32_zero_other`, `components_opposing_moderate`, `components_opposing_unformatted` |
| U34 | With either phrase flag, Hebrew and Persian unit text is isolated by U+2068 and U+2069 inside the English wrappers. The Hebrew full-style list joins hours and numeric minutes with `ו` immediately before the number. A one-month component with its own Hebrew calendar gives 29 days, and one with its own Persian calendar gives 30 days, with each calendar supplying the locale. | `phrases_flags_he_IL`, `phrases_flags_fa_IR`, `components_calendar_hebrew_month`, `components_calendar_persian_month` |
| U35 | Encoding writes a reference at the calendar key even when the calendar is nil, writes a zero integer for an explicitly empty zero behavior, preserves a negative count and writes each enabled flag under its own key. Decoding the scalar keys restores their values. An empty keyed archive decodes to style and bit masks with raw value zero, count zero, false flags and a nil calendar. | `archive_keys_nil_calendar`, `archive_keys_empty_behavior`, `archive_keys_negative_count`, `archive_keys_single_flags`, `decoding_written_keys`, `decoding_no_keys` |
| U36 | From June 1 and January 31, month/day retains exact months and uses days alone for the four days after one month and the two days before two months. Across fall-back, 25–27 and 47–48 elapsed hours use hours alone. From the reference epoch, 402 and 695 days use days alone, while 403 and 694 days retain years and days. | `collapses_sweep_month_day_june`, `collapses_sweep_month_day_january_end`, `collapses_sweep_day_hour_fall_back`, `collapses_sweep_year_day_start_window`, `collapses_sweep_year_day_end_window` |
| U37 | Sampled positive intervals immediately below 2⁶³ seconds reach the calendar limit. At and above 2⁶³ they give zero. The negative samples around −2⁶³ reach the negative calendar limit. A reference date of 2⁶² seconds with positive intervals near 2⁶² gives zero on both sides of an endpoint of 2⁶³ seconds. | `interval_cutoff_below_two63`, `interval_cutoff_from_two63`, `interval_cutoff_negative`, `interval_cutoff_reference_shift` |
| U38 | The sampled Hebrew pairs join the final unit with ו directly before its text in all tested styles. In the sampled three-unit lists, full and spell-out join with ו- while abbreviated, short and brief join with ו directly. | `language_list_he_IL_full_pairs`, `language_list_he_IL_short_pairs`, `language_list_he_IL_brief_pairs`, `language_list_he_IL_abbreviated_pairs`, `language_list_he_IL_spellOut_pairs`, `language_list_he_IL_full_word_forms`, `language_list_he_IL_abbreviated_word_forms` |

| U39 | From January 1, 2019 or 2020, exact year boundaries retain the year label. After the first boundary, remainders of 1–37 days collapse to days and 38 days retains the year. Before the second boundary, the last 35 days collapse and the 36th day before it retains the year. | `collapses_sweep_year_day_before_leap_start`, `collapses_sweep_year_day_before_leap_end`, `collapses_sweep_year_day_after_leap_start`, `collapses_sweep_year_day_after_leap_end` |
| U40 | In the sampled Hebrew lists of four to seven units, commas separate earlier labels. The final conjunction is `ו-` in full and spell-out and `ו` in abbreviated, short and brief. Positional output joins the calendar labels as an abbreviated list when followed by a clock, then appends the clock with a space. The sampled positional fallback with a single labeled hour uses the abbreviated list for all fields. | `language_list_he_IL_long_full`, `language_list_he_IL_long_spellOut`, `language_list_he_IL_long_short`, `language_list_he_IL_long_brief`, `language_list_he_IL_long_abbreviated`, `language_list_he_IL_long_positional` |
| U41 | With the reference date ten days below the upper calendar limit, endpoints at or beyond that limit give `10d`. The farther reference also stops accumulating days and hours once the endpoint reaches the limit. A reference one day below the limit gives `1h` for one hour and `1d` for longer sampled intervals. The sampled references at or beyond the limit give `0h`. | `interval_cutoff_reference_below_limit`, `interval_cutoff_reference_far_below_limit`, `interval_cutoff_reference_at_limit` |

## Probes for review findings

The following observations use the named public oracle goldens.

Collapse over the remainder range (R68). Each probe formats one larger unit plus a remainder
running to the next whole larger unit, gregorian, `en_US`, GMT, default reference date
(2001-01-01), abbreviated, interval input. `week_day` runs over two weeks. The month pairs use
January to March 1 (31 + 28 days) and the year pairs 2001 and 2002. Where the range is too
large for every smaller unit, `texts` steps coarsely (600 s for week/minute and week/second,
1 h for month/minute and month/second, 3 h for year/hour, 1 day for year/minute and
year/second), and `opening` and `closing` record 120 consecutive smaller units at each end
(seconds or minutes) where the probe has them. Between those points nothing is recorded.

| Unit pair | Public probe |
|---|---|
| hour/second | `collapses_range_hour_second` |
| day/minute, day/second | `collapses_range_day_minute`, `collapses_range_day_second` |
| week/day, hour, minute, second | `collapses_range_week_day`, `collapses_range_week_hour`, `collapses_range_week_minute`, `collapses_range_week_second` |
| month/week, hour, minute, second | `collapses_range_month_week`, `collapses_range_month_hour`, `collapses_range_month_minute`, `collapses_range_month_second` |
| year/week, day, hour, minute, second | `collapses_range_year_week`, `collapses_range_year_day`, `collapses_range_year_hour`, `collapses_range_year_minute`, `collapses_range_year_second` |

The remaining pairs are in the sweeps U24 and U31 cite (minute/second, hour/minute, day/hour,
month/day, year/month). Month/day and year/day are also asked of the Hebrew calendar
(`collapses_range_month_day_hebrew`, `collapses_range_year_day_hebrew`) and of
America/Los_Angeles (`collapses_range_month_day_los_angeles`,
`collapses_range_year_day_los_angeles`).

For the Gregorian gapped masks from day, week, month or year to minutes or
seconds, the dense opening sweeps (including `collapses_range_day_minute`)
record collapse for remainders 0–5 and 55–60, then retain the leading unit.
The week/hour and month/hour sweeps record collapse at 0–2 and 22–24.
The year/hour sweep samples every three hours and records collapse at 0 and
24, with the intervening sampled remainders retaining the year.
`collapses_range_month_week` collapses at one remainder week, while
`collapses_range_year_week` collapses at one through seven. Both retain
the exact first leading unit.

Brief spacing by language (R68). `names_brief_languages_1` to `names_brief_languages_6` record,
for a fixed list of locale identifiers given in their sources, brief and short texts of each of
the seven units with values 1 and 2 and one hour/minute/second text. Locales outside that list
are not observed. The sweeps show that brief can keep the short spacing for
one unit and remove it for another in the same locale. For example,
`names_brief_languages_3` records Indonesian `1mnt` in brief and `1 mnt` in short,
while the hour is `1 j` in both. The sweeps also show that the brief list can
differ independently of its unit labels. The brief case page describes it as
shorter than short, but the sampled Azerbaijani outputs are identical in both
styles (`names_brief_languages_1`). The toolchain's narrow pattern does not explain
every difference. The Welsh two-week brief label is `2ws` even though pinned
narrow has a space, and the Filipino one-month brief label is `1 buwan` even
though pinned narrow has no space (`names_brief_languages_1` and
`names_brief_languages_2`). The Marathi short and brief second labels end in
a period, which is absent from the toolchain's ICU short unit pattern
(`names_brief_languages_4`).

The follow-up probes `names_brief_spacing_arabic`, `names_brief_spacing_welsh`,
`names_brief_spacing_filipino`, `names_brief_spacing_irish`,
`names_brief_spacing_hausa`, `names_brief_spacing_indonesian`,
`names_brief_spacing_italian`, `names_brief_spacing_kannada`,
`names_brief_spacing_tigrinya`, and `names_brief_spacing_zulu` compare
single units at varied counts and contiguous lists of two through seven
units. The sampled brief forms keep the short spacing for Filipino months, Irish
months and minutes, Hausa minutes and seconds, Italian years and weeks,
Kannada seconds, and Zulu days. Hausa years and Tigrinya years remove the ordinary space.
Welsh weeks also remove it, and the Arabic singular year joins the two words.
The Marathi probe `names_short_second_marathi` records the period in the short
and brief second labels for all sampled quantities and list lengths. The single-unit
inventory records it for `mr` and `mr_IN` in both widths. Apple's short and
narrow unit patterns for Marathi seconds include the period.

`names_brief_spacing_locale_variants` records brief and short strings for
identical single-unit inputs and an hour/minute/second list across selected
regional variants and explicit numbering-system overrides. The complete
strings preserve the spacing and digits needed for comparison with pinned ICU.
In `names_brief_spacing_locale_variants`, changing the numbering system changes
the digits and preserves the sampled brief spacing in Arabic, Persian, Hindi
and Kannada. Both sampled Italian regions keep short spacing in brief. French
in France keeps nonbreaking spaces, while French in Canada removes the ordinary
spaces in the sampled brief forms and retains the nonbreaking space for month.
`names_brief_spacing_inherited_locales` extends the paired single-unit
comparison beyond the 1,040 inventory identifiers to `es_AU` and `en_Latn_US`.
It records complete brief and short strings for each of the seven units at
0, 1, 2, 3, 11, 100 and 1,000,000. These pairs test spacing inheritance for
an additional Spanish region and an explicit English script and region,
including zero and the million-count input. The oracle records identical
brief and short labels for `es_AU`, matching the default Spanish spacing.
For `en_Latn_US`, brief removes the ordinary spaces from all seven short
unit labels while preserving number grouping, matching the English rule.
Both results hold at every recorded count.
`names_brief_languages_4` records unisolated Pashto short and brief labels when
the unit label falls back to Latin script and compact Pashto brief days and
minutes. It also shows the Odia brief week with the short spacing.

In `collapses_sweep_month_day_hebrew_reference`, the exact first month is
retained and remainders of one through three days collapse at every sampled
reference date. The final day before the second month collapses at all eight
dates. The penultimate day also collapses at day 15 of Hebrew month 5, where
both measured month lengths are 30 days. At day 1 of the same month, with
the same measured lengths, it retains a month and 28 days.

`collapses_hebrew_consecutive_long_months` measures month lengths in Hebrew
years 5782–5784 and samples ten reference days in each month followed by
another 30-day month, including the final day of the first month. It records
both collapse settings at 28–34 and 55–61 elapsed days. All sampled starts
collapse the first three positive remainder days and keep the fourth.
The closing boundary varies even among pairs of 30-day months. The
penultimate day retains the month at every sampled start in month 1 of
5783. In month 2 of 5783 and month 5 of 5782 and 5784 it retains the month
at reference days 1 and 2 and collapses at reference days 7 through 29
that were sampled. A reference on day 30 in those three pairs collapses
the final day before the second boundary, where the uncollapsed output
reads one month and 28 days.

Date pair at the positional mask boundary. After the crash recorded below,
`fromTo_positional_gap` keeps the same dates and fills the gap with minute.
`fromTo_abbreviated_gap` keeps the original gapped mask in the abbreviated style.

## Additional oracle sweeps

- `names_brief_locale_inventory_*` and `names_short_locale_inventory_*` fix the
  32 locale shards to the identifier arrays from the initial simulator runs.
  Each style uses the same 1,040 identifiers, including all 1,034 identifiers
  returned by pinned ICU's `uloc_getAvailable`. Each shard records the counts
  and complete single-unit strings for all seven units. For example, the two
  shard 00 goldens put a space in Afrikaans `1 j.` for one year.
- `lists_locale_inventory_*` uses the same locale shards for brief and short.
  Each key identifies a style and a consecutive run of two, three, or four of
  the seven units. The final component is 1, 2, or 3, with earlier components
  fixed at 3. The 1 and 2 inputs exercise locales that can omit the number,
  while 3 provides a numeric comparison. The masks include mixed date and
  clock units and both clock and date endings. In these goldens every list
  contains the corresponding inventory labels in order, with one separator
  sequence per locale, style and tested list length. Neither these lists nor
  the single-unit inventory wraps fallback labels in U+2068 and U+2069. The
  formatter omits those ICU isolates in both styles. Compare the fallback
  month and week labels for `ps_AF` in `lists_locale_inventory_00`.
- The style-specific `lists_locale_inventory_*`
  shards use the same identifiers and final counts. Full, spell-out,
  abbreviated, and positional cover lengths two through seven. The new
  brief and short shards cover lengths five through seven. Each length
  uses every consecutive mask of that size and records the complete text.
  The abbreviated and full goldens record unisolated fallback labels in
  Central Kurdish (`ckb`). The six style inventories record root-style labels
  for Central Pomo (`cst`). The abbreviated and positional lists record a
  space after the number in Italian year and week labels, and the abbreviated
  lists record a period in the Marathi second label. The spell-out inventories
  record English number words for both scripts of Shilha (`shi`).
  Contiguous masks keep the positional calls within the bounds described
  under “Ended the process.”
- `collapses_hebrew_month_day_*` covers every reference day of each month in
  Hebrew years 5782–5784. At each reference it records the elapsed day offsets
  from the reference to the first month boundary, the second boundary reached
  by adding another month, and the second boundary reached by adding two months
  directly, in that order. Starting at the first boundary, it records the end
  date's month length and both formatter settings at every calendar day through
  the later second boundary. In every recorded case with a leading month,
  the formatter retains an exact month and collapses at remainders 1–3.
  The closing window starts at remainder 28 when the end month has 29 days
  and at 29 when it has 30 days. The implementation uses the end month's
  length, which accounts for the cases where both calculated boundaries agree
  and the collapse differs.
- `collapses_year_hour_boundary_remainders` records collapse at offsets 0–2
  and 22–24 hours after the first Gregorian year boundary. Offsets 3–21
  retain the leading year. The collapsed and uncollapsed strings agree at
  every sampled offset 0–24 hours before the second year boundary.
- The original `collapses_sweep_month_day_calendar_*` and
  `collapses_sweep_year_day_calendar_*` probes record both formatter settings at daily intervals from the first boundary
  to the later of the two ways of calculating the second boundary. They cover
  Islamic civil, Persian, Chinese and Gregorian calendars, with a further
  Hebrew year/day sweep. They construct intervals between dates at local noon
  and format the elapsed seconds with `referenceDate` unset. With GMT, the
  Chinese, Islamic civil and Persian month/day sweeps collapse remainders 1–3,
  retain the month at 4, and start collapsing again at 29, 28 and 29 days,
  respectively. The Chinese, Hebrew and Islamic civil year/day sweeps retain
  the year at remainder 37 and start their closing collapse at 320, 348 and
  321 days, respectively. The Gregorian sweeps use GMT, Los Angeles and Lord
  Howe and therefore also compare elapsed intervals across clock changes.
  Across these sweeps the windows agree with the length of the month or year
  containing the formatter's end date. This also accounts for the Lord Howe
  result where a clock change puts the normalized end into the next month
  before the calendar difference reaches two months. For month/day, a
  31-day end month collapses the first four and last two positive remainders.
  The sampled 28–30-day end months collapse the first three and the last
  positive remainder. The Coptic sweeps below extend the length range.
  For year/day, the opening limit is one tenth of the end year rounded up.
  The closing window uses the number of days left and one tenth of the end
  year rounded down. The explicit-start sweeps below bound that comparison.

## Integer plural coverage for brief and short

The simulator's initial inventory goldens show the rendered integer. The
year labels render both million-count inputs as 504,712 across the inventory.
Month, week, day, hour, minute, and second retain both million-count inputs.
For the audit, read decimal digits from the strings regardless of script and
use the input count for a numberless zero, singular, or dual label. Classify
those integers using the toolchain ICU cardinal rules pinned by ADR-0041.
The category names describe pinned ICU's choice for the observed counts.
The formatter strings are the simulator observation.

For plain integers the fraction and compact-decimal operands are zero. The
periodic rules use residues of 10, 100, or 1,000, with wider clauses for
Cornish dual forms and the million-multiple rules. The additional wider
Cornish dual clauses add values to a category already reached at 2. The
first positive million multiple is outside the observed year bound.
The other reachable integer categories have witnesses among the ordinary
counts. Decimal-only categories, such as Russian `other`, are outside
this integer comparison.

The table groups all 1,040 inputs by their reachable category sets, ordered
within each cell alphabetically. The second scope applies separately to each
of the six units. Both styles have at least one existing oracle witness for
each locale, unit, and reachable category in the table, so this audit found
no missing category witnesses. After replacing the printed number and its
grouping separators with a placeholder, all witnesses for a given locale,
style, unit and pinned ICU category agreed on the remaining label pattern.
Numberless forms were compared as written. This checks the observed label
patterns independently of the number symbols and list separators.

| Categories | Year locale count | Each other unit locale count |
| --- | ---: | ---: |
| few, many, one | 13 | 13 |
| few, many, one, other, two | 5 | 7 |
| few, many, one, other, two, zero | 33 | 33 |
| few, one, other | 33 | 33 |
| few, one, other, two | 12 | 10 |
| many, one, other | 0 | 124 |
| one, other | 618 | 494 |
| one, other, two | 17 | 17 |
| one, other, zero | 10 | 10 |
| other | 299 | 299 |

For example, Arabic has all six categories, with witnesses at 0, 1, 2, 3,
11, and 100. Breton gains `many` at one million for units other than year.
Catalan and the other locales with the plain million-multiple `many` rule
have `one` and `other` in year, and gain `many` in the other units.

## Collapse with explicit start dates

The public `_explicit_reference` and `_date_pair` calendar sweeps repeat the
original month/day and year/day inputs. The first sets `referenceDate` to each
start before formatting the elapsed interval. The second supplies the same
start and end directly. For each sampled calendar and time zone, the two
variants record identical strings with collapse enabled and also with it
disabled.

In the Chinese calendar sweep starting February 29, 2000,
`collapses_sweep_year_day_calendar_chinese_gmt_explicit_reference` and
`collapses_sweep_year_day_calendar_chinese_gmt_date_pair` collapse the
closing remainders from 347 through 359 days. Remainders 360 through 383
retain the year, and the next boundary gives `2y`. The implementation applies
the year closing window only when the end-year length minus the remainder
is nonnegative and strictly less than one tenth of that length rounded down.

`collapses_sweep_month_day_coptic_short_month_explicit_reference` and
`collapses_sweep_month_day_coptic_short_month_date_pair` visit every day of
Coptic month thirteen in two years, one with a five-day month and one with a
six-day month. Both overloads collapse `1mo 1d` to `31d` and retain the month
label for every other sampled remainder. The exact month boundaries retain
`1mo` and `2mo`.

The implementation uses one tenth of the end month rounded up for the
opening window. For the closing window it subtracts two from that rounded
value. A positive result gives the upper limit for the end-month length
minus the remainder.
This accounts for the sampled Coptic and longer months.

The public `collapses_sweep_month_day_gregorian_cutover_explicit_reference`
and `collapses_sweep_month_day_gregorian_cutover_date_pair` probes start
September 1, 1582, and format each elapsed-day offset from October 1
through November 1. Both record 21 elapsed days in October and a reported
October day-range count of 31. The endpoint labels jump from October 4
to October 15. Both entry points collapse remainders of one through
four days to `31d` through `34d`. Remainders of five through twenty days
retain both units, and the exact month boundaries retain `1mo` and
`2mo`. The opening window agrees with the reported day-range count.

## Non-finite dates

The `nonfinite_date_construct_*` and `nonfinite_date_reference_set_*`
goldens record that NaN and both infinities remain non-finite when used to
construct a date and when read back from `referenceDate`. Formatting still
returns a string. For the Gregorian calendar in GMT with abbreviated month and
day units, the public goldens record:

| Input position | NaN and negative infinity | Positive infinity | Public probes |
| --- | --- | --- | --- |
| End, with the reference epoch as the start | `-80,555mo 30d` | `6,056,545mo 6d` | `nonfinite_date_from_end_*` |
| Start, with February 1, 2001 as the end | `80,556mo 30d` | `-6,056,544mo 6d` | `nonfinite_date_from_start_*` |
| Reference date, formatting 31 days as components or as a finite interval | `1mo` | `0d` | `nonfinite_date_reference_components_*`, `nonfinite_date_reference_interval_*` |

Nashi uses the lower calendar limit for NaN and negative infinity and the
upper limit for positive infinity during formatting. The property retains the
assigned date. The non-finite interval argument precondition is recorded under
“Ended the process.”

The same Gregorian GMT formatter produced `0d` from NaN to negative
infinity, `6,137,101mo 5d` from NaN to positive infinity, and
`-6,137,101mo 5d` from positive to negative infinity
(`nonfinite_date_pair_*`). With a non-finite reference date, both a
negative one-day interval and negative one-day components produced `0d`
for NaN and negative infinity and `-1d` for positive infinity
(`nonfinite_date_reference_backward_*`).

### Explicit numbering systems

The `numbering_override_abbreviated_single`,
`numbering_override_positional_single`, `numbering_override_abbreviated_clock`
and `numbering_override_positional_clock` probes compare `ar_SA` and `fr_CH`
with their explicit `@numbers=latn` and `@numbers=arab` variants. They record
complete strings from both interval and component overloads, for 1234 seconds
alone and for 1234 hours, 5 minutes and 6 seconds. These inputs distinguish
the choice of digits, grouping separators, unit labels and padding of clock
fields. Both overloads agree in all four goldens. Saudi Arabic defaults to
Arabic digits with U+066C grouping and Swiss French to Latin digits with U+2019
grouping. An explicit `latn` override in Saudi Arabic uses Latin digits and a
comma, and an explicit `arab` override in Swiss French uses Arabic digits and
U+066C. Explicitly selecting the default system preserves the default text.
The overrides leave the unit labels unchanged. For positional clock output the
leading field uses the same grouping as the positional single field, and the
remaining fields are padded to two digits in the selected system.

### Minimum grouping digits

The `minimum_grouping_abbreviated_single`, `minimum_grouping_abbreviated_clock`,
`minimum_grouping_positional_single` and `minimum_grouping_positional_clock`
probes compare `es_ES`, `pl_PL`, `pt_PT`, `it_IT`, `hu_HU` and `bg_BG` at
999, 1000, 1234, 9999, 10000 and 12345 hours. The single-field probes allow
only hours, and the clock probes allow hours, minutes and seconds with the
last two fields fixed at 5 and 6. The four-digit values distinguish a minimum
grouping size of one from two, while the five-digit values establish whether
grouping occurs at the next threshold. Comparing the complete strings across
both styles and field arrangements tests whether labelled and positional
numbers follow different grouping rules. All four goldens agree on the
threshold in all six locales: the three- and four-digit hour counts have no
grouping separator, and the five-digit counts are grouped. Spanish and Italian
use a period, while Polish, Portuguese, Hungarian and Bulgarian use U+00A0.
Apple's locale resources for these locales set `NumberElements/minimumGroupingDigits`
to `2`. This minimum applies to both labelled numbers and positional clock
fields, with the trailing positional fields still padded to two digits.

## Not probed

- Brief spacing in locale identifiers outside the inventory and the additional
  regional, script and numbering-system probes above.
- Arbitrary locale keywords and unit combinations outside the inventory
  masks. The list inputs exercise script fallback where the formatter
  produces it. Explicit numbering-system overrides in the Fulah regions
  remain unprobed in abbreviated and positional styles.
- Spell-out counts outside the inventories for the locales with lunar day rules.
  A Bengali formatter spelling zero, 16, 31 and 100 would distinguish ICU's
  behavior outside the recorded counts, including beyond the lunar month.
- Moving archive bytes written on one platform to the other: a probe runs on one side and
  cannot read what the other side produced. U35 instead decodes, on both, an archive written
  by the probe with the keys and value types U30 recorded; its calendar entry is left out.
- A process locale that differs from the calendar's by a chosen language: the process language
  is fixed when the oracle host is launched, a probe has no public call that changes it for
  itself alone, and changing the stored language defaults would leak into other probes (R20,
  R67). U26 varies the calendar side against the host's one process language.
- Documented exceptions: `string(for:)` with an object that is not `NSDateComponents` (for
  example `NSNumber(value: 5)`), and `allowedUnits` assigned a unit outside the seven (for
  example `.era`, `.weekOfYear`, `.nanosecond`). The pages say these raise an exception; a probe
  that ends the process gets no golden. Bounding probes: the same calls with an
  `NSDateComponents` and with each of the seven allowed units alone succeed (U19, U3).
- Thread safety ([C]): not a value.
- The behavior of `calendar`'s autoupdating default when the user changes locale: not
  reachable in a probe.
- `description`, `debugDescription` and `hash`: `NSObject`'s.

## Ended the process

Oracle job 001797206429448-ae9990c8: an exception ended the process.

Precondition: `unitsStyle` is `positional` and the non-empty `allowedUnits` is not an unbroken run
of the sequence year, month, weekOfMonth, day, hour, minute, second. Such a set is assigned
without harm; a `string` call raises. So `[.year, .month, .day]` has a gap (weekOfMonth).

Receiver in each case: a new formatter, `calendar` Gregorian, `en_US`, GMT, style positional.

| Probe | Call | `allowedUnits` |
|---|---|---|
| `positional_day_components` | `string(from: DateComponents(year: 1, month: 2, day: 3))` | `[.year, .month, .day]` |
| `positional_month_fallback` | `string(from: TimeInterval(2678400))` or `(34560000)` | `[.month, .day, .hour, .minute, .second]` |
| `positional_non_adjacent_units` | `string(from: TimeInterval(3725))` or `(90061)` | `[.hour, .second]`, `[.day, .minute]` |

(Where a row names two calls, the stack does not say which raised.) The three probes were
repaired in place. The first two now fill the gap; the third keeps the gapped sets and formats
them in the abbreviated style. `positional_gap_unformatted` stops one step short: the gapped set
assigned to a positional formatter and read back, with no `string` call. Other styles with gapped
sets return: `allowedUnits_non_adjacent_abbreviated`.

Oracle job 001797215140736-78626cd1 observed the process end the same way in `string(from:to:)`
on a new positional formatter with the Gregorian calendar, `en_US`, GMT and
`allowedUnits = [.hour, .second]`. The inputs were dates at 0 and 3725 seconds
since the reference date. The positional gap precondition above applies to this call
as well. `positional_gap_unformatted` stops before formatting with the same mask.
At the same dates, `fromTo_positional_gap` now fills the gap with minute, and
`fromTo_abbreviated_gap` changes the style while keeping the gap.

Oracle job 001797208683530-bc53294d: further calls ended the process. Each receiver is a new
formatter, `calendar` Gregorian, `en_US`, GMT. These answer U27 and U29 and part of U25. The
probes that made the calls are discarded.

- `string(from: TimeInterval)` with `TimeInterval.nan`, `.infinity` or `-.infinity`, style
  abbreviated, allowed units hour, minute, second: an exception ended the process. Precondition: the interval is not finite,
  as [sti] requires. One step short, at the nearest inputs: `interval_greatest_finite` and
  `interval_negative_greatest_finite`.
- The `unitsStyle` setter with `UnitsStyle(rawValue:)` of -1, 6 or 100, allowed units hour,
  minute, second: an exception ended the process.
  Precondition: the value is none of the six named styles. Making the value without assigning it
  returns (`unitsStyle_init_rawValue_range`); the nearest named raw values assign and format
  (`unitsStyle_assign_raw_lowest`, `unitsStyle_assign_raw_highest`).
- `string(from: DateComponents(hour: 1, second: 5))`, style positional, `allowedUnits` never
  assigned (empty): the process ended as with the gapped mask above.
  Precondition: that of the gapped mask above, extended to an empty mask whose units in effect
  skip one; that the fields set in the components are those units is inferred from this call.
  Nearest inputs: `positional_implicit_gap_minute_zero`, `abbreviated_implicit_gap_components`.

Oracle job 001797210952504-8166ea59: `string(from: DateComponents)` ended the process. The receiver was a new formatter, `calendar` Gregorian,
`en_US`, GMT, style abbreviated, allowed units year and month. The probe
`components_oversized_opposing` passed these (year, month) pairs in turn, and which one ended the
process is not known: (3000000000, -36000000000), (3000000000, -35999999999),
(-3000000000, 36000000001), (2147483648, -2147483649), (-2147483649, 2147483648). No
precondition can be given.

Oracle job 001797211136122-88f47561: the same call on the same receiver state ended the process
again, in two probes. `components_oversized_opposing`, repaired to
keep both fields inside the Int32 range, passed (2147483647, -2147483648),
(-2147483648, 2147483647), (2147483647, -2147483647). `components_opposing_beyond_int32` passed
(2147483648, -1), (1, -2147483649), (-2147483649, 1), (-1, 2147483648). Which pair ended either
probe is not known. No precondition can be given; every pair of these lists has opposite signs
and a field of magnitude 2147483647 or more. Both probes are discarded. One step short:
`components_opposing_unformatted` makes such components and reads the fields back without a
`string` call. Nearest other inputs: `components_beyond_int32_zero_other` (one large field, the
other zero), `components_opposing_moderate` (opposite signs, small magnitudes).

## Implementation

`Sources/Foundation/Formatter/DateComponentsFormatter.swift` applies settings and calendar
arithmetic. `DateComponentsFormatterText.swift` renders the resulting fields using Apple's
vendored `unit/`, `rbnf/` and `locales/` data and the duration formats
described above. The unit-list pair, start, middle and end patterns come from
`locales/`, as do the default numbering system and decimal formatting resources.
The toolchain ICU supplies the number-system digits, plural rules and decimal
formatting machinery. Regional grouping uses the toolchain when the vendored
pattern or symbol is inherited without a regional override: the Fulah regional
`names_short_locale_inventory_*` goldens distinguish this from the inherited
Fulah nonbreaking space, and `names_short_locale_inventory_29` distinguishes
the Indian grouping of Konkani from the inherited three-digit pattern. The
`names_en_US_POSIX_positional` golden records an ungrouped calendar label and
a grouped clock field for 1234. The `language_list_he_IL_*` goldens record
the width-specific pair and end patterns, including the hyphen in the full
three-item list. These patterns are in Apple’s vendored locale data. The class has Objective-C name
`NSDateComponentsFormatter` as recorded by the TypeIndex probe.
