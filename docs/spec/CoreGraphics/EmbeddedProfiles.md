<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/EmbeddedProfiles

[CGColorSpace.init(iccData:)](https://developer.apple.com/documentation/coregraphics/cgcolorspace/init(iccdata:))
creates a space from ICC profile data. The color space APIs and Apple's recorded
behavior for system profiles are covered in [ColorSpaces](ColorSpaces.md).
File metadata and HEIC decoding are covered in [ImageSource](../ImageIO/ImageSource.md)
and [HEIC](../ImageIO/HEIC.md).

## Target rule

The same matrix and transfer-curve matcher serves the ICC initializer and the
PNG, JPEG and HEIC decoders. It recognizes sRGB and Display P3 using the D50
colorants and the sRGB transfer function. Aliased channel tags may share a
single sampled curve. A profile description does not determine its colorimetry.
The fixed-point fields and sampled curves follow the
[ICC format](https://www.color.org/specification/ICC.1-2022-05.pdf).
The colorants use Bradford adaptation of the
[published primaries](https://www.w3.org/TR/css-color-4/) from D65 to D50.

The direct initializer retains the input profile as an unnamed RGB space, with
profile-based equality, output support and a wide-gamut flag only for Display
P3. ImageIO also retains the embedded profile in the image's unnamed space.
ImageIO uses the recognized profile's embedded description as `ProfileName`.
The target uses the first localized description in an ICC v4 tag and falls
back to the matched colorimetry's label when no usable description is present. Drawing uses
the existing RGB conversion for those primaries and curves. Bitmap creation,
drawing and image encoding use the matched raster colorimetry of the ICC space.
The target regression test decodes JPEGs with both profiles, re-encodes them,
and checks redraws in bitmaps created with the decoded space. It also checks
drawing the sRGB image into a gray bitmap.

## Probes

The three initializer goldens record an unnamed RGB space, unequal to the
corresponding named space, with output support in all cases. Only the generated
Display P3 space reports wide gamut.

The three ImageIO goldens record successful decoding. Each embedded profile
produces an unnamed space and each tagged control has the sRGB name. Both
files in each pair have the label `sRGB IEC61966-2.1` and identical recorded
samples after drawing into sRGB.

The three renamed-profile goldens record `Nashi generated sample` as
`ProfileName`, an unnamed color space and unchanged drawn samples.

| Probe | What it records |
|---|---|
| `CoreGraphics/ColorSpaces/icc_generated_srgb` | name, model, equality with the named sRGB space, `isWideGamutRGB`, `supportsOutput` |
| `CoreGraphics/ColorSpaces/icc_redescribed_srgb` | the same for another description |
| `CoreGraphics/ColorSpaces/icc_generated_display_p3` | the same for Display P3 colorants, against the named Display P3 space |
| `ImageIO/HEIC/embedded_srgb_profile` | color-space name, `ProfileName` and sRGB bitmap samples of an HEIC file with the profile and one tagged by NCLX |
| `ImageIO/ImageSource/png_generated_srgb_profile` | the same for PNG (`iCCP`; control with an `sRGB` chunk) |
| `ImageIO/ImageSource/jpeg_generated_srgb_profile` | the same for JPEG (APP2; control with Exif ColorSpace 1) |
| `ImageIO/HEIC/redescribed_srgb_profile` | color-space name, `ProfileName` and samples of an HEIC file with the re-described profile |
| `ImageIO/ImageSource/png_redescribed_srgb_profile` | the same for PNG |
| `ImageIO/ImageSource/jpeg_redescribed_srgb_profile` | the same for JPEG |

The profiles are ICC 2.1 display profiles with D50 colorants computed from the published
primaries and one 1024-entry `curv` table shared by the three channels. The `CGColorSpace`
probes build them when they run; the picture files carry the same bytes as the builder
gives for sRGB.

## Not probed

- A separately built profile cannot establish whether iOS recognizes the usual
  desktop sRGB profile by its exact bytes. That remains open.
- A picture file with a Display P3 matrix profile, an ICC v4 description with
  multiple locales, or a profile with no usable description.
- Other RGB matrix profiles are listed in [MatrixProfiles](../../known-gaps/CoreGraphics/MatrixProfiles.md).
