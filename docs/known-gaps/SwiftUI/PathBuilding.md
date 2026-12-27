<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/PathBuilding

The behavior this area covers is in [the memo](../../spec/SwiftUI/PathBuilding.md). What is left out by name is in [Shapes](Shapes.md).

## Public probes left failing

- `stroked_curves`: the outlines of curves, from `strokedPath(_:)` and from `CGPath.copy(strokingWithWidth:...)`, which the oracle records with the same elements. The
  oracle cuts a side of a curve into more pieces the sharper it turns and the wider the pen (at parameters 0, 1/8, 1/4, 1/2, 5/8, 3/4 and 1 in `curve`); the target gives,
  for example, 12 elements for 20 in `curve` and 8 for 12 in `cubic_sharp_1`, with boxes at most 0.48 points off in `curve`. A gentle quadratic is one piece on iOS and two
  on the target, which cuts every quadratic where it bends most; without that cut `CoreGraphics/PathDerived/outline_curve_quadratic`, which passes, fails. The handles of a
  piece run along those of the cut curve and move in proportion to the width; in a symmetric piece the offset passes through the offset of the middle. Neither the test
  that cuts nor the handles of an asymmetric piece were found. Recordings of cubics and quadratics that differ from each other in one control point only could settle the
  test. The question for dashed outlines is in [ShapeKinds](ShapeKinds.md).
- `arc_radius`: `boundingRect[3]` of the records `relative1`, `near2`, `near12` and `far12`: heights the oracle records one unit in the last place of single precision from
  the exact one (0.499996 for 0.5, 2.999996 and 3.000031 for 3); the target gives 0.5, 0.5, 3 and 3.
- `curve_bounds`: `boundingRect[3]` of the records `mid`, `midFar`, `small` and `smallFar`, cubics from written control points. The oracle records 0.878677, 0.878723,
  0.207104 and 0.207062, the target 0.878681, 0.878693, 0.207108 and 0.207123. No single-precision Bernstein, monomial or de Casteljau evaluation that was tried gives all
  the heights of these two probes. Boxes of many more cubics that differ in one coordinate by one unit of single precision could settle it.

## Time on a loaded machine

`pixels_progress_ring` and `pixels_open_fill` pass with a time limit of 200 seconds. With the 10 seconds a probe has they ran out on a machine with a load of 20 to 70, as
did pixel probes of `SwiftUI/ShapeKinds` that `main` lists as passing.
Both pixel probes passed at the standard limit in the full-build verification of this branch. The judge reported 47 of 50 passing, with only the three differences above.

## Not verified against the oracle

Non-finite points, radii and angles trap. See also "Not probed" in the memo.

The three entries below are review findings that are open, not verified against the oracle. Each needs records that no golden of this area holds. The goal allows 50 public probes and all 50 are used.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/SwiftUI.swift`:692: `==` of a circular `RoundedCornerStyle` rounded rectangle path that was extended with `addLine(to:)` or `addRect(_:)`,
  against a path with the same elements built another way; the target may give false. `offset_elements` and `derived_bounds` compare or read rounded rectangles that were not extended. To settle: a probe
  that records `==` and both element lists, once for each of the two calls.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:278: `strokedPath(_:)`, `trimmedPath(from:to:)`, drawing, and a following `addLine(to:)` on a path whose first element
  is from `addCurve` or `addQuadCurve` on an empty path. `curve_empty_path` and `quad_empty_path` record only the elements, `boundingRect`, `currentPoint` and `isEmpty` of the lone curve. To settle:
  for a lone cubic and a lone quadratic, probes of the path that `strokedPath(_:)`, `trimmedPath(from:to:)` and `addLine(to:)` each leave, and of the filled curve with samples on both sides of it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeKinds.swift`:406: the elements and `boundingRect` of `strokedPath(_:)` with a round line cap, for a lone `move(to:)` and for a line
  followed by a move outside the line's outline. The round caps that `stroked_lines` records are on paths without such a move. To settle: a probe that records both paths.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/PathBuilding.swift`:125: `addArc(tangent1End:tangent2End:radius:)` on a path whose first element is from `addCurve` or `addQuadCurve` on an empty path: the target computes the arc from the origin, not from the curve's end point.
