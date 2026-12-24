<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/Gradients

1 of 282 public probes fails on the target.

| Probe | What the oracle records | What the target gives | Why |
|---|---|---|---|
| `headroom_solid_curve` | Grays above SDR white at headroom 16 and 100 (memo, U35): for example 1.5 at 16 gives byte 197.5 and at 100 byte 178.3, in the mean of 16 pixels. | The drawing call traps with `nashiUnimplemented`, so none of the probe's records is compared. | No curve found explains the highlights of a headroom above 8. Grays at many values between 1 and the headroom, for several headrooms from 9 to 100, could settle it. |

Also open, with no probe that fails:

- A gradient drawn into a half-float bitmap, or with colors outside the unit range into a renderer
  context that has not widened, traps.
- Gradient color spaces other than RGB and monochrome, and spaces with a transfer function, trap.

## Open, not verified against the oracle

The item's probe set is closed (PROMPT.md §7.6, Bound of the review). These measurements have
no probe and no golden; each would need a new probe and an oracle request.

- Headroom above 1 (memo, U35): other extended spaces, other bitmap spaces and alpha below 1.
  Solid ramps of each would settle them.
- Radial cell count (memo, U15): the ramp length that selects the number of cells for eccentric
  circles of different radii under rotation, nonuniform scale and shear. It would take strips for
  centers 40 apart with radii 4 and 30 under the identity, a (2, 1) scale and a shear. The target's
  length (device-space center distance plus the radius difference times the largest stretch) is
  not verified against the oracle for such circles.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGGradient.swift`:66: `CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)` with device RGB or device gray, and each `CGGradient` initializer with an indexed color space: the target returns nil, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:65: NaN or infinite locations, components or headroom in the `CGGradient` initializers (the target returns nil), and NaN or infinite points or radii in `drawLinearGradient` and `drawRadialGradient` (the target paints nothing): not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:69: `drawLinearGradient` and `drawRadialGradient` into gray, alpha-only, sRGB or skipped-alpha bitmap contexts and inside transparency layers: the target uses the rules of fills, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGShading.swift`:88: Cell boundary in `CGContext.drawShading` with axial and radial `CGShading`: the cell taken for parameters at and within 0.004 of a cell above a cell boundary is not verified against the oracle.
- Review finding open, not verified against the oracle: `conformance/probes/CoreGraphics/Gradients/headroom_solid_curve.swift`:32: Solid gradients in extended sRGB at headrooms 1.01, 1.1, 1.25 and 6, and a constant-function shading at headroom 2 over grays 0.5, 1 and 2, are drawn but not compared with the recorded values by any passing probe.
