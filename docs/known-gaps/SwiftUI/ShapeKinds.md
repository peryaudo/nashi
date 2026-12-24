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

- `nan_input_stroked`, `infinite_input_stroked`: the outline of `stroke(style:)` for NaN points or a line width that is not finite. Core Graphics' stroker on the target gives other elements
  ([Stroke](../../spec/CoreGraphics/Stroke.md) does not cover non-finite input), so `stroke(style:)` traps with its name. The empty paths and the infinite radius of these probes are handled.
- `stroked_style_dashed_path`: the record `circle` and `circleShifted`. Ends, lines and bounds agree; the control points of the offset of a partial curve differ by up to about 0.2 point. How the
  oracle's stroker fits an offset curve is not established ([Stroke](../../spec/CoreGraphics/Stroke.md)).
