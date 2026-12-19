<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

There are no public probes filed under this area. The declaration probe
`QuartzCore/CALayer/compile_CALayer_render_in` passed on target (1/1).
The public solid-color observations belong to `UIKit/SolidColorViews`;
that area's target work is tracked separately.

The rectangular solid-color renderer leaves positive corner radii, borders,
image contents and non-affine descendant transforms to the subsequent rendering
work. The direct receiver/context cases that need oracle observations are listed
in [the spec memo](../../spec/QuartzCore/LayerRender.md#not-probed).
