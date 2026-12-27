<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/PathBuilding

Spec memo for building and changing a `Path` (`addLines`, `addCurve`, `addQuadCurve`, `addArc` in both forms, `addRelativeArc`, `addEllipse`, `addRects`, `addPath`,
`applying(_:)`, `offsetBy(dx:dy:)`, `strokedPath(_:)`, `trimmedPath(from:to:)`) and for `Shape.trim(from:to:)`. `Path`, its elements, `boundingRect`, `currentPoint`, the
text form and drawing are in [Shapes](Shapes.md); ellipses and `stroke(style:)` in [ShapeKinds](ShapeKinds.md); Core Graphics' own building methods in
[CGPath](../CoreGraphics/CGPath.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Shapes.md).

The oracle has run. "Oracle answers" states what its goldens of this area record; the documented behavior and the other goldens are as read before the run.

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

## Oracle answers

The names are those of the probes of this area. Coordinates are those of `forEach`.

Building
- `addLines` appends a move and then lines, on any path; with no point it does nothing, with one a lone move (`lines_counts`, `lines_on_subpath`, U1).
- A curve, line or `addLines` after a close appends no move for the curve or line; the current point is the closed subpath's start (`add_after_close`, `add_after_shape`, U2).
- A curve on an empty path is the only element: there is no move and no current point, and `boundingRect` is that of the curve from (0, 1.875), the same for a cubic and a
  quadratic (`curve_empty_path`, `quad_empty_path`, U3). (0, 1.875) is what the 8 bytes of a double 1 read as two floats give.
- `addQuadCurve` stays a `quadCurve`; `boundingRect` is the tight box, two moves are both kept and count (`quad_bounds`, `curve_bounds`, `curve_degenerate`, U4, U5).
- `boundingRect` is in single precision (`relative_turns`).

Arcs
- The cubics and handles are those of `CGMutablePath`, `clockwise: false` grows the angle (`arc_sweeps`, U6).
- An arc starts with a line on an open subpath, also of length zero, and with a move on an empty or closed path (`arc_start`, `arc_start_coincident`, `add_after_shape`, U7).
- The angles of both forms are single-precision radians. A sweep against the asked direction wraps into it by whole turns: whole turns leave one turn, or nothing where
  the rounded angles fall short of them (90 to 450 degrees clockwise); a sweep in the asked direction keeps every turn. A sweep within 1e-6 of whole quarter turns has no
  further curve. `addArc` from 0 to 360 degrees on an empty or closed path also closes the subpath, in both directions, and on an open subpath or after a move does not (`arc_full_turns`,
  `arc_unasked_direction`, `arc_sweeps`, `relative_turns`, U8). Only the start 0 with the end 360 closes, and `addRelativeArc` never does.
- Radius 0 and a negative radius build the curves as computed; a transform applies to the points (`arc_radius`, `arc_transformed`, U9).
- The tangent form reads the current point through the inverse of the transform; on an empty path and after a close that point is the origin, and on an empty path or after a
  close the arc starts with a move. Three points on a line give a line to the corner (`tangent_*`, U10).

Appending
- `addEllipse` appends what `Path(ellipseIn:)` builds. Under a transform without rotation or shear it is the ellipse of the transformed rectangle; else its points are
  transformed. `.null` adds nothing; a negative size is standardized (`ellipse_append`, `ellipse_degenerate`, `ellipse_transformed`, U11).
- `addRects` is `addRect` for each. A null rectangle added to a path adds infinite points, makes `boundingRect` the box of all of single precision and leaves the current point
  (`rects_append`, `rects_degenerate`, U12).
- `addPath` concatenates the elements and drops no move; an empty path adds nothing. A path added to an empty one keeps its box, transformed; else the box is that of the
  curves (`path_append_*`, U13).
- `applying` and `offsetBy` transform the points; a shape's box is transformed, not recomputed, and an offset rectangle equals the rectangle built at the new place
  (`applying_elements`, `derived_bounds`, `offset_elements`, U14).
- A rounded rectangle of either style under a translation or a positive axis-aligned scale is the rectangle built at the new place with the scaled corner size, which its sides
  limit again; a moved one equals it (`offset_elements`, `derived_bounds`). The target also keeps its drawn edge ([ShapeKinds](ShapeKinds.md)); no probe draws such a path.

Stroking
- `strokedPath` equals `stroke(style:)`'s `path(in:)`. For a polyline the box is that of the outline, a round cap or join counting as its whole disc; a curve's box grown
  by half the width counts too; without width a box without area is null (`stroked_lines`, `stroked_curves`, U15). The inner side of a join goes through the corner only
  where both segments are too short for the offset sides to meet, in `CGPath`'s copy and in `strokedPath`: with one short segment, first or last, it does not (`stroked_lines`). The offset of a curve is not reproduced
  ([gaps](../../known-gaps/SwiftUI/PathBuilding.md)).

Trimming
- Fractions are of the length of all subpaths, moves not counting. The arithmetic is single precision. A curve is measured by chords at equal parameter steps,
  `ceil(sqrt(1.5 M))` of them for a cubic and `ceil(sqrt(0.5 M))` for a quadratic, where `M` is the length of the vector of the largest absolute second differences of the
  control points in x and in y; the parameter is linear within a chord (`trim_measure`, `trim_curve_pieces`, `shape_trim_path`, U16).
- A cut curve is a cubic. In a partial trim a quadratic comes out as a cubic also where it is whole (`trim_curve_pieces`, U17).
- `from <= 0` with `to >= 1` gives the path itself. A partial trim draws the closing edge of a closed subpath as a line, and adds a close
  after it where it keeps the subpath whole (`trim_closed_whole`, U18).
- Each subpath's kept part starts with a move. A segment is kept when it starts before the end and ends after the start, so that an end that single precision puts past a
  joint adds a piece of no length (`trim_subpaths`, U19). From 0 a leading segment of no length is kept, as a capsule's side (`shape_trim_path`).
- `from >= to` or a NaN gives an empty path. `from < to` with nothing between 0 and 1 gives no element, yet `isEmpty` is false. Values beyond 0 and 1 are clamped
  (`trim_fractions`, `trim_nan_fraction`, U20). The empty path stays empty, and a trim of a trim measures the trimmed path (`trim_empty_and_twice`, U21).

Shape and drawing
- `trim(from:to:).path(in:)` is `path(in:).trimmedPath(from:to:)`; the view is sized as the shape's own (`shape_trim_path`, `shape_trim_layout`, U22, U23).
  This holds for a rounded rectangle of either corner style and a capsule, whose trimmed outlines are parts of `path(in:)` (`shape_trim_path`).
- The ring and the filled curves are as drawn by Nashi's stroke and fill of these paths (`pixels_progress_ring`, `pixels_open_fill`, U24, U25).

## Unspecified

- Which quadratics and cubics the offset is cut for, and where the control points of an asymmetric piece lie (`stroked_curves`;
  [gaps](../../known-gaps/SwiftUI/PathBuilding.md)). The recordings show that `CGPath`'s copy gives the elements of `strokedPath`, that the cuts are at dyadic parameters and
  that a gentle quadratic is one piece.
- The single-precision arithmetic of a curve's box (`arc_radius`, `curve_bounds`). iOS also holds the elements in single precision (`curve_bounds`); the target in double.

## Not probed

- Non-finite points, radii, angles, rectangles and transforms in every method here. Would settle: one probe for each method and each of NaN and infinity, in its own
  process. Until then the implementer keeps Nashi's diagnostic where the path cannot be built.
- Equality after appending a line or rectangle to a circular rounded rectangle. Compare it to an element-built path with identical elements and record both equality
  and the element lists.
- Downstream use of paths beginning with a curve and no move. For each curve kind, record the elements, current point and bounds after stroking, partial trimming
  and appending a line, and sample the fill on either side of the curve.
- Round-cap stroke bounds with a lone move or a trailing move. Record the bounds and elements for a lone move and for a line followed by a move outside its outline.
- `==` of a circular rounded rectangle extended by `addLine(to:)` or `addRect(_:)`; `strokedPath`, `trimmedPath`, drawing and `addLine(to:)` after a curve that is the first element of its path; the
  round-cap outline of a lone or trailing move. What would settle each is in [the gaps](../../known-gaps/SwiftUI/PathBuilding.md).
- A trim that is animated (`animatableData`); not declared ([gaps](../../known-gaps/SwiftUI/Shapes.md)).
