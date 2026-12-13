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

- The entry of the type `Decimal` in `api-docs/Foundation.json` moves from
  `Foundation/TypeIndex` to this area (ADR-0142 Decision 2), without `membersTranscribed`. Its
  `compileProbe` still names `Foundation/TypeIndex/compile_Decimal`, which has a golden, until
  this area has its own compile probe of the type; the probe author then points the entry at it.
- On iOS the enumerations belong to `NSDecimalNumber` and `Decimal.RoundingMode` and
  `Decimal.CalculationError` are aliases of them (D-alias). The vendored swift-foundation
  declares the enumerations inside `Decimal` instead (OSS, `Decimal.swift`, non-framework
  branch), with the same cases and `UInt` raw values. Nashi keeps the vendored enumerations and
  declares `NSDecimalNumber.RoundingMode` and `NSDecimalNumber.CalculationError` as aliases of
  them (`Sources/Foundation/Decimal/NSDecimalFunctions.swift`), so both spellings name one
  type as on iOS. Whether the type then prints the same name is U13.
- D-fn spells the parameters' types `NSDecimalNumber.RoundingMode` and the results
  `NSDecimalNumber.CalculationError`; the declarations use those spellings.
- The bridge methods have no documentation page; their shape is taken from OSS, which is
  Apple's own framework source for them, so they need no line in `docs/known-gaps.md` (R6).
- The vendored type already declares every member of D-type except the bridge. It has the
  free functions only as underscored SPI (`_NSDecimalAdd` and the like) and lacks
  `NSDecimalMaxSize` and `NSDecimalNoScale`; so the bridge, the twelve public `NSDecimal…`
  functions and the two constants alone are declared under `Sources/Foundation/Decimal/` with
  `nashiUnimplemented` bodies. `pow(_:_:)` is public in the vendored type.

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
- `NSDecimalString` takes the separator of a `Locale`; only the framework branch reads a
  dictionary (keys `NSDecimalSeparator` and `NSLocale.Key.decimalSeparator`, the latter
  winning).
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

Everything else below is not probed yet.

## Unspecified: confirm with a probe

Each item names inputs and the answers that tell the open readings apart.

- U1 `description`: of `Decimal()`, `Decimal(-5)`, `Decimal(string: "0.00001")`,
  `Decimal(sign: .plus, exponent: 3, significand: 1)` (`1000` or `1E3`), `Decimal.nan`
  (`NaN` or another text), `Decimal(string: "-0")` (`0` or `-0`), and the value with 38 and
  with 39 digits.
- U2 `init?(string:locale:)` with locale nil and en_US_POSIX: `" 12"`, `"12 "`, `"12abc"`
  (12 or nil), `"abc"`, `""` (nil or 0), `"+5"`, `"-.5"`, `".5"`, `"5."`, `"1e3"` (1000, 1 or
  nil), `"1E-3"`, `"1e"`, `"1e200"` (nil, NaN or a value), a 50-digit integer (rounded,
  truncated, NaN or nil), `"١٢"` (Arabic-Indic digits: 12 or nil); with de_DE: `"1,5"` (1.5),
  `"1.5"` (1, 1.5 or nil), `"1.234,5"` (1, 1234.5 or nil); with nil locale `"1,5"` (1 or nil).
- U3 `init(_: Double)`: the `description` of `0.1`, `1.0/3.0`, `123.456`, `1e-10`, `1e20`,
  `Double.leastNonzeroMagnitude`, `Double.greatestFiniteMagnitude` (NaN or a value),
  `-0.0` (`0` or `-0`, and `isSignMinus`), `Double.nan` (`isNaN`); and whether
  `Decimal(Double.infinity)` returns (record its `isNaN` and `description`) or ends the
  process. Bounding probes: `Double.greatestFiniteMagnitude` and `Double.infinity` each alone
  in its own probe.
- U4 operators: `description` of `Decimal(1) / Decimal(3)` and `Decimal(2) / Decimal(3)`
  (digit count; last digit 6 or 7), `greatestFiniteMagnitude * 10` and
  `greatestFiniteMagnitude + greatestFiniteMagnitude` (NaN or a value),
  `leastNonzeroMagnitude * leastNonzeroMagnitude` (0, NaN or a value), `Decimal(1) / 0` (NaN,
  a value, or the process ends; alone in its own probe), `Decimal.nan + 1` (`isNaN`).
- U5 the `NSDecimal…` functions, each recording the returned `CalculationError` raw value and
  the result's `description`: `NSDecimalAdd` of greatestFiniteMagnitude twice (`overflow`;
  result NaN or unchanged), `NSDecimalDivide` by zero (`divideByZero`; result NaN or
  unchanged), `NSDecimalDivide` 1 by 3 under each of the four modes (`lossOfPrecision` or
  `noError`; last digit), `NSDecimalMultiply` of leastNonzeroMagnitude by itself (`underflow`;
  result 0 or NaN), `NSDecimalPower` of 2 to 10, to 0 and to -1, `NSDecimalPower` of 0 to 0,
  `NSDecimalMultiplyByPowerOf10` of 1 by 127 and by 200; `NSDecimalRound` of 1.24, 1.25, 1.26,
  1.35, -1.25, -1.35 at scale 1 under all four modes, of 125 at scale -1, and of 1.25 at scale
  `Int(NSDecimalNoScale)`; `NSDecimalNormalize` of 1 and 0.00001 (both `exponent`s after);
  `NSDecimalCompact` of the normalized 1 (its `exponent` after); `NSDecimalCopy`;
  `NSDecimalString` of 1.5 with nil, `Locale(identifier: "de_DE")`,
  `["NSDecimalSeparator": ","]` and `[NSLocale.Key.decimalSeparator: ","]`; the values of
  `NSDecimalMaxSize` and `NSDecimalNoScale`.
- U6 representation: `exponent` and `significand` of `Decimal(100)`,
  `Decimal(string: "100")`, `Decimal(string: "1.50")`, `Decimal(string: "1.5")`; `ulp`,
  `nextUp`, `nextDown` of 1 and of 1.5; `magnitude` of -1.5; `floatingPointClass`, `isNormal`,
  `isZero`, `isFinite` of 0, 1, -1 and NaN.
- U7 `init(sign:exponent:significand:)`: `(.plus, 0, -5)` (5 or -5), `(.minus, 0, -5)` (-5 or
  5), `(.plus, 200, 1)` (NaN, a value), `(.plus, -200, 1)` (0, NaN or a value),
  `(.plus, 2, 1.5)` (150); `init(signOf: -1, magnitudeOf: 2)`.
- U8 hashing: `Decimal(1).hashValue == Decimal(string: "1.0")!.hashValue` (true by `Hashable`
  when the two are equal), the count of `Set([Decimal(1), Decimal(string: "1.00")!])`, and
  whether `1.00000000000000000001` and `1.00000000000000000002` give equal hash values in one
  process.
- U9 equality and order with NaN: `Decimal.nan == Decimal.nan`, `Decimal.nan < 1`,
  `1 < Decimal.nan`, `NSDecimalCompare` of NaN with 1 and with NaN; and
  `Decimal(1) == Decimal(string: "1.000")`.
- U10 `Codable` with a recording `Encoder` of the probe's own: the container kind, the keys'
  `stringValue`s and `intValue`s, and the values written for 1.5 and NaN; decoding them back.
  `PropertyListEncoder` XML of `[Decimal(string: "1.5")]` (a dictionary of fields or a number).
- U11 bridge: the class name of `Decimal(string: "1.5")! as NSDecimalNumber`, its
  `stringValue`; `NSDecimalNumber(string: "2.5") as Decimal` description;
  `(NSNumber(value: 1.5) as Any) as? Decimal` (nil or a value); `AnyHashable(Decimal(1)) ==
  AnyHashable(NSDecimalNumber(value: 1))`.
- U12 the domain of the two enumerations must be recorded whole (R68): for each of the four
  rounding modes and five calculation errors, its `rawValue` and `String(describing:)`.
- U13 type names: `String(describing: Decimal.RoundingMode.self)`,
  `String(describing: NSDecimalNumber.RoundingMode.self)`, the same for `CalculationError`
  (`RoundingMode`, `NSRoundingMode` or another).
- U14 `pow`: `pow(Decimal(2), 10)`, `pow(Decimal(2), -1)` (0.5 or NaN), `pow(Decimal(0), 0)`,
  `pow(Decimal(10), 200)` (NaN or a value).
- U15 `init?(exactly:)`: `UInt64.max`, `Int64.min`, `Int8(-1)`, and an `Int128` of 10³⁸ and a `UInt128` of
  2¹²⁸−1 (nil or a value).
- U16 the integer initializers at their extremes: `Decimal(Int64.min)`, `Decimal(UInt64.max)`,
  `Decimal(Int8.min)` descriptions.
- U17 literals: `let d: Decimal = 0.1` and `= 3.133` descriptions (shortest decimal or the
  binary expansion), `let d: Decimal = 12` description.
- U18 `distance(to:)` and `advanced(by:)` of 1.5 and 2.25; `negate()` of 0 and of NaN.
- U19 `isTotallyOrdered(belowOrEqualTo:)` with NaN on either side and with equal values.
- U20 the constants' `description`s: `pi`, `greatestFiniteMagnitude`, `leastFiniteMagnitude`,
  `leastNormalMagnitude`, `leastNonzeroMagnitude`; `quietNaN.isNaN`.

## Not probed

All of U1–U20 are open; no golden answers them. The inputs listed with each item would settle
it. A crash of `Decimal(Double.infinity)` or of a division by zero, if the oracle shows one, is
recorded only as the process ending under that input, with the bounding probes of U3 and U4.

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

## Implementation notes

- The vendored type lives under `ThirdParty/swift-foundation` (ADR-0041); where the goldens
  differ from it, its bodies are changed there as recorded changes of its README (ADR-0099,
  as `url-oracle-behavior` did for URL), not redeclared under `Sources/`.
- The declarations of this area under `Sources/Foundation/Decimal/` are the twelve functions,
  the two constants, the two `NSDecimalNumber` aliases and the bridge; the bridge needs
  `NSDecimalNumber(decimal:)`-like construction from the class of `Foundation/NumberFormatter`
  and `decimalValue`, whose members are not this area's.
