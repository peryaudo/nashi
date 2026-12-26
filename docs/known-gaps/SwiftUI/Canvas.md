<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Canvas

The behavior this area covers is in [the memo](../../spec/SwiftUI/Canvas.md). The following is not covered, and none of these names has a declaration on the target unless said
otherwise. Pages read 2026-12-24: those in the memo's table and the lists of members on https://developer.apple.com/documentation/swiftui/canvas,
https://developer.apple.com/documentation/swiftui/graphicscontext, its `shading` and `filter` pages, and https://developer.apple.com/documentation/swiftui/angle.

## Not named by the goal

`api-docs/SwiftUI.json` has these members under `SwiftUI/GraphicsContext`, an area the target does not judge.

- Symbols: `Canvas.init(opaque:colorMode:rendersAsynchronously:renderer:symbols:)`, `resolveSymbol(id:)`, `ResolvedSymbol` with `size`, and the `draw` forms that take a symbol.
- The properties of `Canvas`: `renderer`, `symbols`, `isOpaque`, `colorMode`, `rendersAsynchronously`. The initializer takes `opaque`, `colorMode` and `rendersAsynchronously`;
  a target that does not draw a color mode or option traps with the initializer's name.
- `GraphicsContext.environment`, `withCGContext(content:)`, `resolve(_:)` of a shading, `draw(_:options:)` for `Text.Layout.Line` and its forms.
- Shadings: `tiledImage`, `palette`, `backdrop`, `shader`, `meshGradient`, `radialGradient(_:startCenter:...)`, and the `AnyGradient` forms of the three gradients (iOS 18.0).
- Filters other than `blur` and `shadow`: `brightness`, `contrast`, `saturation`, `colorInvert`, `colorMultiply`, `hueRotation`, `grayscale`, `colorMatrix` in both forms,
  `luminanceToAlpha`, `alphaThreshold`, `alphaMultiply`, `projectionTransform`, `colorShader`, `distortionShader`, `layerShader`.
- `Angle`: `init(_:)` for a unit angle, `animatableData` and the conformances to `Animatable`, `Encodable` and `Decodable`.

## Entries without a page

`rawValue` and `init(rawValue:)` of `BlendMode` and of the five option sets are declared, since the listed conformances need them, but no page gives their type. `Int` is a
placeholder (memo E24).

## Beyond the bound of the item

- Non-finite coordinates, sizes and radii, negative line widths and radii, and transforms without an inverse.
- A renderer that writes state: a write of `@State` is ignored, as one from `body` is, and a write of an observed property that it also reads redraws again.
- Inputs that trap are listed under "Not probed" in the memo.

## Renderer runs after a change only the renderer reads

No probe records how often the renderer runs after a `@State` or observed property that only it reads changes, or after the environment alone changes: the three oracle
runs of a probe that recorded these counts did not agree, and it was discarded. `redraw_samples_after_change` records only the pictures and `body` counts.

## Differences in single pixels

PROMPT.md §7.6, "Single pixels in a line of an app": each probe below differs only where an edge is antialiased, an image is filtered, or colors run or blur into each other.
The largest difference, in levels of 255:

| Probe | Where | Recorded | Target | Difference |
|---|---|---|---|---|
| `blur_spread` | blurred edge | 68 | 72 | 4 |
| `conic_sweep` | seam of the sweep | 204 | 236 | 33 |
| `context_copy_keeps_original` | corner of two fills | 211 | 192 | 19 |
| `glow_black_shadow_in_layer` | peak of a blurred stroke | 37 | 33 | 4 |
| `glow_broad_stroke_alone` | peak of a blurred stroke | 105 | 98 | 7 |
| `glow_gray_shadow_in_layer` | peak of a blurred stroke | 37 | 33 | 4 |
| `glow_over_gradient` | shadow over a gradient | 31 | 34 | 3 |
| `filter_later_drawing_order` | fringe of an opaque blur, black in the recording | 0 | 255 (blue) | 255 |
| `image_at_anchor_points` | between two colors of an image | 62 | 27 | 35 |
| `image_shading_assigned` | gradient | 68 | 71 | 3 |
| `layer_filter_as_whole` | edge of a shape over a shadow | 29 | 20 | 9 |
| `linear_repeat_and_mirror` | gradient | 187 | 181 | 6 |
| `radial_radii` | gradient | 132 | 136 | 4 |
| `shadow_falloff` | shadow | 177 | 180 | 3 |
| `shadow_offset_under_transform` | edge of a shadow | 208 | 246 | 38 |
| `stroke_line_widths` | edge of a line | 168 | 183 | 15 |
| `stroke_style_against_shape` | end of a dash, on the shape too | 0 | 3 | 3 |
| `stroke_under_scale` | edge of a line | 208 | 246 | 38 |
| `style_shading_unit_rectangle` | gradient | 224 | 227 | 3 |
| `text_at_anchor_points` | edge of a glyph | 66 | 27 | 39 |

In `filter_later_drawing_order` the one pixel is where the blur's alpha all but ends and divides a color of nothing (documented as undefined for input that is not
opaque); the other cells differ by at most 6 levels. In `shadow_offset_under_transform` the soft shadows under a scale differ by at most 18 levels.

## The shadow of a stroke drawn in the canvas

The shadow of a path that the canvas strokes itself is stronger on the target than on iOS, by up to twice the added light (memo O21). The probes `glow_stroke_direct`
(alpha 18 recorded, 32 on the target, difference 14) and `glow_three_strokes_direct` (21 and 42, difference 21) stay failing. More widths and radii are in
`Tests/GlowApp/recorded-launch.json`. Its largest differences, of alpha or of a color component in levels of 255:

| Case | Recorded | Target | Difference |
|---|---|---|---|
| `canvas-stroke12-black-alone` | 54 | 79 | 25 |
| `canvas-stroke4-black-alone-radius4` | 35 | 56 | 21 |
| `canvas-three-cyan-shape` | 21 | 42 | 21 |
| `canvas-circles-cyan-gradient` (blue) | 51 | 66 | 15 |
| `canvas-stroke4-black-alone` | 13 | 27 | 14 |

No rule was found (§7.6, "Single pixels in a line of an app", one round of recordings), so the target keeps the Gaussian and no factor. A filled shape, the same
strokes inside `drawLayer` and the same shapes under `View.shadow` agree within 7 levels.

Open, not verified against the oracle until the goldens of `glow_thin_fill_direct`, `glow_thin_stroke_direct`, `glow_broad_stroke_direct`,
`glow_over_color_direct`, `glow_over_gradient_direct`, `glow_view_filled_rectangle`, `glow_view_thin_stroke`, `glow_view_broad_stroke`,
`glow_view_black_shadow` and `glow_view_half_alpha` are recorded: whether a thin fill drawn directly is weakened as a stroke is, and how the target differs in
each of these.

A gray shadow color under `View.shadow` has no probe and only the canvas's (`glow_gray_shadow_in_layer`): the item's count of 24 public probes is used up. Not
verified against the oracle.

## Members of other areas

`Path(ellipseIn:)`, `ScrollView` and `View.fixedSize()` are not declared.

## A probe of the system font that draws in a canvas

`SwiftUI/SystemFont/canvas_default_text` differs in the measured width of two U+2588 characters, 34 points recorded and 24.333333 on the target, whose substitute system
font has a narrower glyph, in a `Text` view as in a canvas. Its other records agree.

## Probes waiting for another area

- `SwiftUI/Canvas/size_unproposed_axis` (memo E1) waits for `ScrollView` and `View.fixedSize()`, which the target does not declare. No other setup proposes no size on an
  axis, so the probe stays failing; `size_proposed` records the answers to zero, finite and unbounded proposals.
- `SwiftUI/Canvas/style_shading_lower_levels` (memo E7) waits for `HierarchicalShapeStyle.tertiary` and `.quaternary`, which belong to another area and which the target does
  not declare. The probe stays failing; `style_shading_hierarchical` records the first two levels.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/CanvasDrawing.swift`:704: `GraphicsContext.draw(_:at:anchor:)` and `draw(_:in:)` of a `Text` whose own `foregroundStyle` is a gradient: not verified against the oracle; the target traps with `View.foregroundStyle(_:)`.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/CanvasDrawing.swift`:620: `GraphicsContext.blendMode` set to `copy`, `clear`, `sourceIn`, `sourceOut`, `destinationIn` or `destinationAtop` while a filter is added: how far beyond the drawn shape the mode acts is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Canvas.swift`:197: `GraphicsContext.resolve(_:)` and `draw` of `Image(systemName:)`, or of an image with `interpolation(_:)` set: not verified against the oracle; the target traps with `GraphicsContext.resolve(_:)`.
