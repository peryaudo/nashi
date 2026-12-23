<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGColor

Spec memo for `CGColor` and `CGColorSpace` as far as solid colors need them (PROMPT.md §7.6 step 2).
Statements in the documented behavior section are own-words summaries of the cited pages.
What the pages left open is listed under "Unspecified", and "Oracle answers" says what the goldens
gave for each point. The two sections "Conversion" give the rules to implement; what stays open of
their exact arithmetic is under "Not probed" and is not work of this area ("Bound of the area").

## Sources

Read 2026-12-18, one page at a time. `CG` is https://developer.apple.com/documentation/coregraphics

| Tag | Page |
|---|---|
| [C] | CG/cgcolor |
| [CSC] | CG/cgcolor/init(colorspace:components:) |
| [Gray] | CG/cgcolor/init(gray:alpha:) |
| [G22] | CG/cgcolor/init(genericgraygamma2_2gray:alpha:) |
| [RGB] | CG/cgcolor/init(red:green:blue:alpha:) |
| [SR] | CG/cgcolor/init(srgbred:green:blue:alpha:) |
| [Copy] | CG/cgcolor/copy() |
| [CopyA] | CG/cgcolor/copy(alpha:) |
| [Conv] | CG/cgcolor/converted(to:intent:options:) |
| [Get] | CG/cgcolor/alpha, components, numberofcomponents, colorspace |
| [Const] | CG/cgcolor/black, white, clear |
| [ConstC] | CG/kcgcolorblack, kcgcolorwhite, kcgcolorclear, cgcolorgetconstantcolor (Objective-C pages) |
| [Eq] | CG/cgcolorequaltocolor (Objective-C page) |
| [S] | CG/cgcolorspace |
| [SN] | CG/cgcolorspace/init(name:) |
| [SGet] | CG/cgcolorspace/name, model, numberofcomponents |
| [Names] | CG/cgcolorspace/srgb, extendedsrgb, genericgraygamma2_2, extendedgray |
| [Dev] | CG/cgcolorspacecreatedevicergb(), cgcolorspacecreatedevicegray() |
| [M] | CG/cgcolorspacemodel and its member pages |
| [I] | CG/cgcolorrenderingintent and its member pages |
| [CFS] | https://developer.apple.com/documentation/corefoundation/cfstring |
| [CFD] | https://developer.apple.com/documentation/corefoundation/cfdictionary |
| [OV] | https://github.com/swiftlang/swift/blob/swift-5.3-RELEASE/stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift and `Private.swift` beside it (Apple's official OSS, an old release) |
| [OCF] | https://github.com/swiftlang/swift/blob/swift-5.3-RELEASE/stdlib/public/Darwin/CoreFoundation/CoreFoundation.swift |
| [CT] | https://github.com/swiftlang/swift/blob/swift-5.3-RELEASE/docs/CToSwiftNameTranslation.md, "CF Types" |
| [CFB] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/include/CFBase.h |

## Scope

In this area: the 76 entries of `CoreGraphics/CGColor` in `api-docs/CoreGraphics.json`, declared in
`Sources/CoreGraphics/CGColor.swift` and `Sources/CoreGraphics/CFTypes.swift`.

How the entries were transcribed:

- Pages that name platforms without a version give an empty `availability`, which
  `tools/api-coverage` counts as current.
- `black`, `white` and `clear` carry the versions of their Swift pages, which name macOS 10.9 and no
  other platform [Const], so iOS is `null`. The Objective-C pages of the same constants say iOS 14.0 [ConstC].
  The oracle compiler rejected all three Swift members (U1), so their entries have
  no compile-probe links and the target must omit the three declarations.
- `==`, `hash(into:)`, `hashValue` and `rawValue` have no member page; they carry `requirementOf` and
  cite the protocol's page. The raw type `Int32` is that of the documented `init(rawValue:)` [M], [I].
- The pages write the name constants as `class let`, which Swift source cannot spell in a class;
  the target's class is final, so it declares them as read-only `static let`.
- The pages write the two enumerations as `enum` with a failable `init(rawValue:)`. The oracle's
  accepts every number (U5), which a Swift enumeration cannot do, so the target declares them as
  structures until `CoreGraphics/CGColorCTypes` imports them from C. The entries keep the page's form.

Not in this area, each recorded in `docs/known-gaps/CoreGraphics/CGColor.md`: the CMYK initializer and device space,
patterns, headroom, the two conversion option keys, type identifiers, calibrated, Lab, indexed, ICC
and property-list spaces, `isWideGamutRGB`, `supportsOutput`, `isHDR()`, every named space but the
four of [Names], and the `Codable` conformances that [C] and [S] list.

## Bound of the area

Milestone 5 needs solid colors; converting between spaces is color management, which comes with the color
spaces of M6 (ADR-0251, amendment of 2026-12-19). For this area:

- Creation, the getters, copies, equality and hashing, and the spaces' names, models and equality must
  match their goldens, except the probes that need types imported from C.
- `converted(to:intent:options:)` follows the rules of the two sections "Conversion": the space of
  the result, the object, alpha, and components within the tolerance for numbers. Its last bits,
  and the saturation of very large and non-finite components, are not required.
- The probes that fail for either reason stay unchanged and failing, each named in
  `docs/known-gaps/CoreGraphics/CGColor.md`. No further probe is added for conversion, and no further arithmetic is
  to be tried here.

## Documented behavior

Colors
- A color is a list of components and the space that gives them meaning [C].
- `init(colorSpace:components:)` reads n + 1 values, the n components of the space and then alpha.
  A value outside the range of the space is clamped to the nearest one inside. It is failable [CSC].
- `init(gray:alpha:)` makes a color of the generic gray space [Gray], `init(genericGrayGamma2_2Gray:alpha:)`
  of the generic gray space with gamma 2.2 [G22], `init(red:green:blue:alpha:)` of the generic RGB
  space [RGB], `init(srgbRed:green:blue:alpha:)` of sRGB [SR]. Each argument is meant to lie in
  0 to 1; the four pages do not say what happens outside.
- `components` holds the components and alpha last; its length is `numberOfComponents`, which counts
  alpha. `alpha` is the last value. `colorSpace` is the color's space [Get].
- `copy()` gives a copy [Copy]. `copy(alpha:)` gives one with another alpha, clamped to 0 to 1 [CopyA].
- `converted(to:intent:options:)` gives a color of the destination space that matches the source, or
  comes close, through a color converter made with the options [Conv].
- Two colors are equal when they have the same space and numerically equal components [Eq].
- `black`, `white` and `clear` are said to be colors of the generic gray space [Const], [ConstC].

Color spaces
- The device spaces depend on the device, and their colors are not transformed for display [Dev].
- `init(name:)` takes one of the documented names and fails otherwise [SN]. `name` is the name the
  space was made with [SGet]. `numberOfComponents` does not count alpha: 3 for RGB [SGet].
- sRGB has the colorimetry and transfer function of IEC 61966-2-1. Extended sRGB has the same,
  admits components below 0 and above 1, and mirrors the function for negative values:
  f(x) = sign(x) * sRGB(|x|). Generic gray gamma 2.2 has the exponent 2.2 as its transfer function.
  Extended gray relates to it as extended sRGB does to sRGB [Names].
- `model` is one of nine cases: unknown, monochrome, RGB, CMYK, Lab, DeviceN, indexed, pattern and
  XYZ [M].
- The rendering intent says what to do with a color outside the destination's gamut: clip to the
  nearest (absolute keeps the colors inside as they are, relative adapts them to the white point),
  compress the whole gamut (perceptual), or keep the saturation [I].

## What Apple's open source says

- [OV]: `components` is an array over the stored values, `numberOfComponents` long, and nil when the
  color has no component pointer. `black`, `white` and `clear` are declared for macOS only, and the
  functions and constants of [ConstC] are unavailable in Swift with a pointer to those members.
- [OCF]: the Swift `==` of a Core Foundation type is `CFEqual`, and its hash feeds `CFHash`.
- [CT], [CFB]: a pointer typedef to a C structure that carries the attribute `objc_bridge` is
  imported as a Swift class, the suffix `Ref` dropped. `CFString` is such a typedef, bridged to `NSString`.

## Core Foundation types

`CGColorSpace.init(name:)`, `name` and the name constants are `CFString`, and the options of a
conversion are a `CFDictionary?`. No module of Nashi declared either, so this area declares the two
names, in `CoreGraphics`, below Foundation, which exports the module again.

- `CFString` is toll-free bridged with `NSString` and `CFDictionary` with `NSDictionary` [CFS], [CFD].
  App code therefore writes `space.name as String?` and `"..." as CFString` with Foundation
  imported. The area is only done when both casts work on the target.
- The committed `CFString` is an alias of `String`, which makes both casts compile and leaves the
  type without the identity and the reflected name of the C type. The representation the official
  source describes is the C typedef with `objc_bridge` [CT], [CFB]. The reference and
  its NSString bridge remain for CoreFoundation. Swift declarations replaced by C ones
  keep their names, signatures and `api-docs` entries.
- `CFDictionary` is a name without members. The probes of this area pass nil.
- [CFD] lists `Equatable` and `Hashable` for `CFDictionary`; they are left out with its members.

## C import follow-up

The two enums use the C header `CGColor.h` and the same open, frozen enum
representation as `CGRectEdge`. Their Swift extensions preserve arbitrary signed
32-bit raw values, as observed in U2–U5. The target compiler imports an
`objc_bridge(id)` pointer typedef as a CF class with the reflected name of its C
typedef. It rejects designated and convenience initializers declared directly in
extensions of that class. A compiler experiment with a protocol extension following
Foundation's `SharedInstanceInitializable` pattern accepts an initializer that assigns
`self` to an existing object. An internal protocol cannot expose a public initializer;
constraining an extension of the classes' existing public `Hashable` conformance to the
imported class worked in the public judge. However, the landing API inventory check
rejects all six initializers as undocumented `Hashable.init` members. A C factory
with a C string imports an `UnsafePointer<CChar>` parameter. A C factory with a
forward-declared NSString imports as a String initializer with Foundation imported,
but without Foundation the compiler reports no accessible initializer. CGColorSpace
must retain its existing `CFString` name initializer in CoreGraphics itself, and
CGColor's component initializer must take that same CGColorSpace type. Both retain
their Swift class declarations until CFString and its bridge are available below
Foundation or the API inventory check can recognize the constrained initializers.
The named-space initializer uses the private shared-instance protocol pattern to
preserve the identity observations, independent of the class import. The build and
`tools/lint-integrity` succeed. The public judge reports 240/335 PASS (95 FAIL),
including both enum reflection probes and all ten named-space identity probes. The
five reflection and 90 conversion failures are listed in `docs/known-gaps.md`.

## Unspecified: confirm with a probe

The goldens answer U1 to U29 as far as "Oracle answers" says.

Declarations
- U1. Whether `CGColor.black`, `white` and `clear` compile for iOS. The Swift pages say macOS only,
  the Objective-C pages iOS 14.0. If they compile, the entries take iOS 14.0. If the compiler
  rejects them, they are not iOS API in Swift: the three declarations go away, the entries keep
  `null` and lose their compile probes, and the constant colors of the goal do not exist for an iOS app
  in Swift.
- U2. The names `String(reflecting:)` gives for `CGColor`, `CGColorSpace`, `CFString`,
  `CGColorSpaceModel` and `CGColorRenderingIntent`: the Swift name under `CoreGraphics`,
  the C name under `__C`, with or without `Ref`. Also compare the declared metatype
  with `type(of:)` of constructed color and color space instances, including when
  the instances are stored as `Any`.
- U3. Whether `CGColorSpace`'s conformance to `Sendable`, and `CGColor`'s, compile in a `@Sendable` use.

Enumerations
- U4. The raw value of every case of `CGColorSpaceModel` and `CGColorRenderingIntent`. No rule
  generates them, so the domain is recorded whole: all nine and all five.
- U5. What `init(rawValue:)` gives for a number no case has (just below the smallest, just above the
  largest, `Int32.min`, `Int32.max`): nil, or a value, and the `rawValue` that value returns.

Spaces
- U6. `name` of the device RGB and device gray spaces: nil, or a string, and which.
- U7. The string behind each of the four name constants, and whether `init(name:)` takes the same text
  given as a literal.
- U8. `init(name:)` with an empty string, an unknown name, a name in other letter case, and the names
  the device spaces report in U6: nil or a space.
- U9. `model` and `numberOfComponents` of the six spaces, and of the spaces of colors from the four
  component initializers.
- U10. The name of the space of `init(gray:alpha:)` and of `init(red:green:blue:alpha:)`. "Generic"
  names no constant on those pages. Compare each with the space of the gamma 2.2 and of the sRGB
  initializer.
- U11. Equality and hash of two spaces made apart from the same name; of two device RGB spaces; of
  device RGB and sRGB; of sRGB and extended sRGB; of the space a color returns and the one
  it was made with. Identity (`===`) of two spaces made from one name, including
  GenericRGB, GenericGray, ExtendedLinearSRGB, ExtendedLinearGray, DeviceRGB and
  DeviceGray. Compare the generic and extended linear spaces with the space of a
  color constructed by the corresponding generic RGB or gray initializer. Compare
  each device name lookup with the corresponding device creation function's result
  to distinguish shared objects from distinct instances.

Components
- U12. Precision: whether 0.1 and 1.0/3.0 come back with the bits of the `Double`, or of the nearest
  `Float`, from each of the five initializers.
- U13. Out of range: -0.5 and 1.5 for a component and for alpha, in device RGB, device gray, sRGB,
  extended sRGB, extended gray and through the four component initializers. [CSC] promises a clamp;
  the answers are clamped, or kept as given. An extended space should keep components and may
  still clamp alpha.
- U14. NaN, infinity and -0.0 as a component and as alpha, and NaN given to `copy(alpha:)`.
- U15. `copy()`: the same object or another one, equal or not. `copy(alpha:)`: space and other
  components unchanged, the clamp at both ends, and the same with the alpha it already has.

Equality
- U16. Equal components in device RGB and in sRGB. Colors that differ only in alpha. Equal values given
  to `init(gray:alpha:)` and to the gamma 2.2 initializer. Two fully clear colors of different
  components. 0.0 against -0.0, and a color with a NaN component against itself and a copy. Two values
  that differ only below `Float` precision.
- U17. Whether equal colors have equal `hashValue` and collapse in a `Set`.

Conversion
- U18. For every ordered pair of the six spaces, the space's name, the components and alpha of the
  result. Inputs that tell the candidates apart: for RGB sources the primaries, black, white,
  a mid gray of three equal components, and (0.2, 0.4, 0.6); for gray sources 0, 0.18, 0.5 and 1.
  The candidates are for device RGB to sRGB the identity or a transform; for gray to RGB the same
  value repeated, or a change between the 2.2 exponent and the sRGB curve; for RGB to gray a weighted
  sum of linear light, or of the encoded values, and which weights.
- U19. A conversion to the color's own space: the same object, equal, or with rounded components.
- U20. An extended color outside 0 to 1 converted to sRGB (clamped or not) and back; an extended
  negative value to extended gray.
- U21. The rounding of results: whether they carry `Float` or `Double` precision, or steps of a
  table or of 16 bits. Sample a run of close inputs, such as 0.500, 0.501, 0.502, and the part of the
  sRGB curve near zero (0.001, 0.003, 0.0031308, 0.04, 0.04045, 0.05).
- U22. Whether the five intents give different results between these spaces, and whether alpha is
  carried unchanged, with 0, 0.5 and 1.
- U23. Colors from `init(gray:alpha:)` and `init(red:green:blue:alpha:)` converted to sRGB, if U10
  shows that their spaces are others than the six.

Constants, only if U1 finds them
- U24. Components, alpha and space name of each; whether two reads give one object; equality with the
  same values from `init(gray:alpha:)` and from the gamma 2.2 initializer.

Conversion, left open by the goldens
- U25. A color of the generic gray space with a component below 1/32 (0.001, 0.01, 0.03, 0.03125),
  converted to sRGB. The candidates are a linear start of slope 1/16, as generic RGB has, and the
  plain power 1.8: for 0.01 they give about 0.00808 and 0.00325.
- U26. Generic gray and generic RGB converted to the gray spaces and to the other RGB space,
  with (1, 0, 0), (0.18, 0.4, 0.6) and gray 0.18. The candidate is the matrix or curve below followed
  by the rule for that destination. Into an extended space it also shows whether the negative
  channels, which sRGB clips to 0, are kept.
- U27. A conversion to a generic space, whose only public source is `colorSpace` of a color from
  `init(gray:alpha:)` or `init(red:green:blue:alpha:)`: the result's space name and components. The
  candidates are the inverse of the rule below, and another space than the one asked for, as the
  device destinations give.
- U28. A NaN component, and an infinite one of an extended color, converted to sRGB, to gamma 2.2
  gray and to the other extended space: NaN, 0, 1, infinity, or nil.
- U29. A color converted to its own space object when that space is generic or device and the
  component is 0.1: the same object or another one, Double or Float.

Not safe to probe: an array shorter than n + 1 given to `init(colorSpace:components:)`. It reads past
the end of the caller's memory [CSC], so its result means nothing.

## Oracle status

The oracle compiler rejected `CGColor.black`, `CGColor.white` and `CGColor.clear` (the type has no
such member), which answers U1: they are not iOS API in Swift. The API list keeps their entries as
macOS-only ones without compile probes, and the target declares none of the three. The probes
`constant_black*`, `constant_white*` and `constant_clear*` build the same values through the component
initializers; they say nothing about the three properties. U24 has no answer on iOS.

Every public behavioral probe of U1–U29 has a golden.

## Probe coverage

The 73 linked compile probes reference the iOS declarations and conformances in the API list.
The behavioral probes cover the following groups, with component and alpha bits
written as hexadecimal strings alongside their numerical values:

- U1–U5: the first oracle run rejected the isolated constant references; the
  separate reflected type names, Sendable captures, enumerated raw values and
  round trips, and invalid raw values have goldens.
- U6–U11: all six space descriptors, name constants and string bridges, candidate
  literal names, invalid and device-reported names, initializer space comparisons,
  same-name and cross-space equality, identity and equal-hash checks.
- U12–U17: precision, range and nonfinite inputs for component creation in the six
  spaces and all four convenience initializers, copies and alpha overrides,
  and color equality including signed zero, NaN, transparent colors and values
  differing below Float precision. Hashes are compared only for equal values,
  and sets record their counts.
- U18–U23: all 36 ordered pairs of the six spaces, including each space converted
  to itself, the extended-range round trip, negative extended values, close and
  near-zero samples of the transfer curves, the five intents at varying alpha
  on representative RGB and gray conversions, and both generic initializers
  converted to sRGB.
- U24: the unavailable properties cannot be probed on iOS. Repaired public
  probes observe explicitly constructed black, white and transparent values,
  equality, alpha copy and conversion.
- U25–U29: public probes now sample the generic gray curve below and around
  1/32, conversion from generic gray and generic RGB into the device and named
  spaces, conversion from the six spaces into each generic space, nonfinite
  extended components converted to bounded and extended destinations, and
  conversion to the original generic or device space object. The probes record
  numerical components and the destination space name; the nonfinite probes
  distinguish nil, NaN, positive and negative infinity, and finite values.
  The own-space probes also record identity, equality and Float precision.

The holdout repeats public behaviors with other inputs for component creation,
range handling, copies and alpha changes, color and space equality, invalid name
and raw-value lookup, conversion between spaces, extended-range round trips,
rounding, rendering intent and conversion from the generic initializers. The
compile probes and reflected-name checks are public.
The additional holdout coverage samples the low generic gray curve, generic
source conversions, conversion into a generic space, nonfinite extended
components and own-space conversion with different inputs.

## Oracle answers

- U2–U5: `reflect_CGColor`, `reflect_CGColorSpace` and `reflect_CFString` record
  `__C.CGColorRef`, `__C.CGColorSpaceRef` and `__C.CFStringRef`; the two enum
  reflection probes record their names under `__C`. The Sendable compile probes
  succeed. The raw-domain probes record -1 through 7 in model case order and 0
  through 4 in intent case order. The invalid-raw probes return the input
  unchanged even outside the enumerated cases.
- U6–U11: the six space descriptor probes give the `kCGColorSpace` names,
  including DeviceRGB and DeviceGray. The name probes accept their literal
  spellings, while `space_invalid_names` rejects each of its three inputs.
  `space_device_name_lookup` accepts the two device names. The generic
  initializer precision probes give GenericGray and GenericRGB, distinct from
  Gamma2_2 and sRGB in `initializer_space_comparison`. All grayscale spaces have
  model 0 and one component; RGB spaces have model 1 and three. The six
  space equality probes record identical and equal objects and equal hashes.
  The cross-space equality probes distinguish the spaces.
- U12–U14: the precision probes preserve Double precision. The range probes
  clamp ordinary components and alpha, and preserve extended components.
  The nonfinite probes preserve NaN and signed zero; infinities clamp in
  bounded channels and remain infinite in extended channels.
- U15: `copy_gray` and `copy_rgb` return the original object. The alpha-copy
  probes return it for unchanged alpha; otherwise the alpha is stored verbatim,
  including out-of-range values and NaN, contrary to [CopyA].
- U16–U17: the equality probes distinguish spaces, alpha, fully transparent
  colors with different components, signed zero and sub-Float differences.
  `equality_nan` records equality with self and its identity-preserving copy.
  Equal colors have equal hashes and collapse in the set in `equality_same_values`.
- U18–U22: see "Conversion between the six spaces". U23: see "Conversion from the generic spaces".
- U25: `generic_gray_low_conversion` records 0.000808, 0.008075 and 0.024225 for
  0.001, 0.01 and 0.03, agreeing with the generic RGB linear segment.
- U26: `convert_generic_rgb_to_extended_srgb` records channels beyond both ends of [0, 1],
  while `convert_generic_rgb_to_extended_gray` records the luminance of the transformed
  channels. `convert_generic_gray_to_gamma_gray` records the same curve as the RGB destination.
  The generic source probes support composing the linear transformations before encoding.
- U27: `convert_srgb_to_generic_rgb` and `convert_srgb_to_generic_gray` retain the requested
  generic space. Their values agree with the inverse matrix and inverse generic curve,
  with luminance computed in linear sRGB for generic gray. The gray source probes support
  the inverse curve on decoded gray.
- U28: `convert_nonfinite_extended_srgb_to_srgb` preserves NaN in its channel, and clips
  infinities to the bounded endpoints. `convert_nonfinite_extended_gray_to_extended_srgb`
  propagates NaN and gives finite magnitudes about 1.134835e16 for infinities. Saturating decoded channels at the Float finite limit
  before encoding gives about 1.197252e16, so the gray decoding limit or arithmetic remains open.
  `convert_nonfinite_extended_srgb_to_extended_gray` similarly gives NaN or finite magnitudes
  about 6.400808e15. Applying the luminance weights after saturation gives about
  6.400823e15 on the target, leaving the precise arithmetic open.
- U29: `convert_own_generic_gray` and `convert_own_generic_rgb` return the original object
  with unchanged Double components. `convert_own_device_gray` and `convert_own_device_rgb`
  return new, unequal colors with unchanged Double components and the named destination space.

## Conversion between the six spaces

Source: the 36 probes `convert_<source>_to_<destination>`, `conversion_ramp_*`, `gray_luminance_*`,
`convert_rounding_*`, `convert_intents_*`, `convert_extended_roundtrip`, `convert_extended_negative_gray`.

The space of the result
- A destination of device RGB gives a color of sRGB, and one of device gray a color of gamma 2.2
  gray, also when the source has that device space itself. This contradicts [Conv].
- Every other destination gives a color of that space.

Object and precision
- sRGB, extended sRGB, gamma 2.2 gray and extended gray converted to themselves return the same object.
- Four groups of pairs keep the components with all the bits of their `Double` in a new object:
  device RGB to device RGB and to sRGB; sRGB to device RGB; device gray to device gray and to
  gamma 2.2 gray; gamma 2.2 gray to device gray. sRGB to device RGB and gamma 2.2 gray to device gray
  therefore give a color equal to the source, but not identical to it.
- Every other pair gives components that are exact `Float` values, a bounded and an extended
  space of one model included.
- Alpha keeps the bits of its `Double` in every pair.
- The five intents give the same result wherever they were tried.

Values
- RGB to RGB: each channel keeps its value.
- Gray to RGB: the gray value in each of the three channels. The gray is not taken through
  the exponent 2.2: 0.5 gives 0.5, not the sRGB encoding of 0.5 to the power 2.2.
- Gray to gray: the same value, rounded to the nearest `Float` where the pair is not a
  `Double` one.
- RGB to gray: with D the sRGB decoding and E its inverse, both mirrored for negative values,

      gray = E(0.222495 * D(red) + 0.716895 * D(green) + 0.060610 * D(blue))

  E is the sRGB curve here too, though the space is named for gamma 2.2. The three weights are a
  least-squares fit, (0.2224952, 0.7168952, 0.0606097) with one more digit, and add up to 1 within the error of
  the fit. Negative and above-one channels of an extended source enter the sum as they are;
  nothing is clipped before it.
- A bounded destination clips the result to 0 to 1; an extended one keeps it. Going back from
  a bounded space keeps the clipped value.

These rules, computed in `Double`, differ from every component of the goldens of `conversion_ramp_*` and
`gray_luminance_*` by at most 1.2e-7, with no sample left out.

## Conversion from the generic spaces

Source: `generic_rgb_red_ramp`, `generic_rgb_green_ramp`, `generic_rgb_blue_ramp`,
`generic_rgb_neutral_ramp`, `generic_rgb_mixed_conversion`, `convert_initializer_generic_rgb`,
`convert_initializer_generic_gray`. The destination was sRGB in these probes. The U26 and U27 probes extend the rule to other destinations.

- The decoding G of a generic RGB channel x is x / 16 below 1/32 and x to the power 1.8 from there
  on. The two pieces meet at 1/32, where both are 2 to the power -9.
- The linear sRGB channels are this matrix times the decoded channels; each row adds up to 1, so a
  neutral color stays neutral:

  | | G(red) | G(green) | G(blue) |
  |---|---|---|---|
  | red | 1.0252418 | -0.0265453 | 0.0013036 |
  | green | 0.0194008 | 0.9480089 | 0.0325903 |
  | blue | -0.0017621 | -0.0014345 | 1.0031967 |

- Each is clipped to 0 to 1 and encoded with the sRGB curve; the components are exact `Float`
  values and alpha keeps its `Double`.
- Generic gray 0.18 gives what the power 1.8 and the sRGB encoding give, in all three channels, within
  3e-8. U25 confirms the linear segment below 1/32.

The matrix is a least-squares fit to the unclipped channels of the five generic probes. With it the rule differs
from every component of these goldens by at most 1.4e-7.

## Last bits

The rules above lie well within the 1e-6 that PROMPT.md §7.3 allows for a number. The probes also
record the bits of each component as text, which the comparison takes exactly, and there the rules
are not enough: the oracle's `Float` results carry the error of its own `Float` arithmetic.

What the goldens record of it:
- A channel's error depends on that channel alone: the ramps of one channel and the neutral ramp give
  the same bits. Gray to RGB errs in another pattern than RGB to RGB.
- Extended and bounded destinations have the same errors, apart from the clip.
- `conversion_ramp_srgb_to_extended_srgb` takes five neighboring `Float` inputs around 0.0031308 to
  one output, while `conversion_ramp_gamma_gray_to_extended_srgb` keeps the five apart. The latter takes the
  three inputs from the `Float` nearest 0.04045 upward to one output, 4 to 6 steps below them.
- The gray input 1 gives 1 + 2^-23 in extended sRGB, and the RGB input 1 gives 1.

Tried against the 45 distinct inputs of each of the two ramps, none of them exact: decoding and
encoding in `Double` with one rounding between them; in `Float` with the offset and scale as a division,
a product, or a fused product; a correctly rounded power; a power as the exponential of a rounded
multiple of a rounded logarithm, to base 2 and to base e; the exponent in `Float` and in `Double`. The
best missed 12 of 45 for RGB, where returning the input misses 11, and 16 of 45 for gray. No documentation
page or Apple open source read for this memo gives the arithmetic.

## Additional oracle answers

- U11: `space_identity_generic_rgb`, `space_identity_generic_gray`,
  `space_identity_extended_linear_rgb` and `space_identity_extended_linear_gray`
  all accept both name lookups and record identity between them. The generic RGB
  and gray spaces also have identity with the space of the corresponding component
  initializer; the extended linear spaces are distinct from those generic spaces.
  All four probes pass with the shared named-space objects.
- U2: `reflect_CGColor_instance` and `reflect_CGColorSpace_instance` both record
  `__NSCFType` for `String(reflecting: type(of: instance))`, directly and through
  `Any`. The previously recorded declared metatypes reflect as `__C.CGColorRef`
  and `__C.CGColorSpaceRef`. In the class-import trial the declared metatypes matched,
  but instance reflection reported the Swift backing classes `ColorStorage` and
  `ColorSpaceStorage` in CoreGraphics. After the API inventory rejection described
  above, the target reflects the Swift color and color-space classes themselves.
  A local compiler experiment with an NSObject subclass and an explicit Objective-C
  name shows that `type(of:)` reflects its Swift class name, directly and through
  `Any`, while `NSStringFromClass` returns the Objective-C name. The two instance
  probes remain failing on the reflected-name exception until CoreFoundation's
  object representation is implemented.

## Device name lookup identity (U11)

`space_identity_device_rgb` and `space_identity_device_gray` both accept the
corresponding device name on two separate lookups. Each golden records identity
between the lookups and identity with the space returned by its device creation
function. This confirms that the device factories and named lookup use the same
shared objects, as the implementation already does. Both new probes pass; the public
judge of the class-import trial reported 242/335 PASS (93 FAIL).

## The arithmetic of a conversion

Found by computing candidates in `Float` against the bits of the goldens, all rows of a pair of
spaces at once. No documentation page or Apple open source gives it.

The power is exp2(exponent * log2(x)): a `Float` logarithm, a `Float` product, the nearest whole
number taken off, and the degree 7 Taylor polynomial of exp2 on the rest, in unfused steps.
`conversion_ramp_srgb_to_extended_srgb` shows the logarithm: two spaces on the sRGB curve are
converted as x to the power 1, whose result carries the rounding of log2(x), so that neighboring
inputs near 0.0031308 give one output. The target uses this one power for

- an encoded RGB space into another on the sRGB curve,
- the power 1.8 and its inverse of the generic spaces, the generic RGB-to-gray terms included,
- the sRGB decoding into a linear space.

It does not give every recorded bit: the exact polynomial, and how the logarithm rounds near a tie,
are not determined. The other steps stay as the sections above state them, because no candidate
made more probes pass: gray sources, luminance and the sRGB encoding are computed in `Double`, with
one rounding to `Float`. `docs/known-gaps/CoreGraphics/CGColor.md` lists what differs.

## Not probed

No candidate tried gives all recorded bits ("The arithmetic of a conversion"). What would tell the
answers apart:

- The `Float` arithmetic of the sRGB decoding and encoding: whether a candidate, the arithmetic of a color
  management library included, gives the recorded bits of `linear_srgb_decode`, `linear_rgb_encode`
  and the `conversion_ramp_*` probes. The recorded inputs are enough to reject a wrong one.
- Whether a direct conversion runs through the same stages as two separate ones.
  `linear_rgb_staged_conversion` shows that their bits differ for RGB.
- Where an encoded destination saturates: `convert_large_extended_gray_to_extended_srgb` brackets the
  start of the plateau between 1.13e16 and 1.14e16. Inputs between the two would narrow it.
- The exp2 polynomial and the logarithm's rounding: dense `Float` sweeps of one channel from sRGB
  into extended sRGB, and between extended linear gray and generic gray both ways
  (`docs/known-gaps/CoreGraphics/CGColor.md`, "Open: the arithmetic of the power").

## Further oracle questions

- U30. Can the conversions be separated using the candidate name strings
  `kCGColorSpaceExtendedLinearSRGB` and `kCGColorSpaceExtendedLinearGray` with the documented
  `CGColorSpace.init(name:)` [SN]? The public probes record whether each lookup succeeds and,
  when it does, record the intermediate component values and bit patterns. The transfer-curve
  samples span the earlier ramps, both sides of 0.0031308, 0.03125 and 0.04045, and 1; the generic
  RGB samples exercise individual primaries, neutral colors and mixed channels. Conversions
  between the candidate linear spaces test the luminance operation without the encoded inputs.
  The staged RGB and gray conversions also record the bits from a conversion through linear RGB
  and the bits of the direct conversion of the very same input.
  Comparisons with the existing direct conversions can distinguish errors due to decoding,
  matrix multiplication and encoding if the oracle exposes the same intermediate transform.
  The candidate spaces are outside the original six-space scope. The oracle accepted both
  strings through the existing name initializer. A separate conversion need not use the same
  arithmetic as the intermediate stage of a direct conversion.
- U31. The probes `convert_large_extended_gray_to_extended_srgb` and
  `convert_large_extended_srgb_to_extended_gray` sample finite positive and negative components
  from 1e8 through 1e40, with closer spacing around 1.13e16 and 1.2e16. These distinguish
  continued growth, clipping to a finite plateau and nonfinite results as decoded values
  approach the Float finite range. Each records component classification and finite numerical
  values, with nil distinguished from a converted color.

## Further oracle answers

U30: The two string names give extended linear RGB and gray spaces. `linear_srgb_decode`,
`linear_rgb_decode_extended`, `linear_gray_decode`, `linear_rgb_encode` and `linear_gray_encode`
record the corresponding mirrored sRGB decoding and encoding, with Float components. The
unit input encoded from either linear space produces 1.0000001192092896. The generic primary
probes `generic_rgb_to_linear_red`, `generic_rgb_to_linear_green` and `generic_rgb_to_linear_blue`
record the matrix columns directly for unit inputs:

| | red | green | blue |
|---|---|---|---|
| red | 1.025241732597351 | -0.026545243337750435 | 0.0013035525334998965 |
| green | 0.019400764256715775 | 0.9480088353157043 | 0.032590351998806 |
| blue | -0.0017621302977204323 | -0.001434493693523109 | 1.0031965970993042 |

`linear_rgb_luminance` records three unit-primary weights
(0.2224951982498169, 0.7168950438499451, 0.06060975790023804), summing to 1.
For its sixteen inputs, Float rounding of the green product followed by fused accumulation of
red and blue matches all sixteen recorded values in an independent arithmetic calculation.
The Float components of the direct RGB conversion in `linear_rgb_staged_conversion` differ
from those of the separate conversions. In particular, the input channels 0.25 and 0.625
return their original bits in the direct conversion at sample zero, but each returns a lower
Float from the staged conversion. `linear_gray_staged_conversion` records the same direct
and staged results for the sampled gray inputs, including 1.0000001192092896 at unit input.
These observations constrain the matrix and explain why the separate RGB transfer curves
cannot alone determine the direct arithmetic. Candidate computations of the separate curves
using correctly rounded powers, Float offset and scale, fused offset and scale, and rounded
logarithms and exponentials still disagree with their recorded bits.

U31: `convert_large_extended_gray_to_extended_srgb` records continued growth through 1.13e16
and a finite plateau of magnitude 1.1348349420568576e16 starting at sampled 1.14e16. The
plateau agrees with the nonfinite conversion and is close to Float.greatestFiniteMagnitude
raised to 1/2.4. The implementation models this by saturating the gray power before its scale
factor, and RGB power after scaling its input. The public judge confirms the nonfinite gray-to-RGB
case now passes, while both large-component sweeps and the nonfinite RGB-to-gray case still fail. `convert_large_extended_srgb_to_extended_gray`
records finite values throughout the sampled range. The exact encoder and saturation
arithmetic remain unresolved. The judge reported 218/304 PASS, including both `linear_gray_to_rgb`
and `linear_rgb_luminance`.

U32: `convert_generic_rgb_nan_to_extended_srgb` and
`convert_generic_rgb_nan_to_extended_gray` put a NaN in each generic RGB channel in turn,
with finite values in the other two and finite alpha. They distinguish a nil conversion,
NaN propagation through the generic RGB matrix or luminance computation, and finite or
infinite output components. They record each output component's classification and finite
numerical value, including alpha. Additional holdout coverage repeats conversion of generic
RGB NaN inputs to extended sRGB with different finite values. The oracle records a non-nil
color of the requested extended space for each input. All three output RGB components are NaN
in `convert_generic_rgb_nan_to_extended_srgb`, and the gray component is NaN in
`convert_generic_rgb_nan_to_extended_gray`. Alpha remains 0.7 in both probes. This agrees with
the existing generic RGB matrix, whose nonzero coefficients propagate a NaN from any input
channel throughout its outputs and into luminance. Both new probes pass on the target.
The public judge reports 220/306 PASS (86 FAIL), with the remaining failures unchanged.

## Additional questions for generic spaces and equality

- U33 (extends U8 and U10). Do the name strings reported by the generic gray and generic RGB
  component initializers also work as inputs to `CGColorSpace.init(name:)`? Earlier probes
  established the names of the returned spaces and did not attempt these lookups. The public
  probes `space_generic_gray_name_lookup` and `space_generic_rgb_name_lookup` pass each
  reported name to the initializer and record acceptance, returned name, model and equality
  with the original space. Both goldens accept the name, return the same name and model,
  and compare equal to the original space.
- U34 (extends U18 and U27). What does conversion between the two generic spaces give in each
  direction? `convert_generic_gray_to_generic_rgb` samples black, white, midtones and the
  generic curve's low segment and breakpoint. `convert_generic_rgb_to_generic_gray` samples
  the primaries, black, white, neutral and mixed colors. Both use the destination space of the
  appropriate component initializer, and record whether conversion succeeds, destination
  space equality and name, components and their Double bit patterns, and alpha. The results
  can distinguish repetition of the original gray value with unchanged precision from a
  transfer-curve round trip, and luminance in decoded versus encoded channels. Additional
  holdout coverage uses different inputs for generic RGB to generic gray. Both goldens return
  the requested generic space and unchanged alpha. The gray-to-RGB components are equal
  across all three channels and agree numerically with the input gray, with Float rather than
  Double precision. The RGB-to-gray primary outputs are 0.454557, 0.802931 and 0.253331;
  these agree numerically with decoding, matrix transformation, luminance and inverse generic
  encoding. The exact component bits remain unresolved.
- U35 (extends U16 and U17). `equality_nan` compares one object to itself and to its
  identity-preserving copy. Whether distinct objects with NaN components compare equal
  remains open, as does equality of distinct objects with NaN alpha. The public probes
  `equality_distinct_nan_component` and `equality_distinct_nan_alpha` create separate
  generic gray colors with the same inputs, check identity, NaN preservation and component
  bit-pattern equality, then record equality in both directions, equal hashes if equal, and
  the Set count. These distinguish equality based on numeric values from equality that also
  equates identical NaN bit patterns. Both goldens record distinct objects with equal NaN
  component bit patterns, equality in either direction, equal hashes and a set count of one.
  This confirms the existing bit-pattern equality for identical NaNs.

## Review investigation

The first target run with U33–U35 recorded 224/312 PASS. The four name-lookup and
NaN-equality probes passed; both generic-to-generic conversion probes differed in component
bits. A candidate using Float fused scale and offset for decoding, `exp2f(log2f(x) * exponent)`
for power, reciprocal-scale division for encoding, Float fused matrix accumulation, and direct
Float rounding for same-model RGB conversion gave 213/312 PASS. It was rejected because it
introduced failures in earlier passing cases. The independently observed linear-stage
coefficients remain valid, but neither the separate linear curves nor the direct conversions
are reproduced exactly by this candidate.

Restoring the existing model with a Float generic gray power and Float sRGB encoding for
generic gray converted to nongeneric encoded spaces gives 225/312 PASS. In particular,
`convert_initializer_generic_gray` passes, with its original alpha and the oracle's exact
component bits. The low curve and bounded endpoint continue to agree with the numerical
generic-gray conversion probes. This candidate does not reproduce the other exact conversion
outputs. The 78 conversion failures of that run, with those the later questions added, are named in
`docs/known-gaps.md`.

## Inverse generic transfer curve (U36)

The previous conversions into generic spaces started in encoded spaces. New public probes
use the extended linear gray and extended linear RGB sources accepted by the oracle in U30
and the generic destinations obtained from the component initializers. The gray source probes
convert each sample to both generic destinations. The RGB source probes convert neutral
colors and individual primary ramps to both generic destinations. All include the earlier
ramp grid, samples below and above zero and one, and five neighboring Float values centered
on 1/512, the linear-space breakpoint predicted by the forward generic curve, and 1/32.
The probes record source and destination names, numeric outputs, and exact input and output
component bit patterns, including alpha. Additional holdout coverage uses different inputs
for linear-gray encoding and linear RGB primary conversion into generic spaces.

The gray-to-gray case can reveal the inverse encoding without a color matrix. Gray-to-RGB
and neutral RGB can test whether the same encoding yields the same bits for equal linear
channels. The primary ramps can then constrain the inverse matrix and linear luminance
arithmetic separately from that encoding. The competing inverse formulas are division by
the forward linear slope below 1/512 (equivalently multiplication by 16), and the reciprocal
power above it, evaluated with Float or Double intermediates and different rounding at the
transition. The extended inputs also test clipping to the bounded generic destination.
The oracle answers confirm the piecewise inverse curve, clipped to [0, 1]. The two
`linear_gray_to_generic_*` probes give equal encoded channels for every sample. The neighbors
of 1/512 below the breakpoint preserve the exact multiplication by 16. At the breakpoint
and its next two greater Float values the result is exactly 0.03125. Above it the result
agrees numerically with the reciprocal power; for example linear 1/32 gives
0.1458161175251007. The last bits are still distinct from a correctly rounded Double power.
An independent evaluation of the reciprocal power via a Float logarithm, Float exponent
product and Float exponential matches 45 of the 55 gray inputs, with the ten mismatches
one Float step away. The implementation adopts that Float arithmetic for inverse generic
encoding. This is an approximation of the observed arithmetic.

The positive inverse matrix coefficients can be measured without the nonlinear encoding:
`linear_rgb_to_generic_rgb_red`, `linear_rgb_to_generic_rgb_green` and
`linear_rgb_to_generic_rgb_blue` give the output in the linear segment for sufficiently
small primary inputs. Dividing the output by 16 and by the rounded Float input gives the
following coefficients:

| | red | green | blue |
|---|---|---|---|
| red | 0.9748595952987671 | 0.02729376219213009 | clipped |
| green | clipped | 1.0542303323745728 | clipped |
| blue | 0.001683750539086759 | 0.001555427210405469 | 0.9967608451843262 |

The negative contributions are clipped at zero by the generic destination, so these ramps
leave their exact coefficients unresolved; U37 measures them. `linear_rgb_to_generic_rgb_neutral` shows the Float rounding of the matrix can
make neutral components differ by one step. `linear_rgb_to_generic_gray_neutral` likewise
has a few one-step differences from `linear_gray_to_generic_gray`. U37 constrains the negative
coefficients; the exact inverse curve stays open.

The public judge after this change reported 225/322 PASS, with all previously passing
public probes still passing. All ten new inverse-curve probes fail the exact bit comparison.
The target output of `linear_gray_to_generic_gray` confirms the independent calculation:
45 of 55 component values agree exactly and ten differ by one Float step.

## Low inverse-matrix inputs and decoding saturation

- U37 (extends U36). The three `linear_rgb_to_generic_rgb_low_mixed_*` probes vary one
  linear RGB channel at a time over exact binary fractions, using two small positive
  background values in the other channels. The inputs were chosen from the inverse
  matrix estimates above to keep all transformed channels strictly between zero and
  1/512, before generic encoding. If the oracle follows the observed linear segment,
  its nonclipped output divided by 16 gives the transformed channel. Differences
  between inputs with one varied channel then expose even the negative matrix
  coefficients, for which the isolated primary outputs were clipped. Exact input
  and output component bit patterns also constrain accumulation rounding. Additional
  holdout coverage varies a channel with other background and sample values.
- U38 (extends U31). `linear_decode_extended_srgb_saturation` and
  `linear_decode_extended_gray_saturation` convert extended encoded components into
  the corresponding extended linear spaces. They cover positive and negative
  magnitudes from 1e8 through 1e40, Float neighbors of the two estimated transition
  magnitudes from U28 and U31, and both infinities. This observes the decoding stage
  separately from encoding and luminance. The probes record component classifications,
  numerical finite outputs and their exact Double bit patterns, including alpha,
  distinguishing a finite plateau from overflow to infinity and nil conversion.
  Additional holdout coverage uses different large input magnitudes and varies another
  RGB channel.

U37: All transformed components in the three mixed probes stay in the linear segment.
The observed output divided by 16 exposes the signed matrix accumulation. Using the six
positive coefficients from U36, the green product rounded to Float, and fused additions of
the red and blue terms, the 48 recorded inputs constrain the negative coefficients as follows:

| term | value |
|---|---|
| red row, blue column | -0.0021534201223403215 |
| green row, red column | -0.020008111372590065 |
| green row, blue column | -0.034222252666950226 |

The red-row term is the midpoint of the eleven consecutive Float values from
-0.00215342128649354 through -0.0021534189581871033 that match all 48 mixed observations
with this accumulation. The two green-row terms are constrained to the stated values with
this accumulation. The same calculation matches all three rows of the 48 observations.
The source uses these measured coefficients rather than the earlier estimated negative terms.

U38: Both `linear_decode_extended_srgb_saturation` and
`linear_decode_extended_gray_saturation` record identical decoded values for the varied
channel. At 1.13e16 the decoded value is 2.961976166565598e38; at 1.19e16 it is
3.3535889311929044e38. At 1.2e16 and the remaining larger sampled magnitudes, including
infinity, the magnitude is Float.greatestFiniteMagnitude. There is an intervening NaN region:
all three Float neighbors of 1.197252e16 produce NaN for either sign. The rounded Float
product of log2 of the scaled input and gamma 2.4 is exactly 128 at all six inputs, and
above 128 for the larger magnitudes. The separate decoding implementation therefore uses
Float logarithm and exponential, returning NaN at that representational overflow boundary
and the largest finite Float above it. This distinguishes the separate linear decode from the
lower saturation point of gray-to-encoded-RGB conversion. The magnitude at the sampled
1.1348349420568576e16 input and its neighbors is finite, about 2.9924886179251394e38.
The exact exponential rounding remains open. For example, a Float logarithm and correctly
rounded exponential predicts 1.3937815113479225e19 for input 1e8, where the oracle records
1.3937816212990853e19.

The public judge reported 228/327 PASS. All three mixed low-matrix probes pass,
with all previously passing probes still passing. Both saturation probes still fail the
finite-bit comparison, though every component classification matches. Each has eight finite
component bit discrepancies, all one Float step below the oracle in magnitude. The other
remaining failures are unchanged and are listed in `docs/known-gaps.md`.

After the item scope was bounded to solid colors, a fresh public judge run again reported
228/327 PASS (99 FAIL). All 99 failing probe names occur in the known-gaps list: nine
C-import differences and 90 conversion arithmetic differences. None of the area's probes
is listed in `conformance/PASSING.txt` at this point.

## Direct generic RGB to extended linear gray

- U39. The direct linear-gray intermediate in the UIColor conversion probes
  can differ from the intermediate produced via extended linear sRGB
  (`docs/spec/UIKit/UIColor.md`, additional oracle answers). To isolate that
  difference at the CGColor entry point, the three
  `generic_rgb_to_linear_gray_primary_*` probes independently vary each
  generic RGB channel while the other two are zero. They sample the full
  0 to 1 range, a dense low-intensity ramp below 1/32, and Float neighbors
  of 1/512, 1/32, 0.04045 and 1. The three
  `generic_rgb_to_linear_gray_low_mixed_*` probes vary the same individual
  channels over exact binary fractions below 1/32 against four symmetric
  and asymmetric low-intensity backgrounds. The existing generic RGB
  ramps suggest a linear segment below 1/32. If that segment holds for the
  direct conversion, the isolated terms constrain its matrix coefficients,
  and the mixed terms can distinguish separate multiplication and addition
  from fused accumulation. Both probe groups request the extended linear
  gray space accepted in U30 and record exact source and result component
  bit patterns, numerical results and nil conversion.

The three U39 primary goldens record the exact direct matrix coefficients
0.241912841796875, 0.6736297607421875 and 0.0844573974609375 at unit
input. Each low ramp is consistent with the generic curve's linear segment
(input divided by 16), followed by multiplication by the corresponding
coefficient. All 168 low mixed samples agree with Float multiplication
and either ordinary addition or fused accumulation in all six channel
orders; therefore the probes establish the coefficients and low-region
result but do not distinguish those accumulation orders. The target uses
the existing green-first fused accumulation convention with the direct
matrix, independently of the RGB-to-RGB transform.

Above 1/32, a Float log2, multiplication by Float gamma 1.8, and Float
exp2 match 239 out of the 267 primary observations including the low
samples. Float pow and Double power candidates match fewer. Hence the
complete nonlinear rounding remains unresolved. The selected Float
logarithm/exponential model is the one already used for generic inverse
encoding elsewhere in this area, with the forward gamma.

The target judge reports 231/333 public probes passing, including all three
U39 low mixed probes. The three U39 primary probes still fail their exact
nonlinear bits. The prior aggregate passing count is preserved.

## The item `CoreGraphics/ColorConversions`

The public judge reports 243/341 PASS. Every conversion probe that fails records component bits:
the numbers agree within the tolerance, except in `convert_large_extended_gray_to_extended_srgb`,
`convert_large_extended_srgb_to_extended_gray` and `convert_nonfinite_extended_srgb_to_extended_gray`,
where they differ by up to 3e-6 relative. For the first of these, over its magnitudes up to 1.1e16,
powers through a `Float` logarithm and exponential (base 2 and e), `powf` and a correctly rounded
power, on a divided, multiplied or fused offset and scale, leave at least one value 2.6e-6 off.
Later statements here that name `docs/known-gaps.md` for this area mean
`docs/known-gaps/CoreGraphics/CGColor.md`.

`kCGColorSpaceGenericRGBLinear` has generic RGB's colorimetry with a linear transfer function
(`docs/spec/CoreGraphics/ColorSpaces.md`). As a source it goes through the generic RGB matrix.
`CoreGraphics/ColorSpaces/icc_color_roundtrip_2` records its conversion of (0.2, 0.4, 0.6, 1) into
sRGB, which this agrees with to the tolerance for colors and not in every digit.

Not probed: that source into any destination but sRGB, and any other source into it. Primaries,
mixed colors and a low ramp into generic RGB, gray and extended linear spaces, and into linear
generic RGB from them, would settle both.
