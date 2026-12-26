<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ShapeKinds

Spec memo for `Circle`, `Ellipse`, `Capsule`, `UnevenRoundedRectangle` with `RectangleCornerRadii`, `Path(ellipseIn:)`, and the fill and stroke forms
`fill(style:)`, `stroke(_:lineWidth:)`, `stroke(style:)`, `strokeBorder` and `inset(by:)`. `Path`, its elements, `Shape`, `fill(_:style:)`, `stroke(_:style:)`,
`StrokeStyle`, layout and drawing are in [Shapes](Shapes.md); Core Graphics' own ellipse and rounded rectangle in [CGPath](../CoreGraphics/CGPath.md). What is left out
is in [the gaps file](../../known-gaps/SwiftUI/ShapeKinds.md).

## Scope

What must match: path elements and other path values; the frames of the shapes, and of their filled and stroked views, with their neighbors; and sample points.
At most 80 public probes. The declarations are in `Sources/SwiftUI/ShapeKinds.swift`.

Two things follow no rule found (PROMPT.md §7.6) and are left to the target:

- How the curves of a dashed or offset outline are cut and where their control points lie. The target takes both from its own stroker; the dash ends and the bounds are as recorded, and no recorded
  path is held under `Sources/`. The same question for Core Graphics is in [its gaps file](../../known-gaps/CoreGraphics/PathDerived.md). The drawing must still be right: for every finite outline of
  these probes, points sampled densely on the target's outline and on the recorded one lie within 1/3 point (one pixel at scale 3) of the other, everywhere. A larger distance is a defect.
- The elements of the outline of a stroke with points or a width that are not finite; see U14.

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

- `Capsule.style`, the two properties of `UnevenRoundedRectangle` and the four of `RectangleCornerRadii` are stored.
- `strokeBorder` is declared with an opaque result. The current pages declare `StrokeBorderShapeView` and a default `.foreground` for the content for the two forms with a
  content; neither is declared (see the gaps file).
- Every new type and member has an entry in `api-docs` under `SwiftUI/<Type>`, as for `Rectangle`, with `membersTranscribed` false. Each entry names a compile probe in this area:
  `compile_circle`, `compile_ellipse`, `compile_capsule`, `compile_uneven_rounded_rectangle`, `compile_rectangle_corner_radii`, `compile_path_ellipse`,
  `compile_shape_stroke`, `compile_stroke_border`.

## How to observe

As in [Shapes](Shapes.md#how-to-observe). Use rectangles with a nonzero origin and unequal sides, both wider and taller than high, and four different corner radii, so that
swapped axes or corners show. Read elements by `forEach` with `boundingRect` and `currentPoint`. Take frames of each shape as a view in a fixed frame of unequal sides, in a
stack beside another view, and unbounded (`fixedSize()`). Sample pixels at the screen's scale, so that no resampling changes
them, away from every expected edge, plus samples that tell inner from centered strokes.

Where a centered column puts its shapes among the pixels is observed by the `column_rows_*` probes, which are public only. A clear view under the shapes sets the
height of a `VStack` so that its top falls on a whole pixel, on a half and on a third of one; each records the global frames without rounding to points and, from the
view drawn at the screen's scale, the first and last painted pixel row of each shape in the column through its middle, with the colors of the two outermost rows. The
shapes are filled and stroked circles, a gradient circle, the other basic shapes, and sizes that are no whole pixels. No text takes part.

## Unspecified: answered by the oracle

Each answer names its public probes.

- U1, U2. The ellipse is a move to the middle of the right edge, four curves toward growing y first with the constant 0.5522847498, and a close. A negative size gives the elements of the standardized
  rectangle but keeps the given rectangle as `boundingRect`. A zero width or height keeps all four curves; `.null` gives an empty path. `Ellipse().path(in:)` equals `Path(ellipseIn:)`, and a path
  parsed from its `description` does not (`ellipse_path_initializer`, `ellipse_path_degenerate`, `ellipse_shape_path`, `ellipse_path_equality`).
- U3. A circle is that ellipse in the rectangle whose larger side is shortened to the smaller one and moved by half the difference. The origin and the sign of the other size stay as given
  (`circle_path_wide`, `circle_path_tall`, `circle_path_degenerate`).
- U4. A capsule is the rounded rectangle with half the smaller side as radius, for both styles, and keeps the given rectangle as bounds. Without width or height it is `Path(rect)`. A square capsule
  is not the circle's path (`capsule_path_*`).
- U5. Corners run bottom trailing, bottom leading, top leading, top trailing, from the right edge halfway between the circular ends of the two right corners. Each radius is limited to 0 through the
  smaller side, then to the larger of what a neighbor leaves of the shared side and half of that side, along both sides. A continuous corner is that of a rounded rectangle whose half sides are the
  shares of the two sides in proportion to the two radii on each. A corner of radius 0 is a line and one degenerate curve, three in the continuous style. With all radii 0 the path is a move, four lines
  and a close (`uneven_path_*`).
- U6. An inset shape takes the path of the inset rectangle, empty when that is null, and insets add up. Uneven radii are reduced by the amount and kept at 0 or more. The inset type differs from the
  shape's and is kept by a second inset (`circle_inset_paths`, `ellipse_inset_paths`, `capsule_inset_paths`, `uneven_inset_circular`, `uneven_inset_continuous`, `inset_types`).
- U7. A circle view takes a square of the smaller side of the proposal, 10 with neither side specified, and so do its fill and both stroke forms. Its inset and `strokeBorder` views take the whole
  proposal, as every other shape and a `Path` do (`circle_frames`, `circle_styled_frames`, `circle_unbounded`, `inset_frames`, `stroked_style_frames`, `path_view_frames`).
- U8, U11. `strokeBorder` paints all the pen covers when the width exceeds the circle, nothing for width 0 or a capsule inset to nothing (`pixels_stroke_border_width`). A negative width of
  `stroke(_:lineWidth:)` draws nothing (`pixels_stroke_width`).
- U9. `path(in:)` is the same in a right-to-left environment (`right_to_left_paths`); the drawing is mirrored as for every shape.
- U10. `stroke(style:)` gives the dashed and stroked outline of `CGPath` (`stroked_style_rectangle_path`, `stroked_style_dashed_path`).
- U13. An ellipse path does not contain the points of its outline at the left and right ends (`ellipse_path_containment`); Nashi excludes the whole outline.

U12 and the pixel parts of U8 are in the `pixels_*` probes; see [the gaps file](../../known-gaps/SwiftUI/ShapeKinds.md) for those the target does not match.

## Unspecified: the second round

- U13. An ellipse path does not contain its outline at the top and bottom either (`ellipse_path_containment`). `stroke(style:)` of a circle gives an outer and an inner contour of four curves
  each. Its containment counts both curves that meet at the height of the point, so that under the even-odd rule two points of the ring at the height of the contours' ends are outside and two points
  one below are inside (`stroked_style_circle_path`). U18 extends this.
- U14. With a coordinate or size that is not finite, `path(in:)` carries it through the arithmetic. An infinite origin and an infinite width of a circle give an empty path. A NaN width places
  the far side of a capsule or uneven rectangle at the near one and limits no radius; a NaN radius stays NaN, and the points at no distance from a corner stay on it. A capsule or uneven path that
  starts at a point that is not finite has no `currentPoint` (`nan_input_paths`, `infinite_input_paths`). The stroked outline of an empty path is empty, and an infinite radius is limited before
  it is stroked (`infinite_input_stroked`).
  `stroke(style:)` returns for all of these. The oracle records for a circle with a NaN origin or width 29 elements, all of whose coordinates are NaN, and for a NaN line width 20 such elements; each with
  no bounds and no `currentPoint` and not empty. A NaN radius of an uneven rectangle gives 31 elements, finite and NaN coordinates mixed, with bounds (0, 2, 110, 70) and `currentPoint`
  (110, 37) (`nan_input_stroked`). An infinite line width gives 20 elements with NaN coordinates, no `currentPoint` and bounds that reach about 1.7e38 to each side of zero; an infinite origin or
  width gives an empty outline, and an infinite radius a finite one (`infinite_input_stroked`).
- What the target must do for input that is not finite (a point, a size, a radius or a line width, NaN or infinite): `stroke(style:)` returns, neither trapping nor hanging, and nothing is drawn where
  the recorded points are no numbers. Unit tests hold this. The elements of such outlines follow no rule found, so `nan_input_stroked` and `infinite_input_stroked` stay failing; the other records of
  them equal their goldens. No golden records pixels of such a stroke. Nashi gives an empty outline when a point of the shape's path or the line width is not a number or is infinite, and so draws nothing,
  also where a NaN radius leaves some recorded points finite.
- U15. A negative `strokeBorder` width draws nothing (`pixels_stroke_border_negative`).
- U16. An inset of an uneven rectangle reduces the given radius, then limits it (`uneven_inset_oversized`).

## Unspecified: the third round

- U17, U19. A shape measures a curve as chords between equal steps of the parameter, and a dash ends at the parameter linear within its chord. With M the largest second difference of the control
  points, a cubic takes `ceil(sqrt(2 M))` chords and a quadratic `ceil(sqrt(M / 2))`: 3, 5 and 14 for the circles of radius 5, 21 and 200, 10 for the quadratic, and both dash ends on the
  continuous capsule (`stroked_style_dashed_path`). The rule is fitted to these records. `CGPath.copy(dashingWithPhase:lengths:)` measures otherwise ([PathDerived](../CoreGraphics/PathDerived.md)
  U27). Nashi drawing and `stroke(style:)` use the shape's measure. The control points of the offset of a partial curve are not reproduced (see Scope), so
  `stroked_style_dashed_path` stays failing for that alone.
- U20. `boundingRect` of a stroked outline holds the path's bounds grown by half the width and the bounds of the outline without dashes, so that a miter past half the width counts
  (`stroked_style_rectangle_path`, `stroked_style_dashed_path`).
- U21. The quadratics with M of 40 and 2000 end their dashes as 5 and 32 chords give (`stroked_style_dashed_path`). The oracle offsets the small one's dashed piece as one curve, where the
  target's stroker cuts it where it bends most.
- U18. At the height of an element's end, `contains` counts an edge at both its ends, for a stroked rectangle and a closed polygon as for a stroked circle, and a point outside the bounds is
  outside (`ellipse_path_containment`). Nashi applies this to paths built from elements and to stroked outlines.

## Unspecified: the fourth round

- U22. A pen of `stroke(style:)` wider than the circle turns fills the circle's middle as a view under both fill rules, while the outline's `contains` leaves it out by both
  (`pixels_stroked_style`). Nashi draws a stroked shape as a stroke where its pen is wider than a curve turns.
- U23. `path(in: .null)` of each shape is empty (`circle_path_degenerate`, `capsule_path_degenerate`, `uneven_path_degenerate_rect`).
- U24. Containment on the edges of `Path(rect)` and level with the joints of rounded rectangle paths follows U18 (`ellipse_path_containment`).
- U25. `fixedSize()` and `fixedSize(horizontal:vertical:)` offer the content no proposal on the fixed axes (`circle_unbounded`). The default spacing under a text in a custom font
  differs from the oracle (see the gaps file), so `circle_unbounded` stays failing for that alone; that spacing belongs to `SwiftUI/TextStackSpacing`.

## Unspecified: among the pixels

- U26. A shape view covers the pixels between the two corners of its frame, each rounded to the nearest pixel, and builds its path in the size between them. That size can differ by one pixel from
  the frame's own size rounded: a side of 80 2/9 points is 240 or 241 pixels at scale 3 by where it starts. The global frames that `GeometryReader` reports are not rounded
  (`column_rows_fractional_sizes`, `column_rows_other_shapes`). Filled, stroked and gradient circles whose sides are whole pixels keep their number of rows in a column whose top is a whole pixel,
  a half or a third of one (`column_rows_three_circles`, `column_rows_filled_circle`, `column_rows_stroked_circle`, `column_rows_gradient_circle`). The colors of the outermost rows of an
  antialiased edge are not all equal to the oracle's; see [the gaps file](../../known-gaps/SwiftUI/ShapeKinds.md).

## Unspecified: the drawn edge of large corners

- U27. What a view draws for a continuous `RoundedRectangle` or `Capsule` whose radius nears or reaches half the shorter side is not stated by any page, and no earlier probe records it: the
  `path(in:)` records say which path the shape gives, not which edge the view shows. The eight `pixels_corner_*` probes record it, public only. Each draws one shape at a time, black on white
  at a whole point, in a window of 200 points, and reads pixel rows and columns across the top leading corner and through the middle of the sides at the screen's scale: the continuous style in
  a square and in frames twice as wide as high and twice as high as wide (`pixels_corner_continuous_square`, `pixels_corner_continuous_oblong`); the circular style, `Circle` and `Capsule` of both
  styles (`pixels_corner_circular`); the shape beside its `path(in:)` filled as a `Path` view (`pixels_corner_path_view`); a gradient of two equal stops and one to mid gray
  (`pixels_corner_gradient`); both edges of `stroke` and `strokeBorder` (`pixels_corner_stroked`); `clipShape` (`pixels_corner_clipped`); and smaller sizes (`pixels_corner_sizes`).

## The drawn edge of continuous corners

The answer to U27, from the eight `pixels_corner_*` probes.

- What is filled, stroked or clipped to is not the outline `path(in:)` gives. A `Path` view of that outline is drawn as the shape is (`pixels_corner_path_view`), and so are a gradient fill and
  `clipShape` (`pixels_corner_gradient`, `pixels_corner_clipped`).
- A corner is two halves, each from a side to the diagonal. A half along a side of half length `h`, with radius `r` at most half the smaller side, lies between two curves by
  `g = clamp((1.528665 r - h) / (0.528665 r), 0, 1)`: at 0 the roomy continuous curve, whose tail runs further along the side than that of `path(in:)`, and at 1 the quarter circle.
  1.528665 is the extent of the continuous corner of `path(in:)` (`continuous_small`). So a square with `r = h` shows a circle, and a capsule's corner is circular across the short side
  and still continuous along the long one (`pixels_corner_continuous_oblong`, `pixels_corner_circular`).
- A half ends at the middle of its side. Where its curve gets there before it has reached the side, the outline stays inside the frame by that much: under a pixel at 330 points
  (`pixels_corner_continuous_square`).
- The control points of the two curves are fitted to the recorded edges of all eight probes together, with the weight above; no page gives them. The pixels of an antialiased edge are spread
  wider on iOS than on the target; see [the gaps file](../../known-gaps/SwiftUI/ShapeKinds.md).

## Not probed

- What is drawn for elliptical corners (`cornerSize` with two lengths), for `UnevenRoundedRectangle`, for a continuous rounded rectangle put into a `Path` with a transform or beside other
  elements, and in a `Canvas`. Nashi applies the rule of each half to elliptical corners, with its side's radius, and draws the others by their elements. Would settle: the pixel rows of
  `pixels_corner_*` for each.
- The child evaluation counts after a state change for these shapes are outside the goal.
- U18 for a path built from lines, at a point outside the shape but inside its bounds, level with a vertex that only one side of the shape has and where the boundary goes on in the same
  vertical direction: whether the two edges that meet there count once or twice is not recorded. Would settle: `contains` by both fill rules at (90, 50) for the closed polygon through (0, 0),
  (100, 0), (80, 50), (100, 100) and (0, 100); "once" leaves the point out, "twice" counts three edges to its left and takes it in.
- A NaN height, and a NaN size of one side with a finite radius on the adjacent corner. Would settle: `path(in:)` with a NaN height and with two adjacent radii, one NaN.
- A miter limit that is not finite. `stroke(style:)` is to return for it as for other input that is not finite; Nashi strokes with it, comparing each join's miter with the limit. Would settle: the
  outline for a NaN and an infinite miter limit.
- A negative finite line width of `stroke(style:)` stops with a diagnostic. Would settle: the outline for a width of -1.
- `Path.closeSubpath()` (https://developer.apple.com/documentation/swiftui/path/closesubpath()), declared for U18's polygon, stops with a diagnostic on an empty or already closed path.
  Would settle: the elements after it on both.
- No curve's chord count lies near a whole number. Would settle: dash ends on a curve whose `sqrt(M / 2)` or `sqrt(2 M)` lies just beside one.
- Dash lengths or a phase that are not finite. `stroke(style:)` is to return for them as for other input that is not finite; Nashi's outline is then that without dashes, and so is its drawing.
  `stroke(_:style:)` and `strokeBorder` keep what `CGContext.setLineDash` does, which traps on them. Would settle: the outlines and pixels for `dash: [.nan]`, `[.infinity, 5]` and a NaN phase.
- Finite dash patterns with a negative length or none above zero. Drawing strokes them solid, as `CGContext.setLineDash` does; `stroke(style:)` stops with a diagnostic. Would settle: the outlines and
  pixels for `dash: [0]` and `[-5, 5]`.
- `fixedSize` of a spacer or of a list's rows offers each the unbounded proposal on the fixed axes, as for other views. Would settle: the frames of `Spacer().fixedSize()` and of a `ForEach` under `fixedSize()` in a `List`.

