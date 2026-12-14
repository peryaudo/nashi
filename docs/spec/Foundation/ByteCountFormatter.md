<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ByteCountFormatter

Spec memo for the class `ByteCountFormatter`, its option set `Units`, its enumeration
`CountStyle`, and the unit class `UnitInformationStorage` that its measurement methods take
(PROMPT.md §7.6 step 2, ADR-0142). Every statement is an own-words summary of the cited page or
source, or an observation from a named public golden. Public probes live under
`conformance/probes/Foundation/ByteCountFormatter/`.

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
  Confirmed by the oracle (U1).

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
  (n = 1 for kilo/kibi through 8 for yotta/yobi). The simulator uses bytes as the base (U30).
- Symbols per [OSS-U]: B, bit, nibble; kB MB GB TB PB EB ZB YB; kb Mb Gb Tb Pb Eb Zb Yb; KiB MiB
  GiB TiB PiB EiB ZiB YiB; Kib Mib Gib Tib Pib Eib Zib Yib. The public oracle records these symbols (U31). These 35 symbols and 35 coefficients form a domain no rule fully generates (the case of
  the k in kB versus Ki in KiB, "bit" and "nibble"): the probes must record every unit whole.

## Oracle answers

Names below refer to public goldens in `Foundation/ByteCountFormatter`. The recorded language is
English (`environment_language`).

- U1–U5. `units_rawValues` confirms all ten constants and the empty set. `countStyle_rawValues`
  confirms the four documented cases. `countStyle_init_rawValue` also preserves the tested
  out-of-case raw values, so Nashi represents this imported enumeration as a raw-valued type.
  The `default_*` probes confirm the documented defaults. `allowedUnits_unknown_bits` preserves
  bit 20 and reads back the low 32 bits of `UInt.max`. `set_formattingContext` preserves each case.
- U6–U8, U15. `small_counts_*`, `near_mega_*`, `large_counts_*`, and `unit_carry_*` show
  radix 1000 for file and decimal and radix 1024 for memory and binary. Bytes are singular at
  ±1. Output uses grouping and a space before the unit. Above bytes, rounding can carry into
  the next unit before the exact radix boundary. `rounding_half_mega`, `rounding_half_giga`
  and `rounding_half_nonadaptive` show ties away from zero. `negative_counts_*`, `int64_min`,
  `int64_min_plus_one` and `class_method_int64_extremes` show signed magnitude formatting
  through the signed 64-bit endpoints with automatic unit selection. In `allowed_useKB`, binary formatting of
  `Int64.max` gives 9,007,199,254,740,991 KB.
- U9–U13. `allowed_use*` and `allowed_combo_*` show the largest eligible unit or the
  smallest allowed unit below its threshold. `allowed_small_below_unit` shows signed rounded
  zero for a nonzero count. `zettabyte_digits` shows up to two fractional digits in ZB.
  `zero_allowed_units` shows “Zero bytes” for bytes alone and the tested bytes/MB mask, and
  “Zero KB” for the other tested masks. `zero_allowed_units_numeric` uses the smallest allowed
  unit, including bytes for defaults. The word form can name a unit outside the mask.
- U14. `adaptive_*_pad_*` shows adaptive precision of 0 digits for bytes and KB, 1 for MB,
  and 2 from GB upward, with trailing zeros when requested. The nonadaptive results for
  values at or above one use two digits below 10, one below 100, and none from 100 upward.
- U16–U23. `count_excluded*` shows the unit alone and `unit_excluded*` the number alone,
  including at zero. Contrary to the documented empty result, `parts_both_excluded` and
  `parts_both_excluded_actual_bytes` show full output when both flags are false. The
  `actual_bytes_*` probes show the exact grouped byte total for scaled nonzero values when
  both parts are shown, even when the scaled value represents the exact amount. No
  parenthetical is shown for word-form zero or when the main unit is bytes.
  `archive_formats_alike` shows “0 KB (0 bytes)” when zero is numeric, KB is the smallest
  allowed unit, and the actual byte count is enabled. Each tested formatting context produces the
  same capitalization (`context_value`, `context_zero`, `context_zero_numeric`,
  `context_zero_without_count`).
- U24–U27. `measurement_bytes`, `measurement_bits`, `measurement_fractional_bytes`,
  `measurement_megabits`, and `measurement_kilobytes_kibibytes` show conversion to bytes and
  truncation toward zero. The class method matches integer formatting for the sampled integral
  values (`measurement_class_matches_byte_count`). Receiver settings apply
  (`measurement_uses_receiver_settings`, `measurement_uses_receiver_style`).
  `measurement_int64_max_double`, `measurement_1e30_bytes`, and `measurement_yotta_useBytes`
  show that finite measurements outside the integer range can still be formatted.
  `measurement_infinity`, `measurement_negative_infinity`, and `measurement_nan` show
  “+∞ bytes”, “-∞ bytes”, and “NaN bytes”. `measurement_nonfinite_without_count` shows
  “bytes” for all three values. `measurement_nonfinite_without_unit` shows “+∞”, “-∞”, and “NaN”.
- U28. `string_for_fractions` shows truncation toward zero. `string_for_huge_number`
  shows “9.22 EB” for the tested out-of-range positive NSNumber. `string_for_nsmeasurement`
  and `string_for_uses_settings` show information-storage measurements in the receiver's
  settings. `string_for_swift_numbers` shows bridging of Swift numeric values and
  `string_for_other_objects` shows nil for the four tested unsupported inputs.
- U29. `copy_keeps_properties`, `copy_formats_alike`, and `copy_is_independent` show that
  copy retains all nine settings in an independent object. `equality_fresh_formatters`
  shows identity equality for fresh instances.
- U30–U32. `storage_coefficients` and `storage_base_values` record all 35 coefficients and
  zero offsets. Contrary to [UIS] and [OSS-U], `storage_base_unit` and `storage_equality`
  identify bytes as the base on the simulator. Coefficients are therefore in bytes.
  `storage_symbols` records the full symbol domain, and `storage_identity` shows the
  predefined instances are reused. `storage_cross_family` and `storage_arithmetic` show
  cross-family conversion and arithmetic in the byte base unit.

- `archive_keeps_properties` shows that a nonsecure keyed archive decodes to a distinct
  formatter and retains all nine settings. `archive_formats_alike` shows the same output
  before and after decoding. `archive_secure_coding` shows that requiring secure coding
  rejects the formatter.
- In `binary_limit_kb_positive`, all sampled results match truncation of the exact byte
  count divided by 1024. In `binary_limit_kb_negative`, all sampled counts near
  `Int64.min` produce the same positive “9,007,199,254,740,992 KB”. In
  `binary_limit_larger_units`, the sampled positive MB and GB results round to one
  and two fractional digits respectively, including carries to the next whole value.

## Binary rounding at large counts

- `binary_limit_kb_halves_positive` and `binary_limit_kb_halves_negative` show
  rounding away from zero at the sampled half steps from 2^30 through 2^49 KB.
  One byte below the half step also rounds away from zero in the samples from
  2^43 through 2^49 KB, where conversion to a double can erase that difference.
- From the samples near 2^50 KB through the signed endpoints, positive results
  match the exact integer quotient. Negative results match dividing the unsigned
  bit pattern by 1024 and then converting that quotient to a double. This also
  accounts for the repeated positive output in `binary_limit_kb_negative`.
  See `binary_limit_kb_halves_*`, `binary_limit_kb_quarter_*`,
  `binary_limit_kb_far_*`, and `binary_limit_kb_positive`.
- The sampled nonadaptive MB results around 2^62 bytes and near the signed
  endpoints retain their signs and match rounding the scaled double to the
  nearest whole MB with ties away from zero. See `binary_limit_mb_quarter_*`
  and `binary_limit_mb_nonadaptive_*`.
- `binary_limit_kb_transition_positive` and `binary_limit_kb_transition_negative`
  show the quotient behavior on both sides of ±2^60 and ±2^61 bytes. For example,
  one byte below either positive power formats as one KB below the power's value.
- `binary_limit_kb_cutoff_positive` and `binary_limit_kb_cutoff_negative` locate
  the transition for whole binary KB. With a remainder of 768 bytes, the last
  quotient that rounds is 999,999,999,999,999 KB for both signs. Around
  ±(10^15 × 1024) bytes, the results already use the quotient path one byte before
  the exact boundary. The sampled transition is consistent with comparing the
  magnitude after conversion to Double against 10^15 KB, then dividing the
  original integer on the quotient path. For example, one byte below the
  positive boundary formats as “999,999,999,999,999 KB”. Its negative
  counterpart formats as “17,014,398,509,481,984 KB”.

## Answers on unnamed values, small quotients and coders

- U33, a count style that no case names. `unknown_style_four`, `unknown_style_negative`,
  `unknown_style_max` and `unknown_style_class_method` show the decimal radix for the sampled
  styles. Raw value 4 reads back as 4; the negative value of `unknown_style_negative` and
  `Int.max` both read back as -1. In `unknown_style_upper_bits`, assigning either 1 or 2³² + 1
  to the instance property reads back as 1 and uses the binary radix. The class byte-count
  method uses the binary radix for 1 and the decimal radix for 2³² + 1.
- U34, unnamed bits and part of `useYBOrHigher`. `mask_unknown_bit*` show that bit 20 alone
  formats the sampled counts as automatic selection does, and that bit 20 with `useMB` formats
  them in MB. `mask_partial_yb_*` show that bit 8 or bit 9 alone gives “0 YB” for the sampled
  counts, and that bit 9 with `useKB` gives KB. With the word form on, zero is “Zero KB” in
  every sampled mask.
- U35, nonadaptive precision below one of the smallest permitted unit. `nonadaptive_below_*`
  show three significant digits in KB, MB and binary GB, with trailing zeros only when
  padding is requested. 999,999 bytes in padded MB is “1.000 MB”.
  In `archive_apple_layout_decodes`, nonadaptive padded MB uses no fraction digits
  for exact zero, giving “0 MB (0 bytes)”.
- U36, coders. `coder_encode_keyed_default` shows that a default formatter writes no value.
  `coder_encode_keyed_changed` shows the keys, with every setting changed: the Booleans
  `NSActual`, `NSNoAdaptive`, `NSNoCount`, `NSNoNonnumeric`, `NSNoUnit`, `NSZeroPad` and the
  `Int32` values `NSFormattingContext`, `NSKBSize`, `NSUnits`. `coder_decode_keyed_empty`
  shows that a coder holding none of them is asked for all nine and yields a formatter with
  the default settings. `archive_keys` shows the class name `NSByteCountFormatter` and only
  the changed settings' keys. These are the facts Apple-archive interoperability rests on.
  Nashi also accepts the earlier Nashi key layout when reading a keyed archive. An unkeyed
  coder ends the process ("Ended the process").
- Decoding an archive in Apple Foundation's layout. `archive_apple_layout_decodes` reads an
  XML keyed archive written out by hand with the class names, keys and values of that layout
  (not bytes captured from Apple Foundation) and records the settings and output.
  `archive_apple_layout_matches` records the class chain the archiver writes and whether its
  class chain and formatter entry equal the hand-written ones. Both match in the
  simulator's golden, which records the chain as `NSByteCountFormatter`, `NSFormatter`,
  `NSObject`.

- `coder_encode_keyed_binary_mb` records only `NSNoAdaptive` (true), `NSKBSize` (3),
  and `NSUnits` (4). `coder_unkeyed_before_encode` and
  `coder_unkeyed_before_decode` show that creating an unkeyed coder and formatting a
  count make no coder requests. The results are “1.5 MB” and “1.6 MB”, respectively.

## Awaiting the oracle

- U33, the class measurement method with a style whose upper bits are set:
  `measurement_class_method_upper_bits` compares raw values 1 and 2³² + 1 at byte values where
  the decimal and binary radices give different text.
- U14, numeric zero with adaptive precision and padding enabled:
  `adaptive_zero_numeric_padded` formats zero in MB with the word form off.

## Ended the process

Each case below ended the oracle host's process (`nashi-probe-author.md` R64) with an
`NSInvalidArgumentException` whose reason is that the formatter needs a keyed archiver. The
probe was removed. Precondition for both: the coder's `allowsKeyedCoding` is true.

- `encode(with:)` on a `ByteCountFormatter` with `countStyle` `.binary`, `allowedUnits`
  `.useMB` and `isAdaptive` false, given an `NSCoder` subclass whose `allowsKeyedCoding` is
  false (probe `coder_encode_unkeyed`, removed). Bounded by `coder_unkeyed_before_encode` (one
  step short: the same formatter and coder, no call), `coder_encode_keyed_binary_mb` (the same
  formatter, a keyed coder) and `coder_encode_keyed_default`.
- `init(coder:)`, given an `NSCoder` subclass whose `allowsKeyedCoding` is false and whose
  decoding methods would yield only zeros and nil (probe `coder_decode_unkeyed`, removed).
  Bounded by `coder_unkeyed_before_decode` (one step short: the coder is made, no call) and
  `coder_decode_keyed_empty` (the same values from a keyed coder).

## Not probed

- Number formatting and unit labels in other locales. The class page [C] lists no locale
  setting, and a probe may not depend on or change the host's defaults (R20), so output is
  observed only in the recorded English (`environment_language`).
- [sf] documents an exception for an NSMeasurement whose unit is outside
  `UnitInformationStorage`. Test 1 meter, 1 byte, and a non-measurement object.
