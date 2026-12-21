<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

The focused target conformance run for QuartzCore/CornerRadiusExtremes
reported 81/81 PASS, including the eight earlier direct-render probes
and all 73 extreme-radius and geometry additions. The declaration probe
`QuartzCore/CALayer/compile_CALayer_render_in` previously passed on target.

The solid-color rendering model covers rectangular and rounded backgrounds
and clips, affine descendant geometry, and context alpha and blend mode.
The measured extreme-radius transition, the working device-space extent
model, and the remaining unprobed cases are described in the
[spec memo](../../spec/QuartzCore/LayerRender.md#extreme-rendering-oracle-answers).
Borders, non-affine descendant transforms, and depth ordering by nonzero
descendant `zPosition` remain separate rendering work. Rendering a visible
child with nonzero `zPosition` traps.
