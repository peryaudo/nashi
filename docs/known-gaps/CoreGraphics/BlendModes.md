<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target, and no public probe is left failing.

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed). The nonseparable modes on gray
bitmaps with skipped alpha or with a transparency layer, and modes other than normal and copy on
alpha-only bitmaps, end the process as unimplemented.
