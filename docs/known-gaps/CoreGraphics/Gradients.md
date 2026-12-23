<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/Gradients

13 of 274 public probes fail on the target.

| Probe | What the oracle records | What the target gives | Why |
|---|---|---|---|
| `headroom_curve_2_bounded`, `headroom_curve_2_extended`, `headroom_curve_4_bounded`, `headroom_curve_4_extended`, `headroom_paint` | Tone-mapped, darker ramps for a content headroom of 2 or 4 (memo, U14). | The drawing call traps with `nashiUnimplemented`. | The mapping from color and headroom to the drawn value is not determined. |
| `quantization_fractional_{linear,radial}_{horizontal,vertical,diagonal,opposite_diagonal}_64` | At `N*t` 0.002 above a cell boundary, the lower cell (byte 198). | The upper cell (byte 201). | At lengths 24, 48 and 128 the same offset takes the upper cell; the threshold and what it depends on are open (memo, U15). |

Also open, with no probe that fails:

- A gradient drawn into a half-float bitmap, or with colors outside the unit range into a renderer
  context that has not widened, traps.
- Gradient color spaces other than RGB and monochrome, and spaces with a transfer function, trap.

## Open, not verified against the oracle

The item's probe set is closed (PROMPT.md §7.6, Bound of the review). Apart from the cell
boundary probes the item's goal counts, these measurements have no probe and no golden; each would
need a new probe and an oracle request.

- Headroom above 1 (memo, U14): the mapping from color and headroom to the drawn byte. It would
  take solid ramps in extended sRGB over a grid of gray and single-channel values from 0 to 4 at
  headroom 1.5, 2, 3, 4 and 8, drawn into a device RGB bitmap. The existing headroom ramps record
  only that 2 and 4 darken the drawing, and the target traps.
- Cell boundary (memo, U15): the offset of `N*t` above an integer at which the upper cell is taken.
  The four `quantization_boundary_*` probes record it, and have no golden yet. The existing
  fractional probes bracket it only coarsely at 24, 48, 64 and 128, and do not observe it at 256.
  The target's cut to a multiple of 1/512 of a cell is a choice inside the bracket seen at 24, 48
  and 128, not an observed rule.
- Radial cell count (memo, U15): the ramp length that selects the number of cells for eccentric
  circles of different radii under rotation, nonuniform scale and shear. It would take strips for
  centers 40 apart with radii 4 and 30 under the identity, a (2, 1) scale and a shear. The target's
  length (device-space center distance plus the radius difference times the largest stretch) is
  not verified against the oracle for such circles.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/CGGradient.swift`:66: `CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)` with device RGB or device gray, and each `CGGradient` initializer with an indexed color space: the target returns nil, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:65: NaN or infinite locations, components or headroom in the `CGGradient` initializers (the target returns nil), and NaN or infinite points or radii in `drawLinearGradient` and `drawRadialGradient` (the target paints nothing): not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/GradientDrawing.swift`:69: `drawLinearGradient` and `drawRadialGradient` into gray, alpha-only, sRGB or skipped-alpha bitmap contexts and inside transparency layers: the target uses the rules of fills, not verified against the oracle.
