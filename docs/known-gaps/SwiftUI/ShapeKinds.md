<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ShapeKinds

The behavior this area covers is in [the memo](../../spec/SwiftUI/ShapeKinds.md). The following is not covered and has no declaration on the target. Pages read
2026-12-23: those in the memo's table, and the member lists of https://developer.apple.com/documentation/swiftui/shape and the type pages.

## Stroke and fill forms

- `Shape.stroke(lineWidth:)`, `stroke(_:lineWidth:antialiased:)`, `stroke(_:style:antialiased:)`.
- The types `StrokeShapeView`, `StrokeBorderShapeView`, `_ShapeView`, `FillShapeView`, `ShapeView` and their members, so a filled or stroked view cannot be filled or
  stroked again. `strokeBorder` returns an opaque view.
- `ShapeStyle.foreground` and `ForegroundStyle` as the default content of `strokeBorder(_:lineWidth:antialiased:)` and `strokeBorder(_:style:antialiased:)`: the content
  must be written, or the form without one used.

## Members of the new types

- `Shape.sizeThatFits(_:)` and any witness of it; `animatableData` of these types and of `RectangleCornerRadii`.
- `RectangleCornerRadii.subscript(corner:)` (iOS 26.0) with `Edge.Corner`.
- The conformances to `RoundedRectangularShape` (iOS 26.0) and `Circle`'s to `ChartSymbolShape`.

## Other paths and shapes

- `Path.addEllipse(in:transform:)` and the other building members named in [Shapes](Shapes.md), `Path.strokedPath(_:)`.
- The static members of `Shape`: `circle`, `ellipse`, `capsule`, `capsule(style:)`, the `rect` forms, `buttonBorder`, `containerRelative`, `textInputBorder`.
- `ConcentricRectangle`, `ContainerRelativeShape`, `ButtonBorderShape`, `AnyShape`; trimming, transforming and set operations.

## Public probes left failing

- `stroked_style_dashed_path`: the elements of the records `circle`, `circleShifted`, `small`, `large`, `capsule20`, `capsule100`, `quadratic`, `smallQuadratic` and `largeQuadratic`, and with them
  some last digits of `currentPoint` and of `boundingRect` (largest 0.002 points, the height of `quadratic`). Where the curves of a dashed offset are cut and where their control points lie follows no
  rule found: the oracle records 10 and 22 elements for the capsules and 6 for the small quadratic, the target 11, 25 and 8. The same question for Core Graphics is in
  [its gaps file](../CoreGraphics/PathDerived.md). The outlines lie on each other: sampled at 101 points on each element of one and measured against chords of the other, both ways, the largest
  distance is 0.06 points (the circle of radius 200), 0.033 on the capsules and under 0.004 elsewhere. A recording of the offsets of single Bézier pieces of many shapes could settle it.
- `nan_input_stroked`: all four records. The oracle records 29 elements of NaN for `origin` and `size`, 31 finite and NaN elements with bounds (0, 2, 110, 70) for `radius` and 20 NaN elements for
  `lineWidth`; the target gives an empty outline for each, so that nothing is drawn. The elements follow no rule found.
- `infinite_input_stroked`: the record `lineWidth` alone. The oracle records 20 elements of NaN and bounds that reach about 1.7e38 to each side of zero; the target gives an empty outline.
- `pixels_corner_circular`, `pixels_corner_clipped`, `pixels_corner_continuous_oblong`, `pixels_corner_continuous_square`, `pixels_corner_gradient`, `pixels_corner_path_view`,
  `pixels_corner_sizes`, `pixels_corner_stroked`: the pixels of the antialiased edges, which iOS spreads over about 1.2 pixels and the target covers by their area (PROMPT.md §7.6,
  "Single pixels in a line of an app"). The largest difference of a gray is 0.58. Where an edge runs almost along the row or column read, a small difference in depth moves the first
  painted index far: by up to 23 pixels in the topmost pixel row (`r065`), and up to 9 pixels in a row near the inner edge of a wide stroke. Outside the topmost row of filled shapes the edge
  estimated along a row or column differs by at most 0.92 pixels. The colors of the outermost edge pixels are unequal in most cases, circles and circular corners included.
- Continuous corners in a `Canvas`, in `UnevenRoundedRectangle`, and in the outline that `stroke(style:)` returns (filled without antialiasing by `strokeBorder(antialiased: false)`, or
  as the fill of a pen that covers the whole shape) are drawn by `path(in:)`, not by the drawn edge of the memo. Not verified against the oracle.
- `column_rows_filled_circle`, `column_rows_three_circles`: the colors of the two outermost rows of the filled circle of 90 points, where the oracle records full ink (0) and the target 3/255 (largest
  difference 0.012). `column_rows_fractional_sizes`: the same 3/255 on the circle of 90.5 points, and on the circle of 80 2/9 points 0.502 recorded and 0.514 on the target where the edge halves a pixel,
  and 0 and 0.012 where it does not. The frames and the first and last painted rows of every shape in the column probes equal the oracle's. These are single pixels of an antialiased edge
  (PROMPT.md §7.6, "Single pixels in a line of an app").
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:411: Path.contains for a path built from lines, for a point outside the shape but inside its bounding box, level with a vertex that only one side of the shape has and where the boundary continues in the same vertical direction.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:142: `contains` by the even-odd rule on the path of an `UnevenRoundedRectangle` whose two right radii are equal, at a point inside it at half its height (for example its center), is not verified; the target answers false.
- Review finding open, not verified against the oracle: `docs/known-gaps/SwiftUI/ShapeKinds.md`:9: `Path.closeSubpath()` on an empty or already closed path, `stroke(style:)` with a negative line width or with a dash pattern that has a negative length or no length above zero are not verified; the target stops with a diagnostic.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/ShapeKinds.md`:155: `path(in:)` of the new shapes with a NaN height, and `stroke(style:)` with a miter limit, dash lengths or a dash phase that are not finite, are not verified; the target strokes with the given miter limit and ignores such dashes.

## The drawn edge of large continuous corners

U27 of [the memo](../../spec/SwiftUI/ShapeKinds.md): until the `pixels_corner_*` probes have goldens, the edge the simulator draws for such corners is open, not verified against the oracle. The
target fills the path `path(in:)` gives. On Linux the probes with 16 or more shapes (`pixels_corner_circular`, `pixels_corner_gradient`, `pixels_corner_stroked`) can pass the 10 seconds a probe
has on a loaded machine, because each large shape takes the target a large part of a second to draw.

## A column of circles under a headline

In one screen of an app three circles of a centered `VStack` (90 points filled, 80 stroked by 10, 120 with a radial gradient) came out one pixel higher than on iOS. Columns of these circles without
text have the oracle's frames and rows (`column_rows_three_circles`), and had them before the rounding of fractional sizes was changed. The likely cause is the height of the headline `Text` in the
system font in that column, which may differ on Nashi; no probe records that column, so this is not verified. A gradient used as a view, which is no shape, is still drawn in its unrounded size;
where its far edge falls is not verified against the oracle.
