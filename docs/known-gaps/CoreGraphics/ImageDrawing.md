<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/ImageDrawing

## Probes left failing

- `blend_luminosity`: at pixel (20, 8), source alpha 0.6 over the opaque
  backdrop under `.luminosity`, the oracle records bytes (59, 245, 201, 255) and
  the target gives (57, 245, 201, 255). The same colors filled as rectangles
  show the same difference: the arithmetic of the nonseparable modes is not
  settled by the goldens (BlendModes memo, "Byte-ramp comparisons") and belongs
  to `CoreGraphics/BlendModes`.

## Behavior no golden decides

Open, not verified against the oracle: the probes of this `fix` item are a closed
set (ADR-0276). The inputs that would settle each point are under "Not probed" in
the spec memo.

- `.low` and `.medium` under scaling are drawn by `draw(_:in:byTiling:)` with
  the filter of `.default` and `.high`. The goldens record them at equal size
  only. Layer rendering traps on them (`QuartzCore/LayerContents`).
- Interpolated reduction: the filter is the one `UIKit/UIImageView` Q13 shows
  through layer rendering at the default quality. No golden records it for
  `draw(_:in:byTiling:)`, for another quality, under rotation or for tiles. The
  same holds for the average over an axis of one destination pixel
  (`UIKit/UIImageView` Q47).
- Edges of a drawn image and origins between pixels: the target covers the
  destination rectangle as a fill does. No golden decides this.
- The filters clamp their taps at the edges of the image, also between tiles.
  No golden records an interpolated seam.

## Unimplemented

- Source color spaces other than device RGB, sRGB, extended sRGB, Display P3, BT.2020, BT.709, Core
  Media 709, linear sRGB and their extended forms, device gray, generic gray gamma 2.2 and RGB
  indexed palettes (`CoreGraphics/ColorSpaces.md`, "Drawing in the wide spaces"); CMYK and generic RGB need color
  conversion (`ImageIO/ImageSource/decode_jpeg_cmyk`,
  `jpeg_cmyk_drawn_ramps`).
- Destinations without four bytes per pixel.
- Decode arrays on indexed images, and pairs with equal or non-finite bounds.
- Interpolated reduction of an image to less than two device pixels on an axis,
  other than to exactly one pixel without a source map (UIImageView Q47).
- Filtered drawing under an unnamed `CGInterpolationQuality` raw value.
- A blurred layer rendered through anything but a whole-pixel unit mapping.
- Layer contents rendered under blend modes other than `normal` and `copy`.
- Sample layouts without a probe: 8-bit little-endian 16-bit words, and byte
  orders that do not fit the component size.
- Paths and transparency layers under blend modes other than `normal` and
  `copy` (`CoreGraphics/BlendModes`); `draw(_:in:byTiling:)` draws under all named
  modes into bitmaps with an alpha component.
- Images under blend modes other than `normal` and `copy` into `noneSkipFirst`
  and `noneSkipLast` bitmaps. The `CoreGraphics/BlendModes` `*_no_alpha`
  goldens fill over an opaque backdrop, so they do not show whether the unused
  byte, 0 in a new bitmap, counts as destination alpha. Open, not verified
  against the oracle (ADR-0276); the inputs are under "Not probed" in the spec
  memo.
- Drawing an image under a blend mode with an unnamed raw value. The
  `CoreGraphics/BlendModes` goldens `invalid_mode_*` record drawing as normal,
  but none of this area draws an image under one. Open, not verified against the
  oracle (ADR-0276); the inputs are under "Not probed" in the spec memo.
