<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/HEIC: known gaps

The goal's ten public probes are listed in [the memo](../../spec/ImageIO/HEIC.md).
The following inputs have no recording.

- An embedded RGB ICC profile: the color space, profile name and samples.
- A 10-bit image drawn into a 16-bit destination.
- A mirrored container (`imir`), other container rotations, and Exif orientations other than 6.
- A premultiplied alpha item, and an image with alpha loaded by `UIImage(contentsOfFile:)`.
- A tiled (grid) image, an image sequence, and a `mif1` file whose major brand is not HEVC.
- Thumbnails of an HEIC file.
- A damaged or cut-off file.

Comparator selection for `conformance/probes/ImageIO/HEIC/` when libheif is absent
is tracked as `harness/areas-of-optional-libraries` in [BACKLOG.md](../../../BACKLOG.md).
