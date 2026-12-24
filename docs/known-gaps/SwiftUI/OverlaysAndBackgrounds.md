<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/OverlaysAndBackgrounds

The behavior this area covers is in [the memo](../../spec/SwiftUI/OverlaysAndBackgrounds.md). The following is not covered. None of these names has a declaration on the target, unless marked "declared".
Pages read 2026-12-23: those in the memo's table, and their "see also" lists under https://developer.apple.com/documentation/swiftui.

## Members beside the goal

- The default background style and what replaces it: `ShapeStyle.background`, `BackgroundStyle`, `backgroundStyle(_:)`, `EnvironmentValues.backgroundStyle`, `AnyShapeStyle`.
  The forms of `background` without a style are declared and use that style without naming it.
- `containerBackground(_:for:)`, `containerBackground(for:alignment:content:)`, `ContainerBackgroundPlacement`, `EnvironmentValues.backgroundMaterial`.
- `presentationBackground(_:)` and `presentationBackground(alignment:content:)`; `containerShape(_:)`, so a style layer is limited only by the view's bounds; `zIndex(_:)`.
- The preference forms `overlayPreferenceValue` and `backgroundPreferenceValue` (see [ViewCore](ViewCore.md)); backgrounds of lists, rows, toolbars and scroll contents.

## Styles and shapes

- Materials, gradients, image paints and the other styles than a color, `.primary`, `.secondary` and the default background: they trap.
- `.primary` and `.secondary` in the places the memo lists under "Not probed": they trap.
- `Circle`, `Capsule`, `Ellipse` and `stroke(lineWidth:)`, which the pages use in examples (see [Shapes](Shapes.md)).

## Not observed

- A layer under an animation, and a tap on a layer.
- What `FillStyle(antialiased: false)` changes at an edge: probes sample no anti-aliased edge (R24).
- A style layer on a view inside a scroll view that touches the safe area (the memo's S4).

## Public probes left failing

- `closure_input_updates`, `shape_state_updates`: wait for `ObservedObject`, which the target does not declare. Their updates (memo C6, H9) are not verified on the target.
- `default_background_safe_edges`, `shape_given_bounds`, `shape_safe_area_top`, `style_background_bottom_edges`, `style_background_top_edges`, `style_one_point_from_top`,
  `style_overlay_bottom_edges`, `style_overlay_top_edges`, `style_side_edges`: differ only in samples within three points of a painted edge, where the oracle's one-pixel-per-point bitmap of
  `drawHierarchy` holds filtered values and the target's holds the flat colors. No golden fixes the filter. These need samples farther from the edges, or a recorded filter in `drawHierarchy`.
