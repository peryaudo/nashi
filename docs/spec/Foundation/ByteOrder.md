<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ByteOrder

Spec memo of Foundation's byte-order functions, constants and swapped-value structures
(PROMPT.md §7.6 step 2; queued by ADR-0241). Documentation summaries use own words. "Questions for the oracle" marks what the pages
leave open; each item is numbered (U1, U2, ...) and names the inputs and the answers a probe
must tell apart. "Oracle results" records only what a cited golden holds.

## Sources

Fetched 2026-12-18, one page at a time, more than one second apart, read as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`).

| Tag | Page |
|---|---|
| [Util] | https://developer.apple.com/documentation/foundation/byte-order-utilities (the list of the functions) |
| [Const] | https://developer.apple.com/documentation/foundation/byte-order-constants and the pages of its three constants, `ns_unknownbyteorder`, `ns_littleendian`, `ns_bigendian` |
| [Host] | https://developer.apple.com/documentation/foundation/nshostbyteorder() |
| [Fn] | The page of each of the other 34 functions; its URL is the entry's `url` in `api-docs/Foundation.json` |
| [SF] | https://developer.apple.com/documentation/foundation/nsswappedfloat and its member pages `init()`, `init(v:)`, `v` |
| [SD] | https://developer.apple.com/documentation/foundation/nsswappeddouble and its member pages `init()`, `init(v:)`, `v` |
| [CF] | https://github.com/swiftlang/swift-corelibs-foundation/blob/4056f80925f3d4c75e00c09a9f2b5d677614c1ae/Sources/CoreFoundation/include/CFByteOrder.h (Apple's official OSS; the CoreFoundation relatives, not these functions) |
| [TI] | `docs/spec/Foundation/TypeIndex.md` and its public goldens `Foundation/TypeIndex/compile_<name>` |

## Scope

- In: the 35 functions of [Util] and the two structures, moved here from `Foundation/TypeIndex`;
  the structures' members and conformances; the three constants of [Const], because [Host]
  defines its result by them. Entries are in `api-docs/Foundation.json` under the area
  `Foundation/ByteOrder`. Each entry names its compile probe: `compile_func_<name>`,
  `compile_constant_<name>`, `compile_struct_<name>`, `compile_<type>_init`,
  `compile_<type>_init_v`, `compile_<type>_v` and `compile_<type>_conforms_<protocol>`.
- Out: CoreFoundation's `CFByteOrder` family, and the older compile probes of these names under
  `Foundation/TypeIndex`, which stay where they are.

## Declarations

All are available from iOS 2.0, iPadOS 2.0, Mac Catalyst 13.0, macOS 10.0, tvOS 9.0, visionOS 1.0
and watchOS 2.0, and none is deprecated.

- [Const] `NS_UnknownByteOrder`, `NS_LittleEndian` and `NS_BigEndian` are global variables, each
  `var ...: Int { get }`.
- [Host] `func NSHostByteOrder() -> Int`.
- [SF], [SD] `struct NSSwappedFloat` and `struct NSSwappedDouble`. Each has `init()`, `init(v:)`
  and `var v`. The type of `v` is `UInt32` for the float and `UInt64` for the double. Both conform
  to `BitwiseCopyable`, `Sendable` and `SendableMetatype`, and to nothing else the pages list
  (no `Equatable`, no `CustomStringConvertible`).
- [Fn] With T one of the integer kinds `Short` (`UInt16`), `Int` (`UInt32`), `Long` (`UInt`) and
  `LongLong` (`UInt64`), five functions per kind, each from the integer type to itself:
  `NSSwapT(_ inv:)`, `NSSwapHostTToBig(_ x:)`, `NSSwapHostTToLittle(_ x:)`,
  `NSSwapBigTToHost(_ x:)`, `NSSwapLittleTToHost(_ x:)`.
- [Fn] With F one of `Float` and `Double`, and S its structure `NSSwappedF`:

| Function | From | To |
|---|---|---|
| `NSSwapF(_ x:)` | S | S |
| `NSConvertHostFToSwapped(_ x:)` | F | S |
| `NSConvertSwappedFToHost(_ x:)` | S | F |
| `NSSwapHostFToBig(_ x:)`, `NSSwapHostFToLittle(_ x:)` | F | S |
| `NSSwapBigFToHost(_ x:)`, `NSSwapLittleFToHost(_ x:)` | S | F |

## Documented behavior

- [Host], [Const] `NSHostByteOrder()` gives the byte order of the machine, as `NS_LittleEndian`
  or `NS_BigEndian`. [Const] names the third constant for an unknown order; [Host] does not count
  it among the results. No page gives a number for any of the three.
- [Fn] `NSSwapShort`, `NSSwapInt`, `NSSwapLong`, `NSSwapLongLong`, `NSSwapFloat` and `NSSwapDouble`
  always reverse the order of the bytes: first with last, second with last but one, and so on.
  The float and double forms do this to the bytes of the structure.
- [Fn] The page of `NSSwapLong` explains the reversal with four numbered bytes, the size of a
  32-bit `long`. Its Swift type is `UInt`, which is eight bytes on a 64-bit machine. The simulator
  reverses all eight bytes (U2).
- [Fn] The `Host...ToBig`, `Host...ToLittle`, `Big...ToHost` and `Little...ToHost` functions
  convert between the order of the machine and the named order. They reverse the bytes, through
  the `NSSwap` function of the same kind, only when the two orders differ. On a little-endian
  machine the `Little` functions therefore leave the bytes alone and the `Big` ones reverse them.
- [Fn] The four `NSConvert...` functions change only the type: the bytes of the number and of the
  structure are the same, and nothing is reversed. The pages add that an app has no need to call
  them itself.
- [SF], [SD] Each structure holds a floating-point number in a form that does not depend on byte
  order. The pages call its fields private, yet they list `v` and `init(v:)` as members. The
  simulator permits reading and writing `v` directly (U7).

## What official OSS says of the relatives

[CF] is about other functions and decides nothing here; it shows which answers a probe should
separate.

- The CoreFoundation enumeration of byte orders counts unknown 0, little 1, big 2 (U1).
- CoreFoundation's swapped structures also hold one unsigned integer `v` of 32 or 64 bits.
- `CFConvertFloatHostToSwapped` and its relatives do reverse the bytes on a little-endian
  machine, which is the opposite of what [Fn] says of `NSConvertHostFloatToSwapped` (U4).

## Questions for the oracle (resolved below)

Let `bits` be `bitPattern` of a `Float` or `Double`. Record integers as hexadecimal text, and
floating-point results as the hexadecimal text of their bits, since NaN does not compare equal and
-0 compares equal to 0.

- U1. The numbers of the constants. Record all three constants and `NSHostByteOrder()`, and whether
  the latter equals `NS_LittleEndian`. Answers to tell apart: 0, 1, 2 as in [CF], or others. The
  domain is these three constants; record it whole.
- U2. Width of `NSSwapLong`. Input `0x0102030405060708`: `0x0807060504030201` if all eight bytes
  are reversed; `0x0000000008070605` or `0x0102030408070605` if only the low four are, with the
  rest zeroed or kept. Ask the four conversions of `Long` with the same input.
- U3. Integer values. For each of the 20 integer functions, an input whose bytes all differ
  (`0x0102`, `0x01020304`, `0x0102030405060708`), and one with the top bit set in some bytes
  (`0x80FF`, `0x80FF017F`, `0x80FF017F00FE0240`); also 0, 1 and the type's maximum. Answers to tell
  apart: reversed or unchanged. Include applying `NSSwapT` twice, and `Big...ToHost` after
  `Host...ToBig`: both return the input if the pages hold.
- U4. Bits of the `NSConvert...` results. `NSConvertHostFloatToSwapped(1.5)` (`bits` =
  `0x3FC00000`) gives `v` = `0x3FC00000` if nothing is reversed as [Fn] says, `0x0000C03F` if
  reversed as in [CF]. For `Double`, 1.5 has `bits` `0x3FF8000000000000`, whose reversal is
  `0x000000000000F83F`. The two ways back: `NSConvertSwappedFloatToHost(NSSwappedFloat(v: 0x3FC00000))`
  and the same for `Double`.
- U5. Bits of the floating-point swaps and conversions. `NSSwapFloat(NSSwappedFloat(v: 0x01020304))`
  and `NSSwapDouble(NSSwappedDouble(v: 0x0102030405060708))`; `NSSwapHost...ToBig` and `...ToLittle`
  of 1.5, -0.0, infinity, the greatest finite and the least nonzero magnitude; `NSSwapBig...ToHost`
  and `NSSwapLittle...ToHost` of structures built from the same bits, plain and reversed. Answers
  to tell apart: `v` equal to `bits`, or to `bits.byteSwapped`.
- U6. NaN. Whether bits survive each way through a `Float` or `Double`, for a quiet NaN with a
  payload (`0x7FC12345`, `0x7FF8123456789ABC`), a negative one (`0xFFC12345`,
  `0xFFF8123456789ABC`) and a signaling one (`0x7F812345`, `0x7FF0123456789ABC`). Ask
  `NSConvertSwapped...ToHost`, `NSConvertHost...ToSwapped`, `NSSwapHost...ToBig`,
  `NSSwapHost...ToLittle`, `NSSwapBig...ToHost` and `NSSwapLittle...ToHost`. Answers to tell
  apart: bits kept; the quiet bit set (`0x7FC12345` from `0x7F812345`, `0x7FF8123456789ABC` from
  `0x7FF0123456789ABC`); the payload replaced.
- U7. The structures. `init()`: whether `v` is 0. `init(v:)` then `v`: the same number. Assigning
  `v` on a variable: the new number is read, and a copy made before keeps the old one.
  `MemoryLayout` size, stride and alignment of each (4, 4, 4 and 8, 8, 8 if the only
  field is `v`).
- U8. Text of the structures. `String(describing:)`, `String(reflecting:)`, the labels and values of
  `Mirror(reflecting:).children`, and `String(describing:)` and `String(reflecting:)` of the type,
  for `NSSwappedFloat(v: 1)` and `NSSwappedDouble(v: 1)`. Answers to tell apart: `v` shown as a
  field or hidden, and the type named bare, with `Foundation.` or with `__C.`.

## Oracle results

- [TI] A probe that imports only Foundation and names the declaration builds and runs for each of
  the 35 functions (as a function reference) and both structures (as a type): the goldens
  `Foundation/TypeIndex/compile_<name>` each record `compiled` = true. They record no value.

The following answers cite public golden names in `Foundation/ByteOrder`.

- U1. `byte_order_constants` gives unknown 0, little 1, big 2. `host_order` gives 1 and
  confirms it equals the little-endian constant.
- U2. `NSSwapLong_pattern` and `NSSwapHostLongToBig_pattern` and
  `NSSwapBigLongToHost_pattern` reverse all eight bytes, giving `0x0807060504030201`
  for `0x0102030405060708`. `NSSwapHostLongToLittle_pattern` and
  `NSSwapLittleLongToHost_pattern` preserve the input.
- U3. `NSSwapShort_pattern`, `NSSwapInt_pattern`, `NSSwapLong_pattern` and
  `NSSwapLongLong_pattern` show full-width reversal. `Short_swap_round_trip`,
  `Int_swap_round_trip`, `Long_swap_round_trip` and `LongLong_swap_round_trip`
  recover the input of both swaps. The integer conversions use the documented byte order.
- U4. `NSConvertHostFloatToSwapped_normal` and `NSConvertHostDoubleToSwapped_normal`
  give `0x3fc00000` and `0x3ff8000000000000` respectively for 1.5. The corresponding
  `NSConvertSwappedFloatToHost_normal` and `NSConvertSwappedDoubleToHost_normal`
  preserve the bits of both plain and reversed inputs.
- U5. `NSSwapFloat_pattern` and `NSSwapDouble_pattern` reverse the entire field.
  `NSSwapHostFloatToBig_limits` reverses the bits of negative zero, infinity, the
  greatest finite value and the least nonzero magnitude. `NSSwapHostFloatToLittle_limits`
  keeps them unchanged. The double conversions follow the same byte-order rule.
- U6. `NSConvertHostFloatToSwapped_nan` and `NSConvertSwappedFloatToHost_nan` preserve
  the recorded quiet, negative and signaling NaN bits. `NSSwapHostDoubleToBig_nan`
  reverses all bytes of those three double NaN patterns and `NSSwapBigDoubleToHost_nan`
  reverses them back without setting the quiet bit or changing the payload.
- U7. `NSSwappedFloat_default` and `NSSwappedDouble_default` record zero. The two
  `_init_value` goldens preserve the supplied field, including its maximum value, and
  the two `_mutating_copy` goldens show independent copies. The `_layout` goldens give
  size, stride and alignment of 4, 4, 4 for float and 8, 8, 8 for double.
- U8. The two `_description` goldens record `NSSwappedFloat(v: 1)` and
  `NSSwappedDouble(v: 1)` with `__C.` prefixed for reflection. The two `_type_description`
  goldens record the bare type name and its `__C.`-qualified name. Both `_mirror`
  goldens record a single child labeled `v` with value `1`. The structures therefore
  use imported C value types to preserve the observed layout and reflected names.

## Probe coverage

- Compile probes follow the 52 `api-docs` entries, including the typed function references,
  constant types, structure initializers, writable fields and three conformances of each structure.
- Public value probes cover all eight unspecified items. Integer conversions use distinct bytes,
  high-bit patterns, zero, one, maximum and round trips. Floating conversions record hexadecimal
  bits for normal values, signed zero, infinity, finite extremes, NaN payloads and round trips;
  the reverse conversions take both plain and byte-reversed inputs. Structure probes cover
  initialization, mutation and copying, layout, descriptions and mirror children. The host-order
  probes record the constant domain and compare the reported order with native bytes.
- The holdout repeats integer reversal, order conversions and big-order round trips, floating
  reversal and conversions (including NaN payloads), mutation of copied structures and mirror
  children with other inputs. Each of those behaviors is observed in the public set.

## Not probed

- A big-endian machine. Neither the simulator nor a Nashi target is one, so what the functions do
  there stays with the pages.
