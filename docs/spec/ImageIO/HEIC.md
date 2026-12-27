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

## Not probed

- A small, asymmetric, opaque 8-bit HEIC with untagged RGB or explicit sRGB. Record type,
  count, primary index, image properties, decoder dimensions, bitmap layout and color space,
  and RGBA samples at the centers of differently colored regions. For the same file,
  record UIImage size, scale, image orientation and backing-image properties.
- The same nonsquare pattern with Exif orientation 6, with a container rotation alone,
  and with both. Record the source's orientation property, decoded dimensions and corner
  colors, and UIImage size and orientation. These distinguish stored orientation from a
  transform already applied to the pixels.
- An image with a separate alpha item containing transparent, translucent and opaque
  regions, and a wide-gamut image tagged with NCLX Display P3 or an RGB ICC profile.
  Record the alpha and color-space properties, CGImage alpha layout and color space,
  and RGBA samples drawn into a named destination color space.
- A 10-bit HEIC. Record the source depth, bitmap bit depth, color space, and samples
  rendered into named 8-bit and 16-bit destinations. The current decoder requests 8-bit RGBA.
- A container with two top-level images and a primary image other than the first.
  Record image order, primary index and which image UIImage loads.
