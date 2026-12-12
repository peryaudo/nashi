<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NumberFormatter

Spec memo for the class `NumberFormatter` and its four nested enumerations (PROMPT.md §7.6
step 2). Every statement is an own-words summary of the cited page; nothing is quoted.
"Unspecified" marks what the pages do not say; each such item names the public probes that ask
the oracle. Probe names are relative to `conformance/probes/Foundation/NumberFormatter/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `B` stands for
`https://developer.apple.com/documentation/foundation/numberformatter`.

| Tag | Page |
|---|---|
| [NF] | B |
| [beh] | B/formatterbehavior, B/setdefaultformatterbehavior(_:), B/defaultformatterbehavior() |
| [sty] | B/numberstyle |
| [gdn] | B/generatesdecimalnumbers |
| [gov] | B/getobjectvalue(_:for:range:) |
| [num] | B/number(from:) |
| [str] | B/string(from:) |
| [ls] | B/localizedstring(from:number:) |
| [loc] | B/locale |
| [rnd] | B/roundingincrement, B/roundingmode-swift.property |
| [dig] | B/minimumintegerdigits, B/maximumintegerdigits, B/minimumfractiondigits, B/maximumfractiondigits |
| [sig] | B/usessignificantdigits, B/minimumsignificantdigits, B/maximumsignificantdigits |
| [fmt] | B/positiveformat, B/negativeformat, B/formatwidth, B/multiplier, B/formattingcontext |
| [sym] | B/percentsymbol, B/permillsymbol, B/minussign, B/plussign, B/exponentsymbol, B/zerosymbol, B/nilsymbol, B/notanumbersymbol, B/negativeinfinitysymbol, B/positiveinfinitysymbol |
| [cur] | B/currencysymbol, B/currencycode, B/internationalcurrencysymbol, B/currencygroupingseparator, B/currencydecimalseparator |
| [aff] | B/positiveprefix, B/positivesuffix, B/negativeprefix, B/negativesuffix |
| [att] | B/textattributesfornegativevalues, B/textattributesforpositivevalues, B/textattributesforzero, B/textattributesfornil, B/textattributesfornotanumber, B/textattributesforpositiveinfinity, B/textattributesfornegativeinfinity |
| [grp] | B/groupingseparator, B/usesgroupingseparator, B/decimalseparator, B/alwaysshowsdecimalseparator, B/groupingsize, B/secondarygroupingsize, B/minimumgroupingdigits |
| [pad] | B/paddingcharacter, B/paddingposition |
| [inp] | B/allowsfloats, B/minimum, B/maximum, B/islenient, B/ispartialstringvalidationenabled |
| [Sty] | B/style and its 10 case pages B/style/`<case>`, B/style/init(rawvalue:) |
| [Beh] | B/behavior and its case pages B/behavior/default, B/behavior/behavior10_4, B/behavior/behavior10_0, B/behavior/init(rawvalue:) |
| [Pad] | B/padposition and its 4 case pages, B/padposition/init(rawvalue:) |
| [RM] | B/roundingmode-swift.enum and its 7 case pages, B/roundingmode-swift.enum/init(rawvalue:) |
| [mac] | B/format, B/localizesformat, B/roundingbehavior, B/thousandseparator, B/hasthousandseparators, B/attributedstringforzero, B/attributedstringfornil, B/attributedstringfornotanumber |
| [F] | https://developer.apple.com/documentation/foundation/formatter |
| [Fs] | https://developer.apple.com/documentation/foundation/formatter/string(for:) |
| [FC] | https://developer.apple.com/documentation/foundation/formatter/context |
| [N] | https://developer.apple.com/documentation/foundation/nsnumber |
| [DN] | https://developer.apple.com/documentation/foundation/nsdecimalnumber |

## Scope

In this area, 132 entries of `api-docs/Foundation.json` with `"area":
"Foundation/NumberFormatter"`:

- the class and the ten conformances [NF] lists (`CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `Sendable`, `SendableMetatype`);
- the 58 properties and 6 methods of [NF] that the pages give an iOS availability;
- the enumerations `Style` (10 cases), `Behavior` (2 cases on iOS), `PadPosition` (4 cases),
  `RoundingMode` (7 cases), each with `init(rawValue:)` and the six conformances its page lists
  (`BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`,
  `SendableMetatype`);
- `NSNumber` [N] and `NSDecimalNumber` [DN] as kind `class`, by type only
  (`membersTranscribed: false`): they are the argument and result types of the conversion
  methods, and their members belong to their own areas.

Not in this area:

- The members whose pages list macOS only [mac]: `format`, `localizesFormat`,
  `roundingBehavior`, `thousandSeparator`, `hasThousandSeparators`, `attributedStringForZero`,
  `attributedStringForNil`, `attributedStringForNotANumber`, and the case
  `Behavior.behavior10_0` [Beh]. They are not available on iOS, so they get no entry and no
  probe.
- `Formatter` [F] and its members (`string(for:)`, `attributedString(for:withDefaultAttributes:)`,
  `editingString(for:)`, `getObjectValue(_:for:errorDescription:)`, the two
  `isPartialStringValid` methods, `init(coder:)`), and `Formatter.Context` [FC]: an area of
  their own. The class entry `Formatter` is written by the area that first needed it
  (Foundation/DateFormatter). The probes here use `string(for:)` in three places as an input,
  because [sym] gives `nilSymbol` no other way to show, and `Formatter.Context` cases as values
  of `formattingContext`.
- `NSDecimalNumberHandler`, which [NF] lists only as the type of the macOS-only
  `roundingBehavior`.
- The members of `NSObject` the conformances bring (`copy()`, `isEqual(_:)`, `hash`,
  `description`) and `NSKeyedArchiver`/`NSKeyedUnarchiver`: used as inputs to observe the
  conformances, declared by their own areas.
- `IntegerFormatStyle`, `FloatingPointFormatStyle`, and `FormatStyle`, which [NF] recommends in
  Swift: other areas.

## Documented behavior

Class [NF]
- A formatter that turns `NSNumber` values into text and text into `NSNumber` values, for
  integers, floats, and doubles; it can limit fraction digits and the range of numbers it
  accepts. Subclass of `Formatter`. Available from iOS 2.0; nothing in the area is deprecated.
- Two ways to say how many digits appear: integer and fraction digit limits, or significant
  digit limits when `usesSignificantDigits` is true; the significant-digit limits do nothing
  while that flag is false.
- Safe to use from several threads on iOS 7 and later.

Behavior [beh], [Beh]
- `formatterBehavior` is the behavior of one formatter. The class methods read and set the
  behavior new instances get.
- `Behavior.default` stands for whatever the class default currently is; `.behavior10_4` is the
  behavior since macOS 10.4. (`.behavior10_0` is macOS only.)

Style [sty], [Sty]
- `numberStyle` selects one of ten predefined styles; a style is a preset of values for other
  properties.
- For en_US the pages give these results: `.none` writes 1234.5678 as an integer (1235);
  `.decimal` as 1,234.568; `.percent` writes 0.123 as 12%; `.scientific` writes 1234.5678 as
  1.2345678E3; `.spellOut` writes 123 in words and 1234.5678 in words with the fraction digits
  spelled one by one; `.ordinal` writes 3 as 3rd; `.currency` writes 1234.5678 as $1,234.57;
  `.currencyAccounting` is `.currency` except that a negative amount is put in parentheses
  instead of getting a minus sign; `.currencyISOCode` replaces the symbol with the ISO 4217 code
  (USD1,234.57); `.currencyPlural` replaces it with the plural name of the currency
  (1,234.57 US dollars). The pages also show fr_FR and zh_CN results.
- `.spellOut` falls back to en_US when the formatter's locale has no spell-out rules.
- `.ordinal`, `.currencyAccounting`, `.currencyISOCode`, `.currencyPlural` are available from
  iOS 9.0, the others from 2.0.

Conversion [str], [num], [gov], [ls], [gdn]
- `string(from:)` gives the text of a number under the formatter's current settings; the result
  is optional.
- `number(from:)` gives the number parsed from a string, or nil when no single number can be
  parsed. A string that holds anything other than digits and the locale's grouping and decimal
  separators fails. Space separators at the start and end are ignored.
- `getObjectValue(_:for:range:)` does the same for a range of a string and returns the number
  through its first argument: an `NSDecimalNumber` or an `NSNumber` according to
  `generatesDecimalNumbers`, nil on failure. On return the range holds the characters actually
  used. In Swift a failure is a thrown error.
- `generatesDecimalNumbers` decides whether parsing produces `NSDecimalNumber` objects.
- `localizedString(from:number:)` is a class method that formats a number in a given style,
  localized.

Locale [loc]
- `locale` supplies the defaults of many attributes (currency code, decimal separator, and so
  on).

Rounding [rnd], [RM]
- `roundingMode` and `roundingIncrement` configure rounding; the pages state only that.
- The modes: `.ceiling` toward positive infinity; `.floor` toward negative infinity; `.down`
  toward zero; `.up` away from zero; `.halfEven` to the nearest, a tie going to the even
  neighbour; `.halfDown` to the nearest, a tie going toward zero; `.halfUp` to the nearest, a
  tie going away from zero.

Integer and fraction digits [dig]
- Defaults of a new formatter: `minimumIntegerDigits` 0, `maximumIntegerDigits` 42,
  `minimumFractionDigits` 0, `maximumFractionDigits` 0.
- Examples on the pages: with the default maximum of 0 fraction digits 123.456 is written 123;
  with 3, 123.456789 is written 123.457. A maximum of 3 integer digits writes 12345 as 345. A
  minimum of 5 fraction digits writes 123.456 as 123.45600. A minimum of 5 integer digits
  writes 123 as 00123.

Significant digits [sig]
- `usesSignificantDigits` is false by default. When true, the formatter uses
  `minimumSignificantDigits` (default 1) and `maximumSignificantDigits` (default 6) and ignores
  the integer and fraction digit limits.
- A `maximumSignificantDigits` below 1 is ignored.
- Examples on the pages, flag set: with the defaults 12345678 gives 12345700, 1234.5678 gives
  1234.57, 0.00000123 stays 0.00000123; with a maximum of 4, 12345 gives 12340 and 0.00012345
  gives 0.0001234; with a minimum of 4, 123 gives 123.0 and 0.000123 gives 0.0001230.

Formats, width, multiplier, context [fmt]
- `positiveFormat` and `negativeFormat` are the format patterns used for positive and negative
  values.
- `formatWidth` is the number of characters a formatted number occupies, left or right
  justified according to `paddingPosition`.
- `multiplier` is a factor between the stored number and the displayed one: a number is
  multiplied by it when formatted, and a parsed value is divided by it.
- `formattingContext` is the capitalization context; its default is `.unknown`.

Symbols [sym]
- Defaults stated: `percentSymbol` the percent sign, `perMillSymbol` the per mille sign,
  `minusSign` the hyphen-minus, `plusSign` the plus sign, `exponentSymbol` capital E,
  `notANumberSymbol` the text NaN, `negativeInfinitySymbol` a minus sign followed by the
  infinity sign, `positiveInfinitySymbol` a plus sign followed by the infinity sign,
  `nilSymbol` the empty string.
- `zeroSymbol` replaces the text of a zero value; without it zero is formatted like any number.

Currency [cur]
- `currencyCode` is the ISO 4217 code, `currencySymbol` the local symbol,
  `internationalCurrencySymbol` the international one; `currencyGroupingSeparator` and
  `currencyDecimalSeparator` are the separators used for currency.

Prefixes and suffixes [aff]
- The four strings put before and after positive and negative values.

Text attributes [att]
- Seven dictionaries of text attributes, one for each kind of value (negative, positive, zero,
  nil, not a number, the two infinities), for displaying them.

Separators and grouping [grp]
- `groupingSeparator` separates groups of digits (a comma in the United States, a space in
  France); `usesGroupingSeparator` says whether it is shown; `decimalSeparator` is the decimal
  separator; `alwaysShowsDecimalSeparator` shows it for whole numbers too.
- `groupingSize` is the size of a group; `secondaryGroupingSize` is the size of the groups
  further from the decimal point where a locale uses another size there (61242378.46 with a
  secondary size of 2 is 6,12,42,378.46).
- `minimumGroupingDigits` is available from iOS 18.0; its page refers to the Core Foundation
  key of the same meaning and says nothing else.

Padding [pad], [Pad]
- `paddingCharacter` is the string used to pad; `paddingPosition` is one of before the prefix,
  after the prefix, before the suffix, after the suffix.

Input [inp]
- `allowsFloats` says whether input with a decimal point is accepted; true by default.
- `minimum` and `maximum` are the lowest and highest numbers accepted as input.
- `isLenient` lets the parser guess what number a string means; the guess can be wrong.
- `isPartialStringValidationEnabled` turns partial string validation on.

Enumerations [Sty], [Beh], [Pad], [RM]
- Each is `RawRepresentable` with `init?(rawValue: UInt)`, `Equatable`, `Hashable`, `Sendable`,
  `SendableMetatype`, and `BitwiseCopyable`.

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it. `<S>` stands for each of the ten
style cases, `<M>` for each of the seven rounding modes, `<P>` for each of the four pad
positions, `<A>` for each of the seven `textAttributesFor…` properties, and `<Y>` for each of
these 23 string properties: `percentSymbol`, `perMillSymbol`, `minusSign`, `plusSign`,
`exponentSymbol`, `zeroSymbol`, `notANumberSymbol`, `negativeInfinitySymbol`,
`positiveInfinitySymbol`, `currencySymbol`, `currencyCode`, `internationalCurrencySymbol`,
`currencyGroupingSeparator`, `currencyDecimalSeparator`, `groupingSeparator`,
`decimalSeparator`, `positivePrefix`, `positiveSuffix`, `negativePrefix`, `negativeSuffix`,
`paddingCharacter`, `positiveFormat`, `negativeFormat`.

Style
- The style of a new formatter and whether each style reads back: `numberStyle_default`,
  `numberStyle_set_get_each`.
- The exact text per style and locale, including the kind of space and the currency symbol
  (the pages give rounded examples for three locales only): `style_<S>_en_US`,
  `style_<S>_fr_FR`, `style_currency_zh_CN`.
- Which digit limits, grouping flag, and grouping size each style sets:
  `style_<S>_digit_defaults`.
- Whether a formatter parses what it wrote in each style: `style_<S>_round_trip`.
- Whether assigning a style discards digit limits, symbols, increments, or multipliers set
  before, and whether assigning the style it already has does: `numberStyle_resets_fraction_digits`,
  `numberStyle_reassign_same_style`, `numberStyle_keeps_custom_symbol`,
  `roundingIncrement_reset_by_style`, `multiplier_reset_by_style`, `currencyCode_before_style`.
- Whether going back to `.none` restores the unconfigured output: `numberStyle_back_to_none`.
- Whether the order of setting style and locale matters: `numberStyle_before_locale`.
- Details of single styles: fractions and negatives in ordinals (`style_ordinal_teens`,
  `style_ordinal_fraction`), spelled fractions (`style_spellOut_fraction`), the fallback for a
  locale without rules (`style_spellOut_unsupported_locale_fallback`), accounting style for
  positive and zero amounts (`style_currencyAccounting_positive`), singular and plural currency
  names (`style_currencyPlural_singular`), percent rounding (`style_percent_fraction`), and the
  exponent form for zero, small, large, and negative values
  (`style_scientific_small_and_zero`).
- The raw values, and what `init(rawValue:)` does with a value no case has:
  `style_raw_values`, `style_init_raw_value`, `style_init_raw_value_unknown`,
  `style_init_raw_value_assigned`, `style_hashable_set`.

Behavior
- The behavior of a new formatter and of the class, and their raw values:
  `formatterBehavior_default`, `defaultFormatterBehavior_initial`,
  `defaultFormatterBehavior_matches_new_instance`, `behavior_raw_values`.
- Whether `.default` reads back as itself or as the behavior it stands for, on an instance and
  on the class: `formatterBehavior_set_default_case`, `setDefaultFormatterBehavior_default_case`.
- Whether setting the behavior changes configuration or output:
  `formatterBehavior_set_10_4_formats`, `formatterBehavior_keeps_configuration`.
- Whether the class default reaches new instances only, and stays put otherwise:
  `setDefaultFormatterBehavior_round_trip`, `setDefaultFormatterBehavior_new_instance`,
  `setDefaultFormatterBehavior_existing_instance`, `defaultFormatterBehavior_stable`,
  `defaultFormatterBehavior_unaffected_by_instance`. These probes put the class default back
  before they end.
- `init(rawValue:)` for raw values without an iOS case (1000 is not assumed to be anything):
  `behavior_init_raw_value`, `behavior_init_raw_value_unknown`,
  `behavior_init_raw_value_assigned`, `behavior_hashable_set`.

`string(from:)`
- The output of a formatter with no style: `string_from_unconfigured`.
- Integer widths up to `UInt64.max`, booleans, `Float`, and `NSDecimalNumber` beyond `Double`
  precision: `string_from_integer_widths`, `string_from_bool`, `string_from_float`,
  `string_from_decimal_number`, `string_from_decimal_number_nan`.
- NaN, the infinities, negative zero, a negative value that rounds to zero, very large and
  very small magnitudes: `string_from_nan`, `string_from_infinities`,
  `string_from_negative_zero`, `string_from_large_double`, `string_from_small_double`.
- Whether a change of a property between calls takes effect: `string_from_repeated_calls`.
- Digits and grouping of locales with other numbering systems: `string_from_arabic_digits`,
  `string_from_hindi_grouping`, `string_from_numbering_system_keyword`.
- When the result is nil, if ever: every probe records the optional as it is.

`number(from:)`
- Which white space counts as ignorable, and space inside the number: `number_from_spaces`,
  `number_from_other_whitespace`.
- Which strings fail (the page's rule would also reject a minus sign, which cannot be meant):
  `number_from_invalid`, `number_from_signs`, `number_from_repeated_decimal_separator`,
  `number_from_misplaced_grouping`.
- Parsing with no style: `number_from_unconfigured`.
- Exponents under the decimal and the scientific style: `number_from_exponent`,
  `number_from_scientific_style`.
- Another locale's separators: `number_from_other_locale_separators`.
- Whether a formatter that is not lenient takes an ASCII space for the grouping separator of a
  locale that groups with another space character (fr_FR), next to the same text written with
  the locale's own separator: `number_from_ascii_space_grouping`.
- Percent, currency, and spelled-out input with and without the symbol or the words:
  `number_from_percent`, `number_from_percent_spaced`, `number_from_currency`,
  `number_from_spellOut`.
- Whether the result is an integer or a floating-point number and how it prints:
  `number_from_result_kind`; values beyond `Int64` and beyond `Double`: `number_from_large`.
- The NaN and infinity symbols as input: `number_from_nonfinite_text`.
- Digits of other scripts: `number_from_other_digits`.
- Whether parsing the formatter's own output gives the number back:
  `number_from_format_round_trip`.

`getObjectValue(_:for:range:)`
- The object and the range on success, for a subrange, for a number followed by other text,
  for an empty range, and for surrounding spaces: `getObjectValue_full_range`,
  `getObjectValue_subrange`, `getObjectValue_partial_match`, `getObjectValue_empty_range`,
  `getObjectValue_leading_space_range`.
- What a failure leaves in the object and the range, and the domain and code of the error:
  `getObjectValue_failure`, `getObjectValue_error_details`.
- The empty string with the range (0, 0): whether the call throws at all, given that
  `number(from:)` gives nil for the empty string (`number_from_invalid`) and that an empty
  range of a string with digits is probed separately (`getObjectValue_empty_range`); what the
  object and the range hold afterward; and the domain and code if an error is thrown, under a
  second style: `getObjectValue_empty_string`, `getObjectValue_empty_string_error_details`.
  Both record the outcome itself, so that "no error" is a recorded value and is not read off
  an absent domain and code.
- Nil for the object pointer or the range pointer, which the declaration allows:
  `getObjectValue_nil_pointers`, `getObjectValue_nil_range`.
- Agreement with `number(from:)` and with `generatesDecimalNumbers`:
  `getObjectValue_matches_number_from`, `getObjectValue_decimal_numbers`.

`localizedString(from:number:)`
- Which locale it uses. The API takes none, so the probes record only whether the result equals
  that of a formatter given `Locale.current`, or of one given no locale, never the text:
  `localizedString_matches_current_locale_decimal`, `localizedString_matches_current_locale_percent`,
  `localizedString_matches_current_locale_none`, `localizedString_matches_unconfigured_locale`,
  `localizedString_nan`, `localizedString_ignores_default_behavior_change`.

`generatesDecimalNumbers`
- The default, the class and text of the result, precision beyond `Double` with and without the
  flag, NaN text, and whether formatting changes: `generatesDecimalNumbers_default`,
  `generatesDecimalNumbers_true_parses`, `generatesDecimalNumbers_precision`,
  `generatesDecimalNumbers_false_precision`, `generatesDecimalNumbers_nonfinite`,
  `generatesDecimalNumbers_formatting_unaffected`.

Locale
- The locale of a new formatter (recorded as equality with `Locale.current`, never as an
  identifier): `locale_default_is_current`.
- Reading back, assigning nil, an unknown and an empty identifier: `locale_set_get`,
  `locale_set_nil`, `locale_unknown_identifier`, `locale_empty_identifier`.
- What a change of locale does to output, to the currency, to digit limits set before, and to a
  `currency` keyword in the identifier: `locale_changes_separators`,
  `locale_change_updates_currency`, `locale_change_keeps_digit_overrides`,
  `locale_currency_keyword`.

Rounding
- The default mode, per style, and whether it survives a change of style or locale:
  `roundingMode_default`, `roundingMode_default_by_style`, `roundingMode_survives_style_change`,
  `roundingMode_kept_after_locale_change`; whether it touches parsing:
  `roundingMode_parsing_unaffected`.
- Each mode on positive ties and non-ties, on negative ones, and at two fraction digits with
  values that are and are not exact in binary: `roundingMode_<M>_positive`,
  `roundingMode_<M>_negative`, `roundingMode_<M>_fraction_digits`.
- Raw values and `init(rawValue:)`: `roundingMode_raw_values`, `roundingMode_init_raw_value`,
  `roundingMode_init_raw_value_unknown`, `roundingMode_init_raw_value_assigned`,
  `roundingMode_hashable_set`.
- Everything about `roundingIncrement` (the page has one sentence): its default per style, its
  effect, zero, a negative value, nil, an integer increment, its interplay with the mode and
  with a coarser fraction-digit limit: `roundingIncrement_default`,
  `roundingIncrement_set_formats`, `roundingIncrement_zero`, `roundingIncrement_negative`,
  `roundingIncrement_set_nil`, `roundingIncrement_integer`,
  `roundingIncrement_with_rounding_mode`, `roundingIncrement_finer_than_fraction_digits`.

Integer and fraction digits
- The stated defaults: `minimumIntegerDigits_default`, `maximumIntegerDigits_default`,
  `minimumFractionDigits_default`, `maximumFractionDigits_default`.
- The effect of each limit on other inputs than the pages' examples, and on the opposite limit
  that reads back: `minimumIntegerDigits_set_formats`, `maximumIntegerDigits_set_formats`,
  `minimumFractionDigits_set_formats`, `maximumFractionDigits_set_formats`.
- Zero and negative limits: `minimumIntegerDigits_zero`, `minimumIntegerDigits_negative`,
  `maximumIntegerDigits_zero`, `maximumIntegerDigits_negative`, `minimumFractionDigits_zero`,
  `minimumFractionDigits_negative`, `maximumFractionDigits_zero`,
  `maximumFractionDigits_negative`.
- A minimum above the maximum, in either order of assignment:
  `minimumIntegerDigits_above_maximum`, `maximumIntegerDigits_below_minimum`,
  `minimumFractionDigits_above_maximum`, `maximumFractionDigits_below_minimum`.
- Limits far above what a `Double` holds: `maximumIntegerDigits_large`,
  `maximumFractionDigits_large`.
- With grouping, in scientific and currency styles, and on parsing:
  `minimumIntegerDigits_with_grouping`, `maximumIntegerDigits_scientific`,
  `maximumFractionDigits_currency`, `minimumFractionDigits_parse_unaffected`.

Significant digits
- Defaults, also per style: `usesSignificantDigits_default`,
  `minimumSignificantDigits_default`, `maximumSignificantDigits_default`.
- The effect on other inputs than the pages' examples: `usesSignificantDigits_true_formats`,
  `minimumSignificantDigits_set_formats`, `maximumSignificantDigits_set_formats`,
  `maximumSignificantDigits_one`.
- Whether turning the flag off again restores the output, and whether the digit limits read
  back unchanged while it is on: `usesSignificantDigits_false_again`,
  `usesSignificantDigits_ignores_fraction_digits`.
- Whether assigning a limit turns the flag on: `usesSignificantDigits_set_by_limits`,
  `minimumSignificantDigits_without_uses_flag`.
- Zero and negative limits ("ignored" is stated for the maximum only, and not what reads
  back): `minimumSignificantDigits_zero`, `minimumSignificantDigits_negative`,
  `maximumSignificantDigits_zero`, `maximumSignificantDigits_negative`.
- A minimum above the maximum: `minimumSignificantDigits_above_maximum`,
  `maximumSignificantDigits_below_minimum`.
- Zero as the value, and the rounding mode: `usesSignificantDigits_zero_value`,
  `maximumSignificantDigits_rounding_mode`.

Formatting context
- The raw value of the default, reading back, and which styles it changes:
  `formattingContext_default`, `formattingContext_set_get_each`,
  `formattingContext_spellOut_sentence_start`, `formattingContext_decimal_unaffected`,
  `formattingContext_survives_style_change`.
- What the list-item context does to spelled-out text, next to the middle-of-sentence text of
  the same value: `formattingContext_spellOut_listItem_context`.

Width and padding
- The default width, and padding with the default character: `formatWidth_default`,
  `formatWidth_default_padding_character`.
- A width in effect, a width smaller than the text, zero, a negative width, and padded input:
  `formatWidth_set_formats`, `formatWidth_narrower_than_number`, `formatWidth_zero_after_set`,
  `formatWidth_negative`, `formatWidth_parse_padded`.
- The default position, each position with a prefix, with a minus sign, and with a suffix:
  `paddingPosition_default`, `paddingPosition_<P>_currency`, `paddingPosition_<P>_negative`,
  `paddingPosition_<P>_percent_suffix`; without a width and across a style change:
  `paddingPosition_without_width`, `paddingPosition_survives_style_change`.
- A padding string of several characters or of one character outside the BMP:
  `paddingCharacter_multiple_characters`, `paddingCharacter_non_bmp`.
- Raw values and `init(rawValue:)`: `padPosition_raw_values`, `padPosition_init_raw_value`,
  `padPosition_init_raw_value_unknown`, `padPosition_init_raw_value_assigned`,
  `padPosition_hashable_set`.

Multiplier
- The default, and the value the percent style and the percent pattern give it:
  `multiplier_default`, `multiplier_percent_style`, `multiplier_percent_pattern`.
- Formatting and parsing with it, zero, a negative factor, a fraction, nil, and 1 under the
  percent style: `multiplier_set_formats`, `multiplier_set_parses`, `multiplier_zero`,
  `multiplier_negative`, `multiplier_fraction`, `multiplier_set_nil`,
  `multiplier_one_on_percent`.

Format patterns
- The pattern syntax itself (the iOS pages name none; the macOS-only `format` page points to
  Unicode TR35): digit and grouping placeholders, percent, the currency placeholder single and
  doubled, exponents, a second subpattern after a semicolon, an invalid pattern:
  `positiveFormat_changes_digit_properties`, `positiveFormat_grouping_pattern`,
  `positiveFormat_percent_pattern`, `positiveFormat_currency_placeholder`,
  `positiveFormat_scientific_pattern`, `positiveFormat_two_subpatterns`,
  `positiveFormat_invalid_pattern`.
- Whether the positive pattern governs negative numbers and what `negativeFormat` reads then:
  `positiveFormat_applies_to_negative_numbers`.
- Whether the pattern that reads back follows changes of other properties:
  `positiveFormat_reflects_property_changes`, `positivePrefix_updates_positive_format`,
  `minusSign_updates_negative_prefix`, `negativePrefix_leaves_minus_sign`.
- `negativeFormat`: whether it leaves the positive pattern alone, a pattern without digits, its
  effect on the negative affixes, the accounting default, a minus placeholder after the number,
  and parsing: `negativeFormat_leaves_positive_format`,
  `negativeFormat_without_number_placeholders`, `negativeFormat_updates_affixes`,
  `negativeFormat_accounting_default`, `negativeFormat_minus_sign_placeholder`,
  `negativeFormat_parse`.

The 23 string properties `<Y>`
- The value under en_US with the style that shows it (most pages state no default, and none per
  locale): `<Y>_default`.
- Whether a custom value reads back and appears in the output: `<Y>_custom_format`.
- The empty string: `<Y>_empty`.
- Whether the formatter parses its own output with the custom value: `<Y>_custom_round_trip`.
- Whether a custom value survives a later change of locale: `<Y>_kept_after_locale_change`.
- What assigning nil does, for the properties declared optional or implicitly unwrapped:
  `percentSymbol_set_nil`, `minusSign_set_nil`, `plusSign_set_nil`, `exponentSymbol_set_nil`,
  `zeroSymbol_set_nil`, `notANumberSymbol_set_nil`, `currencySymbol_set_nil`,
  `currencyCode_set_nil`, `internationalCurrencySymbol_set_nil`,
  `currencyDecimalSeparator_set_nil`, `groupingSeparator_set_nil`, `decimalSeparator_set_nil`,
  `positivePrefix_set_nil`, `negativeSuffix_set_nil`, `paddingCharacter_set_nil`,
  `positiveFormat_set_nil`, `negativeFormat_set_nil`.
- `nilSymbol`: its default, reading back, whether `string(for: nil)` uses it, whether it parses,
  the empty string, a locale change: `nilSymbol_default`, `nilSymbol_set_get`,
  `nilSymbol_string_for_nil`, `nilSymbol_parse`, `nilSymbol_empty`,
  `nilSymbol_kept_after_locale_change`; what `string(for:)` does with numbers and with other
  objects: `string_for_number`, `string_for_non_number`.
- `zeroSymbol`: values that are not zero, values that round to zero, negative zero, and zero
  as input: `zeroSymbol_nonzero_unaffected`, `zeroSymbol_rounded_to_zero`, `zeroSymbol_parse`.
- Plus and minus signs inside an exponent: `plusSign_exponent`, `minusSign_exponent`.
- Pattern characters inside a prefix: `positivePrefix_pattern_characters`.
- How the currency properties depend on each other: `currencyCode_changes_symbol`,
  `currencyCode_fraction_digits`, `currencyCode_unknown`, `currencyCode_lowercase`,
  `currencyCode_plural_style`, `currencySymbol_leaves_currency_code`,
  `currencySymbol_iso_style_unaffected`,
  `internationalCurrencySymbol_currency_style_unaffected`.
- Whether the currency separators and the plain ones are separate settings:
  `currencyDecimalSeparator_decimal_style_unaffected`,
  `currencyGroupingSeparator_decimal_style_unaffected`, `decimalSeparator_currency_style`,
  `groupingSeparator_currency_style`.
- A decimal separator equal to the grouping separator, and whether the locale's own separator
  still parses after an override: `decimalSeparator_same_as_grouping`,
  `decimalSeparator_parse_original_rejected`, `groupingSeparator_parse_original_rejected`,
  `notANumberSymbol_parse_default_rejected`.
- Symbols under a style that does not show them: `exponentSymbol_decimal_style_unaffected`,
  `percentSymbol_decimal_style_unaffected`.
- Whether the two infinity symbols are independent: `infinitySymbols_independent`.

Text attributes
- The default, reading back keys and values, whether `string(from:)` changes, the empty
  dictionary and nil: `<A>_default`, `<A>_set_get`, `<A>_string_unaffected`,
  `<A>_set_nil_and_empty`.
- Independence of the seven and survival of a style change: `textAttributes_independent`,
  `textAttributes_survive_style_change`.

Grouping and the decimal separator
- Defaults per style: `usesGroupingSeparator_default`, `groupingSize_default`,
  `secondaryGroupingSize_default`, `alwaysShowsDecimalSeparator_default`; per locale:
  `groupingSize_locale_default_hi_IN`.
- Grouping switched off, switched on with no style, parsing grouped input while off, and
  toggling: `usesGroupingSeparator_false_formats`, `usesGroupingSeparator_true_without_style`,
  `usesGroupingSeparator_false_parses_grouped`, `usesGroupingSeparator_toggle_keeps_size`.
- Group sizes: in effect, zero, negative, without the flag, and on parsing:
  `groupingSize_set_formats`, `groupingSize_zero`, `groupingSize_negative`,
  `groupingSize_without_grouping_enabled`, `groupingSize_parse`.
- Secondary sizes: the page's example, back to zero, negative, larger than the primary, and the
  primary changed afterwards: `secondaryGroupingSize_set_formats`,
  `secondaryGroupingSize_zero_after_set`, `secondaryGroupingSize_negative`,
  `secondaryGroupingSize_larger_than_primary`, `secondaryGroupingSize_primary_changed_after`.
- `alwaysShowsDecimalSeparator`: whole and fractional values, no fraction digits allowed,
  parsing, the percent style, a custom separator: `alwaysShowsDecimalSeparator_true_formats`,
  `alwaysShowsDecimalSeparator_no_fraction_digits`, `alwaysShowsDecimalSeparator_parse`,
  `alwaysShowsDecimalSeparator_percent`, `alwaysShowsDecimalSeparator_custom_separator`.
  Under the scientific style, a value whose mantissa has no fraction, with the flag off and
  on: `alwaysShowsDecimalSeparator_scientific_style`.
- Everything about `minimumGroupingDigits`: `minimumGroupingDigits_default`,
  `minimumGroupingDigits_locale_default_es_ES`, `minimumGroupingDigits_set_formats`,
  `minimumGroupingDigits_zero`, `minimumGroupingDigits_negative`,
  `minimumGroupingDigits_one_in_es_ES`, `minimumGroupingDigits_parse`. These probes test
  availability at run time and record `available: false` on a system older than iOS 18.

Input
- `allowsFloats`: the stated default, what false rejects (a fraction, a zero fraction, an
  exponent, grouping), whether formatting changes, the error path, and turning it on again:
  `allowsFloats_default`, `allowsFloats_false_parses`,
  `allowsFloats_false_exponent_and_grouping`, `allowsFloats_false_formats`,
  `allowsFloats_false_get_object_value`, `allowsFloats_true_again`.
- `minimum`, `maximum`: defaults, whether a value outside fails to parse, a value equal to the
  bound, whether formatting is limited, nil, the error of `getObjectValue`, a minimum above the
  maximum, and whether the bound applies before or after the multiplier: `minimum_default`,
  `minimum_set_parses`, `minimum_equal_to_bound`, `minimum_formatting_unaffected`,
  `minimum_set_nil`, `minimum_get_object_value_error`, `maximum_default`,
  `maximum_set_parses`, `maximum_equal_to_bound`, `maximum_formatting_unaffected`,
  `maximum_set_nil`, `maximum_get_object_value_error`, `minimum_above_maximum`,
  `minimum_with_multiplier`, `maximum_with_multiplier`, `maximum_copy_semantics`.
- `isLenient`: the default, which inputs it accepts that a strict formatter rejects, and
  whether formatting changes: `isLenient_default`, `isLenient_true_parses`,
  `isLenient_false_same_inputs`, `isLenient_grouping`, `isLenient_formatting_unaffected`.
- `isPartialStringValidationEnabled`: the default, reading back, and whether it changes
  conversion: `isPartialStringValidationEnabled_default`,
  `isPartialStringValidationEnabled_set_get`,
  `isPartialStringValidationEnabled_conversion_unaffected`,
  `isPartialStringValidationEnabled_survives_style_change`.

Conformances (no member pages under [NF])
- `NSCopying`: whether a copy carries the configuration and the locale and is independent:
  `copy_keeps_configuration`, `copy_keeps_locale`, `copy_is_independent`.
- `Equatable`, `Hashable`: whether two formatters configured alike are equal, a copy, another
  class, nil; whether hashes agree where equality holds and stay usable after mutation:
  `equal_same_instance`, `equal_same_configuration`, `equal_different_configuration`,
  `equal_copy`, `equal_other_class`, `hash_stable`, `hash_set_membership`,
  `hash_after_mutation`. Only relations between hash values are recorded.
- The two description protocols: only that the text is not empty, names the class, and is what
  `String(describing:)` and `String(reflecting:)` give; the text holds an address and is not
  recorded: `description_forms`, `description_mentions_class`,
  `description_distinct_instances`.
- `NSCoding`: whether a keyed archive round trip keeps the configuration, and whether an
  archive that requires secure coding refuses the class: `coding_round_trip`,
  `coding_round_trip_symbols`, `coding_secure_coding_required`.
- A new formatter given a locale and nothing else, and independence of two instances:
  `init_default_configuration`, `init_two_instances_independent`.

## Not probed

- `CVarArg`, `NSObjectProtocol`, `Sendable`, `SendableMetatype`, and `BitwiseCopyable`: only the
  conformance (compile probes); passing a formatter through C variadics or across threads shows
  nothing a probe can record deterministically.
- Thread safety [NF]: a probe cannot show the absence of a race.
- The text attributes' use in attributed strings: `attributedString(for:withDefaultAttributes:)`
  belongs to `Formatter`.
- Partial string validation itself: the `isPartialStringValid` methods belong to `Formatter`.
- The text `localizedString(from:number:)` returns and the identifier of the default locale:
  they depend on the device's locale (`nashi-probe-author.md` R20).
- A probe that ends the process gets no golden (PROMPT.md §7.2); if the oracle shows that one
  of the boundary probes above does (a negative digit limit, a nil symbol), it is discarded and
  the item moves here.

## Probes

857 probes: 688 public and 169 holdout (19.7%).

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  class, member, case, initializer, and class conformance, and one per enumeration for its six
  conformances (`compile_conformances_<Enum>`), 112 in all. A property is bound to a
  `ReferenceWritableKeyPath` of its type, which also checks that it is settable; an implicitly
  unwrapped property has the optional type there. A method is bound to a variable of its
  function type. `compile_minimumGroupingDigits` checks availability first.
- Behavior probes: at least three per member (a normal case, a boundary, an interaction with
  another API). An enumeration case is exercised through the property that takes it: three
  probes per style, rounding mode, and pad position; the two behavior cases share the
  `formatterBehavior_*`, `behavior_*`, and `setDefaultFormatterBehavior_*` probes.
- Every probe sets the locale explicitly (`en_US` unless it is about another locale), except
  the probes that ask what a formatter without a locale does; those record a default that the
  documentation states for every locale, or a relation to `Locale.current`, never a
  locale-dependent text.
- The holdout repeats the groups above with other locales, values, and custom strings: the
  styles under de_DE and ja_JP, each rounding mode at one fraction digit, each pad position with
  custom affixes, each `<Y>` default under fr_FR and a second custom value, other digit limits,
  other bounds, other parse inputs, a second archive and copy, and three more compile probes
  that use the members with their documented types.
- Every behavior needs a public probe of its own (R60). The review of this area found four
  that had none: `getObjectValue(_:for:range:)` on the empty string, an ASCII space as the
  grouping separator under fr_FR without leniency, the list-item context under the spell-out
  style, and `alwaysShowsDecimalSeparator` under the scientific style. Each now has the public
  probe named in its section above. No claim is made here that the rest of the holdout was
  checked probe by probe against the public set.

## Declarations

The target's Foundation now declares this area (PROMPT.md §7.6 step 2):

- `Sources/Foundation/Formatter/NumberFormatter.swift`: the class `NumberFormatter`
  (`@objc(NSNumberFormatter)`, a subclass of `Formatter`, `@unchecked Sendable`), its 58
  properties and 6 methods with the types `api-docs` records, each body
  `nashiUnimplemented("NumberFormatter.<member>")`, and the four enumerations with raw type `UInt`.
  `@NSCopying` is dropped from `roundingIncrement`, `multiplier`, `minimum` and `maximum` while
  they are computed; the implementation copies the number it is given.
- The raw values of the cases are oracle answers, not documentation: `Style` none 0, decimal 1,
  currency 2, percent 3, scientific 4, spellOut 5, ordinal 6, currencyISOCode 8,
  currencyPlural 9, currencyAccounting 10 (golden `style_raw_values`); `Behavior` default 0,
  behavior10_4 1040 (`behavior_raw_values`); `PadPosition` 0 to 3 in the order beforePrefix,
  afterPrefix, beforeSuffix, afterSuffix (`padPosition_raw_values`); `RoundingMode` 0 to 6 in
  the order ceiling, floor, down, up, halfEven, halfDown, halfUp (`roundingMode_raw_values`).
- The initializers, `init(coder:)`, `encode(with:)` and `copy(with:)` are inherited from
  `Formatter` and not declared again; `NSCoding` and `NSCopying` come from it, `Equatable`,
  `Hashable`, the two description protocols, `CVarArg` and `NSObjectProtocol` from `NSObject`.
- `Sources/Foundation/Number/NSDecimalNumber.swift`: the class `NSDecimalNumber`
  (`@objc(NSDecimalNumber)`, a subclass of `NSNumber`) with no members of its own.
- Not declared here, and needed by three probes that use it as an input: `Formatter.string(for:)`
  (area of `Formatter`, see "Scope").
