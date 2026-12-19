<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

The direct-render public probes cover receiver placement, context alpha
and blend mode, and nonfinite opacity. The target area's focused conformance
run reported 8/8 PASS, with no public probes left failing. The declaration probe
`QuartzCore/CALayer/compile_CALayer_render_in` previously passed on target (1/1).
The public solid-color observations belong to `UIKit/SolidColorViews`;
that area's target work is tracked separately.

The rectangular solid-color renderer leaves positive corner radii, borders,
image contents, non-affine descendant transforms, and depth ordering by
nonzero descendant `zPosition` to the subsequent rendering work. Rendering
a visible child with nonzero `zPosition` traps. The direct receiver/context
observations are summarized in
[the spec memo](../../spec/QuartzCore/LayerRender.md#oracle-answers).
