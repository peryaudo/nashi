<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBezierPath

- 2026-12-19 (spec) The oracle's compiler rejected `init(CGPath:)` and `init(ovalInRect:)`
  as obsoleted in Swift 3, renamed to `init(cgPath:)` and `init(ovalIn:)` respectively
  (commit `9f5cb0637d`, `docs/spec/UIKit/UIBezierPath.md`, "Scope"). Both documented spellings
  have unavailable inventory entries. The two selector compile probes now compile the renamed
  spellings.

## On the Nashi target (2026-12-22)

`make conform FILTER=UIKit/UIBezierPath` printed
`UIKit/UIBezierPath: public 295/337 PASS (5 FAIL, 37 TRAP)`.

The 42 probes below wait for the backlog line `CoreGraphics/StrokeOnTarget`: the target's
`CGContext` does not stroke. `UIBezierPath.stroke()` and `stroke(with:alpha:)` trap with
`nashiUnimplemented` while there is a current context, and are written when it has landed.

`init(coder:)`, `encode(with:)` and `supportsSecureCoding` are `nashiUnimplemented`, as are
`setLineDash` with a negative count or a nil pattern with a positive count.

Probe IDs are relative to `UIKit/UIBezierPath/`.

Build error at `CGContext.strokePath()`:

- `fill_restores_blend_and_color`
- `stroke_restores_blend_and_color`

Build error at `CGContext.setLineDash`:

- `fill_restores_context`
- `stroke_overrides_dash`
- `stroke_restores_context`

Trap at `UIBezierPath.stroke()`:

- `stroke_cap_butt`
- `stroke_cap_round`
- `stroke_cap_square`
- `stroke_crossing`
- `stroke_dash_corner`
- `stroke_dash_odd`
- `stroke_dash_phase_0`
- `stroke_dash_phase_15`
- `stroke_dash_subpaths`
- `stroke_join_bevel`
- `stroke_join_miter`
- `stroke_join_round`
- `stroke_miter_limit_10`
- `stroke_miter_limit_3`
- `stroke_miter_limit_4`
- `stroke_overrides_context`
- `stroke_transformed`
- `stroke_width_negative`
- `stroke_width_zero`
- `stroke_zero_close_butt`
- `stroke_zero_close_round`
- `stroke_zero_close_square`
- `stroke_zero_line_butt`
- `stroke_zero_line_round`
- `stroke_zero_line_square`

Trap at `UIBezierPath.stroke(with:alpha:)`:

- `stroke_blend_copy_0_5_0_5`
- `stroke_blend_copy_0_5_1`
- `stroke_blend_copy_1_5_0_5`
- `stroke_blend_copy_1_5_1`
- `stroke_blend_copy_neg0_5_0_5`
- `stroke_blend_copy_neg0_5_1`
- `stroke_blend_normal_0_5_0_5`
- `stroke_blend_normal_0_5_1`
- `stroke_blend_normal_1_5_0_5`
- `stroke_blend_normal_1_5_1`
- `stroke_blend_normal_neg0_5_0_5`
- `stroke_blend_normal_neg0_5_1`
