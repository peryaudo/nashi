<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Decimal

Spec memo for the area `Foundation/Decimal` (PROMPT.md §7.6 step 2). It covers the value type
`Decimal` (the imported C structure `NSDecimal`), the C functions and constants of NSDecimal
that operate on it, the two enumerations of `NSDecimalNumber` those functions take and return,
and the bridge from `Decimal` to `NSDecimalNumber`. Everything below is a summary in our own
words; pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

## Sources

| Tag | Source (fetched 2026-12-13) |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/decimal |
| D-init0 | https://developer.apple.com/documentation/foundation/decimal/init() |
| D-int | the integer initializer pages under D-type: `init(_:)-2tcho` (Int), `-4gk29` (Int8), `-5aznh` (Int16), `-7dmlc` (Int32), `-7a033` (Int64), `-2lxxy` (UInt), `-4gbgq` (UInt8), `-9lio1` (UInt16), `-9okou` (UInt32), `-43cx6` (UInt64), and `init(integerliteral:)` |
| D-exactly | https://developer.apple.com/documentation/foundation/decimal/init(exactly:) |
| D-double | https://developer.apple.com/documentation/foundation/decimal/init(_:)-6wgru , https://developer.apple.com/documentation/foundation/decimal/init(floatliteral:) |
| D-string | https://developer.apple.com/documentation/foundation/decimal/init(string:locale:) |
| D-sign | https://developer.apple.com/documentation/foundation/decimal/init(sign:exponent:significand:) , https://developer.apple.com/documentation/foundation/decimal/init(signof:magnitudeof:) |
| D-props | the property pages under D-type: `sign`, `exponent`, `significand`, `magnitude`, `floatingpointclass`, `iscanonical`, `isfinite`, `isinfinite`, `isnan`, `isnormal`, `issignminus`, `issignaling`, `issignalingnan`, `issubnormal`, `iszero`, `nextdown`, `nextup`, `ulp` |
| D-consts | `greatestfinitemagnitude`, `leastfinitemagnitude`, `leastnonzeromagnitude`, `leastnormalmagnitude`, `pi`, `nan`, `quietnan`, `radix` under D-type |
| D-compare | `isequal(to:)`, `isless(than:)`, `islessthanorequalto(_:)`, `istotallyordered(beloworequalto:)`, `distance(to:)`, `advanced(by:)`, `negate()` under D-type |
| D-ops | https://developer.apple.com/documentation/foundation/decimal/+(_:_:) and the pages of `+=`, `-`, `-=`, `*`, `*=`, `/` (`_(_:_:)`), `/=` (`_=(_:_:)`) beside it; the collection pages `additivearithmetic-implementations`, `numeric-implementations`, `signednumeric-implementations`, `strideable-implementations`, `expressiblebyfloatliteral-implementations`, `expressiblebyintegerliteral-implementations` |
| D-alias | https://developer.apple.com/documentation/foundation/decimal/roundingmode , https://developer.apple.com/documentation/foundation/decimal/calculationerror |
| D-rm | https://developer.apple.com/documentation/foundation/nsdecimalnumber/roundingmode and its case pages `plain`, `down`, `up`, `bankers`, `init(rawvalue:)` |
| D-ce | https://developer.apple.com/documentation/foundation/nsdecimalnumber/calculationerror and its case pages `noerror`, `lossofprecision`, `overflow`, `underflow`, `dividebyzero`, `init(rawvalue:)` |
| D-fn | https://developer.apple.com/documentation/foundation/nsdecimaladd(_:_:_:_:) , `nsdecimalsubtract(_:_:_:_:)`, `nsdecimalmultiply(_:_:_:_:)`, `nsdecimaldivide(_:_:_:_:)`, `nsdecimalpower(_:_:_:_:)`, `nsdecimalmultiplybypowerof10(_:_:_:_:)`, `nsdecimalround(_:_:_:_:)`, `nsdecimalnormalize(_:_:_:)`, `nsdecimalcompact(_:)`, `nsdecimalcopy(_:_:)`, `nsdecimalcompare(_:_:)`, `nsdecimalstring(_:_:)` under https://developer.apple.com/documentation/foundation/ |
| D-pow | https://developer.apple.com/documentation/foundation/pow(_:_:) |
| D-size | https://developer.apple.com/documentation/foundation/nsdecimalmaxsize , https://developer.apple.com/documentation/foundation/nsdecimalnoscale |
| D-key | https://developer.apple.com/documentation/foundation/nslocale/key , https://developer.apple.com/documentation/foundation/nslocale/key/decimalseparator |
| D-swift | requirement pages under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `comparable/<(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`) |
| OSS | swift-foundation at the vendored commit (ADR-0041), https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/Decimal/ (`Decimal.swift`, `Decimal+Conformances.swift`, `Decimal+Math.swift`, `Decimal+Compatibility.swift`); in the repository under `ThirdParty/swift-foundation` |

The pages were read in their JSON form (`https://developer.apple.com/tutorials/data/documentation/<path>.json`).

## Scope

- `Decimal`: `init()`; the integer initializers of D-int; `init?(exactly:)`; `init(_: Double)`
  and `init(floatLiteral:)`; `init?(string:locale:)`; `init(sign:exponent:significand:)`,
  `init(signOf:magnitudeOf:)`; the properties of D-props and the constants of D-consts;
  the methods of D-compare; the eight arithmetic operators of D-ops; the type aliases
  `RoundingMode` and `CalculationError`; and the conformances D-type lists that Foundation or
  the standard library declares: `AdditiveArithmetic`, `Comparable`, `CustomStringConvertible`,
  `Decodable`, `Encodable`, `Equatable`, `ExpressibleByFloatLiteral`,
  `ExpressibleByIntegerLiteral`, `Hashable`, `Numeric`, `Sendable`, `SignedNumeric`,
  `Strideable`, with the requirement members that have no page under the type (`description`,
  `hash(into:)`, `==`, `<`, `encode(to:)`, `init(from:)`), recorded with `requirementOf`.
- Free functions and constants: the twelve `NSDecimal…` functions of D-fn, `pow(_:_:)`,
  `NSDecimalMaxSize`, `NSDecimalNoScale`.
- `NSDecimalNumber.RoundingMode` (`plain`, `down`, `up`, `bankers`) and
  `NSDecimalNumber.CalculationError` (`noError`, `lossOfPrecision`, `overflow`, `underflow`,
  `divideByZero`), each with `init?(rawValue:)`: D-type lists both under "Performing
  arithmetic using references" as the types of the functions above.
- The bridge: D-type names `NSDecimalNumber` as the reference type ("Using reference types");
  the four `_ObjectiveCBridgeable` requirements are recorded as OSS declares them for Apple's
  framework build (`Decimal+Compatibility.swift`, the `FOUNDATION_FRAMEWORK` branch).
- `NSLocale.Key` is a string-backed `RawRepresentable` with `init(rawValue:)` and
  `rawValue`; it is also `Equatable`, `Hashable` and `Sendable` (D-key). The page of
  `init(rawValue:)` under it declares a non-failable initializer taking a `String`. The raw
  string of `decimalSeparator` is not stated (U5). Its `decimalSeparator` identifies the dictionary entry read by
  `NSDecimalString`. `NSLocale` itself keeps its entries.
- Not here: `NSDecimalNumber` itself and `NSDecimalNumberHandler` and the protocol
  `NSDecimalNumberBehaviors`, which keep the entries they have (ADR-0142); the format styles
  (`formatted()`, `formatted(_:)`, `Decimal.FormatStyle`, `Decimal.ParseStrategy`, the three
  `init(_:format:lenient:)` and `init(_:strategy:)`), which belong with `Decimal.FormatStyle`
  and keep their `Foundation/TypeIndex` entries; the conformances D-type lists that other
  modules declare (`Generable`, `ConvertibleFromGeneratedContent`,
  `ConvertibleToGeneratedContent`, `InstructionsRepresentable`, `PromptRepresentable` of
  FoundationModels, `Plottable` of Charts); `Copyable`, `Escapable`, `SendableMetatype` need no
  entry. The `JSONEncoder`/`JSONDecoder` special handling of `Decimal` is theirs
  (`docs/spec/Foundation/JSONEncoder.md`, `JSONDecoder.md`).

### Decisions taken from the pages

- The `Decimal` entry in `api-docs/Foundation.json` belongs to this area and names
  `Foundation/Decimal/compile_type_Decimal` (ADR-0142 Decision 2).
- Both `Decimal` and `NSDecimalNumber` alias the vendored raw-value types. See U12 and U13
  for their cases, raw values and names.
- D-fn spells the parameters' types `NSDecimalNumber.RoundingMode` and the results
  `NSDecimalNumber.CalculationError`; the declarations use those spellings.
- The bridge methods have no documentation page; their shape is taken from OSS, which is
  Apple's own framework source for them, so they need no line in `docs/known-gaps.md` (R6).
- The public NSDecimal functions delegate arithmetic to the vendored implementation.
  Copy assigns the value directly. The bridge uses the existing `NSDecimalNumber`
  storage initializer and `decimalValue`.

## Documented behavior

### Representation and limits

- A `Decimal` holds a base-10 number as a mantissa and an exponent, the value being the
  mantissa times ten to the exponent; one number has several such representations
  (D-fn, `NSDecimalNormalize`).
- It can carry up to 38 significant digits; results with more must be rounded
  (D-fn, `NSDecimalAdd`; D-ce, `lossOfPrecision`). `NSDecimalMaxSize` is the maximum size of
  the structure, giving at least 38 decimal digits or 128 bits (D-size). Its numeric value is
  not stated (U5).
- `NSDecimalNoScale` is the scale that means "no limit on digits after the separator" (D-size);
  its value is not stated (U5).
- `radix` is 10 (D-consts). `pi`, the four magnitude constants, `nan` and `quietNaN` exist
  (D-consts); their digits are not stated (U20).

### Creation

- `init()` gives zero (D-init0).
- The integer initializers make a decimal of the given value (D-int); `init?(exactly:)` gives
  nil when the integer cannot be represented (D-exactly). Which `BinaryInteger` values fail is
  not stated (U15).
- `init(_: Double)` and `init(floatLiteral:)` make a decimal from a floating-point value
  (D-double). How many digits of the binary value survive, and what happens for NaN, infinity
  and huge or tiny values, is not stated (U3, U17).
- `init?(string:locale:)` parses text by the locale's conventions; `locale` defaults to nil
  (D-string). What text is accepted, whether trailing text is ignored, and which locale
  conventions apply (the decimal separator only, or grouping too) are not stated (U2).
- `init(sign:exponent:significand:)` builds a value from a sign, a power of ten and a
  significand; `init(signOf:magnitudeOf:)` takes the sign of one decimal and the magnitude of
  another (D-sign). How the sign of a negative significand combines with `sign` is not stated
  (U7).

### Characteristics

- `sign`, `exponent`, `significand`, `magnitude`, `ulp`, `nextUp`, `nextDown` and the
  classification properties follow the `FloatingPoint` vocabulary (D-props). D-props says
  `isZero` is true for both signed zeros and `isSignMinus` true for negatives and minus zero;
  `isFinite` is true for zero, subnormal and normal values; `isSubnormal` describes a nonzero
  value below the least normal magnitude. Which representation `exponent` and `significand`
  report for a value with several representations (100 as 100×10⁰ or 1×10²) is not stated
  (U6).

### Arithmetic and rounding

- `+`, `-`, `*`, `/` and their compound forms round a result that needs more than the type's
  precision with the `plain` mode; the `NSDecimal…` functions take a mode instead (D-ops).
  `pow(_:_:)` does the same for an integer power (D-pow). What the operators give on overflow,
  underflow or division by zero is not stated (U4).
- The rounding modes (D-rm): `plain` rounds to the nearest; at an exact half it rounds up
  between positive numbers and down between negative ones (whether "down" there means toward
  zero or toward minus infinity is not said); `down` and `up` round the value down or up;
  `bankers` rounds to the nearest and, at a half, to the even last digit. D-rm's table at
  scale 1: 1.24, 1.26, 1.25, 1.35 give 1.2, 1.3, 1.3, 1.4 under `plain`; 1.2, 1.2, 1.2, 1.3
  under `down` and 1.3, 1.3, 1.3, 1.4 under `up`; 1.2, 1.3, 1.2, 1.4 under `bankers`. Negative
  values are not tabled, so whether `down` and `up` go toward minus and plus infinity or
  toward and away from zero is open (U5).
- `NSDecimalAdd`, `Subtract`, `Multiply`, `Divide`, `Power`, `MultiplyByPowerOf10` store the
  result in the first pointer and return a calculation error; `noError` when no limit was met,
  otherwise `lossOfPrecision`, `overflow` or `underflow` (D-fn, `NSDecimalAdd`); `Divide`
  returns `divideByZero` for a zero divisor (D-fn). What the result pointer holds after an
  error is not stated (U5).
- `NSDecimalRound` rounds to `scale` digits after the point with the given mode and returns
  nothing (D-fn). A negative scale and `NSDecimalNoScale` as scale are not described (U5).
- `NSDecimalNormalize` gives its two operands equal exponents, and may round (D-fn); add and
  subtract use it. `NSDecimalCompact` reduces a value to its smallest form; the arithmetic
  functions expect compact operands (D-fn). `NSDecimalCopy` copies (D-fn).
- `NSDecimalCompare` gives descending, ascending or same for left greater, right greater or
  equal (D-fn). NaN is not covered (U9).
- `NSDecimalString` renders a decimal for a locale, which may be an `NSLocale` or a dictionary
  whose decimal-separator key gives the separator (D-fn). The text for nil and other values is
  not stated (U1, U5).

### Comparison, hashing, coding, bridge

- `isEqual(to:)`, `isLess(than:)`, `isLessThanOrEqualTo(_:)` compare values;
  `isTotallyOrdered(belowOrEqualTo:)` gives the ascending-sort order (D-compare). Treatment of
  NaN is not stated (U9, U19).
- `Hashable`, `Codable` and `CustomStringConvertible` are listed (D-type) without behavior; the
  text of `description` (U1), whether equal values of different representation hash alike (U8)
  and the coded form (U10) are not stated.
- `NSDecimalNumber` is the reference type (D-type); the bridge's behavior is U11.

## What the vendored source states (OSS; not oracle facts)

These are statements of swift-foundation's code, as a guide for probes; where its framework
branch (`FOUNDATION_FRAMEWORK`) differs from the branch Nashi builds, both are noted. None is
an oracle answer.

- Storage: an 8-bit signed exponent, a 4-bit length counting 16-bit mantissa words (0 to 8),
  a sign flag, a compact flag, 18 reserved bits and eight 16-bit words. Zero has length 0 and
  sign 0; NaN has length 0 and sign 1. `NSDecimalMaxSize` as used there is 8.
- `description` writes the digits with `.`, a leading `-` for negatives, `0` for zero and `NaN`
  for NaN; a positive exponent writes trailing zeros, a negative one puts the separator and
  leading zeros (`0.00001`).
- `init?(string:locale:)` takes the locale's decimal separator (else `.`), skips leading white
  space, takes one `+` or `-`, digits, the separator and digits, and an optional `e`/`E`
  exponent; it does not require the whole string to match. Digits beyond 38 raise the
  exponent instead; an exponent beyond the 8-bit range gives nil or NaN.
- `init(_: Double)`: a precondition rejects infinity (the process ends); NaN gives NaN; zero
  gives zero; otherwise the binary value is scaled by tens toward 2⁶⁴ and truncated to a
  64-bit mantissa, then compacted. A value whose exponent leaves the 8-bit range gives NaN.
- `init(sign:exponent:significand:)`: in the framework branch under a compatibility switch it
  copies the significand's fields, adds `exponent` to its exponent and sets the sign from
  `sign` alone; otherwise it multiplies the significand by the power of ten with `plain`
  rounding (an underflow gives 0, another error NaN) and negates the result when `sign` is
  minus, so a negative significand with `.minus` turns positive.
- `exponent` is the stored exponent and `significand` the stored mantissa with exponent 0 and
  sign plus, so both depend on the representation (U6). `ulp` and `nextUp` work on the
  representation; `isCanonical` is always true, `isSubnormal`, `isInfinite`, `isSignaling` and
  `isSignalingNaN` always false, `isFinite` is `!isNaN`.
- `+=`, `-=`, `*=`, `/=` round with `plain` and give NaN on any calculation error.
  `negate()` leaves zero and NaN unchanged, so there is no minus zero.
- `==` is true for bitwise-equal fields and otherwise compares values; `<` compares values.
  `hash(into:)` feeds the value converted to `Double`, so equal values hash alike and values
  that differ beyond a Double's precision hash alike too.
- `Codable` uses a keyed container with integer-backed keys `exponent`, `length`,
  `isNegative`, `isCompact` and a nested unkeyed `mantissa` of eight numbers.
- `NSDecimalString` takes the separator of a `Locale`. The OSS framework branch reads
  dictionaries using `NSLocale.Key.decimalSeparator.rawValue` and falls back to the
  literal key `NSDecimalSeparator`.
- The framework branch bridges by `NSDecimalNumber(decimal:)` and `decimalValue`; a nil
  source of the unconditional bridge gives zero.
- `pow(_:_:)` gives NaN when the power fails.

## Oracle answers recorded by existing goldens

- `String(describing: Decimal.self)` prints `NSDecimal`
  (`conformance/goldens/Foundation/TypeIndex/compile_Decimal_name.json`).
- `JSONEncoder` writes `[3.14,10,0.1]` for `Decimal(string: "3.14")`, `Decimal(10)` and
  `Decimal(string: "0.1")` with the en_US_POSIX locale
  (`conformance/goldens/Foundation/JSONEncoder/encode_decimal.json`), and
  `[1234567890.1234567890123456789]` for the 30-digit string `1234567890.12345678901234567890`
  (`.../JSONEncoder/encode_decimal_long.json`).
- `JSONDecoder` decodes `[1234567890.0987654321, 0.30000000000000004]` into decimals whose
  `description`s are `1234567890.0987654321` and `0.30000000000000004`
  (`conformance/goldens/Foundation/JSONDecoder/decode_decimal_many_digits.json`).

### Foundation/Decimal public goldens

Probe identifiers below are relative to `Foundation/Decimal`.

- U1. Description uses fixed decimal notation, including trailing zeros for positive
  exponents. NaN prints `NaN` and parsed negative zero prints `0`. The tested 38- and
  39-digit integers print in full (`description_positive_exponent`,
  `description_nan_and_minus_zero`, `description_38_and_39_digits`).
- U2. Parsing accepts leading whitespace, signs, fractional parts, exponent notation
  and a numeric prefix followed by text. Grouping punctuation stops the parse. A
  locale supplies the decimal separator. The tested Arabic-Indic strings give nil,
  as do the tested out-of-range exponents. Excess digits in the 50-digit examples
  are discarded with the exponent adjusted to retain place value
  (`parse_surrounding_space`, `parse_signs_and_points`, `parse_trailing_text`,
  `parse_exponent_forms`, `parse_de_DE`, `parse_en_US_grouping`,
  `parse_arabic_indic_digits`, `parse_large_exponent`, `parse_fifty_digits`).
- U3 and U17. Binary64 conversion can retain binary approximation error. For
  example, a third prints `0.333333333333333248` and 0.1 prints `0.1`. Float
  literals use the same conversion. Signed zero becomes positive zero, and both
  tested NaNs and the tested finite extremes produce Decimal NaN
  (`init_double_tenth_and_third`, `init_floatliteral_direct`,
  `init_floatliteral_values`, `init_double_negative_zero`, `init_double_nan`,
  `init_double_signaling_nan`, `init_double_greatest`,
  `init_double_negative_greatest`, `init_double_least_nonzero`).
- U4 and U5. Division of one and two by three truncates the repeating result at
  38 places. All four pointer API modes return no error for those repeating
  examples. The operator result for two thirds truncates the discarded digits,
  whereas D-ops specifies plain rounding for results that exceed the available
  precision. Overflow and division by zero produce NaN, including when the
  result pointer held another value. Multiplying the least nonzero magnitude
  by itself produces 100 with no error in each tested rounding mode. Nashi's
  multiplication reproduces this by narrowing the exponent to its signed
  eight-bit storage after the upper-bound check
  (`operator_divide_thirds`, `nsdecimaldivide_thirds`,
  `nsdecimaldivide_two_thirds_negative`, `nsdecimaladd_error_keeps_result`,
  `nsdecimaldivide_by_zero`, `operator_multiply_underflow`,
  `nsdecimalmultiply_underflow`).
- U5. Explicit rounding uses nearest with ties away from zero for plain, toward
  negative infinity for down, toward positive infinity for up and nearest even
  for bankers. Negative scales round to tens or coarser. The no-scale sentinel
  is 32767 and preserves the input. Max size is eight 16-bit words
  (`nsdecimalround_positive`, `nsdecimalround_negative`,
  `nsdecimalround_negative_scale`, `nsdecimalround_no_scale`,
  `nsdecimal_constants`). At scales −166, −200, −32768 and −100000 the tested
  nonzero inputs round to zero with exponent 127 or leave the destination intact
  when directed rounding would overflow (`nsdecimalround_scale_minus_166`,
  `nsdecimalround_scale_minus_200`, `nsdecimalround_scale_minus_32768`,
  `nsdecimalround_scale_minus_100000`). At −100000 all four named modes preserve
  zero and NaN with exponent 127 (`nsdecimalround_scale_minus_100000_zero_nan`).
  At scale −1 the output exponent is 1 for zero, parsed 0.000 and NaN.
  At scales −127, −128, −166 and −200 the output exponent is 127 for those
  inputs. All four named modes preserve the value in each case
  (`nsdecimalround_scale_zero_nan_exponents`).
  At scales −128 and −165 a rounded unit can fit as a mantissa at exponent 127.
  The greatest finite magnitude rounded up leaves the destination intact at both
  scales (`nsdecimalround_scale_minus_128`, `nsdecimalround_scale_minus_165`).
  Normalizing 1 against 0.00001 makes both exponents
  −5 and compacting the first number restores exponent 0. Normalizing operands
  far apart can return loss of precision (`nsdecimalnormalize_one_and_tiny`,
  `nsdecimalcompact_normalized_one`, `nsdecimalnormalize_far_apart`). Copy
  preserves the value independently of subsequent source changes
  (`nsdecimalcopy_nan_and_independent`). A shift of 127 succeeds for 1, and
  200 returns overflow (`nsdecimalmultiplybypowerof10_127`,
  `nsdecimalmultiplybypowerof10_200`). String rendering uses the separator
  supplied by Locale, NSLocale or a dictionary with either separator key
  (`nsdecimalstring_de_DE`, `nsdecimalstring_nslocale`,
  `nsdecimalstring_dictionary_locale_key`, `nsdecimalstring_dictionary_string_key`).
  The raw value of `NSLocale.Key.decimalSeparator` is `kCFLocaleDecimalSeparatorKey`.
  Rebuilding the key from that string yields an equal key, and the typed key and
  raw string address the same entry in an AnyHashable dictionary
  (`locale_key_rawValue_decimalSeparator`, `locale_key_rawValue_equality`,
  `nsdecimalstring_dictionary_typed_and_raw_value`).
  A key built from the tested custom string also compares equal to that string
  in AnyHashable. A dictionary entry inserted with either representation can
  be found with the other, and a set containing both has one entry
  (`locale_key_custom_anyhashable`).
  That entry takes precedence over the legacy `NSDecimalSeparator` string
  (`nsdecimalstring_dictionary_both_keys`,
  `nsdecimalstring_dictionary_raw_value_and_legacy`,
  `nsdecimalstring_dictionary_three_keys`). For −0.5, an empty
  separator gives `-05` and the separator `<>` appears in reverse order
  as `-0><5`
  (`nsdecimalstring_dictionary_locale_key_lengths`).
- U5 and U12. Modes with raw values 4, 5 and `UInt.max` truncate toward zero in
  the tested explicit rounding cases. For coarse rounding they produce zero at
  exponent 127 in the tested cases (`nsdecimalround_unnamed_mode`,
  `nsdecimalround_unnamed_mode_coarse`). The tested operands yield identical
  records across all named and unnamed modes in `nsdecimaladd_unnamed_mode`,
  `nsdecimalsubtract_unnamed_mode`, `nsdecimalmultiply_unnamed_mode`,
  `nsdecimaldivide_unnamed_mode`, `nsdecimalpower_unnamed_mode`,
  `nsdecimalmultiplybypowerof10_unnamed_mode` and `nsdecimalnormalize_unnamed_mode`.
- U6 and U20. Integer, parsed and scientific 100 compact to significand 1 and
  exponent 2. Parsed 1.50 compacts to significand 15 and exponent −1, while
  parsed 0.000 retains exponent −3. The next values on either side of 1
  differ by 10⁻³⁸. The least nonzero magnitude is normal and equals the
  least normal magnitude. NaN is quiet and sign-minus. Pi is
  3.14159265358979323846264338327950288419. The greatest finite magnitude is
  (2¹²⁸−1) × 10¹²⁷ and its negative is the least finite magnitude
  (`representation_hundred`, `representation_one_point_five`,
  `representation_zero_and_nan`, `next_up_and_down`, `ulp_of_one_values`,
  `classify_extremes`, `classify_nan`, `constants_magnitude_relations`,
  `constants_pi`, `constants_magnitudes`).
- U7. A minus sign negates the significand, including a negative significand.
  Exponent 200 applied to 1 produces NaN and −200 produces zero. A minus sign
  applied to zero leaves zero. With `signOf:magnitudeOf:`, a negative sign
  source and zero magnitude produce NaN
  (`init_sign_minus_negative_significand`, `init_sign_plus_negative_significand`,
  `init_sign_large_exponent`, `init_sign_small_exponent`, `init_sign_minus_zero`,
  `init_signof_zero_and_nan`).
- U8, U9 and U19. Equal representations hash alike and collapse to one set
  member. The two tested decimals differing beyond binary64 precision compare
  unequal but hash alike. Equality considers NaN equal to itself, and ordinary
  comparison orders it before finite values. The total-order predicate returns
  false with NaN on either side (`hash_equal_representations`,
  `hash_set_of_equal_values`, `hash_close_values`, `equality_and_order_nan`,
  `nsdecimalcompare_nan`, `istotallyordered_nan`).
- U10. Codable writes the keyed exponent, length, sign, compact flag and
  eight-word mantissa described above. Property list XML represents it as a
  dictionary. A short mantissa throws. Property list strings and reals report
  type mismatch, while an empty dictionary throws another error
  (`codable_encode_calls_fraction`, `codable_encode_calls_nan`,
  `codable_encode_calls_negative_large`, `codable_plist_xml_form`,
  `codable_init_from_short_mantissa`, `codable_decode_wrong_type`).
- U11. Bridging to NSDecimalNumber preserves the full decimal, including NaN.
  Conditional conversion from NSNumber to Decimal fails for the tested
  NSNumber. The two representations of 1 compare equal in AnyHashable
  (`bridge_to_nsdecimalnumber_nan`, `bridge_round_trip`,
  `bridge_any_conditional`, `bridge_anyhashable`).
- U12 and U13. Rounding modes have raw values plain 0, down 1, up 2 and
  bankers 3. Calculation errors have raw values noError 0, lossOfPrecision 1,
  underflow 2, overflow 3 and divideByZero 4. The descriptions use
  `NSRoundingMode(rawValue: …)` and `NSCalculationError(rawValue: …)`.
  The raw-value initializers preserve the tested unnamed values, including
  UInt.max for rounding modes (`roundingmode_domain`, `calculationerror_domain`,
  `roundingmode_init_rawValue`, `calculationerror_init_rawValue`,
  `enum_type_names_roundingmode`, `enum_type_names_calculationerror`).
  Both types support switches over the named cases with either
  `@unknown case _` or `@unknown default`
  (`compile_enum_RoundingMode_switch_no_default`,
  `compile_enum_RoundingMode_switch_unknown_default`,
  `compile_enum_CalculationError_switch_no_default`,
  `compile_enum_CalculationError_switch_unknown_default`).
- U14. Two to the power of −1 is 0.5, zero to the power of zero is 1,
  and 10 to the power of 200 produces NaN and an overflow error in the
  pointer API (`pow_negative_exponent`, `pow_zero_cases`,
  `pow_overflow_and_precision`, `nsdecimalpower_overflow`). At `Int.min + 1`,
  the unit bases 1 and −1 retain their signs and have exponent zero. At −1001
  those bases also retain their signs, and at −1000 the result for −1 is 1
  (`pow_int_min_plus_one_base_one`, `pow_int_min_plus_one_base_minus_one`,
  `pow_negative_thousand_unit_bases`). At `Int.min + 1`, zero, NaN, 2 and 0.5 give NaN, as do
  zero and NaN at `Int.min`, with exponent zero
  (`pow_int_min_plus_one_base_zero`, `…_base_nan`, `…_base_two`, `…_base_half`,
  `pow_int_min_of_zero`, `pow_int_min_of_nan`); for other bases at `Int.min` see E5.
- U15 and U16. The tested integer initializers preserve their exact values,
  including signed minima and unsigned maxima. The exact initializer also
  accepts the full tested Int128 and UInt128 extremes
  (`init_int_extremes`, `init_uint_extremes`, `init_exactly_64_bit`,
  `init_exactly_int128`, `init_exactly_uint128`).
- U18. Advancing adds the stride and distance subtracts the receiver from
  the destination. Negation preserves zero and NaN
  (`advanced_by_values`, `distance_to_values`, `negate_zero_and_nan`).

## Not probed

- AnyHashable uses the stored Decimal for decimal number objects. Compare
  wrappers of NSDecimalNumber, NSNumber and Decimal for 1.25 and for two adjacent
  decimal values beyond binary64 precision to settle cross-type canonicalization.
- The unconditional bridge with a nil source follows OSS and returns zero.
  Call `Decimal._unconditionallyBridgeFromObjectiveC(nil)` to verify the fields.

## Construction and matching in the probes

- The bridge probes make their `NSDecimalNumber`s with `init(string:)`, `init(value:)`,
  `notANumber` or the bridge itself. The strings hold digits, a sign and an exponent only, so
  no locale's separator takes part.
- `codable_decode_wrong_type` matches the cases of `DecodingError` and records the case name,
  not a description, whose text differs between platforms.
- Rounding at scales coarser than the exponent range is asked at −127, −128, −165, −166, −200,
  −32768 and −100000, for ±1, a large value and both finite extremes, into a nonzero
  destination (`nsdecimalround_scale_minus_127`, `…_minus_128`, `…_minus_165`, `…_minus_166`,
  `…_minus_200`, `…_minus_32768`, `…_minus_100000`; U5). Zero and NaN are asked at −100000
  (`nsdecimalround_scale_minus_100000_zero_nan`; see E2, E3 and E4) and, with their exponents,
  at −1, −127, −128, −166 and −200 (`nsdecimalround_scale_zero_nan_exponents`; the inputs are
  zero, a zero parsed as `0.000` and NaN, so that keeping the input's exponent and replacing it
  come out differently).
- `pow` with the exponent `Int.min`, which has no positive counterpart, ended the oracle's
  process (E5). The bases 1 and −1 are asked one step above it, each in a probe of its own
  (`pow_int_min_plus_one_base_one`, `pow_int_min_plus_one_base_minus_one`), and at −1001 and
  −1000 (`pow_negative_thousand_unit_bases`; U14). Whether what ends the process depends on the
  base was asked with 0, NaN, 2 and 0.5 at `Int.min`, each in a probe of its own so that each
  ran in its own oracle process (`pow_int_min_of_zero`, `pow_int_min_of_nan`; the probes for 2
  and 0.5 ended the process and were discarded, E5), and with the same bases one step above it
  (`pow_int_min_plus_one_base_zero`, `…_base_nan`, `…_base_two`, `…_base_half`).
- How a user's `switch` over the two enumerations compiles is asked with every named case,
  once with `@unknown case _` and once with `@unknown default`
  (`compile_enum_RoundingMode_switch_no_default`, `…_switch_unknown_default`,
  `compile_enum_CalculationError_switch_no_default`, `…_switch_unknown_default`; U12, U13).
  With neither, the oracle's compiler rejected both switches (run of 2026-12-13): "switch
  covers known cases, but '…' may have additional unknown values". So a `switch` that names
  every case of either enumeration still needs a clause for unknown values.
- The modes with raw values 4, 5 and `UInt.max` stand next to the four named ones on inputs
  that need rounding (`nsdecimalround_unnamed_mode`, `nsdecimalround_unnamed_mode_coarse`,
  `nsdecimaladd_unnamed_mode`, `…subtract…`, `…multiply…`, `…divide…`, `…power…`,
  `…multiplybypowerof10…`, `nsdecimalnormalize_unnamed_mode`; U5, U12).

- The separator key's raw string is recorded (`locale_key_rawValue_decimalSeparator`) and
  never spelled in a probe. `init(rawValue:)`, equality and hashing are asked in
  `locale_key_init_rawValue` and `locale_key_rawValue_equality`. `NSDecimalString` gets the
  raw string alone, a key rebuilt from it, and it next to `NSDecimalSeparator` and the typed
  key (`nsdecimalstring_dictionary_raw_value_key`, `…_built_key`, `…_raw_value_and_legacy`,
  `…_typed_and_raw_value`, `…_three_keys`; U5). The last two fill the dictionary by
  assignment, because a literal traps if two of its keys are equal, and record whether the
  typed key and the string are one key; they ask for a rendering only in that case (three
  keys: when two entries remain), since two distinct keys of one string would leave the value
  read to the dictionary's order.
- Whether a key with a raw value of its own shares an AnyHashable entry with that string, as
  the separator key does, is asked with `nashi.custom` in both lookup directions and in a set
  (`locale_key_custom_anyhashable`; U5).

## Ended the process

Calls that ended the oracle host's process, so that the oracle kept no golden of them.

E1. `init(_: Double)` of positive infinity.
- Recorded call (oracle run of 2026-12-13; the probe `init_double_infinity` was discarded):
  the initializer `Decimal.init(_: Double)` with the argument `Double.infinity`. It is an
  initializer, so there is no receiver state; nothing preceded the call.
- Precondition: the `Double` argument is infinite. Only positive infinity was observed; that
  minus infinity is covered too rests on the vendored source's precondition on an infinite
  argument (OSS, above), not on an observation.
- Bounded by `init_double_greatest` (the greatest finite argument), `init_double_nan`, and the
  probes `init_double_negative_greatest` and `init_double_signaling_nan`.

E2. `NSDecimalRound` at scale `Int.min`.
- Recorded call (oracle runs of 2026-12-13; the probes `nsdecimalround_scale_int_min` and
  `nsdecimalround_scale_int_min_zero_nan` were discarded):
  `NSDecimalRound(&result, &number, Int.min, mode)`, a free function, with `result` holding 42
  before each call, for `mode` `.plain`, `.down`, `.up` and `.bankers`. The first probe called
  it for `number` 1, −1, 6 × 10¹²⁷, the greatest finite magnitude and its negative; the second
  for zero and NaN. Each probe ended the process during one of its calls; the runs do not say
  which.
- Precondition: the scale is `Int.min`, for a zero or NaN `number` as well as for a nonzero
  one. Which of the values and modes above end the process was not observed, so none narrower
  can be given.
- Bounded by `nsdecimalround_scale_minus_100000_zero_nan` (zero and NaN, a nearer scale),
  `nsdecimalround_scale_minus_200`, `…_minus_32768` and `…_minus_100000` (nonzero values; see
  E3 and E4).

E3. `NSDecimalRound` of a nonzero value at scales `Int32.min` and `Int.min + 1`.
- Recorded call (oracle run of 2026-12-13; the probes `nsdecimalround_scale_int32_min` and
  `nsdecimalround_scale_int_min_plus_one` were discarded):
  `NSDecimalRound(&result, &number, scale, mode)` with `result` holding 42, for `number` 1,
  −1, 6 × 10¹²⁷, the greatest finite magnitude and its negative, each with the four named
  modes. Each probe ran past the oracle's limit of 10 seconds, which ended the process.
- The timeout does not establish a trap precondition. The run did not identify
  which call exceeded the limit or whether it would eventually return.
- Bounded by `nsdecimalround_scale_minus_200`, `…_minus_32768` and `…_minus_100000` (same
  values, nearer scales); for other numbers at `Int.min + 1` see E4.

E4. `NSDecimalRound` of zero or NaN at scale `Int.min + 1`.
- Recorded call (oracle run of 2026-12-13; the probe
  `nsdecimalround_scale_near_int_min_zero_nan` was discarded):
  `NSDecimalRound(&result, &number, Int.min + 1, mode)`, a free function, with `result` holding
  42 before each call, for `number` zero and then NaN, each with the four named modes. The
  probe ran past the oracle's limit of 10 seconds, which ended the process.
- The timeout does not establish a trap precondition. The run did not identify
  which call exceeded the limit.
- Bounded by `nsdecimalround_scale_minus_100000_zero_nan` (same values, a nearer scale).

E5. `pow(_:_:)` with the exponent `Int.min`.
- Recorded calls (oracle runs of 2026-12-13; the probes `pow_int_min_base_one`,
  `pow_int_min_base_minus_one`, `pow_int_min_of_two` and `pow_int_min_of_half` were
  discarded): the free function `pow(x, Int.min)`, one probe each with `x` equal to
  `Decimal(1)`, `Decimal(-1)`, `Decimal(2)` and 0.5 (parsed from `"0.5"` with `en_US_POSIX`).
  It has no receiver state; nothing preceded the call. Each probe ended the process.
- Precondition: the exponent is `Int.min` and the base is a number other than zero. Zero and
  NaN bases returned NaN (`pow_int_min_of_zero`, `pow_int_min_of_nan`); of the other bases only
  1, −1, 2 and 0.5 were observed.
- Bounded by those two probes, by `pow_int_min_plus_one_base_one`,
  `pow_int_min_plus_one_base_minus_one`, `…_base_two`, `…_base_half`, `…_base_zero` and
  `…_base_nan` (one step above) and by `pow_negative_thousand_unit_bases`.

## Implementation notes

- The vendored type lives under `ThirdParty/swift-foundation` (ADR-0041); where the goldens
  differ from it, its bodies are changed there as recorded changes of its README (ADR-0099,
  as `url-oracle-behavior` did for URL), not redeclared under `Sources/`.
- The declarations of this area under `Sources/Foundation/Decimal/` are the twelve functions,
  the two constants, the two `NSDecimalNumber` aliases, the `NSLocale.Key` separator
  entry and the bridge. The bridge needs
  `NSDecimalNumber(decimal:)`-like construction from the class of `Foundation/NumberFormatter`
  and `decimalValue`, whose members are not this area's.
- The free `pow` checks the exponent precondition in E5 before calling the shared
  power routine. The zero and NaN paths still return NaN at `Int.min`, as recorded by
  `pow_int_min_of_zero` and `pow_int_min_of_nan`.
