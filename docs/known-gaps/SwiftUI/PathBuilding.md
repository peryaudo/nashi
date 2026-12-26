<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/PathBuilding

The behavior this area covers is in [the memo](../../spec/SwiftUI/PathBuilding.md). What is left out by name is in [Shapes](Shapes.md).

## Public probes left failing

- `stroked_curves`: the outlines `strokedPath(_:)` gives of curves (the records `curve`, `roundCapCubic` and those of the sharp and S-shaped cubics and the sharp
  quadratic, among others). The oracle cuts each side of a curve into more pieces the sharper it turns and the wider the pen (at parameters 0, 1/8, 1/4, 1/2, 5/8, 3/4 and
  1 in `curve`), with control points that fit neither a handle offset of the control polygon nor a scaled one. The target gives the offset of `CGPath`, for example 12
  elements for 20 in `curve` and 8 for 12 in `cubic_sharp_1`, with boxes at most 0.48 points off in `curve`. No rule was found from the recordings of 4 cubics and 4
  quadratics at 3 widths. The cuts are dyadic, the handles run along those of the cut piece and the one-piece outlines are the target's; neither the test that cuts nor
  the handle lengths of a cut piece follow from the fits tried (the offset of the middle at the middle or at a chord parameter, least squares, curvature). Recordings of
  `CGPath.copy(strokingWithWidth:...)` of the same curves could settle whether it is the stroker of Core Graphics, whose own recordings of curves give counts and boxes only.
  The question for dashed outlines is in [ShapeKinds](ShapeKinds.md).
- `arc_radius`: `boundingRect[3]` of relative arcs (records `relative1`, `near2`, `near12`, `far12`). The oracle records a height one unit in the last place of single
  precision from the exact one (0.499996 for 0.5, 2.999996 and 3.000031 for 3); the target gives 0.5, 0.5, 3 and 3. Single-precision Bernstein evaluation gives 14 of
  the 16 recorded widths and heights of these arcs, and none that was tried gives all. Boxes of cubics built by `addCurve` from written control points, where the
  arithmetic of the arc plays no part, could settle it.

## Time on a loaded machine

`pixels_progress_ring` and `pixels_open_fill` pass with a time limit of 200 seconds. With the 10 seconds a probe has they ran out on a machine with a load of 20 to 70, as
did pixel probes of `SwiftUI/ShapeKinds` that `main` lists as passing.

## Not verified against the oracle

Non-finite points, radii and angles trap. See also "Not probed" in the memo.
