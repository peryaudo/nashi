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
P3. ImageIO uses the corresponding named space and canonical profile label for
an identified profile. Drawing uses the existing RGB conversion for those
primaries and curves, including when a CGImage is constructed with the unnamed
space directly.

## Not probed

- No public recording available for this item establishes the direct initializer's
  name, model, equality with the named space, wide-gamut flag or output support
  for generated sRGB, renamed sRGB or Display P3 matrix profiles.
- The file metadata choices and drawn samples need a recording of each format
  with the generated profile and the corresponding file tagged sRGB without ICC.
  Existing observations for HEIC with NCLX only are in the HEIC memo.
- A separately built profile cannot establish whether iOS recognizes the usual
  desktop sRGB profile by its exact bytes. That remains open.
- Other RGB matrix profiles are listed in [MatrixProfiles](../../known-gaps/CoreGraphics/MatrixProfiles.md).
