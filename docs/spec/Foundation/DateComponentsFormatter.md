<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/DateComponentsFormatter

Spec memo for the class `DateComponentsFormatter` and its nested types `UnitsStyle` and
`ZeroFormattingBehavior` (PROMPT.md §7.6 step 2, ADR-0142). Every statement is an own-words
summary of the cited page; nothing is quoted. Text the pages give as an example output is named
as the page's example, not as an oracle answer: no golden of this area exists yet, so every
behavior below is open until a golden records it (R70). "Unspecified" items say what the pages
leave open and which inputs tell the answers apart.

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

## Unspecified: confirm with a probe

Each item gives the inputs and the answers a recorded value tells apart. Unless an item says
otherwise, a probe sets `calendar` to a Gregorian calendar with time zone GMT and locale
`en_US` (so the clock and the machine's locale do not enter), and records the returned optional
text as is (`nil` distinct from the empty text).

U1. `UnitsStyle` raw values. Record `rawValue` of each of the six cases (six integers, which the
  pages do not give), and `UnitsStyle(rawValue:)` for -1, 0 to 6 and 100: a case or nil each.

U2. `ZeroFormattingBehavior` raw values. Record `rawValue` of the six constants and of `[]`.
  Open: whether `default` is 0 or a bit of its own; whether `dropAll` equals
  `[.dropLeading, .dropMiddle, .dropTrailing]`; whether `pad` is a bit of its own; whether
  `init(rawValue:)` keeps an unnamed bit (rawValue of `init(rawValue: 1 << 20)`). Also the
  formatter's getter after assigning `[]` and after assigning `[.dropLeading, .dropTrailing]`
  (kept as given, or normalized).

U3. Defaults of a new formatter. Record each property: `allowedUnits.rawValue` (no page gives
  it), `unitsStyle` (documented positional), `zeroFormattingBehavior` (documented default),
  `maximumUnitCount` (0), the three flags (false), `formattingContext` (a raw value),
  `referenceDate` (nil or the reference date), and of `calendar` whether it is nil, its
  identifier and whether its locale is the current one. Also `calendar` read back after
  assigning `nil`: nil, or a Gregorian calendar whose locale identifier is `en_US_POSIX`.

U4. Which units are used when `allowedUnits` is its default or empty. Format 3725 s, 90061 s and
  40000000 s in the positional and the abbreviated style with `allowedUnits` left at the default
  and set to `[]`: the texts show which units are chosen (for example "1:02:05" versus
  "1h 2m 5s" versus a text with days).

U5. Positional details. With `[.hour, .minute, .second]`: 34890 s (the table's 9:41:30: "9:41:30"
  or something else), 70 s ("1:10" or "0:01:10"), 5 s ("0:05", "5" or "0:00:05"), 0 s. With
  `[.minute, .second]`: 3725 s ("62:05" or "1:02:05"). With `[.hour, .minute]`: 3725 s
  ("1:02" or "1:03"). Whether the leading unit is padded to two digits. With `[.day, .hour,
  .minute, .second]` and 90061 s: how days join the clock part ("1d 1:01:01" or another form).
  With `.year`, `.month` or `.weekOfMonth` allowed: whether the text falls back to the
  abbreviated form, and from what amount (the note on [U]); inputs 31 days, 400 days, 10^9 s.

U6. Rounding of the smallest written unit. `[.minute, .second]`, abbreviated: 70.4 s, 70.5 s,
  70.6 s, 59.5 s ("1m 10s" or "1m 11s"; "59s" or "1m"). `maximumUnitCount` 1 with `[.hour,
  .minute]`: 3599 s and 5399 s ("1h" or "59m"; "1h" or "2h"); 2 with `[.hour, .minute,
  .second]`: 3690 s ("1h 1m" or "1h 2m"). The page of [muc] suggests rounding up; whether that
  means the ceiling or the nearest value is what these tell apart.

U7. Negative and signed values. `string(from: -70)` with `[.minute, .second]` abbreviated and
  positional: "1m 10s" / "1:10" as [sti] says, or with a minus sign. `string(from:to:)` with
  the end one hour before the start: the same text as the forward order, a signed text, or nil.
  `string(from: DateComponents(minute: -5))` and `DateComponents(hour: 1, minute: -30)`.

U8. Zero. 0 s and `DateComponents(second: 0)`, `DateComponents()` under each style and each of
  the six zero behaviors with `[.hour, .minute, .second]`: "0s", "0:00", "0:00:00", the empty
  text or nil.

U9. Fractional units [afu]. `[.hour]`, abbreviated, flag true: 5400 s ("1.5h", "1h" or "2h"),
  4800 s (how many fraction digits: "1.33h", "1.3h", "1.333h"), 3600 s ("1h" or "1.0h"); with
  `[.hour, .minute]` and 5430 s whether only the smallest unit gets a fraction ("1h 30.5m").
  Same inputs with the flag false. Whether positional and spellOut write fractions.

U10. `collapsesLargestUnit` [clu]. `[.minute, .second]`, abbreviated, flag true: 63 s (the page's
  "63s"), 119 s, 120 s, 125 s, 3600 s: the threshold past which the largest unit is no longer
  folded. `[.hour, .minute]` with 5400 s ("90m" or "1h 30m"). Flag true with
  `maximumUnitCount` 1.

U11. Phrases [iap], [itr]. 300 s, `[.minute]`, for each of the six styles: approximation only,
  remaining only, both (the page's "About 5 minutes remaining" for full). Capitalization and
  word order are what these record. Also both flags in `fr_FR` and `ja_JP` (see U15 and the
  domain section).

U12. `string(from:to:)` [sft] and the calendar. Start 2001-01-31 00:00 GMT, end 2001-03-01
  00:00 GMT, `[.month, .day]`: "1mo 1d", "29d" or another split. Across a daylight-saving
  change with calendar time zone `America/Los_Angeles` and `[.hour]`: 2001-04-01 00:00 to
  2001-04-02 00:00 local ("23h" or "24h"). Equal dates (U8's zero).

U13. Components outside `allowedUnits` [sc]. `DateComponents(hour: 1, minute: 30)` with
  `allowedUnits` `[.minute]`: "30m" (ignored, as [sc] reads) or "90m" (converted).
  `DateComponents(minute: 90)` with `[.hour, .minute]`: "90m" or "1h 30m". Components with
  `nanosecond`, `weekday`, `era` or `calendar` set alongside allowed ones.

U14. `referenceDate` [rd]. 2678400 s (31 days), `[.month, .day]`, abbreviated, reference date
  2001-02-01 GMT versus 2001-01-01 GMT versus nil ("1mo 3d", "1mo" or "31d"). The getter after
  assigning a date and after assigning nil. Whether `string(from:to:)` ignores it.

U15. Language. Does the text follow `calendar.locale`, the current locale, or neither? 3600 s,
  full style, `calendar` with locale `fr_FR`, `de_DE`, `ja_JP`: "1 heure" / "1 Stunde" /
  "1時間" or "1 hour". `calendar = nil` (documented as `en_US_POSIX`) with the full style.
  Number shaping: `ar_EG` with 3725 s, positional and abbreviated (Arabic-Indic digits or not).

U16. `weekOfMonth` [au]. 8 days (691200 s) with `[.weekOfMonth, .day]`, abbreviated and full:
  "1w 1d" and its full form; 35 days with `[.month, .weekOfMonth, .day]`.

U17. spellOut and large numbers. 1234567 s with `[.hour, .minute, .second]` spellOut; 3725 s
  spellOut with `zeroFormattingBehavior` `pad`.

U18. `maximumUnitCount` edge values: -1 and 100 with 3725 s, `[.hour, .minute, .second]`; the
  getter after assigning -1.

U19. `string(for:)` [sfor] with inputs that do not end the process: `DateComponents(minute: 5)`
  as `Any` (text or nil), an `NSDateComponents` with minute 5, and `nil` (nil or an exception,
  see "Not probed").

U20. `localizedString(from:unitsStyle:)` [loc]. `DateComponents(hour: 1, minute: 10)` for each
  style; `DateComponents(day: 2, hour: 3)`; `DateComponents(year: 1, month: 2)`;
  `DateComponents()`: the texts show which `allowedUnits` the class method uses. Run with the
  process locale left as is in the simulator (the probe records the current locale identifier
  beside the text).

U21. `getObjectValue(_:for:errorDescription:)` [gov]. Input "1h 10m" and "": the result (false
  as documented), the object (nil or untouched), the error description (nil or a text; if a
  text, its value).

U22. `formattingContext` [fc]. The getter after assigning each of the six `Formatter.Context`
  cases, and whether `beginningOfSentence` or `standalone` changes the text of 300 s with
  `includesApproximationPhrase` true in the full style (for example "about 5 minutes" versus
  "About 5 minutes").

U23. Copying, coding, equality. `copy()` keeps every property (read each back) and is a distinct
  object; two new formatters are `isEqual` or not; a keyed-archive round trip keeps
  `unitsStyle`, `allowedUnits`, `zeroFormattingBehavior`, `maximumUnitCount` and the flags.

## Domains to record whole

The unit names, their plural forms, the list separators and the approximation and remaining
phrases are one datum per (locale, style, unit, plural category) and per (locale, style, phrase);
no documented rule generates them (R68). For each locale a probe uses (at least `en_US`,
`en_US_POSIX`, `fr_FR`, `de_DE`, `ja_JP`), the probes record the whole table: each of the six
styles times each of the seven allowed units, with the values 1, 2 and 5 (and 21 where a
locale's plural rules differ there), one unit allowed at a time, and the two phrases alone and
together for the value 5 of each unit. The target's text tables come from those goldens checked
against the pinned ICU data, never from a list written by hand.

## Not probed

- Non-finite intervals ([sti] requires a finite value): `string(from: .nan)`, `.infinity`,
  `-.infinity`. A probe of them may end the process and so get no golden; nil versus ending the
  process is what they would settle.
- Documented exceptions: `string(for:)` with an object that is not `NSDateComponents` (for
  example `NSNumber(value: 5)`), and `allowedUnits` assigned a unit outside the seven (for
  example `.era`, `.weekOfYear`, `.nanosecond`). The pages say these raise an exception; a probe
  that ends the process gets no golden. Bounding probes: the same calls with an
  `NSDateComponents` and with each of the seven allowed units alone succeed (U19, U3).
- `string(for: nil)`: the page forbids nil; included in U19 only if it returns.
- Thread safety ([C]): not a value.
- The behavior of `calendar`'s autoupdating default when the user changes locale: not
  reachable in a probe.
- `description`, `debugDescription` and `hash`: `NSObject`'s.

## Ended the process

Oracle job 001797206429448-ae9990c8: an `NSInvalidArgumentException` ("Specifying positional
units with gaps is ambiguous, and therefore unsupported") ended the process.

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
sets return: `allowedUnits_non_adjacent_abbreviated`. Not observed: whether `string(from:to:)`
raises under the same precondition.

## Declarations

`Sources/Foundation/Formatter/DateComponentsFormatter.swift` declares the class as
`@objc(NSDateComponentsFormatter) open class DateComponentsFormatter: Formatter,
@unchecked Sendable` (the Objective-C name from the TypeIndex golden above; `Sendable` from
[C]'s conformance list), every member of the Scope with a body of `nashiUnimplemented`, and
the two nested types. Because U1 and U2 are open, `UnitsStyle` is declared without a raw type
and with `init?(rawValue:)` and `rawValue` unimplemented, and `ZeroFormattingBehavior` with
`init(rawValue:)`, `init()` and `rawValue` unimplemented; the implementer gives them the raw
values the goldens record. `string(for:)` overrides `Formatter.string(for:)`.
`formattingContext` and `getObjectValue(_:for:errorDescription:)` are declared on this class
because the target's `Formatter` does not declare them. The inherited `init()`,
`init?(coder:)`, `encode(with:)` and `copy(with:)` are `Formatter`'s.

For the implementation: the pinned ICU data (the toolchain's ICU, ADR-0041) carries CLDR's
duration unit names in long, short and narrow widths, list patterns, plural rules and the
spell-out rules of its rule-based number format. Which of these each style matches is for the goldens to show; the
memo claims no mapping.
