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

## Extra runs of the renderer

PROMPT.md §7.6, "When no rule explains the recordings". `renders_after_change_read_inside` records one run of the renderer more than the target makes, from one phase on,
in two of its three views; the pictures and the `body` counts match.

| Key | Recorded | Target | Change of the phase |
|---|---|---|---|
| `tintedRenderer`, `unreadRenderer` | 3 | 2 | an observed property the renderer reads, then one nobody reads |
| `environmentUnreadRenderer` | 2 | 1 | a property the parent reads and passes nowhere |
| `environmentStyleRenderer` to `environmentSchemeRenderer` | 3 to 5 | 2 to 4 | foreground style, font, color scheme |

`renders_after_captured_change`, which registers no font, records no extra run. A recording of the same three views without the registration of a font, or one that
counts the runs over several turns of the run loop with no change, could tell whether the registration causes them.

## Differences in single pixels

PROMPT.md §7.6, "Single pixels in a line of an app": each probe below differs only where an edge is antialiased, an image is filtered, or colors run or blur into each other.
The largest difference, in levels of 255:

| Probe | Where | Recorded | Target | Difference |
|---|---|---|---|---|
| `blur_spread` | blurred edge | 68 | 72 | 4 |
| `conic_sweep` | seam of the sweep | 204 | 236 | 33 |
| `context_copy_keeps_original` | corner of two fills | 211 | 192 | 19 |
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
