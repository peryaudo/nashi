<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/HEIC

The ImageIO calls used here follow the API descriptions cited in [ImageSource](ImageSource.md)
under [type], [count], [primary], [props] and [image]. UIKit's file initializer uses the decoded
image and its orientation through the existing UIImage loading path.
[UIImage file initializer](https://developer.apple.com/documentation/uikit/uiimage/init(contentsoffile:))

ADR-0389 and [Optional codecs](../toolchain/optional-codecs.md) describe the optional system
library. The no-library diagnostic is a Nashi deployment rule. The decoder uses libheif for
image items, container transforms, and RGB conversion. It reads the TIFF orientation
from an Exif item when present, uses an embedded RGB ICC profile when available, and maps
NCLX primaries and transfer characteristics to Core Graphics spaces otherwise. Untagged
decoded RGB uses sRGB. These choices have no HEIC oracle recordings yet.

## Probes

Ten public probes in `conformance/probes/ImageIO/HEIC/`, the number the item's goal gives; there
is no holdout probe. Each holds its file as bytes, made on Linux by libheif 1.17.6 and the x265
encoder of its plugin package (not installed, only unpacked for the making) from flat quadrants
whose values the probe's header names. The files are lossy 4:2:0 HEVC at quality 95 with an NCLX
color tag. No oracle recording exists yet.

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

The probes need the area in `conformance/TARGET_AREAS.txt` and, on a Linux build, `libheif` with
its HEVC decoder. The comparator has no way yet to skip them where the library is absent.

What no probe asks is in [the known gaps](../../known-gaps/ImageIO/HEIC.md).
