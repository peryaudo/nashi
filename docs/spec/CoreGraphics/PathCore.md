<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/PathCore

This item implements internal mathematical primitives. It declares no Apple API
and has no public probes or oracle goldens of its own. The winding and even-odd
fill rules and the implicit closing of subpaths for filling are described in
Apple's [Quartz 2D Programming Guide, Paths](https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_paths/dq_paths.html),
also cited by the Stroke memo. The arc approximation and the algorithms of the
internal arithmetic are mathematical choices for this item.

## Internal contract

- Elements retain their control points and order. A close restores the start of
  the subpath. Drawing again after a close starts a new subpath at that point.
- Rectangles use standardized coordinates. Ellipses and rounded corners use
  cubic approximations with the tangent factor `4/3 tan(sweep/4)` for each
  interval of at most a quarter turn. Rounded radii clamp independently to
  half the corresponding extent. An arc takes a signed sweep within one turn
  and joins its start to the current point when a subpath already exists.
- Control bounds enclose the element points. Curve bounds include the endpoints
  and interior roots of each coordinate's derivative. A move contributes its
  point and an empty path has null bounds.
- Flattening subdivides at midpoints until every control point lies within the
  requested distance of the chord segment, subject to floating-point precision.
  Closed polylines retain a closure flag. The tolerance must be positive and
  finite. Geometry consumed by the algorithms must have finite coordinates.
- Containment counts half-open horizontal ray crossings using the curve's
  monotone intervals, treating all subpaths as closed for the fill. A crossing
  strictly to the right of the query contributes to the count. Nonfinite query
  coordinates are outside.

## Not probed

The public CGPath adapters will need oracle observations of element order and
control points for a rectangle, an ellipse, a rounded rectangle with radii
larger than half the extents, and arcs of positive and negative sweep. Boundary
containment at edges and vertices, move-only bounds, construction from empty or
nonfinite geometry, and the public behavior of arcs spanning multiple turns are
also unestablished. These internal choices carry no claim about those public API
behaviors.
