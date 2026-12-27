<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps for SwiftUI/UnseenFrames

The pre-change public Canvas run reported 57 passes and 27 failures.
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

## A schedule date together with an animation step

`SwiftUI/TimelineView/animation_step_with_schedule_date` asks what one run of a
`Canvas` gets when a 1/30 s `animation` schedule runs beside a 1 s linear
`withAnimation` of the app's own `Animatable` view. It has no golden yet, so what
iOS does here is not verified against the oracle.

On the target (`make conform FILTER=SwiftUI/TimelineView`) `animatableData` is
never written: the first run of the renderer after the change draws the end value,
with the date of the run before it, and each later run brings a new date only. The
probe records no run with the value on its way there.
