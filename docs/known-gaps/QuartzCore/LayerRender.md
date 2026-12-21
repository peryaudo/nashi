<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

The focused target conformance run for QuartzCore/CornerRadiusExtremes
reported 90/90 PASS, including all 81 previously passing probes and the
nine transition refinement probes. The declaration probe
`QuartzCore/CALayer/compile_CALayer_render_in` previously passed on target.

The solid-color rendering model covers rectangular and rounded backgrounds
and clips, affine descendant geometry, and context alpha and blend mode.
The measured radius and rectangle transitions, the device-space extent
model, and the remaining unprobed cases are described in the
[spec memo](../../spec/QuartzCore/LayerRender.md#extreme-rendering-oracle-answers).
Borders, non-affine descendant transforms, and depth ordering by nonzero
descendant `zPosition` remain separate rendering work. Rendering a visible
child with nonzero `zPosition` traps.
