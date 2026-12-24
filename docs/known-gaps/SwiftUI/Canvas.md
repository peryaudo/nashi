<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Canvas

The behavior this area covers is in [the memo](../../spec/SwiftUI/Canvas.md). The following is not covered, and none of these names has a declaration on the target unless said
otherwise. Pages read 2026-12-24: those in the memo's table and the lists of members on https://developer.apple.com/documentation/swiftui/canvas,
https://developer.apple.com/documentation/swiftui/graphicscontext, its `shading` and `filter` pages, and https://developer.apple.com/documentation/swiftui/angle.

## Not named by the goal

- Symbols: `Canvas.init(opaque:colorMode:rendersAsynchronously:renderer:symbols:)`, `resolveSymbol(id:)`, `ResolvedSymbol` with `size`, and the `draw` forms that take a symbol.
- The properties of `Canvas`: `renderer`, `symbols`, `isOpaque`, `colorMode`, `rendersAsynchronously`. The initializer takes `opaque`, `colorMode` and `rendersAsynchronously`;
  a target that does not draw a color mode or option traps with the initializer's name.
- `GraphicsContext.environment`, `withCGContext(content:)`, `draw(_:options:)` for `Text.Layout.Line` and its forms.
- Shadings: `tiledImage`, `palette`, `backdrop`, `shader`, `meshGradient`, `radialGradient(_:startCenter:...)`, and the `AnyGradient` forms of the three gradients (iOS 18.0).
- Filters other than `blur` and `shadow`: `brightness`, `contrast`, `saturation`, `colorInvert`, `colorMultiply`, `hueRotation`, `grayscale`, `colorMatrix` in both forms,
  `luminanceToAlpha`, `alphaThreshold`, `alphaMultiply`, `projectionTransform`, `colorShader`, `distortionShader`, `layerShader`.
- `Angle`: `init(_:)` for a unit angle, `animatableData` and the conformances to `Animatable`, `Encodable` and `Decodable`.

## Entries without a page

`rawValue` and `init(rawValue:)` of `BlendMode` and of the five option sets are declared, since the listed conformances need them, but no page gives their type. `Int` is a
placeholder (memo E24).

## Beyond the bound of the item

- Non-finite coordinates, sizes and radii, negative line widths and radii, and transforms without an inverse.
- A renderer whose writes of state keep the canvas redrawing.
- Single pixels of antialiased edges, filtered images, gradients, blurs and shadows (PROMPT.md §7.6); probes that differ only there are named here with their largest
  difference once measured.

## Probes waiting for another area

- `SwiftUI/Canvas/size_unproposed_axis` (memo E1) waits for `ScrollView` and `View.fixedSize()`, which the target does not declare. No other setup proposes no size on an
  axis, so the probe stays failing; `size_proposed` records the answers to zero, finite and unbounded proposals.
