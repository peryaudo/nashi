<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ByteCountFormatter

Spec memo for the class `ByteCountFormatter`, its option set `Units`, its enumeration
`CountStyle`, and the unit class `UnitInformationStorage` that its measurement methods take
(PROMPT.md §7.6 step 2, ADR-0142). Every statement is an own-words summary of the cited page or
source; nothing is quoted. "Unspecified: confirm with a probe" marks what no source settles; each
such item names the inputs whose answers tell the open possibilities apart. Probe names are left to
the probe author and live under `conformance/probes/Foundation/ByteCountFormatter/`.

## Sources

Fetched 2026-12-13 from developer.apple.com (the JSON form of each page under
`https://developer.apple.com/tutorials/data/documentation/...`), one page at a time, at most one
per second. `B` stands for `https://developer.apple.com/documentation/foundation/bytecountformatter`.

| Tag | Page |
|---|---|
| [C] | B |
| [sbc] | B/string(frombytecount:countstyle:) |
| [sb] | B/string(frombytecount:) |
| [sm] | B/string(from:) |
| [smc] | B/string(from:countstyle:) |
| [sf] | B/string(for:) |
| [ctx] | B/formattingcontext |
| [cs] | B/countstyle-swift.property |
| [nn] | B/allowsnonnumericformatting |
| [abc] | B/includesactualbytecount |
| [ad] | B/isadaptive |
| [au] | B/allowedunits |
| [ic] | B/includescount |
| [iu] | B/includesunit |
| [zp] | B/zeropadsfractiondigits |
| [U] | B/units, B/units/init(rawvalue:), and the ten constant pages B/units/`<name>` (usebytes, usekb, usemb, usegb, usetb, usepb, useeb, usezb, useyborhigher, useall) |
| [S] | B/countstyle-swift.enum, its four case pages (file, memory, decimal, binary) and B/countstyle-swift.enum/init(rawvalue:) |
| [UIS] | https://developer.apple.com/documentation/foundation/unitinformationstorage, with the member pages .../bytes and .../kibibits |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |
| [sa] | https://developer.apple.com/documentation/swift/setalgebra/init() |

Apple's official OSS (PROMPT.md §2.1.4), read 2026-12-13:

| Tag | Source |
|---|---|
| [OSS-B] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/ByteCountFormatter.swift |
| [OSS-U] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/Unit.swift (the class `UnitInformationStorage`) |
| [OSS-FS] | `ThirdParty/swift-foundation/Sources/FoundationInternationalization/Formatting/ByteCountFormatStyle.swift` (swift-foundation, the `FormatStyle` sibling) |

swift-corelibs-foundation is the non-Darwin Foundation; where it and the simulator differ, the
simulator is right. Its text is used below only for facts of the API's shape (raw values, case
order, defaults) and as candidate answers for the open items, each to be settled by the oracle.

## Scope

In this area, the entries of `api-docs/Foundation.json` with
`"area": "Foundation/ByteCountFormatter"`:

- the class `ByteCountFormatter` [C] (moved here from `Foundation/TypeIndex`), its eight listed
  conformances (`CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`), the two `string(fromByteCount:...)`
  methods, the two measurement methods, `string(for:)`, and the nine properties
  `formattingContext`, `countStyle`, `allowsNonnumericFormatting`, `includesActualByteCount`,
  `isAdaptive`, `allowedUnits`, `includesCount`, `includesUnit`, `zeroPadsFractionDigits`;
- `ByteCountFormatter.Units` [U] with `init(rawValue:)`, `rawValue` [raw] and `init()` [sa]
  (`requirementOf`), the ten constants, and the conformances `BitwiseCopyable`, `Equatable`,
  `ExpressibleByArrayLiteral`, `OptionSet`, `RawRepresentable`, `Sendable`, `SetAlgebra`;
- `ByteCountFormatter.CountStyle` [S] with its four cases, `init?(rawValue:)`, `rawValue`, and
  the conformances `BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`;
- `UnitInformationStorage` [UIS] (moved here from `Foundation/TypeIndex`) and its 35
  predefined units. It is in this area because the measurement methods name it in their
  signatures and cannot be declared or probed without it; no other area holds it.

Not in this area:

- `Formatter` and `Formatter.Context` (Foundation/DateFormatter, Foundation/NumberFormatter).
- `SendableMetatype`, which [U], [S] and [UIS] also list: a marker protocol without members, left
  out as in the other Foundation areas.
- `NSByteCountFormatterUseDefault`, which [au] names: an Objective-C constant with no Swift
  symbol of its own; in Swift it is the empty option set `[]`.
- `ByteCountFormatStyle` and `Measurement.FormatStyle.ByteCount`, which [C] recommends to Swift
  code: areas of their own.
- `init()` of the class is not listed on [C] and has no entry; it is `NSObject`'s/`Formatter`'s,
  overridden in the declaration.

Availability as the pages state it: the class and its byte-count members and properties from
iOS 6.0, `formattingContext` from iOS 8.0, the two measurement methods and
`UnitInformationStorage` from iOS 13.0. `Units` and `CountStyle` (and their constants) are listed
from iOS 2.0 on their own pages, earlier than the class; `api-docs` records what the pages state.
The 33 unit pages not fetched are given the class page's availability (both fetched unit pages
agree with it). Nothing in the area is deprecated.

## Documented behavior

Class [C]
- A `Formatter` subclass that turns byte counts into readable text with a unit (KB, MB, ...).
  Swift code is pointed at the format styles instead.

`string(fromByteCount:countStyle:)` [sbc] (class method)
- Formats a byte count with the given count style and otherwise default settings, without
  making an `NSNumber`. [OSS-B] does it by making a new formatter, setting `countStyle`, and
  calling the instance method; the defaults below therefore apply.

`string(fromByteCount:)` [sb]
- Formats an `Int64` byte count with the receiver's settings.

`string(from:)` [sm] (measurement)
- Formats a `Measurement<UnitInformationStorage>` with the receiver's `countStyle`. The value is
  first converted to the units `allowedUnits` permits; the result may then only approximate the
  value, as when a value too large for the allowed units is shown (the page's example is a huge
  yottabyte value shown in bytes only).
- A measurement whose unit is not of the information-storage dimension raises an exception; in
  Swift the type of the parameter rules that out at compile time.

`string(from:countStyle:)` [smc] (class method)
- Formats a measurement with the given count style; same exception rule.

`string(for:)` [sf]
- An `NSNumber` is formatted as a byte count, an `NSMeasurement` as a byte measurement, both with
  the receiver's settings. Any other object, or `nil`, gives `nil`. An `NSMeasurement` whose unit
  is not an information-storage unit raises an exception (see C1).

`formattingContext` [ctx]
- The capitalization context of the output; default `.unknown`.

`countStyle` [cs]
- How many bytes make a kilobyte; default `.file`.

`CountStyle` [S]
- `.file`: the platform's style for file and storage sizes; the page says it was decimal on
  OS X 10.8 and may change.
- `.memory`: the platform's style for memory sizes; binary on OS X 10.8, may change.
- `.decimal`: 1000 bytes make 1 KB. `.binary`: 1024 bytes make 1 KB.
- Raw values (`Int`): the order in [OSS-B] is file, memory, decimal, binary, i.e. 0, 1, 2, 3.

`allowsNonnumericFormatting` [nn]
- When true (the default), some values, zero in particular, are written in words ("Zero KB" is
  the page's example, "Zero bytes" when only bytes are allowed), and the other options are then
  ignored. The page advises leaving it on.

`includesActualByteCount` [abc]
- When true, the exact byte count is added in parentheses after the formatted value (the page's
  example shows a KB value followed by the grouped byte count and the word bytes), but only when
  the main part does not already show the exact count. It has no effect when `includesUnit` or
  `includesCount` is false. Default false.

`isAdaptive` [ad]
- When true (the default), the number of fraction digits depends on the unit; the page gives the
  OS X 10.8 rule: none for bytes and KB, one for MB, two for GB and larger. When false, the
  formatter aims at at least three significant digits, adding fraction digits as needed.

`allowedUnits` [au]
- The units the output may use. The empty set (the Objective-C "use default") lets the formatter
  choose by platform; otherwise only the given units are used. Units may be combined. Default
  empty.
- The page notes that ZB and YB are beyond any `Int64` count, but allowing them gives small
  fractional values.

`includesCount` [ic] / `includesUnit` [iu]
- Each defaults to true. With only the count, the number is shown without a unit; with only the
  unit, the unit text alone. Both false gives an empty string (the note on [ic] says
  "`allowedUnits`" where `includesUnit` is meant; read as the latter, see U22).

`zeroPadsFractionDigits` [zp]
- When true, trailing zeros are kept so the number of fraction digits stays constant (with the
  adaptive rule, 1.2 GB becomes "1.20 GB"). Default false.

`Units` [U]
- Option set over `UInt`; one constant per unit from bytes to "YB or higher", plus `useAll`.
- Raw values per [OSS-B]: `useBytes` 1<<0, `useKB` 1<<1, `useMB` 1<<2, `useGB` 1<<3, `useTB`
  1<<4, `usePB` 1<<5, `useEB` 1<<6, `useZB` 1<<7, `useYBOrHigher` 0xFF<<8, `useAll` 0xFFFF.
  To be confirmed by the oracle (U1).

## UnitInformationStorage

[UIS]
- A `Dimension` subclass for amounts of information; the base unit is the bit, a nibble is four
  bits and a byte eight.
- Predefined: `bits`, `nibbles`, `bytes`; decimal bits and bytes kilo- through yotta-; binary
  bits and bytes kibi- through yobi-.
- The page's coefficient tables are self-inconsistent as written (they write powers as `1000e2`,
  `1024e3` and so on, which are not the powers of 1000 or 1024 the names imply, and the byte rows
  do not show the factor of 8 against the bit base). [OSS-U] gives: bytes 8, bits 1, nibbles 4;
  decimal bits 1000^n, decimal bytes 8·1000^n; binary bits 1024^n, binary bytes 8·1024^n
  (n = 1 for kilo/kibi through 8 for yotta/yobi). Unspecified: confirm with a probe (U30).
- Symbols per [OSS-U]: B, bit, nibble; kB MB GB TB PB EB ZB YB; kb Mb Gb Tb Pb Eb Zb Yb; KiB MiB
  GiB TiB PiB EiB ZiB YiB; Kib Mib Gib Tib Pib Eib Zib Yib. Unspecified: confirm with a probe
  (U31). These 35 symbols and 35 coefficients form a domain no rule fully generates (the case of
  the k in kB versus Ki in KiB, "bit" and "nibble"): the probes must record every unit whole.

## Declarations

- `@objc(NSByteCountFormatter) open class ByteCountFormatter: Formatter`; the Objective-C name is
  the one the oracle printed for `String(describing: ByteCountFormatter.self)` (golden
  `Foundation/TypeIndex/compile_ByteCountFormatter_name`: `NSByteCountFormatter`).
- `@objc(NSUnitInformationStorage) open class UnitInformationStorage: Dimension`, overriding
  `baseUnit()`.
- Every body is `nashiUnimplemented("<Type.member>")`. `Units` stores `rawValue`; `CountStyle` is
  an `Int` enumeration with the cases in [OSS-B]'s order.
- Files: `Sources/Foundation/Formatter/ByteCountFormatter.swift`,
  `Sources/Foundation/Measurement/UnitInformationStorage.swift`.

## Oracle answers

The only golden recorded for this area's types so far is the one above (the class name) and
`Foundation/TypeIndex/compile_UnitInformationStorage` (the type compiles). Every behavior below is
not yet probed.

## Unspecified: confirm with a probe

The locale is the probe app's current locale (the class has no locale property); every text item
below is asked in that locale. Only its language code is recorded, by one probe: the Linux host's
default locale is fixed and need not have the simulator's identifier.

Values and defaults
- U1. `rawValue` of each of the ten `Units` constants and of `[]`: [OSS-B]'s values, or others.
- U2. `rawValue` of each `CountStyle` case, and `CountStyle(rawValue:)` for -1, 0...3, 4.
- U3. The default of each of the nine properties on a fresh formatter (pages: `.unknown`,
  `.file`, true, false, true, `[]`, true, true, false).
- U4. Does `allowedUnits` keep bits that are not constants (e.g. `Units(rawValue: 1 << 20)`,
  `Units(rawValue: UInt.max)`) when read back, or are they masked to 0xFFFF?
- U5. Does `formattingContext` accept and return each `Formatter.Context` case unchanged?

Thresholds and units, default settings (all four count styles, each value)
- U6. Text for 0, 1, -1, 2, 999, 1000, 1023, 1024, 1025, 1500, 1536, 999_499, 999_500,
  999_999, 1_000_000, 1_048_575, 1_048_576, 10^9, 2^30, 10^12, 2^40, 10^15, 2^50, 10^18, 2^60,
  `Int64.max`, `Int64.min`, `Int64.min + 1`. Settles: the unit word for one byte ("byte" vs
  "bytes"), the unit labels (KB vs kB, the space before the unit), where each unit starts (at
  1000/1024 exactly, or after rounding reaches the next unit, as [OSS-FS] does for its style:
  does 999_999 bytes, decimal, show "1,000 KB" or "1 MB"?), the rounding rule at halves
  (999_500), and grouping separators.
- U7. Which base `.file` and `.memory` use on iOS: 1000 or 1024 (1000 and 1024 bytes in each
  tell them apart).
- U8. Negative counts: a minus sign and the same unit as the magnitude, or something else; and
  `Int64.min` (no positive counterpart).
- U9. Zero with `allowsNonnumericFormatting` true: "Zero KB", "Zero bytes", or other; and with it
  false: "0 bytes", "0 KB", or other.

`allowedUnits` (count 0, 1, 1023, 1024, 1_500_000, 10^9, 2^40, `Int64.max`, decimal and binary)
- U10. Each single constant. With `.useBytes` alone: does the count show in full with grouping?
- U11. Combinations: `[.useKB, .useGB]`, `[.useBytes, .useMB]`, `[.useMB, .useTB]`,
  `[.useZB, .useYBOrHigher]`, `.useAll`. Which allowed unit is picked for a value between two
  allowed units (the largest not exceeding the value, or another rule), and what is used for a
  value below the smallest allowed unit (a fraction like "0.001 GB", or "Zero"-style text).
- U12. `.useZB` and `.useYBOrHigher` alone: the number of fraction digits shown for small
  values (the page shows a 0.0035 ZB-style value).
- U13. Zero with a non-empty `allowedUnits`: is the "Zero <unit>" text the one of the smallest
  allowed unit?

Fraction digits
- U14. `isAdaptive` true vs false and `zeroPadsFractionDigits` true vs false (four
  combinations) for 1_190_000_000, 1_200_000_000, 1_234_567, 1_500_000, 12_345_678,
  123_456_789, 999_000 (decimal). Settles the digits per unit, the three-significant-digit rule
  when not adaptive, and padding in each combination.
- U15. Rounding mode at the last shown digit: 1_250_000 and 1_350_000 (MB, one digit),
  1_005_000_000 and 1_015_000_000 (GB, two digits): half-even or half-up.

Parts
- U16. `includesCount` false: the unit text alone for 1, 2, 1500, 10^9; plural form or not.
- U17. `includesUnit` false: the number alone; for 0 with nonnumeric formatting on, "0" or
  "Zero".
- U18. Both false: "" for 0, 1, 10^9.
- U19. `includesActualByteCount` true for 0, 1, 999, 1000, 1500, 722_842, 10^9 and with
  `allowedUnits = .useBytes`: when the parenthetical appears, its exact text (grouping, the word
  "bytes" or "byte" for 1), and whether it appears for zero.
- U20. `includesActualByteCount` true with `includesCount` or `includesUnit` false: no effect,
  as the page says, or not.
- U21. `allowsNonnumericFormatting` true with `includesActualByteCount` true at 0: does the zero
  text win and drop the parenthetical, as the page implies?
- U22. The [ic] note's "`allowedUnits` false" read as `includesUnit`: confirmed by U18.

Context
- U23. `formattingContext` `.beginningOfSentence`, `.standalone`, `.middleOfSentence`,
  `.listItem`, `.dynamic` for 0 (the "Zero" text) and 1500: does the case of the first letter
  change ("zero KB" vs "Zero KB")?

Measurement methods
- U24. `string(from:)` with `Measurement(value:unit:)` in bytes, kilobytes, kibibytes, bits,
  nibbles, megabits: 0, 1, 1500, 1024, 0.5 bytes, 4 bits, 12 bits (1.5 bytes), -1 bytes. Is the
  value converted to bytes and formatted like `string(fromByteCount:)`; how are fractional bytes
  shown?
- U25. Very large measurements beyond `Int64`: 1e20 yottabytes with `allowedUnits = .useBytes`
  (the page's example), 1e30 bytes, `.infinity`, `.nan` bytes. Output text, or does the process
  end (then C2)?
- U26. `string(from:countStyle:)` for the same inputs in all four styles; does it follow
  `string(fromByteCount:countStyle:)` exactly for integral byte values?
- U27. Which `countStyle` the instance method uses (the receiver's, per [sm]): set `.binary`
  and format 1024 bytes.

`string(for:)`
- U28. `NSNumber` of 0, 1500, -1500, 1.5, 1e20, `Int64.max`; a Swift `Int` and `Double` bridged;
  `NSMeasurement` in bytes; a `String`, `nil`, an `NSDate`: text or `nil`. Settles how
  non-integral and out-of-range numbers are truncated.

Object behavior
- U29. `copy()` keeps every property; two fresh formatters `isEqual(_:)` or not; `description`
  is not asked (addresses vary).

UnitInformationStorage
- U30. For each of the 35 units: `(unit.converter as? UnitConverterLinear)?.coefficient` and
  `.constant`, `baseValue(fromValue: 1)`, and `Measurement(value: 1, unit:).converted(to: .bits)`;
  `UnitInformationStorage.baseUnit().symbol`.
- U31. For each of the 35 units: `symbol`, and whether two reads of the same class property give
  the same object (`===`).
- U32. Conversions across the families: 1 kibibyte to bytes (1024?), 1 kilobyte to kibibytes,
  1 byte to nibbles.

## Not probed: process ends

- C1. `string(for:)` with an `NSMeasurement` whose unit is not an information-storage unit (e.g.
  `NSMeasurement(doubleValue: 1, unit: UnitLength.meters)`): [sf] says an exception is raised,
  so the process is expected to end. Precondition: the unit's dimension is not
  `UnitInformationStorage`. Bounding probes: the same call with a `UnitInformationStorage.bytes`
  measurement (returns text, U28) and with a non-measurement object (returns `nil`). Only that the
  process ended is to be recorded, not any message.
- C2. If U25 shows the process ending for non-finite or huge measurements, record only that, with
  the finite and in-range neighbors (1e18 bytes, `Int64.max` bytes as a `Double`) as bounds.

## Implementation notes from Apple's OSS (candidates only)

[OSS-B] (non-Darwin) chooses the unit by comparing the count with powers of the base (so 1000
bytes is "1 KB" in decimal), uses "Zero KB" for zero with default units, "byte" for ±1,
adaptive digits 0/0/1/2+ for bytes/KB/MB/GB+, three significant digits when not adaptive, and
appends the grouped byte count and "bytes" in parentheses for `includesActualByteCount`. It does
not implement the measurement methods. [OSS-FS] (the format style) instead picks the unit after
rounding to the unit's precision (so 1023.95 MB is 1 GB), writes "kB" for kilobytes, spells
zero out only in some languages, and uses ICU's digital units. Which of these, if either, the
simulator's `ByteCountFormatter` follows is what U6, U9, U11 and U14 settle.
