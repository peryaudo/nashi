<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ShapeKinds

Spec memo for `Circle`, `Ellipse`, `Capsule`, `UnevenRoundedRectangle` with `RectangleCornerRadii`, `Path(ellipseIn:)`, and the fill and stroke forms
`fill(style:)`, `stroke(_:lineWidth:)`, `stroke(style:)`, `strokeBorder` and `inset(by:)`. `Path`, its elements, `Shape`, `fill(_:style:)`, `stroke(_:style:)`,
`StrokeStyle`, layout and drawing are in [Shapes](Shapes.md); Core Graphics' own ellipse and rounded rectangle in [CGPath](../CoreGraphics/CGPath.md). What is left out
is in [the gaps file](../../known-gaps/SwiftUI/ShapeKinds.md).

## Scope

What must match: path elements and other path values; the frames of the shapes, and of their filled and stroked views, with their neighbors; and sample points.
At most 80 public probes. The declarations are in `Sources/SwiftUI/ShapeKinds.swift`.

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form. S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [Circle] [C.new] | S/circle, S/circle/init() |
| [Ellipse] | S/ellipse |
| [Capsule] [Cap.new] [Cap.style] | S/capsule, S/capsule/init(style:), S/capsule/style |
| [Uneven] | S/unevenroundedrectangle |
| [U.radii] [U.four] | S/unevenroundedrectangle/init(cornerradii:style:), S/unevenroundedrectangle/init(topleadingradius:bottomleadingradius:bottomtrailingradius:toptrailingradius:style:) |
| [U.cr] [U.style] | S/unevenroundedrectangle/cornerradii, S/unevenroundedrectangle/style |
| [RCR] [RCR.new] | S/rectanglecornerradii, S/rectanglecornerradii/init(topleading:bottomleading:bottomtrailing:toptrailing:) |
| [P.ellipse] [addEllipse] | S/path/init(ellipsein:), S/path/addellipse(in:transform:) |
| [Shape] [IS] | S/shape, S/insettableshape |
| [fill] | S/shape/fill(style:) |
| [stroke.w] [stroke.s] [stroke.aa] | S/shape/stroke(_:linewidth:), S/shape/stroke(style:), S/shape/stroke(_:style:antialiased:) |
| [sb.w] [sb.cw] [sb.s] [sb.cs] | S/insettableshape/strokeborder(linewidth:antialiased:), strokeborder(_:linewidth:antialiased:), strokeborder(style:antialiased:), strokeborder(_:style:antialiased:) |
| [fits] | S/shape/sizethatfits(_:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). `Circle`, `Ellipse`, `Capsule` and `Circle`'s members have no page of their own for
`path(in:)`, `inset(by:)` or `sizeThatFits(_:)`.

## Documented behavior

- K1. A `Circle` is centered on the frame of its view, with a radius of half the frame's smaller edge [Circle].
- K2. An `Ellipse` is aligned inside the frame of its view [Ellipse].
- K3. A `Capsule` is aligned inside the frame of its view and equals a rounded rectangle whose corner radius is half the smaller edge [Capsule]. Its corner style is
  `.continuous` unless given [Cap.new]; `style` reads and sets it [Cap.style].
- K4. An `UnevenRoundedRectangle` has one radius for each of the top leading, bottom leading, bottom trailing and top trailing corners [Uneven] [U.radii] [U.four]. Each
  radius defaults to 0 and the style to `.continuous` [U.four] [RCR.new]. `cornerRadii` and `style` read and set them [U.cr] [U.style]. `RectangleCornerRadii` is equatable [RCR].
- K5. `Path(ellipseIn:)` is the ellipse centered in the rectangle with the rectangle's width and height as its axes, approximated by Bézier curves. It is one subpath that starts
  with a move and ends with a close, and the page calls it clockwise [P.ellipse]. `addEllipse` says the same [addEllipse].
- K6. All four shapes are insettable shapes [Circle] [Ellipse] [Capsule] [Uneven]; `inset(by:)` gives the shape inset by the amount ([Shapes](Shapes.md) D19).
- K7. `strokeBorder` fills the inner border of the line width. With a width it equals the shape inset by half of it and stroked with that width [sb.w] [sb.cw]; with a style, the
  shape inset by half of `style.lineWidth` and stroked with the style [sb.s] [sb.cs]. The width defaults to 1 and `antialiased` to true. Without a content the foreground color
  is used.
- K8. `stroke(_:lineWidth:)` traces the outline with a content and a width of 1 by default [stroke.w].
- K9. `stroke(style:)` gives a new shape, a stroked copy of the shape [stroke.s]. A shape without fill or stroke takes the foreground color ([Shapes](Shapes.md) D13).
- K10. `fill(style:)` fills with the foreground color; the style is `FillStyle()` by default [fill].
- K11. A shape may implement `sizeThatFits(_:)` (iOS 16.0) to say the size of its view for a proposal [fits]. No page says which of these shapes do.
- K12. Paths are mirrored in a right-to-left environment by default ([Shapes](Shapes.md) D16), so "leading" corners should show on the right there; see U9.

## Declarations

- `Capsule.style`, the two properties of `UnevenRoundedRectangle` and the four of `RectangleCornerRadii` are stored; the initializers trap until they are written.
- `strokeBorder` is declared with an opaque result. The current pages declare `StrokeBorderShapeView` and a default `.foreground` for the content for the two forms with a
  content; neither is declared (see the gaps file).
- Every new type and member has an entry in `api-docs` under `SwiftUI/<Type>`, as for `Rectangle`, with `membersTranscribed` false. Each entry names a compile probe in this area:
  `compile_circle`, `compile_ellipse`, `compile_capsule`, `compile_uneven_rounded_rectangle`, `compile_rectangle_corner_radii`, `compile_path_ellipse`,
  `compile_shape_stroke`, `compile_stroke_border`.

## How to observe

As in [Shapes](Shapes.md#how-to-observe). Use rectangles with a nonzero origin and unequal sides, both wider and taller than high, and four different corner radii, so that
swapped axes or corners show. Read elements by `forEach` with `boundingRect` and `currentPoint`. Take frames of each shape as a view in a fixed frame of unequal sides, in a
stack beside another view, and unbounded (`fixedSize()`). Sample pixels at least two points from every expected edge, plus samples that tell inner from centered strokes.

## Unspecified: confirm with a probe

- U1. Elements of `Path(ellipseIn:)`: the start point (middle of the right edge or elsewhere), the number of curves (four or more), whether "clockwise" means toward growing y
  from the right on screen, and the control points (circle constant 0.5522847498 or another); for a rectangle with negative width or height (standardized or not), with zero
  width or height, and `CGRect.null` (empty path or not); `boundingRect`, `currentPoint`, `description`, and equality with the path of `Ellipse().path(in:)`.
- U2. `Ellipse().path(in:)` of a plain and of a negative-sized rectangle: the same elements as U1 or not.
- U3. `Circle().path(in:)` in a wider and in a taller rectangle: an ellipse in a centered square with the elements of U1, or another construction or start point.
- U4. `Capsule().path(in:)` for both styles, wider, taller and square: whether it equals `RoundedRectangle(cornerRadius: smaller / 2, style:)` element for element
  (compare also with the recorded shortened continuous corners of [Shapes](Shapes.md)), and whether a square capsule equals the circle.
- U5. `UnevenRoundedRectangle.path(in:)` for both styles: the start point, the sense and the elements of each corner; a radius of zero at one corner (a plain point or degenerate
  curves); all radii equal against `RoundedRectangle`; all zero against `Rectangle`; radii of two adjacent corners whose sum exceeds the side (scaled together, or each limited
  to half the side); a radius above half a side whose neighbor is zero; negative radii.
- U6. `inset(by:)` of each shape: the path for a positive, a negative and an excessive amount, and after two insets; what happens to each uneven radius (reduced by the amount,
  kept at zero, limited); whether `Circle`'s inset is centered in the inset rectangle; whether the concrete `InsetShape` type differs from the shape's type.
- U7. Frames: whether a `Circle` view takes all of an unequal proposal or a square of the smaller side, and where that square stands; the same for `Ellipse`, `Capsule`,
  `UnevenRoundedRectangle` and a `Path` used as a view; each in an unbounded proposal ([Shapes](Shapes.md) records 10 for its shapes); whether `inset(by:)`, `fill`, `stroke` and
  `strokeBorder` keep those frames.
- U8. `strokeBorder`: pixels of each form against `inset(by: w / 2).stroke(..., lineWidth: w)`; a width larger than half the smaller side; width 0; where dashes start on each
  shape (the start point shows through `dashPhase`); `antialiased: false`.
- U9. Right-to-left: whether `topLeadingRadius` shows at the top right in a view, and what `path(in:)` returns in that environment.
- U10. `stroke(style:)`: the elements of the stroked shape's `path(in:)` for a rectangle, a circle and a dashed style; its frame as a view and filled with a color; the fill
  rule that shows the ring (nonzero or even-odd); its `inset` is not offered.
- U11. `stroke(_:lineWidth:)`: whether pixels and frames equal `stroke(_:style: StrokeStyle(lineWidth:))`, for the default width, 0 and a negative width.
- U12. `fill(style:)` and `strokeBorder` without a content inside `foregroundStyle` and in a button's label: which color they take.
- U13. `Path.contains` on an ellipse path near its corners of the bounding box and at its edge.

## Not probed

The child evaluation counts after a state change for these shapes are outside the goal.
