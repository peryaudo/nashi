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

- `update_uneven_radius`: waits for `ObservedObject` (with `ObservableObject` as a source of changes), a type of another area that the target does not declare ([ViewCore](ViewCore.md)).
- `stroked_style_circle_path`: under the even-odd rule the oracle does not contain (82, 37) and (87, 37), which lie at the height of the outline's seam; the target does. Winding, bounds and the
  other points agree. The probe does not record the elements, so the outline that gives this is not known.
- `pixels_button_label`, `pixels_dash_start_circle`, `pixels_dash_start_shapes`, `pixels_fill_style`, `pixels_inset_fill`, `pixels_right_to_left`, `pixels_shape_fills`, `pixels_stroke_border_circle`,
  `pixels_stroke_border_plain`, `pixels_stroke_border_shapes`, `pixels_stroke_border_style`, `pixels_stroke_width`, `pixels_stroked_style`: samples on or beside an edge differ. Some goldens there
  are darker than the ink itself, an overshoot that the path's coverage cannot give. It is taken to come from the oracle's reduction from three pixels a point to one; the target's `drawHierarchy`
  reduces by another filter.
