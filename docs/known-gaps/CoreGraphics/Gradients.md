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
