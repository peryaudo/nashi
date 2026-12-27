<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/HEIC: known gaps

The public probes are listed in [the memo](../../spec/ImageIO/HEIC.md).
The following inputs have no recording.

- An embedded RGB ICC profile other than the generated sRGB one of `embedded_srgb_profile`:
  the color space, profile name and samples.
- A 10-bit image drawn into a 16-bit destination.
- A mirrored container (`imir`), other container rotations, and Exif orientations other than 6.
- A premultiplied alpha item, and an image with alpha loaded by `UIImage(contentsOfFile:)`.
- A tiled (grid) image, an image sequence, and a `mif1` file whose major brand is not HEVC.
- Open, not verified against the oracle: `CGImageSourceCreateThumbnailAtIndex` on a
  non-square HEIC with a container rotation (reported orientation 6), with the transform
  option on and off at the same maximum pixel size. The target is meant to apply the reported
  orientation when the option is on. A recording of the thumbnail dimensions and corner
  colors for both settings could settle it. The goal's ten public probes are all used.
- A damaged or cut-off file.

Comparator selection for `conformance/probes/ImageIO/HEIC/` when libheif is absent
is tracked as `harness/areas-of-optional-libraries` in [BACKLOG.md](../../../BACKLOG.md).

- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageIO.swift`:307: CGImageSourceCreateImageAtIndex with kCGImageSourceSubsampleFactor above 1 on an HEIC file: the target returns the full-size image.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Codecs/heif.h`:38: A 10-bit HEIC with alpha, or a 12-bit HEIC: the target's CGImage has 8 bits per component while Depth reports the source depth.
- Review finding open, not verified against the oracle: `Sources/ImageIO/HEIC.swift`:80: A monochrome HEIC, with or without a gray ICC profile: the target reports ColorModel RGB and gives an RGB CGImage.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageIO.swift`:269: CGImageSourceCopyProperties on an HEIC file, and the {Exif}, {TIFF} and DPI entries of CGImageSourceCopyPropertiesAtIndex: the target gives only FileSize and ImageCount for the container and no metadata dictionaries per image.
