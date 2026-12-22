<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shading

2026-12-22: `make conform FILTER=CoreGraphics/Shading` on the target reported
`public 204/207 PASS (3 TRAP)`. The observations are in
[the memo](../../spec/CoreGraphics/Shading.md).

| Probe | The oracle records | The target gives | Why it is left |
|---|---|---|---|
| `axial_extended_paint_2`, `radial_extended_paint_2` | A darker, tone-mapped ramp for a content headroom of 2 (U41). | `drawShading(_:)` traps with `nashiUnimplemented`. | The mapping from color and headroom to the drawn value is not determined (as for gradients). |
| `reversed_domain_drawing` | With domain [1, 0] the start extension has input 1 and the rest of the ramp input 0 (U6). | `drawShading(_:)` traps with `nashiUnimplemented`. | Degenerate input; one drawing does not give the clipping rule. |
