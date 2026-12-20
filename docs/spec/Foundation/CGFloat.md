<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CGFloat

Spec memo for the structure `CGFloat` (PROMPT.md §7.6 step 2). Every statement is an own-words
summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each
such item names the public probe that asks the oracle. Probe names are relative to
`conformance/probes/Foundation/CGFloat/`.

The area was opened from a review finding on `Foundation/JSONEncoder`: that area's
`float_cgfloat_infinity` encodes one infinite `CGFloat`, and the type itself, which the iOS SDK
reaches through `import Foundation`, had `api-docs` entries but no memo and no probes.

## Sources

Fetched 2026-12-08 from developer.apple.com (the DocC data of each page), one page at a time;
[F80] and [DI] fetched 2026-12-13, with [SL] from Apple's official OSS.

| Tag | Page |
|---|---|
| [C] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct |
| [CSC] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/customstringconvertible-implementations |
| [CR] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/customreflectable-implementations |
| [H] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/hashable-implementations |
| [FL] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/init(floatliteral:) |
| [IL] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/init(integerliteral:) |
| [S] | https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct/strideable-implementations |
| [BFP] | https://developer.apple.com/documentation/swift/binaryfloatingpoint |
| [FP] | https://developer.apple.com/documentation/swift/floatingpoint |
| [F80] | https://developer.apple.com/documentation/swift/binaryfloatingpoint/init(_:)-1nijh |
| [DI] | https://developer.apple.com/documentation/swift/double/init(_:)-7ag2w |
| [SL] | https://github.com/swiftlang/swift/blob/swift-6.4.3-RELEASE/stdlib/public/core/FloatingPoint.swift |

Where [C] has a page of its own for a member, the member's `api-docs` entry cites that page and
takes its declaration from it: `init(floatLiteral:)` [FL] (whose parameter is
`CGFloat.NativeType`), `init(integerLiteral:)` [IL], `advanced(by:)` and `distance(to:)` [S],
`description` [CSC], `customMirror` [CR], `hash(into:)` and `hashValue` [H], and the members
[C] lists directly. [C] has no member page for any other requirement of its conformances (its
"Default Implementations" lists only the six collections cited above); the entries of those
members carry `requirementOf` and cite the protocol page that states the requirement ([FP],
[BFP], `Numeric`, `SignedNumeric`, `AdditiveArithmetic`, `Strideable`, `Equatable`,
`Comparable`, `Encodable`, `Decodable`). Each such declaration is the requirement as that page
states it with `Self` written `CGFloat`, and its associated types bound as the oracle records
them in `type_aliases`: `RawSignificand` and `RawExponent` `UInt`, `Exponent` `Int`,
`Magnitude` and `Stride` `CGFloat`. Their availability is [C]'s, except for `init(_: Float80)`
(see "Scope").

## Scope

In this area: the 97 `api-docs/CoreGraphics.json` entries of `CoreGraphics/CGFloat` (the struct, its conformances,
type aliases, initializers, properties, operators and methods). The public probes retain their
`Foundation/CGFloat` paths and target-area listing. Three were added with this memo
because [C] and [H] name them: `CGFloat:CVarArg`, `CGFloat.hashValue`, and
`CGFloat.init(nan:signaling:)`. Three more were added when `convert_implicit_double` got its
golden: `Double.init(_:)` taking a `CGFloat`, which the page
https://developer.apple.com/documentation/swift/double/init(_:)-7ag2w lists among `Double`'s
initializers (iOS 2.0), and the `CVarArg` requirements `CGFloat._cVarArgEncoding` and
`CGFloat._cVarArgAlignment`, cited from the Swift standard library's `VarArgs.swift` (Apple's
official OSS) because Nashi declares them publicly. `Double.init(_:)` names the compile probe
`compile_Double_init_CGFloat`: it binds `Double.init(_:)` to
`(CGFloat) -> Double` and records `compiles` true, like `compile_init_CGFloat`. [DI] gives the
declaration `init(_ value: CGFloat)` and availability iOS 2.0, iPadOS 2.0, Mac Catalyst 2.0,
macOS 10.0, tvOS 9.0, visionOS 1.0, watchOS 1.0, as the entry states. The two `_cVarArg`
entries cite OSS, not a documentation page, and name no compile probe.

Not in this area:

- `init(_: Float80)`: its own page [F80] names macOS (from 10.10 for the protocol requirement)
  and no other platform, and the standard library source [SL] declares the requirement only
  for i386 and x86_64 targets outside Windows and Android. iOS devices and the simulator on
  Apple silicon are arm64, so it is not an iOS API. Its `api-docs` entry cites [F80], states
  macOS 10.0 ([C]'s, since the member exists wherever `CGFloat` and `Float80` both do) and `null`
  for every other platform, so `tools/api-coverage` does not count it as current, and names no
  compile probe. This memo writes no Nashi declaration for it.
- `init(_: NSNumber)`, `init(exactly:)`, `init(truncating:)` of [C]: NSNumber bridging, for the
  NSNumber area (M4, needs the Objective-C layer).
- The conformances to `Animatable`, `VectorArithmetic` (SwiftUI) and
  `CVAttachmentValueRepresentable` (CoreVideo) [C]: those frameworks' areas.
- `CGPoint`, `CGSize`, `CGRect` and the rest of the geometry types [C, See Also]: their own areas.

## Documented behavior

Type [C]
- The basic floating-point scalar of Core Graphics. On 64-bit builds it is an IEEE 754 double,
  equivalent to `Double`; on 32-bit builds a single-precision value equivalent to `Float`. Every
  iOS simulator Nashi matches is 64-bit, so `NativeType` is `Double`, `RawExponent` is `UInt`,
  and `Exponent` is `Int`. `RawSignificand` is `UInt`, not `Double`'s `UInt64`: the oracle
  records `"UInt"` for the alias (`type_aliases`, `RawSignificand`) and for the type of
  `significandBitPattern` (`type_of_members`), so `api-docs` declares `significandBitPattern`,
  `init(sign:exponentBitPattern:significandBitPattern:)` and the alias with `UInt`.
- `native` is the stored value of type `NativeType`; `bitPattern` / `init(bitPattern:)` give and
  take the raw bits as `UInt`.
- `init()` gives zero [C].
- Available from iOS 2.0; nothing is deprecated.

Floating-point members [FP], [BFP]
- The protocols define the IEEE 754 semantics of the arithmetic operators, `round(_:)` with its
  six rules, `formRemainder(dividingBy:)` (remainder of the division rounded to nearest, ties to
  even), `formTruncatingRemainder(dividingBy:)` (rounded toward zero), `formSquareRoot()`,
  `addProduct(_:_:)` (one rounding), the classification properties, `ulp`, `nextUp`, `binade`,
  `significandWidth`, the constants, and the comparison predicates, where NaN is unordered and
  unequal to everything including itself, and `-0 == 0`.
- `init(sign:exponent:significand:)` gives `significand * 2^exponent` with the sign flipped for
  `.minus`; `init(sign:exponentBitPattern:significandBitPattern:)` assembles the encoding.

`description` [CSC], `customMirror` [CR], `hashValue` / `hash(into:)` [H]
- Only that they exist: a textual representation, a mirror reflecting the instance, a hash. No
  page says what text, which mirror, or how the hash relates to the native value's.

`Codable`
- [C] lists `Encodable` and `Decodable` and nothing else; how a value is written and read is
  unspecified.

## Unspecified: confirm with a probe

Each item names the public probe whose inputs make the possible answers come out differently
(`nashi-probe-author.md` R59), and the value that tells them apart.

- Text of `description` for a whole number: the native's `"1.0"`, or `"1"`:
  `description_one` (`description`). The shortest text that reads back, `"0.1"`, or a longer
  one: `description_tenth`. Infinities, NaN, signed NaN and the signaling NaN (`"inf"`, `"nan"`,
  `"-nan"`, `"snan"` as `Double` writes them, or other spellings): `description_nonfinite`.
  Whether it equals `Double`'s for a spread of values: `description_matches_double` (`equal`).
- What `String(reflecting:)`, interpolation, `print` and `debugPrint` write, as the type lists no
  `CustomDebugStringConvertible`: `description_forms`.
- The mirror: no children like the native `Double`'s, or a child holding `native`; display style;
  subject type `CGFloat` or `Double`: `mirror_children` (`count`, `displayStyle`),
  `mirror_subject_type` (`reflecting`, `customMirror`), and what `dump` writes through it:
  `mirror_dump`.
- Whether a value hashes as its native `Double` does: `hash_equal_to_double` (within one
  process; the hash values themselves are seeded per process and never recorded). Whether `0`
  and `-0` hash alike: `hash_zero_signs`. Whether `AnyHashable` of a `CGFloat` equals that of the
  same `Double` or `Int`: `hash_anyhashable`.
- The module in the qualified type name (`CoreGraphics.CGFloat`, `CoreFoundation.CGFloat`,
  `Foundation.CGFloat`): `type_reflecting_name` (`reflecting`).
- `init(from:)`: whether it reads a JSON number through `Double` or through `Float`
  (`decode_tenth` and `decode_beyond_float`, `bits`), whether it reads an integer
  (`decode_integer`), and whether `JSONDecoder`'s non-conforming float strategy reaches it
  (`decode_nonconforming_strings`, `error` and `bits`).
- `encode(to:)`: whether `JSONEncoder` writes the text it writes for the native `Double`:
  `encode_tenth` (`json`), `encode_matches_double` (`equal`).
- Through a `Decoder` and an `Encoder` of the probe's own (not the JSON coders): which primitive
  `init(from:)` asks a single-value container for, and whether it asks for `Float` after a
  `DecodingError.typeMismatch` on `Double`, and what it rethrows: `decode_custom_decoder_accepts_all`,
  `_refuses_double`, `_refuses_float`, `_refuses_both` (`calls`, `value`, `error`); which
  container kind and primitive `encode(to:)` writes: `encode_custom_encoder_calls` (per value).

## Oracle answers

What the oracle run of 2026-12-08 recorded for the "Unspecified" items above (the public
golden named after each answer):

- `description` is the native `Double`'s for every value probed: `"1.0"` (`description_one`),
  `"0.1"` (`description_tenth`), all equal (`description_matches_double`). The non-finite values
  write `"inf"`, `"-inf"`, and `"nan"` for NaN, negated NaN and the signaling NaN alike
  (`description_nonfinite`). `String(describing:)`, `String(reflecting:)`, interpolation,
  `print` and `debugPrint` all write `0.1` (`description_forms`).
- The mirror is the native's: no children, no display style, no superclass mirror
  (`mirror_children`), subject type `Double` both through `Mirror(reflecting:)` and
  `customMirror` (`mirror_subject_type`), and `dump` writes `- 1.5\n` (`mirror_dump`).
- A value hashes as its native `Double` does (`hash_equal_to_double`), `0` and `-0` hash alike
  and make one set member (`hash_zero_signs`), and an `AnyHashable` of a `CGFloat` is equal to
  that of the same `CGFloat` only, not of the same `Double` or `Int`, with base type `CGFloat`
  (`hash_anyhashable`).
- The qualified type name is `CoreGraphics.CGFloat` and the plain one `CGFloat`
  (`type_reflecting_name`), though the documentation files the page under Core Foundation
  ([C]). The array type is `Swift.Array<CoreGraphics.CGFloat>` (`type_reflecting_values`).
- `init(from:)` reads a JSON number through `Double`: `0.1` keeps `Double`'s bits
  (`decode_tenth`), 16777217 and 2^53 are exact (`decode_beyond_float`), an integer `1` reads
  as `1.0` (`decode_integer`), and `JSONDecoder`'s non-conforming float strategy reaches it,
  reading `inf`, `-inf` and a number without an error (`decode_nonconforming_strings`).
- `encode(to:)` writes the native's text: `[0.1]` (`encode_tenth`), equal to `Double`'s for
  every value probed (`encode_matches_double`).
- With the custom decoder, `init(from:)` requests a single-value container and reads a
  `Double` (`decode_custom_decoder_accepts_all`, `decode_custom_decoder_refuses_float`).
  When that read throws a type mismatch, it propagates the error after the same two calls
  (`decode_custom_decoder_refuses_double`, `decode_custom_decoder_refuses_both`).
  With the custom encoder, `encode(to:)` requests a single-value container and writes a
  `Double` for each probed input (`encode_custom_encoder_calls`).
- `compile_typealias_RawSignificand`, `compile_significandBitPattern` and
  `compile_init_sign_exponentBitPattern_significandBitPattern` first bound the members with
  `UInt64` and got no golden. Bound with `UInt`, the type `type_aliases` and `type_of_members`
  record, the later oracle run of 2026-12-08 compiled all three: `RawSignificand` is `UInt`
  (`compile_typealias_RawSignificand`), `significandBitPattern` is get-only
  (`compile_significandBitPattern`, `writable` false), and
  `init(sign:exponentBitPattern:significandBitPattern:)` takes a `UInt` significand
  (`compile_init_sign_exponentBitPattern_significandBitPattern`). Nashi passes the three.

- The compiler converts a `CGFloat` to a `Double` and back where the context asks for the other
  type, in initializations, arguments and mixed arithmetic, without changing the bits
  (`convert_implicit_double`: `asDouble`, `argument`, `argumentBack` 4591870180066957722,
  `backBits` 4599075939470750515, `sumBits` and `mixedBits` 4599075939470750516, `equal` true).
  On Linux the compiler applies the conversion to Nashi's `CGFloat` too, but it
  builds it from a non-generic `Double.init(_: CGFloat)` and reports the standard library's
  `Double` as broken when that is missing; Nashi declares it, and the probe passes.

Implementation on the target:

- The qualified name was `Foundation.CGFloat` before the CoreGraphics module existed. The
  build now compiles the existing structure into `CoreGraphics` and Foundation re-exports it.
  `make conform FILTER=Foundation/CGFloat` on 2026-12-18 reported 209/209 public probes
  passing and 10/10 regression cases passing, including the two reflected-name probes.
  The 94 documentation-backed entries available on iOS retain their passing compile probes.

## Not probed

- `init(_: Float80)`, see "Scope": not an iOS API, so no probe asks the oracle about it.
- `Int(cg)` of NaN, infinities and out-of-range values: it ends the process, so only in-range values are recorded; `Int(exactly:)` covers the non-finite inputs.
- The exact hash values, which are seeded per process (PROMPT.md §7.1); only equalities of
  hashes within one run are recorded.
- `dump` of a struct that holds a `CGFloat`: its first line names the probe host's module, which
  differs between the oracle app and Nashi's host. `mirror_in_struct` reads the child instead.
- The `CVarArg` encoding itself: only what `String(format:)` prints is recorded.

## Probes

258 probes: 209 public and 49 holdout (19.0%). The oracle golden for
`compile_Double_init_CGFloat` records `compiles` as true.

| Group | Public | Holdout | What |
|---|---|---|---|
| `compile_*` | 94 | 0 | one per `api-docs` entry with a compile probe |
| `description_*` | 9 | 4 | `description` and the printing forms |
| `mirror_*` | 5 | 2 | `customMirror`, `Mirror(reflecting:)`, `dump` |
| `hash_*` | 7 | 4 | `hashValue`, `hash(into:)`, sets, dictionaries, `AnyHashable` |
| `type_*` | 6 | 1 | type names, aliases, layout, bit counts |
| `decode_*` | 18 | 6 | `init(from:)` through `JSONDecoder` |
| `encode_*` | 9 | 4 | `encode(to:)` through `JSONEncoder` |
| `init_*` | 13 | 5 | every initializer and the literals |
| `native_*` | 3 | 1 | `native` |
| `constants_*` | 2 | 0 | the static constants |
| `properties_*` | 11 | 5 | classification and parts of one value per probe |
| `arithmetic_*` | 14 | 9 | operators, `negate`, `magnitude`, rounding, remainders, roots |
| `compare_*` | 6 | 3 | `==`, `<`, the predicates, sorting, `min`/`max` |
| `stride_*` | 5 | 3 | `distance(to:)`, `advanced(by:)`, strides, ranges |
| `cvararg_*` | 2 | 2 | `String(format:)` |
| `convert_*` | 5 | 0 | out of CGFloat: `Double(cg)`, `Float(cg)`, `Int(cg)`, `Int(exactly:)`, the implicit CGFloat/Double conversion |

- A compile probe binds the member to a function type, a key path or a local generic function
  with the documented types and records one value. A property's compile probe records whether
  its key path is writable, which tells `let`/get-only from `var`.
- Values are recorded as their bit pattern (`UInt`, exact) and, for reading, as the text of the
  `Double` with those bits, so that no `CGFloat` method decides what a probe outside the
  `description_*` group records.
- Every member has at least three probes counting the compile probe (a normal case, a boundary:
  zeros, subnormals, infinities, NaN, the limits; an interaction: a member through a coder, a
  collection, `String(format:)`, a stride); `tools/api-coverage Foundation` lists none of the
  area under fewer than three.
- The holdout repeats behaviors of the public groups with other inputs
  (`nashi-probe-author.md` R60); the table gives its counts only.
- No probe depends on the clock, locale, time zone, network or file system; `String(format:)` is
  called without a locale.

## First app report coverage

For the first app's iOS target, `CGFloat.init(_:)` coverage must consider only
inventory overloads available on iOS. The `Float80` overload's `iOS: null`
entry follows [F80] as described in Scope and supplies no iOS compile witness.
The report generator currently includes its null compile probe in the set of
required witnesses, producing a partial verdict. Filter platform-unavailable
inventory entries before aggregating declaration and compile coverage for the
iOS report, retaining the macOS declaration in the inventory.

The three calls in the pinned first-app sources are `CGFloat(0)` in
`SystemEventsHandler.swift` and conversions of `allCases.count - 1` and
`allCases.firstIndex(of: self) ?? 0` in the dependency's `GeneralHelpers.swift`.
Each argument has type `Int`. `Foundation/CGFloat/compile_init_Int` binds the
`(Int) -> CGFloat` overload and is listed in `conformance/PASSING.txt`. No new
oracle probe is needed for this report correction.
