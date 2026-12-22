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
- A `CFData` passed to `CFGetTypeID` without `as CFTypeRef` compiles with Apple's SDK and must on the
  target. `CoreFoundation/TypesTrial` decides the types.

## Unspecified, answered by the oracle

Each name is a probe of `conformance/probes/CoreFoundation/Basics/`.

- U1. `CFBooleanGetTypeID()` and `CFDataGetTypeID()` each equal their own second call and differ from each
  other (`type_id_constants`).
- U2. `true`, `false` and the numbers made from a `Bool` are Boolean; numbers made from `Int8`, `UInt8`,
  `Int` and `Double` of value 1 or 0 are not (`boolean_swift_literals`, `boolean_nsnumber_bool`,
  `boolean_byte_numbers`, `boolean_wide_numbers`).
- U3. A Boolean stays one through `NSDictionary`, `CFDictionary`, JSON parsing and a binary property list,
  and an integer does not become one (`boolean_after_nsdictionary`, `boolean_after_cfdictionary`,
  `boolean_json_parsed`, `boolean_property_list_parsed`).
- U4. `Data`, `NSData` and `NSMutableData`, empty or not, answer `CFDataGetTypeID()`; a string, a number, a
  Boolean, a dictionary and an array do not (`data_type_id_swift_data`,
  `data_type_id_foundation_objects`, `data_type_id_other_values`).
- U5. The length is the number of bytes, also of a slice, whose pointer shows the slice's bytes
  (`length_empty_and_one`, `length_fourteen_and_fifteen`, `length_ten_thousand`, `length_of_slice`,
  `length_of_foundation_objects`).
- U6. The pointer of `Data()` and `NSData()` is nil, that of an empty `NSMutableData` is not
  (`byte_pointer_of_empty`).
- U7. Two calls on a held value give one address, and the bytes read later are unchanged
  (`byte_pointer_same_address`, `byte_pointer_after_return`).
- U8. A `CFData` made from an `NSMutableData` shows what is appended afterwards
  (`mutable_data_held_then_appended`).
- U9. A `CGPath` and a `CGMutablePath` share an identifier, which is not that of data
  (`type_id_path_and_mutable_path`).
- U10. Instances of two `NSObject` subclasses, and of a subclass and `NSObject`, share an identifier
  (`type_id_object_subclasses`).
- U11. Instances of Swift classes that do not descend from `NSObject` share an identifier, with each other
  and with `NSObject` (`type_id_swift_classes`).
- U12. One object answers one identifier twice and two strings answer the same one; a string and a number,
  and a number and data, answer different ones (`type_id_same_kind_objects`).
- U13. The pointer of a non-empty `Data` is not nil and reads the data's bytes (`byte_pointer_contents`);
  so does that of a `CGDataProvider`'s data made from 32 bytes, which has the identifier of data
  (`byte_pointer_of_provider_data`). A `CFData` made from an `NSMutableData` after an append has the
  appended bytes (`mutable_data_converted_after_append`).
- U14. Plain objects, strings, numbers, Booleans, data, arrays, dictionaries, sets, URLs, attributed
  strings, null and dates each have an identifier of their own; two arrays, two dictionaries and two URLs
  share theirs (`type_id_value_kinds`).
- U15. A mutable string, data, array, dictionary, set and attributed string share the identifier of the
  immutable kind (`type_id_mutable_kinds`).
- U16. Plain objects, calendars, locales, time zones, errors and character sets each have an identifier of
  their own; a mutable character set shares that of the character set (`type_id_system_kinds`).
- U17. Plain objects, timers, input streams and output streams each have an identifier of their own
  (`type_id_timer_and_stream_kinds`).
- U18. Plain objects, data, colors, color spaces, bitmap contexts, images, paths and data providers each
  have an identifier of their own; two colors share theirs (`type_id_graphics_kinds`).
- U19. Plain objects, attributed strings, lines, framesetters and image sources each have an identifier of
  their own (`type_id_text_and_image_source_kinds`).
- U20. A gradient shares the identifier of none of the kinds of U18 (`type_id_gradient_kind`).

## The target's answers

- The type numbers are Nashi's own. `CFGetTypeID` tells strings, numbers, Booleans, data, arrays,
  dictionaries, URLs and attributed strings apart. Null, calendars, character sets, dates, errors,
  locales, sets, time zones, timers and streams, Core Foundation types too, each have a number that their subclasses share. A path and a mutable path share one (U9).
  Each other Swift class of CoreGraphics, CoreText and ImageIO has a number of its own, which for an image
  source is the one `CGImageSourceGetTypeID()` answers (`ImageIO/ImageSource/source_identity`). Every
  other object, of a class that descends from `NSObject` or not, has one common number (U10, U11).
- `CFData` is a value here, so `CFGetTypeID` also takes one directly, as `data as CFData` is written for
  Apple's SDK.
- A data value of no more bytes than the value's own size may hold them inside itself, where no pointer
  outlives the call. `CFDataGetBytePtr` keeps one copy of each such content for the life of the process,
  and nothing of a larger buffer a short slice is part of; longer data gives the pointer to its storage.
- `CFData` is a value type: it keeps neither the identity of an `NSMutableData` (U8, U6).

## Not probed

- A nil argument: the signatures allow writing it, and no source here states what happens. The target ends
  the process.
