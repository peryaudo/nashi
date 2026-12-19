<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The latest public `make conform FILTER=CoreGraphics/BitmapContext` run reported
227/230 PASS (3 FAIL). The previously listed 55 path and clip traps now pass,
and `clip_mixed_infinite_path` passes.

The remaining failing public probes are:

- `clip_infinite_extent_coverage`
- `clip_infinite_extent_sizes`
- `clip_infinite_extent_corner_sweep`

Each fails on exact alpha bytes of clips with one positive infinite path extent.
The additional complete maps establish the general shape, constructor differences,
and dependence of the diagonal edge slopes on shifts, transforms and bitmap
size. They do not establish the exact endpoint conversion or rounding. The
failures await the path-element and finite-contour oracle observations described
under "Not probed" in the BitmapContext memo. They are unresolved probe findings
and do not meet any of the four cases for leaving a public probe failing.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
