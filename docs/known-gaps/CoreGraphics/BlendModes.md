<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target. Five public probes are left failing, on gray bitmaps:

- `gray_every_mode_alpha_compositing` and `gray_every_mode_alpha_separable`: plusDarker,
  plusLighter, colorBurn and exclusion over a gray bitmap with alpha follow no derived rule, and
  some half-covered pixels differ by 2 bytes or more.
- `gray_every_mode_opaque_separable`: colorDodge at a half-covered pixel.
- `gray_layer_image_compositing`: images under destinationAtop on a gray bitmap with alpha.
- `gray_layer_image_separable`: colorDodge and colorBurn at a half-covered pixel.

Each waits for goldens that determine the rule (the memo's "Not probed").

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed). On an alpha-only bitmap, an image
drawn in a layer under modes other than normal and copy ends the process as unimplemented for
indexed, straight-alpha-first gray, little-endian gray and 16-bit gray images, 16-bit straight-alpha-first
and skipped-alpha-first RGB images, 16-bit RGB images without a 16-bit byte order, and images of
component depths other than 8 and 16.
