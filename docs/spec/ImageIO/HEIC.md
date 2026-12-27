<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/HEIC

The ImageIO calls used here follow the API descriptions cited in [ImageSource](ImageSource.md)
under [type], [count], [primary], [props], [image] and [turn]. UIKit's file initializer uses the decoded
image and its orientation through the existing UIImage loading path.
[UIImage file initializer](https://developer.apple.com/documentation/uikit/uiimage/init(contentsoffile:))

ADR-0389 and [Optional codecs](../toolchain/optional-codecs.md) describe the optional system
library. When libheif is absent, recognition of the HEIC file traps and names libheif.
libheif decodes the image and applies its container transforms. ImageIO keeps the clean
aperture, reverses the orientation transform on the decoded pixels, and reports orientation
from the selected item's container properties. UIKit presents that orientation through
the existing UIImage loading path. When a thumbnail is made from a HEIC image with
`kCGImageSourceCreateThumbnailWithTransform` enabled, the target applies the selected
image's reported orientation through the existing thumbnail renderer. The documented
transform option is the basis for this behavior. The public goldens cover the stored
image and reported orientation, and the thumbnail itself is listed under Not probed.

## Oracle observations

- `source_opaque_properties` records `public.heic`, one image, and primary index zero.
  The image properties report RGB, source dimensions and depth, orientation 1, the profile
  name `sRGB IEC61966-2.1`, and a numeric primary marker of 1. The alpha and named-color-space
  properties are absent for this file.
- `orientation_exif_six`, `orientation_container_rotation`, and `orientation_rotation_and_exif`
  all record the same stored dimensions and sample positions for ImageIO and the backing
  CGImage. Exif orientation 6 alone leaves the reported orientation at 1. The clockwise
  container rotation yields orientation 6, with or without that Exif tag. UIKit reports
  `.right` and swaps the logical size when the container specifies the rotation.
- `decoded_opaque_image` and `file_opaque_uiimage` record 8-bit sRGB in four bytes per pixel
  with the last byte skipped. `decoded_alpha_item` records the same layout with straight
  alpha in the last byte and a true source alpha property. Its drawn samples show the
  effect of the alpha channel in the destination.
- `decoded_display_p3` records the profile name `Display P3` and a named Display P3 space
  on the CGImage. The samples are drawn into sRGB.
- `decoded_ten_bit` records a 10-bit sRGB image with 32-bit little-endian RGB101010 pixels
  and two leading padding bits. The decoder preserves the three 10-bit components.
- `primary_second_image` records the two images in file order and primary index 1.
  The primary marker occurs only on the second image. UIImage loads the first image.

The later `embedded_srgb_profile` golden records an unnamed space for the
generated sRGB ICC profile, with the same profile label and drawn samples as its
NCLX control. See [EmbeddedProfiles](../CoreGraphics/EmbeddedProfiles.md).

## Probes

Twelve public probes in `conformance/probes/ImageIO/HEIC/`: ten of the HEIC item and two of
CoreGraphics/EmbeddedProfiles (`embedded_srgb_profile`, `redescribed_srgb_profile`); there is no holdout probe. Each holds its file as bytes, made on Linux by libheif 1.17.6 and the x265
encoder of its plugin package (not installed, only unpacked for the making) from flat quadrants
whose values the probe's header names. The files are lossy 4:2:0 HEVC at quality 95 with an NCLX
color tag, except that one of the two files of `embedded_srgb_profile` and the file of
`redescribed_srgb_profile` carry an ICC profile in place of it. `redescribed_srgb_profile`
waits for an oracle golden; the others have one.

| Probe | Input | What the recording tells |
|---|---|---|
| `source_opaque_properties` | opaque 8-bit, sRGB, 64 x 48 | type, count, primary index, image properties |
| `decoded_opaque_image` | the same | bitmap layout, color-space name, samples of the four quadrants |
| `file_opaque_uiimage` | the same | size, scale, orientation and backing image of `UIImage(contentsOfFile:)` |
| `orientation_exif_six` | Exif orientation 6 alone | whether the Exif value turns the pixels, sets an orientation, or neither |
| `orientation_container_rotation` | container rotation alone | decoded dimensions and corners, and what orientation is reported |
| `orientation_rotation_and_exif` | both | whether the two turns add up |
| `decoded_alpha_item` | alpha 0, 128, 255 in an auxiliary item | alpha properties, layout, premultiplication |
| `decoded_display_p3` | NCLX Display P3 | color space and its conversion into sRGB |
| `decoded_ten_bit` | 10-bit | source depth, layout, samples in 8-bit sRGB |
| `primary_second_image` | two images, the second primary | order, primary index, the image UIImage loads |
| `embedded_srgb_profile` | a generated sRGB matrix profile; the same pixels with NCLX | color-space name, profile name, samples ([EmbeddedProfiles](../CoreGraphics/EmbeddedProfiles.md)) |
| `redescribed_srgb_profile` | the same profile with another description | color-space name, profile name, samples |

The area is registered in `conformance/TARGET_AREAS.txt`. On Linux the probes require
`libheif` with its HEVC decoder. [BACKLOG.md](../../../BACKLOG.md) assigns comparator
selection on hosts without libheif to `harness/areas-of-optional-libraries`. The
`FrameworkBuildTests` HEIC tests exercise header recognition and the named trap, including
a rebuild of ImageIO with libheif hidden from pkg-config.

## Not probed

Inputs without an oracle recording are in [the known gaps](../../known-gaps/ImageIO/HEIC.md).
