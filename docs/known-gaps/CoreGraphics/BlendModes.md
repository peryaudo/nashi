<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target, and no public probe is left failing.

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed). On an alpha-only bitmap, an image
drawn in a layer under modes other than normal and copy ends the process as unimplemented for
indexed, straight-alpha-first gray, little-endian gray and 16-bit gray images, 16-bit straight-alpha-first
and skipped-alpha-first RGB images, 16-bit RGB images without a 16-bit byte order, and images of
component depths other than 8 and 16. Into a gray bitmap, image masks, floating-point components,
decode arrays, other color spaces and other component depths end it too, as do
`CALayer.render(in:)` into a gray bitmap and any image drawn on an alpha-only bitmap outside a layer.
