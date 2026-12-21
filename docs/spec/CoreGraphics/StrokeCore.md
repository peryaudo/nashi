<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/StrokeCore

Internal drawing-independent arithmetic. There are no public APIs or probes
in this item. The geometric contract uses the documented behavior in
[Stroke](Stroke.md) D1, D4–D9 and its oracle observations U9, U11–U18 and
U23–U30. The public context state and rasterization are separate items.

## Internal contract

- Stroke paths are represented as positively oriented component contours for
  nonzero-winding filling. Segment strips, exterior corner wedges and caps
  form their union, including overlaps of opposing segments. A closed contour
  joins its seam. A return to the start without close retains both end caps.
- The offset radius is half the width. Round wedges use PathCore's cubic arc
  approximation. The miter ratio is the length of the offset intersection
  from the vertex divided by the radius, and bevel is used above the limit
  (U12–U15). Reversal uses a semicircle for round and no wedge otherwise
  (U16). Equal-point segments and closed moves use the cap geometry from U18.
- Curves are flattened using PathCore at an explicit positive finite tolerance
  (default 1/64 user-space unit). This is a mathematical approximation, with
  no claim about Apple's curve segmentation or returned element order.
- Dashing measures distance along these polylines, restarting at each
  subpath. Phase wraps around the even-length cycle, repeating an odd-length
  array twice. Zero painted pattern intervals generate equal-point segments.
  Zero-length path segments contribute no distance or dashes, consistent
  with PathDerived U26 (`pattern_degenerate_zero`). Zero gaps preserve
  connectivity. A positive gap terminates the current painted
  interval. Closed paths include their closing edge, with separate ends at
  the seam for a non-solid dashed path. This also applies when painted
  intervals meet at the seam or one dash covers the entire perimeter
  (Stroke U30, PathDerived U24). Empty patterns and patterns with only zero
  gaps preserve the original path.
- The internal inputs are validated: finite nonnegative width, finite miter
  limit, positive finite tolerance, finite phase and finite nonnegative dash
  lengths with a finite positive period for nonempty patterns. Invalid
  parameters violate the internal contract. A zero width yields an empty
  outline. Nonfinite contours are discarded by PathCore. A segment with an
  unrepresentable length or a dash step below arithmetic precision violates
  the geometry contract. State retention for invalid public setters belongs
  to the caller (U2, U25, U26).

## Oracle confirmation

Stroke `u30_seam_meeting` and `u30_seam_full` record the outward starting
diagonal clear and samples on both adjacent painted sides and the inner
diagonal painted. PathDerived `pattern_outline_seam_meeting` and
`pattern_outline_seam_full` record the corresponding winding containment
as false, true, true and true. The full-perimeter probes also record the
outward diagonal of the next corner painted or contained. This confirms
the internal choice to retain open ends at the seam for these patterns.

## Not probed

The exact returned outline element sequence and control points for a curved
path and the approximation accuracy on highly curved segments remain open.
These questions can be observed with CGPath copying methods on quadratic and
cubic segments, recording the returned elements and containment near the
curved edges.
