<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreFoundation/Basics

Spec memo for five functions of Core Foundation over the values Nashi's Core Foundation names stand for
(ADR-0266, ADR-0282): `CFGetTypeID`, `CFBooleanGetTypeID`, `CFDataGetTypeID`, `CFDataGetLength` and
`CFDataGetBytePtr`, with `CFTypeRef`. Other functions, the run loop and the string functions are not part
of this area. Documentation is summarized in our own words.

## Sources

Fetched 2026-12-22, one page at a time. `CF` is https://developer.apple.com/documentation/corefoundation.

| Tag | Page |
|---|---|
| [get] | CF/cfgettypeid(_:) |
| [bool] | CF/cfbooleangettypeid() |
| [dtype] | CF/cfdatagettypeid() |
| [len] | CF/cfdatagetlength(_:) |
| [ptr] | CF/cfdatagetbyteptr(_:) |
| [B] | CF/cfboolean |
| [D] | CF/cfdata |
| [ref] | CF/cftyperef |
| [OSS] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFData.c |

## Documented behavior

- `CFTypeRef` is `AnyObject`; every Core Foundation opaque type is one [ref]. Its inventory entry belongs
  to `CoreGraphics/ColorSpaces`; this module shows the same declaration.
- `CFGetTypeID` answers an identifier of the opaque type an object belongs to, to be compared with the
  answer of that type's `...GetTypeID` function. The numbers may differ between releases and platforms,
  so only equalities between them carry meaning [get].
- `CFBooleanGetTypeID` answers the identifier of `CFBoolean` [bool], the type that wraps a Boolean in
  property lists and collections [B].
- `CFDataGetTypeID` answers the identifier of `CFData`; a `CFMutableData` has the same one [dtype].
- `CFDataGetLength` answers the number of bytes of the data [len].
- `CFDataGetBytePtr` answers a read-only pointer to the data's own bytes; the page promises that it is a
  pointer to the internal storage, not to a temporary [ptr]. Apple's source returns the object's stored
  bytes without copying, and asks an `NSData` passed across the bridge for its `bytes` [OSS].
- `CFData` is toll-free bridged with `NSData`, subclasses included [D].
- All five are declared with implicitly unwrapped parameters and results where a pointer or object is
  involved: `CFTypeRef!`, `CFData!`, `UnsafePointer<UInt8>!` [get], [len], [ptr].

## Oracle answers already recorded

The probes of `ImageIO/ImageSource` record a number of a property dictionary as a JSON Boolean exactly
when `CFGetTypeID(number) == CFBooleanGetTypeID()`, and as a JSON number otherwise. The goldens in
`conformance/goldens/ImageIO/ImageSource/` record:

- `properties_png_gray_alpha.json`: `HasAlpha` is Boolean `true`; `InterlaceType` 0 is a number.
- `properties_png_palette.json`: `IsIndexed` is Boolean `true`.
- `properties_png_mono.json`: `Depth` 1 is a number, so a number of value 1 is not told as a Boolean.

## Requirements on the target

- The names keep their present underlying types: `CFData` is `Data`, `CFDictionary` is
  `[AnyHashable: Any]`, `CFTypeRef` is `AnyObject` (ADR-0266). A value reaches `CFGetTypeID` through
  `as CFTypeRef`, which on the target bridges a `Data` to an `NSData`, a `Bool` to an `NSNumber`.
- A number that stands for a Boolean, including a Swift `Bool` taken out of a dictionary after
  `as NSDictionary`, has the identifier `CFBooleanGetTypeID()`; other numbers do not, whatever their value.
- A `Data` bridged to an object has the identifier `CFDataGetTypeID()`.
- The pointer of `CFDataGetBytePtr` stays valid and shows the data's bytes as long as the caller holds the
  value, not only during the call. Existing probes call it on the value of `CGDataProvider.data` and read
  through the pointer afterwards. A pointer obtained inside a `withUnsafeBytes` closure does not satisfy
  this by itself: it is only promised for the closure's duration.
- Since `CFData` is a value type here, a `CFData` passed to `CFGetTypeID` without `as CFTypeRef`
  compiles with Apple's SDK but not on the target. `CoreFoundation/TypesTrial` decides the types.

## Unspecified: confirm with a probe

Record only comparisons and values, never the numeric type identifiers.

- U1. Identifiers: whether `CFBooleanGetTypeID()` and `CFDataGetTypeID()` differ, and whether each equals
  its own second call.
- U2. Which numbers count as Boolean: for `kind == CFBooleanGetTypeID()` record `true`, `false`,
  `NSNumber(value: true)`, `NSNumber(value: false)`, `NSNumber(value: Int8(1))`, `NSNumber(value: Int8(0))`,
  `NSNumber(value: UInt8(1))`, `NSNumber(value: 1)`, `NSNumber(value: 1.0)`.
- U3. Booleans that went through containers: a `Bool` and an `Int` in `[String: Any]` read back after
  `as NSDictionary` and after `as CFDictionary`; `true` and `1` parsed by `JSONSerialization`.
- U4. Data identifiers: whether `Data`, `NSData` and `NSMutableData`, empty and not, passed as `CFTypeRef`,
  all answer `CFDataGetTypeID()`; whether a string, a number and a dictionary do not.
- U5. Length: empty data, 1 byte, 14 and 15 bytes, 10,000 bytes, and a `Data` slice whose `startIndex` is
  not 0 (length and first byte through the pointer).
- U6. The pointer of empty data: whether it is nil, for `Data()`, `NSData()` and `NSMutableData()`.
- U7. The pointer's lifetime and identity, for 1, 14, 15 and 10,000 bytes: whether two calls on one held
  value give one address; whether the bytes read through the pointer are unchanged after the function that
  made the call has returned and further data objects have been allocated.
- U8. An `NSMutableData` passed as `CFData` and then appended to: the length and bytes before and after.
  Apple's type is a reference; the target's `Data` value is a copy, so a difference is expected.

## Not probed

- A nil argument: the signatures allow writing it, and no source here states what happens.
- The identifier of an object that is no Core Foundation value.
