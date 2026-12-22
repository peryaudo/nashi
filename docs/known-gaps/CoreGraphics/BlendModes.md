<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target, and no public probe is left failing.

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed). On an alpha-only bitmap, an image
drawn in a layer under modes other than normal and copy ends the process as unimplemented for
indexed and straight-alpha gray images, little-endian premultiplied-last, straight-alpha RGB and
gray images, and images of other than 8 bits per component.
