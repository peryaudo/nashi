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

In this area, 135 entries of `api-docs/Foundation.json` with `"area":
"Foundation/NumberFormatter"`:

- the class and the ten conformances [NF] lists (`CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `Sendable`, `SendableMetatype`);
- the 58 properties and 6 methods of [NF] that the pages give an iOS availability;
- the enumerations `Style` (10 cases), `Behavior` (2 cases on iOS), `PadPosition` (4 cases),
  `RoundingMode` (7 cases), each with `init(rawValue:)` and the six conformances its page lists
  (`BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`,
  `SendableMetatype`);
- `NSNumber` [N] and `NSDecimalNumber` [DN] as argument and result types of the
  conversion methods;
- three members used by the behavior probes. `Formatter.string(for:)` [Fs] takes
  nil, numbers and other objects. The probes use
  [NSDecimalNumber.init(string:)](https://developer.apple.com/documentation/foundation/nsdecimalnumber/init(string:))
  and [NSDecimalNumber.notANumber](https://developer.apple.com/documentation/foundation/nsdecimalnumber/notanumber)
  to supply decimal inputs. Four currency probes also call
  `NSDecimalNumber.multiplying(by:)` to prepare the second input.
  Those currency probes record the formatted strings without inspecting the
  product. The later decimal arithmetic extension covers the four
  arithmetic methods directly.

Not in this area:

- The members whose pages list macOS only [mac]: `format`, `localizesFormat`,
  `roundingBehavior`, `thousandSeparator`, `hasThousandSeparators`, `attributedStringForZero`,
  `attributedStringForNil`, `attributedStringForNotANumber`, and the case
  `Behavior.behavior10_0` [Beh]. They are not available on iOS, so they get no entry and no
  probe.
- `Formatter` [F] and its other members (`attributedString(for:withDefaultAttributes:)`,
  `editingString(for:)`, `getObjectValue(_:for:errorDescription:)`, the two
  `isPartialStringValid` methods, `init(coder:)`), and `Formatter.Context` [FC]: an area of
  their own. The class entry `Formatter` is written by the area that first needed it
  (Foundation/DateFormatter). The probes use `Formatter.Context` cases as values of
  `formattingContext`.
- `NSDecimalNumberHandler`, which [NF] lists only as the type of the macOS-only
  `roundingBehavior`.
- The members of `NSObject` the conformances bring (`copy()`, `isEqual(_:)`, `hash`,
  `description`) and `NSKeyedArchiver`/`NSKeyedUnarchiver`: used as inputs to observe the
  conformances, declared by their own areas.
- Key-value coding belongs to Foundation/KVC. The public probe
  `style_unnamed_after_percent` needs the inherited
  [NSObject.setValue(_:forKey:)](https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setvalue(_:forkey:)).
  Its Swift signature is `func setValue(_ value: Any?, forKey key: String)`.
  The inventory records the inherited method under Foundation/KVC.
  Its platform introduction versions and a dedicated compile probe
  remain open there. The Formatters unit program binds the method
  on an NSObject reference to `(Any?, String) -> Void`.
  Apple's [accessor search rules](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/SearchImplementation.html)
  put `set<Key>:` before `_set<Key>:`, so the first selector for
  this key is `setNumberStyle:`. The
  [scalar conversion rules](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/DataTypes.html)
  use the accessor's argument type to extract a number from the box.
  On the target, the Formatters unit program checks the Objective-C
  argument and return encodings of the style setter and getter against
  `Q` (unsigned 64-bit, see NSNumber.md D5 and T2) and calls both through
  `method(for:)`. It also sets the style by key before the first
  conversion and changes it back to percent with an NSNumber.
  The target handles object and numeric setter arguments. Direct
  instance variable access, undefined keys, nil for a scalar and
  unboxing structures remain unimplemented in Foundation/KVC.
  The public control `style_direct_unnamed_99_after_percent` uses Swift
  assignment with the same locale, initial style and input. Both oracle
  runs record raw value 99 and "1,234.5" on the first conversion. Only
  `style_unnamed_after_percent` exercises the inherited setter.
- `IntegerFormatStyle`, `FloatingPointFormatStyle`, and `FormatStyle`, which [NF] recommends in
  Swift: other areas.

### Decimal result type

`compile_class_nsdecimalnumber` recorded successful compilation of the class reference
and its use as an `NSNumber` subclass. Foundation/KVC `o11_sum` and `o11_sum_type`
observe the class and the double encoding of an array sum. Nashi supplies the class
in `Sources/Foundation/Number/NSDecimalNumber.swift` as an open `NSNumber` subclass.
Its internal convenience initializer `init(decimal:)` uses `init(value:)` with the
double conversion and retains the original decimal for `decimalValue`. The public
`init(string:)` also uses `init(decimal:)` after parsing the input.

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

## Unspecified by the pages: public probe index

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
- Both `numberStyle_unnamed_raw_value` (Swift assignment after decimal)
  and `style_unnamed_after_percent` (key-value coding after percent)
  read back raw style 99 and format 1234.5 as "1,234.5" in en_US.
  For Swift assignment after percent see the three
  `style_direct_unnamed_<raw>_after_percent` observations below.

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
- Whether a large decimal retains its fractional part with a maximum of six
  places in decimal and currency styles, for both signs in currency styles
  and with an explicit factor in ISO currency. See `decimalNumber_large_fraction_*`
  and the results under “Precision, patterns and input types”.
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
- A range ending at the string boundary, including an empty range there:
  `getObjectValue_range_at_end` and the repaired `getObjectValue_range_out_of_bounds`.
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
- For an integer above the consecutive integer range of Double, compare
  `number(from:)` with the flag on and off and `getObjectValue` with it on.
  `generatesDecimalNumbers_integer_beyond_double_exact` and
  `generatesDecimalNumbers_integer_beyond_double_off` record the class
  check and text. `generatesDecimalNumbers_integer_beyond_double_get_object_value`
  records success and text.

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
- A maximum above Int32.max for integer digits (`integerDigits_beyond_int32`)
  and a bounded maximum of 100 for fraction digits (the repaired
  `fractionDigits_beyond_int32`).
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
- Nonfinite factors on readback and integer formatting (`multiplier_nonfinite`),
  readback alone (the repaired `multiplier_nonfinite_parse`) and overflow
  when dividing a parsed value by a finite factor (`multiplier_scaled_parse_overflow`).
- How an infinite factor affects floating-point inputs, signed integers
  and unsigned integers on either side of Int64.max. The probes are
  `multiplier_infinite_double`, `multiplier_infinite_int64`,
  `multiplier_infinite_uint64_small` and `multiplier_infinite_uint64_max`.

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
- With only the negative pattern set in percent style, both signs retain
  percent scaling when formatting and parsing. The four
  `negativeFormat_percent_*_only` observations below use a fresh formatter
  for each direction and sign.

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
- See "Ended the process" and "Oracle runs that gave no value" for the original
  range, fraction digit and multiplier inputs without recorded results.

## Probes

892 public probes, including 160 `combo_*` probes that vary settings together,
the order of assignment, the locale and the conversion being requested.

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  class, member, case, initializer, and class conformance, and one per enumeration for its six
  conformances (`compile_conformances_<Enum>`), 112 in all. A property is bound to a
  `ReferenceWritableKeyPath` of its type, which also checks that it is settable; an implicitly
  unwrapped property has the optional type there. A method is bound to a variable of its
  function type. `compile_minimumGroupingDigits` checks availability first.
  The three additional members listed in Scope have no separate
  compile probes. Their observations are in `string_for_*`, `nilSymbol_string_for_nil`,
  `string_from_decimal_number` and `string_from_decimal_number_nan`.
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

## Oracle answers used by the target

The names below use the abbreviations in the public probe index above.

- All four open enums preserve unnamed raw values, including the large ones
  in the four `*_init_raw_value_unknown` probes. The `*_raw_values` probes
  give Style 0 through 6 then 8 through 10 in the order listed in Scope's
  source [Sty] as exercised in `style_raw_values`, Behavior 0 and 1040,
  PadPosition 0 through 3 and RoundingMode 0 through 6 in the orders above.
  The target imports open C enums from NSNumberFormatter.h.
- The three `*_unnamed_raw_value` probes assign 99 and read it back.
  After decimal style, `numberStyle_unnamed_raw_value` still writes
  1,234.5. After percent, `style_unnamed_after_percent` sets the style
  through key-value coding, reads back 99 and writes 1,234.5 for 1234.5,
  consistent with decimal formatting.
  With a width of eight, `paddingPosition_unnamed_raw_value`
  writes 12 without padding. `roundingMode_unnamed_raw_value` returns
  nil for 2.5 with zero fraction digits.
- In en_US, after selecting percent and before any conversion,
  `style_direct_unnamed_7_after_percent`, `style_direct_unnamed_99_after_percent`
  and `style_direct_unnamed_4096_after_percent` each construct the style
  in Swift and read back the assigned raw value. For 1234.5, raw style 7
  writes "20:34" and both 99 and 4096 write "1,234.5". The target maps
  decimal through ordinal and the unnamed style immediately following
  ordinal to the corresponding ICU styles by raw value. ICU's duration
  rules give the observed text for the last of these styles.
- `defaultFormatterBehavior_initial`, `formatterBehavior_default` and both
  `*_set_default_case` observations give 1040, including after setting
  default. `formatterBehavior_keeps_configuration` retains the digit setting.
  `locale_default_is_current` and `locale_set_nil` give the current locale.
  The `localizedString_matches_*` results agree with instance formatting.
- `numberStyle_default` gives none. All ten styles read back
  (`numberStyle_set_get_each`). In `style_<S>_digit_defaults` the en_US
  integer and fraction limits and grouping are as follows.

| Style | Integer | Fraction | Group size |
|---|---|---|---|
| none | 1–42 | 0–0 | off, 0 |
| decimal | 1–2000000000 | 0–3 | 3 |
| percent | 1–2000000000 | 0–0 | 3 |
| currency, currencyISOCode, currencyAccounting | 1–2000000000 | 2–2 | 3 |
| scientific | 1–1 | 0–0 | off, 0 |
| currencyPlural, spellOut, ordinal | 0–0 | 0–0 | off, 0 |

- This contradicts [dig]'s minimum of zero (`minimumIntegerDigits_default`).
  The last row describes getters only. The texts in `style_<S>_en_US` and
  `style_<S>_fr_FR` include words, ordinal suffixes and grouped currency.
  Unlike [Sty]'s example, `style_currencyISOCode_en_US` has U+00A0
  between USD and the digits. French groups use U+202F and currency and
  percent suffixes use U+00A0. `style_currencyPlural_singular` uses US
  dollars even for 1.00. `currencyCode_plural_style` still prints US dollars.
  `style_ordinal_fraction` gives 2nd for 2.5 and uses U+2212 for negative
  three. `style_<S>_round_trip` reads back the displayed value in en_US.
- `style_currencyPlural_trailing_text` shows that a currency name can
  match only in part. In de_DE, fr_FR and pl_PL, `number(from:)` rejects
  the formatter's output for 12.5 both alone and with "!" appended.
  With "!" appended, `getObjectValue` returns 12.5 at location zero
  with lengths 9, 9 and 8 respectively. Those ranges cover "12,50 Eur",
  "12,50 eur" and "12,50 zł". The target keeps the end reported by ICU.
- `numberStyle_resets_fraction_digits`, `numberStyle_reassign_same_style`,
  `numberStyle_keeps_custom_symbol`, `multiplier_reset_by_style`,
  `roundingIncrement_reset_by_style` and `currencyCode_before_style`
  preserve the explicit settings. Locale changes update unmodified currency
  and separators but retain digit overrides and custom strings
  (`locale_change_*`, `locale_changes_separators`, `<Y>_kept_after_locale_change`).
  `currencyCode_changes_symbol` and `currencyCode_fraction_digits` show
  the symbol and precision following the currency. Lowercase codes read
  back unchanged (`currencyCode_lowercase`).
  `locale_unknown_identifier` retains xx_YY and writes 1234.5 without
  grouping. `locale_empty_identifier` retains the empty identifier and
  writes the currency sign, U+00A0 and 1,234.50.
- `string_from_integer_widths` preserves every digit through UInt64.max.
  `string_from_bool` gives 1 and 0, `string_from_float` includes the
  Float approximation, and `string_from_negative_zero` retains the sign.
  `string_from_nan` and `string_from_infinities` give NaN, +∞ and -∞.
  `string_from_decimal_number` gives 12,345,678,901,234,600,000 for
  12345678901234567890.123456789 and `string_from_decimal_number_nan`
  gives NaN. `string_for_number` formats NSNumber, Double and Int.
  `string_for_non_number` returns nil for a numeric string and a date.
  `nilSymbol_string_for_nil` follows the configured nil symbol.
  `zeroSymbol_rounded_to_zero` substitutes for both signs of exact zero
  but leaves a rounded zero numeric.
- `number_from_invalid`, `number_from_signs`, `number_from_exponent`,
  `number_from_other_digits`, `number_from_percent` and `number_from_currency`
  qualify [num]. Minus signs including U+2212, exponents, Arabic-Indic
  and fullwidth digits, and style affixes can parse. A leading plus and
  trailing letters fail. Missing currency and percent signs fail in the
  strict cases. `isLenient_true_parses` accepts missing and spaced currency
  symbols but still rejects trailing letters.
- `number_from_unconfigured` accepts 42.75 and rejects "1,234".
  In en_US decimal style, `number_from_misplaced_grouping` rejects short
  and long groups, doubled commas and a comma in the fraction.
  `number_from_repeated_decimal_separator` accepts ".5" and "5." but
  rejects "..5" and "4.5.6". In de_DE, `number_from_other_locale_separators`
  accepts "1.234,5" and rejects "1,234.5".
- `number_from_spaces` and `number_from_other_whitespace` accept surrounding
  spaces, a leading tab or em space and trailing NBSP but reject a trailing
  newline. In fr_FR, even with leniency off, `number_from_ascii_space_grouping`
  parses both "98 765,25" and the same input with the locale separator
  as 98765.25. In en_US, `isLenient_grouping` accepts "1 234" but rejects
  "1,2,3" with leniency on.
- In lenient mode, `isLenient_zeroSymbol_spacing` reads "no - value",
  "no- value" and "no-value" as zero with the first as the zero symbol.
  `isLenient_zeroSymbol_surrounding_spaces` reads both "zero" and " zero "
  as zero. In `isLenient_range_after_start`, parsing "x  3. 25!" from
  (1, 8) gives 3.25 and (1, 7), counting the original spaces.
- `number_from_scientific_style` accepts a negative exponent and plain
  "42". `number_from_percent_spaced` rejects "25 %" and reads "2.5%" as
  0.025. `number_from_spellOut` reads "one hundred twenty-three" as 123
  and rejects both "123" and "Twelve".
- `number_from_nonfinite_text` rejects NaN and bare infinity but accepts
  the signed infinities. `notANumberSymbol_custom_round_trip` writes
  "not-a-number" and gets nil parsing it. `zeroSymbol_parse` accepts the zero
  string and numeric zero. `number_from_result_kind` gives integer text
  even for 42.0. In `number_from_objc_type` the encoding is "q" for
  "42" and "d" for both "42.0" and "42.5".
  `number_from_large` preserves Int64.max as text, gives
  a Double value of 9.223372036854776e+18 for the next integer and rejects
  the 401-digit input.
- `getObjectValue_subrange`, `getObjectValue_partial_match` and
  `getObjectValue_leading_space_range` preserve the location and report
  the consumed length including leading spaces. Nil pointers are allowed
  (`getObjectValue_nil_pointers`, `getObjectValue_nil_range`).
  `getObjectValue_failure` and `getObjectValue_error_details` show a nil
  result, unchanged range and NSCocoaErrorDomain 2048. An empty range
  within text fails but the empty string returns nil without throwing
  (`getObjectValue_empty_range`, `getObjectValue_empty_string*`).
  An empty range at the end of "123" throws, yields no number and
  keeps the range (3, 0) in `getObjectValue_range_at_end`.
  The repaired `getObjectValue_range_out_of_bounds` uses only valid ranges
  of "123". It gets 23 for (1, 2), throws with no number for (3, 0) and gets
  123 for (0, 3). Each range stays unchanged. See "Ended the process"
  for the earlier version.
  `generatesDecimalNumbers_default` is false. When true, decimal results
  include 0.1 and 12345678901234570000 for the longer fractional input
  (`generatesDecimalNumbers_true_parses`, `generatesDecimalNumbers_precision`).
  `getObjectValue_decimal_numbers` also gives an NSDecimalNumber with
  text "0.1". `generatesDecimalNumbers_nonfinite` gets nil for "NaN".
- In en_US decimal style, `generatesDecimalNumbers_integer_beyond_double_exact`
  reads "9007199254740993" as an NSDecimalNumber with that exact text.
  `generatesDecimalNumbers_integer_beyond_double_get_object_value` succeeds
  and reports the same text. With decimal generation off,
  `generatesDecimalNumbers_integer_beyond_double_off` gets the same digits
  from a number that is not an NSDecimalNumber.
- `allowsFloats_false_parses` rejects decimal points for full input.
  `allowsFloats_false_get_object_value` consumes just the integer prefix.
  `allowsFloats_false_exponent_and_grouping` accepts an integral exponent
  result and grouped integers. The minimum and maximum probes
  `*_equal_to_bound`, `*_with_multiplier`, `*_formatting_unaffected`
  and `*_get_object_value_error` show inclusive bounds after scaling,
  no effect on output and the same formatting error. Partial validation
  defaults off and leaves conversion unchanged
  (`isPartialStringValidationEnabled_default`, `isPartialStringValidationEnabled_conversion_unaffected`).
- `roundingMode_default_by_style` gives half-even throughout. The
  `roundingMode_<M>_*` probes exercise the directions in [RM].
  `roundingIncrement_default` and `roundingIncrement_set_nil` give zero.
  `roundingIncrement_negative` retains the negative value without rounding
  to that step. `roundingIncrement_with_rounding_mode` shows the mode
  selecting the adjacent multiple.
  In `roundingIncrement_nonfinite`, the getter reports NaN and infinities.
  Formatting 1.234 with two fraction digits returns nil for NaN and
  positive infinity, and 1.23 for negative infinity.
- The digit probes `*_above_maximum` and `*_below_minimum` move the
  opposite limit to the new one. The `*_negative` cases retain negative
  limits while formatting the samples as without the override. The two
  significant limits initially read -1 (`minimumSignificantDigits_default`,
  `maximumSignificantDigits_default`). Setting either enables significant
  digits (`usesSignificantDigits_set_by_limits`). Both zero limits become
  one, contrary to [sig] for the maximum (`minimumSignificantDigits_zero`,
  `maximumSignificantDigits_zero`). Also contrary to [sig], minimum
  integer padding survives in `usesSignificantDigits_ignores_fraction_digits`.
  `usesSignificantDigits_true_formats` shows six significant digits.
  Turning the flag off retains a minimum of five but writes 1.5
  without padding (`minimumSignificantDigits_without_uses_flag`).
  `integerDigits_beyond_int32` retains a maximum of Int32.max + 1,
  writes 1,234 and then writes 005 after a minimum of three is set.
  The repaired `fractionDigits_beyond_int32` reads back a maximum of
  100 and a minimum of two. `maximumFractionDigits_large` reads back
  340, writes "0.25" and gives three characters for 0.1. Neither
  golden establishes a fraction limit beyond Int32.
- `formattingContext_default` gives unknown. Sentence start, standalone
  and list item capitalize English words while mid-sentence leaves them
  lowercase (`formattingContext_spellOut_*`, `formattingContext_survives_style_change`).
  `formatWidth_default` gives -1. Zero and negative widths do not pad
  (`formatWidth_zero_after_set`, `formatWidth_negative`). Padding defaults
  to space before the prefix and takes the first character, counting a
  supplementary character once (`paddingPosition_default`,
  `paddingCharacter_default`, `paddingCharacter_multiple_characters`,
  `paddingCharacter_non_bmp`). `paddingPosition_<P>_*` shows padding
  on the selected side of an affix.
  A narrow width leaves "1,234,567" intact (`formatWidth_narrower_than_number`).
  `formatWidth_parse_padded` reads both `******42` and `42` as 42.
- `multiplier_default` gives nil, both `multiplier_percent_*` cases
  give 100, and nil restores that factor (`multiplier_set_nil`).
  An explicit factor replaces it (`multiplier_one_on_percent`).
  Zero formats to zero and fails to parse (`multiplier_zero`).
  `multiplier_fraction` writes integer 9 scaled by 0.5 as 4.
  `multiplier_nonfinite` reports NaN and infinities on readback. It
  formats integer 5 with NaN, positive infinity and negative infinity
  as "0", grouped Int64.max and grouped Int64.min respectively.
  The repaired `multiplier_nonfinite_parse` reads back positive infinity
  as infinite and NaN as NaN without any conversions. The target uses NSNumber's
  signed integer conversion on scaled signed integers. With a multiplier
  of 1e-300, `multiplier_scaled_parse_overflow` rejects "1000000000"
  and reads "1" as 9.999999999999999e+299.
- With positive infinity as multiplier in en_US decimal,
  `multiplier_infinite_double` prints "∞", "-∞", "NaN" and "∞" for
  2.5, -2.5, 0.0 and 1e300. The positive product lacks the plus sign
  seen for an infinite input in `string_from_infinities`.
  `multiplier_infinite_int64` writes grouped Int64.max for 7 and Int64.max,
  grouped Int64.min for -7 and "0" for zero. For UInt64 inputs 1 and 0,
  `multiplier_infinite_uint64_small` gives grouped Int64.max and "0".
  For UInt64.max, `multiplier_infinite_uint64_max` gives grouped Int128.max
  with positive infinity and grouped Int128.min with negative infinity.
- `init_default_configuration` gives 41 # placeholders and a final 0
  for both patterns. `positiveFormat_changes_digit_properties`,
  `positiveFormat_grouping_pattern` and `positiveFormat_two_subpatterns`
  show the pattern determining digit settings, grouping and negative
  affixes. Without a second pattern the positive one also reads back as
  negative (`positiveFormat_applies_to_negative_numbers`).
  `negativeFormat_custom_format` changes the affixes without changing
  positive precision. `positiveFormat_invalid_pattern` retains the input
  pattern while formatting as before. `positiveFormat_reflects_property_changes`
  quotes a literal plus in the generated pattern.
- With en_US percent style and only `negativeFormat` set to `(#,##0%)`,
  `negativeFormat_percent_format_only` writes "(25%)" for -0.25 and
  `negativeFormat_percent_positive_only` writes "25%" for 0.25.
  On fresh formatters `negativeFormat_percent_parse_negative_only` reads
  "(25%)" as -0.25 and `negativeFormat_percent_parse_positive_only` reads
  "25%" as 0.25.
- The `<Y>_default`, `<Y>_custom_format`, `<Y>_empty` and listed
  `*_set_nil` cases distinguish an explicit empty string from restoring
  locale and style defaults. The currency separators are independent of
  the ordinary ones (`decimalSeparator_currency_style`,
  `groupingSeparator_currency_style`), as are the infinity strings
  (`infinitySymbols_independent`). The seven `<A>_*` families start
  nil, distinguish empty from nil and leave plain text unchanged.
  `textAttributes_independent` and `textAttributes_survive_style_change`
  show independent storage across style changes.
- `usesGroupingSeparator_true_without_style` enables groups of three.
  `groupingSize_zero` suppresses grouping. `secondaryGroupingSize_set_formats`
  changes the groups left of the first, and `secondaryGroupingSize_zero_after_set`
  restores the primary size. `minimumGroupingDigits_default` gives one
  and `minimumGroupingDigits_locale_default_es_ES` gives two.
  With a minimum of two in en_US, `minimumGroupingDigits_set_formats`
  writes "1234" and "12,345". `minimumGroupingDigits_parse` accepts
  both "1,234" and "1234".
  `alwaysShowsDecimalSeparator_true_formats` and
  `alwaysShowsDecimalSeparator_scientific_style` include a separator
  even with no fractional part.
- `groupingSize_locale_default_en_IN_lakh` gives 3 then 2 and
  9,87,65,432.5. In `minimumGroupingDigits_locale_default_pl_PL_four`
  the minimum is two, 4321 is ungrouped and 54 321 uses U+00A0.
  `locale_set_get_de_CH_decimal` gives U+2019 between groups and
  a decimal point. `locale_change_updates_currency_en_GB_code`
  gives GBP, £ and £12.50. These use ICU's locale defaults.
  `infinitySymbols_independent_negative_set_only` retains +∞ for
  both the getter and output after changing the negative symbol.
- `copy_is_independent`, `copy_keeps_configuration` and `copy_keeps_locale`
  show separate objects retaining settings. `equal_copy` and
  `equal_same_configuration` show identity equality.
- `coding_round_trip` reads back a maximum of three fraction digits
  and formats 1234.5678 as "$1,234.568". `coding_round_trip_symbols`
  reads back de_DE and formats -1234567.5 as "(1_234_567,5)". Both
  archive and decode successfully. Both turn off the new reader's initial
  secure-coding setting before decoding, contrary to the general restriction
  in NSCoding.md D28. `coding_secure_coding_required` throws.

## Combined settings

### Locale and style changes

- In `combo_numberStyle_back_to_none_from_percent_fr_FR` the formatter
  switches from percent to none before its first conversion. It writes
  "12346" for 12345.678, reports grouping off and has a maximum of zero
  fraction digits. In `combo_numberStyle_digits_set_after_style` the
  formatter starts in en_US percent with a maximum of three fraction
  digits. After a switch to decimal the maximum reads three and 0.123456
  gives "0.123". Switching back to percent gives "12.346%".
  `combo_usesGroupingSeparator_style_change` disables grouping in decimal
  style. In currency style the flag still reads false and 7654321 gives
  "$7654321.00".
- With percent selected before the locale in
  `combo_locale_change_style_percent_es_ES`, 0.5 gives "50%" in en_US
  and "50 %" in es_ES with U+00A0. In fr_FR,
  `combo_number_from_fr_FR_percent_currency` reads 0.125 from "12,5 %"
  with U+00A0 and rejects the same input with U+202F. After a switch
  to currency it reads "9,99 €" as 9.99 and rejects "9,99".
- With scientific style selected first, `combo_locale_change_scientific_fr_FR`
  formats 0.0345 as "3.45E-2" in en_US and "3,45E-2" after assigning fr_FR.
  In `combo_decimalSeparator_set_percent_scientific` the formatter starts
  in en_US percent style, sets "~" as its decimal separator and then sets
  a minimum of one fraction digit. It writes "25~5%" for 0.255. After a
  switch to scientific, 12345 gives "1E4". That result has no separator
  and does not establish what the separator getter would return.
- In `combo_locale_set_before_style_de_CH_currency`, setting de_CH before
  currency gives CHF and "CHF 1’234.50" for 1234.5. Assigning the same
  locale again leaves that text unchanged. In ja_JP currency style,
  `combo_style_decimal_digit_defaults_ja_JP` reports integer limits
  1–2000000000, fraction limits 0–0 and grouping enabled with size three.
  `combo_style_currency_roundtrip_ja_JP` writes "¥4,321" and reads it as 4321.
- With `th_TH@numbers=thai`, `combo_string_from_thai_digits_percent` writes
  "๓๘%" for 0.375 and, after switching to currency, "฿๑,๒๓๔.๕๐" for 1234.5.
  In decimal style `combo_locale_thai_digits_parse` reads both "๒๓,๔๕๖"
  and "23,456" as 23456. With `ar_EG@numbers=arab`,
  `combo_locale_arabic_digits_percent` writes U+0663 U+0668 U+066A U+061C
  for 0.375, including the final Arabic letter mark.
- `combo_currencyCode_set_then_style_changed` sets SEK before selecting
  plural currency. In en_US, 2 gives "2.00 US dollars". Switching the
  same formatter to accounting gives "(SEK 3.50)" for -3.5.
- In `combo_percentSymbol_fr_FR_style_none`, the custom symbol "pct"
  gives "30 pct" for 0.3 in fr_FR percent style and still reads "pct"
  after switching to decimal. In `combo_minusSign_set_percent_currency`,
  setting "neg " in en_US percent style gives "neg 30%" for -0.3 and
  "neg $3.00" for -3 after switching to currency.
  `combo_zeroSymbol_percent_scientific` sets "none" before selecting a
  style and writes it for zero in percent and -0.0 in scientific.
- In `combo_formattingContext_spellOut_de_DE`, spelling out 21 gives
  "Ein­und­zwanzig" at the beginning of a sentence and "ein­und­zwanzig"
  in the middle, dynamic and standalone contexts. Both words contain
  U+00AD on each side of "und". In `combo_formattingContext_ordinal_decimal`,
  beginning-of-sentence context gives "1,234.5" in en_US decimal style
  and "3rd" for 3 after switching to ordinal.

### Precision, patterns and input types

- `combo_numberStyle_significant_flag_survives` enables significant
  digits with a maximum of two before switching to percent. The flag
  remains true and 0.12345 gives "12%". In decimal style,
  `combo_usesSignificantDigits_off_restores_fraction` writes 1234.5678
  as "1,200" with the same limit and "1,234.568" after disabling the flag.
  `combo_roundingIncrement_significant_digits` sets an increment of five
  after a maximum of three significant digits. The strings for 12, 13
  and 1234 are "10", "15" and "1,240".
  In de_DE currency, `combo_usesSignificantDigits_currency_min_max`
  enables significant digits, then sets a minimum of two and a maximum
  of four. The outputs for 5, 1234.5678 and 0.00123 are "5,0 €",
  "1.235 €" and "0,00123 €".
- With significant digits enabled in fr_FR percent style and no explicit
  limits, `combo_usesSignificantDigits_percent_fr_FR` writes "12,3456 %",
  "0,05 %" and "250 %" for 0.123456, 0.0005 and 2.5. In de_DE decimal
  style, `combo_significant_decimal_de_DE_grouping` enables significant
  digits, sets a maximum of four and disables grouping. It writes
  "1235000", "0,01235" and "-98,77" for 1234567, 0.0123456 and -98.7654.
- In `combo_positiveFormat_digits_then_set`, setting a minimum of four
  fraction digits before the pattern `0.#` leaves the minimum getter at
  four and the maximum at one. The text for 2.55 in fr_FR is "2,6".
  In `combo_positiveFormat_set_then_digits_changed`, changing the maximum
  to four and disabling grouping after assigning `#,##0.00` leaves that
  pattern visible but writes "1234.5679". In
  `combo_negativeFormat_set_then_digits_changed` a later minimum of
  three produces "<4.500>" without changing the negative pattern getter.
  In `combo_positiveFormat_locale_change_fr_FR` the pattern `#,##0.0`
  survives the change from en_US to fr_FR and 12345.67 gives "12 345,7".
  `combo_positiveFormat_indian_grouping_pattern` reports group sizes
  three and two with `#,##,##0.00` and prints "9,87,65,432.10".
  In `combo_positiveFormat_percent_currency_style` the style is currency
  throughout. Applying `#,##0.0 ¤¤` in ja_JP gives "1,234.6 JPY" for
  1234.56 and the currency code reads "JPY".
- In de_DE decimal style, `combo_plusSign_set_negative_format` sets the
  positive pattern `+#,##0.0` before changing the plus sign to "plus ".
  It writes "plus 12,2" for 12.25 and reads "plus 12,3" as 12.3.
  In de_DE currency, `combo_negativeFormat_brackets_currency_de_DE`
  sets only the negative pattern `(#,##0.00 ¤)`. It writes "(1.234,50 €)"
  for -1234.5 and reads that text back as -1234.5.
- `combo_string_from_decimal_number_currency` writes
  "$12,345,678,901,234,567,890.13" for the decimal input
  12345678901234567890.126, "-$0.00" for -0.005 and "$0.99" for 0.994.
  `combo_string_for_decimal_percent_currency` accepts Swift Decimal
  values for percent and currency, returning "12%" and "$1,234.50".
  `combo_notANumberSymbol_currency_percent` returns the custom NaN
  text alone in both styles.
  In `combo_infinitySymbols_percent_style`, the strings for positive
  and negative infinity are "+big" and "-big" after assigning those
  symbols in percent style. In `combo_string_from_decimal_number_percent_de_DE`,
  a maximum of twelve fraction digits gives "12,345678901234 %" for
  the decimal input 0.123456789012345. Both decimal arithmetic and a Double
  conversion followed by decimal rounding can produce this text.
- In en_US percent style with six fraction digits allowed,
  `decimalNumber_large_fraction_percent` and
  `decimalNumber_large_fraction_percent_negative` write
  "1,234,567,890,123,456,712.3456%" and
  "-1,234,567,890,123,456,712.3456%" for the directly constructed
  amounts ±12345678901234567.123456. With thirty fraction digits allowed,
  `decimalNumber_long_fraction_percent` writes "12.3456789012346%"
  for 0.1234567890123456789012345, rounding away digits of the exact
  decimal product. Swapping the fraction digit maxima,
  `decimalNumber_large_fraction_percent_max30` writes
  "1,234,567,890,123,460,000%" for the large positive amount and
  `decimalNumber_long_fraction_percent_max6` writes "12.345679%" for
  the long fraction. The maximum fraction digit setting thus changes
  whether the large amount retains its exact decimal digits. The shorter
  limit on the long fraction is consistent with either arithmetic path.
- `decimalNumber_large_fraction_percent_max15` writes
  "1,234,567,890,123,456,712.3456%" while
  `decimalNumber_large_fraction_percent_max16` writes
  "1,234,567,890,123,460,000%" for the same large amount. With a maximum
  of six fraction digits the 36-digit input 123456789012345678901234567890123456
  retains every digit in `decimalNumber_huge_integer_decimal` as
  "123,456,789,012,345,678,901,234,567,890,123,456" and in
  `decimalNumber_huge_integer_percent` as
  "12,345,678,901,234,567,890,123,456,789,012,345,600%".
  Apple's [swift-foundation-icu](https://github.com/swiftlang/swift-foundation-icu/tree/swift-6.4.3-RELEASE)
  precision adjustment identified in review (`number_mapper.cpp`,
  `adjustDoublePrecision`, and `number_fluent.cpp`,
  `LocalizedNumberFormatter::formatImpl`) accounts for these observations:
  when the maximum fraction digits exceed fifteen and no explicit
  significant-digit limits apply, ICU rounds the quantity to fifteen
  significant digits, even for decimal text. The target passes finite
  decimal products directly to ICU for decimal, percent and currency styles.
- With six fraction digits allowed in en_US,
  `decimalNumber_large_fraction_decimal_style` writes
  "12,345,678,901,234,567.123456" for 12345678901234567.123456.
  `decimalNumber_large_fraction_currency` and
  `decimalNumber_large_fraction_currencyAccounting` prefix the same
  digits with "$". For the negative amount the first uses "-$" and the
  second encloses the dollar amount in parentheses.
  `decimalNumber_large_fraction_currencyISOCode` uses "USD " and "-USD ".
  `decimalNumber_large_fraction_currencyPlural` writes
  "12,345,678,901,234,567.12 US dollars" and prefixes "-" for the negative.
  All four currency probes construct the negative amount by multiplying
  the positive decimal by -1 before calling `string(from:)`.
  In `decimalNumber_large_fraction_multiplier_currency` the ISO style
  with a factor of two gives "USD 24,691,357,802,469,134.246912".
- In `combo_string_from_integer_widths_currency` the de_DE currency
  strings for Int8.min and UInt16.max are "-128,00 €" and "65.535,00 €".
  The results for Int64.max and UInt64.max are "9.223.372.036.854.775.807,00 €"
  and "18.446.744.073.709.551.615,00 €". With a maximum of 15 fraction
  digits in en_US percent style, `combo_string_from_small_double_percent`
  writes "10%", "66.66666666666666%" and "0.0000001%" for the Double
  inputs 0.1, 2.0 / 3.0 and 1e-9.

### Copying and coding

- `combo_coding_round_trip_padding_currency` sets width twelve, then
  the padding character and its position. After decoding, the currency
  string for 42.5 is "$******42.50".
  In `combo_coding_round_trip_decimal_de_DE` the formatter gets a maximum
  of one fraction digit, half-down rounding and a positive prefix of "+".
  Decoding succeeds, the locale reads de_DE and 1234.25 gives "+1.234,2".
- In `combo_copy_changed_after_copy_symbols` a de_DE currency formatter
  has symbol E when copied. After changing the original's symbol to F
  and locale to en_US, it writes "F 1.50" for 1.5 and the copy writes
  "1,50 E". Both spaces are U+00A0. In `combo_copy_keeps_padding_scientific`
  the copy reports width twelve and writes "1,23456789E4" in fr_FR.
  That text already fills the width, so it does not test the pad character.

### Digit limits and rounding order

- `combo_integer_digits_order_grouping` sets a maximum of two integer
  digits and then a minimum of five. Both limits read five and 123456.5
  gives "23 456,5" in fr_FR. In `combo_integer_digits_max_below_min_currency`
  a minimum of four followed by a maximum of two leaves both at two and
  987.65 gives "$87.65". In `combo_numberStyle_reset_after_max_integer`
  the maximum of two survives a switch from decimal to currency, where
  12345.678 gives "$45.68". In `combo_integer_digits_max_percent_parse`
  a maximum of one makes 3.45 print as "5%" but "345%" still parses as 3.45.
- `combo_fraction_digits_order_currency` changes the maximum to zero,
  then the minimum to three. Both limits read zero after the first
  assignment and three after the second, and 5.5 gives "$5.500".
  With percent style in de_DE, `combo_fraction_digits_max_below_min_percent`
  sets a minimum of four followed by a maximum of two. Both read two
  and 0.123456 gives "12,35 %". In `combo_fraction_digits_scientific`
  both limits read three after a maximum of one and a minimum of
  three, and 31415.9 gives "3.14E4".
- `combo_significant_order_percent` sets a maximum of three significant
  digits and then a minimum of five. Both read five and 0.123456 gives
  "12.346%". In currency style `combo_significant_max_below_min_currency`
  sets a minimum of six followed by a maximum of two. Both read two
  and 1234.5678 gives "$1,200".
- In `combo_roundingMode_style_change_keeps` the floor mode set in
  decimal style remains selected in currency style and 1.999 gives "$1.99".
  `combo_roundingIncrement_before_mode_order` sets ceiling, then a maximum
  of one fraction digit, then an increment of 0.5. In de_DE the results
  for 1.01, 1.51 and -1.01 are "1,5", "2" and "-1".
  In `combo_roundingIncrement_quarter_half_even` the order is a maximum
  of two fraction digits, an increment of 0.25 and half-even rounding.
  The ties 0.125 and 0.375 give "0" and "0.5" in en_US decimal style.
  In `combo_significant_scientific_mode` the formatter enables significant
  digits, sets a maximum of two and then rounds away from zero. The
  en_US scientific strings for 12345 and 0.00123 are "1.3E4" and "1.3E-3".
- In `combo_roundingMode_set_before_digits`, half-down is set before
  selecting decimal style and still reads back afterward. There is no
  explicit digit limit. The strings "2.675", "2.665" and "1.005" retain
  all three fraction digits. In `combo_roundingMode_significant_floor`
  the formatter enables significant digits and sets a maximum of two
  before selecting floor. The results for 1.99, -1.99 and 199 are
  "1.9", "-2" and "190".
- `combo_roundingMode_halfEven_integers_currency` sets a maximum of zero
  fraction digits before half-even in en_US currency. For -0.5, -1.5
  and -2.5 it gives "-$0", "-$2" and "-$2". The corresponding positive
  ties give "$0", "$2" and "$2". The results for 2.01 and -2.01 are
  "$2" and "-$2". With the default fraction
  limits in fr_FR percent, `combo_roundingMode_halfEven_percent_fr_FR`
  gives "12 %", "14 %" and "-12 %" for 0.125, 0.135 and -0.125.
  The results for 0.5, 0.0049 and -0.0051 are "50 %", "0 %" and "-1 %".
  In fr_FR currency, `combo_roundingIncrement_currency_fr_FR` sets only
  the increment to 0.05. It writes "1,00 €", "1,05 €", "1,00 €" and
  "8,00 €" for 1.02, 1.03, 1.025 and 7.99.

### Grouping and padding

- `combo_secondaryGroupingSize_before_primary` sets the secondary size
  to two and then the primary to one. They read back unchanged and
  9876543 gives "98.76.54.3" in de_DE. With the position and character
  set before the width, `combo_padding_position_before_width` writes
  "12.5___ kg". With width ten set before the character,
  `combo_formatWidth_width_before_character` writes "~~~~~~12,5" in fr_FR.
- `combo_locale_set_get_en_IN_currency` writes "₹1,23,45,678.50" for
  12345678.5 and reads that value back. In hi_IN decimal style,
  `combo_secondaryGroupingSize_hi_IN_set` sets the secondary size to
  three, reads three for both sizes and writes "123,456,789".
  In de_DE with no style selected, enabling grouping gives a size of
  three and "1.234.568" for 1234567.891
  (`combo_usesGroupingSeparator_true_none_de_DE`).
- In en_US currency, `combo_groupingSize_set_currency_secondary` sets
  the primary size to two and then the secondary to four. It writes
  "$123,4567,89.50" for 123456789.5. Setting only the secondary size to
  two in `combo_secondaryGroupingSize_en_US_currency` gives "$98,76,54,321.50"
  and parses that text as 987654321.5. In de_DE percent,
  `combo_usesGroupingSeparator_false_percent_de_DE` writes "12345 %"
  for 123.45 with grouping disabled and "12.345 %" after reenabling it.
- The four `combo_padding_*_percent_affixes` probes set the affixes,
  pad character, width and position in that order in fr_FR. For 0.5
  and -0.5 each inserts nine asterisks at the requested position.
  With padding before the suffix the results are "[50********* %" and
  "(-50*********)". The U+00A0 belongs to the positive suffix.

### Symbols, affixes and parsing

- In de_DE currency, `combo_currencyCode_chf_de_DE` sets the code to CHF.
  Both symbol getters read "CHF" and 1234.56 gives "1.234,56 CHF".
  In de_DE ISO currency, `combo_currencyGroupingSeparator_set_de_DE_isocode`
  sets the currency grouping separator to "_" and writes "1_234_567,50 EUR".
  In fr_FR currency, `combo_currencyDecimalSeparator_set_fr_FR_parse`
  sets the currency decimal separator to ".", writes "1 234.50 €" for
  1234.5 and reads "5.25 €" as 5.25.
- `combo_currencyCode_bhd_fr_FR_digits` reads three for both fraction
  limits in ISO currency style with code BHD and writes "3,500 BHD".
  In de_DE ISO currency, `combo_internationalCurrencySymbol_set_de_DE`
  sets the international symbol to NOK. The formatter writes
  "-1.234,50 NOK" for -1234.5 and still reports EUR as its currency code.
  `combo_currencySymbol_set_parse_en_US` replaces the currency symbol
  with "Rs". It writes "-Rs 12.50" for -12.5 and reads "Rs12.50" as
  12.5 while rejecting "$12.50".
- In en_US percent, `combo_percentSymbol_set_parse` changes the symbol
  to "pc". It writes "82pc" for 0.82 and accepts both "82pc" and "82%"
  as 0.82. In `combo_groupingSeparator_set_percent_style`, setting the
  grouping separator to "." and then the decimal separator to "," gives
  "12.346%" for 123.456 and reads "1.500%" as 15.
- In `combo_zeroSymbol_currency_de_DE_parse`, zero gives "gratis" and
  "gratis" parses as zero, while 0.001 gives "0,00 €". In en_US decimal
  style, `combo_notANumberSymbol_parse` sets the NaN symbol to "n.a." and
  rejects both "n.a." and "NaN".
- `combo_negativeAffixes_parse_both` sets the negative prefix to "<" and
  suffix to ">" in en_US decimal. It writes and reads "<12.5>" for -12.5
  and still reads "12.5" as positive. In fr_FR currency,
  `combo_negativeSuffix_currency_fr_FR` replaces only the negative suffix.
  The results for -45.5 and 45.5 are "-45,50 DEBIT" and "45,50 €".
- `combo_multiplier_per_mille_parse` reads a multiplier of 1000 after
  applying `#0.#‰` to decimal style. It writes "123.4‰" for 0.1234
  and reads "250‰" as 0.25. `combo_perMillSymbol_set_parse_de_DE`
  sets "pm" after the pattern `#0‰` and round trips 0.25 as "250pm".
  In percent style `combo_positiveAffixes_percent_and_parse` replaces
  both positive affixes and round trips 0.4 as "+40 pct".
- In `combo_multiplier_currency_de_DE` a factor of 1000 gives "1.500,00 €"
  for 1.5 and reads "2.000,00 €" as 2. In en_US decimal,
  `combo_multiplier_set_parse_decimal_negative` sets a factor of four,
  writes "-9" for -2.25 and reads "-10" as -2.5.
- In de_DE currency, `combo_allowsFloats_false_currency_de_DE` disables
  floats and reads "12 €" as 12 but rejects "12,5 €". In fr_FR currency,
  `combo_generatesDecimalNumbers_currency_fr_FR` enables decimal generation
  and reads "1 234,56 €" as an NSDecimalNumber with text "1234.56".
- In `combo_maximum_set_percent_multiplier_unusual` a multiplier of ten
  and a maximum of eight in percent style give "5%" for 0.5, read "70%"
  as seven and reject "90%". With floats disabled and the usual percent
  scale, `combo_allowsFloats_false_percent_parse` rejects "5%", "2.5%"
  and "3E1%" but reads "2,000%" as 20. With decimal generation enabled,
  `combo_generatesDecimalNumbers_percent_negative` returns an NSDecimalNumber
  with text "-0.125" for "-12.5%". In de_DE decimal style,
  `combo_generatesDecimalNumbers_large_fraction_de_DE` reads
  "1.234.567.890.123.456.789,125" as an NSDecimalNumber with text
  "1234567890123457000".
- In en_US decimal, `combo_minimum_maximum_both_set_parse` sets the
  minimum to zero and the maximum to nine. It accepts 0, 5 and 9 and
  rejects -1 and 10. With a maximum of 50 in en_US currency,
  `combo_maximum_set_parse_currency` accepts "$49.99" and "$50.00" and
  rejects "$50.01". With a minimum of 1.5 in fr_FR decimal,
  `combo_minimum_set_parse_fr_FR` accepts "1,5" and "1,6" and rejects "1,4".
- In en_US decimal style, `combo_usesGroupingSeparator_false_parse_decimal`
  disables grouping, writes and reads "1234567.5" and rejects "1,234,567.5".
  In `combo_isLenient_currency_symbol_missing` lenient en_US currency
  parsing accepts "15.5", "15.5$" and "$ 15.5" as 15.5. Turning leniency
  off rejects all three. In `combo_isLenient_percent_de_DE` the lenient
  parser reads "40", "40 %" and "40 %" as 0.4. After disabling leniency
  only the last form, with U+00A0, succeeds.
- `combo_getObjectValue_subrange_middle_percent` reads 0.4 from "was 40% off"
  and leaves the supplied range (4, 3) unchanged. In
  `combo_getObjectValue_partial_match_currency` the range (0, 12) on
  "$30.25 or less" becomes (0, 6) and the value is 30.25. In
  `combo_getObjectValue_fr_FR_decimal_tail` the range (1, 6) on "=12,75 kg"
  becomes (1, 5) and the value is 12.75.
  In `combo_getObjectValue_error_details_word`, parsing "free" as en_US
  currency throws error 2048 in NSCocoaErrorDomain and leaves (0, 4)
  unchanged.

## Core Foundation scaling and decimal parsing

The target uses Apple's open-source
[CFNumberFormatter.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/8ddfb630bbb581f71fba5960a821dbbd9215a70e/Sources/CoreFoundation/CFNumberFormatter.c)
for details beyond the observations above.

- `CFNumberFormatterCreate` and `CFNumberFormatterSetFormat` take the
  multiplier out of ICU after selecting the pattern. An explicit setting
  takes precedence. `CFNumberFormatterCreateStringWithValue` skips arithmetic
  for a factor of one and converts a scaled Float back to Float before
  formatting. Its `GET_MULTIPLIER` compares the signed fractional part with
  Float epsilon. This rounds negative fractional factors down on output.
  Parsing uses the original factor.
- `CFNumberFormatterGetValueFromString` reads up to 1024 UTF-16 units
  through ICU's decimal parser. `CFNumberFormatterCreateNumberFromString`
  first asks ICU to parse integers only. With floats allowed, an incomplete
  integer parse (including one stopped at a decimal point) or an inexact
  quotient causes a new floating-point parse. A multiplier requires a
  dividend at least as large in magnitude and a factor of magnitude at
  least one for the integer path. Even for a fractional factor, the
  divisibility test preserves integer precision beyond Double's range
  of exact integers. A floating result is allowed only with `allowsFloats`.
  A conversion range error in the decimal input fails the parse.
- With a multiplier of 1.5 and floats disabled,
  `multiplier_fraction_allowsFloats_false` reads "9007199254740993"
  as 6004799503160662 and "6" as 4, rejecting "0" and "7".
  In `multiplier_int64_min_negative_one`, dividing Int64.min by −1
  gives the text of Int64.min and its negative Double value with either
  setting of `allowsFloats`. The target uses the wrapped signed quotient
  for exact division.
- Lenient parsing normalizes whitespace and removes it around punctuation,
  retaining a space between letters or between decimal digits. The zero
  symbol undergoes the same normalization as the input. A consumed
  range includes removed spaces up to the last matched character.
- The format and property accessors exclude plural currencies, ordinal
  numbers and spelling from pattern and symbol configuration. Context
  and leniency still apply. This agrees with `currencyCode_plural_style`
  and the digit defaults recorded for those three styles.

## Not probed on the target

The following questions come from comparing the target with Apple's
[swift-corelibs-foundation NumberFormatter.swift](https://github.com/swiftlang/swift-corelibs-foundation/blob/8ddfb630bbb581f71fba5960a821dbbd9215a70e/Sources/Foundation/NumberFormatter.swift),
especially `State.formatter()`, `_setFormatterAttributes` and the digit
setters. That implementation installs a custom pattern last. The target
uses the order observed above for digits and applies explicit symbols,
affixes, rounding and width after the pattern. These are open questions
for the simulator. Unless stated otherwise use en_US and record getters,
formatted text and a parse of that text.

- With decimal style and a fraction minimum of one and maximum of five,
  does 4.123456 keep five places in both assignment orders? Repeat after
  switching to percent. With just a minimum of four significant digits,
  what maximum reads back and how does 123.456789 round before and after
  turning significant digits off and back on?
- In currency, accounting and ISO styles, what happens to the fraction
  limits and symbols when assigning JPY, a custom currency symbol and
  an international symbol in opposite orders? Try 12.75 and repeat
  after switching locale to fr_FR. Do explicit fraction limits set
  before the code survive the switch?
- For a negative pattern alone, does the positive side keep its currency
  and precision if a prefix and maximum fraction count precede the
  pattern? Try both signs of 1234.5678 and reverse the assignments.
  With both patterns present, does replacing the positive one keep
  the negative affixes?
- Does a percent style keep its factor when the pattern has no percent
  sign or has a per mille sign? Set distinct percent and per mille symbols
  together. Compare 0.375 with an explicit multiplier of ten set before
  and after the pattern and then cleared.
- Does a pattern with an embedded width and pad character keep them
  when width, position and character are set before it? Repeat in
  reverse order, then set width to zero. With a positive pattern
  containing a literal prefix, also compare an explicit prefix and a
  rounding increment of 0.25 on either side of the pattern for 3.37.
- In en_IN does an explicit primary grouping size preserve the locale's
  secondary size after changing styles? Compare 12345678 in decimal
  and currency with grouping disabled and reenabled.
- With percent and per mille symbols set to different strings, does
  clearing just the per mille symbol restore the locale's symbol in a
  per mille pattern? In fr_FR currency, clear a custom currency grouping
  separator while retaining a custom decimal grouping separator. Which
  one formats and parses 12345.5 after a switch to decimal and back?
  In percent style, does clearing an explicit positive suffix restore
  the percent suffix when a custom percent symbol is still set?
- In de_DE, does setting beginning-of-sentence context before switching
  from decimal to spell-out capitalize 21 as it does when set after
  the switch? Compare the same text after copying and after changing
  the context on the original. Does either form parse in both contexts?
- With a custom negative prefix and both infinity strings set, how
  does currency style write and parse each infinity? For a partial
  parse, compare `number(from:)` and `getObjectValue` on "25% tail"
  with percent style, bounds, decimal generation and integer-only
  parsing enabled in turn.
- Do the four en_US currency styles above give the same negative text
  for `NSDecimalNumber(string: "-12345678901234567.123456")` with a
  maximum of six fraction digits? Compare the two constructions on the
  same formatter, recording each amount's `stringValue` before formatting.
  The target's Formatters unit program checks the direct string
  construction for each style.
- Try an ISO currency multiplier of 0.5 and a product outside Decimal's
  range, such as 1e100 times 1e100.
- To test the scope of pattern precedence, set grouping size, significant
  digits and a minimum integer count before a positive pattern, then
  repeat in reverse order and after clearing the pattern. The target
  applies digit and grouping overrides in order relative to that pattern.
  Repeat after copying and after an archive round trip.

- Does setting `numberStyle` by key with an NSNumber after formatting
  reset the percent multiplier just as direct assignment does? Try
  percent, then raw 99, then percent again with 0.75 in en_US, reading
  the raw style and formatting after each change. The target uses the
  same setter in both cases. For the inherited API, compare an object
  with both `setCount:` and `_setCount:` to one with only the latter,
  and try 257 for an unsigned byte and NaN for a double. The target
  uses the corresponding NSNumber conversions (NSNumber.md).
- Does raw style 7 format 3661 as a duration without a preceding
  style change, and can it parse the result? Compare en_US and fr_FR
  with and without an explicit multiplier and pattern. The target
  treats duration like the other rule-based styles. After switching
  back to decimal it uses the decimal pattern. For an unrecognized
  raw value such as UInt.max it keeps the full value and falls back to
  decimal formatting. Try each transition with 1234.5 in en_US.

- To check reentrancy, replace or clear a text attribute whose last
  reference is held by the formatter. Have its deinitializer read the
  same property and set `nilSymbol`. The target makes the new dictionary
  or nil visible and unlocks before releasing the old dictionary.
- For a maximum fraction limit of Int32.max + 1, the target keeps
  the value and omits the override when configuring ICU. A readback
  immediately after assignment would test retention. With positive infinity
  or NaN as multiplier the target divides a parsed "5" by that factor and
  accepts only finite results. See the original timeouts below.
- A negative length alone, such as (1, -1) on "123", was never reached.
  The target applies the same range precondition as for a negative location.
- For UInt64.max with factors 0.5, 3, 1e100 and NaN, does the product
  retain all digits? Following the signed path, the target multiplies
  in Double, truncates into the wider signed type, saturates on overflow
  and converts NaN to zero. For a Double input of 2.5, try infinity and
  NaN as multipliers with a custom prefix, infinity and NaN symbols.
  The target formats the product with ICU, clearing the sign of NaN.
- The coding probes check local round trips only. To check interoperability,
  decode a simulator archive of a configured formatter on the target and
  decode a target archive on the simulator. The target uses local keys
  with NSKeyedArchiver, encoding the locale, explicit overrides and text
  attributes. Changing the locale after decoding would test whether
  defaults such as the decimal separator still follow the locale.
  For a root adopting only `NSCoding`, the archiver rejects a secure request
  with Cocoa error 4866 (`Foundation/NSCoding/o9_plain_node_secure`).
  `coding_secure_coding_required` records only that the call threw.

## Ended the process

In oracle request 001797112611925-c9def8c5 the original
`getObjectValue_range_out_of_bounds` ended on an uncaught
`NSInvalidArgumentException` for range (2, 5) of "123" in en_US decimal
style. No Swift error was caught and the calls with (5, 0) and (0, 9)
were never reached.

In a later oracle request the probe `getObjectValue_negative_range_component`
ended on an uncaught `NSInvalidArgumentException` (`characterAtIndex:` with
index 18446744073709551615, string length 3) inside `getObjectValue`. Its
first call used range (-1, 2) of "123" in en_US decimal style. No later
call ran. The probe was discarded and has no golden.

The target requires a nonnegative location and length with the whole
range inside the string's UTF-16 bounds. A violation terminates the
process. An empty range at the end is within bounds
(`getObjectValue_range_at_end`).

## Oracle runs that gave no value

The discarded `combo_negativeFormat_percent_parse` crashed without a
golden. It set a negative pattern in en_US percent style, formatted a
negative fraction and requested two parses with different signs. The
discard record does not identify which operation failed. The four
`negativeFormat_percent_*` observations above cover the operations
individually. They leave open what happens when the same formatter
parses both signs after formatting a negative value.

Request 001797112611925-c9def8c5 timed out after ten seconds on each of the following
original probes (en_US decimal). No step returned a recorded value.
The answers above refer to the repaired probes under the same ids.

- `fractionDigits_beyond_int32` set the maximum fraction count to
  Int32.max + 1, read it back, formatted 1.5 and set and read a minimum
  of two. The run did not identify which step timed out.
- `multiplier_nonfinite_parse` set the multiplier to positive infinity
  and parsed "5", then repeated with NaN. The run did not identify
  which call timed out.

## Decimal number arithmetic extension

The fuzzer requires the reference-type methods themselves. The four API
entries and compile probes use these public method names:
[adding(_:)](https://developer.apple.com/documentation/foundation/nsdecimalnumber/adding(_:)),
[subtracting(_:)](https://developer.apple.com/documentation/foundation/nsdecimalnumber/subtracting(_:)),
[multiplying(by:)](https://developer.apple.com/documentation/foundation/nsdecimalnumber/multiplying(by:)),
and [dividing(by:)](https://developer.apple.com/documentation/foundation/nsdecimalnumber/dividing(by:)).
Oracle request 001797636646892-7db36dda compiled all four declarations.
The earlier currency probes already exercise multiplication as input preparation.

### Unspecified: confirm with a probe

- For each method, the Cartesian product of the fuzzer's generated left
  operands (-7.25, 0, 15.5, 123456.125) and right operands (0.5, 2, -4, 8)
  distinguishes sign, scale and rounding behavior. Record result stringValue
  and decimalValue.description and both operands' values before and after
  the call. Construct exact operands using the mantissa initializer to avoid
  locale-dependent parsing. Answer: each of the 16 pairs returned both
  exact result representations and preserved both operands. The four public
  probes `decimalnumber_adding_generated_operands`,
  `decimalnumber_subtracting_generated_operands`,
  `decimalnumber_multiplying_generated_operands`, and
  `decimalnumber_dividing_generated_operands` record the results.
- The `decimalnumber_*_same_operand` probes pass the receiver itself as the
  argument. Zero as the argument is covered for addition, subtraction and
  multiplication. Division of 1 by 3 tests whether precision loss returns a
  rounded result or ends the process. Answer: 1.25 operated on itself returns
  2.5, 0, 1.5625 and 1 respectively, as recorded in the four
  `decimalnumber_*_same_operand` probes. For the zero argument the three
  `decimalnumber_*_zero_operand` probes record 1, 1 and 0 respectively.
  `decimalnumber_dividing_thirds` returns 38 fractional digits of 3.
  These calls preserve their operands.
- Each method was tried separately with notANumber as receiver and as
  argument. Division by zero and multiplication of 1e127 by itself were
  also tried separately. Answer: NaN, zero divisor and overflowing
  multiplication end the process, as detailed under "Ended the process".
  The exponent-underflow multiplication instead wraps, as recorded by
  `decimalnumber_product_underflow`.

### Oracle observations

Source: oracle requests 001797636646892-7db36dda and
001797636924880-186ec9cd and the public goldens of this extension.

- All 16 generated pairs for each method returned, preserving both
  operands' stringValue and decimalValue.description.
- Division of one by three returns
  `0.33333333333333333333333333333333333333` in both result representations
  without changing either operand (`decimalnumber_dividing_thirds`).
- Multiplication of 1e-128 by 0.1 returns 1e127 in both representations,
  preserving the inputs (`decimalnumber_product_underflow`).
  Multiplication by one instead returns 1e-128
  (`decimalnumber_product_small_neighbor`).
- The preparation probes returned the operand representations, including
  NaN as "NaN" in both representations. Each finite NaN neighbor
  returned with inputs one and two unchanged. Their sums were 3,
  differences -1 and 1, products 2, and quotients 0.5 and 2.

### Ended the process

Source: the same oracle requests. The default arithmetic behavior was
left at the process's standing settings throughout.

- Each of adding(_:), subtracting(_:), multiplying(by:) and dividing(by:)
  on an NSDecimalNumber receiver of notANumber with argument 2, and on
  an NSDecimalNumber receiver of 2 with argument notANumber, ended the
  process with NSDecimalNumberOverflowException. Precondition for these
  calls under the default behavior: both operands must be finite numbers.
  The eight `decimalnumber_*_nan_receiver` and
  `decimalnumber_*_nan_argument` probes were discarded. The replacement
  `decimalnumber_nan_operands_prepared` records both sets of operands one
  step before the call; `decimalnumber_*_finite_nan_neighbor` calls each
  method with 1 and 2 in both directions.
- dividing(by:) on an NSDecimalNumber receiver of 1 with a zero argument
  ended the process with NSDecimalNumberDivideByZeroException.
  Precondition: the divisor must be nonzero. The discarded
  `decimalnumber_division_by_zero` is bounded by
  `decimalnumber_zero_divisor_prepared` and
  `decimalnumber_division_nonzero_neighbor` (divisor 1).
- multiplying(by:) on an NSDecimalNumber receiver constructed from
  mantissa 1 and exponent 127 with an identically constructed argument
  ended the process with NSDecimalNumberOverflowException.
  The discarded `decimalnumber_product_overflow` is bounded by
  `decimalnumber_overflow_operands_prepared`, the existing
  `decimalnumber_product_large_neighbor` (argument 1).
- The follow-up request 001797636924880-186ec9cd also ended the process
  with NSDecimalNumberOverflowException for multiplying(by:) on an
  NSDecimalNumber receiver with mantissa 1 and exponent 127, with an
  NSDecimalNumber argument of mantissa 1 and exponent 38. The mathematical
  product 1e165 lies within the magnitude of Decimal.greatestFiniteMagnitude
  recorded by Foundation/Decimal/constants_magnitudes. Magnitude alone
  therefore gives an insufficient precondition. The fuzzer's bounded
  literals keep operand and product exponents far from these extremes.
  These observations give no exact general overflow precondition.
  The discarded `decimalnumber_product_largest_power_neighbor`
  is bounded by `decimalnumber_product_exponent_sum_prepared` (identical
  operands, stopping before the call),
  `decimalnumber_product_exponent_sum_127` (1e126 times 10), and
  `decimalnumber_product_exponent_127_double` (1e127 times 2).
- Oracle request 001797637672458-8a9d2e09 ended the process with
  NSDecimalNumberUnderflowException for dividing(by:) on NSDecimalNumber
  receivers of mantissa 1 and exponents -100 and -91, with an
  NSDecimalNumber argument of 1. Division of 1e-90 by 1 returned
  normally. For powers of ten divided by one, the observed boundary is
  between exponents -91 and -90. Keeping operands in the fuzzer's
  ordinary bounded literal domain avoids these cases. No general
  underflow precondition for arbitrary operands is established.
  The discarded `decimalnumber_dividing_tiny_exponent_minus_100` and
  `decimalnumber_dividing_tiny_exponent_minus_91` are bounded by the
  returning `decimalnumber_dividing_tiny_exponent_minus_90`,
  `decimalnumber_dividing_exponent_minus_100_prepared` and
  `decimalnumber_dividing_exponent_minus_91_prepared` (record the exact
  operands before the calls), and the corresponding `_rescaled`
  probes which retain each receiver but use divisors 1e-10 and 0.1
  respectively, giving a mathematical quotient of 1e-90.

The three exponent boundary goldens now record the prepared operands
(1e127 and 1e38) in `decimalnumber_product_exponent_sum_prepared`,
a result of 1e127 for 1e126 times 10 in
`decimalnumber_product_exponent_sum_127`, and 2e127 for 1e127 times 2 in
`decimalnumber_product_exponent_127_double`. Both returning calls preserve
their operands.

The probes leave the default arithmetic behavior untouched. The fuzzer
currently restricts decimal input to bounded base-ten literals and excludes
a zero divisor. NaN and the extreme exponent cases are outside that input
domain. The observed precision-loss case returns normally. The
multiplication exponent-underflow case wraps and returns, while division
can stop on an underflow error. Both kinds of extreme-exponent inputs
are outside the bounded generator domain. The holdout repeats signed
fractional arithmetic, same-object arithmetic, and inexact division with
other inputs, all covered in public probes.

### Implementation

Nashi uses the NSDecimal routines backed by Apple's official Swift Foundation
Decimal arithmetic, identified in [Decimal](Decimal.md). Its multiplication
checks the fitted exponent against the upper signed-byte limit and truncates
the lower exponent to a signed byte. This rule agrees with the public exponent
boundary and underflow observations above. Decimal arithmetic errors are handled
at the reference-type boundary. The returned value is a new NSDecimalNumber
holding the resulting Decimal, preserving its full precision. Loss of precision
returns the computed result. Overflow and division by zero stop the process as
observed above. The NaN preparation probe establishes "NaN" as the string and
decimal representation of notANumber.

The vendored Swift Foundation `Decimal+Math.swift` division routine checks
the intermediate exponent before compacting the quotient and reports
underflow below the signed-byte minimum. Nashi stops on this status, matching
the direct division observations in "Ended the process". Its normalization
routine reduces the finer-scale mantissa by integer division when the
coarser-scale mantissa cannot be expanded sufficiently. This discards the
fractional increment in the four halfway addition cases regardless of the
rounding-mode argument. Nashi passes plain rounding to the shared routines,
as the vendored Decimal operators do. The halfway probes agree with that
normalization rule without establishing the rounding mode in other stages
of the calculation.

### Rounding and division boundary observations

Source: oracle request 001797637672458-8a9d2e09.

- The rounding mode used by the default reference-type arithmetic when
  discarded digits distinguish modes. The four
  `decimalnumber_adding_half_*` probes add 0.5 to
  99999999999999999999999999999999999999 and its even predecessor, and
  add -0.5 to their negative counterparts. The even coefficient
  distinguishes ties-to-even from ties-away-from-zero, while the two
  signs distinguish directed rounding. Each records the two result
  representations and operand preservation under the standing default
  arithmetic behavior. The 38-digit coefficients are parsed as Decimal
  with the POSIX locale and bridged to NSDecimalNumber. In all four
  goldens, the result in both representations equals the original
  receiver, preserving both operands. The halfway increment is lost
  even for the odd coefficient and for both signs. These cases establish
  the treatment of the increment at these magnitudes; they do not by
  themselves establish the general rounding mode for other coefficients
  or discarded fractions.
- Dividing 1e-90 by 1 returns 1e-90 in both representations and preserves
  both operands. The two smaller receiver cases ended the process, as
  recorded above. The public goldens
  `decimalnumber_dividing_exponent_minus_100_prepared` and
  `decimalnumber_dividing_exponent_minus_91_prepared` confirm the exact
  receivers 1e-100 and 1e-91 and the argument 1 in both representations.
  `decimalnumber_dividing_exponent_minus_100_rescaled` (argument 1e-10)
  and `decimalnumber_dividing_exponent_minus_91_rescaled` (argument 0.1)
  each return 1e-90 in both representations and preserve both operands.
  The underflow boundary thus depends on the calculation with both
  operands, rather than on the receiver exponent alone.

These cases are outside the fuzzer's generated operand domain.
