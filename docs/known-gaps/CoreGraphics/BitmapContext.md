<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Rectangle drawing, bitmap creation, paths and clipping are judged on the Nashi target.
The latest public `make conform FILTER=CoreGraphics/BitmapContext` run reported
226/227 PASS (1 FAIL). The previously listed 55 path and clip traps now pass.

`clip_infinite_extent_coverage` fails on exact alpha bytes of clips with one
positive infinite path extent. The complete maps establish the general shape
and the constructor differences, but the diagonal edge slopes vary with shifts
and transforms. The remaining failure awaits the oracle observations described
under "Not probed" in the BitmapContext memo and is a probe finding rather
than an absent-module or absent-type gap.

Unsupported creation inputs trap pending implementation and oracle coverage:
color spaces beyond DeviceRGB, sRGB and DeviceGray, component widths other
than 8, and raw alpha and order flags outside the observed domains. The
five-bit DeviceRGB, premultipliedLast, default-order combination returns nil
(`create_five_bits`); other five-bit formats, including the documented
RGB noneSkipFirst layout, trap. The recorded unsupported 8-bit format pairs
and zero caller stride return nil.

Blend modes other than normal and copy trap at `setBlendMode(_:)`. These modes
await their own implementation and observations.
