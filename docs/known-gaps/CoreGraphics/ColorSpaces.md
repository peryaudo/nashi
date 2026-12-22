<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ColorSpaces gaps

`make conform FILTER=CoreGraphics/ColorSpaces` reports `public 303/329 PASS (10 FAIL, 16 TRAP)`
(2026-12-21). The 26 public probes left, by cause:

## Profile bytes (6 FAIL)

`icc_length_1`, `icc_length_2`, `icc_length_3`, `icc_length_4`, `icc_length_5`, `icc_length_6`.
The oracle records the byte count of Apple's profile of each named space, from 356 (linear gray) to
55280 (generic CMYK). `copyICCData()` on the target gives Nashi's own profile, a header and a
description tag, of 220 to 276 bytes. Apple's profiles are Apple's data and are not recorded
(memo, "How to record"), so the counts cannot be reproduced. Nashi's profiles carry no colorant,
curve or table tags, so another color library cannot convert colors with them.

## Conversion arithmetic, outside the item (16 TRAP)

The oracle records converted components; the target ends with `nashiUnimplemented`.

- `CGColor.converted(to:intent:options:)` from Display P3, BT.2020, BT.709, HDR and other wide
  spaces, generic CMYK, generic XYZ and generic linear RGB: `icc_color_roundtrip_1`,
  `icc_color_roundtrip_2`, `icc_color_roundtrip_3`, `icc_color_roundtrip_4`,
  `icc_color_roundtrip_5`, `icc_color_roundtrip_cmyk`, `icc_color_roundtrip_xyz`.
  Display P3 has since gained a conversion among RGB and gray spaces
  (`UIKit/UIGraphicsImageRenderer`); the counts and causes here were not judged again with it.
- The same member from an indexed color over generic Lab: `indexed_conversion_lab_above_range`,
  `indexed_conversion_lab_below_range`, `indexed_conversion_lab_nan`,
  `indexed_conversion_lab_negative_infinity`, `indexed_conversion_lab_positive_infinity`,
  `indexed_conversion_lab_table_1`, `indexed_conversion_lab_table_2`.
- `CGColor.init(colorSpace:components:)` in a Lab space, whose component ranges and clamping are
  not established: `icc_color_roundtrip_lab`, `indexed_lab_color`.

## Base space of a space without one (4 FAIL)

`variant_named_comparison_1_5`, `variant_named_comparison_2_5`, `variant_named_comparison_3_5`,
`variant_named_comparison_4_5`. `CGColorSpaceCopyBaseColorSpace(_:)` gives null through its
non-optional type. In these probes the oracle records an entry for each input with empty `equal`
and `identical` lists and a nil `name`: the `guard let` took the null as present. The probes
`base_copy_variant_*` record `present=false` for the same result and pass. On the target the
comparisons end by signal 11 when they read the null result.

## Indexed spaces over an HDR or extended-range base (no public probe)

No golden records these members of an indexed space over a base other than sRGB and Display P3
(`indexed_traits_sRGB`, `indexed_traits_displayP3`); the goldens `indexed_base_*` record that such
bases are accepted, but none of these members.

- Over a base with a transfer function or extended range (for example `itur_2100_PQ`,
  `itur_2100_HLG`, `extendedSRGB`, `extendedLinearSRGB`, `genericXYZ`), the target ends with
  `nashiUnimplemented` in `isHDR()`, `CGColorSpaceUsesITUR_2100TF`, `CGColorSpaceIsPQBased`,
  `CGColorSpaceIsHLGBased` and `CGColorSpaceUsesExtendedRange`.
- Over these bases, as over every base, `isWideGamutRGB` and `supportsOutput` give false, which the
  oracle has shown over sRGB and Display P3 only.

Recording all seven members over each HDR and extended-range base would settle both. The item adds
no probe, so this is left to a later one.

2026-12-19 (spec): these members have a documentation page under
https://developer.apple.com/documentation/coregraphics/cgcolorspace and no `api-docs` entry, since the
area does not cover them (`docs/spec/CoreGraphics/ColorSpaces.md`, "Scope"):

- `init(calibratedGrayWhitePoint:blackPoint:gamma:)`,
  `init(calibratedRGBWhitePoint:blackPoint:gamma:matrix:)`, `init(labWhitePoint:blackPoint:range:)`,
  `init(propertyListPlist:)`, `copyPropertyList()` and `typeID`.
- `init(iccBasedNComponents:range:profile:alternate:)`, which takes its profile from a `CGDataProvider`.
- `init(platformColorSpaceRef:)`, deprecated since iOS 15.0 and no longer supported by its page.
- The conformances `Encodable`, `Decodable` and `CVAttachmentValueRepresentable` (CoreVideo).

The generic RGB and generic gray names and `CGColorSpaceGetName` have Objective-C pages only
(https://developer.apple.com/documentation/coregraphics/kcgcolorspacegenericrgb,
https://developer.apple.com/documentation/coregraphics/kcgcolorspacegenericgray,
https://developer.apple.com/documentation/coregraphics/cgcolorspacegetname), so no Swift declaration of them
is specified.
