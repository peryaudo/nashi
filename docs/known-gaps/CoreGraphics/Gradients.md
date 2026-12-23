<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/Gradients

5 of 278 public probes fail on the target.

| Probe | What the oracle records | What the target gives | Why |
|---|---|---|---|
| `headroom_curve_2_bounded`, `headroom_curve_2_extended`, `headroom_curve_4_bounded`, `headroom_curve_4_extended`, `headroom_paint` | Tone-mapped, darker ramps for a content headroom of 2 or 4 (memo, U14). | The drawing call traps with `nashiUnimplemented`. | The mapping from color and headroom to the drawn value is not determined. |

Also open, with no probe that fails:

- A gradient drawn into a half-float bitmap, or with colors outside the unit range into a renderer
  context that has not widened, traps.
- Gradient color spaces other than RGB and monochrome, and spaces with a transfer function, trap.

## Open, not verified against the oracle

The item's probe set is closed (PROMPT.md §7.6, Bound of the review). These measurements have
no probe and no golden; each would need a new probe and an oracle request.

- Headroom above 1 (memo, U14): the mapping from color and headroom to the drawn byte. It would
  take solid ramps in extended sRGB over a grid of gray and single-channel values from 0 to 4 at
  headroom 1.5, 2, 3, 4 and 8, drawn into a device RGB bitmap. The existing headroom ramps record
  only that 2 and 4 darken the drawing, and the target traps.
- Radial cell count (memo, U15): the ramp length that selects the number of cells for eccentric
  circles of different radii under rotation, nonuniform scale and shear. It would take strips for
  centers 40 apart with radii 4 and 30 under the identity, a (2, 1) scale and a shear. The target's
  length (device-space center distance plus the radius difference times the largest stretch) is
  not verified against the oracle for such circles.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGGradient.swift`:66: `CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)` with device RGB or device gray, and each `CGGradient` initializer with an indexed color space: the target returns nil, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:65: NaN or infinite locations, components or headroom in the `CGGradient` initializers (the target returns nil), and NaN or infinite points or radii in `drawLinearGradient` and `drawRadialGradient` (the target paints nothing): not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:69: `drawLinearGradient` and `drawRadialGradient` into gray, alpha-only, sRGB or skipped-alpha bitmap contexts and inside transparency layers: the target uses the rules of fills, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGShading.swift`:88: Cell boundary in `CGContext.drawShading` with axial and radial `CGShading`: the cell taken for parameters at and within 0.004 of a cell above a cell boundary is not verified against the oracle.
