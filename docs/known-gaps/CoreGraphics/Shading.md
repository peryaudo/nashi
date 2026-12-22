<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shading

2026-12-22: `make conform FILTER=CoreGraphics/Shading` on the target reported
`public 204/207 PASS (3 TRAP)`. The observations are in
[the memo](../../spec/CoreGraphics/Shading.md).

| Probe | The oracle records | The target gives | Why it is left |
|---|---|---|---|
| `axial_extended_paint_2`, `radial_extended_paint_2` | A darker, tone-mapped ramp for a content headroom of 2 (U41). | `drawShading(_:)` traps with `nashiUnimplemented`. | The mapping from color and headroom to the drawn value is not determined (as for gradients). |
| `reversed_domain_drawing` | With domain [1, 0] the start extension has input 1 and the rest of the ramp input 0 (U6). | `drawShading(_:)` traps with `nashiUnimplemented`. | Degenerate input; one drawing does not give the clipping rule. |

## Open, not verified against the oracle

No probe records the following; the target's choices here rest on inference. Each needs a new probe
and an oracle request.

- Reversed domain: which input each pixel gets. `reversed_domain_drawing` records sparse samples of
  one drawing with both extensions, for domain [1, 0] only, and the target traps. It would be settled
  by whole bitmaps, or many samples along the axis, for domains [1, 0] and [0.75, 0.25] with a
  callback that returns its input, under each combination of the extension flags.
- Kept colors at another length: `callback_live_scaled` records sparse samples at a 1.5 times wider
  second drawing, with no callback call. Dense samples at a much longer axis (4 times, say), with a
  callback that returns its input, would show what each pixel takes from the kept colors; Nashi uses
  the cells of the first drawing. Whether releasing the first context while the second lives makes a
  third drawing evaluate again is also unrecorded.
- The callback's inputs with a nil domain: Nashi evaluates the cell centers, one cell beyond each
  end and parameter 0. `absent_domain` records colors only. The sorted distinct inputs for axes of
  16, 32 and 64 pixels would confirm or refute that set.
- NaN outputs beyond the ramp with a nil domain: what each extension paints is unrecorded. Nashi
  gives an extension with no finite color the color at its boundary (the memo's D13), so a callback
  defined only on 0...1 (red sqrt(t), green sqrt(1 - t)) draws; `ShadingTests` holds that choice,
  not an oracle answer. It would be settled by samples before, inside and after the ramp of an axial
  (16, 32)-(48, 32) drawing of that callback, with and without both extensions.
- A shading drawn while a shadow is set: whether and how a shadow is cast is unrecorded, and the
  memo lists this case among the target's traps. It would be settled by whole bitmaps of axial and
  radial shadings, with and without extensions, unclipped and inside a rectangular clip, under
  `setShadow` with an offset, blur 0 and nonzero, and the default and an explicit color.
