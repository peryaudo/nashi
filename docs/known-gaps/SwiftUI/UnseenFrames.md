<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps for SwiftUI/UnseenFrames

The pre-change and full-build item public Canvas runs each reported 57
passes and the same 27 failures.
The existing [Canvas gaps](Canvas.md) give the recorded and target values
for these single-pixel differences. This item changes what it costs to
record a draw.

- `SwiftUI/Canvas/blur_spread`
- `SwiftUI/Canvas/conic_sweep`
- `SwiftUI/Canvas/context_copy_keeps_original`
- `SwiftUI/Canvas/filter_later_drawing_order`
- `SwiftUI/Canvas/glow_black_shadow_in_layer`
- `SwiftUI/Canvas/glow_broad_stroke_alone`
- `SwiftUI/Canvas/glow_broad_stroke_direct`
- `SwiftUI/Canvas/glow_gray_shadow_in_layer`
- `SwiftUI/Canvas/glow_over_color_direct`
- `SwiftUI/Canvas/glow_over_gradient`
- `SwiftUI/Canvas/glow_over_gradient_direct`
- `SwiftUI/Canvas/glow_stroke_direct`
- `SwiftUI/Canvas/glow_thin_fill_direct`
- `SwiftUI/Canvas/glow_thin_stroke_direct`
- `SwiftUI/Canvas/glow_three_strokes_direct`
- `SwiftUI/Canvas/image_at_anchor_points`
- `SwiftUI/Canvas/image_shading_assigned`
- `SwiftUI/Canvas/layer_filter_as_whole`
- `SwiftUI/Canvas/linear_repeat_and_mirror`
- `SwiftUI/Canvas/radial_radii`
- `SwiftUI/Canvas/shadow_falloff`
- `SwiftUI/Canvas/shadow_offset_under_transform`
- `SwiftUI/Canvas/stroke_line_widths`
- `SwiftUI/Canvas/stroke_style_against_shape`
- `SwiftUI/Canvas/stroke_under_scale`
- `SwiftUI/Canvas/style_shading_unit_rectangle`
- `SwiftUI/Canvas/text_at_anchor_points`

## Image trials

Tinted, template, appearance-dependent and callback-backed images keep their
per-call trials. The fixed-image trial cache covers images whose resolved input
can be reused across renderer runs.

## A schedule date together with an animation step

`SwiftUI/TimelineView/animation_step_with_schedule_date` records one run of
a Canvas when a 1/30-second timeline runs beside a one-second linear
animation of a custom view. The golden has both joint date-and-value runs
and value-only runs. It has no date-only runs while the value is in motion.

The target draws the model value directly, with no intermediate data
writes. The public TimelineView run passed 40 of 41 probes. This probe
reported `false` for runs on the way, joint date-and-value runs and
value-only runs, and `none` for both event orders. The missing
`Animatable` requirements are named in [TimelineView gaps](TimelineView.md).
