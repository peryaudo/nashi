<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGColor

Spec memo for `CGColor` and `CGColorSpace` as far as solid colors need them (PROMPT.md §7.6 step 2).
Statements in the documented behavior section are own-words summaries of the cited pages.
What the pages leave open is listed under "Unspecified". See "Oracle status" for compiler
observations and repairs.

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
  the declarations are `class var` with a getter.
- The two enumerations are declared without raw values, since no page gives a number: their
  `rawValue` and `init(rawValue:)` trap until the oracle has answered U4.

Not in this area, each recorded in `docs/known-gaps.md`: the CMYK initializer and device space,
patterns, headroom, the two conversion option keys, type identifiers, calibrated, Lab, indexed, ICC
and property-list spaces, `isWideGamutRGB`, `supportsOutput`, `isHDR()`, every named space but the
four of [Names], and the `Codable` conformances that [C] and [S] list.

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
- The committed `CFString` is a plain Swift class, which the compiler bridges to nothing. The
  representation is the implementer's choice. The one official source describes is the C
  typedef with `objc_bridge` [CT], [CFB]; a C header of the module `CoreGraphics` is also what
  `CoreGraphics/GeometryCTypes` plans for the structures. Swift declarations replaced by C ones keep
  their names, signatures and `api-docs` entries.
- `CFDictionary` is a name without members. The probes of this area pass nil.
- [CFD] lists `Equatable` and `Hashable` for `CFDictionary`; they are left out with its members.

## Unspecified: confirm with a probe

Record each component with its bits, not only its decimal text.

Declarations
- U1. Whether `CGColor.black`, `white` and `clear` compile for iOS. The Swift pages say macOS only,
  the Objective-C pages iOS 14.0. If they compile, the entries take iOS 14.0. If the compiler
  rejects them, they are not iOS API in Swift: the three declarations go away, the entries keep
  `null` and lose their compile probes, and the constant colors of the goal do not exist for an iOS app
  in Swift.
- U2. The names `String(reflecting:)` gives for `CGColor`, `CGColorSpace`, `CFString`,
  `CGColorSpaceModel` and `CGColorRenderingIntent`: the Swift name under `CoreGraphics`,
  the C name under `__C`, with or without `Ref`.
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
  it was made with. Identity (`===`) of two spaces made from one name.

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

Not safe to probe: an array shorter than n + 1 given to `init(colorSpace:components:)`. It reads past
the end of the caller's memory [CSC], so its result means nothing.

## Oracle status

The first oracle request rejected the public references to `CGColor.black`,
`CGColor.white` and `CGColor.clear` with `type 'CGColor' has no member` diagnostics.
This answers U1: those three Swift properties are unavailable on iOS. U24 cannot
observe them on iOS. The API list retains the macOS-only entries without compile
probe links. The twelve rejected sources have been repaired in place to record
explicit black, white and transparent values through the documented component
initializers, including equality, copy and conversion. The three former constant
compile probes now observe the corresponding device RGB component values. These
observations do not establish any behavior of the unavailable properties. The
repaired sources still need an oracle run.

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

The holdout repeats public behaviors with other inputs for component creation,
range handling, copies and alpha changes, color and space equality, invalid name
and raw-value lookup, conversion between spaces, extended-range round trips,
rounding, rendering intent and conversion from the generic initializers. The
compile probes and reflected-name checks are public.

## Oracle answers used by the implementation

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
- U18–U22: conversion to device RGB or gray returns sRGB or Gamma2_2 respectively
  (the corresponding same-device conversion probes), contrary to [Conv]'s
  destination-space description. Conversion to the same named non-device space
  returns the original object. The gray-to-RGB probes repeat the gray component
  with Float precision, while device-to-standard spaces of equal model preserve
  Double precision. Extended-to-bounded conversions clamp and carry Float values;
  the extended round trip retains the clipped result. RGB-to-gray conversion
  records Float components consistent with nonlinear luminance, but the exact
  coefficients and intermediate rounding remain unresolved. Alpha is preserved.
- U23: `convert_initializer_generic_gray` records 0.236546 in all RGB channels
  for a generic gray of 0.18. `convert_initializer_generic_rgb` records
  0.227213, 0.480085 and 0.664917 for (0.18, 0.4, 0.6). These observations
  distinguish the generic profiles from the named standard spaces but do not
  uniquely determine their transfer functions and matrix.

## Not probed

The exact generic profile curves and RGB matrix require conversion of all
primaries at several intensities, neutral ramps, and mixtures to and from the
generic spaces. The RGB-to-gray conversion needs additional mixed colors and
near-neutral values to distinguish the transfer function, luminance coefficients
and arithmetic precision. Independent NaN colors and conversion of nonfinite
components also need observations.

The current candidate RGB-to-gray transform uses the sRGB transfer function and
luminance coefficients inferred by decoding the three primary outputs in
`convert_srgb_to_gamma_gray` (U18). The exact intermediate operations are still
open. The generic-gray candidate uses a gamma 1.8 curve and Float arithmetic,
consistent with the nonzero observation in U23. The generic RGB candidate
currently shares that transfer function, pending measurements of its matrix.

The target judge after freezing the two raw-value structs reported 182/215
public probes passing. The compiler had asserted that the resilient structs
were nontrivial despite their BitwiseCopyable conformance; `@frozen` resolves
that compiler assertion. The remaining conversion differences are mostly
one or a few Float ULPs, with a larger difference for the generic RGB profile.
The generic gray white endpoint and the sRGB-to-device-RGB precision rule
were subsequently corrected from that run. Named-space construction still
needs a representation able to return an existing object from an initializer.

The subsequent target judge reported 184/215 PASS and 31 FAIL. The two
corrected probes passed. Extended conversions differ from a direct Float cast:
for example `convert_srgb_to_extended_srgb` gives 0.2 and 0.4 one Float ULP
above their nearest Float representations. `convert_device_gray_to_extended_srgb`
gives 1 one Float ULP above 1. The gray-to-RGB and RGB-to-gray rounding ramps
differ in both directions near the transfer curve breakpoint. More densely
sampled channel ramps are needed to decide which intermediate arithmetic
produces those results. The generic RGB candidate is also visibly different
from the oracle's three channels, so the generic profile matrix remains open.

The five rendering intents give the same results at each tested alpha in
`convert_intents_srgb`, `convert_intents_extended_srgb`,
`convert_intents_device_rgb` and `convert_intents_gamma_gray`.

### Additional conversion measurements awaiting oracle

The conversion precision, generic RGB profile and luminance findings prompted
three groups of public probes. Each probe records the exact hexadecimal Double
bits of the stored source and returned destination components, including alpha,
plus the destination's decimal component values. A nil result is recorded as
nil. The probes use bounded, deterministic sweeps and the default rendering
intent with nil options.

- `conversion_ramp_*` samples the twelve ordered conversions among sRGB,
  extended sRGB, gamma 2.2 gray and extended gray. Each sweep covers 33 evenly
  spaced levels between zero and one, the Float values immediately on either
  side of 0.0031308, 0.04045 and one (two steps in each direction), and extended
  inputs below zero and above one where the source admits them. The RGB to RGB
  pair also varies green, blue and all three channels together. Device RGB and
  device gray have additional sweeps to both extended spaces.
- `generic_rgb_*_ramp` varies each primary separately and all three channels
  together across 33 levels and neighboring Float values at the same three
  anchors. `generic_rgb_mixed_conversion` samples independent unequal channels
  and channel permutations. All these conversions originate with the generic
  RGB convenience initializer and target sRGB.
- `gray_luminance_*` samples unequal RGB mixtures and permutations, and
  independently perturbs every channel one Float step above and below neutral
  at five intensities. Both standard and extended RGB are converted to each
  gray space. Extended RGB additionally supplies mixtures of negative, positive
  and above-one channels, as well as all-negative colors.

The holdout exercises the ramp and mixed-color measurements with other inputs,
including generic RGB mixtures and extended negative-channel gray conversion.
These additions address the unresolved rounding, profile and luminance questions
above. Their goldens are pending, so they do not yet establish any candidate
transfer function, matrix or arithmetic precision.
