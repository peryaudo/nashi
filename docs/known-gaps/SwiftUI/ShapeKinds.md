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
- `circle_unbounded`: the record `textColumnFrames` alone, where the second view's top and height differ by 9.74 points (447.70 and 93.30 recorded, 457.44 and 83.56 on the target). The default stack
  spacing between a text in a custom font and a shape is 16.4 points on the target and 6.7 on the oracle, which is `SwiftUI/TextStackSpacing`; see [Text](Text.md) under "Stack spacing beside a view that
  is not text". A stack of spacing zero would measure the `fixedSize` sizes without it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:411: Path.contains for a path built from lines, for a point outside the shape but inside its bounding box, level with a vertex that only one side of the shape has and where the boundary continues in the same vertical direction.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:142: `contains` by the even-odd rule on the path of an `UnevenRoundedRectangle` whose two right radii are equal, at a point inside it at half its height (for example its center), is not verified; the target answers false.
- Review finding open, not verified against the oracle: `docs/known-gaps/SwiftUI/ShapeKinds.md`:9: `Path.closeSubpath()` on an empty or already closed path, `stroke(style:)` with a negative line width or with a dash pattern that has a negative length or no length above zero, and `fixedSize` on a `Spacer` or on a list's rows are not verified; the target stops with a diagnostic.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/ShapeKinds.md`:155: `path(in:)` of the new shapes with a NaN height, and `stroke(style:)` with a miter limit, dash lengths or a dash phase that are not finite, are not verified; the target strokes with the given miter limit and ignores such dashes.
