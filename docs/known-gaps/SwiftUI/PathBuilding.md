<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/PathBuilding

The behavior this area covers is in [the memo](../../spec/SwiftUI/PathBuilding.md). What is left out by name is in [Shapes](Shapes.md).

## Public probes left failing

- `stroked_curves`: the record `curve`, the outline `strokedPath(_:)` gives of a cubic with a square cap. The oracle records 20 elements and cuts each side at the parameters
  0, 1/8, 1/4, 1/2, 5/8, 3/4 and 1 (mirrored on the other side), with control points that fit neither a handle offset of the control polygon nor a scaled one; the target gives
  12 elements from the offset of `CGPath` and bounds that differ by at most 0.48 points. Recordings of the outlines of single quadratics and cubics of many shapes and widths could
  settle it. The same question for dashed outlines is in [ShapeKinds](ShapeKinds.md).
- `arc_radius`: `boundingRect[3]` of the record `relative1`, a relative arc of radius 0.5. The oracle records a height of 0.499996 and the target 0.5, one unit in the last place
  of single precision at 40. Which of the single-precision operations on the curve rounds down is not found.

## Time on a loaded machine

`pixels_progress_ring` and `pixels_open_fill` pass with a time limit of 200 seconds. With the 10 seconds a probe has they ran out on a machine with a load of 20 to 70, as
did pixel probes of `SwiftUI/ShapeKinds` that `main` lists as passing.

## Not verified against the oracle

See "Unspecified" and "Not probed" in the memo. The target chooses: a fraction of whole turns against the asked direction of 720 degrees or more gives one turn; a closed
subpath that a trim keeps whole keeps its close when the trim drops other parts; a whole quadratic segment within a partial trim stays quadratic; non-finite points,
radii and angles trap.
