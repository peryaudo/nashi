<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/PathBuilding

Spec memo for building and changing a `Path` (`addLines`, `addCurve`, `addQuadCurve`, `addArc` in both forms, `addRelativeArc`, `addEllipse`, `addRects`, `addPath`,
`applying(_:)`, `offsetBy(dx:dy:)`, `strokedPath(_:)`, `trimmedPath(from:to:)`) and for `Shape.trim(from:to:)`. `Path`, its elements, `boundingRect`, `currentPoint`, the
text form and drawing are in [Shapes](Shapes.md); ellipses and `stroke(style:)` in [ShapeKinds](ShapeKinds.md); Core Graphics' own building methods in
[CGPath](../CoreGraphics/CGPath.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Shapes.md).

The oracle has not run for this area. Nothing below is an oracle answer unless it cites a golden of another area.

## Scope

What must match: the elements (kind and every coordinate, in order), `boundingRect`, `currentPoint` and `isEmpty` of the path each call leaves; for a trimmed shape the
same for `path(in:)` and the frame of its view; the pixels of a progress ring (a trimmed, stroked circle) and of a filled curve. The bound is finite, ordinary sizes. At
most 50 public probes.

## Sources

Fetched 2026-12-26, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. P stands for
`https://developer.apple.com/documentation/swiftui/path`.

| Tag | Page |
|---|---|
| [lines] [curve] [quad] | P/addlines(_:), P/addcurve(to:control1:control2:), P/addquadcurve(to:control:) |
| [arc] [tan] [rel] | P/addarc(center:radius:startangle:endangle:clockwise:transform:), P/addarc(tangent1end:tangent2end:radius:transform:), P/addrelativearc(center:radius:startangle:delta:transform:) |
| [ell] [rects] [path] | P/addellipse(in:transform:), P/addrects(_:transform:), P/addpath(_:transform:) |
| [applying] [offset] | P/applying(_:), P/offsetby(dx:dy:) |
| [stroked] [trimmed] | P/strokedpath(_:), P/trimmedpath(from:to:) |
| [trim] | https://developer.apple.com/documentation/swiftui/shape/trim(from:to:) |

All members are listed from iOS 13.0.

## Documented behavior

- D1. `addLines` is the same as a move to the first point and a line to each further one; the last point becomes the current one [lines]. The page's text names a transform,
  which the declaration does not have.
- D2. `addCurve` and `addQuadCurve` append a curve from the current point to the end point, which becomes the current point [curve] [quad].
- D3. `addArc(center:...)` approximates a part of a circle by cubic curves, with angles measured from the positive x axis [arc].
- D4. `clockwise` gives the direction before the transform. Because y grows downward in a view, the page says that a clockwise arc looks counterclockwise there [arc].
- D5. For both angle forms: if the path ends with a subpath that is not closed, a line joins the current point to the start of the arc; otherwise a new subpath starts
  at the arc's start. The end of the arc becomes the current point [arc] [rel].
- D6. `addRelativeArc` takes the sweep as `delta`, which gives its length and its direction. A positive value is counterclockwise in user space coordinates [rel].
- D7. `addArc(tangent1End:tangent2End:radius:)` finds the circle of the radius that touches the line from the current point to `tangent1End` and the line from there to
  `tangent2End`. A line goes to the first point of contact if that is not the current point, then cubic curves to the second, which becomes the current point [tan].
- D8. `addEllipse` adds a closed subpath of curves that starts with a move and ends with a close, centered in the rectangle with its sides as axes. The page calls it
  clockwise [ell].
- D9. `addRects` is the same as `addRect(_:transform:)` for each rectangle in turn [rects].
- D10. `addPath` appends the elements of the other path in order; the start point and current point are then those of its last subpath. The page's sentence speaks of a
  path that is not empty [path].
- D11. `addArc`, `addRelativeArc`, `addEllipse`, `addRects` and `addPath` apply the transform to what is added, the identity by default [arc] [tan] [rel] [ell] [rects] [path].
- D12. `applying(_:)` gives a copy with the transform applied to all points; `offsetBy` a copy with all points moved [applying] [offset].
- D13. `strokedPath(_:)` gives a stroked copy whose outline is made as the `StrokeStyle` says [stroked].
- D14. `trimmedPath(from:to:)` gives the part of the path between the two fractions, which the page requires to be between 0 and 1, of points interpolated along the
  path [trimmed]. The measure of "along" is not said.
- D15. `trim(from:to:)` gives a shape made of a part of the shape's path, leaving out its beginning and its end; the fractions default to 0 and 1 [trim]. The page's example
  builds a path by `addLines` whose half is one of its two lobes.

## Known from other goldens, for comparison only

These are answers for other calls. Each is a candidate for this area, not a fact about it.

- `Path(ellipseIn:)`: a move to the middle of the right edge, four cubics toward growing y first with handle 0.5522847498, and a close
  ([ShapeKinds](ShapeKinds.md) U1, U2).
- `addRoundedRect` with a transform: `boundingRect` is that of the transformed rectangle, not of the curves ([Shapes](Shapes.md) E6–E9, `rounded_transforms`).
- A closed rectangle of `Path` reports its start as `currentPoint` ([Shapes](Shapes.md) E6–E9).
- `stroke(style:)` of a shape: the outlines in [ShapeKinds](ShapeKinds.md) (from U13 on).
- `CGMutablePath` ([CGPath](../CoreGraphics/CGPath.md), "Arcs by angles", "Arcs by tangents", "Appending"): the cubic split of an arc and its handles; a joining
  line even when the current point is the arc's start; no new move after a close; `addArc` wrapping an opposite sweep into the asked direction while keeping sweeps of
  several turns in that direction; `addRelativeArc` keeping several turns; a tangent arc on an empty path adding nothing; a trailing move removed when a whole subpath is
  appended. Nashi's `CGPath` does these, and the implementation may use it where the goldens agree.

## Declarations

In `Sources/SwiftUI/PathBuilding.swift`. The entries of the `Path` members are under `SwiftUI/Path`, that of `trim` under `SwiftUI/Shape` ([Shapes](Shapes.md),
"Which area the entries are under"). Compile probes of this area: `compile_path_building` (`addLines`, the two curves, `addEllipse`, `addRects`, `addPath`),
`compile_path_arcs` (the three arcs), `compile_path_derived` (`applying`, `offsetBy`, `strokedPath`, `trimmedPath`), `compile_shape_trim` (`trim`, with its defaults).
`trim` is declared with an opaque result; the page names no type.

## How to observe

As in [Shapes](Shapes.md#how-to-observe): read a path by `forEach` with `boundingRect`, `currentPoint` and `isEmpty`, never through `cgPath`. Record the path
after each call. Use a center away from the origin, unequal sides and transforms that tell axes apart. Put inputs that may end the process in probes of their own.

For `trim`, record `trim(from:to:).path(in:)` for a rectangle with a nonzero origin, and the frames of the view in a fixed frame of unequal sides and under
`fixedSize()`. Drawing: a ring from `Circle().trim(from: 0, to: f).stroke(color, style:)` with a wide pen and `.round` and `.butt` caps, in a frame of unequal sides,
with samples in each quadrant, at both ends of the dash and beyond them, and in the middle; a filled path of a quadratic and a cubic with samples on both sides of each
curve and of the implicit closing edge. Sample away from expected edges, at the screen's scale.

## Unspecified: confirm with a probe

Building
- U1. `addLines`: with no point (nothing, or a move), with one (a lone move and its `boundingRect` and `currentPoint`), and on an open subpath (a second move, or a
  joining line, D1).
- U2. `addLines`, `addCurve`, `addQuadCurve` and arcs after `closeSubpath`, after `addRect` and after `addEllipse`: whether the next element is preceded by a move to
  the subpath's start, and from which point it continues.
- U3. `addCurve` and `addQuadCurve` on an empty path: nothing added, a move added first, or the process ends (one probe each).
- U4. Whether `addQuadCurve` stays a `quadCurve` element, and `boundingRect` of a curve whose control points lie outside it, alone and after other elements
  (tight box, box of the control points; [Shapes](Shapes.md) D7). Use a cubic with both extrema inside its span.
- U5. A curve whose points coincide with the current point, and two moves then a curve: which elements are kept.

Arcs
- U6. The elements of `clockwise: false` and `true` from 0 to 90 degrees (which way y goes, D4), the number of cubics and their control points for 90, 135 and 270
  degrees, and whether they equal `CGMutablePath`'s digits.
- U7. The start: on an empty path, an open one, a closed one (D5 says a move, `CGPath` continues with a line), and when the current point is exactly the arc's start
  (a line of length zero, or none).
- U8. Sweeps in the unasked direction, equal angles, exactly ±360 and beyond (450, -450, 810 degrees) for both `clockwise` values and for `addRelativeArc`: how many
  turns remain, and `currentPoint`.
- U9. Radius 0 and a negative radius; with and without a `transform`, including a rotation and a reflection, and `boundingRect` under each (tight box of the curves,
  or box of the control points, or of a transformed box).
- U10. Tangent form: on an empty path (nothing, a move, or the process ends); the current point already at the first point of contact (line or none); three points on a line;
  a radius of 0 and a radius longer than the sides; after a close; with a translating, scaling and singular transform (in which space the current point is read).

Appending
- U11. `addEllipse` on an empty and on a non-empty path: elements, the start and direction, `boundingRect` (the rectangle as given, or a box of points), with a negative
  size, a zero side, `.null`, and a rotation; whether the lone one equals `Path(ellipseIn:)`.
- U12. `addRects` with no rectangle, with several, with a null one and a negative size, and under a transform; `boundingRect` and `currentPoint`; whether one rectangle
  on an empty path equals `Path(rect)`.
- U13. `addPath`: an empty path (nothing, or something), a lone move after a move, an appended path after a trailing move (kept or removed), an open and then a closed
  appended path followed by a line, a path appended to itself, a transform, and `boundingRect` after appending an ellipse or rounded rectangle to an empty and a non-empty
  path (with rotation).

Derived
- U14. `applying` and `offsetBy`: the elements; `boundingRect` of a circle rotated by 45 degrees (the tight box of side 100, or the box of the rotated square); of an
  ellipse and a rounded rectangle offset; a singular transform; the empty path (still empty, `boundingRect` null); whether an offset `Path(rect)` equals
  `Path` of the offset rectangle.
- U15. `strokedPath`: whether its elements equal those of `Path.stroke(style:)`'s `path(in:)`; for an open polyline, a closed rectangle, a curve, a dashed style, a width
  of 0 and an empty path; `boundingRect` and `currentPoint` of the result.

Trimming
- U16. The measure of the fraction: length along the path, or an equal share for each element. A path of two lines of lengths 10 and 90 trimmed to 0.5 ends at 50 along
  by length and at the joint by elements. For a curve: a cubic with uneven speed (both control points near the start) tells length from the curve parameter.
- U17. How a curve is cut: the element kind and control points of the piece (quadratics stay quadratics or become cubics), and whether a part of a whole circle's
  quarter is the exact subdivision.
- U18. `from: 0, to: 1`: the same elements, with the close, and equal to the path; `from: 0, to: 0.5` of a closed square: moves, lines and whether a close appears;
  a trim that keeps a whole closed subpath (close kept, or a line to the start).
- U19. Across subpaths: whether the gaps of moves count in the length, whether each kept piece starts with its own move, a subpath cut exactly at its end, lone moves and
  zero-length segments.
- U20. `from > to` (empty, swapped, or wrapped round), `from == to` (empty or a lone move), values below 0 and above 1 on either side (clamped, or wrapped), and NaN.
  `isEmpty`, `currentPoint` and `boundingRect` of each.
- U21. The empty path trimmed, and a trim of a trim (fractions of the already trimmed path).

Shape and drawing
- U22. `trim(from:to:).path(in:)`: equal to `path(in:).trimmedPath(from:to:)`, with the fractions taken along which path for a `Circle` in a rectangle of unequal sides.
  Whether the defaults give the shape's own path.
- U23. The size of the view of a trimmed `Circle` (the square of the smaller side as `Circle` takes, or the whole proposal) and under `fixedSize()`.
- U24. The ring's pixels: where 0 lies and which way it runs, round caps at both ends, the butt cap, a fraction of 0 and of 1 (a seam or none with `.round`).
- U25. The fill of an open curve and of a trimmed circle: closed implicitly by a straight edge.

## Not probed

- Non-finite points, radii, angles, rectangles and transforms in every method here. Would settle: one probe for each method and each of NaN and infinity, in its own
  process. Until then the implementer keeps Nashi's diagnostic where the path cannot be built.
- A trim that is animated (`animatableData`); not declared ([gaps](../../known-gaps/SwiftUI/Shapes.md)).
