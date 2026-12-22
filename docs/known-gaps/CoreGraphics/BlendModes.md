<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target, and no public probe is left failing.

Behavior that no golden covers is listed under "Not probed" in the
[spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed). Modes other than normal and copy
drawn inside or ending a transparency layer on an alpha-only bitmap end the process as
unimplemented.
