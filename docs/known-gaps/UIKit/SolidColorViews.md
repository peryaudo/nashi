<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SolidColorViews

The focused target conformance run for QuartzCore/CornerRadiusExtremes
reported 478/478 PASS. All 398 baseline probes, the ordinary-radius probes,
the nonfinite radii, the sixteen previously failing extreme finite-radius
probes, and both new radius power sweeps pass. There are no failing public
probes in this area. The same 478/478 probes passed after the LayerRender
transition refinement replaced the earlier fill-range assumptions.

The sampled oracle behavior and the remaining unprobed radius and geometry
cases are recorded in the [SolidColorViews spec memo](../../spec/UIKit/SolidColorViews.md)
and [LayerRender spec memo](../../spec/QuartzCore/LayerRender.md).
