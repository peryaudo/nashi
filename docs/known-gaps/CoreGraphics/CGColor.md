<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGColor

`docs/spec/CoreGraphics/CGColor.md` is the memo. The public judge of the area reports 250/341 PASS
(91 FAIL): five reflection probes and 86 probes of `converted(to:intent:options:)`.

## Declarations and reflected names

Members with a documentation page that the area of solid colors does not declare (`docs/spec/CoreGraphics/CGColor.md`, "Scope"); none has an `api-docs` entry:

- 2026-12-18 `CGColor`: `init(genericCMYKCyan:magenta:yellow:black:alpha:)`, `init(headroom:colorSpace:red:green:blue:alpha:)`, `contentHeadroom`, `conversionTRCSize`, `conversionBlackPointCompensation`, `typeID`.
- 2026-12-18 `CGColorSpace`, as of 2026-12-19: the members without an entry are listed in `docs/known-gaps/CoreGraphics/ColorSpaces.md`. `init(patternBaseSpace:)` has an entry in `CoreGraphics/Patterns` (`docs/spec/CoreGraphics/Patterns.md`). The other name constants, the ICC and indexed initializers, `baseColorSpace`, `colorTable`, `copyICCData()`, `iccData`, `supportsOutput`, `isWideGamutRGB`, `isHDR()` and `CGColorSpaceCreateDeviceCMYK()` have entries in the area `CoreGraphics/ColorSpaces` (`docs/spec/CoreGraphics/ColorSpaces.md`); the target does not declare them.
- 2026-12-18 The `Encodable` and `Decodable` conformances the pages of both classes list, and `CVAttachmentValueRepresentable` of `CGColorSpace` (CoreVideo).
- 2026-12-18 `CGColor.black`, `white` and `clear` are macOS-only in Swift: the oracle compiler finds no such members on iOS. Their `api-docs` entries stay without an iOS version and the target declares none; probes of the same values use the component initializers.
- 2026-12-18 `CFDictionary` is a name without members or conformances; the functions of `CFString` and `CFDictionary` belong to a module `CoreFoundation`, which the target lacks.

The color enumerations use C declarations and Swift extensions
(`CoreGraphics/CGColorCTypes`). Named spaces use one immutable object per supported
name, returned by the Swift convenience initializer through a private protocol
initializer that assigns `self`, as in Foundation's `SharedInstanceInitializable`.
The reference classes remain Swift classes. The compiler imports an `objc_bridge(id)`
pointer typedef with the expected reflected metatype name, but rejects initializers
in extensions of CF classes. Constrained public `Hashable` extension initializers
worked in the compiler and public judge; the pre-landing API inventory check rejects
all six as public `Hashable.init` members absent from `api-docs/CoreGraphics.json`.
An internal protocol cannot expose the public initializer. A C factory taking a
C string imports an `UnsafePointer<CChar>` parameter, and a factory taking a
forward-declared NSString only imports as a Swift String initializer when Foundation
is imported. The CoreGraphics API must work independently of the Foundation overlay.
The import therefore awaits a lower-layer CFString representation and bridge or
support for the constrained initializer declaration in the API inventory check.

| Probe | The oracle records | The target gives and why |
|---|---|---|
| `reflect_CGColor` | `__C.CGColorRef` | `CoreGraphics.CGColor`; its component initializer needs the CGColorSpace reference type, whose string initializer cannot yet be imported with its public signature. The constrained initializer fails the API inventory check. |
| `reflect_CGColorSpace` | `__C.CGColorSpaceRef` | `CoreGraphics.CGColorSpace`; the current CFString alias cannot be a C factory parameter, and the public constrained initializer fails the API inventory check. |
| `reflect_CFString` | `__C.CFStringRef` | `Swift.String`; the alias preserves the existing casts until the CFString reference and NSString bridge exist below Foundation. |
| `reflect_CGColor_instance` | `__NSCFType` directly and through `Any` | `CoreGraphics.CGColor` in both records. It awaits the CoreFoundation object representation. |
| `reflect_CGColorSpace_instance` | `__NSCFType` directly and through `Any` | `CoreGraphics.CGColorSpace` in both records. It awaits the CoreFoundation object representation. |

A compiler experiment with an NSObject subclass and an explicit Objective-C name
reflected its Swift class name, even through `Any`, although `NSStringFromClass`
returned its Objective-C name. The instance probes stay failing under the
reflected-name exception.

## Conversions that differ

The transfer curves and matrices give the oracle's numbers within the tolerance for numbers, except
for the three sweeps of very large and infinite components. The probes also record each `Float`
component's bits as text, which is compared exactly, and these differ: the oracle's `Float`
arithmetic is only partly found (memo, "The arithmetic of a conversion").

| Kind | The oracle records | The target gives |
|---|---|---|
| Transfer curves and matrices, finite samples | `Float` components with the error of its own arithmetic; for example gray 1 converted to extended sRGB is 1.0000001192092896 | the same numbers within the tolerance for numbers, other last bits |
| Very large and infinite components into an encoded space | finite magnitudes, for example about 6.400808e15 for infinite RGB into extended gray | finite magnitudes that differ, 6.400823e15 for that input |
| Very large components into a linear space | the plateau, NaN and infinity classes of the memo's U38; 1.3937816212990853e19 for 1e8 | the same classes; some magnitudes one `Float` step lower |

Each row names the first differing record, the oracle's and the target's value there, the count of
differing bit strings (of numbers, for the three sweeps) and the largest difference relative to the
oracle's value.

| Probe | Components that differ | First: record | Oracle | Target | Largest relative difference |
|---|---|---|---|---|---|
| `conversion_ramp_device_gray_to_extended_gray` | 3 | `38.outputBits` | `3fa4b5dc80000000` | `3fa4b5db80000000` | 7e-07 |
| `conversion_ramp_device_gray_to_extended_srgb` | 75 | `2.outputBits` | `3fb0000020000000` | `3fb0000000000000` | 7e-07 |
| `conversion_ramp_device_rgb_to_extended_gray` | 18 | `0.outputBits` | `3fd1091960000000` | `3fd10919a0000000` | 2e-07 |
| `conversion_ramp_device_rgb_to_extended_srgb` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_extended_gray_to_extended_srgb` | 87 | `2.outputBits` | `3fb0000020000000` | `3fb0000000000000` | 7e-07 |
| `conversion_ramp_extended_gray_to_gamma_gray` | 3 | `38.outputBits` | `3fa4b5dc80000000` | `3fa4b5db80000000` | 7e-07 |
| `conversion_ramp_extended_gray_to_srgb` | 63 | `2.outputBits` | `3fb0000020000000` | `3fb0000000000000` | 7e-07 |
| `conversion_ramp_extended_srgb_to_extended_gray` | 25 | `0.outputBits` | `3fd1091960000000` | `3fd10919a0000000` | 9e-07 |
| `conversion_ramp_extended_srgb_to_gamma_gray` | 23 | `0.outputBits` | `3fd1091960000000` | `3fd10919a0000000` | 9e-07 |
| `conversion_ramp_extended_srgb_to_srgb` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_extended_srgb_to_srgb_blue` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_extended_srgb_to_srgb_green` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_extended_srgb_to_srgb_neutral` | 21 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_gamma_gray_to_extended_gray` | 3 | `38.outputBits` | `3fa4b5dc80000000` | `3fa4b5db80000000` | 7e-07 |
| `conversion_ramp_gamma_gray_to_extended_srgb` | 75 | `2.outputBits` | `3fb0000020000000` | `3fb0000000000000` | 7e-07 |
| `conversion_ramp_gamma_gray_to_srgb` | 63 | `2.outputBits` | `3fb0000020000000` | `3fb0000000000000` | 7e-07 |
| `conversion_ramp_srgb_to_extended_gray` | 18 | `0.outputBits` | `3fd1091960000000` | `3fd10919a0000000` | 2e-07 |
| `conversion_ramp_srgb_to_extended_srgb` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_srgb_to_extended_srgb_blue` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_srgb_to_extended_srgb_green` | 7 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_srgb_to_extended_srgb_neutral` | 21 | `33.outputBits` | `3f69a5c380000000` | `3f69a5c360000000` | 4e-07 |
| `conversion_ramp_srgb_to_gamma_gray` | 18 | `0.outputBits` | `3fd1091960000000` | `3fd10919a0000000` | 2e-07 |
| `convert_device_gray_to_extended_srgb` | 3 | `3.bits` | `3ff0000020000000` | `3ff0000000000000` | 1e-07 |
| `convert_device_rgb_to_device_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `convert_device_rgb_to_extended_gray` | 2 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 1e-07 |
| `convert_device_rgb_to_gamma_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `convert_extended_gray_to_extended_srgb` | 3 | `3.bits` | `3ff0000020000000` | `3ff0000000000000` | 1e-07 |
| `convert_extended_srgb_to_device_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `convert_extended_srgb_to_extended_gray` | 2 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 1e-07 |
| `convert_extended_srgb_to_gamma_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `convert_gamma_gray_to_extended_srgb` | 3 | `3.bits` | `3ff0000020000000` | `3ff0000000000000` | 1e-07 |
| `convert_generic_gray_to_generic_rgb` | 6 | `1.componentBits` | `3f847ae180000000` | `3f847ae140000000` | 2e-07 |
| `convert_initializer_generic_rgb` | 1 | `converted.bits` | `3fcd155200000000` | `3fcd1551e0000000` | 7e-08 |
| `convert_large_extended_gray_to_extended_srgb` | 12 | `6.finiteValues` | `8000025665732608.0` | `7999999895928832.0` | 3e-06 |
| `convert_large_extended_srgb_to_extended_gray` | 28 | `2.finiteValues` | `534624829440.0` | `534626238464.0` | 3e-06 |
| `convert_nonfinite_extended_srgb_to_extended_gray` | 2 | `1.finiteValues` | `6400808014839808.0` | `6400823047225344.0` | 2e-06 |
| `convert_rounding_gamma_gray` | 9 | `2.bits` | `3fe0106220000000` | `3fe0106240000000` | 4e-07 |
| `convert_rounding_srgb` | 3 | `2.bits` | `3fe0106220000000` | `3fe0106240000000` | 4e-07 |
| `convert_srgb_to_device_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `convert_srgb_to_extended_gray` | 2 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 1e-07 |
| `convert_srgb_to_gamma_gray` | 1 | `1.bits` | `3feba0dd60000000` | `3feba0dd40000000` | 7e-08 |
| `extended_rgb_to_linear_gray` | 5 | `6.outputBits` | `3fd5202fc0000000` | `3fd5202fa0000000` | 9e-08 |
| `gamma_gray_to_linear_rgb` | 21 | `6.outputBits` | `3f9e0c0d80000000` | `3f9e0c0da0000000` | 4e-07 |
| `generic_gray_to_linear` | 7 | `2.outputBits` | `3f7bdb8d00000000` | `3f7bdb8d20000000` | 7e-07 |
| `generic_rgb_blue_ramp` | 55 | `2.outputBits` | `3fb3b994e0000000` | `3fb3b994c0000000` | 6e-07 |
| `generic_rgb_green_ramp` | 27 | `2.outputBits` | `3fb2eff020000000` | `3fb2efefe0000000` | 3e-07 |
| `generic_rgb_mixed_conversion` | 17 | `0.outputBits` | `3fbfeab960000000` | `3fbfeab8c0000000` | 3e-07 |
| `generic_rgb_neutral_ramp` | 66 | `3.outputBits` | `3fbfadaca0000000` | `3fbfadac60000000` | 3e-07 |
| `generic_rgb_red_ramp` | 44 | `2.outputBits` | `3fb4085160000000` | `3fb4085140000000` | 5e-07 |
| `generic_rgb_to_linear_blue` | 18 | `2.outputBits` | `3f2d0d6ea0000000` | `3f2d0d6ec0000000` | 7e-07 |
| `generic_rgb_to_linear_gray_primary_blue` | 7 | `2.outputBits` | `3f42d27f60000000` | `3f42d27f80000000` | 7e-07 |
| `generic_rgb_to_linear_gray_primary_green` | 7 | `2.outputBits` | `3f72c40660000000` | `3f72c40680000000` | 7e-07 |
| `generic_rgb_to_linear_gray_primary_red` | 6 | `2.outputBits` | `3f5af4dae0000000` | `3f5af4db00000000` | 6e-07 |
| `generic_rgb_to_linear_green` | 20 | `2.outputBits` | `bf27a9e140000000` | `bf27a9e160000000` | 7e-07 |
| `generic_rgb_to_linear_mixed` | 11 | `3.outputBits` | `3fc1627c60000000` | `3fc1627c80000000` | 1e-07 |
| `generic_rgb_to_linear_neutral` | 45 | `2.outputBits` | `3f7bdb8d20000000` | `3f7bdb8d40000000` | 7e-07 |
| `generic_rgb_to_linear_red` | 21 | `2.outputBits` | `3f7c8f9040000000` | `3f7c8f9060000000` | 7e-07 |
| `gray_luminance_mixed_extended_srgb_to_extended_gray` | 6 | `0.outputBits` | `3fd69c8480000000` | `3fd69c8460000000` | 1e-07 |
| `gray_luminance_mixed_extended_srgb_to_gamma_gray` | 6 | `0.outputBits` | `3fd69c8480000000` | `3fd69c8460000000` | 1e-07 |
| `gray_luminance_mixed_srgb_to_extended_gray` | 6 | `0.outputBits` | `3fd69c8480000000` | `3fd69c8460000000` | 1e-07 |
| `gray_luminance_mixed_srgb_to_gamma_gray` | 6 | `0.outputBits` | `3fd69c8480000000` | `3fd69c8460000000` | 1e-07 |
| `gray_luminance_near_neutral_extended_srgb_to_extended_gray` | 20 | `1-0.outputBits` | `3fa4b5dc40000000` | `3fa4b5dbc0000000` | 4e-07 |
| `gray_luminance_near_neutral_extended_srgb_to_gamma_gray` | 20 | `1-0.outputBits` | `3fa4b5dc40000000` | `3fa4b5dbc0000000` | 4e-07 |
| `gray_luminance_near_neutral_srgb_to_extended_gray` | 20 | `1-0.outputBits` | `3fa4b5dc40000000` | `3fa4b5dbc0000000` | 4e-07 |
| `gray_luminance_near_neutral_srgb_to_gamma_gray` | 20 | `1-0.outputBits` | `3fa4b5dc40000000` | `3fa4b5dbc0000000` | 4e-07 |
| `gray_luminance_negative_to_extended_gray` | 5 | `0.outputBits` | `3fa58da6c0000000` | `3fa58daae0000000` | 3e-06 |
| `gray_luminance_negative_to_gamma_gray` | 2 | `0.outputBits` | `3fa58da6c0000000` | `3fa58daae0000000` | 3e-06 |
| `linear_decode_extended_gray_saturation` | 6 | `8.finiteBits` | `47e4c5fb80000000` | `47e4c5fb60000000` | 9e-08 |
| `linear_decode_extended_srgb_saturation` | 6 | `8.finiteBits` | `47e4c5fb80000000` | `47e4c5fb60000000` | 9e-08 |
| `linear_gray_decode` | 7 | `6.outputBits` | `3f9e0c0d80000000` | `3f9e0c0da0000000` | 4e-07 |
| `linear_gray_encode` | 32 | `1.outputBits` | `3fc8d34040000000` | `3fc8d34020000000` | 7e-07 |
| `linear_gray_staged_conversion` | 171 | `2.stagedBits` | `3fb0000020000000` | `3fafffffa0000000` | 7e-07 |
| `linear_gray_to_generic_gray` | 10 | `7.outputBits` | `3fdb8275c0000000` | `3fdb8275e0000000` | 8e-08 |
| `linear_gray_to_generic_rgb` | 30 | `7.outputBits` | `3fdb8275c0000000` | `3fdb8275e0000000` | 8e-08 |
| `linear_rgb_decode_extended` | 66 | `0.outputBits` | `3fd64dfd80000000` | `3fd64dfd60000000` | 4e-07 |
| `linear_rgb_encode` | 138 | `0.outputBits` | `3fe12fe9c0000000` | `3fe12fe9a0000000` | 7e-07 |
| `linear_rgb_staged_conversion` | 87 | `0.intermediateBits` | `3fd64dfd80000000` | `3fd64dfd60000000` | 7e-07 |
| `linear_rgb_to_generic_gray_blue` | 2 | `11.outputBits` | `3fbdcd1240000000` | `3fbdcd1220000000` | 6e-08 |
| `linear_rgb_to_generic_gray_green` | 7 | `5.outputBits` | `3fd2f79080000000` | `3fd2f79060000000` | 1e-07 |
| `linear_rgb_to_generic_gray_neutral` | 11 | `6.outputBits` | `3fd94073c0000000` | `3fd94073a0000000` | 8e-08 |
| `linear_rgb_to_generic_gray_red` | 11 | `7.outputBits` | `3fc7df9920000000` | `3fc7df9900000000` | 1e-07 |
| `linear_rgb_to_generic_rgb_blue` | 14 | `5.outputBits` | `3fd6c73820000000` | `3fd6c73800000000` | 5e-07 |
| `linear_rgb_to_generic_rgb_green` | 7 | `5.outputBits` | `3fa8b0e480000000` | `3fa8b0e4a0000000` | 9e-08 |
| `linear_rgb_to_generic_rgb_neutral` | 27 | `7.outputBits` | `3fdb8275c0000000` | `3fdb8275e0000000` | 1e-07 |
| `linear_rgb_to_generic_rgb_red` | 12 | `8.outputBits` | `3fdd363b00000000` | `3fdd363b20000000` | 1e-07 |
| `linear_srgb_decode` | 60 | `0.outputBits` | `3fd64dfd80000000` | `3fd64dfd60000000` | 4e-07 |

## Linear generic RGB

`kCGColorSpaceGenericRGBLinear` converts as a source: its components go through the generic RGB
matrix with no transfer curve. One golden records it, `icc_color_roundtrip_2` of
`CoreGraphics/ColorSpaces`, for (0.2, 0.4, 0.6, 1) into sRGB: the oracle gives (0.479634, 0.666693,
0.798431, 1.0) and this rule about (0.47909, 0.66708, 0.79830, 1.0), inside the 1/255 tolerance of a
color but with other digits. That probe still fails on the target, at its later `acescgLinear` and
`adobeRGB1998` conversions.

## Open: not recorded

- `kCGColorSpaceGenericRGBLinear` into other destinations than sRGB, gray ones included: the target
  applies the matrix and then the destination's rule. A probe would convert primaries, mixed colors
  and a ramp below 1/32 into generic RGB, gray spaces and extended linear sRGB; the last would also
  give the space's own matrix.
- `kCGColorSpaceGenericRGBLinear` as the destination of another space: the target traps.
- The bounded `kCGColorSpaceLinearSRGB` and `kCGColorSpaceLinearGray`: no golden converts to or from
  them. The target applies the rules of their extended spaces and clips to 0 to 1. A probe would
  convert components inside and outside that range both ways.

## Open: the arithmetic of the power, not verified against the oracle

The `Float` exp2 and log2 behind the components (memo, "The arithmetic of a conversion") are not
established: the recorded ramps hold too few inputs to fix the polynomial or the rounding of the
logarithm, and the item's probe set is closed. No probe records the sweeps below. Each would record
the input and output bits of one channel for several thousand `Float` values in each of
[1/512, 1/256), [1/16, 1/8), [1/4, 1/2) and [1/2, 1), and for every exact power of two.

- From sRGB into extended sRGB. The target takes this conversion as x to the power 1, so the sweep
  would show exp2(log2(x)) without the other steps.
- From extended linear gray into generic gray, and from generic gray into extended linear gray, for
  the pure power of the generic curves. The generic decoding is x / 16 below 1/32, so its power
  shows only in the binades from 1/32 up.
