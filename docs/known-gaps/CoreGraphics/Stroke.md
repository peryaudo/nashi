<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Stroke

- Stroking is implemented on the target (CoreGraphics/StrokeOnTarget). These public probes
  still differ:
  - `u14_default_limit_10`, `u14_explicit_limit_10`: a tie at miter limit 10. The apex arms
    have ratio 10 up to the rounding of their coordinates; the oracle bevels and the target keeps
    the miter. Exact equality is retained at another limit (U13), and ratios 9.9999 and 10.01
    agree with the target, so no rule is taken from this one geometry.
  - `u44_quad_wide_closed`: inside the closed stroke of a quadratic curve tighter than half the
    width, the oracle leaves a small hole above the middle of the closing line (memo U44, block
    x 60...66, y 55...61, and sample (62,58)); the target paints all of it at the color's alpha
    128/255. No rule for the simulator's inner outline there follows from this one curve, so none
    is fitted to it.
  - `u37_singular`: `strokePath()` under a transform without an inverse. The oracle paints the
    line at its full width; the target traps with `nashiUnimplemented("CGContext.strokePath()")`,
    since the path is held in device space.
- Not implemented, with a trap: `strokePath()` and `drawPath(using:)` of a path with an unbounded
  rectangle, non-finite rectangles and points given to the direct stroke methods, unnamed line
  cap, line join and drawing mode values, and non-finite line widths, miter limits, dash phases and
  dash lengths, non-finite curve points, and a negative or non-finite arc radius, non-finite arc
  angles or center, and arcs of more than 1024 turns.
- 2026-12-18 (spec): these members of `CGContext` are not covered by the area, so nothing of their behavior is specified; since 2026-12-19 their `api-docs` entries are in `CoreGraphics/CGContext` (`docs/spec/CoreGraphics/Stroke.md`, "Scope"): `setStrokeColor(_:)` with a pointer to components (https://developer.apple.com/documentation/coregraphics/cgcontext/setstrokecolor(_:)-4pd8p), `setStrokeColor(cyan:magenta:yellow:black:alpha:)` (https://developer.apple.com/documentation/coregraphics/cgcontext/setstrokecolor(cyan:magenta:yellow:black:alpha:)), `replacePathWithStrokedPath()` (https://developer.apple.com/documentation/coregraphics/cgcontext/replacepathwithstrokedpath()) and `setFlatness(_:)` (https://developer.apple.com/documentation/coregraphics/cgcontext/setflatness(_:)).
