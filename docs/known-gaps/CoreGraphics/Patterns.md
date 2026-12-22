<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Patterns gaps

Every public probe of the area passes on the target. What follows is open.

## Differs from what the oracle records

- A callback closure with captures: the oracle rejects it at compile time ("a C function pointer
  cannot be formed from a closure that captures context", `compile_capturing_draw_callback`); Nashi
  compiles it and traps as unimplemented when it is stored in `CGPatternCallbacks` (ADR-0293).

## Trapped as unimplemented (no observation)

The oracle records nothing for these; the target ends with `nashiUnimplemented`.

- Painting with non-finite bounds, matrix, steps or phase (null bounds paint nothing, as recorded).
- A step shorter than one device pixel; a cell above 16384 pixels on a side or 2^24 pixels in all;
  a lattice of more than 2^22 cells or 2^30 cell pixels; a lattice that rounding makes degenerate.
- A pattern on a half-float bitmap; an image mask drawn while the fill is a pattern; an image in a
  pattern color space; a pattern space as the base of an indexed space; a `CGColor` of a pattern
  space without a pattern.
- `setFillColorSpace` and `setStrokeColorSpace` with a CMYK, Lab, XYZ or indexed space.

## Open, not probed

- Where the lattice starts in a UIKit renderer context and behind a layer's pattern background color:
  Nashi takes the bitmap's own space as the default user space, so the flip and scale UIKit sets up
  do not move it.
- Seams between abutting cells whose lattice origin is fractional or that are turned: Nashi clips each
  cell with antialiasing. The rounding under rotation and shear is Nashi's choice within the one pixel
  that the tiling modes allow. See "Not probed" in the memo.
- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/Patterns.md`: CGContext fills, strokes and clips with a pattern over a shape whose edges cover pixels in part (an ellipse, a slanted line, a rectangle at fractional coordinates), under the normal and copy blend modes: the edge pixel values.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/Pattern.swift`:180: CGContext fills and strokes with a pattern under clip(to:mask:) with a partly transparent mask: the pixel values (the mask should cover the paint once).
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/BitmapContext.swift`:271: UIImage.draw of a template image with no tint while the context's fill is a CGPattern: the drawn color.
