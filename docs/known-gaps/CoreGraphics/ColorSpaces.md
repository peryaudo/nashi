<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ColorSpaces gaps

`make conform FILTER=CoreGraphics/ColorSpaces` reports `public 315/332 PASS (11 FAIL, 6 TRAP)`
(2026-12-23). The 17 public probes left, by cause:

## Profile bytes (6 FAIL)

`icc_length_1`, `icc_length_2`, `icc_length_3`, `icc_length_4`, `icc_length_5`, `icc_length_6`.
The oracle records the byte count of Apple's profile of each named space, from 356 (linear gray) to
55280 (generic CMYK). `copyICCData()` on the target gives Nashi's own profile, a header and a
description tag, of 220 to 276 bytes. Apple's profiles are Apple's data and are not recorded
(memo, "How to record"), so the counts cannot be reproduced. Nashi's profiles carry no colorant,
curve or table tags, so another color library cannot convert colors with them.

## Conversion arithmetic (6 TRAP)

The oracle records converted components; the target ends with `nashiUnimplemented`.

- `CGColor.converted(to:intent:options:)` from the PQ and HLG spaces, ACEScg, Adobe RGB (1998),
  DCI-P3 and ROMM RGB, which `CoreGraphics/WideSpaceConversions` did not name, and from generic
  CMYK, which needs the bytes of Apple's profile (PROMPT.md §2.1.8). The same member traps into
  these spaces. Each probe ends at the first of its inputs that traps. Components (0.2, 0.4, 0.6)
  converted to sRGB, as the oracle records them, all with alpha 1:

  | Probe | Space | Oracle |
  |---|---|---|
  | `icc_color_roundtrip_1` | `displayP3_HLG` | [0.073432, 0.315366, 0.485191] |
  | `icc_color_roundtrip_1` | `displayP3_PQ_EOTF` | [0, 0.313532, 0.815602] |
  | `icc_color_roundtrip_2` | `acescgLinear` | [0.227459, 0.682851, 0.81834] |
  | `icc_color_roundtrip_2` | `adobeRGB1998` | [0, 0.400497, 0.612443] |
  | `icc_color_roundtrip_3` | `dcip3` | [0.034025, 0.340358, 0.568525] |
  | `icc_color_roundtrip_3` | `rommrgb` | [0, 0.509488, 0.689594] |
  | `icc_color_roundtrip_3` | `itur_2020_HLG` | [0, 0.320965, 0.48502] |
  | `icc_color_roundtrip_3` | `itur_2020_PQ_EOTF` | [0, 0.315971, 0.819629] |
  | `icc_color_roundtrip_4` | `displayP3_PQ` | [0, 0.313532, 0.815602] |
  | `icc_color_roundtrip_4` | `itur_2020_PQ` | [0, 0.315971, 0.819629] |
  | `icc_color_roundtrip_4` | `itur_2100_HLG` | [0, 0.320965, 0.48502] |
  | `icc_color_roundtrip_5` | `itur_2100_PQ` | [0, 0.315971, 0.819629] |
  | `icc_color_roundtrip_5` | `itur_709_HLG` | [0.150611, 0.311358, 0.47262] |
  | `icc_color_roundtrip_5` | `itur_709_PQ` | [0.06943, 0.311412, 0.794295] |
  | `icc_color_roundtrip_cmyk` | `genericCMYK` (0.2, 0.4, 0.6, 0.1) | [0.692492, 0.537545, 0.390251] |

- An indexed color over generic XYZ traps too, since how its bytes scale is not established (no
  public probe).

## Indexed color over generic Lab (1 FAIL)

`indexed_conversion_lab_table_2`. Table entry 0, bytes (88, 118, 140), converts to sRGB as
[72, 85, 61] bytes on the oracle and [71, 85, 61] on the target, whose red is 71.4 before rounding.
The other recorded entries agree (memo, "Lab"). Open, not verified against the oracle: the byte
rounding. To record: the sRGB and extended sRGB components of a 256-entry table that steps one byte
at a time around (88, 118, 140) in L, a and b separately and holds far out-of-gamut entries such as
(128, 255, 0) and (128, 0, 255).

## Lab

These stay open; the inputs to record are under "Lab", "Not probed", of the memo.

- `CGColor.init(colorSpace:components:)` in a space recreated from the generic Lab profile with L
  outside 0 to 100 or a or b outside -128 to 127 (NaN and infinities among them) ends with
  `nashiUnimplemented`.
- A space recreated from the profile of generic Lab has one recorded color. Open, not verified
  against the oracle. To record: components and conversions to sRGB and extended sRGB of
  (25, -60, 40, 1), (75, 0, 0, 1) and (50, -100, 100, 1) from it, beside the named space.
- Conversions of Lab colors into other spaces than sRGB and extended sRGB are not verified against
  the oracle, and those of indexed Lab colors end with `nashiUnimplemented`.
- `UIColor.description` of a Lab color ends with `nashiUnimplemented`.

## Conversions that differ within the tolerance

The members below convert, and their components differ from the oracle's by less than the 1/255 the
judge allows. Components (0.2, 0.4, 0.6) to sRGB:

| Source | Oracle | Target |
|---|---|---|
| `displayP3`, `extendedDisplayP3` | [0.103986, 0.405943, 0.616995] | [0.104056, 0.405932, 0.617002] |
| `linearDisplayP3`, `extendedLinearDisplayP3` | [0.430159, 0.671465, 0.81154] | [0.430182, 0.671457, 0.811546] |
| `coreMedia709` | [0.22824, 0.444014, 0.640007] | [0.228240, 0.444014, 0.640007] |
| `itur_2020`, `extendedITUR_2020` | [0, 0.381971, 0.598476] | [0, 0.381961, 0.598481] |
| `itur_2020_sRGBGamma` | [0, 0.415172, 0.620004] | [0, 0.415162, 0.620009] |
| `linearITUR_2020`, `extendedLinearITUR_2020` | [0.255986, 0.682343, 0.813734] | [0.256050, 0.682333, 0.813739] |
| `genericXYZ` | [0, 0.792261, 0.88921] | [0, 0.792250, 0.889060] |
| `genericRGBLinear` | [0.479634, 0.666693, 0.798431] | [0.479110, 0.667160, 0.798325] |

Of these probes only `icc_color_roundtrip_xyz` passes; the other rows are behind a trap above.
`Sources/UIKit/Tests/ColorConversionTests.swift` checks these members against values it computes
from the published colorimetry, not against these rows.

## Wide-space conversions not verified against the oracle (open)

`CoreGraphics/WideSpaceConversions` adds and changes no probe, so the points below stay open. Each
needs a new probe and an oracle request; until then the target's choice (memo, "Wide spaces") is not
verified against the oracle.

- Conversions into `linearDisplayP3`, `extendedDisplayP3`, `itur_2020`, `extendedITUR_2020`,
  `linearITUR_2020`, `itur_2020_sRGBGamma`, `itur_709`, `coreMedia709` and `genericXYZ`: the goldens
  record conversions out of them only. To record: the sRGB primaries, white, mid gray and
  (0.2, 0.4, 0.6), converted from sRGB into each.
- Negative and above-one components of the extended forms with a power curve: the target mirrors the
  power for negative values. To record: components -0.5 and 1.5 of `extendedITUR_2020` and of the
  extended variants of `itur_709` and `coreMedia709`, converted to `extendedSRGB`.
- The unnamed variants of `itur_709`, `coreMedia709` and `itur_2020_sRGBGamma`. To record:
  (0.2, 0.4, 0.6) from each, converted to `extendedSRGB`.
- The supported spaces that share a probe with a trapping one. `icc_color_roundtrip_1` to
  `icc_color_roundtrip_5` each trap, so none of their recorded values is judged for Display P3,
  BT.2020, BT.709, the linear forms or `genericRGBLinear`; `icc_color_roundtrip_xyz` judges
  `genericXYZ`. To record: each of these spaces in a probe of its own, apart from PQ, HLG, ACEScg,
  Adobe RGB (1998), DCI-P3 and ROMM RGB.
- An indexed color over `genericXYZ`: how a table byte scales into XYZ is not established and the
  target traps. To record: the conversion of entries with table bytes 0, 128 and 255.

## Drawing in the wide spaces (open, no public probe)

`CGContext.draw(_:in:byTiling:)` draws RGB and RGB indexed images whose samples are in Display P3,
BT.2020, BT.709, Core Media 709 or linear sRGB, or an extended form of one, into the bitmaps it
drew into before. The samples convert as the memo says ("Wide spaces"). `CoreGraphics/WideSpaceConversions`
adds no probe, so the drawn bytes are not verified against the oracle. To record: the bytes in an
sRGB bitmap after drawing a one-pixel image of (0.2, 0.4, 0.6), opaque and half transparent
premultiplied, in `linearSRGB`, `linearDisplayP3`, `itur_2020`, `linearITUR_2020`,
`itur_2020_sRGBGamma`, `itur_709`, `coreMedia709` and the extended forms.

These stay unimplemented and open, not verified against the oracle, since no golden or
documentation page establishes their layout:

- `CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)` with an 8-bit
  bitmap in BT.2020, BT.709, Core Media 709, XYZ or a linear or extended form, so nothing draws into
  these spaces through it. To record: which of these spaces and layouts it accepts, and the bytes
  after filling each with a color, setting `setFillColor(gray:alpha:)` and
  `setFillColor(red:green:blue:alpha:)` and drawing an sRGB image.
- Drawing an image whose samples are in generic XYZ: how a sample scales into XYZ is not
  established. To record: the sRGB bytes after drawing samples 0, 128 and 255.
- Drawing an image in these spaces into a gray or alpha-only bitmap under the modes that observe
  plain device and sRGB sources only.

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

- Review finding open, not verified against the oracle: `docs/known-gaps/CoreGraphics/ColorSpaces.md`:76: CGColor.converted(to:intent:options:) between the Display P3, BT.2020, BT.709, linear or XYZ spaces and the gray or generic RGB spaces, in either direction, and with NaN, infinite or very large components from these spaces, is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageDrawing.swift`:325: CGContext.draw(_:in:byTiling:) of a BT.2020 or Display P3 image into a UIGraphicsImageRenderer context with the automatic range ends with nashiUnimplemented; the range and bytes the renderer gives there are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGGradient.swift`:41: CGGradient.init(colorSpace:colorComponents:locations:count:), CGGradient.init(colorsSpace:colors:locations:) and a CGShading made with the generic XYZ space end with nashiUnimplemented; whether the simulator makes them and the colors it draws are not verified against the oracle.
- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/ColorSpaces.md`:567: CGColor.converted(to:intent:options:) of an indexed color over generic Lab whose table entry is outside the sRGB gamut, such as bytes (128, 255, 0) or (128, 0, 255), into sRGB and extended sRGB: whether the components are clipped to 0 to 1, in extended sRGB too.
